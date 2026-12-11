// Capítulo 4 en el motor ("Rayo"): continuidad desde el capítulo 3 (Naranjita 1.2, los 10 000
// en la cadena y la cadena de la partida), el capítulo suelto (`fallback` 1.2 con la copia
// comprobada), las acciones de Lightning con sus pensamientos y guardar a mitad con el canal.

import 'dart:io';

import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/minigames/channel/channel_game.dart';
import 'package:despierta/minigames/route/route_game.dart';
import 'package:flutter_test/flutter_test.dart';

import 'chapter3_test.dart' show chapter2End, loadChapter3, playChapter3;
import '../fixtures/sites.dart';

Chapter loadChapter4() {
  final characters = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
  return parseChapter(
    File('assets/content/chapters/04-the-lightning/script.yaml').readAsStringSync(),
    speakers: characters.keys.toSet(),
    folder: '04-the-lightning',
    sites: contentSites,
  );
}

/// Un toque del capítulo 4 por el motor (sin interfaz). Las acciones de Lightning, como las haría el
/// jugador: el importe y la comisión del guion.
void chapter4Step(StoryEngine e) {
  if (e.flashThought != null || (e.waitsForTap && e.choices == null)) {
    e.advance();
    return;
  }
  if (e.installing != null) {
    e.installDone();
    return;
  }
  if (e.minigame != null) {
    e.completeMinigame();
    return;
  }
  if (e.banner?.opensApp == true && e.awaits(AwaitKind.notification)) {
    e.tapBanner();
    return;
  }
  if (e.choices != null) {
    e.choose(0);
    return;
  }
  final a = e.pendingAwait;
  final w = e.naranjita;
  switch (a?.kind) {
    case AwaitKind.app:
      while (e.screenApp != 'home') {
        e.goBack();
      }
      e.openApp(a!.value!);
      if (w?.whatsNewPending == true) e.naranjitaContinue();
    case AwaitKind.update:
      e.update(a!.value!);
      e.installDone();
    case AwaitKind.openChannel:
      final spec = a!.data as OpenChannelAwait;
      e.naranjitaOpenChannel(spec.amount, spec.expect);
    case AwaitKind.createInvoice:
      final spec = a!.data as CreateInvoiceAwait;
      final inv = e.naranjitaCreateInvoice(spec.amount, '');
      e.naranjitaCopyInvoice(inv!.code);
    case AwaitKind.paste:
      if (e.openChatKey != e.pasteChat) e.openChat(e.pasteChat!);
      e.paste();
    case AwaitKind.send:
      e.send();
    case AwaitKind.scan:
      e.naranjitaScan();
    case AwaitKind.payInvoice:
      e.naranjitaPayInvoice(w!.lightning.lastToPay!.code);
    case AwaitKind.lnDetails:
      e.naranjitaLnDetails(w!.lightning.payments.firstWhere((p) => !p.incoming));
    default:
      fail('No sé qué hacer en ${e.scene.id}/${e.currentLine?.id} (${a?.kind})');
  }
}

void main() {
  test('"Dos cubos" y "La ruta": el motor pone el nombre del jugador donde el guion dice {nombre}', () {
    final ch = loadChapter4();
    final e = StoryEngine(chapter: ch, state: GameState.start(ch)..name = 'Hermenegildita')..start();
    final cubos = ch.minigames['cubos'] as ChannelSpec;
    final ruta = ch.minigames['ruta'] as RouteSpec;
    expect(e.text(cubos.labels['you']!), 'Hermenegildita');
    expect(e.text(ruta.labels['you']!), 'Hermenegildita');
    // Ningún texto de los dos minijuegos se queda con {nombre} sin sustituir.
    final texts = <GText>[
      ...cubos.labels.values,
      ...cubos.hints.values,
      for (final s in cubos.steps) ...[?s.say?.text, ?s.line, ?s.refuse, ?s.ask?.text, ?s.wrong],
      ...ruta.labels.values,
    ];
    for (final t in texts) {
      expect(e.text(t), isNot(contains('{nombre}')));
    }
    final close = cubos.steps.firstWhere((s) => s.kind == ChannelStepKind.close);
    expect(e.text(close.line!), contains('Hermenegildita'));
  });

  test('continúa del capítulo 3 y se juega entero: 10 000 → 200 + 9 800 → no cabe → 1 800 → 9 800', () {
    final prev = chapter2End();
    final ch3 = loadChapter3();
    final e = StoryEngine(chapter: ch3, state: GameState.continueFrom(prev, ch3, ch3))..start();
    playChapter3(e);
    final ch4 = loadChapter4();
    final e4 = StoryEngine(chapter: ch4, state: GameState.continueFrom(e.state, ch3, ch4))..start();
    final w = e4.naranjita!;
    expect(w.version, '1.2');
    expect(w.balance, 10000);
    expect(w.verified, isTrue);
    final tip = e4.state.chain.tip!;

    var sawFail = false, sawPaid = false;
    String? apklistoSender, naranjitaSender;
    for (var i = 0; i < 2000 && e4.phase == Phase.story; i++) {
      if (e4.scene.id == 's4-abrir' && e4.currentLine?.id == 'l1' && e4.banner != null) {
        apklistoSender = e4.banner!.sender;
      }
      if (e4.scene.id == 's4-remesa' && e4.currentLine?.id == 'r1' && e4.banner != null) {
        naranjitaSender = e4.banner!.sender;
      }
      chapter4Step(e4);
      if (w.lightning.failed != null) sawFail = true;
      if (w.lightning.payments.any((p) => !p.incoming)) sawPaid = true;
      if (w.channel != null && e4.scene.id == 's4-abrir') {
        expect(w.channel!.capacity, 9800);
        expect(w.channel!.openFee, 200);
        expect(w.balance, 0);
        expect(w.channel!.pending, isTrue);
      }
    }
    expect(e4.phase, isNot(Phase.story));
    expect(apklistoSender, 'Apklisto');
    expect(naranjitaSender, 'Naranjita');
    expect(sawFail, isTrue);
    expect(sawPaid, isTrue);
    expect(w.version, '1.3');
    expect(w.channel!.fundingHeight, greaterThan(tip));
    expect(w.lightning.sendable, 9800);
    expect(w.lightning.receivable, 0);
    expect(w.lightning.payments.map((p) => (p.sats, p.incoming)), [(8000, false), (8000, true)]);
    // El pago Lightning no movió la cadena; la apertura sí, un bloque.
    expect(e4.state.chain.tip, tip + 1);
  });

  test('suelto: Naranjita 1.2 con 10 000 confirmados y la copia comprobada', () {
    final ch4 = loadChapter4();
    final e = StoryEngine(chapter: ch4, state: GameState.start(ch4))..start();
    final w = e.naranjita!;
    expect(w.version, '1.2');
    expect(w.balance, 10000);
    expect(w.verified, isTrue);
    expect(w.backupPrint, isNotNull);
  });

  test('abrir canal: otro importe o la comisión baja dan su pensamiento y no abren', () {
    final ch4 = loadChapter4();
    final e = StoryEngine(chapter: ch4, state: GameState.start(ch4))..start();
    for (var i = 0; i < 500 && !e.awaits(AwaitKind.openChannel); i++) {
      chapter4Step(e);
    }
    final w = e.naranjita!;
    expect(e.lnSuggestOpen, 10000);
    expect(e.lnFees, {'low': 100, 'normal': 200, 'high': 600});
    final oc = e.pendingAwait!.data! as OpenChannelAwait;
    expect(e.naranjitaOpenChannel(9000, 'normal'), isNull);
    expect(e.flashThought, e.text(oc.otherAmount!), reason: 'El pensamiento `other_amount` del guion');
    e.advance();
    expect(e.naranjitaOpenChannel(10000, 'low'), isNull);
    expect(e.flashThought, 'Como Rolando. Mejor la normal.');
    e.advance();
    expect(w.channel, isNull);
    expect(e.awaits(AwaitKind.openChannel), isTrue);
    expect(e.naranjitaOpenChannel(10000, 'normal'), isNull);
    expect(w.channel!.capacity, 9800);
    expect(e.awaits(AwaitKind.openChannel), isFalse);

    // Guardar a mitad (canal pendiente) y cargar: igual.
    final saved = GameState.fromJson(e.state.toJson(), ch4)!;
    expect(saved.naranjita!.channel!.capacity, 9800);
    expect(saved.naranjita!.channel!.pending, isTrue);
    expect(saved.naranjita!.balance, 0);
    expect(saved.chain.tip, e.state.chain.tip);
  });
}

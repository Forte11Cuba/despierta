// Capítulo 7 en el motor ("Anzuelo"): el capítulo suelto de principio a fin sin pantalla (los
// minijuegos `hooks` y `apk_check` jugados con su lógica), y cada pieza nueva: Balsa, Mensajes,
// Bluetooth, el PIN, bloquear, llamar, los contactos de los Agentes, el Historial con anteayer, el
// comprobante fuera de Mostrón y la tarjeta de Disputas.

import 'dart:io';

import 'package:despierta/bitcoin_apps/mostron/mostron_state.dart';
import 'package:despierta/engine/debug_start.dart';
import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/minigames/apk_check/apk_check_game.dart';
import 'package:despierta/minigames/hooks/hooks_game.dart';
import 'package:despierta/phone/game_controller.dart' show knownChapterFolders;
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/sites.dart';

Map<String, String> _characters() => parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());

Chapter loadChapter(String folder) => parseChapter(
  File('assets/content/chapters/$folder/script.yaml').readAsStringSync(),
  speakers: _characters().keys.toSet(),
  folder: folder,
  sites: contentSites,
);

Chapter loadChapter7() => loadChapter('07-the-hook');

/// Juega una ronda de "Los anzuelos" con su lógica: un trozo inocente, todos los anzuelos, Comparar
/// (si lo hay) y, en Decidir, primero una mala y después la buena.
HooksGame playHooks(StoryEngine e, HooksSpec spec, {int? pick}) {
  final think = {
    for (final c in spec.choices)
      if (c.browse != null) c.browse!: e.chapter.phone.page(c.browse)?.fields?.think ?? const <GText>[],
  };
  final g = HooksGame(spec, pageThink: think);
  void drain() {
    while (g.thoughts.isNotEmpty) {
      g.tap();
    }
  }

  for (var i = 0; i < spec.messages.length; i++) {
    for (var j = 0; j < spec.messages[i].spans.length; j++) {
      g.tapSpan(i, j);
      drain();
    }
  }
  expect(g.hookCount, greaterThanOrEqualTo(spec.need));
  g.next();
  drain();
  if (spec.compare != null) {
    expect(g.stage, HooksStage.compare);
    g.openReceipt();
    g.startCompare();
    for (final f in [CompareField.amount, CompareField.card, CompareField.time, CompareField.op, CompareField.name]) {
      g.touch(f);
      drain();
    }
    g.close();
    drain();
  }
  expect(g.stage, HooksStage.choose);
  final bad = spec.choices.indexWhere((c) => !c.correct);
  if (bad >= 0) {
    g.choose(bad);
    if (g.browsing != null) g.tapField();
    drain();
  }
  g.choose(pick ?? spec.choices.indexWhere((c) => c.correct));
  drain();
  expect(g.finished, isTrue);
  return g;
}

/// Juega "El sello": abre el archivo, toca Ajustes en el aviso, mira el Publicado por, compara con la
/// web de quien la hizo (por Apklisto y Balsa), prueba primero una opción mala, borra y marca las
/// peticiones raras.
ApkCheckGame playApkCheck(StoryEngine e, ApkCheckSpec spec) {
  final website = e.chapter.phone.store.firstWhere((i) => i.app == spec.storeApp).website!;
  final g = ApkCheckGame(spec);
  var wrong = false;
  for (var i = 0; i < 300 && !g.finished; i++) {
    if (g.bubble != null) {
      g.tap();
      continue;
    }
    final opts = g.options;
    if (opts != null) {
      final bad = opts.indexWhere((o) => !o.correct);
      if (!wrong && bad >= 0) {
        wrong = true;
        g.choose(bad);
      } else {
        wrong = false;
        g.choose(opts.indexWhere((o) => o.correct));
      }
      continue;
    }
    switch (g.waiting) {
      case ApkStepKind.openFile:
        g.openFile();
      case ApkStepKind.tryInstall:
        g.install();
        g.warningAnswer(settings: true);
      case ApkStepKind.tap:
        g.tapRow(g.step!.field!);
      case ApkStepKind.openSite:
        g.goHome();
        g.openStore();
        g.openStoreItem();
        g.openWebsite(website);
      case ApkStepKind.tapBar:
        g.tapBar();
      case ApkStepKind.openPage:
        g.followLink(g.step!.url!);
      case ApkStepKind.compareSeals:
        g.compare();
      case ApkStepKind.deleteFile:
        g.delete();
        g.confirmDeleteAnswer(true);
      case ApkStepKind.testPhone:
        // Primero una normal (sale `normal`), después las raras.
        g.tapRequest(spec.requests.firstWhere((r) => !r.odd).id);
        while (g.bubble != null) {
          g.tap();
        }
        for (final r in spec.requests.where((r) => r.odd)) {
          g.tapRequest(r.id);
        }
      case ApkStepKind.finish:
        g.finish();
      default:
        fail('Paso sin jugar: ${g.step?.kind}');
    }
  }
  expect(g.finished, isTrue);
  return g;
}

/// Lo que haría el jugador con la línea en curso, sin pantalla. False si no sabe qué hacer.
bool step(StoryEngine e) {
  final mg = e.minigame;
  if (mg is HooksSpec) {
    final g = playHooks(e, mg);
    e.completeHooks(g.vars, mg.markAgent);
    return true;
  }
  if (mg is ApkCheckSpec) {
    final g = playApkCheck(e, mg);
    e.completeApkCheck(g.vars, file: mg.fileName, deleted: g.fileDeleted);
    return true;
  }
  if (e.phase != Phase.story) return false;
  if (e.choices != null) {
    e.choose(0);
    return true;
  }
  final a = e.pendingAwait;
  if (e.banner != null && a?.kind == AwaitKind.notification) {
    e.tapBanner();
    return true;
  }
  switch (a?.kind) {
    case AwaitKind.app:
      e.goBack();
      e.goBack();
      e.openApp(a!.value!);
      if (a.data == 'disputes') e.mostronChatsTab(disputes: true);
      return true;
    case AwaitKind.block:
      final c = e.state.phone.chats.firstWhere((c) => c.name == a!.value);
      e.openApp(c.app);
      e.openChat(c.key);
      e.blockChat(c.key);
      return true;
    case AwaitKind.call:
      e.openApp('teveotodus');
      e.showContacts(true);
      e.showContact(a!.value);
      expect(e.startCall(a.value!), isTrue);
      return true;
    case AwaitKind.hangUp:
      e.hangUp(seconds: 42);
      return true;
    case AwaitKind.bluetooth:
      e.bluetoothAccept();
      e.bluetoothReceived();
      return true;
    case AwaitKind.settings:
      e.goBack();
      e.openApp('settings');
      e.settingsGo('security');
      e.settingsGo('lock');
      e.settingsGo('pin1');
      for (var i = 0; i < 12; i++) {
        e.pinTap();
      }
      return true;
    default:
      if (e.waitsForTap) {
        e.advance();
        return true;
      }
      return false;
  }
}

void playUntil(StoryEngine e, bool Function() done) {
  for (var i = 0; i < 2000 && !done(); i++) {
    if (!step(e)) fail('Atascado en ${e.scene.id}/${e.currentLine?.id} (${e.pendingAwait?.kind})');
  }
  expect(done(), isTrue);
}

List<Chapter> allChapters() => [for (final f in knownChapterFolders) loadChapter(f)];

void main() {
  test('el guion del capítulo 7 se carga con sus minijuegos y su teléfono', () {
    final ch = loadChapter7();
    expect(ch.minigames.values.whereType<HooksSpec>(), hasLength(4));
    expect(ch.minigames.values.whereType<ApkCheckSpec>(), hasLength(1));
    expect(ch.phone.web.map((p) => p.url), containsAll(['naranjita.regalos-app.kvola', 'mostron.kvola']));
    expect(ch.phone.store.single.website, 'mostron.kvola');
    expect(ch.phone.contactNumbers['Daylin'], '00051734');
    expect(ch.phone.contactCopies['00058129'], 'Tía Marta');
    // Los trozos unidos dan el texto de su línea (script.md §12.14).
    final e = StoryEngine(chapter: ch)..start();
    for (final mg in ch.minigames.values.whereType<HooksSpec>()) {
      for (final m in mg.messages) {
        expect(m.spans.map((s) => e.text(s.text)).join(), e.lineText(m.line), reason: m.line);
      }
    }
  });

  test('el capítulo 7 suelto, de principio a fin', () {
    final ch = loadChapter7();
    final e = StoryEngine(chapter: ch)..start();
    // Suelto: Naranjita 1.4 con su dirección y Mostrón con la disputa de ayer cerrada.
    expect(e.naranjita?.version, '1.4');
    expect(e.naranjita?.lnAddress, 'mamey27@naranjita.kvola');
    expect(e.mostron?.trades.values.single.status, TradeStatus.canceledByAdmin);
    // El SMS llega a Mensajes, desde el número del Agente.
    playUntil(e, () => e.scene.id == 's1-anzuelos');
    final sms = e.conversationNamed('messages', '00090412');
    expect(sms?.messages.single.text, contains('2\u00A0500'));
    // El comprobante de Daylin: fuera de Mostrón, con su importe y Comparar.
    final daylin = e.conversationNamed('teveotodus', 'Daylin')!;
    final receipt = daylin.messages.firstWhere((m) => m.receipt != null);
    expect(receipt.receiptCup, 2500);
    expect(receipt.receipt!.compare, isTrue);
    expect(receipt.receiptAt, '8:02'); // 7:50 + 12 min
    playUntil(e, () => e.scene.id == 's1-bloquear');
    expect(e.isHooked('Daylin'), isTrue);
    playUntil(e, () => e.scene.id == 's2-tia');
    expect(e.isBlocked('Daylin'), isTrue);
    // La tía falsa lleva la seña de Tía Marta.
    expect(e.signOf('00058129'), 'marta');
    playUntil(e, () => e.scene.id == 's3-grupo');
    expect(e.isBlocked('00058129'), isTrue);
    expect(e.conversationNamed('teveotodus', 'Tía Marta')!.messages.last.text, startsWith('Llamada de voz'));
    playUntil(e, () => e.scene.id == 's3-anzuelos');
    final group = e.conversationNamed('teveotodus', 'Grupo del barrio')!;
    expect(group.messages.any((m) => m.text == '00063310 se unió con el enlace de invitación.'), isTrue);
    expect(group.messages.any((m) => m.screenshot?.sats == 8000), isTrue);
    expect(group.messages.any((m) => m.link == 'naranjita.regalos-app.kvola'), isTrue);
    playUntil(e, () => e.scene.id == 's4-anzuelos');
    final rolando = e.conversationNamed('teveotodus', 'Rolando')!;
    expect(rolando.messages.where((m) => m.forwarded?.from == 'Soporte Mostrón'), hasLength(3));
    playUntil(e, () => e.scene.id == 's5-taller');
    expect(e.isHooked('Soporte Mostrón'), isTrue);
    playUntil(e, () => e.scene.id == 's5-sello');
    expect(e.state.phone.files, ['Mostrón.apk']);
    playUntil(e, () => e.scene.id == 's5-despues');
    expect(e.state.phone.files, isEmpty);
    expect(e.state.vars['instalar_tentado'], 1);
    playUntil(e, () => e.scene.id == 's6-tarde');
    expect(e.pinSet, isTrue);
    playUntil(e, () => e.phase == Phase.ended);
    // Ningún Agente se lleva nada: 9 293 de tu lado.
    expect(e.naranjita!.lightning.channel!.local, 9293);
  });

  test('el capítulo 7 a continuación del 6: hereda el PIN, los bloqueados y el anzuelo', () {
    final chapters = allChapters();
    final ch6 = chapters.firstWhere((c) => c.number == 6);
    final ch7 = chapters.firstWhere((c) => c.number == 7);
    final st6 = debugStateAt(chapters, ch6, ch6.scenes.last.id)!;
    final st7 = GameState.continueFrom(st6, ch6, ch7);
    final e = StoryEngine(chapter: ch7, state: st7)..start();
    playUntil(e, () => e.phase == Phase.ended);
    // Al capítulo 8 llegan el PIN (que se pide al empezar), los bloqueados y los anzuelos.
    final next = GameState.continueFrom(e.state, ch7, ch7);
    expect(next.phone.pinSet, isTrue);
    expect(next.pinPending, isTrue);
    expect(next.phone.blocked, containsAll(['Daylin', '00058129']));
    expect(next.phone.hooked, containsAll(['Daylin', '00058129', 'Regalos Naranjita', 'Soporte Mostrón']));
    final again = StoryEngine(chapter: ch7, state: next)..start();
    // Con PIN, la pantalla de bloqueo lo pide una vez: seis toques.
    playUntil(again, () => again.scene.kind == 'phone');
    expect(again.pinLocked, isTrue);
    expect(again.waitsForTap, isFalse);
    for (var i = 0; i < 6; i++) {
      again.unlockTap();
    }
    expect(again.pinLocked, isFalse);
  });

  test('empezar a mitad del capítulo 7 (debug_start)', () {
    final chapters = allChapters();
    final ch7 = chapters.firstWhere((c) => c.number == 7);
    for (final s in ['s2-tia', 's3-anzuelos', 's5-sello', 's7-pedrito']) {
      final e = StoryEngine(chapter: ch7, state: debugStateAt(chapters, ch7, s)!)..start();
      expect(e.scene.id, s);
      playUntil(e, () => e.phase == Phase.ended);
    }
  });

  group('piezas', () {
    test('Balsa abre solo las páginas declaradas, con la barra y las casillas', () {
      final ch = loadChapter7();
      final e = StoryEngine(chapter: ch, state: debugStateAt(allChapters(), ch, 's6-tarde'))..start();
      e.goBack();
      e.openApp('browser');
      expect(e.screenApp, 'browser');
      expect(e.browserPage, isNull);
      e.browserGoTo('https://mostron.network');
      expect(e.browserMissing, 'https://mostron.network');
      e.browserGoTo('Mostron.kvola/');
      expect(e.browserUrl, 'mostron.kvola');
      e.openUrl('mostron.kvola/descargas');
      expect(e.browserPage?.seal?.value, 'KDMPBHAF');
      e.browserTapBar();
      expect(e.browserBarOpen, isTrue);
      e.goBack();
      expect(e.browserUrl, 'mostron.kvola');
      e.openUrl('naranjita.regalos-app.kvola');
      e.browserField();
      // Los pensamientos de las casillas, uno a uno; Balsa se cierra.
      expect(e.screenApp, isNot('browser'));
      expect(e.thought, contains('candado'));
      var n = 0;
      while (e.thought != null) {
        e.advance();
        n++;
      }
      expect(n, 4);
    });

    test('Bluetooth: Rechazar saca la línea de Pedrito y la hoja vuelve', () {
      final ch = loadChapter7();
      final e = StoryEngine(chapter: ch, state: debugStateAt(allChapters(), ch, 's5-archivo'))..start();
      expect(e.bluetoothOffer?.fileName, 'Mostrón.apk');
      e.bluetoothRefuse();
      expect(e.bluetoothOffer, isNull);
      expect(e.aside?.sign, 'kiko');
      e.advance();
      expect(e.bluetoothOffer, isNotNull);
      e.bluetoothAccept();
      expect(e.bluetoothReceiving, isTrue);
      e.bluetoothReceived();
      expect(e.state.phone.files, ['Mostrón.apk']);
      expect(e.scene.id, 's5-sello');
    });

    test('bloquear solo se ofrece en los chats que el capítulo bloquea', () {
      final ch = loadChapter7();
      final e = StoryEngine(chapter: ch, state: debugStateAt(allChapters(), ch, 's4-mostron'))..start();
      final rolando =
          e.conversationNamed('teveotodus', 'Rolando') ?? e.state.phone.chats.firstWhere((c) => c.name == 'Rolando');
      expect(e.canBlock(rolando), isFalse);
    });

    test('Mostrón: {app: mostron, screen: disputes} se cumple en Chat › Disputas', () {
      final ch = loadChapter7();
      final e = StoryEngine(chapter: ch, state: debugStateAt(allChapters(), ch, 's4-mostron'))..start();
      expect(e.awaitsDisputes, isTrue);
      e.openApp('mostron');
      expect(e.currentLine?.id, 'm1');
      e.mostronChatsTab(disputes: false);
      expect(e.currentLine?.id, 'm1');
      e.mostronChatsTab(disputes: true);
      expect(e.currentLine?.id, 'm2');
    });

    test('el Historial: anteayer, el importe del mes, transferencias e ingresos', () {
      final ch = loadChapter7();
      final st = GameState.start(ch)..vars['salto'] = 1;
      final e = StoryEngine(chapter: ch, state: st)..start();
      playUntil(e, () => e.scene.id == 's1-anzuelos');
      final h = e.tuzonaHistory;
      expect(h.map((x) => x.op), ['TZ8824H2210', 'TZ8823F0951', 'TZ8790A5512', 'TZ7730B1182', 'TZ7729C6604']);
      final toco = h.firstWhere((x) => x.op == 'TZ8790A5512');
      expect(toco.amount, -890); // junio
      expect(toco.card, '0000000000002093');
      expect(toco.label, isNull);
      final income = h.firstWhere((x) => x.op == 'TZ8823F0951');
      expect(income.incoming, isTrue);
      expect(income.label, isNull);
      expect(e.tzDate('anteayer'), '12/06/2026');
      expect(h.firstWhere((x) => x.op == 'TZ8824H2210').note, 'Para la abuela');
    });

    test('Ajustes: el PIN son dos rellenos de seis toques y no se guarda ninguna cifra', () {
      final ch = loadChapter7();
      final e = StoryEngine(chapter: ch, state: debugStateAt(allChapters(), ch, 's5-bloqueo'))..start();
      e.openApp('settings');
      expect(e.guideScreenLock, isTrue);
      e.settingsGo('security');
      e.settingsGo('lock');
      e.settingsGo('pin1');
      for (var i = 0; i < 6; i++) {
        e.pinTap();
      }
      expect(e.settingsPage, 'pin2');
      expect(e.pinSet, isFalse);
      for (var i = 0; i < 6; i++) {
        e.pinTap();
      }
      expect(e.pinSet, isTrue);
      expect(e.currentLine?.id, 'p3');
      expect(e.state.toJson().toString(), isNot(contains('pin_code')));
    });

    test('la llamada: subtítulos con toques y Colgar deja una fila en el chat', () {
      final ch = loadChapter7();
      final e = StoryEngine(chapter: ch, state: debugStateAt(allChapters(), ch, 's2-llamada'))..start();
      playUntil(e, () => e.currentLine?.id == 'k0');
      // Llamar a otro contacto no hace nada.
      expect(e.startCall('Rolando'), isFalse);
      expect(e.startCall('Tía Marta'), isTrue);
      expect(e.callWith, 'Tía Marta');
      expect(e.callSubtitle?.player, isTrue);
      expect(e.autoAdvanceIn, isNull);
      e.advance();
      expect(e.callSubtitle?.player, isFalse);
      e.advance();
      e.advance();
      expect(e.awaits(AwaitKind.hangUp), isTrue);
      e.hangUp(seconds: 42);
      expect(e.callWith, isNull);
      expect(e.conversationNamed('teveotodus', 'Tía Marta')!.messages.last.text, 'Llamada de voz · 0:42');
    });

    test('Tía Marta: su chat de siempre, suelto y heredado, distinto del impostor; se la llama desde él', () {
      final chapters = allChapters();
      final ch6 = chapters.firstWhere((c) => c.number == 6);
      final ch7 = chapters.firstWhere((c) => c.number == 7);
      final alone = StoryEngine(chapter: ch7)..start();
      final inherited = StoryEngine(
        chapter: ch7,
        state: GameState.continueFrom(debugStateAt(chapters, ch6, ch6.scenes.last.id)!, ch6, ch7),
      )..start();
      for (final e in [alone, inherited]) {
        final real = e.conversationNamed('teveotodus', 'Tía Marta');
        expect(real, isNotNull);
        expect(real!.preview, '¿Vienes el domingo? Hago congrí.');
        // El de verdad lleva su número de siempre; el impostor, otro (su nombre es su número).
        expect(e.numberOf('Tía Marta'), '00047316');
        expect(e.numberOf('Tía Marta'), isNot('00058129'));
        expect(e.signOf('Tía Marta'), 'marta');
      }
      // La llamada desde el chat: abrirlo y Llamar cumple el mismo `await: call`.
      final e = StoryEngine(chapter: ch7, state: debugStateAt(chapters, ch7, 's2-tia'))..start();
      playUntil(e, () => e.currentLine?.id == 'k0');
      final fake = e.conversationNamed('teveotodus', '00058129')!;
      final real = e.conversationNamed('teveotodus', 'Tía Marta')!;
      expect(fake.key, isNot(real.key));
      e.openApp('teveotodus');
      e.openChat(real.key);
      expect(e.startCall('00058129'), isFalse);
      expect(e.startCall('Tía Marta'), isTrue);
      expect(e.callWith, 'Tía Marta');
    });

    test('"Los anzuelos": la franja de Comparar y de Decidir sale del guion', () {
      final ch = loadChapter7();
      final e = StoryEngine(chapter: ch)..start();
      for (final id in ['anzuelos-daylin', 'anzuelos-tia', 'anzuelos-regalo', 'anzuelos-soporte']) {
        final spec = ch.minigames[id]! as HooksSpec;
        expect(spec.stripChoose, isNotNull, reason: id);
        expect(spec.stripCompare != null, spec.compare != null, reason: id);
      }
      final daylin = ch.minigames['anzuelos-daylin']! as HooksSpec;
      expect(e.text(daylin.stripCompare!), 'Abre el comprobante y compáralo con tu Historial.');
      expect(e.text(daylin.stripChoose!), '¿Qué haces?');
    });

    test('"Los anzuelos": un trozo inocente no marca; Seguir con `need`; browse aplica su set', () {
      final ch = loadChapter7();
      final spec = ch.minigames['anzuelos-regalo']! as HooksSpec;
      final g = HooksGame(
        spec,
        pageThink: {'naranjita.regalos-app.kvola': ch.phone.page('naranjita.regalos-app.kvola')!.fields!.think},
      );
      g.tapSpan(0, 0);
      expect(g.hookCount, 0);
      expect(g.thoughts, hasLength(1));
      g.tapSpan(0, 1); // Ignorado con un pensamiento en pantalla.
      expect(g.hookCount, 0);
      g.tap();
      g.tapSpan(0, 2); // Texto de unión.
      expect(g.log.last, 'tap');
      g.tapSpan(0, 1);
      expect(g.canNext, isFalse);
      g.tapSpan(0, 3);
      expect(g.canNext, isTrue);
      g.next();
      while (g.thoughts.isNotEmpty) {
        g.tap();
      }
      g.choose(0);
      expect(g.browsing, 'naranjita.regalos-app.kvola');
      g.tapField();
      expect(g.vars['web_tentado'], 1);
      expect(g.thoughts, hasLength(4));
      // Se retoma igual con las acciones guardadas.
      final again = HooksGame.replay(spec, g.log, pageThink: g.pageThink);
      expect(again.vars, g.vars);
      expect(again.thoughts.length, g.thoughts.length);
    });

    test('"El sello" no instala nunca y se retoma con su registro', () {
      final ch = loadChapter7();
      final e = StoryEngine(chapter: ch)..start();
      final spec = ch.minigames['sello']! as ApkCheckSpec;
      final g = playApkCheck(e, spec);
      expect(g.fileDeleted, isTrue);
      expect(g.markedRequests, {'sms', 'accessibility'});
      final again = ApkCheckGame.replay(spec, g.log, website: 'mostron.kvola');
      expect(again.finished, isTrue);
      expect(again.vars, g.vars);
    });
  });
}

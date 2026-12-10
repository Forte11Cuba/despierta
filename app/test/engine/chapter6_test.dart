// Capítulo 6 en el motor ("La plaza"): el capítulo suelto (Naranjita 1.3 con 7 798 de tu lado y
// Marañón con 500 en fichas), comprar 1 500 en Mostrón (recibes 1 495), vender 5 000 al primer comprador
// (bloqueo retenido, sin liberar, disputa cancelada: los sats nunca salen), vender al segundo
// (liberar: 4 278 en Naranjita), el Historial de TuZona, las cifras de las órdenes y empezar a mitad.

import 'dart:convert';
import 'dart:io';

import 'package:despierta/bitcoin_apps/mostron/mostron_state.dart';
import 'package:despierta/engine/debug_start.dart';
import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/minigames/dispute/dispute_game.dart';
import 'package:despierta/minigames/escrow/escrow_game.dart';
import 'package:despierta/phone/game_controller.dart' show knownChapterFolders;
import 'package:flutter_test/flutter_test.dart';

Chapter loadChapter6() {
  final characters = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
  return parseChapter(
    File('assets/content/chapters/06-the-plaza/script.yaml').readAsStringSync(),
    speakers: characters.keys.toSet(),
    folder: '06-the-plaza',
  );
}

void playEscrow(StoryEngine e) {
  final g = EscrowGame(e.minigame as EscrowSpec);
  var wrongTried = false;
  for (var i = 0; i < 200 && !g.finished; i++) {
    final opts = g.options;
    if (opts != null) {
      // En las preguntas, primero una mala (se vuelve a preguntar) y después la buena.
      final bad = opts.indexWhere((o) => !o.correct);
      final isAsk = g.step!.kind == EscrowStepKind.ask;
      if (isAsk && !wrongTried && bad >= 0) {
        wrongTried = true;
        g.choose(bad);
      } else {
        g.choose(isAsk ? opts.indexWhere((o) => o.correct) : opts.length - 1);
      }
    } else if (g.button == EscrowStepKind.lock) {
      g.lock();
    } else if (g.button == EscrowStepKind.release) {
      g.release();
    } else if (g.button == EscrowStepKind.finish) {
      g.finish();
    } else {
      g.tap();
    }
  }
  expect(g.finished, isTrue);
  // Cinco a Rolando (con brillo) y cinco que volvieron a tu lado.
  expect((g.table.there, g.table.here, g.table.inCan), (5, 5, 0));
  e.completeMinigame();
}

void playDispute(StoryEngine e, {required List<String> attachments}) {
  final g = DisputeGame(e.minigame as DisputeSpec)..start();
  final tries = [...attachments];
  for (var i = 0; i < 200 && !g.finished; i++) {
    if (g.waiting) {
      g.arrive();
    } else if (g.canAttach) {
      final id = tries.removeAt(0);
      g.attach(g.step!.options.indexWhere((o) => o.id == id));
    } else if (g.canWrite) {
      g.write();
    } else if (g.canFinish) {
      g.finish();
    } else {
      g.tap();
    }
    if (g.result != null) e.disputeResult(g.result!);
  }
  expect(g.finished, isTrue);
  e.completeMinigame();
}

/// Lo que haría el jugador con la línea en curso.
void step(StoryEngine e, Set<String> tried) {
  final a = e.pendingAwait;
  final l = e.currentLine;
  if (e.minigame is EscrowSpec) return playEscrow(e);
  if (e.minigame is DisputeSpec) return playDispute(e, attachments: ['comprobante', 'palabras', 'historial']);
  if (e.flashThought != null || (e.aside != null && a == null && l?.choices == null)) return e.advance();
  if (e.banner != null && a?.kind == AwaitKind.notification) return e.tapBanner();
  void home() {
    for (var i = 0; i < 6 && e.screenApp != 'home'; i++) {
      e.goBack();
    }
  }

  void to(String app) {
    if (e.screenApp != app) {
      home();
      e.openApp(app);
    }
  }

  final latest = e.mostron?.ordered.firstOrNull?.order;
  switch (a?.kind) {
    case AwaitKind.app:
      home();
      e.openApp(a!.value!);
      if (a.value == 'mostron' && !(e.mostron?.welcomed ?? false)) e.mostronStart();
    case AwaitKind.install:
      to('apklisto');
      e.install(a!.value!);
      e.installDone();
    case AwaitKind.openOrder:
      to('mostron');
      // La barata no se toma: Mayra lo comenta y se vuelve al libro.
      e.mostronOpenOrder('barata');
      expect(e.aside?.sign, 'mayra');
      e.advance();
      e.advance();
      expect(e.aside, isNull);
      e.mostronOpenOrder(a!.value!);
    case AwaitKind.takeOrder:
      e.mostronTakeOrder(a!.value!);
    case AwaitKind.createInvoice:
      to('naranjita');
      final d = a!.data as CreateInvoiceAwait;
      final inv = e.naranjitaCreateInvoice(d.amount, '')!;
      e.naranjitaCopyInvoice(inv.code);
    case AwaitKind.submitInvoice:
      to('mostron');
      expect(e.mostronSubmitInvoice(latest!, 'lnbcrt-no-vale'), isFalse);
      expect(e.mostronSubmitInvoice(latest, e.clipboard!), isTrue);
    case AwaitKind.pay:
      to('tuzona');
      e.tuzonaTransfer();
      // "A un amigo" es para contactos guardados: sin `friends`, la lista vacía, sin formulario.
      e.tuzonaToFriend();
      expect(e.tuzonaPage, TzPage.friends);
      expect(e.hint, isNotNull, reason: 'La pista de la lista vacía');
      e.tuzonaBack();
      e.tuzonaToCard();
      expect(e.tuzonaEnterCard('0000 0000 0000 4821'), isFalse);
      expect(e.tuzonaEnterCard(e.transfer!.card!), isTrue);
      expect(e.tuzonaPage, TzPage.form);
      // El formulario lo rellena el jugador: tarjeta e importe exactos, o no se envía.
      final card = e.transfer!.card!;
      expect(e.payTyped(card: '0000 0000 0000 4821', amount: '770'), TzField.card);
      expect(e.payTyped(card: card, amount: ''), TzField.amount);
      expect(e.payTyped(card: card, amount: '700'), TzField.amount);
      expect(e.loading, isFalse);
      expect(e.payTyped(card: card, amount: e.transferAmount!, note: 'Pago'), isNull);
      expect(e.loadingDuration, const Duration(seconds: 1));
      e.loadingDone();
      // Como EnZona: tras "Transferencia realizada", los Detalles de la transferencia.
      expect(e.tuzonaPage, TzPage.details);
      expect(e.tuzonaDetail?.op, e.transfer!.op);
    case AwaitKind.fiatSent:
      to('mostron');
      e.mostronFiatSent(latest!);
    case AwaitKind.rate:
      to('mostron');
      e.mostronRate(latest!, 5);
    case AwaitKind.createOrder:
      to('mostron');
      expect(e.mostronCreateOrder('buy', 5000), isFalse);
      expect(e.mostronCreateOrder('sell', 5000), isTrue);
    case AwaitKind.lock:
      to('mostron');
      e.mostronOpenWallet(latest!);
      expect(e.screenApp, 'naranjita');
      expect(e.naranjitaPayInvoice(e.naranjitaOpenCode!), isNull);
    case AwaitKind.releaseAttempt || AwaitKind.release:
      to('mostron');
      e.mostronRelease(latest!, confirm: true);
    case AwaitKind.tuzonaMovements:
      to('tuzona');
      e.tuzonaTransfer();
      e.tuzonaOpenHistory();
    case null || AwaitKind.tap:
      if (l?.choices != null) {
        final key = '${e.scene.id}/${l!.id}';
        e.choose(tried.add(key) ? 0 : l.choices!.length - 1);
      } else {
        if (!e.atStory && e.storyApp != null) to(e.storyApp!);
        e.advance();
      }
    default:
      fail('Sin acción para ${a?.kind} en ${e.scene.id}/${l?.id}');
  }
}

void main() {
  late Chapter ch;
  setUpAll(() => ch = loadChapter6());

  test('el capítulo 6 entero, suelto', () {
    final e = StoryEngine(chapter: ch)..start();
    final w = e.naranjita!;
    // `fallback`: Naranjita 1.3 con 7 798 de tu lado del canal de 9 800 y Marañón con 500 en fichas.
    expect((w.version, w.lightning.sendable, w.lightning.receivable), ('1.3', 7798, 2002));
    expect(e.maranon!.balance('la-esquina'), 500);
    final tried = <String>{};
    final seen = <String, Object?>{};
    for (var i = 0; i < 2000 && e.phase != Phase.ended; i++) {
      final where = '${e.scene.id}/${e.currentLine?.id}';
      if (where == 's3-comprar/t5') seen['t5'] = e.text(e.currentLine!.text!);
      // La seña de las pistas (`hint_sign`): Mayra, salvo `none` en la línea y en la disputa.
      if (where == 's4-tarde/x1') seen['sign-x1'] = e.hintSign;
      if (where == 's3-pagar/l1') seen['sign-pay'] = e.hintSign;
      if (e.minigame is EscrowSpec) seen['sign-lata'] = e.hintSign;
      if (e.minigame is DisputeSpec) seen['sign-pruebas'] = e.hintSign;
      if (where == 's4-tarde/o6') seen['locked'] = (w.lightning.sendable, w.lightning.held);
      if (where == 's4-tarde/z3') seen['history4'] = e.tuzonaHistory.map((x) => x.amount).toList();
      if (where == 's4-tarde/s5') {
        final m = e.tradeMessages('venta1').firstWhere((m) => m.receipt != null);
        seen['receipt'] = (m.receiptCup, m.receipt!.op);
      }
      step(e, tried);
    }
    expect(e.phase, Phase.ended);
    expect(seen['t5'], contains('2093'));
    expect(seen['sign-pay'], 'mayra');
    expect(seen['sign-lata'], 'mayra');
    expect(seen.containsKey('sign-x1'), isTrue);
    expect(seen['sign-x1'], isNull, reason: '`hint_sign: none` en la línea');
    expect(seen.containsKey('sign-pruebas'), isTrue);
    expect(seen['sign-pruebas'], isNull, reason: 'Las pistas de `type: dispute`, siempre sin seña');
    expect(seen['locked'], (4278, 5015));
    expect(seen['history4'], [-770, -250, -480]);
    expect(seen['receipt'], (2580, 'TZ8821D3467'));
    // Al final: 4 278 en Naranjita, 5 522 de hueco y las 500 fichas sin tocar.
    expect((w.lightning.sendable, w.lightning.receivable, w.lightning.held), (4278, 5522, 0));
    expect(e.maranon!.balance('la-esquina'), 500);
    final m = e.mostron!;
    expect(m.trade('tocororo')!.status, TradeStatus.success);
    expect(m.trade('tocororo')!.stars, 5);
    expect(m.trade('venta1')!.status, TradeStatus.canceledByAdmin);
    expect(m.trade('venta2')!.status, TradeStatus.success);
    // Los pagos retenidos: uno cancelado (no salió) y uno pagado.
    final holds = w.lightning.payments.where((p) => p.hold != null).map((p) => p.hold).toList();
    expect(holds, ['canceled', 'paid']);
    expect(e.state.vars['quehay_tentado'], 1);
    expect(e.state.vars['casi_libera'], 1);
    // Historial: el pago a Tocororo, el ingreso del segundo comprador y la salida a la abuela.
    final h = e.state.tuzona!.entries;
    expect(
      [for (final x in h) (x.amount, x.op)],
      [(-770, 'TZ8790A5512'), (2580, 'TZ8823F0951'), (-2580, 'TZ8824H2210')],
    );
    expect(h.first.card, '0000000000002093');
    expect(h[1].card, isNull, reason: 'Un ingreso no lleva datos de quien paga');
    expect(e.state.momentId, '2026-03-compra');
  });

  test('calificar antes de que el guion lo pida no deja la historia parada (revisión del cap. 6, 1)', () {
    final e = StoryEngine(chapter: ch)..start();
    final tried = <String>{};
    // Hasta que se completa la compra (Tocororo libera), antes de la línea `await: rate`.
    for (var i = 0; i < 2000 && e.trade('tocororo')?.status != TradeStatus.success; i++) {
      step(e, tried);
    }
    expect(e.trade('tocororo')!.status, TradeStatus.success);
    expect(e.awaits(AwaitKind.rate), isFalse);
    // La tarjeta de calificar ya está a la vista: el jugador califica antes de tiempo.
    if (e.screenApp != 'mostron') {
      for (var i = 0; i < 6 && e.screenApp != 'home'; i++) {
        e.goBack();
      }
      e.openApp('mostron');
    }
    e.mostronRate('tocororo', 5);
    expect(e.trade('tocororo')!.stars, 5);
    // La historia sigue hasta E4 sin volver a pedir la calificación.
    for (var i = 0; i < 200 && e.scene.id == 's3-recibido'; i++) {
      expect(e.awaits(AwaitKind.rate), isFalse, reason: 'Ya calificó: `rate` se cumple solo');
      step(e, tried);
    }
    expect(e.scene.id, isNot('s3-recibido'));
  });

  test('Mayra da las pistas (`hint_sign`) y es la árbitra de la disputa (`arbiter`)', () {
    expect(ch.hintSign, 'mayra');
    final d = ch.minigames['pruebas'] as DisputeSpec;
    expect(d.arbiterSign, 'mayra');
    expect(d.arbiterName, isNotNull);
  });

  test('las cifras de las órdenes siguen el mes', () {
    final e = StoryEngine(chapter: ch)..start();
    String plain(String x) => x.replaceAll(' ', ' ');
    expect(plain(e.cupText('tocororo')), '770 CUP');
    expect(plain(e.cupText('barata')), '480 – 1 450 CUP');
    e.state.momentId = '2026-09-venta';
    expect(plain(e.cupText('venta1')), '3 650 CUP');
    expect(plain(e.fill('Son {cup:tocororo}')), 'Son 1 100 CUP');
  });

  /// Todos los capítulos hasta el 6, como los carga la app.
  List<Chapter> all() {
    final characters = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
    return [
      for (final f in knownChapterFolders)
        parseChapter(
          File('assets/content/chapters/$f/script.yaml').readAsStringSync(),
          questionsYaml: File('assets/content/chapters/$f/questions.yaml').existsSync()
              ? File('assets/content/chapters/$f/questions.yaml').readAsStringSync()
              : null,
          speakers: characters.keys.toSet(),
          folder: f,
        ),
    ];
  }

  test('empezar en s4-tarde y en s6-venta (depuración)', () {
    final chapters = all();
    ch = chapters.last;
    final s4 = debugStateAt(chapters, ch, 's4-tarde')!;
    expect(s4.naranjita!.lightning.sendable, 9293);
    expect(s4.mostron!.trade('tocororo')!.status, TradeStatus.success);
    expect(s4.tuzona!.entries.single.amount, -770);
    expect(s4.momentId, '2026-03-compra');
    final s6 = debugStateAt(chapters, ch, 's6-venta')!;
    expect(s6.naranjita!.lightning.sendable, 9293);
    expect(s6.mostron!.trade('venta1')!.status, TradeStatus.canceledByAdmin);
  });

  test('Mostrón y el Historial se guardan y se retoman', () {
    final chapters = all();
    ch = chapters.last;
    final st = debugStateAt(chapters, ch, 's6-venta')!;
    final back = GameState.fromJson(st.toJson(), ch)!;
    expect(back.mostron!.trade('venta1')!.status, TradeStatus.canceledByAdmin);
    expect(back.tuzona!.entries.single.op, 'TZ8790A5512');
    expect(back.naranjita!.lightning.payments.where((p) => p.hold == 'canceled'), hasLength(1));
  });

  test('una partida guardada en s7-faro (antes de quitar a Faro) retoma en s7-noche y llega al final', () {
    final chapters = all();
    ch = chapters.last;
    final st = debugStateAt(chapters, ch, 's7-noche')!;
    final old = jsonDecode(jsonEncode(st.toJson())) as Map<String, Object?>
      ..['scene'] = 's7-faro'
      ..['objective'] = 's7-faro/f1'
      ..['seen'] = [...(st.toJson()['seen'] as List), 's7-faro'];
    final back = GameState.fromJson(old, ch)!;
    expect(back.sceneId, 's7-noche');
    expect(back.objectiveLine, isNull, reason: 'La línea guardada ya no existe');
    expect(back.naranjita!.lightning.sendable, st.naranjita!.lightning.sendable);
    final e = StoryEngine(chapter: ch, state: back)..start();
    expect(e.scene.id, 's7-noche');
    expect(e.currentLine?.id, isNotNull);
    final tried = <String>{};
    for (var i = 0; i < 500 && e.phase != Phase.ended; i++) {
      step(e, tried);
    }
    expect(e.phase, Phase.ended);
  });

  test('una partida en una escena que ya no existe retoma al principio del capítulo, no en el Prólogo', () {
    final old = GameState.start(ch).toJson()..['scene'] = 's9-no-existe';
    final back = GameState.fromJson(jsonDecode(jsonEncode(old)) as Map<String, Object?>, ch)!;
    expect(back.sceneId, ch.scenes.first.id);
    // Un guardado de otro capítulo sigue sin valer.
    expect(GameState.fromJson(old..['chapter'] = 'otro', ch), isNull);
  });
}

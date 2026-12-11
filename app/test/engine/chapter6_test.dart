// Capítulo 6 en el motor ("Timbiriche"): el capítulo suelto (Naranjita 1.3 con 7 798 de tu lado y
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
import 'package:despierta/phone/ui_strings.dart';
import 'package:despierta/phone/game_controller.dart' show knownChapterFolders;
import 'package:despierta/bitcoin_apps/maranon/maranon_state.dart' show powersOfTwo;
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/sites.dart';

Chapter loadChapter6() {
  final characters = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
  return parseChapter(
    File('assets/content/chapters/06-the-plaza/script.yaml').readAsStringSync(),
    speakers: characters.keys.toSet(),
    folder: '06-the-plaza',
    sites: contentSites,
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
    expect(
      g.table.here + g.table.inCan + g.table.there,
      g.spec.goodsCount,
      reason: 'Nunca puede haber dos grupos de frijoles a la vez',
    );
  }
  expect(g.finished, isTrue);
  expect(g.resetCount, 1);
  // Los mismos 5 frijoles regresan de Rolando a la lata y vuelven al jugador al cancelarse.
  expect((g.table.there, g.table.here, g.table.inCan), (0, 5, 0));
  e.completeMinigame();
}

void playDispute(StoryEngine e, {required List<String> attachments}) {
  final g = DisputeGame(e.minigame as DisputeSpec)..start();
  final tries = [...attachments];
  for (var i = 0; i < 200 && !g.finished; i++) {
    if (g.waiting) {
      g.arrive();
    } else if (g.canShareKey) {
      // Primero Cancelar (el pensamiento `refuse`), después Compartir.
      g.log.contains('nokey') ? g.shareKey() : g.refuseKey();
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

/// E6b: cómo crea y manda el jugador su dirección Lightning (el apodo o su nombre; Copiar y Pegar,
/// o Compartir).
bool useNickname = true;
bool useShare = false;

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
      // Tras actualizar Naranjita, sus Novedades → Seguir.
      if (a.value == 'naranjita' && (e.naranjita?.whatsNewPending ?? false)) e.naranjitaContinue();
    case AwaitKind.chooseNode:
      to('mostron');
      expect(e.mostronNeedsNode, isTrue);
      // Otro nodo: sus líneas (Mayra al lado o un pensamiento) y se vuelve a la lista, sin castigo.
      final other = e.nodePicker!.nodes.firstWhere((n) => n.refuse.isNotEmpty);
      expect(e.mostronNodeOk(other.id), isFalse);
      e.mostronChooseNode(other.id);
      expect(e.aside != null || e.flashThought != null, isTrue);
      while (e.aside != null || e.flashThought != null) {
        e.advance();
      }
      expect(e.mostronNeedsNode, isTrue);
      e.mostronChooseNode(a!.value!);
      expect(e.mostronNeedsNode, isFalse);
      expect(e.mostronNode, a.value);
    case AwaitKind.update:
      to('apklisto');
      expect(e.update(a!.value!), isTrue);
      e.installDone();
    case AwaitKind.createLnAddress:
      to('naranjita');
      expect(e.naranjitaCreateLnAddress(nickname: useNickname), isNotNull);
    case AwaitKind.copyLnAddress:
      to('naranjita');
      if (useShare) {
        final carmen = e.shareTargets
            .firstWhere((t) => t.app == 'teveotodus')
            .chats
            .firstWhere((c) => e.conversationTitle(c) == 'Tía Carmen');
        // Susurro sale en la hoja, pero no se abre en este capítulo.
        final sus = e.shareTargets.where((t) => t.app == 'susurro').firstOrNull;
        if (sus != null && sus.chats.isNotEmpty) expect(e.shareTo(sus.chats.first.key, 'x'), isFalse);
        expect(e.shareTo(carmen.key, e.naranjita!.lnAddress!), isTrue);
      } else {
        e.naranjitaCopyLnAddress();
      }
    case AwaitKind.paste:
      if (e.screenApp != 'teveotodus') to('teveotodus');
      if (e.openChatKey != e.pasteChat) e.openChat(e.pasteChat!);
      e.paste();
    case AwaitKind.send:
      e.send();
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
      final sats = e.orderSats(e.mostronFormOrder!.id)!;
      expect(e.mostronCreateOrder('buy', sats), isFalse);
      expect(e.mostronCreateOrder('sell', sats), isTrue);
      // Tras publicar, vuelve al Libro y llega la notificación antes de entrar a Bloquear tus sats.
      expect(e.mostronPage, 'book');
      expect(e.banner?.app, 'mostron');
    case AwaitKind.lock:
      to('mostron');
      e.mostronCopyHoldInvoice(latest!);
      expect(e.holdInvoiceCopied, isTrue);
      expect(e.suggestsBack, isTrue);
      to('naranjita');
      expect(e.naranjitaPayInvoice(e.clipboard!), isNull);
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
    expect(seen['locked'], (4424, 4869), reason: 'Marzo: 4 854 + 15 de comisión');
    expect(seen['history4'], [-770, -250, -480]);
    expect(seen['receipt'], (2500, 'TZ8821D3467'));
    // Al final (marzo): Tía Carmen repone lo bloqueado a la dirección (E6b): 4 424 + 4 869 = 9 293 y
    // 507 de hueco; las 500 fichas sin tocar.
    expect((w.lightning.sendable, w.lightning.receivable, w.lightning.held), (9293, 507, 0));
    expect(w.version, '1.4');
    expect(w.lnAddress, '${e.lnAddressOptions.nickname!}@naranjita.kvola');
    final toAddr = w.lightning.payments.where((p) => p.toAddress).toList();
    expect([for (final p in toAddr) (p.sats, p.incoming)], [(4869, true)]);
    expect(e.maranon!.balance('la-esquina'), 500);
    final m = e.mostron!;
    expect(m.trade('tocororo')!.status, TradeStatus.success);
    expect(m.trade('tocororo')!.stars, 5);
    expect(m.trade('venta1')!.status, TradeStatus.canceledByAdmin);
    expect(m.trade('venta2')!.status, TradeStatus.success);
    // Los pagos retenidos: uno cancelado (no salió) y uno pagado.
    final holds = w.lightning.payments.where((p) => p.hold != null).map((p) => p.hold).toList();
    expect(holds, ['canceled', 'paid']);
    expect(e.state.vars['salir_tentado'], 1);
    expect(e.state.vars['casi_libera'], 1);
    // Historial: el pago a Tocororo, el ingreso del segundo comprador y la salida a la abuela.
    final h = e.state.tuzona!.entries;
    expect(
      [for (final x in h) (x.amount, x.op)],
      [(-770, 'TZ8790A5512'), (2500, 'TZ8823F0951'), (-2500, 'TZ8824H2210')],
    );
    expect(h.first.card, '0000000000002093');
    expect(h[1].card, isNull, reason: 'Un ingreso no lleva datos de quien paga');
    expect(e.state.momentId, '2026-03-compra');
  });

  // El capítulo entero en junio y septiembre (`salto` heredado): lo bloqueado y lo que queda salen
  // de los sats del mes.
  for (final (salto, lock) in const [(1, 4250), (2, 3435)]) {
    test('el capítulo 6 entero con salto $salto: se bloquean $lock', () {
      final e = StoryEngine(chapter: ch, state: GameState.start(ch)..vars['salto'] = salto)..start();
      final w = e.naranjita!;
      final tried = <String>{};
      (int, int)? locked;
      for (var i = 0; i < 2000 && e.phase != Phase.ended; i++) {
        if ('${e.scene.id}/${e.currentLine?.id}' == 's4-tarde/o6') locked = (w.lightning.sendable, w.lightning.held);
        step(e, tried);
      }
      expect(e.phase, Phase.ended);
      expect(locked, (9293 - lock, lock));
      // Tía Carmen repone lo bloqueado a la dirección (E6b): el capítulo acaba en 9 293 / 507 cualquier mes.
      expect((w.lightning.sendable, w.lightning.receivable, w.lightning.held), (9293, 507, 0));
      expect(w.lightning.payments.where((p) => p.toAddress).single.sats, lock);
    });
  }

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

  test('Elige tu nodo: solo el de mostron.node se queda; los demás, sus líneas o un pensamiento', () {
    final e = StoryEngine(chapter: ch)..start();
    final tried = <String>{};
    for (var i = 0; i < 400 && !e.awaits(AwaitKind.chooseNode); i++) {
      step(e, tried);
    }
    expect(e.awaits(AwaitKind.chooseNode), isTrue);
    expect(e.screenApp, 'mostron');
    expect(e.mostronNeedsNode, isTrue);
    final p = e.nodePicker!;
    final inUse = p.nodes.singleWhere((n) => n.name == ch.mostron!.node);
    expect(inUse.refuse, isEmpty);
    expect(e.pendingAwait!.value, inUse.id);
    // Uno con pensamiento (`{thought: true, text}`), si lo hay: sale la nube y sigue en la lista.
    final withThought = p.nodes.where((n) => n.refuse.any((r) => r.sign.isEmpty)).firstOrNull;
    if (withThought != null) {
      e.mostronChooseNode(withThought.id);
      expect(e.flashThought, isNotNull);
      e.advance();
      expect(e.mostronNeedsNode, isTrue);
    }
    // "Agregar nodo propio": al cerrarlo, su pensamiento; no cambia nada.
    e.mostronCustomNodeClosed();
    expect(e.flashThought, isNotNull);
    e.advance();
    e.mostronChooseNode(inUse.id);
    expect((e.mostronNeedsNode, e.mostronNode, e.awaits(AwaitKind.chooseNode)), (false, inUse.id, false));
    // Ajustes › Nodo: elegir otro deja `stay_thought` y sigue en el mismo.
    final other = p.nodes.firstWhere((n) => n.id != inUse.id);
    e.mostronChooseNode(other.id);
    expect(e.flashThought, isNotNull);
    expect(e.mostronNode, inUse.id);
    // Se guarda y se retoma.
    final back = GameState.fromJson(jsonDecode(jsonEncode(e.state.toJson())) as Map<String, Object?>, ch)!;
    expect(back.mostron!.node, inUse.id);
  });

  test('Mayra da las pistas (`hint_sign`); el árbitro de la disputa es anónimo y sin seña', () {
    expect(ch.hintSign, 'mayra');
    final d = ch.minigames['pruebas'] as DisputeSpec;
    expect(d.arbiterSign, isNull);
    expect(d.arbiterName, isNull);
  });

  test('las cifras de las órdenes siguen el mes', () {
    final e = StoryEngine(chapter: ch)..start();
    String plain(String x) => x.replaceAll(' ', ' ');
    expect(plain(e.cupText('tocororo')), '770 CUP');
    expect(plain(e.cupText('barata')), '480 – 1 450 CUP');
    e.state.momentId = '2026-09-venta';
    expect(plain(e.cupText('venta1')), '2 500 CUP', reason: 'Pesos fijos: los mismos todos los meses');
    expect(plain(e.fill('Son {cup:tocororo}')), 'Son 1 100 CUP');
  });

  // Órdenes de pesos fijos (`fixed_cup: 2500`): sats = round(2 500 / (usd_btc / 1e8 × tasa)) y lo
  // bloqueado, más la media comisión (0,3 %). Las mismas cifras que `sats_for` de lint-content.
  for (final (moment, sats, lock, receive) in const [
    ('2026-03-venta', 4854, 4869, 4839),
    ('2026-06-venta', 4237, 4250, 4224),
    ('2026-09-venta', 3425, 3435, 3415),
  ]) {
    test('pesos fijos en $moment: $sats sats, se bloquean $lock', () {
      final e = StoryEngine(chapter: ch)..start();
      String plain(String x) => x.replaceAll('\u00A0', ' ');
      e.state.momentId = moment;
      for (final id in ['venta1', 'venta2']) {
        expect(ch.mostron!.order(id)!.fixedCup, 2500);
        expect(ch.mostron!.order(id)!.fixedSats, isNull);
        expect(e.orderSats(id), sats);
        expect(e.mostronLock(id), lock);
        expect(e.mostronReceive(id), receive);
        expect(plain(e.cupText(id)), '2 500 CUP');
      }
      // El mes sin sufijo (o el de otro capítulo) da la misma tasa.
      e.state.momentId = moment.substring(0, 7);
      expect(e.orderSats('venta1'), sats);
      expect(
        plain(e.fill('Le vendes {sats:venta1} · {lock:venta1} bloqueados')),
        plain('Le vendes ${UiStrings.sats(sats)} · ${UiStrings.sats(lock)} bloqueados'),
      );
      // La compra de sats fijos no cambia con el mes.
      expect(e.orderSats('tocororo'), 1500);
    });
  }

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
          sites: contentSites,
        ),
    ];
  }

  test('empezar en s4-tarde y en s6-venta (depuración)', () {
    final chapters = all();
    ch = chapters.firstWhere((c) => c.number == 6);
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
    ch = chapters.firstWhere((c) => c.number == 6);
    final st = debugStateAt(chapters, ch, 's6-venta')!;
    final back = GameState.fromJson(st.toJson(), ch)!;
    expect(back.mostron!.trade('venta1')!.status, TradeStatus.canceledByAdmin);
    expect(back.tuzona!.entries.single.op, 'TZ8790A5512');
    expect(back.naranjita!.lightning.payments.where((p) => p.hold == 'canceled'), hasLength(1));
  });

  test('una partida guardada en s7-faro (antes de quitar a Faro) retoma en s7-noche y llega al final', () {
    final chapters = all();
    ch = chapters.firstWhere((c) => c.number == 6);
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

  test('en s3-comprar/b3 se resalta el bloque de calificaciones y luego se apaga', () {
    final e = StoryEngine(chapter: ch)..start();
    final tried = <String>{};
    for (var i = 0; i < 500 && !(e.scene.id == 's3-comprar' && e.currentLine?.id == 'b3'); i++) {
      expect(e.highlightOrderRating, isFalse);
      step(e, tried);
    }
    expect(e.scene.id, 's3-comprar');
    expect(e.currentLine?.id, 'b3');
    expect(e.highlightOrderRating, isTrue);
    e.advance();
    expect(e.currentLine?.id, 'b4');
    expect(e.highlightOrderRating, isFalse);
  });

  test('publicar venta1 muestra el Libro con la notificación y solo abre Bloquear tus sats al tocarla', () {
    final chapters = all();
    final c6 = chapters.firstWhere((c) => c.number == 6);
    final st = debugStateAt(chapters, c6, 's4-tarde')!;
    final e = StoryEngine(chapter: c6, state: st)..start();
    final tried = <String>{};
    for (var i = 0; i < 100 && !e.awaits(AwaitKind.createOrder); i++) {
      step(e, tried);
    }
    expect(e.awaits(AwaitKind.createOrder), isTrue);
    expect(e.mostronCreateOrder('sell', 5000), isFalse, reason: 'Marzo: 4 854 sats, no 5 000');
    expect(e.mostronCreateOrder('sell', 4854), isTrue);
    expect(e.mostronPage, 'book');
    expect(e.banner?.app, 'mostron');
    expect(e.awaits(AwaitKind.notification), isTrue);
    e.tapBanner();
    expect(e.mostronPage, 'trade');
    expect(e.mostronSel, 'venta1');
  });

  // Bug (Linux, 2026-12-10): tocar Fiat enviado antes de pagar en TuZona pasaba la compra a
  // fiat-sent; el botón desaparecía y `s3-recibido/l2` (`await: fiat_sent`) esperaba para siempre.
  test('Fiat enviado antes de pagar en TuZona no cambia nada y la compra sigue (no se bloquea)', () {
    final e = StoryEngine(chapter: ch)..start();
    final tried = <String>{};
    for (var i = 0; i < 2000 && e.trade('tocororo')?.status != TradeStatus.active; i++) {
      step(e, tried);
    }
    expect(e.trade('tocororo')!.status, TradeStatus.active);
    var early = 0;
    for (var i = 0; i < 400 && !e.awaits(AwaitKind.fiatSent); i++) {
      if (e.screenApp == 'mostron' && e.flashThought == null) {
        expect(e.mostronFiatSent('tocororo'), isFalse, reason: '${e.scene.id}/${e.currentLine?.id}');
        expect(e.trade('tocororo')!.status, TradeStatus.active);
        early++;
      }
      step(e, tried);
    }
    expect(early, greaterThan(0));
    expect(e.awaits(AwaitKind.fiatSent), isTrue);
    expect(e.mostronFiatSent('tocororo'), isTrue);
    for (var i = 0; i < 200 && e.scene.id == 's3-recibido'; i++) {
      step(e, tried);
    }
    expect(e.scene.id, isNot('s3-recibido'));
    expect(e.trade('tocororo')!.status, TradeStatus.success);
  });

  /// Confirmar y liberar en cada paso de [scene] desde que la otra parte marca Fiat enviado hasta que
  /// el guion lo pide: Mostrón no libera ni la historia se mueve; después, el capítulo sigue.
  void releaseEarly(String scene, String order) {
    final chapters = all();
    final c6 = chapters.firstWhere((c) => c.number == 6);
    final e = StoryEngine(chapter: c6, state: debugStateAt(chapters, c6, scene)!)..start();
    final tried = <String>{};
    for (var i = 0; i < 400 && e.trade(order)?.status != TradeStatus.fiatSent; i++) {
      step(e, tried);
    }
    expect(e.trade(order)!.status, TradeStatus.fiatSent);
    final held = e.naranjita!.lightning.held;
    var early = 0;
    for (
      var i = 0;
      i < 400 && !e.awaits(AwaitKind.release) && !e.awaits(AwaitKind.releaseAttempt) && e.scene.id == scene;
      i++
    ) {
      final where = '${e.scene.id}/${e.currentLine?.id}';
      if (e.screenApp == 'mostron') {
        expect(e.mostronRelease(order, confirm: true), isFalse, reason: where);
        expect(e.trade(order)!.status, TradeStatus.fiatSent, reason: where);
        expect(e.naranjita!.lightning.held, held, reason: where);
        expect('${e.scene.id}/${e.currentLine?.id}', where);
        early++;
      }
      step(e, tried);
    }
    expect(early, greaterThan(0));
    expect(e.awaits(AwaitKind.release) || e.awaits(AwaitKind.releaseAttempt), isTrue);
    for (var i = 0; i < 400 && e.scene.id == scene; i++) {
      step(e, tried);
    }
    expect(e.scene.id, isNot(scene));
  }

  test(
    'liberar antes de comprobar el banco (sijú-amable) no libera ni bloquea',
    () => releaseEarly('s4-tarde', 'venta1'),
  );
  test(
    'liberar antes de comprobar el banco (zunzún-sereno) no libera ni bloquea',
    () => releaseEarly('s6-venta', 'venta2'),
  );

  test('una partida guardada con la compra ya en fiat-sent (antes del arreglo) no se queda en `await: fiat_sent`', () {
    final e = StoryEngine(chapter: ch)..start();
    final tried = <String>{};
    for (var i = 0; i < 2000 && e.trade('tocororo')?.status != TradeStatus.active; i++) {
      step(e, tried);
    }
    // Lo que dejaba el fallo: la compra en fiat-sent antes de pagar.
    e.trade('tocororo')!.status = TradeStatus.fiatSent;
    for (var i = 0; i < 400 && e.scene.id != 's4-tarde'; i++) {
      expect(e.awaits(AwaitKind.fiatSent), isFalse, reason: '${e.scene.id}/${e.currentLine?.id}');
      step(e, tried);
    }
    expect(e.scene.id, 's4-tarde');
    expect(e.trade('tocororo')!.status, TradeStatus.success);
  });

  // Revisión ronda 3, 12: tras pagar en TuZona y antes de que el guion pida Fiat enviado (el final de
  // s3-pagar), el toque vale; el `await: fiat_sent` se cumple solo y la compra sigue.
  test('Fiat enviado justo después de pagar en TuZona se acepta y la historia no lo vuelve a pedir', () {
    final e = StoryEngine(chapter: ch)..start();
    final tried = <String>{};
    for (var i = 0; i < 2000 && !e.awaits(AwaitKind.pay); i++) {
      step(e, tried);
    }
    expect(e.tuzonaPaidFor('tocororo'), isFalse);
    step(e, tried); // Paga.
    expect(e.tuzonaPaidFor('tocororo'), isTrue);
    expect(e.awaits(AwaitKind.fiatSent), isFalse);
    e.goBack();
    for (var i = 0; i < 6 && e.screenApp != 'home'; i++) {
      e.goBack();
    }
    e.openApp('mostron');
    expect(e.mostronFiatSent('tocororo'), isTrue);
    expect(e.trade('tocororo')!.status, TradeStatus.fiatSent);
    for (var i = 0; i < 400 && e.scene.id != 's4-tarde'; i++) {
      expect(e.awaits(AwaitKind.fiatSent), isFalse, reason: '${e.scene.id}/${e.currentLine?.id}');
      step(e, tried);
    }
    expect(e.scene.id, 's4-tarde');
    expect(e.trade('tocororo')!.status, TradeStatus.success);
  });

  test('una orden de pesos fijos no es "Monto fijo": solo `fixed_sats` lo es', () {
    expect(ch.mostron!.order('venta1')!.fixedSats, isNull);
    expect(ch.mostron!.order('venta1')!.fixed, isTrue);
    expect(ch.mostron!.order('tocororo')!.fixedSats, 1500);
  });

  test('Mostrón con Marañón: la factura para recibir y la retenida al vender, con fichas', () {
    final e = StoryEngine(chapter: ch)..start();
    final w = e.naranjita!, m = e.maranon!;
    m.add('la-esquina', powersOfTwo(8192)); // Fichas de prueba para poder bloquear con ellas.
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

    final tried = <String>{};
    var usedBill = false, usedHold = false;
    int? receive, lockAmount, mrBefore;
    for (var i = 0; i < 2000 && e.phase != Phase.ended; i++) {
      final a = e.pendingAwait;
      final latest = e.mostron?.ordered.firstOrNull?.order;
      if (a?.kind == AwaitKind.submitInvoice && !usedBill && e.flashThought == null && e.aside == null) {
        // Comprar: la factura para recibir es de Marañón (Recibir › Lightning).
        receive = e.mostronReceive(latest!);
        to('maranon');
        final code = e.maranonCreateBill(receive)!;
        e.maranonCopyBill(code);
        to('mostron');
        expect(e.mostronSubmitInvoice(latest, code), isTrue);
        mrBefore = m.balance('la-esquina');
        usedBill = true;
        continue;
      }
      if (a?.kind == AwaitKind.lock && !usedHold && e.flashThought == null && e.aside == null) {
        // Vender: la factura retenida, pagada con fichas desde Marañón; cumple `lock`.
        to('mostron');
        e.mostronCopyHoldInvoice(latest!);
        to('maranon');
        final before = m.balance('la-esquina');
        final p = e.maranonMeltPreview(e.clipboard!)!;
        lockAmount = p.$1 + p.$2;
        expect(e.maranonMelt(e.clipboard!), isTrue);
        expect(m.balance('la-esquina'), before - lockAmount, reason: 'Las fichas quedan pendientes');
        expect(m.held, hasLength(1));
        expect(e.awaits(AwaitKind.lock), isFalse, reason: 'Pagar con Marañón también cumple lock');
        expect(w.lightning.held, 0, reason: 'Naranjita no bloquea nada');
        usedHold = true;
        continue;
      }
      step(e, tried);
    }
    expect(e.phase, Phase.ended);
    expect((usedBill, usedHold), (true, true));
    // La compra llegó a Marañón y no a Naranjita.
    expect(w.lightning.payments.where((x) => x.incoming && x.sats == receive), isEmpty);
    expect(m.held, isEmpty, reason: 'Al liberar, las fichas retenidas se van');
    expect(mrBefore, isNotNull);
    expect(lockAmount, isNotNull);
  });

  test('la factura retenida pagada con fichas: al cancelarse, las fichas vuelven', () {
    final e = StoryEngine(chapter: ch)..start();
    final m = e.maranon!;
    m.add('la-esquina', powersOfTwo(8192));
    final w = e.naranjita!;
    final inv = w.addInvoiceFrom('Mostrón', 1000, 'Mostrón', day: 6, clock: e.state.clock, hold: true);
    e.goBack();
    e.openApp('maranon');
    final before = m.balance('la-esquina');
    expect(e.maranonMelt(inv.code), isTrue);
    expect(m.balance('la-esquina'), lessThan(before));
    // Cancelación (la del árbitro o la de la operación): vuelve todo.
    m.held.forEach((code, b) => m.add(b.mint, b.tokens));
    m.held.clear();
    expect(m.balance('la-esquina'), before);
  });
}

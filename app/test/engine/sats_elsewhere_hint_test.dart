// Juego libre: los sats se pasan sin límite entre Naranjita y Marañón (decidido el 10 dic 2026),
// pero la historia no se atasca. Si la línea espera un pago, un bloqueo o pasar fichas y no
// alcanza porque los sats están en la otra wallet, la pista lo dice; al devolverlos, sigue.

import 'package:despierta/bitcoin_apps/maranon/maranon_state.dart' show powersOfTwo;
import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'chapter5_test.dart' show chapter5Step, loadChapter5;
import 'chapter6_test.dart' as c6;

void _home(StoryEngine e) {
  for (var i = 0; i < 8 && e.screenApp != 'home'; i++) {
    e.goBack();
  }
}

/// Naranjita → Marañón: factura de la mint en Marañón, pagada con Naranjita. Devuelve lo pasado.
int naranjitaToMaranon(StoryEngine e, int sats) {
  _home(e);
  e.openApp('maranon');
  final bill = e.maranonCreateBill(sats);
  expect(bill, isNotNull);
  _home(e);
  e.openApp('naranjita');
  expect(e.naranjitaPayInvoice(bill!), isNull);
  _home(e);
  return sats;
}

/// Marañón → Naranjita: factura de Naranjita pagada con fichas. Pasa lo más que se pueda.
int maranonToNaranjita(StoryEngine e) {
  final m = e.maranon!, w = e.naranjita!, mint = e.maranonMint!;
  for (var x = m.balance(mint).clamp(0, w.lightning.receivable); x > 0; x--) {
    _home(e);
    e.openApp('naranjita');
    final inv = e.naranjitaCreateInvoice(x, 'Pasar')!;
    _home(e);
    e.openApp('maranon');
    if (e.maranonMeltPreview(inv.code) != null && e.maranonMelt(inv.code)) {
      _home(e);
      return x;
    }
  }
  _home(e);
  return 0;
}

void main() {
  test('cap. 6: todo a Marañón antes de bloquear; la pista lo dice y, al devolverlos, la historia sigue', () {
    final ch = c6.loadChapter6();
    final e = StoryEngine(chapter: ch)..start();
    final w = e.naranjita!, m = e.maranon!;
    final tried = <String>{};
    for (var i = 0; i < 2000 && !(e.scene.id == 's4-tarde' && e.currentLine?.id == 'o4'); i++) {
      c6.step(e, tried);
    }
    expect('${e.scene.id}/${e.currentLine?.id}', 's4-tarde/o4');
    final lineHint = ch.scenes.firstWhere((s) => s.id == 's4-tarde').lines.firstWhere((l) => l.id == 'o5').hint!;

    // Justo antes del bloqueo, todo lo de Naranjita pasa a Marañón.
    final total = w.lightning.sendable + m.balance(e.maranonMint!);
    naranjitaToMaranon(e, w.lightning.sendable);
    expect(w.lightning.sendable, 0);
    c6.step(e, tried);
    expect(e.awaits(AwaitKind.lock), isTrue);
    expect(e.hint, UiStrings.hintSatsInMaranon);
    final keyMoved = e.hintKey;

    // Pagar la factura retenida con Naranjita no se puede: no alcanza.
    final t = e.mostron!.ordered.first.order;
    e.openApp('mostron');
    e.mostronCopyHoldInvoice(t);
    _home(e);
    e.openApp('naranjita');
    expect(e.naranjitaPayInvoice(e.clipboard!), isNotNull);
    expect(e.awaits(AwaitKind.lock), isTrue);

    // Los devuelve: la pista vuelve a ser la de la línea (y el globo se reinicia).
    expect(maranonToNaranjita(e), greaterThan(4869));
    expect(e.hint, e.text(lineHint));
    expect(e.hintKey, isNot(keyMoved));
    expect(w.lightning.sendable + m.balance(e.maranonMint!), lessThanOrEqualTo(total), reason: 'No aparecen sats');

    // La historia sigue hasta el final.
    for (var i = 0; i < 2000 && e.phase != Phase.ended; i++) {
      c6.step(e, tried);
    }
    expect(e.phase, Phase.ended);
  });

  test('cap. 5: las fichas en Naranjita antes de pasar 500; la pista lo dice y, al devolverlas, sigue', () {
    final ch = loadChapter5();
    final e = StoryEngine(chapter: ch, state: GameState.start(ch))..start();
    final w = e.naranjita!;
    for (var i = 0; i < 3000 && !e.awaits(AwaitKind.meltQuote); i++) {
      chapter5Step(e);
    }
    expect(e.awaits(AwaitKind.meltQuote), isTrue);
    final m = e.maranon!, mint = e.maranonMint!;
    expect(m.balance(mint), greaterThanOrEqualTo(500));

    // Todas las fichas a Naranjita: Marañón no puede cotizar 500.
    expect(maranonToNaranjita(e), greaterThan(0));
    expect(m.balance(mint), lessThan(500));
    expect(e.hint, UiStrings.hintSatsInNaranjita);
    _home(e);
    e.openApp('maranon');
    expect(e.maranonMeltQuote(500), isNull);
    expect(e.awaits(AwaitKind.meltQuote), isTrue);

    // Vuelven a Marañón (como fichas nuevas, no las del guion): la pista normal y la historia sigue.
    naranjitaToMaranon(e, 600);
    expect(e.hint, isNot(UiStrings.hintSatsInNaranjita));
    final before = w.lightning.sendable;
    for (var i = 0; i < 3000 && e.phase == Phase.story; i++) {
      chapter5Step(e);
    }
    expect(e.phase, isNot(Phase.story));
    expect(w.lightning.sendable, before + 498, reason: 'El melt del guion sale con las fichas que hay');
  });

  test('si Naranjita tiene de sobra, la pista es la de la línea', () {
    final ch = c6.loadChapter6();
    final e = StoryEngine(chapter: ch)..start();
    final tried = <String>{};
    for (var i = 0; i < 2000 && !e.awaits(AwaitKind.lock); i++) {
      c6.step(e, tried);
    }
    expect(e.hint, isNot(UiStrings.hintSatsInMaranon), reason: 'Naranjita tiene de sobra');
  });

  test('{fichas} y {hueco}: en una partida normal, las mismas cifras que antes (500, 2 002)', () {
    final ch5 = loadChapter5();
    final e5 = StoryEngine(chapter: ch5, state: GameState.start(ch5))..start();
    final seen = <String, String>{};
    for (var i = 0; i < 3000 && e5.phase == Phase.story; i++) {
      final where = '${e5.scene.id}/${e5.currentLine?.id}';
      if (where == 's4-pasar/l11' || where == 's6-faro/k2') seen[where] = e5.text(e5.currentLine!.text!);
      chapter5Step(e5);
    }
    expect(seen['s4-pasar/l11'], 'En fichas, 500. Lo del pan.');
    expect(seen['s6-faro/k2'], 'Ahí siguen. 500 en La Esquina, para el pan. Y los otros 498, ya en Naranjita.');

    final ch6 = c6.loadChapter6();
    final e6 = StoryEngine(chapter: ch6)..start();
    final tried = <String>{};
    String? b4;
    for (var i = 0; i < 2000 && e6.phase != Phase.ended; i++) {
      if ('${e6.scene.id}/${e6.currentLine?.id}' == 's3-comprar/b4') b4 = e6.text(e6.currentLine!.text!);
      c6.step(e6, tried);
    }
    expect(b4, keepNumbersTogether('Mi cubo tiene hueco para 2 002. Caben.'));
    expect(b4, contains('2 002'), reason: 'Con el espacio de miles que no parte la línea');
  });

  test('cap. 5: las fichas a Naranjita antes del apagón; la historia espera y "La cuadra" no crea sats', () {
    final ch = loadChapter5();
    final e = StoryEngine(chapter: ch, state: GameState.start(ch))..start();
    final w = e.naranjita!;
    for (var i = 0; i < 3000 && '${e.scene.id}/${e.currentLine?.id}' != 's2-maranon/g2'; i++) {
      chapter5Step(e);
    }
    final m = e.maranon!, mint = e.maranonMint!;
    expect(m.balance(mint), 2500);
    // Todas las fichas a Naranjita (2 498 y 2 de comisión).
    expect(maranonToNaranjita(e), 2498);
    for (var i = 0; i < 200 && !e.awaits(AwaitKind.haveTokens); i++) {
      if (!e.atStory && e.storyApp != null) {
        _home(e);
        e.openApp(e.storyApp!);
      }
      chapter5Step(e);
    }
    // Antes de que se vayan los datos, la historia espera las fichas.
    expect(e.awaits(AwaitKind.haveTokens), isTrue);
    expect(e.offline, isFalse);
    expect(e.hint, UiStrings.hintSatsInNaranjita);
    // Vuelven en dos veces (otras fichas que las de la carga): con la primera, aún no.
    naranjitaToMaranon(e, 2000);
    expect(e.awaits(AwaitKind.haveTokens), isTrue);
    naranjitaToMaranon(e, 500);
    expect(e.awaits(AwaitKind.haveTokens), isFalse);
    expect(m.of(mint), [...powersOfTwo(2000), ...powersOfTwo(500)]);
    for (var i = 0; i < 3000 && e.phase == Phase.story; i++) {
      if (!e.atStory && e.storyApp != null && (e.pendingAwait == null || e.pendingAwait!.kind == AwaitKind.tap)) {
        _home(e);
        e.openApp(e.storyApp!);
      }
      chapter5Step(e);
    }
    expect(e.phase, isNot(Phase.story));
    // Partida normal: 7 798 + 500 = 8 298. Aquí, 2 menos (la comisión de pasar las fichas); antes
    // de este arreglo, "La cuadra" volvía a dar las 2 500 y acababa en 8 296 + 500.
    expect(w.lightning.sendable + m.balance(mint), 8296);
  });

  test('cap. 6: sin hueco en Naranjita para el cobro de la tía, la historia espera; "Recibidos" no miente', () {
    final ch = c6.loadChapter6();
    final e = StoryEngine(chapter: ch)..start();
    final w = e.naranjita!;
    final tried = <String>{};
    for (var i = 0; i < 2000 && '${e.scene.id}/${e.currentLine?.id}' != 's6-direccion/c2'; i++) {
      c6.step(e, tried);
    }
    // Más fichas (como si hubiera comprado en Mostrón con una factura de Marañón) y todas a Naranjita.
    final m = e.maranon!, mint = e.maranonMint!;
    m.add(mint, powersOfTwo(1500));
    expect(maranonToNaranjita(e), 2000);
    for (var i = 0; i < 400 && !e.awaits(AwaitKind.haveRoom); i++) {
      if (!e.atStory && e.storyApp != null && (e.pendingAwait == null || e.pendingAwait!.kind == AwaitKind.tap)) {
        _home(e);
        e.openApp(e.storyApp!);
      }
      c6.step(e, tried);
    }
    expect(e.awaits(AwaitKind.haveRoom), isTrue);
    final lock = e.mostronLock('venta2');
    expect(w.lightning.receivable, lessThan(lock));
    expect(e.hint, UiStrings.hintNoRoomInNaranjita);
    // Pasa a Marañón lo justo para que quepa: la historia sigue y el cobro entra.
    naranjitaToMaranon(e, lock - w.lightning.receivable);
    expect(e.awaits(AwaitKind.haveRoom), isFalse);
    for (var i = 0; i < 400 && e.phase != Phase.ended; i++) {
      c6.step(e, tried);
    }
    expect(e.phase, Phase.ended);
    expect(w.lightning.payments.where((p) => p.toAddress).single.sats, lock);
  });
}

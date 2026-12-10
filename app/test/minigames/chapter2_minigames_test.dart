import 'dart:io';

// Lógica de los minijuegos del capítulo 2: el libro de todos (ledger) y minar con dados (dice).

import 'package:despierta/minigames/dice/dice_game.dart';
import 'package:despierta/minigames/ledger/ledger_game.dart';
import 'package:despierta/minigames/table/table_stage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/chapter2_fixture.dart';

LedgerSpec ledgerSpec() => loadCh2Fixture().minigames['ledger']! as LedgerSpec;
DiceSpec diceSpec() => loadCh2Fixture().minigames['dice']! as DiceSpec;

/// Juega la ronda en curso hasta abrir la página.
void rollAll(DiceGame g) {
  while (g.waiting == 'roll') {
    g.roll();
  }
}

void main() {
  group('el libro de todos', () {
    test('cuentas: anotar mueve los puntos y el total sigue en 150; nunca se pierde', () {
      final g = LedgerGame(ledgerSpec());
      expect(g.total, 150);
      g.tap(); // say
      // Rolando tiene 40: le alcanza. "No le alcanza" es un error que solo enseña su texto.
      g.reject();
      expect(g.feedback?.name, 'mayra');
      expect(g.step, 1);
      g.record();
      expect(g.accounts['rolando'], 30);
      expect(g.accounts['mayra'], 40);
      expect(g.lines.single.line.toString(), 'Rolando paga 10 a Mayra');
      for (final n in g.notebooks.values) {
        expect(n.single.line.toString(), 'Rolando paga 10 a Mayra');
      }
      // Mercy tiene 30 y paga 50: Anotar no se acepta.
      g.record();
      expect(g.feedback, isNotNull);
      expect(g.accounts['mercy'], 30);
      g.reject();
      expect(g.lines, hasLength(1)); // La rechazada no se escribe.
      g.tap(); // say de Mercy
      g.record(); // Mayra → tú 20
      expect(g.accounts['tu'], 20);
      expect(g.total, 150);
    });

    test('doble gasto: "los dos" no se acepta; elegir uno reparte los cuadernos dos y dos', () {
      final g = LedgerGame(ledgerSpec());
      g
        ..tap()
        ..record()
        ..reject()
        ..tap()
        ..record();
      expect(g.current!.kind, LedgerStepKind.doubleSpend);
      g.choose(2);
      expect(g.feedback?.text.toString(), contains('para los dos'));
      expect(g.accounts['yosvany'], 50);
      expect(g.splitShown, isFalse);
      g.choose(0); // el de Mercy
      expect(g.accounts['yosvany'], 10);
      expect(g.accounts['mercy'], 70);
      expect(g.accounts['rolando'], 30);
      expect(g.splitShown, isTrue);
      expect(g.matches('mercy'), isTrue);
      expect(g.matches('yosvany'), isTrue);
      expect(g.matches('rolando'), isFalse);
      expect(g.matches('mayra'), isFalse);
      g.tap(); // tras el reparto
      g.tap(); // say
      expect(g.hintKey, 'finish');
      g.finish();
      expect(g.finished, isTrue);
    });
  });

  group('minar con dados', () {
    test('el premio se parte a la mitad sin redondear y el total se acerca a 400 sin llegar', () {
      final r = diceSpec().rule;
      expect(
        [
          for (final p in [1, 4, 5, 8, 9, 12, 13, 17, 21]) r.rewardFor(p),
        ],
        [50, 50, 25, 25, 12.5, 12.5, 6.25, 3.125, 1.5625],
      );
      expect(r.limit, 400);
      expect(r.totalUpTo(400), lessThan(400));
      expect(r.totalUpTo(400), greaterThan(399.99));
    });

    test('las tiradas perdedoras suman más de 3; gana quien dice el guion con sus dados', () {
      final g = DiceGame(diceSpec());
      g.tap();
      g.roll();
      for (final d in g.dice.values) {
        expect(d.$1 + d.$2, greaterThan(3));
      }
      rollAll(g);
      expect(g.dice['rolando'], (1, 2));
      for (final e in g.dice.entries.where((e) => e.key != 'rolando')) {
        expect(e.value.$1 + e.value.$2, greaterThan(3));
      }
      // Siempre las mismas: el motor es determinista.
      final again = DiceGame(diceSpec())..tap();
      rollAll(again);
      expect(again.dice, g.dice);
    });

    test('cuentas 150 → 200 → 225, página tramposa rechazada, tachado y sello que cambia', () {
      final g = DiceGame(diceSpec());
      expect(g.total, 150);
      expect([for (final p in g.chain) p.number], [1, 2, 3]);
      g.tap();
      rollAll(g);
      expect(g.waiting, 'check');
      g.doCheck();
      expect(g.check!.valid, isTrue);
      g.reject(); // botón equivocado
      expect(g.feedback.toString(), contains('todo tiene'));
      g.copy();
      expect(g.total, 200);
      expect(g.accounts, {'tu': 20, 'rolando': 120, 'mayra': 20, 'mercy': 30, 'yosvany': 10});
      expect(g.struck.single.text.toString(), 'Yosvany paga 40 a Mercy');
      expect(g.chain.last.prevSeal, g.chain[g.chain.length - 2].seal);
      g.tap(); // say

      // La página de Yosvany: dados ✓, pagos ✓, premio ✗.
      rollAll(g);
      g.doCheck();
      expect((g.check!.dice, g.check!.payments, g.check!.reward), (true, true, false));
      g.copy();
      expect(g.feedback.toString(), contains('premio'));
      g.explain();
      expect(g.feedback.toString(), 'Desde la página 5, el premio es 25.');
      g.reject();
      expect(g.rejected?.number, 5);
      expect(g.total, 200);

      // La tuya: los demás la comprueban y la copian sin botón.
      rollAll(g);
      expect(g.dice['tu'], (2, 1));
      expect(g.waiting, isNull);
      expect(g.check!.valid, isTrue);
      g.tap();
      expect(g.total, 225);
      expect(g.accounts, {'tu': 45, 'rolando': 120, 'mayra': 20, 'mercy': 40, 'yosvany': 0});
      expect(g.total, lessThan(g.spec.rule.limit));

      // El sello: borrar una línea de la página 4 cambia su sello y rompe la 5.
      g.tap(); // say
      final p4 = g.chain.firstWhere((p) => p.number == 4);
      final p5 = g.chain.firstWhere((p) => p.number == 5);
      final before = List.of(g.sealOf(p4));
      expect(g.broken(p5), isFalse);
      g.tamper();
      expect(g.sealOf(p4), isNot(before));
      expect(g.broken(p5), isTrue);
      expect(g.removed(p4, p4.lines.last), isTrue);
      g.tap();
      expect(g.broken(p5), isTrue); // sigue cambiada mientras se leen los comentarios
      g.tap();
      // Al llegar a la predicción, la página vuelve a como estaba.
      expect(g.sealOf(p4), before);
      expect(g.broken(p5), isFalse);

      g.choose(0); // falla la predicción: no se pierde
      expect(g.waiting, 'schedule');
      g.schedule();
      expect(g.scheduleShown, isTrue);
      expect(g.verdictText.toString(), contains('Mira la barra'));
      expect(g.scheduleLimit, 400);
      g.tap();
      g.finish();
      expect(g.finished, isTrue);
    });

    test('el sello depende del contenido y de la página de abajo', () {
      const a = [DiceLine('x', 'y', 10)];
      const b = [DiceLine('x', 'y', 11)];
      final s1 = pageSeal(4, a, 50, 'x', const [0, 0, 0, 0]);
      expect(pageSeal(4, a, 50, 'x', const [0, 0, 0, 0]), s1);
      expect(pageSeal(4, b, 50, 'x', const [0, 0, 0, 0]), isNot(s1));
      expect(pageSeal(4, a, 25, 'x', const [0, 0, 0, 0]), isNot(s1));
      expect(pageSeal(4, a, 50, 'x', const [1, 0, 0, 0]), isNot(s1));
      expect(s1.every((v) => v >= 0 && v < 16), isTrue);
    });
  });

  test('manos del jugador por género; si falta la variante, la neutra; todas existen', () {
    expect(playerHands('f', 'escribe'), 'hands-jugador-f-escribe');
    expect(playerHands('m', 'tira'), 'hands-jugador-m-tira');
    expect(playerHands('m', 'ofrece'), 'hands-jugador-m-ofrece');
    expect(playerHands('m', 'otra'), 'hands-jugador-n-otra'); // Sin variante: la neutra.
    expect(playerHands('f', 'ofrece'), 'hands-jugador-f-ofrece');
    for (final id in tableKit) {
      expect(File('assets/images/kit/$id.webp').existsSync(), isTrue, reason: id);
    }
  });

  test('a mitad: las acciones se repiten y el minijuego queda igual', () {
    final g = DiceGame(diceSpec())..tap();
    rollAll(g);
    g
      ..doCheck()
      ..copy()
      ..tap();
    final again = DiceGame(diceSpec())..replay(g.log);
    expect(again.accounts, g.accounts);
    expect(again.step, g.step);
    expect(again.chain.map((p) => p.seal.join()), g.chain.map((p) => p.seal.join()));
    final l = LedgerGame(ledgerSpec())
      ..tap()
      ..record()
      ..reject();
    final l2 = LedgerGame(ledgerSpec())..replay(l.log);
    expect(l2.accounts, l.accounts);
    expect(l2.step, l.step);
  });
}

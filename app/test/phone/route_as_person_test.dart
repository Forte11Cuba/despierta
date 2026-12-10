// "La ruta" (capítulo 4, s3-ruta) jugada como una persona (bug del 9 dic 2026: en Linux, la
// persona no pasó del primer nivel). Con un globo a la vista no había ningún botón, y tocar una
// casa no hacía nada: el globo decía "Toca tu casa y después la mía", la persona tocaba su casa y
// no pasaba nada; tras pagar, "—Como los cubos." tampoco se iba al tocar las casas. Los botones
// desactivados (Pagar, Borrar la ruta) eran invisibles sobre la mesa oscura.
//
// Aquí se juega desde la escena, con el tiempo corriendo y las animaciones puestas, solo con lo
// que se ve: globos, casas, botones y el "?". Los cuatro niveles: n1, n2, "Recibir" (falla, hacer
// hueco pagando a Tomás por el nodo y volver a recibir) y "Partir el pago" (d), en los dos órdenes:
// entero por un camino (falla), Mandar lo que cabe, y Mandar el resto por el otro.

import 'package:despierta/engine/model.dart';
import 'package:despierta/minigames/ledger/ledger_game.dart' show LedgerSay;
import 'package:despierta/minigames/route/route_game.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'person_driver.dart';

void main() {
  for (final order in const [
    ['tomas', 'mayra'],
    ['mayra', 'tomas'],
  ]) {
    testWidgets('s3-ruta: los cuatro niveles con toques, hasta Terminar (d: primero por ${order[0]})', (tester) async {
      await _play(tester, order);
    });
  }
}

Future<void> _play(WidgetTester tester, List<String> order) async {
  {
    final GameController c = await bootAt(tester, '04-the-lightning/s3-ruta');
    final e = c.engine;
    await wait(tester, 600);
    expect(e.scene.id, 's3-ruta');

    /// Se ve y se puede tocar (no solo existe en el árbol).
    bool visible(String key) => find.byKey(ValueKey(key)).hitTestable().evaluate().isNotEmpty;

    String bubble() {
      for (final k in ['route-say', 'route-hint-text', 'route-pinned']) {
        final f = find.byKey(ValueKey(k));
        if (f.evaluate().isNotEmpty) {
          return find
              .descendant(of: f, matching: find.byType(Text))
              .evaluate()
              .map((el) => (el.widget as Text).data)
              .join(' ');
        }
      }
      return '';
    }

    Future<void> tap(String key) async {
      expect(visible(key), isTrue, reason: '$key no se ve o no se puede tocar');
      await tester.tap(find.byKey(ValueKey(key)).hitTestable().first);
      await wait(tester, 200);
    }

    String payLabel() => find
        .descendant(of: find.byKey(const ValueKey('route-pay')), matching: find.byType(Text))
        .evaluate()
        .map((el) => (el.widget as Text).data)
        .join(' ');

    bool payEnabled() =>
        (tester.widget(
          find.descendant(of: find.byKey(const ValueKey('route-pay')), matching: find.byType(FilledButton)),
        ) as FilledButton).onPressed !=
        null;

    bool enabled(String key) {
      final b = find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(FilledButton));
      return b.evaluate().isNotEmpty && (tester.widget(b) as FilledButton).onPressed != null;
    }

    // Espera a que termine la animación del pago (sin un tiempo fijo: dura lo que duren sus tramos)
    // y salga lo siguiente: un globo con su botón o, si se indica, ese botón activo.
    Future<void> settle({String? button}) async {
      bool ready() => button != null ? enabled(button) : visible('route-talk-next');
      for (var ms = 0; ms < 20000 && !ready(); ms += 100) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(ready(), isTrue, reason: 'La animación del pago no termina');
      await wait(tester, 200);
    }

    final spec = e.minigame! as RouteSpec;
    RouteLevel level(String id) => spec.levels.firstWhere((l) => l.id == id);
    String said(LedgerSay s) => e.text(s.text);
    String text(GText g) => e.text(g);

    // Pasa los globos de [says] como lo haría una persona: unos tocando el globo, otros con el
    // botón; el último, si [house] no es null, tocando esa casa (lo que pide el globo).
    Future<void> talk(List<String> says, {String? house}) async {
      for (var i = 0; i < says.length; i++) {
        expect(bubble(), contains(says[i]));
        expect(visible('route-talk-next'), isTrue, reason: 'Con un globo, siempre hay un botón');
        expect(find.byKey(const ValueKey('table-bubble-more')), findsOneWidget);
        if (i == says.length - 1 && house != null) {
          await tap('route-node-$house');
        } else if (i.isEven) {
          await tap('route-say');
        } else {
          await tap('route-talk-next');
        }
      }
    }

    // --- n1: Canal directo -------------------------------------------------------------
    final n1 = level('n1');
    expect(visible('route-level-n1'), isTrue);
    // La persona hace lo que dice el último globo: toca su casa. Cuenta como el primer toque.
    await talk([for (final s in n1.say) said(s)], house: n1.from);
    expect(visible('route-pay'), isTrue, reason: 'Pagar se ve aunque esté desactivado');
    expect(payEnabled(), isFalse);
    // La instrucción sigue a la vista mientras traza.
    expect(bubble(), contains(said(n1.say.last)));
    for (final n in n1.routes.first.path.skip(1)) {
      await tap('route-node-$n');
    }
    expect(payEnabled(), isTrue);
    await tap('route-pay');
    await settle();
    // Tras pagar, tocar una casa (la ruta naranja) también pasa el globo.
    expect(bubble(), contains(text(n1.routes.first.text)));
    await talk([text(n1.routes.first.text), for (final s in n1.after) said(s)], house: n1.to);
    await tap('route-next');

    // --- n2: Un salto -----------------------------------------------------------------
    final n2 = level('n2');
    expect(visible('route-level-n2'), isTrue);
    await talk([for (final s in n2.say) said(s)]);
    expect(visible('route-pay'), isTrue);
    expect(bubble(), contains(said(n2.say.last)), reason: 'La instrucción se queda');
    // Primero se equivoca: Mayra directamente no entra (no hay canal). Pide la pista con el "?".
    await tap('route-node-tu');
    await tap('route-node-mayra');
    expect(payEnabled(), isFalse);
    await tap('route-hint');
    expect(bubble(), contains(text(n2.hint!)));
    await tap('route-clear');
    for (final n in n2.routes.first.path) {
      await tap('route-node-$n');
    }
    await tap('route-pay');
    await settle();
    await talk([text(n2.routes.first.text), for (final s in n2.after) said(s)]);
    await tap('route-next');

    // --- r: Recibir --------------------------------------------------------------------
    final r = level('r');
    expect(r.receive, isTrue);
    expect(visible('route-level-r'), isTrue);
    await talk([for (final s in r.say) said(s)]);
    await tap('route-receive');
    // El agua cruza el primer tramo, se para en tu lado lleno y vuelve.
    await settle();
    // make_room: pagar a Tomás por el nodo para hacer hueco.
    await talk([text(r.routes.first.text), for (final s in r.makeRoomSay) said(s)], house: spec.player);
    expect(bubble(), contains(said(r.makeRoomSay.last)));
    await tap('route-node-nodo');
    await tap('route-node-${r.makeRoomTo}');
    await tap('route-pay');
    await settle(button: 'route-receive');
    // retry: ahora sí cabe.
    await tap('route-receive');
    await settle();
    await talk([text(r.retryText!), for (final s in r.after) said(s)]);
    await tap('route-next');

    // --- d: Partir el pago -------------------------------------------------------------
    final d = level('d');
    expect(d.split, isTrue);
    expect(visible('route-level-d'), isTrue);
    await talk([for (final s in d.say) said(s)]);
    List<String> via(String n) => ['tu', 'nodo', n, 'yosvany'];
    RouteOption route(String n) => d.routes.firstWhere((r) => r.path[2] == n);
    final whole =
        '${text(spec.labels['pay']!)} ${d.amount} a ${text(spec.nodes.firstWhere((n) => n.id == d.to).name!)}';
    for (final n in via(order[0])) {
      await tap('route-node-$n');
    }
    expect(payLabel(), whole, reason: 'Primero, el pago entero');
    await tap('route-pay');
    await settle();
    // Falla, vuelve, y Tomás explica: la ruta se queda y el botón pasa a Mandar N.
    await talk([text(route(order[0]).text), for (final s in d.splitSay) said(s)]);
    final first = route(order[0]).fits!;
    expect(payLabel(), '${text(spec.labels['part']!)} $first');
    expect(payEnabled(), isTrue);
    await tap('route-hint');
    expect(bubble(), contains(text(d.splitHint!)), reason: 'Tras el primer fallo, split.hint');
    await tap('route-pay');
    await settle();
    await talk([text(d.splitHeld!)]);
    final of = '$first ${text(spec.labels['of']!)} ${d.amount}';
    expect(find.text(of), findsOneWidget, reason: '"$of" junto a Yosvany');
    // Borrar no deshace lo que espera en camino.
    await tap('route-node-tu');
    await tap('route-clear');
    expect(find.text(of), findsOneWidget);
    // El mismo camino otra vez: ya no cabe.
    for (final n in via(order[0])) {
      await tap('route-node-$n');
    }
    await talk([text(d.splitFull!)]);
    for (final n in via(order[1])) {
      await tap('route-node-$n');
    }
    expect(payLabel(), '${text(spec.labels['part']!)} ${d.amount - first}');
    await tap('route-pay');
    // La última parte cruza tramo a tramo; después todas se rellenan y entran a la vez.
    await settle();
    await talk([text(d.splitDone!), for (final s in d.after) said(s)]);
    expect(find.text(of), findsNothing);
    await tap('route-next');

    // Final: el globo de Tomás y Terminar.
    await talk([said(spec.finish!)]);
    await tap('route-finish');
    await wait(tester, 600);
    expect(e.scene.id, isNot('s3-ruta'));
    expect(tester.takeException(), isNull);
  }
}

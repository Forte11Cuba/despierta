// "La ruta": la secuencia de las gotas (route_motion.dart) y el plano con las gotas grandes.
//
// 1. La lógica de la secuencia, con los niveles del guion: salen escalonadas, cada cifra cuenta en
//    el momento en que sale o llega cada gota, los tramos van en cadena (el intermediario da su
//    pulso y después salen SUS gotas), el fallo rebota en la casa que no puede pasar y vuelve tramo
//    a tramo, y al acabar todo cuadra con la partida.
// 2. Los cuatro planos a 360×640 y 360×740, con texto ×1,0 y ×1,3: gotas, cifras, nombres y casas
//    sin pisarse.

import 'dart:io';
import 'dart:math' as math;

import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/minigames/route/route_game.dart';
import 'package:despierta/minigames/route/route_motion.dart';
import 'package:despierta/minigames/route/route_view.dart';
import 'package:despierta/minigames/table/table_stage.dart' show hand;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Chapter _chapter() => parseChapter(
  File('assets/content/chapters/04-the-lightning/script.yaml').readAsStringSync(),
  speakers: parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync()).keys.toSet(),
  folder: '04-the-lightning',
);

const _longName = 'Hermenegildita';
String _named(GText g) => g.resolve(Gender.n).replaceAll('{nombre}', _longName);

Map<String, Map<String, int>> _copy(Map<String, Map<String, int>> m) => {
  for (final e in m.entries) e.key: Map.of(e.value),
};

/// Pasa los globos.
void _talk(RouteGame g) {
  while (g.phase == RoutePhase.talk) {
    g.tap();
  }
}

/// Lleva la partida al nivel [id], con los globos pasados.
RouteGame _at(RouteSpec spec, String id) {
  final done = spec.levels.takeWhile((l) => l.id != id).map((l) => l.id).toList();
  final g = RouteGame(spec)..replay(done);
  _talk(g);
  return g;
}

/// Con dos filas donde no caben en una (como en el plano de 360×640: el tramo tu–nodo del nivel d).
int _rows(String owner, String other) => 2;

/// La secuencia del pago en marcha, y comprueba que al acabar cuadra con la partida.
RouteMotion _motionOf(
  RouteGame g, {
  List<RouteMove>? part,
  Map<String, Map<String, int>>? water,
  Map<String, Map<String, int>>? held,
}) {
  final w = water ?? _copy(g.water), h = held ?? _copy(g.held);
  final m = RouteMotion.build(water: w, held: h, rowsOf: _rows, part: part, flow: g.flow, payee: g.current.to);
  if (g.phase == RoutePhase.flowing) g.runFlow();
  // Al acabar, cada cifra es la de la partida.
  for (final e in m.lanes.entries) {
    final (owner, other) = e.key;
    expect(e.value.countAt(m.total), g.water[channelKey(owner, other)]![owner], reason: '$owner→$other al acabar');
    final rows = [for (var r = 0; r < e.value.events.length; r++) e.value.indicesAt(r, m.total).length];
    expect(rows.fold(0, (a, b) => a + b), e.value.countAt(m.total));
    if (rows.length == 2) expect(rows[0] - rows[1], inInclusiveRange(0, 1), reason: 'Las dos filas, parejas');
  }
  return m;
}

void main() {
  final ruta = _chapter().minigames['ruta'] as RouteSpec;

  group('La secuencia de las gotas', () {
    test('tiempos: 50 ms entre gota y gota y 0,7–0,9 s por tramo', () {
      for (final n in [3, 5, 6, 10, 11]) {
        final (:stagger, :travel) = routeHopTiming(n);
        final hop = (n - 1) * stagger + travel;
        expect(stagger, 50, reason: '$n gotas');
        expect(hop, inInclusiveRange(700, 900), reason: '$n gotas: ${hop}ms');
      }
      // Con muchas gotas, el chorrito se aprieta: el tramo no pasa de 0,9 s.
      final (:stagger, :travel) = routeHopTiming(40);
      expect(39 * stagger + travel, lessThanOrEqualTo(900));
    });

    test('un salto (n2): escalonadas, cifras que cuentan y el intermediario paga con las suyas', () {
      final g = _at(ruta, 'n2');
      for (final n in ['tu', 'tomas', 'mayra']) {
        expect(g.touch(n), isTrue);
      }
      g.pay();
      final m = _motionOf(g);
      final first = m.flights.where((f) => f.from == 'tu').toList();
      final second = m.flights.where((f) => f.from == 'tomas').toList();
      expect(first, hasLength(3));
      expect(second, hasLength(3));
      expect(m.flights.every((f) => f.kind == RouteFlightKind.cross), isTrue);
      // Salen escalonadas, 50 ms entre una y otra.
      for (var i = 1; i < first.length; i++) {
        expect(first[i].start - first[i - 1].start, 50);
      }
      // El tramo entero, 0,7–0,9 s.
      expect(first.last.end - first.first.start, inInclusiveRange(700, 900));
      // En cadena: Tomás da su pulso cuando le llega la última y después salen SUS gotas, por su
      // otro canal (no las mismas: salen de su carril con Mayra).
      final pulse = m.pulses.singleWhere((p) => p.house == 'tomas');
      expect(pulse.at, first.last.end);
      expect(pulse.bounce, isFalse);
      expect(second.first.start, greaterThan(pulse.at));
      expect(second.first.to, 'mayra');
      // Cada gota que sale resta 1 a su dueño en ese momento; cada una que llega suma 1 al otro.
      final tu = m.lanes[('tu', 'tomas')]!, tomasIn = m.lanes[('tomas', 'tu')]!;
      final tomasOut = m.lanes[('tomas', 'mayra')]!, mayra = m.lanes[('mayra', 'tomas')]!;
      expect(tu.countAt(0), 5, reason: 'La primera sale en 0');
      expect(tu.countAt(first[1].start - 1), 5);
      expect(tu.countAt(first[1].start), 4);
      expect(tu.countAt(first.last.start), 3);
      expect(tomasIn.countAt(first.first.end - 1), 4);
      expect(tomasIn.countAt(first.first.end), 5);
      expect(tomasIn.countAt(first.last.end), 7);
      expect(tomasOut.countAt(pulse.at), 4, reason: 'Tomás aún no ha pagado');
      expect(tomasOut.countAt(second.last.start), 1);
      expect(mayra.countAt(second.last.end - 1), 6);
      expect(mayra.countAt(second.last.end), 7);
      // En reposo no hay gotas sueltas: al acabar, cada una en un carril.
      expect(m.flights.where((f) => f.flying(m.total)), isEmpty);
      expect(m.grey, isNull);
    });

    test('las que salen corren por la raya en la dirección del pago (de la puerta de uno a la del otro)', () {
      final g = _at(ruta, 'n1');
      g.touch('tu');
      g.touch('tomas');
      g.pay();
      final m = _motionOf(g);
      for (final f in m.flights) {
        expect(f.fromIndex, inInclusiveRange(0, 1), reason: 'Sale por la puerta, junto a la cifra');
        expect(f.toIndex, 0, reason: 'Entra por la puerta del otro');
      }
    });

    test(
      'fallo (d, entero por Tomás): avanza, rebota en Tomás, el tramo se pone gris y vuelve deshaciendo la cuenta',
      () {
        final g = _at(ruta, 'd');
        for (final n in ['tu', 'nodo', 'tomas', 'yosvany']) {
          expect(g.touch(n), isTrue);
        }
        final before = _copy(g.water);
        g.pay();
        expect(g.flow!.failsAt, 3);
        final m = _motionOf(g);
        final out = m.flights.where((f) => f.from == 'tu').toList();
        final bounce = m.flights.where((f) => f.kind == RouteFlightKind.bounce).toList();
        final back = m.flights.where((f) => f.from == 'nodo' && f.to == 'tu').toList();
        expect(out, hasLength(5));
        // Quien no puede pasar es Tomás (tramo 3, Tomás→Yosvany: tiene 3, no 5). Las gotas del nodo
        // corren hasta Tomás, chocan y vuelven.
        expect(bounce, hasLength(5));
        expect(bounce.every((f) => f.from == 'nodo' && f.to == 'tomas'), isTrue);
        final hit = m.pulses.singleWhere((p) => p.bounce);
        expect(hit.house, 'tomas');
        expect(hit.at, greaterThan(bounce.first.start));
        expect(hit.at, lessThan(bounce.first.end));
        expect(m.grey, ('tomas', 'yosvany'));
        expect(m.greyAt, hit.at);
        expect(g.grey, m.grey, reason: 'El mismo tramo que marca la partida');
        // Orden: ida, pulso del nodo, rebote, pulso del nodo y vuelta.
        expect(bounce.first.start, greaterThan(out.last.end));
        expect(back, hasLength(5));
        expect(back.first.start, greaterThan(bounce.last.end));
        final pulses = m.pulses.where((p) => !p.bounce).map((p) => p.house).toList();
        expect(pulses, ['nodo', 'nodo']);
        // Las cifras: el nodo resta al salir hacia Tomás y suma al volver; Tomás no cambia nunca.
        final nodoOut = m.lanes[('nodo', 'tomas')]!;
        expect(m.lanes[('tomas', 'nodo')], isNull, reason: 'A Tomás no le entra nada');
        expect(nodoOut.countAt(bounce.last.start), 0);
        expect(nodoOut.countAt(bounce.last.end), 5);
        final tu = m.lanes[('tu', 'nodo')]!;
        expect(tu.countAt(out.last.start), 1);
        expect(tu.countAt(back.first.end), 2);
        expect(tu.countAt(m.total), 6);
        // Al final, todo como antes.
        expect(g.water, before);
      },
    );

    test('recibir sin hueco (r): las gotas de la tía rebotan en el nodo, que no puede pasar', () {
      final g = _at(ruta, 'r');
      g.receive();
      expect(g.flow!.failsAt, 2);
      final m = _motionOf(g);
      expect(m.flights.every((f) => f.kind == RouteFlightKind.bounce && f.from == 'tia'), isTrue);
      expect(m.flights, hasLength(5));
      expect(m.pulses.single.house, 'nodo');
      expect(m.pulses.single.bounce, isTrue);
      expect(m.grey, ('nodo', 'tu'));
      expect(g.grey, m.grey);
    });

    test('pago partido (d): las partes esperan en camino y al completarse se rellenan y entran a la vez', () {
      final g = _at(ruta, 'd');
      for (final n in ['tu', 'nodo', 'tomas', 'yosvany']) {
        g.touch(n);
      }
      g.pay();
      g.runFlow();
      _talk(g);
      expect(g.sendsPart, isTrue);
      // Primera parte: 3 por Tomás, tramo a tramo, y se quedan huecas en la raya.
      var water = _copy(g.water), held = _copy(g.held);
      g.pay();
      final part1 = g.lastPart!;
      var m = _motionOf(g, part: part1, water: water, held: held);
      expect(m.flights.every((f) => f.kind == RouteFlightKind.toHeld), isTrue);
      expect(m.flights, hasLength(9));
      expect(m.pulses.map((p) => p.house), ['nodo', 'tomas'], reason: 'En cadena por los intermediarios');
      expect(m.fillStart, isNull);
      final h = m.held[('nodo', 'tomas')]!;
      final hop = m.flights.where((f) => f.from == 'nodo').toList();
      expect(h.countAt(hop.first.end - 1), 0);
      expect(h.countAt(hop.first.end), 1);
      expect(h.countAt(m.total), 3);
      expect(m.lanes[('nodo', 'tomas')]!.countAt(m.total), 2);
      // Segunda parte: 2 por Mayra; al llegar al total, se rellenan y entran todas a la vez.
      _talk(g);
      for (final n in ['tu', 'nodo', 'mayra', 'yosvany']) {
        g.touch(n);
      }
      water = _copy(g.water);
      held = _copy(g.held);
      g.pay();
      expect(g.flow!.kind, 'land');
      m = _motionOf(g, part: g.lastPart, water: water, held: held);
      final lastPart = m.flights.where((f) => f.kind == RouteFlightKind.toHeld).toList();
      final land = m.flights.where((f) => f.kind == RouteFlightKind.fromHeld).toList();
      expect(lastPart, hasLength(6));
      expect(m.fillStart, greaterThan(lastPart.map((f) => f.end).reduce(math.max)));
      expect(m.fillEnd, greaterThan(m.fillStart!));
      expect(land.first.start, greaterThanOrEqualTo(m.fillEnd!));
      // A la vez: todas salen y llegan en el mismo momento.
      expect(land.map((f) => f.start).toSet(), hasLength(1));
      expect(land.map((f) => f.end).toSet(), hasLength(1));
      expect(
        land,
        hasLength(5 + 3 + 2 + 3 + 2),
        reason: 'tu→nodo 5, nodo→tomas 3 y nodo→mayra 2, tomas→yosvany 3 y mayra→yosvany 2',
      );
      final yos = [m.lanes[('yosvany', 'tomas')]!, m.lanes[('yosvany', 'mayra')]!];
      expect(yos.map((l) => l.countAt(land.first.end - 1)), [2, 0]);
      expect(yos.map((l) => l.countAt(land.first.end)), [5, 2]);
      expect(m.pulses.last.house, 'yosvany');
      // Mientras entran, ninguna sigue esperando.
      expect(m.held.values.every((h) => h.countAt(land.first.start) == 0), isTrue);
      // Las que entran a la vez en una fila no van al mismo sitio.
      final spots = <String>{};
      for (final f in land) {
        expect(spots.add('${f.to}<${f.from}:${f.toRow}:${f.toIndex}'), isTrue, reason: '$f');
      }
    });

    test('la fila se corre sin saltos: cada gota en reposo se mueve de forma continua', () {
      final g = _at(ruta, 'd');
      for (final n in ['tu', 'nodo', 'tomas', 'yosvany']) {
        g.touch(n);
      }
      g.pay();
      final m = _motionOf(g);
      for (final l in m.lanes.values) {
        for (var r = 0; r < l.events.length; r++) {
          List<double>? prev;
          for (var t = 0.0; t <= m.total; t += 5) {
            final now = l.indicesAt(r, t);
            if (prev != null && prev.length == now.length) {
              for (var k = 0; k < now.length; k++) {
                expect((now[k] - prev[k]).abs(), lessThan(0.5), reason: 'fila $r, t=$t');
              }
            }
            prev = now;
          }
        }
      }
    });
  });

  group('El plano con las gotas grandes', () {
    for (final height in [640.0, 740.0]) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('360×${height.round()}, texto ×$scale: gotas, cifras, nombres y casas sin pisarse', (tester) async {
          tester.view.physicalSize = Size(720, height * 2);
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          var twoRows = 0;
          for (final lv in ruta.levels) {
            final done = ruta.levels.takeWhile((l) => l.id != lv.id).map((l) => l.id).toList();
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(
              MaterialApp(
                home: MediaQuery(
                  data: MediaQueryData(
                    size: Size(360, height),
                    disableAnimations: true,
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: Scaffold(
                    body: SizedBox(
                      width: 360,
                      height: height,
                      child: RouteView(
                        key: ValueKey(lv.id),
                        spec: ruta,
                        text: _named,
                        onComplete: () {},
                        initialLog: done,
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pump();
            final size = tester.getSize(find.byKey(const ValueKey('route-plan')));
            final scaler = TextScaler.linear(scale);
            Size measure(String s) {
              final tp = TextPainter(
                text: TextSpan(text: s, style: hand(RouteDims.nameSize)),
                textDirection: TextDirection.ltr,
                textScaler: scaler,
              )..layout();
              return Size(tp.width + 2, tp.height);
            }

            Size figure(String s) {
              final tp = TextPainter(
                text: TextSpan(
                  text: s,
                  style: const TextStyle(fontSize: RouteDims.figureSize, fontWeight: FontWeight.w700, height: 1),
                ),
                textDirection: TextDirection.ltr,
                textScaler: scaler,
              )..layout();
              return tp.size;
            }

            final nodes = {for (final n in ruta.nodes) n.id: n};
            String name(String id) {
              final n = nodes[id]!;
              final s = n.player || n.name == null ? _named(ruta.labels['you']!) : _named(n.name!);
              return n.player && s.length > RouteDims.nameChars ? '${s.substring(0, RouteDims.nameChars)}…' : s;
            }

            final plan = RoutePlan(
              size: size,
              level: lv,
              nodes: nodes,
              names: {for (final id in lv.layout.keys) id: name(id)},
              measure: measure,
              figure: figure('88'),
            );
            final paper = Offset.zero & size;

            // Lo que hay en el plano: cada cosa con su canal ('' si no es de ningún canal).
            final things = <(String what, String channel, Rect rect)>[];
            for (final id in lv.layout.keys) {
              things.add(('nombre $id', '', plan.labels[id]!.$1));
              if (!nodes[id]!.edge) {
                things.add(('casa $id', '', Rect.fromCircle(center: plan.at[id]!, radius: plan.radius(id))));
              }
            }
            for (final c in lv.channels) {
              for (final (owner, other) in [(c.a, c.b), (c.b, c.a)]) {
                final lane = plan.lanes[(owner, other)]!;
                expect(lane.bar, isFalse, reason: '${lv.id}: $owner→$other es barra');
                if (lane.rows == 2) twoRows++;
                // La cifra más ancha que puede salir en ese carril.
                final fig = lane.figureRect(figure('${c.capacity}'));
                things.add(('cifra $owner→$other', c.key, fig));
                for (var k = 0; k < c.capacity; k++) {
                  final d = RouteLane.dropRect(lane.drop(k));
                  expect(
                    paper.contains(d.topLeft) && paper.contains(d.bottomRight),
                    isTrue,
                    reason: '${lv.id}: gota $k de $owner',
                  );
                  things.add(('gota $k $owner→$other', c.key, d));
                }
                final paid = {
                  for (final r in lv.routes)
                    for (var k = 0; k + 1 < r.path.length; k++) (r.path[k], r.path[k + 1]),
                };
                if (lv.split && paid.contains((owner, other))) {
                  // Las que esperan en camino (como mucho, todas las que caben) y su cifra, fuera
                  // de las filas de quien recibe.
                  expect(plan.heldBar(owner, other), isFalse, reason: '${lv.id}: $owner→$other en camino es barra');
                  for (var k = 0; k < plan.heldSlots(owner, other); k++) {
                    things.add((
                      'en camino: gota $k $owner→$other',
                      c.key,
                      RouteLane.dropRect(plan.heldPos(owner, other, k.toDouble()), RouteDims.heldDrop),
                    ));
                  }
                  final fs = figure('${plan.heldSlots(owner, other)}');
                  things.add(('en camino: cifra $owner→$other', c.key, plan.heldFigureRect(owner, other, fs)));
                }
              }
            }

            for (var i = 0; i < things.length; i++) {
              for (var j = i + 1; j < things.length; j++) {
                final (wa, ca, ra) = things[i];
                final (wb, cb, rb) = things[j];
                final own =
                    wa.startsWith('casa') && wb.startsWith('nombre') && wa.split(' ').last == wb.split(' ').last;
                if (own) continue;
                final gap = ca.isNotEmpty && cb.isNotEmpty && ca != cb ? 12.0 : 0.0;
                expect(
                  ra.inflate(gap / 2).overlaps(rb.inflate(gap / 2)),
                  isFalse,
                  reason:
                      '${lv.id} (${height.round()}, ×$scale): "$wa" pisa "$wb" (${gap > 0 ? 'menos de 12 dp entre canales' : ''})',
                );
              }
            }
          }
          // Algún carril necesita dos filas a 360×640 (si no, este test no comprobaría nada de eso).
          if (height == 640) expect(twoRows, greaterThan(0));
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}

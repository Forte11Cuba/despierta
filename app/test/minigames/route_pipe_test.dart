// "La ruta" con tuberías (`--dart-define=ROUTE_PIPE=1`; aquí, `RouteView(pipe: true)`): la
// secuencia fiel a Lightning (route_pipe.dart), la geometría a 360×640 y la partida entera, con y
// sin animaciones.
//
// Para sacar capturas PNG (con Roboto y Patrick Hand, no los cuadritos de los tests):
//   ROUTE_PIPE_OUT=/ruta/de/salida flutter test test/minigames/route_pipe_test.dart
// Sin ROUTE_PIPE_OUT no escribe nada.

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/minigames/route/route_game.dart';
import 'package:despierta/minigames/route/route_pipe.dart';
import 'package:despierta/minigames/route/route_view.dart';
import 'package:despierta/minigames/table/table_stage.dart' show TableBubble, TablePaper, hand;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Chapter _chapter() => parseChapter(
  File('assets/content/chapters/04-the-lightning/script.yaml').readAsStringSync(),
  speakers: parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync()).keys.toSet(),
  folder: '04-the-lightning',
);

String _t(GText g) => g.resolve(Gender.f).replaceAll('{nombre}', 'Daniela');

Map<String, Map<String, int>> _copy(Map<String, Map<String, int>> m) => {
  for (final e in m.entries) e.key: Map.of(e.value),
};

RouteGame _at(RouteSpec spec, String id) {
  final done = spec.levels.takeWhile((l) => l.id != id).map((l) => l.id).toList();
  final g = RouteGame(spec)..replay(done);
  while (g.phase == RoutePhase.talk) {
    g.tap();
  }
  return g;
}

/// La secuencia del pago que acaba de empezar [g] (desde el estado de antes).
PipeMotion _motion(RouteGame g, Map<String, Map<String, int>> water, Map<String, Map<String, int>> held) =>
    PipeMotion.build(
      channels: g.current.channels,
      water: water,
      held: held,
      part: g.lastPart,
      flow: g.phase == RoutePhase.flowing ? g.flow : null,
      payee: g.current.to,
    );

/// Paga por [path] y devuelve la secuencia.
PipeMotion _pay(RouteGame g, List<String> path) {
  for (final n in path) {
    expect(g.touch(n), isTrue, reason: n);
  }
  final water = _copy(g.water), held = _copy(g.held);
  g.pay();
  return _motion(g, water, held);
}

/// Las gotas que se mueven en el tubo [key] hacia el grupo [to], en todos sus pasos.
Iterable<PipeToken> _moving(PipeMotion m, String key, PipeGroup to) =>
    m.tracks[key]!.steps.expand((s) => s.tokens).where((k) => k.moves && k.to.$1 == to);

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      final bytes = File(p).readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  final root = Platform.environment['FLUTTER_ROOT'] ?? '';
  final mf = '$root/bin/cache/artifacts/material_fonts';
  await load('Handwriting', ['assets/fonts/PatrickHand-Regular.ttf']);
  if (File('$mf/Roboto-Regular.ttf').existsSync()) {
    await load('Roboto', ['$mf/Roboto-Regular.ttf', '$mf/Roboto-Bold.ttf', '$mf/Roboto-Italic.ttf']);
    await load('MaterialIcons', ['$mf/MaterialIcons-Regular.otf']);
  }
}

void main() {
  final ruta = _chapter().minigames['ruta'] as RouteSpec;
  final out = Platform.environment['ROUTE_PIPE_OUT'];

  group('Secuencia con tuberías', () {
    test('n1: las de quien paga van al centro, pulso de quien cobra, pasan a su punta y pulso tuyo', () {
      final g = _at(ruta, 'n1');
      final m = _pay(g, const ['tu', 'tomas']);
      final key = channelKey('tu', 'tomas');
      final track = m.tracks[key]!;
      final tu = m.group(key, 'tu'), tomas = m.group(key, 'tomas');
      expect(track.steps, hasLength(2));
      final hold = track.steps[0], release = track.steps[1];
      expect(hold.after.nh, 3);
      expect(hold.after.count(tu), 3);
      // Al apartarlas, tu cifra resta en cuanto salen; la de Tomás no cambia hasta que pasan.
      expect(track.countAt(tu, hold.start + 1), lessThan(6));
      expect(track.countAt(tomas, hold.end), 4);
      expect(m.pulses.map((p) => p.house), ['tomas', 'tu'], reason: 'El secreto vuelve a quien paga');
      final pulse = m.pulses.first;
      expect(pulse.at, greaterThanOrEqualTo(hold.end));
      expect(release.start, greaterThan(pulse.at));
      expect(release.end - release.start, greaterThanOrEqualTo(PipeMotion.settleTime), reason: 'Más lenta');
      expect(m.pulses.last.at, greaterThanOrEqualTo(release.end));
      expect(release.after.nh, 0);
      expect(release.after.count(tomas), 7);
      expect(track.countAt(tomas, m.total), 7);
      expect(track.countAt(tu, m.total), 3);
      expect(m.total, inInclusiveRange(800, 2600));
    });

    test('n2: se apartan tramo a tramo y pasan del último tramo al primero, un tubo cada vez', () {
      final g = _at(ruta, 'n2');
      final m = _pay(g, const ['tu', 'tomas', 'mayra']);
      final first = m.tracks[channelKey('tu', 'tomas')]!, second = m.tracks[channelKey('tomas', 'mayra')]!;
      // Hacia delante: el segundo tubo se aparta después del pulso de Tomás.
      // Ida: pulso de Tomás y de Mayra; vuelta (el secreto hacia atrás): Tomás y tú.
      expect(m.pulses.map((p) => p.house), ['tomas', 'mayra', 'tomas', 'tu']);
      expect(second.steps.first.start, greaterThan(first.steps.first.end));
      expect(second.steps.first.start, greaterThan(m.pulses.first.at));
      // Tomás aparta las SUYAS en el segundo tubo (no las que le mandaste).
      expect(second.steps.first.before.count(m.group(channelKey('tomas', 'mayra'), 'tomas')), 4);
      // Al llegar: primero el último tramo, entero; pulso de Tomás; luego el primero.
      final s2 = second.steps.last, s1 = first.steps.last;
      expect(s2.start, greaterThan(m.pulses[1].at));
      expect(m.pulses[2].at, greaterThanOrEqualTo(s2.end));
      expect(s1.start, greaterThan(m.pulses[2].at), reason: 'Un tubo cada vez');
      expect(m.pulses[3].at, greaterThanOrEqualTo(s1.end));
      // Mientras van apartadas, a Tomás no le entra nada en su punta del primer tubo.
      final tomasIn = _moving(m, channelKey('tu', 'tomas'), m.group(channelKey('tu', 'tomas'), 'tomas'));
      expect(tomasIn.every((k) => k.start >= m.pulses[2].at), isTrue);
    });

    test('fallo (d, entero por Tomás): tiembla el tramo que no puede y vuelven a quien las mandó', () {
      final g = _at(ruta, 'd');
      final before = _copy(g.water);
      final path = const ['tu', 'nodo', 'tomas', 'yosvany'];
      final m = _pay(g, path);
      expect(m.grey, ('tomas', 'yosvany'));
      g.runFlow();
      expect(m.grey, g.grey, reason: 'El mismo tramo que marca la partida');
      final hit = m.pulses.singleWhere((p) => p.bounce);
      expect(hit.house, 'tomas');
      expect(m.greyAt, hit.at);
      final k1 = channelKey('tu', 'nodo'), k2 = channelKey('nodo', 'tomas'), k3 = channelKey('tomas', 'yosvany');
      expect(m.tracks[k3]!.steps, isEmpty, reason: 'En el tramo que no puede no se aparta nada');
      // Nunca entran en la punta del intermediario.
      expect(_moving(m, k1, m.group(k1, 'nodo')), isEmpty);
      expect(_moving(m, k2, m.group(k2, 'tomas')), isEmpty);
      // Vuelven del último tramo al primero, después del temblor.
      final back1 = m.tracks[k1]!.steps.last, back2 = m.tracks[k2]!.steps.last;
      expect(back2.start, greaterThanOrEqualTo(m.greyAt + PipeMotion.trembleTime));
      expect(back1.start, greaterThan(back2.start));
      expect(back1.after.count(m.group(k1, 'tu')), before[k1]!['tu']);
      expect(m.tracks[k2]!.countAt(m.group(k2, 'tomas'), m.total), before[k2]!['tomas']);
      expect(g.water, before);
    });

    test('recibir sin hueco (r): la tía aparta, el nodo no puede pasar a ti y vuelven a la tía', () {
      final g = _at(ruta, 'r');
      final water = _copy(g.water);
      g.receive();
      final m = _motion(g, water, const {});
      final k1 = channelKey('tia', 'nodo');
      expect(m.tracks[k1]!.steps, hasLength(2));
      expect(m.tracks[channelKey('nodo', 'tu')]!.steps, isEmpty);
      expect(_moving(m, k1, m.group(k1, 'nodo')), isEmpty, reason: 'Nunca en la punta del nodo');
      expect(m.pulses.singleWhere((p) => p.bounce).house, 'nodo');
      g.runFlow();
      expect(m.grey, g.grey);
      expect(g.water, water);
    });

    test('pago partido (d): cada parte queda apartada; al completar, tubo a tubo hacia atrás por los dos caminos', () {
      final g = _at(ruta, 'd');
      _pay(g, const ['tu', 'nodo', 'tomas', 'yosvany']);
      g.runFlow();
      while (g.phase == RoutePhase.talk) {
        g.tap();
      }
      expect(g.sendsPart, isTrue);
      var water = _copy(g.water), held = _copy(g.held);
      g.pay();
      var m = _motion(g, water, held);
      final first = g.lastPart!.first.n;
      for (final mv in g.lastPart!) {
        final track = m.tracks[channelKey(mv.from, mv.to)]!;
        expect(track.configAt(m.total).nh, first);
        expect(track.steps.single.after.heldFromA, m.group(channelKey(mv.from, mv.to), mv.from) == PipeGroup.a);
      }
      expect(m.pulses.map((p) => p.house), ['nodo', 'tomas']);
      while (g.phase == RoutePhase.talk) {
        g.tap();
      }
      for (final n in const ['tu', 'nodo', 'mayra', 'yosvany']) {
        g.touch(n);
      }
      water = _copy(g.water);
      held = _copy(g.held);
      g.pay();
      expect(g.flow!.kind, 'land');
      m = _motion(g, water, held);
      final lands = [
        for (final t in m.tracks.values)
          if (t.steps.isNotEmpty && t.steps.last.after.nh == 0 && t.steps.last.before.nh > 0) t.steps.last,
      ];
      expect(lands.length, 5, reason: 'Los cinco tubos tenían apartadas');
      double start(String a, String b) => m.tracks[channelKey(a, b)]!.steps.last.start;
      double end(String a, String b) => m.tracks[channelKey(a, b)]!.steps.last.end;
      double pulse(String h) => m.pulses.lastWhere((p) => p.house == h).at;
      // Los dos caminos a la vez, cada uno tubo a tubo desde Yosvany hasta ti.
      expect(start('tomas', 'yosvany'), start('mayra', 'yosvany'));
      expect(start('tomas', 'yosvany'), greaterThan(pulse('yosvany')));
      for (final mid in const ['tomas', 'mayra']) {
        expect(pulse(mid), greaterThanOrEqualTo(end(mid, 'yosvany')));
        expect(start('nodo', mid), greaterThan(pulse(mid)));
        expect(pulse('nodo'), greaterThanOrEqualTo(end('nodo', mid)));
      }
      expect(start('nodo', 'tomas'), start('nodo', 'mayra'));
      // El tramo común, una sola vez y con las dos partes.
      expect(start('tu', 'nodo'), greaterThan(pulse('nodo')));
      expect(m.pulses.last.house, 'tu');
      expect(m.pulses.last.at, greaterThanOrEqualTo(end('tu', 'nodo')));
      // El primer tubo tenía apartadas las dos partes.
      final t1 = m.tracks[channelKey('tu', 'nodo')]!;
      expect(t1.steps.last.before.nh, g.current.amount);
    });
  });

  group('Geometría a 360×640', () {
    // Con la letra de verdad: con la de los tests (cuadritos) los nombres largos no caben al lado.
    setUpAll(_loadFonts);

    testWidgets('en todos los niveles caben las gotas en fila (35–65 % del tubo, hueco de dos pasos); cifras del mismo '
        'lado, dentro y del lado contrario al nombre', (tester) async {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final papers = await _papers(tester, ruta);
      for (final lv in ruta.levels) {
        final paper = papers[lv.id]!;
        final plan = _plan(lv, paper);
        expect(plan.tubes, hasLength(lv.channels.length));
        for (final e in plan.tubes.entries) {
          final t = e.value;
          final where = '${lv.id} ${e.key}';
          if (t.tight) {
            // A 360×640 los tubos de n2 (10 gotas en ~118 dp) no llegan a las reglas ni con la gota
            // de 9: se aprietan, pero sin pisarse y con un hueco de un paso.
            expect(t.dims.drop, PipeDims.minDrop, reason: where);
            expect(t.step, greaterThanOrEqualTo(t.ext), reason: '$where: sin pisarse');
            expect(t.usable - t.capacity * t.step, greaterThanOrEqualTo(t.step - 0.01), reason: '$where: hueco');
          } else {
            expect(t.fill, inInclusiveRange(0.35 - 1e-6, 0.65 + 1e-6), reason: where);
            expect(t.step, greaterThanOrEqualTo(1.15 * t.ext - 1e-6), reason: where);
            expect(t.usable - t.capacity * t.step, greaterThanOrEqualTo(2 * t.step - 0.01), reason: '$where: hueco');
          }
          expect(t.heldStep, greaterThanOrEqualTo(1.2 * t.ext - 1e-6), reason: where);
          // El tubo: 1,6 × gota por dentro (o menos), y por fuera ≤ 0,55 × D, con aire para la gota.
          final d = 2 * RoutePlan.pipeHouse(paper);
          expect(2 * (t.dims.inner + PipeDims.wall), lessThanOrEqualTo(0.55 * d + 0.01), reason: where);
          expect(2 * t.dims.inner, lessThanOrEqualTo(1.6 * t.dims.drop + 0.01), reason: where);
          expect(2 * t.dims.inner, greaterThan(t.dims.drop), reason: where);
          final ra = plan.pipeFigureRect(t.a, t.b, plan.figure), rb = plan.pipeFigureRect(t.b, t.a, plan.figure);
          final side = t.n * plan.figureSide[e.key]!;
          double across(Rect r) => (r.center - t.from).dx * side.dx + (r.center - t.from).dy * side.dy;
          expect(across(ra), greaterThan(0));
          expect(across(rb), greaterThan(0), reason: '$where: las dos cifras, del mismo lado');
          for (final r in [ra, rb]) {
            expect((Offset.zero & paper).inflate(0.5).contains(r.topLeft), isTrue, reason: where);
            expect((Offset.zero & paper).inflate(0.5).contains(r.bottomRight), isTrue, reason: where);
          }
          // Cada cifra, junto a la casa de su dueño, a 8 dp o más de su círculo.
          expect((ra.center - plan.at[t.a]!).distance, lessThan((ra.center - plan.at[t.b]!).distance));
          expect((rb.center - plan.at[t.b]!).distance, lessThan((rb.center - plan.at[t.a]!).distance));
          for (final (r, id) in [(ra, t.a), (rb, t.b)]) {
            expect(_gap(r, plan.at[id]!), greaterThanOrEqualTo(plan.radius(id) + RoutePlan.figureClear - 0.01));
          }
          // Del lado contrario al nombre de su casa, si va al costado del tubo (salvo la tía y el
          // nodo en "recibir": sus nombres van a lados contrarios del mismo tubo).
          if (!(lv.id == 'r' && e.key == channelKey('tia', 'nodo'))) {
            for (final id in [t.a, t.b]) {
              final l = plan.labels[id]!.$1.center - plan.at[id]!;
              expect(l.dx * side.dx + l.dy * side.dy, lessThan(plan.radius(id)), reason: '$where: nombre de $id');
            }
          }
        }
        // El nombre del jugador, siempre debajo.
        final me = plan.labels['tu']!.$1;
        expect(me.top, greaterThan(plan.at['tu']!.dy), reason: lv.id);
      }
    });
  });

  group('Encaje en el papel (n1, n2, r, d)', () {
    // Teléfonos de 360×640, 360×740, 412×915 y 413×875, la ventana de Linux por defecto (420×860) y
    // una más alta y estrecha, como la usa la persona.
    for (final screen in const [
      Size(360, 640),
      Size(360, 740),
      Size(412, 915),
      Size(413, 875),
      Size(420, 860),
      Size(380, 1000),
    ]) {
      for (final scale in const [1.0, 1.3]) {
        testWidgets('a ${screen.width.round()}×${screen.height.round()} (texto ×$scale): ninguna casa, nombre ni cifra '
            'fuera; plano estirado al papel; gota por regla', (tester) async {
          tester.view.physicalSize = screen * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          final papers = await _papers(tester, ruta, size: screen, textScale: scale);
          for (final lv in ruta.levels) {
            final paper = papers[lv.id]!;
            final box = (Offset.zero & paper).inflate(0.5);
            final house = RoutePlan.pipeHouse(paper);
            expect(house, inInclusiveRange(18, 24));
            final plan = _plan(lv, paper, scale: scale);
            final where = '${lv.id} a ${screen.width.round()}×${screen.height.round()}';
            for (final id in plan.at.keys) {
              expect(plan.radius(id), house * ((ruta.nodes.firstWhere((n) => n.id == id).big) ? 1.35 : 1));
              for (final r in plan.outline(id)) {
                expect(box.contains(r.topLeft) && box.contains(r.bottomRight), isTrue, reason: '$where: $id sale ($r)');
              }
            }
            // Ningún tubo pasa del 75 % del alto.
            for (final t in plan.tubes.values) {
              final len = (plan.at[t.a]! - plan.at[t.b]!).distance;
              expect(len, lessThanOrEqualTo(0.75 * paper.height + 0.01), reason: '$where ${t.a}-${t.b}');
            }
            // Estirado: el plano llega a los márgenes de arriba y abajo (o el tubo más largo, al 75 %).
            final ys = plan.at.values.map((p) => p.dy);
            final top = ys.reduce(math.min), bottom = ys.reduce(math.max);
            final longest = plan.tubes.values.map((t) => (plan.at[t.a]! - plan.at[t.b]!).distance).reduce(math.max);
            final atLimit = (longest - 0.75 * paper.height).abs() < 0.5;
            if (!atLimit) {
              expect(paper.height - bottom, lessThanOrEqualTo(house + RoutePlan.fitMarginV + 8), reason: where);
              expect(top, lessThanOrEqualTo(house + RoutePlan.fitMarginV + 8), reason: where);
            }
            // La gota: la regla, o medio dp menos cada vez si no cabe; nunca > 40 % de D.
            final d = plan.dims.drop;
            final tubes = plan.tubes.length;
            final rule = math.min((2 * house * PipeDims.factor(tubes)).clamp(9.0, 14.0), 0.8 * house);
            expect(d, inInclusiveRange(PipeDims.minDrop, PipeDims.maxDrop), reason: where);
            expect(d, lessThanOrEqualTo(rule), reason: where);
            expect(d, lessThanOrEqualTo(0.4 * 2 * house), reason: where);
            for (final t in plan.tubes.values) {
              expect(t.dims, plan.dims);
              if (d > PipeDims.minDrop) expect(t.tight, isFalse, reason: '$where ${t.a}-${t.b}');
            }
            if (d + 0.5 <= rule && d > PipeDims.minDrop) {
              final fits = plan.tubes.values.every((t) {
                final u = t.u, len = (t.to - t.from).distance;
                return PipeDims.fitsIn(len - 2 * (d + 0.5) * 0.375, t.capacity, PipeDims.along(u) * (d + 0.5));
              });
              expect(fits, isFalse, reason: '$where: cabría una gota mayor');
            }
          }
        });
      }
    }

    test('la tía (`edge`), cortada por el borde de arriba: se ve el 50–60 %, con su nombre y su cifra dentro', () {
      final r = ruta.levels.firstWhere((l) => l.id == 'r');
      for (final paper in const [Size(340, 400), Size(392, 675)]) {
        final plan = _plan(r, paper);
        final p = plan.at['tia']!, rad = plan.radius('tia');
        expect(plan.isEdge('tia'), isTrue);
        // Parte visible del círculo, con el centro a h dentro del papel.
        final h = p.dy / rad;
        final visible = 0.5 + (math.asin(h) + h * math.sqrt(1 - h * h)) / math.pi;
        expect(visible, inInclusiveRange(0.5, 0.6));
        final name = plan.labels['tia']!.$1;
        expect((Offset.zero & paper).contains(name.topLeft), isTrue);
        final t = plan.tubes[channelKey('tia', 'nodo')]!;
        final fig = plan.pipeFigureRect('tia', 'nodo', plan.figure);
        expect((Offset.zero & paper).contains(fig.topLeft) && (Offset.zero & paper).contains(fig.bottomRight), isTrue);
        expect(t.from.dy, greaterThan(0));
      }
    });

    test('n1: Tomás arriba y tú abajo, un tubo largo; la gota más grande con un tubo que con varios', () {
      const paper = Size(392, 675);
      final n1 = ruta.levels.firstWhere((l) => l.id == 'n1'), n2 = ruta.levels.firstWhere((l) => l.id == 'n2');
      final p1 = _plan(n1, paper), p2 = _plan(n2, paper);
      final len = (p1.at['tomas']! - p1.at['tu']!).distance;
      expect(len, greaterThan(0.6 * paper.height));
      expect(p1.dims.drop, 14);
      expect(p2.dims.drop, lessThan(p1.dims.drop));
      expect(p2.dims.drop, (2 * RoutePlan.pipeHouse(paper) * 0.30 * 2).floorToDouble() / 2);
    });

    test('al cambiar el tamaño del papel, la gota se recalcula', () {
      final r = ruta.levels.firstWhere((l) => l.id == 'd');
      expect(_plan(r, const Size(340, 330)).dims.drop, lessThan(_plan(r, const Size(412, 600)).dims.drop));
    });
  });

  group('Franja de los globos y papel', () {
    setUpAll(_loadFonts);

    testWidgets('el alto calculado de cada globo es el que sale en pantalla', (tester) async {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final g = RouteGame(ruta);
      for (final scale in const [1.0, 1.3]) {
        for (var i = 0; i < ruta.levels.length; i++) {
          final b = g.bubblesOf(i);
          final all = [
            for (final s in b.says) (s.name == 'tu' ? 'Daniela' : 'Tomás', _t(s.text)),
            for (final h in b.hints) (null, _t(h)),
          ];
          for (final (name, text) in all) {
            late double want;
            await tester.pumpWidget(
              MaterialApp(
                theme: ThemeData(fontFamily: 'Roboto'),
                home: MediaQuery(
                  data: MediaQueryData(size: const Size(360, 640), textScaler: TextScaler.linear(scale)),
                  child: Material(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: 340,
                        child: Builder(
                          builder: (context) {
                            want = TableBubble.heightFor(
                              context,
                              name: name,
                              text: text,
                              more: name != null,
                              width: 340,
                            );
                            return Align(
                              alignment: Alignment.topCenter,
                              child: TableBubble(name: name, text: text, more: name != null),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            expect(tester.getSize(find.byType(TableBubble)).height, closeTo(want, 0.01), reason: text);
          }
        }
      }
    });

    testWidgets('sin tuberías, la franja de siempre (132 dp) en todos los niveles', (tester) async {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final off = await _paperRects(tester, ruta, pipe: false);
      expect(off.values.map((p) => p.height).toSet(), {400});
      // Con tuberías, la franja nunca es más alta: el papel empieza igual de arriba o más.
      final on = await _paperRects(tester, ruta);
      for (final id in on.keys) {
        expect(on[id]!.top, lessThanOrEqualTo(off[id]!.top), reason: id);
      }
      // n2, con globos de dos líneas, sube.
      expect(on['n2']!.top, lessThan(off['n2']!.top - 20));
    });
  });

  group('Partida con tuberías', () {
    for (final reduce in [false, true]) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('a 360×640 hasta Terminar (${reduce ? 'sin' : 'con'} animaciones, texto ×$scale)', (tester) async {
          tester.view.physicalSize = const Size(720, 1280);
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          var done = false;
          await tester.pumpWidget(
            _phone(
              RouteView(spec: ruta, text: _t, onComplete: () => done = true, pipe: true),
              reduce: reduce,
              textScale: scale,
            ),
          );
          final dTries = [
            ['tu', 'nodo', 'tomas', 'yosvany'],
            ['tu', 'nodo', 'tomas', 'yosvany'],
            ['tu', 'nodo', 'mayra', 'yosvany'],
          ];
          final paths = <String, List<String>>{
            'n1': ['tu', 'tomas'],
            'n2': ['tu', 'tomas', 'mayra'],
            'r': ['tu', 'nodo', 'tomas'],
            'd': const [],
          };
          bool has(String k) => find.byKey(ValueKey(k)).evaluate().isNotEmpty;
          var sawTag = false;
          // El papel de cada nivel: no cambia a mitad de nivel (ni durante las animaciones).
          final papers = <String, Rect>{};
          final hinted = <String>{};
          void check() {
            if (done) return;
            final level = ruta.levels.map((l) => l.id).firstWhere((id) => has('route-level-$id'));
            final paper = tester.getRect(find.byType(TablePaper));
            expect(paper, papers.putIfAbsent(level, () => paper), reason: '$level: el papel se movió');
            // El globo que haya, entero dentro de su franja (sin pisar el papel ni hacer scroll),
            // salvo si la franja ya está en su máximo (letra grande: entonces se desplaza, como antes).
            final band = paper.top - 36 - 6;
            expect(band, lessThanOrEqualTo(routeBubbleBand + 0.01));
            if (band > routeBubbleBand - 0.5) return;
            for (final k in ['route-say', 'route-pinned', 'route-hint-text']) {
              final f = find.byKey(ValueKey(k));
              if (f.evaluate().isEmpty) continue;
              expect(tester.getRect(f).bottom, lessThanOrEqualTo(paper.top - 6 + 0.01), reason: '$level: $k');
            }
          }

          for (var i = 0; i < 400 && !done; i++) {
            expect(tester.takeException(), isNull);
            check();
            sawTag |= has('route-part-tag');
            // Una vez por nivel, la pista (el globo sin nombre).
            if (has('route-hint')) {
              final level = ruta.levels.map((l) => l.id).firstWhere((id) => has('route-level-$id'));
              if (hinted.add(level)) {
                await tester.tap(find.byKey(const ValueKey('route-hint')));
                await tester.pump();
                expect(has('route-hint-text'), isTrue);
                check();
              }
            }
            if (has('route-pay')) {
              final level = paths.keys.firstWhere((id) => has('route-level-$id'));
              final path = level == 'd' ? dTries.removeAt(0) : paths[level]!;
              for (final n in path) {
                await tester.tap(find.byKey(ValueKey('route-node-$n')));
                await tester.pump();
              }
              await tester.tap(find.byKey(const ValueKey('route-pay')));
              for (var k = 0; k < 40; k++) {
                await tester.pump(const Duration(milliseconds: 100));
                check();
              }
            } else if (has('route-receive')) {
              await tester.tap(find.byKey(const ValueKey('route-receive')));
              for (var k = 0; k < 40; k++) {
                await tester.pump(const Duration(milliseconds: 100));
                check();
              }
            } else if (has('route-next')) {
              await tester.tap(find.byKey(const ValueKey('route-next')));
            } else if (has('route-finish')) {
              await tester.tap(find.byKey(const ValueKey('route-finish')));
            } else {
              await tester.tapAt(const Offset(180, 300));
            }
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(done, isTrue);
          expect(dTries, isEmpty);
          expect(papers.keys, ruta.levels.map((l) => l.id));
          expect(hinted, papers.keys.toSet());
          // n2 tiene globos cortos: el papel sube (sin tuberías, 400 dp a 360×640).
          if (scale == 1) expect(papers['n2']!.height, greaterThan(400 + 20));
          expect(sawTag, isTrue, reason: '"N de total" junto a Yosvany');
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('Capturas', () {
    setUpAll(_loadFonts);

    // Medidas de cada tubo por nivel y pantalla (con ROUTE_PIPE_OUT, en medidas.txt).
    testWidgets('medidas de los tubos', (tester) async {
      final lines = <String>[];
      for (final screen in const [Size(360, 640), Size(412, 915), Size(413, 875)]) {
        tester.view.physicalSize = screen * 2;
        tester.view.devicePixelRatio = 2;
        final papers = await _papers(tester, ruta, size: screen);
        lines.add('${screen.width.round()}×${screen.height.round()}');
        for (final lv in ruta.levels) {
          final paper = papers[lv.id]!;
          final plan = _plan(lv, paper);
          lines.add(
            '  ${lv.id}: papel ${paper.width.round()}×${paper.height.round()} · casa Ø${(2 * RoutePlan.pipeHouse(paper)).toStringAsFixed(0)} · gota ${plan.dims.drop}',
          );
          for (final t in plan.tubes.values) {
            final c2c = (plan.at[t.a]! - plan.at[t.b]!).distance, mouth = (t.to - t.from).distance;
            lines.add(
              '    ${t.a}–${t.b}: ${t.capacity} gotas · centro a centro ${c2c.toStringAsFixed(0)} · boca a boca '
              '${mouth.toStringAsFixed(0)} · útil ${t.usable.toStringAsFixed(0)} · paso ${t.step.toStringAsFixed(1)} · '
              'llenado ${(100 * t.fill).toStringAsFixed(0)} %${t.tight ? ' (APRETADO)' : ''}',
            );
          }
        }
        // El alto de papel que haría falta para que ningún tubo vaya apretado (mismo ancho).
        for (final lv in ruta.levels) {
          final w = papers[lv.id]!.width;
          bool ok(double h) => !_plan(lv, Size(w, h)).tubes.values.any((t) => t.tight);
          if (ok(papers[lv.id]!.height)) continue;
          var h = papers[lv.id]!.height;
          while (!ok(h) && h < 2000) {
            h += 1;
          }
          lines.add(
            '  ${lv.id}: sin apretar haría falta un papel de ${h.round()} dp de alto '
            '(faltan ${(h - papers[lv.id]!.height).round()} dp)',
          );
        }
      }
      tester.view.reset();
      if (out != null) {
        Directory(out).createSync(recursive: true);
        File('$out/medidas.txt').writeAsStringSync('${lines.join('\n')}\n');
      }
    });

    for (final screen in const [Size(360, 640), Size(412, 915), Size(413, 875)]) {
      final dir = '${screen.width.round()}x${screen.height.round()}';
      testWidgets('n1, n2, r y d en camino, a $dir', (tester) async {
        tester.view.physicalSize = screen * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final boundary = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(fontFamily: 'Roboto'),
            home: MediaQuery(
              data: MediaQueryData(size: screen),
              child: Material(
                child: RepaintBoundary(
                  key: boundary,
                  child: RouteView(spec: ruta, text: _t, onComplete: () {}, pipe: true),
                ),
              ),
            ),
          ),
        );
        Future<void> shot(String name) async {
          await tester.pump();
          expect(tester.takeException(), isNull);
          if (out == null) return;
          for (final img in tester.widgetList<Image>(find.byType(Image))) {
            await tester.runAsync(() => precacheImage(img.image, tester.element(find.byWidget(img))));
          }
          await tester.pump();
          final ro = tester.renderObject<RenderRepaintBoundary>(find.byKey(boundary));
          final png = await tester.runAsync(() async {
            final image = await ro.toImage(pixelRatio: 2);
            final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
            image.dispose();
            return bytes!;
          });
          Directory('$out/$dir').createSync(recursive: true);
          File('$out/$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
        }

        bool has(String k) => find.byKey(ValueKey(k)).evaluate().isNotEmpty;
        Future<void> talk() async {
          while (has('route-talk-next')) {
            await tester.tap(find.byKey(const ValueKey('route-talk-next')));
            await tester.pump();
          }
        }

        Future<void> trace(List<String> path) async {
          for (final n in path) {
            await tester.tap(find.byKey(ValueKey('route-node-$n')));
            await tester.pump();
          }
        }

        Future<void> wait(int ms) async {
          for (var k = 0; k < ms ~/ 50; k++) {
            await tester.pump(const Duration(milliseconds: 50));
          }
        }

        Future<void> settle() async {
          await wait(9000);
        }

        // n1
        await talk();
        await shot('n1-reposo');
        await trace(const ['tu', 'tomas']);
        await tester.tap(find.byKey(const ValueKey('route-pay')));
        await wait(500);
        await shot('n1-apartando');
        await wait(700);
        await shot('n1-pasando');
        await wait(400);
        await shot('n1-pasando-2');
        await settle();
        await talk();
        await tester.tap(find.byKey(const ValueKey('route-next')));
        await tester.pump();
        // n2
        await talk();
        await shot('n2-reposo');
        await trace(const ['tu', 'tomas', 'mayra']);
        await tester.tap(find.byKey(const ValueKey('route-pay')));
        await wait(1050);
        await shot('n2-apartadas-en-dos-tubos');
        await settle();
        await talk();
        await tester.tap(find.byKey(const ValueKey('route-next')));
        await tester.pump();
        // r
        await talk();
        await shot('r-reposo');
        await tester.tap(find.byKey(const ValueKey('route-receive')));
        await wait(700);
        await shot('r-tiembla');
        await settle();
        await talk();
        await trace(const ['tu', 'nodo', 'tomas']);
        await tester.tap(find.byKey(const ValueKey('route-pay')));
        await settle();
        await tester.tap(find.byKey(const ValueKey('route-receive')));
        await settle();
        await talk();
        await tester.tap(find.byKey(const ValueKey('route-next')));
        await tester.pump();
        // d
        await talk();
        await shot('d-reposo');
        await trace(const ['tu', 'nodo', 'tomas', 'yosvany']);
        await tester.tap(find.byKey(const ValueKey('route-pay')));
        await wait(1450);
        await shot('d-entero-falla-tiembla');
        await wait(600);
        await shot('d-entero-vuelven');
        await settle();
        await talk();
        await tester.tap(find.byKey(const ValueKey('route-pay')));
        await wait(900);
        await shot('d-parte1-apartando');
        await settle();
        await shot('d-en-camino-parte1-globo');
        await talk();
        await shot('d-en-camino-parte1');
        await trace(const ['tu', 'nodo', 'mayra', 'yosvany']);
        await tester.tap(find.byKey(const ValueKey('route-pay')));
        await wait(1000);
        await shot('d-parte2-apartando');
        await wait(1000);
        await shot('d-todo-en-camino');
        for (var k = 1; k <= 5; k++) {
          await wait(450);
          await shot('d-liquida-$k');
        }
        await settle();
        await shot('d-cobrado');
      });
    }
  });
}

/// El papel de cada nivel (empezando en él, como al retomar a mitad).
Future<Map<String, Size>> _papers(
  WidgetTester tester,
  RouteSpec ruta, {
  Size size = const Size(360, 640),
  double textScale = 1,
  bool pipe = true,
}) async =>
    (await _paperRects(tester, ruta, size: size, textScale: textScale, pipe: pipe)).map((k, v) => MapEntry(k, v.size));

Future<Map<String, Rect>> _paperRects(
  WidgetTester tester,
  RouteSpec ruta, {
  Size size = const Size(360, 640),
  double textScale = 1,
  bool pipe = true,
}) async {
  final out = <String, Rect>{};
  for (var i = 0; i < ruta.levels.length; i++) {
    final lv = ruta.levels[i];
    await tester.pumpWidget(
      _phone(
        RouteView(
          key: ValueKey(lv.id),
          spec: ruta,
          text: _t,
          onComplete: () {},
          pipe: pipe,
          initialLog: [for (final l in ruta.levels.take(i)) l.id],
        ),
        size: size,
        textScale: textScale,
      ),
    );
    out[lv.id] = tester.getRect(find.byType(TablePaper));
  }
  return out;
}

RoutePlan _plan(RouteLevel lv, Size paper, {double scale = 1}) {
  final ruta = _chapter().minigames['ruta'] as RouteSpec;
  final scaler = TextScaler.linear(scale);
  Size measure(String s) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: hand(RoutePlan.pipeNameSize(paper))),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    return Size(tp.width + 2, tp.height);
  }

  return RoutePlan(
    size: paper,
    level: lv,
    nodes: {for (final n in ruta.nodes) n.id: n},
    names: {
      for (final n in ruta.nodes)
        if (lv.layout.containsKey(n.id)) n.id: n.name == null ? 'Danielaaaa…' : _t(n.name!),
    },
    measure: measure,
    figure: Size(20 * scale, 17 * scale),
    pipe: true,
  );
}

/// Lo que hay del rectángulo [r] al punto [p].
double _gap(Rect r, Offset p) {
  final dx = math.max(0.0, math.max(r.left - p.dx, p.dx - r.right));
  final dy = math.max(0.0, math.max(r.top - p.dy, p.dy - r.bottom));
  return math.sqrt(dx * dx + dy * dy);
}

Widget _phone(Widget child, {bool reduce = true, double textScale = 1, Size size = const Size(360, 640)}) =>
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: size, disableAnimations: reduce, textScaler: TextScaler.linear(textScale)),
        child: Scaffold(
          body: SizedBox(width: size.width, height: size.height, child: child),
        ),
      ),
    );

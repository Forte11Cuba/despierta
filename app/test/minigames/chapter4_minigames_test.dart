// Minijuegos del capítulo 4 con los datos del guion: "Dos cubos" (channel) y "La ruta" (route).
// La lógica (agua paso a paso, tramo a tramo, hacer hueco) y las pantallas a 360×640 sin desbordes.

import 'dart:io';

import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/minigames/channel/channel_game.dart';
import 'package:despierta/minigames/channel/channel_view.dart';
import 'package:despierta/minigames/route/route_game.dart';
import 'package:despierta/minigames/route/route_view.dart';
import 'package:despierta/minigames/table/table_stage.dart' show TablePaper;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/sites.dart';

Chapter _chapter({bool named = false}) => parseChapter(
  named
      ? _withName(File('assets/content/chapters/04-the-lightning/script.yaml').readAsStringSync())
      : File('assets/content/chapters/04-the-lightning/script.yaml').readAsStringSync(),
  speakers: parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync()).keys.toSet(),
  folder: '04-the-lightning',
  sites: contentSites,
);

String _t(GText g) => g.resolve(Gender.n);

/// Un nombre de jugador largo (14 letras), para ver que no desborda.
const _longName = 'Hermenegildita';

/// Como el motor (StoryEngine.text): la variante y `{nombre}` sustituido.
String _named(GText g) => g.resolve(Gender.n).replaceAll('{nombre}', _longName);

/// El guion con el jugador como `{nombre}` (en vez de "Tú") en las etiquetas, las hojas y "La
/// cadena", por si el guion aún no lo trae.
String _withName(String yaml) => yaml
    .replaceAll(RegExp(r'you: Tú$', multiLine: true), 'you: "{nombre}"')
    .replaceAll('Tú 9 · Tomás 1', '{nombre} 9 · Tomás 1');

Widget _phone(Widget child, {bool reduce = true, double textScale = 1}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(360, 640),
      disableAnimations: reduce,
      textScaler: TextScaler.linear(textScale),
    ),
    child: Scaffold(body: SizedBox(width: 360, height: 640, child: child)),
  ),
);

void _small(WidgetTester tester) {
  tester.view.physicalSize = const Size(720, 1280);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

void main() {
  final ch = _chapter();
  final cubos = ch.minigames['cubos'] as ChannelSpec;
  final ruta = ch.minigames['ruta'] as RouteSpec;
  final named = _chapter(named: true);
  final cubosNamed = named.minigames['cubos'] as ChannelSpec;
  final rutaNamed = named.minigames['ruta'] as RouteSpec;

  test('el jugador es {nombre} en las etiquetas de "Dos cubos" y "La ruta"', () {
    expect(_named(cubosNamed.labels['you']!), _longName);
    expect(_named(rutaNamed.labels['you']!), _longName);
    final close = cubosNamed.steps.firstWhere((s) => s.kind == ChannelStepKind.close);
    expect(_named(close.line!), contains(_longName));
  });

  group('Dos cubos', () {
    test('el agua cuadra paso a paso y el total no cambia', () {
      final g = ChannelGame(cubos);
      final totals = <int>[];
      var refused = false;
      var picked = false;
      while (!g.done) {
        final s = g.current!;
        switch (s.kind) {
          case ChannelStepKind.say:
            g.tap();
          case ChannelStepKind.open:
            expect(g.jars, {'tu': 10, 'tomas': 0});
            g.open();
            expect(g.cubes, {'tu': 10, 'tomas': 0});
            expect(g.sheet, {'tu': 10, 'tomas': 0}, reason: 'La primera hoja, firmada al abrir');
            expect(g.sheets, 1);
            expect(g.jars['tu'], 0);
          case ChannelStepKind.water:
            expect(s.sizes, [1, 10, 20, 500]);
            expect(g.pickBucket(20), isFalse);
            expect(g.feedback?.text, s.wrong);
            g.tap();
            expect(g.current, same(s), reason: 'Tras el fallo, se vuelve a elegir');
            expect(g.pickBucket(10), isTrue);
            expect(g.picked, 10);
            expect(g.pickedIndex, 1);
            picked = true;
          case ChannelStepKind.pay:
            final sheets = g.sheets;
            if (s.from == channelYou) {
              g.pay();
            } else {
              g.tap();
            }
            if (g.feedback != null) {
              refused = true;
              expect(g.cubes, {'tu': 7, 'tomas': 3}, reason: 'No se pasa más de lo que hay en tu cubo');
              expect(g.sheets, sheets, reason: 'Sin pago, sin hoja nueva');
              g.tap();
            } else {
              expect(g.sheets, sheets + 1, reason: 'Cada pago, una hoja nueva');
              expect(g.sheet, g.cubes);
            }
          case ChannelStepKind.ask:
            expect(g.answer(1), isFalse);
            expect(g.feedback, isNotNull);
            expect(g.answer(0), isTrue);
          case ChannelStepKind.close:
            expect(g.cubes, {'tu': 9, 'tomas': 1});
            g.close();
            expect(g.jars, {'tu': 9, 'tomas': 1});
            expect(g.closed, isTrue);
          case ChannelStepKind.finish:
            g.finish();
        }
        if (g.cubes != null) totals.add(g.cubes!.values.reduce((a, b) => a + b));
      }
      expect(refused, isTrue);
      expect(picked, isTrue);
      expect(totals.toSet(), {10});
      // Las dos líneas de la cadena, las del guion: la de abrir y la de cerrar.
      final open = cubos.steps.firstWhere((s) => s.kind == ChannelStepKind.open);
      final close = cubos.steps.firstWhere((s) => s.kind == ChannelStepKind.close);
      expect(g.chainLines.map(_t), [_t(open.line!), _t(close.line!)]);
    });

    test('se retoma a mitad con el registro', () {
      final g = ChannelGame(cubos);
      for (var i = 0; i < 14; i++) {
        final s = g.current!;
        if (s.kind == ChannelStepKind.open) {
          g.open();
        } else if (s.kind == ChannelStepKind.water) {
          g.pickBucket(s.pick);
        } else if (s.kind == ChannelStepKind.pay && s.from == channelYou) {
          g.pay();
          if (g.feedback != null) g.tap();
        } else if (s.kind == ChannelStepKind.ask) {
          g.answer(s.options.indexWhere((o) => o.correct));
        } else {
          g.tap();
        }
      }
      expect(g.picked, isNotNull, reason: 'A mitad: ya eligió el cubo');
      final again = ChannelGame(cubos)..replay(g.log);
      expect(again.step, g.step);
      expect(again.cubes, g.cubes);
      expect(again.picked, g.picked);
      expect(again.sheet, g.sheet);
    });

    for (final (scale, anim, withName) in [
      (1.0, false, false),
      (1.3, false, false),
      (1.3, true, false),
      (1.3, true, true),
    ]) {
      testWidgets('a 360×640, sin desbordes, hasta Terminar (texto ×$scale${anim ? ', con animaciones' : ''}'
          '${withName ? ', nombre de 14 letras' : ''})', (tester) async {
        _small(tester);
        var done = false;
        var sawName = false;
        await tester.pumpWidget(
          _phone(
            ChannelView(
              spec: withName ? cubosNamed : cubos,
              text: withName ? _named : _t,
              onComplete: () => done = true,
              gender: 'f',
            ),
            reduce: !anim,
            textScale: scale,
          ),
        );
        bool has(String k) => find.byKey(ValueKey(k)).hitTestable().evaluate().isNotEmpty;
        for (var i = 0; i < 120 && !done; i++) {
          expect(tester.takeException(), isNull);
          final key = [
            'channel-open',
            'channel-bucket-10',
            'channel-next',
            'channel-pay',
            'channel-option-0',
            'channel-close',
            'channel-finish',
          ].where(has).firstOrNull;
          if (find.textContaining(_longName).evaluate().isNotEmpty) sawName = true;
          if (key != null) {
            await tester.tap(find.byKey(ValueKey(key)).hitTestable().first);
          }
          await tester.pump(const Duration(milliseconds: 700));
        }
        expect(done, isTrue);
        expect(sawName, withName);
        expect(tester.takeException(), isNull);
      });
    }
    for (final anim in [false, true]) {
      testWidgets('las libretas tachan el reparto anterior y apuntan el nuevo debajo'
          '${anim ? ', con animaciones' : ', sin animaciones'}', (tester) async {
        _small(tester);
        var done = false;
        await tester.pumpWidget(
          _phone(
            ChannelView(spec: cubos, text: _t, onComplete: () => done = true, gender: 'f'),
            reduce: !anim,
          ),
        );
        bool has(String k) => find.byKey(ValueKey(k)).hitTestable().evaluate().isNotEmpty;
        bool shown(String k) => find.byKey(ValueKey(k)).evaluate().isNotEmpty;
        // ¿Está tachado el renglón [row] de la libreta de [id]?
        bool struck(String id, int row) {
          final paint = find.descendant(
            of: find.byKey(ValueKey('channel-copy-$id-row-$row')),
            matching: find.byType(CustomPaint),
          );
          return (tester.widget(paint.first) as CustomPaint).foregroundPainter != null;
        }

        var checked = false;
        for (var i = 0; i < 120 && !done; i++) {
          expect(tester.takeException(), isNull);
          if (has('channel-close') && !checked) {
            // Tres repartos: 10/0, 7/3 (pagas 3) y 9/1 (Tomás paga 2); los dos primeros, tachados.
            for (final id in ['tu', 'tomas']) {
              expect(struck(id, 0) && struck(id, 1), isTrue, reason: '$id: los anteriores, tachados');
              expect(struck(id, 2), isFalse, reason: '$id: el último, sin tachar');
              expect(shown('channel-copy-$id-9-1'), isTrue);
              expect(shown('channel-copy-$id-row-3'), isFalse);
            }
            checked = true;
          }
          final key = [
            'channel-open',
            'channel-bucket-10',
            'channel-next',
            'channel-pay',
            'channel-option-0',
            'channel-close',
            'channel-finish',
          ].where(has).firstOrNull;
          if (key == 'channel-pay' && shown('channel-copy-tu-10-0')) {
            // El primer pago: con animaciones reducidas, el tachón está ya en el siguiente cuadro.
            await tester.tap(find.byKey(const ValueKey('channel-pay')).hitTestable().first);
            await tester.pump();
            expect(shown('channel-copy-tu-7-3') && shown('channel-copy-tomas-7-3'), isTrue);
            if (anim) {
              // Con animaciones, el tachón cruza y luego se escribe el nuevo.
              expect(struck('tu', 0), isFalse);
              await tester.pump(const Duration(milliseconds: 1000));
            }
            expect(struck('tu', 0) && struck('tomas', 0), isTrue);
            expect(struck('tu', 1), isFalse);
          } else if (key != null) {
            await tester.tap(find.byKey(ValueKey(key)).hitTestable().first);
          }
          await tester.pump(const Duration(milliseconds: 700));
        }
        expect(checked, isTrue);
        expect(done, isTrue);
      });
    }
  });

  group('La ruta', () {
    test('n1 y n2 por la ruta escrita; recibir no cabe, hacer hueco y otra vez', () {
      final g = RouteGame(ruta);
      void talk() {
        while (g.phase == RoutePhase.talk) {
          g.tap();
        }
      }

      talk();
      expect(g.phase, RoutePhase.pay);
      expect(g.touch('tomas'), isFalse, reason: 'La ruta empieza en quien paga');
      g
        ..touch('tu')
        ..touch('tomas');
      g.pay()!;
      g.runFlow();
      expect(g.water[channelKey('tu', 'tomas')], {'tu': 3, 'tomas': 7});
      talk();
      g.next();
      talk();
      g
        ..touch('tu')
        ..touch('tomas')
        ..touch('mayra');
      g.pay();
      g.runFlow();
      expect(g.water[channelKey('tomas', 'mayra')], {'tomas': 1, 'mayra': 7});
      talk();
      g.next();
      talk();
      expect(g.phase, RoutePhase.receive);
      // Recibir 5: falla en el tramo 2 y el agua vuelve tramo a tramo.
      final f = g.receive()!;
      expect(f.failsAt, 2);
      expect(g.step(), isTrue); // tia → nodo
      expect(g.water[channelKey('tia', 'nodo')], {'tia': 5, 'nodo': 5});
      expect(g.step(), isTrue); // tramo 2 en gris
      expect(g.greyHop, 2);
      expect(g.step(), isTrue); // vuelve
      expect(g.water[channelKey('tia', 'nodo')], {'tia': 10, 'nodo': 0});
      expect(g.step(), isFalse);
      talk();
      // Hacer hueco: pagar 5 a Tomás por el nodo.
      expect(g.phase, RoutePhase.pay);
      g
        ..touch('tu')
        ..touch('nodo')
        ..touch('tomas');
      g.pay();
      g.runFlow();
      expect(g.water[channelKey('nodo', 'tu')], {'nodo': 5, 'tu': 1});
      expect(g.phase, RoutePhase.receive);
      final again = g.receive()!;
      expect(again.ok, isTrue);
      g.runFlow();
      expect(g.water[channelKey('nodo', 'tu')], {'nodo': 0, 'tu': 6});
      talk();
      g.next();
      // d: partir el pago (lo prueba a fondo el test siguiente).
      _playSplit(g, const ['tomas', 'mayra']);
      g.next();
      talk();
      expect(g.phase, RoutePhase.finish);
      g.finish();
      expect(g.phase, RoutePhase.done);
    });

    for (final order in const [
      ['tomas', 'mayra'],
      ['mayra', 'tomas'],
    ]) {
      test('partir el pago, primero por ${order[0]} y luego por ${order[1]}', () {
        final g = RouteGame(ruta)..replay(const ['n1', 'n2', 'r']);
        expect(g.current.id, 'd');
        expect(g.current.split, isTrue);
        _playSplit(g, order);
        // Al final: Yosvany tiene 5 con Tomás y 2 con Mayra; a ti te queda 1.
        expect(g.water[channelKey('tu', 'nodo')], {'tu': 1, 'nodo': 5});
        expect(g.water[channelKey('tomas', 'yosvany')], {'tomas': 0, 'yosvany': 5});
        expect(g.water[channelKey('mayra', 'yosvany')], {'mayra': 2, 'yosvany': 2});
        expect(g.held, isEmpty);
        expect(g.litRoutes, hasLength(2));
      });
    }

    test('partir el pago: lo que espera en camino no se deshace al borrar; ruta sin sitio → full', () {
      final g = RouteGame(ruta)..replay(const ['n1', 'n2', 'r']);
      final d = g.current;
      while (g.phase == RoutePhase.talk) {
        g.tap();
      }
      expect(g.hint, same(d.hint));
      for (final n in _dPath('mayra')) {
        g.touch(n);
      }
      expect(g.pay()!.failsAt, 2);
      g.runFlow();
      expect(g.splitOn, isTrue);
      expect(g.hint, same(d.splitHint), reason: 'Tras el primer fallo, split.hint');
      expect(g.path, _dPath('mayra'), reason: 'La ruta no se borra');
      expect(g.talk.map((s) => s.text), [d.routes[1].text, ...d.splitSay.map((s) => s.text)]);
      while (g.phase == RoutePhase.talk) {
        g.tap();
      }
      expect(g.partFor(g.path), 2);
      g.pay();
      expect(g.sent, 2);
      expect(g.held[channelKey('nodo', 'mayra')], {'nodo': 2});
      expect(g.talk.single.text, d.splitHeld);
      while (g.phase == RoutePhase.talk) {
        g.tap();
      }
      // Borrar la ruta no deshace lo que ya está en camino.
      g.touch('tu');
      g.clear();
      expect(g.sent, 2);
      expect(g.water[channelKey('tu', 'nodo')]!['tu'], 4);
      // La misma ruta, ya sin sitio: parpadea en gris y sale split.full.
      for (final n in _dPath('mayra')) {
        g.touch(n);
      }
      expect(g.grey, ('nodo', 'mayra'));
      expect(g.greyBlink, isTrue);
      expect(g.path, isEmpty);
      expect(g.talk.single.text, d.splitFull);
      while (g.phase == RoutePhase.talk) {
        g.tap();
      }
      for (final n in _dPath('tomas')) {
        g.touch(n);
      }
      expect(g.partFor(g.path), 3);
      g.pay();
      expect(g.phase, RoutePhase.flowing);
      g.runFlow();
      expect(g.talk.first.text, d.splitDone);
    });

    test('con un globo, tocar una casa lo pasa; en el último, cuenta como el primer toque', () {
      final g = RouteGame(ruta);
      final n = g.talk.length;
      expect(n, greaterThan(1));
      // Un toque en una casa con el primer globo: solo pasa el globo.
      expect(g.touch('tu'), isFalse);
      expect(g.talk.length, n - 1);
      while (g.talk.length > 1) {
        g.tap();
      }
      final last = g.talk.single;
      // En el último, tocar la casa del jugador lo cierra y empieza la ruta.
      expect(g.touch('tu'), isTrue);
      expect(g.phase, RoutePhase.pay);
      expect(g.path, ['tu']);
      // La instrucción se queda a la vista mientras se traza; al pagar se quita.
      expect(g.pinned, same(last));
      g.touch('tomas');
      g.pay();
      expect(g.pinned, isNull);
    });

    test('una ruta sin agua bastante falla y se vuelve a trazar', () {
      // n2 con una ruta imposible: pagar 3 de Tomás a Mayra… desde tu casa con un canal vacío.
      final g = RouteGame(ruta);
      while (g.phase == RoutePhase.talk) {
        g.tap();
      }
      g.water[channelKey('tu', 'tomas')] = {'tu': 1, 'tomas': 9};
      g
        ..touch('tu')
        ..touch('tomas');
      final f = g.pay()!;
      expect(f.failsAt, 1);
      g.runFlow();
      expect(g.water[channelKey('tu', 'tomas')], {'tu': 1, 'tomas': 9});
      while (g.phase == RoutePhase.talk) {
        g.tap();
      }
      expect(g.phase, RoutePhase.pay);
      expect(g.path, isEmpty);
    });

    testWidgets('con un nombre de 14 letras: se lee en su casa y en el botón, sin desbordes', (tester) async {
      _small(tester);
      await tester.pumpWidget(
        _phone(RouteView(spec: rutaNamed, text: _named, onComplete: () {}), reduce: false, textScale: 1.3),
      );
      for (var i = 0; i < 20 && find.byKey(const ValueKey('route-pay')).evaluate().isEmpty; i++) {
        expect(tester.takeException(), isNull);
        if (find.byKey(const ValueKey('route-talk-next')).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(const ValueKey('route-talk-next')));
        } else {
          await tester.tapAt(const Offset(180, 300));
        }
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(find.byKey(const ValueKey('route-pay')), findsOneWidget);
      // En el plano, cortado a 10 letras con "…".
      expect(find.text('${_longName.substring(0, 10)}…'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final scale in [1.0, 1.3]) {
      testWidgets('a 360×640, sin desbordes, hasta Terminar (con animaciones, texto ×$scale)', (tester) async {
        _small(tester);
        var done = false;
        await tester.pumpWidget(
          _phone(
            RouteView(spec: ruta, text: _t, onComplete: () => done = true),
            reduce: false,
            textScale: scale,
          ),
        );
        // d: entero por Tomás (falla), Mandar 3 por Tomás y Mandar 2 por Mayra.
        final dTries = [_dPath('tomas'), _dPath('tomas'), _dPath('mayra')];
        final paths = <String, List<String>>{
          'n1': ['tu', 'tomas'],
          'n2': ['tu', 'tomas', 'mayra'],
          'r': ['tu', 'nodo', 'tomas'],
          'd': const [],
        };
        bool has(String k) => find.byKey(ValueKey(k)).evaluate().isNotEmpty;
        var sawTag = false;
        for (var i = 0; i < 400 && !done; i++) {
          expect(tester.takeException(), isNull);
          sawTag |= has('route-part-tag');
          if (has('route-pay')) {
            final level = paths.keys.firstWhere((id) => has('route-level-$id'));
            final path = level == 'd' ? dTries.removeAt(0) : paths[level]!;
            for (final n in path) {
              await tester.tap(find.byKey(ValueKey('route-node-$n')));
              await tester.pump();
            }
            await tester.tap(find.byKey(const ValueKey('route-pay')));
            await tester.pump(const Duration(seconds: 2));
          } else if (has('route-receive')) {
            await tester.tap(find.byKey(const ValueKey('route-receive')));
            await tester.pump(const Duration(seconds: 2));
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
        expect(sawTag, isTrue, reason: '"3 de 5" junto a Yosvany');
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('los cuatro planos a 360×640 con texto ×1.3: nombres, casas y "N de total" sin pisarse ni salirse', (
      tester,
    ) async {
      _small(tester);
      for (final lv in rutaNamed.levels) {
        final done = rutaNamed.levels.takeWhile((l) => l.id != lv.id).map((l) => l.id).toList();
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _phone(
            RouteView(key: ValueKey(lv.id), spec: rutaNamed, text: _named, onComplete: () {}, initialLog: done),
            textScale: 1.3,
          ),
        );
        await tester.pump();
        // Rect.contains no cuenta el borde derecho ni el de abajo: medio punto de holgura.
        final paper = tester.getRect(find.byType(TablePaper)).inflate(0.5);
        if (lv.split) {
          // Una parte en camino: "3 de 5" junto a Yosvany.
          Future<void> tapKey(String k) async {
            await tester.tap(find.byKey(ValueKey(k)));
            await tester.pump();
          }

          while (find.byKey(const ValueKey('route-talk-next')).evaluate().isNotEmpty) {
            await tapKey('route-talk-next');
          }
          for (final n in _dPath('tomas')) {
            await tapKey('route-node-$n');
          }
          await tapKey('route-pay');
          while (find.byKey(const ValueKey('route-talk-next')).evaluate().isNotEmpty) {
            await tapKey('route-talk-next');
          }
          await tapKey('route-pay');
          expect(find.text('3 ${_named(rutaNamed.labels['of']!)} 5'), findsOneWidget);
        }
        final rects = <String, Rect>{};
        for (final id in lv.layout.keys) {
          final node = rutaNamed.nodes.firstWhere((n) => n.id == id);
          final name = tester.getRect(find.byKey(ValueKey('route-name-$id')));
          expect(paper.contains(name.topLeft) && paper.contains(name.bottomRight), isTrue, reason: '${lv.id}: $id');
          rects['name-$id'] = name;
          // Todas las casas enteras dentro del papel, con margen (ninguna cortada por el borde, decisión
          // de la persona del 10 dic 2026; antes la Tía de "Recibir" salía cortada arriba).
          final c = tester.getCenter(find.byKey(ValueKey('route-node-$id')));
          final r = RoutePlan.pipeHouse(tester.getSize(find.byType(TablePaper))) * (node.big ? RoutePlan.bigScale : 1);
          final house = Rect.fromCircle(center: c, radius: r);
          expect(
            paper.deflate(2).contains(house.topLeft) && paper.deflate(2).contains(house.bottomRight),
            isTrue,
            reason: '${lv.id}: la casa de $id, entera',
          );
          rects['house-$id'] = house;
          // El nombre también se toca, en 48 × 48 dp; la casa queda encima de los nombres.
          final hit = tester.getSize(find.byKey(ValueKey('route-name-hit-$id')));
          expect(hit.width >= 48 && hit.height >= 48, isTrue, reason: '${lv.id}: nombre de $id, $hit');
          final top = tester.hitTestOnBinding(c).path.map((e) => e.target).whereType<RenderObject>();
          expect(
            top.contains(tester.renderObject(find.byKey(ValueKey('route-node-$id')))),
            isTrue,
            reason: '${lv.id}: el centro de la casa de $id es de la casa',
          );
        }
        if (lv.split) {
          final tag = tester.getRect(find.byKey(const ValueKey('route-part-tag')));
          expect(paper.contains(tag.topLeft) && paper.contains(tag.bottomRight), isTrue, reason: 'N de total dentro');
          rects['tag'] = tag;
        }
        final keys = rects.keys.toList();
        for (var i = 0; i < keys.length; i++) {
          for (var j = i + 1; j < keys.length; j++) {
            expect(
              rects[keys[i]]!.intersect(rects[keys[j]]!).isEmpty || !rects[keys[i]]!.overlaps(rects[keys[j]]!),
              isTrue,
              reason: '${lv.id}: ${keys[i]} pisa ${keys[j]}',
            );
          }
        }
        expect(tester.takeException(), isNull);
      }
    });
  });
}

/// Nivel d: tu → nodo → [via] → yosvany.
List<String> _dPath(String via) => ['tu', 'nodo', via, 'yosvany'];

/// Juega el nivel d (partir el pago) en el orden [order]: entero por el primero (falla), Mandar por
/// el primero y Mandar por el segundo. Termina en Siguiente.
void _playSplit(RouteGame g, List<String> order) {
  void talk() {
    while (g.phase == RoutePhase.talk) {
      g.tap();
    }
  }

  final d = g.current;
  talk();
  expect(g.phase, RoutePhase.pay);
  for (final n in _dPath(order[0])) {
    expect(g.touch(n), isTrue);
  }
  expect(g.sendsPart, isFalse);
  final f = g.pay()!;
  expect(f.ok, isFalse, reason: 'No cabe entero por ninguna ruta');
  g.runFlow();
  expect(g.water[channelKey('tu', 'nodo')], {'tu': 6, 'nodo': 0}, reason: 'Las gotas vuelven');
  talk();
  expect(g.sendsPart, isTrue);
  final first = g.partFor(g.path);
  expect(first, order[0] == 'tomas' ? 3 : 2);
  g.pay();
  expect(g.sent, first);
  expect(g.phase, RoutePhase.talk);
  talk();
  for (final n in _dPath(order[1])) {
    expect(g.touch(n), isTrue);
  }
  expect(g.partFor(g.path), d.amount - first);
  g.pay();
  expect(g.phase, RoutePhase.flowing);
  g.runFlow();
  expect(g.sent, d.amount);
  expect(g.talk.first.text, d.splitDone);
  talk();
  expect(g.phase, RoutePhase.next);
}

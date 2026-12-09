// Minijuegos del capítulo 4 con los datos del guion: "Dos cubos" (channel) y "La ruta" (route).
// La lógica (agua paso a paso, tramo a tramo, hacer hueco) y las pantallas a 360×640 sin desbordes.

import 'dart:io';

import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/minigames/channel/channel_game.dart';
import 'package:despierta/minigames/channel/channel_view.dart';
import 'package:despierta/minigames/route/route_game.dart';
import 'package:despierta/minigames/route/route_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Chapter _chapter() => parseChapter(
  File('assets/content/chapters/04-the-lightning/script.yaml').readAsStringSync(),
  speakers: parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync()).keys.toSet(),
  folder: '04-the-lightning',
);

String _t(GText g) => g.resolve(Gender.n);

Widget _phone(Widget child, {bool reduce = true}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(size: const Size(360, 640), disableAnimations: reduce),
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

  group('Dos cubos', () {
    test('el agua cuadra paso a paso y el total no cambia', () {
      final g = ChannelGame(cubos);
      final totals = <int>[];
      var refused = false;
      while (!g.done) {
        final s = g.current!;
        switch (s.kind) {
          case ChannelStepKind.say:
            g.tap();
          case ChannelStepKind.open:
            g.open();
            expect(g.cubes, {'tu': 10, 'tomas': 0});
            expect(g.jars['tu'], 0);
          case ChannelStepKind.pay:
            if (s.from == channelYou) {
              g.pay();
            } else {
              g.tap();
            }
            if (g.feedback != null) {
              refused = true;
              expect(g.cubes, {'tu': 5, 'tomas': 5}, reason: 'No se pasa más de lo que hay en tu cubo');
              g.tap();
            }
          case ChannelStepKind.ask:
            expect(g.answer(1), isFalse);
            expect(g.feedback, isNotNull);
            expect(g.answer(0), isTrue);
          case ChannelStepKind.close:
            expect(g.cubes, {'tu': 9, 'tomas': 1});
            g.close();
            expect(g.jars, {'tu': 9, 'tomas': 1});
          case ChannelStepKind.finish:
            g.finish();
        }
        if (g.cubes != null) totals.add(g.cubes!.values.reduce((a, b) => a + b));
      }
      expect(refused, isTrue);
      expect(totals.toSet(), {10});
      expect(g.chainLines.map(_t), ['Abrir canal: 10', 'Cerrar canal: 9 y 1']);
    });

    test('se retoma a mitad con el registro', () {
      final g = ChannelGame(cubos);
      for (var i = 0; i < 5; i++) {
        final s = g.current!;
        if (s.kind == ChannelStepKind.open) {
          g.open();
        } else if (s.kind == ChannelStepKind.pay) {
          g.pay();
        } else {
          g.tap();
        }
      }
      final again = ChannelGame(cubos)..replay(g.log);
      expect(again.step, g.step);
      expect(again.cubes, g.cubes);
    });

    testWidgets('a 360×640, sin desbordes, hasta Terminar', (tester) async {
      _small(tester);
      var done = false;
      await tester.pumpWidget(_phone(ChannelView(spec: cubos, text: _t, onComplete: () => done = true, gender: 'f')));
      bool has(String k) => find.byKey(ValueKey(k)).evaluate().isNotEmpty;
      for (var i = 0; i < 80 && !done; i++) {
        final key = [
          'channel-open',
          'channel-pay',
          'channel-option-0',
          'channel-close',
          'channel-finish',
        ].where(has).firstOrNull;
        if (key != null) {
          await tester.tap(find.byKey(ValueKey(key)));
        } else {
          await tester.tapAt(const Offset(180, 300));
        }
        await tester.pumpAndSettle();
      }
      expect(done, isTrue);
      expect(tester.takeException(), isNull);
    });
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
      talk();
      expect(g.phase, RoutePhase.finish);
      g.finish();
      expect(g.phase, RoutePhase.done);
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

    testWidgets('a 360×640, sin desbordes, hasta Terminar (con animaciones)', (tester) async {
      _small(tester);
      var done = false;
      await tester.pumpWidget(_phone(RouteView(spec: ruta, text: _t, onComplete: () => done = true), reduce: false));
      const paths = {
        'n1': ['tu', 'tomas'],
        'n2': ['tu', 'tomas', 'mayra'],
        'r': ['tu', 'nodo', 'tomas'],
      };
      bool has(String k) => find.byKey(ValueKey(k)).evaluate().isNotEmpty;
      for (var i = 0; i < 120 && !done; i++) {
        expect(tester.takeException(), isNull);
        if (has('route-pay')) {
          final level = paths.keys.firstWhere((id) => has('route-level-$id'));
          for (final n in paths[level]!) {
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
      expect(tester.takeException(), isNull);
    });
  });
}

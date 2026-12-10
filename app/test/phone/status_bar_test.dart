// La barra de estado del teléfono: el botón de menú a la izquierda (48 dp tocables, sin salirse de
// la barra), la hora en el centro y señal, wifi y batería juntos a la derecha. Con el indicador de
// la tasa en la barra, la hora pasa a la derecha, delante de los iconos. A 360×640 y 420×876, con
// la letra normal y la grande (1,3), en cada tipo de pantalla.

import 'dart:io';

import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _mf = '${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts';

Finder _key(String k) => find.byKey(ValueKey(k));

const _bar = 28.0;

/// Lo que se ve en cada pantalla: si hay hora y si va el indicador de la tasa.
typedef _Case = ({
  String name,
  String? start,
  bool clock,
  bool hud,
  Future<void> Function(WidgetTester, GameController)? go,
});

Future<void> _openApp(WidgetTester tester, GameController c, String app) async {
  final e = c.engine;
  if (e.screenApp != 'home') e.goBack();
  e.openApp(app);
  await tester.pump(const Duration(milliseconds: 300));
}

final List<_Case> _cases = [
  (name: 'configuración', start: null, clock: false, hud: false, go: null),
  (name: 'viñeta', start: '01-melting-money/s1-manana', clock: false, hud: false, go: null),
  (name: 'minijuego', start: '01-melting-money/s4-press', clock: false, hud: false, go: null),
  (name: 'bloqueo con el indicador (cap. 1)', start: '01-melting-money/s1-telefono', clock: true, hud: true, go: null),
  (name: 'inicio', start: '06-the-plaza/s3-comprar', clock: true, hud: false, go: null),
  (
    name: 'Naranjita › Enviar',
    start: '06-the-plaza/s3-comprar',
    clock: true,
    hud: false,
    go: (tester, c) async {
      await _openApp(tester, c, 'naranjita');
      await tester.tap(_key('nj-send'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(_key('nj-send-chain'), findsOneWidget);
    },
  ),
  (
    name: 'chat',
    start: '06-the-plaza/s3-comprar',
    clock: true,
    hud: false,
    go: (tester, c) async {
      await _openApp(tester, c, 'susurro');
      final cv = c.engine.conversations('susurro').first;
      c.engine.openChat(cv.key);
      await tester.pump(const Duration(milliseconds: 300));
      expect(c.engine.openChatKey, cv.key);
    },
  ),
];

void _checkBar(WidgetTester tester, Size size, _Case k) {
  final w = size.width;
  final why = '${k.name} a ${w.toInt()}';
  expect(tester.takeException(), isNull, reason: why);

  // El menú: a la izquierda, 48 dp de ancho y todo el alto de la barra, sin salirse.
  final menu = tester.getRect(_key('menu-button'));
  expect(menu.left, lessThanOrEqualTo(8), reason: why);
  expect(menu.width, 48, reason: why);
  expect(menu.top, greaterThanOrEqualTo(0), reason: why);
  expect(menu.bottom, lessThanOrEqualTo(_bar), reason: why);
  expect(tester.hitTestOnBinding(menu.center).path.any((p) => p.target is RenderObject), isTrue);

  // Señal, wifi y batería: juntos a la derecha, dentro de la pantalla.
  final signal = tester.getRect(find.byWidgetPredicate((x) => x is Icon && x.key.toString().contains('status-o')));
  expect(signal.left, greaterThan(w / 2), reason: why);
  expect(signal.right, lessThan(w), reason: why);
  final battery = _key('status-battery');

  if (!k.clock) {
    expect(_key('status-clock'), findsNothing, reason: why);
    return;
  }
  final clock = tester.getRect(_key('status-clock'));
  expect(clock.bottom, lessThanOrEqualTo(_bar), reason: why);
  if (k.hud) {
    // La hora, delante de los iconos; el indicador, entre el menú y la hora.
    expect(clock.left, greaterThan(w / 2), reason: why);
    expect(clock.right, lessThanOrEqualTo(signal.left), reason: why);
    final pill = tester.getRect(_key('hud-pill'));
    expect(pill.left, greaterThanOrEqualTo(menu.right), reason: why);
    expect(pill.right, lessThanOrEqualTo(clock.left), reason: why);
    expect(pill.bottom, lessThanOrEqualTo(_bar), reason: why);
    expect(battery, w < 400 ? findsNothing : findsOneWidget, reason: why);
  } else {
    expect(clock.center.dx, closeTo(w / 2, 1), reason: why);
    expect(clock.right, lessThan(signal.left), reason: why);
    expect(battery, findsOneWidget, reason: why);
    expect(tester.getRect(battery).right, lessThanOrEqualTo(w), reason: why);
  }
}

void main() {
  final hasFonts = File('$_mf/Roboto-Regular.ttf').existsSync();

  setUpAll(() async {
    if (!hasFonts) return;
    final l = FontLoader('Roboto');
    for (final f in ['Roboto-Regular.ttf', 'Roboto-Bold.ttf', 'Roboto-Italic.ttf']) {
      l.addFont(Future.value(ByteData.view(File('$_mf/$f').readAsBytesSync().buffer)));
    }
    await l.load();
  });

  for (final size in const [Size(360, 640), Size(420, 876)]) {
    for (final scale in const [1.0, 1.3]) {
      for (final k in _cases) {
        testWidgets('barra de estado: ${k.name}, ${size.width.toInt()}x${size.height.toInt()}, letra $scale', (
          tester,
        ) async {
          tester.view.physicalSize = size * 2;
          tester.view.devicePixelRatio = 2;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          addTearDown(tester.view.reset);
          final store = MemorySaveStore();
          final c = (await tester.runAsync(
            () => k.start == null
                ? GameController.load(store: store)
                : GameController.load(store: store, start: k.start!),
          ))!;
          await tester.pumpWidget(DespiertaApp(controller: c));
          await tester.pump(const Duration(milliseconds: 300));
          await k.go?.call(tester, c);
          _checkBar(tester, size, k);
          if (c.engine.scene.kind == 'phone' && c.engine.canGoBack) {
            // Atrás sigue abajo, en la barra de navegación.
            expect(tester.getRect(_key('nav-back')).bottom, size.height);
          }
          if (k.hud) {
            // El indicador se despliega hacia abajo sin desbordarse, y el menú sigue respondiendo.
            await tester.tap(_key('hud-pill'));
            await tester.pump();
            expect(tester.takeException(), isNull);
            expect(_key('hud-pill'), findsNothing);
          }
          await tester.tap(_key('menu-button'));
          await tester.pump();
          expect(_key('menu-screen'), findsOneWidget);
          await tester.pump(const Duration(seconds: 2));
        });
      }
    }
  }
}

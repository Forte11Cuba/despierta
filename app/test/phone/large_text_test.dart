// El capítulo 6 entero a 360×640 con la letra grande de Android (escala 1,3), con las fuentes de
// verdad: nada se sale de su caja (los pasos de "Tu operación" en Mostrón, los chips de estado y
// las casillas de servicios de TuZona).

import 'dart:io';

import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engine/chapter6_test.dart' as ch6 show step;

final _mf = '${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts';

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

  testWidgets('cap. 6 con letra grande: sin desbordamientos', skip: !hasFonts, (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    addTearDown(tester.view.reset);
    final c = (await tester.runAsync(
      () => GameController.load(store: MemorySaveStore(), start: '06-the-plaza/s1-manana'),
    ))!;
    await tester.pumpWidget(DespiertaApp(controller: c));
    final tried = <String>{};
    for (var i = 0; i < 4000 && c.engine.phase != Phase.ended; i++) {
      final e = c.engine;
      final w = e.naranjita;
      if (w != null && w.hasWallet && w.address == null) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
        continue;
      }
      ch6.step(e, tried);
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull, reason: '${e.scene.id}/${e.currentLine?.id} en ${e.screenApp}');
    }
    expect(c.engine.phase, Phase.ended);
  });
}

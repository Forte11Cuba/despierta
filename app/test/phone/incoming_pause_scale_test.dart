// Con la letra del sistema más grande, los mensajes de un chat tardan más en llegar solos: la
// pausa de lectura se multiplica por la escala de texto (si es mayor que 1), con un tope de 5 s.

import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('la pausa se multiplica por la escala de texto mayor que 1, hasta 5 s', () {
    const base = Duration(milliseconds: 2000);
    expect(StoryEngine.scaleIncomingPause(base, 1), base);
    expect(StoryEngine.scaleIncomingPause(base, 0.85), base, reason: 'Letra pequeña: la pausa no se acorta');
    expect(StoryEngine.scaleIncomingPause(base, 1.3), const Duration(milliseconds: 2600));
    expect(StoryEngine.scaleIncomingPause(const Duration(milliseconds: 3500), 2), const Duration(seconds: 5));
  });

  Future<Duration> measure(WidgetTester tester, double scale) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final c = (await tester.runAsync(
      () => GameController.load(store: MemorySaveStore(), start: '01-melting-money/s5-bitcoin'),
    ))!;
    await tester.pumpWidget(DespiertaApp(controller: c));
    // Hasta que una línea del chat pasa sola; desde ahí se mide lo que tarda en pasar.
    for (var i = 0; i < 300 && c.engine.autoAdvanceIn == null; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    final e = c.engine;
    final base = e.autoAdvanceIn;
    expect(base, isNotNull);
    final key = e.lineKey;
    var waited = Duration.zero;
    while (e.lineKey == key && waited < const Duration(seconds: 6)) {
      await tester.pump(const Duration(milliseconds: 10));
      waited += const Duration(milliseconds: 10);
    }
    expect(e.lineKey, isNot(key), reason: 'La línea pasa sola');
    final expected = StoryEngine.scaleIncomingPause(base!, scale);
    expect((waited - expected).inMilliseconds.abs(), lessThanOrEqualTo(30), reason: 'escala $scale');
    return waited;
  }

  testWidgets('a escala 1 el mensaje pasa tras la pausa normal', (tester) async {
    await measure(tester, 1);
  });

  testWidgets('a escala 1,3 el mensaje tarda 1,3 veces más en pasar', (tester) async {
    await measure(tester, 1.3);
  });
}

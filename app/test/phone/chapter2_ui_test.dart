// El capítulo 2 en la interfaz, desde el final del capítulo 1: se pinta entero sin errores (los dos
// minijuegos se saltan; sus vistas tienen sus propios tests) y un toque pasa del 1 al 2.

import 'dart:convert';

import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engine/chapter1_test.dart' show Ch1Driver, chapter1Engine;

void main() {
  testWidgets('al terminar el capítulo 1, un toque pasa al 2, que se pinta entero', (tester) async {
    tester.view.physicalSize = const Size(720, 1520);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final e1 = chapter1Engine();
    Ch1Driver(e1).run();
    final GameState end = e1.state;
    final store = MemorySaveStore()..files['save'] = jsonEncode(end.toJson());
    final c = (await tester.runAsync(() => GameController.load(store: store)))!;
    await tester.pumpWidget(DespiertaApp(controller: c));
    await tester.pump();
    expect(c.canContinue, isTrue);
    c.continueToNext();
    await tester.pump(const Duration(milliseconds: 300));
    final e = c.engine;
    expect(e.chapter.number, 2);
    for (var i = 0; i < 1500 && e.phase != Phase.ended; i++) {
      if (e.naranjita != null && e.naranjita!.address == null) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        continue;
      }
      _step(e);
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.takeException(), isNull, reason: '${e.scene.id}/${e.currentLine?.id}');
    }
    expect(e.phase, Phase.ended);
    await tester.pump(const Duration(seconds: 4));
  });
}

void _step(StoryEngine e) {
  if (e.installing != null) return e.installDone();
  if (e.minigame != null) return e.completeMinigame();
  if (e.banner?.opensApp == true && e.awaits(AwaitKind.notification)) return e.tapBanner();
  if (e.choices != null) return e.choose(0);
  final a = e.pendingAwait;
  switch (a?.kind) {
    case AwaitKind.app:
      if (e.screenApp != 'home' && e.screenApp != a!.value) return e.goBack();
      e.openApp(a!.value!);
      if (a.value == 'naranjita' && e.naranjita!.whatsNewPending) e.naranjitaContinue();
    case AwaitKind.update:
      e.update(a!.value!);
    case AwaitKind.txDetails:
      e.naranjitaTxDetails();
    case AwaitKind.viewBlock:
      e.naranjitaViewBlock();
    case AwaitKind.findTx:
      e.naranjitaFindTx();
    default:
      e.advance();
  }
}

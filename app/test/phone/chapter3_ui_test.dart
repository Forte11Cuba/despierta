// El capítulo 3 en la interfaz, a continuación del 2: un toque pasa del 2 al 3 y se pinta entero
// sin errores, con la caída, el teléfono viejo, la hoja y la recuperación (la mano del motor).

import 'dart:convert';

import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engine/chapter3_test.dart' show chapter2End, chapter3Step;

void main() {
  testWidgets('del capítulo 2 al 3, que se pinta entero', (tester) async {
    tester.view.physicalSize = const Size(720, 1520);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final store = MemorySaveStore()..files['save'] = jsonEncode(chapter2End().toJson());
    final c = (await tester.runAsync(() => GameController.load(store: store)))!;
    await tester.pumpWidget(DespiertaApp(controller: c));
    await tester.pump();
    expect(c.canContinue, isTrue);
    c.continueToNext();
    await tester.pump(const Duration(milliseconds: 300));
    final e = c.engine;
    expect(e.chapter.number, 3);
    var sawCrack = false;
    for (var i = 0; i < 2500 && e.phase != Phase.ended; i++) {
      final w = e.naranjita;
      if (w != null && w.hasWallet && w.address == null) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump();
        continue;
      }
      if (e.crackPending) sawCrack = true;
      chapter3Step(e);
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.takeException(), isNull, reason: '${e.scene.id}/${e.currentLine?.id}');
    }
    expect(e.phase, Phase.ended);
    expect(sawCrack, isTrue);
    expect(e.naranjita!.balance, 10000);
    await tester.pump(const Duration(seconds: 4));
  });
}

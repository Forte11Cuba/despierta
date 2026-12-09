// Ver el bloque, jugado como una persona (bug del 9 dic 2026: el "?" tapaba la fila de la
// transacción y la pista mandaba a Apklisto): desde el aviso de Apklisto hasta el final del
// capítulo 2, solo con toques en la pantalla y el tiempo corriendo.

import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('del aviso de Apklisto a Ver el bloque y hasta el final del capítulo 2', (tester) async {
    tester.view.physicalSize = const Size(720, 1520);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final c = (await tester.runAsync(
      () => GameController.load(store: MemorySaveStore(), start: '02-everyones-ledger/s6-naranjita'),
    ))!;
    await tester.pumpWidget(DespiertaApp(controller: c));
    final e = c.engine;

    Future<void> wait([int ms = 600]) async {
      for (var i = 0; i < ms ~/ 100; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> tap(String key) async {
      final f = find.byKey(ValueKey(key));
      expect(f, findsWidgets, reason: '$key (${e.scene.id}/${e.currentLine?.id})');
      await tester.tap(f.first);
      await wait();
    }

    Future<void> tapThought() async {
      expect(find.byKey(const ValueKey('thought-overlay')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('thought-overlay')));
      await wait();
    }

    await wait(1000);
    // El aviso de Apklisto abre la ficha.
    await tester.tap(find.textContaining('actualización disponible'));
    await wait();
    expect(e.screenApp, 'apklisto');
    await tapThought(); // a2
    await tap('apklisto-update');
    await wait(3500);
    await tap('apklisto-open');
    await tap('naranjita-continue');
    await tapThought(); // a5
    await tap('naranjita-movement-${e.naranjita!.lastConfirmed!.height}');
    await tapThought(); // b2
    await tapThought(); // b3
    expect(e.awaits(AwaitKind.viewBlock), isTrue);
    await tap('nj-view-block');
    await wait(1500);
    await tap('nj-my-block');
    await wait(1500);
    // El "?" está en la barra de navegación, fuera de la app: no tapa nada que se pueda tocar.
    final app = tester.getRect(find.byKey(const ValueKey('naranjita')));
    final help = tester.getRect(find.byKey(const ValueKey('hint-button')));
    expect(help.top, greaterThanOrEqualTo(app.bottom));
    await tester.ensureVisible(find.byKey(const ValueKey('nj-my-tx')));
    await wait();
    // La pista es la de la línea, no la genérica.
    expect(e.hint, 'Busca la línea resaltada en naranja.');
    await tap('hint-button');
    expect(find.text('Busca la línea resaltada en naranja.'), findsOneWidget);
    await tap('hint-bubble');
    await tap('nj-my-tx');
    expect(e.awaits(AwaitKind.findTx), isFalse);
    // Los pensamientos y el bloque nuevo.
    while (e.thought != null) {
      await tapThought();
    }
    expect(find.byKey(const ValueKey('nj-above-197')), findsOneWidget, reason: 'Llegó un bloque: 196 → 197 encima');
    // De vuelta a Susurro desde el inicio, y el cierre hasta el final.
    expect(e.awaitedApp, 'susurro');
    while (e.screenApp != 'home') {
      await tap('nav-back');
    }
    await tap('home-susurro');
    for (var i = 0; i < 300 && e.phase != Phase.ended; i++) {
      if (find.byKey(const ValueKey('choice-0')).evaluate().isNotEmpty) {
        await tap('choice-0');
      } else if (e.thought != null) {
        await tapThought();
      } else if (e.awaitedApp != null) {
        while (e.screenApp != 'home') {
          await tap('nav-back');
        }
        await tap('home-${e.awaitedApp}');
      } else if (e.awaits(AwaitKind.notification)) {
        await tester.tap(find.text(e.banner!.text).first);
        await wait();
      } else if (e.waitsForTap && e.autoAdvanceIn == null) {
        await tester.tapAt(const Offset(180, 400));
        await wait();
      } else {
        await wait(400);
      }
    }
    expect(e.phase, Phase.ended);
    expect(tester.takeException(), isNull);
    await wait(5000);
  });

  testWidgets('la pista genérica dice la app donde sigue la historia; con hint, sale el hint', (tester) async {
    final c = (await tester.runAsync(
      () => GameController.load(store: MemorySaveStore(), start: '02-everyones-ledger/s6-naranjita'),
    ))!;
    final e = c.engine;
    e.tapBanner();
    expect(e.storyApp, 'apklisto');
    e.advance(); // a2, pensamiento → a3: Actualizar, con su hint
    e.goBack();
    e.goBack();
    expect(e.screenApp, 'home');
    expect(e.hint, isNotNull, reason: 'La línea tiene hint: sale esa');
    expect(e.fallbackHint, isNull);
    e.openApp('apklisto');
    e.update('naranjita');
    e.installDone();
    // a4 espera abrir Naranjita; si el jugador ya está en ella, se cumple al tocar Seguir.
    e.openApp('naranjita');
    e.naranjitaContinue();
    expect(e.storyApp, 'naranjita');
    expect(StoryEngine.incomingPause('Hola'), const Duration(milliseconds: 900));
  });
}

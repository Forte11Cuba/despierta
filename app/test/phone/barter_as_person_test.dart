// El trueque del capítulo 1 jugado como una persona (bug del 9 dic 2026: las publicaciones del grupo
// se quedaban en la de Rolando y no había "?"): desde la pantalla de inicio, solo con toques en la
// pantalla y con el tiempo corriendo. Los mensajes del grupo llegan solos; el "?" está siempre.

import 'dart:convert';

import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/main.dart';
import 'package:despierta/minigames/barter/barter_game.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engine/chapter1_test.dart' show Ch1Driver, loadChapter1, prologueEnd;
import '../engine/prologue_test.dart' show loadPrologue;

void main() {
  testWidgets('s2-trueque desde el inicio: abrir TeVeoTodus, el grupo, los privados… hasta el pollo', (tester) async {
    tester.view.physicalSize = const Size(720, 1520);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final ch1 = loadChapter1();
    final barter = ch1.minigames['barter']! as BarterSpec;
    final st = GameState.continueFrom(prologueEnd(loadPrologue(), 0), loadPrologue(), ch1);
    final store = MemorySaveStore()..files['save'] = jsonEncode(st.toJson());
    final c = (await tester.runAsync(() => GameController.load(store: store)))!;
    await tester.pumpWidget(DespiertaApp(controller: c));
    final e = c.engine;
    final d = Ch1Driver(e);
    for (var i = 0; i < 400 && e.scene.id != 's2-trueque'; i++) {
      d.step();
    }
    expect(e.scene.id, 's2-trueque');

    Future<void> wait([int ms = 600]) async {
      for (var i = 0; i < ms ~/ 100; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> tap(String key) async {
      final f = find.byKey(ValueKey(key));
      expect(f, findsWidgets, reason: key);
      await tester.tap(f.first);
      await wait();
    }

    // A la pantalla de inicio con Atrás, como una persona que se ha ido a mirar.
    await wait();
    while (e.screenApp != 'home') {
      await tap('nav-back');
    }
    // El "?" se ve también en el inicio y dice dónde sigue la historia.
    expect(find.byKey(const ValueKey('hint-button')), findsOneWidget);
    await tap('hint-button');
    expect(find.byKey(const ValueKey('hint-bubble')), findsOneWidget);
    await tap('hint-bubble');

    await tap('home-teveotodus');
    // TeVeoTodus se reabre donde está la historia (el grupo); si no, se toca el grupo en la lista.
    if (e.openChatKey != 'n:${barter.group}') await tap('chat-n:${barter.group}');
    // Las publicaciones llegan solas, una tras otra, hasta el pensamiento.
    for (var i = 0; i < 60 && e.thought == null; i++) {
      await wait(200);
    }
    expect(e.currentLine?.id, 'g4', reason: 'Las publicaciones del grupo llegan solas');
    final group = e.conversation('n:${barter.group}')!;
    expect(group.messages.map((m) => m.sender), containsAll(['Rolando', 'Yoandri', 'Mayra']));
    // El pensamiento se cierra con un toque en la pantalla.
    await tester.tapAt(const Offset(180, 500));
    await wait();
    expect(e.awaits(AwaitKind.barter), isTrue);
    expect(find.byKey(const ValueKey('hint-button')), findsOneWidget);

    // A los 25–30 s el "?" late; la pista sale al tocarlo y se cierra al tocar fuera.
    await wait(25000);
    expect(c.hintPulse.value, isFalse);
    await wait(3000);
    expect(c.hintPulse.value, isTrue);
    expect(find.byKey(const ValueKey('hint-bubble')), findsNothing);
    await tap('hint-button');
    expect(find.byKey(const ValueKey('hint-bubble')), findsOneWidget);
    await tap('hint-outside');

    Future<void> post(String sender) async {
      final m = group.messages.lastWhere((m) => m.sender == sender);
      final f = find.byKey(ValueKey('bubble-${m.serial}'));
      if (f.evaluate().isEmpty) await tester.scrollUntilVisible(f, 300, scrollable: find.byType(Scrollable).last);
      await tester.tap(f);
      await wait();
      expect(e.conversation(e.openChatKey)!.name, sender);
    }

    Future<void> offer(String item, {int qty = 1}) async {
      await tap('barter-offer');
      await tap('barter-give-$item');
      for (var i = 1; i < qty; i++) {
        await tap('barter-plus');
      }
      await tap('barter-send');
      await tap('barter-handover');
    }

    await post('Rolando');
    await tap('barter-ask');
    await offer('lampara');
    await tap('chat-back'); // A la lista de chats
    await tap('chat-n:${barter.group}');
    await post('Mayra');
    await offer('huevos', qty: 6);
    await tap('chat-back');
    await tap('chat-n:Yunior');
    await offer('cafe');
    expect(e.awaits(AwaitKind.barter), isFalse);
    expect(e.scene.id, isNot('s2-trueque'));
    expect(tester.takeException(), isNull);
    await wait(5000);
  });

  testWidgets('Apklisto: la lista de apps, la ficha con ←, e instalar Naranjita desde la lista', (tester) async {
    tester.view.physicalSize = const Size(720, 1520);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final c = (await tester.runAsync(
      () => GameController.load(store: MemorySaveStore(), start: '01-melting-money/s6-naranjita'),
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
      expect(f, findsWidgets, reason: key);
      await tester.tap(f.first);
      await wait();
    }

    // Hasta que el guion pide instalar: los mensajes llegan solos; banners y pensamientos, con un toque.
    for (var i = 0; i < 200 && !e.awaits(AwaitKind.install); i++) {
      if (e.awaits(AwaitKind.notification)) {
        e.tapBanner();
      } else if (e.awaitedApp != null && e.awaitedApp != 'apklisto') {
        fail('Espera abrir ${e.awaitedApp} antes de instalar');
      } else if (e.awaitedApp == 'apklisto') {
        break;
      } else if (e.waitsForTap) {
        await tester.tapAt(const Offset(180, 500));
      }
      await wait(400);
    }
    // Como una persona: al inicio con Atrás y Apklisto desde su icono.
    while (e.screenApp != 'home') {
      await tap('nav-back');
    }
    await tap('home-apklisto');
    if (!e.awaits(AwaitKind.install)) {
      for (var i = 0; i < 20 && !e.awaits(AwaitKind.install); i++) {
        await tester.tapAt(const Offset(180, 500));
        await wait(400);
      }
    }
    expect(e.awaits(AwaitKind.install), isTrue);
    // La lista "Apps del barrio": la copia arriba, como anuncio; las de antes (Susurro), con Abrir.
    expect(find.byKey(const ValueKey('apklisto-shelf')), findsOneWidget);
    final copyTop = tester.getTopLeft(find.byKey(const ValueKey('apklisto-row-naranjita-max'))).dy;
    final goodTop = tester.getTopLeft(find.byKey(const ValueKey('apklisto-row-naranjita'))).dy;
    expect(copyTop, lessThan(goodTop));
    expect(find.byKey(const ValueKey('apklisto-row-susurro')), findsOneWidget);
    // La ficha y ← de vuelta a la lista.
    await tap('apklisto-row-naranjita');
    expect(find.text('Equipo Naranjita'), findsWidgets);
    await tap('apklisto-detail-back');
    expect(find.byKey(const ValueKey('apklisto-shelf')), findsOneWidget);
    // Instalar desde la fila: se abre la ficha con "Descargando…".
    await tap('apklisto-row-action-naranjita');
    expect(find.text('Descargando…'), findsOneWidget);
    await wait(3500);
    expect(e.isInstalled('naranjita'), isTrue);
    // Atrás del sistema: primero la ficha, después fuera de Apklisto.
    e.goBack();
    await wait();
    expect(e.screenApp, 'apklisto');
    expect(find.byKey(const ValueKey('apklisto-shelf')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await wait(5000);
  });

  test('en ninguna escena phone de los guiones hay una línea de chat que se quede sin avanzar', () {
    // Revisión del resto: el mismo patrón (mensajes de otros sin await en una mensajería) llega
    // solo en cualquier escena gracias a autoAdvanceIn; aquí se comprueba que el motor lo ofrece
    // en cada una de esas líneas del capítulo 1.
    final ch1 = loadChapter1();
    final e = StoryEngine(
      chapter: ch1,
      state: GameState.continueFrom(prologueEnd(loadPrologue(), 0), loadPrologue(), ch1),
    )..start();
    final d = Ch1Driver(e);
    var checked = 0;
    for (var i = 0; i < 3000 && e.phase != Phase.ended; i++) {
      final l = e.currentLine;
      if (e.waitsForTap &&
          e.atStory &&
          l?.text != null &&
          !l!.thought &&
          l.awaitSpec == null &&
          l.notify == null &&
          l.choices == null &&
          e.scene.kind == 'phone' &&
          chatAppsOf(e)) {
        expect(e.autoAdvanceIn, isNotNull, reason: '${e.scene.id}/${l.id}');
        checked++;
      }
      d.step();
    }
    expect(checked, greaterThan(5));
  });
}

bool chatAppsOf(StoryEngine e) => const {'teveotodus', 'quehay', 'susurro'}.contains(e.storyApp);

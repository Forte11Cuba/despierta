// Salto de depuración (`--dart-define=START=<capítulo>/<escena>`): partida nueva en esa escena con
// un estado razonable de lo anterior.

import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/main.dart';
import 'package:despierta/minigames/auction/auction_rope_view.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('START=01-melting-money/s4-imprenta llega a la subasta con sus imágenes', (tester) async {
    tester.view.physicalSize = const Size(720, 1520);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final c = (await tester.runAsync(
      () => GameController.load(store: MemorySaveStore(), start: '01-melting-money/s4-imprenta', gender: 'f'),
    ))!;
    final e = c.engine;
    expect(e.chapter.folder, '01-melting-money');
    expect(e.scene.id, 's4-imprenta');
    expect(e.state.name, 'Prueba');
    expect(e.state.gender, Gender.f);
    expect(e.isInstalled('susurro'), isTrue);
    expect(e.state.phone.signs['Rolando'], 'rolando');
    expect(e.conversations('susurro').any((cv) => cv.contact == 'guide'), isTrue, reason: 'Faro ya está en Susurro');
    expect(e.naranjita, isNull, reason: 'Naranjita se instala después, en s6');
    await tester.pumpWidget(DespiertaApp(controller: c));
    // Hasta el minijuego: un toque en cada línea (los chats llegan solos).
    for (var i = 0; i < 100 && e.minigame == null; i++) {
      if (e.awaits(AwaitKind.notification)) {
        e.tapBanner();
      } else if (e.awaitedApp != null) {
        if (e.screenApp != 'home') e.goBack();
        e.openApp(e.awaitedApp!);
      } else {
        e.advance();
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(e.scene.id, 's4-press');
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AuctionRopeView), findsOneWidget);
    // El fondo de la tarima existe: no sale el marcador gris con el id.
    expect(find.text('IMG-010'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('una escena que no existe se ignora y se empieza como siempre', (tester) async {
    final c = (await tester.runAsync(
      () => GameController.load(store: MemorySaveStore(), start: '01-melting-money/no-existe'),
    ))!;
    expect(c.engine.chapter.number, 0);
  });

  testWidgets('START=02-everyones-ledger/s6-naranjita: wallet 1.0 con el pago del capítulo 1 y su cadena', (
    tester,
  ) async {
    final c = (await tester.runAsync(
      () => GameController.load(store: MemorySaveStore(), start: '02-everyones-ledger/s6-naranjita'),
    ))!;
    final w = c.engine.naranjita!;
    expect(w.version, '1.0');
    expect(w.balance, 21000);
    expect(w.confirmations(w.lastConfirmed!), c.engine.chapter.naranjita!.confirmations);
    expect(c.engine.state.phone.signs, contains('Yunior'));
  });

  testWidgets('START=06-the-plaza/s7-noche: Rolando pregunta por TeVeoTodus y se llega al final', (tester) async {
    tester.view.physicalSize = const Size(720, 1520);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final store = MemorySaveStore();
    final c = (await tester.runAsync(() => GameController.load(store: store, start: '06-the-plaza/s7-noche')))!;
    final e = c.engine;
    expect((e.chapter.folder, e.scene.id), ('06-the-plaza', 's7-noche'));
    expect(e.mostron!.trade('venta2'), isNotNull);
    await tester.pumpWidget(DespiertaApp(controller: c));
    final tries = <String, int>{};
    for (var i = 0; i < 200 && e.phase != Phase.ended; i++) {
      final l = e.currentLine;
      if (e.awaits(AwaitKind.notification)) {
        e.tapBanner();
      } else if (e.awaitedApp != null) {
        if (e.screenApp != 'home') e.goBack();
        e.openApp(e.awaitedApp!);
      } else if (l?.choices != null) {
        // Si una respuesta no avanza, la siguiente vez se prueba otra.
        final key = '${e.scene.id}/${l!.id}';
        final n = tries[key] = (tries[key] ?? -1) + 1;
        e.choose(n % l.choices!.length);
      } else {
        e.advance();
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(e.phase, Phase.ended);
    expect(tester.takeException(), isNull);

    // Y una partida guardada en la escena vieja `s7-faro` se retoma en `s7-noche`, no en el Prólogo.
    final saved = (await store.read('save'))!..['scene'] = 's7-faro';
    saved['ended'] = false;
    final old = MemorySaveStore();
    await old.write('save', saved);
    final c2 = (await tester.runAsync(() => GameController.load(store: old)))!;
    expect((c2.engine.chapter.folder, c2.engine.scene.id), ('06-the-plaza', 's7-noche'));
  });

  test('START solo se lee en depuración', () {
    expect(GameController.debugGender, 'n');
    expect(StoryEngine.installTime, isNotNull);
  });
}

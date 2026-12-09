// Ver el bloque por todos los caminos (bloqueo del 9 dic 2026: la historia se quedaba en Apklisto
// y la pista decía "Vuelve a Apklisto"). Causa: tras tocar el aviso de Apklisto, su línea seguía
// esperando un toque que el contenido de Apklisto se quedaba; todo lo de después (actualizar,
// abrir, el bloque) se hacía "fuera de la historia". Cada camino termina con la línea de
// `find_tx` cumplida y, mientras se espera, la pista de la línea, nunca la genérica.

import 'dart:convert';

import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _start = '02-everyones-ledger/s6-naranjita';

Future<GameController> _boot(WidgetTester tester, {SaveStore? store, String start = _start}) async {
  tester.view.physicalSize = const Size(720, 1520);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final c = (await tester.runAsync(() => GameController.load(store: store ?? MemorySaveStore(), start: start)))!;
  await tester.pumpWidget(DespiertaApp(controller: c));
  await tester.pump(const Duration(milliseconds: 600));
  return c;
}

Future<void> _wait(WidgetTester tester, [int ms = 600]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, String key) async {
  if (find.byKey(const ValueKey('hint-bubble')).evaluate().isNotEmpty) {
    await tester.tap(find.byKey(const ValueKey('hint-bubble')));
    await tester.pump();
  }
  final f = find.byKey(ValueKey(key));
  expect(f, findsWidgets, reason: key);
  await tester.ensureVisible(f.first);
  await tester.tap(f.first);
  await _wait(tester);
}

Future<void> _closeThoughts(WidgetTester tester, StoryEngine e) async {
  while (e.thought != null) {
    await tester.tap(find.byKey(const ValueKey('thought-overlay')));
    await _wait(tester);
  }
}

Future<void> _home(WidgetTester tester, StoryEngine e) async {
  while (e.screenApp != 'home') {
    await _tap(tester, 'nav-back');
  }
}

/// Del inicio de Naranjita (ya actualizada y abierta) a encontrar la transacción.
Future<void> _toMyTx(WidgetTester tester, StoryEngine e) async {
  await _closeThoughts(tester, e);
  final h = e.naranjita!.lastConfirmed!.height;
  await _tap(tester, 'naranjita-movement-$h');
  await _closeThoughts(tester, e);
  await _tap(tester, 'nj-view-block');
  await _wait(tester, 1500);
  await _tap(tester, 'nj-my-block');
  await _wait(tester, 1000);
  if (e.awaits(AwaitKind.findTx)) {
    expect(e.hint, 'Busca la línea resaltada en naranja.');
    expect(e.fallbackHint, isNull);
  }
  await _tap(tester, 'nj-my-tx');
  expect(e.awaits(AwaitKind.findTx), isFalse);
  expect(e.storyApp, 'naranjita');
  expect(e.currentLine?.id, isNot(anyOf('b1', 'b4', 'b5')));
}

void main() {
  testWidgets('aviso → (sin tocar la pantalla) Actualizar desde la lista → icono del inicio → bloque', (tester) async {
    final c = await _boot(tester);
    final e = c.engine;
    await tester.tap(find.textContaining('actualización disponible'));
    await _wait(tester);
    // El aviso ya se leyó: la línea no espera ningún toque más.
    expect(e.currentLine?.id, isNot('a1'));
    await _closeThoughts(tester, e);
    // Actualizar desde la lista "Apps del barrio" (Atrás cierra la ficha).
    await _tap(tester, 'apklisto-detail-back');
    await _tap(tester, 'apklisto-row-action-naranjita');
    await _wait(tester, 3500);
    expect(e.naranjita!.version, '1.1');
    await _home(tester, e);
    await _tap(tester, 'home-naranjita');
    await _tap(tester, 'naranjita-continue');
    await _toMyTx(tester, e);
    expect(tester.takeException(), isNull);
    await _wait(tester, 4000);
  });

  testWidgets('Actualizar y Abrir desde la ficha', (tester) async {
    final c = await _boot(tester);
    final e = c.engine;
    await tester.tap(find.textContaining('actualización disponible'));
    await _wait(tester);
    await _closeThoughts(tester, e);
    await _tap(tester, 'apklisto-update');
    await _wait(tester, 3500);
    await _closeThoughts(tester, e);
    await _tap(tester, 'apklisto-open');
    await _tap(tester, 'naranjita-continue');
    await _toMyTx(tester, e);
    await _wait(tester, 4000);
  });

  testWidgets('partida guardada a mitad y reabierta', (tester) async {
    final store = MemorySaveStore();
    final c1 = await _boot(tester, store: store);
    await tester.tap(find.textContaining('actualización disponible'));
    await _wait(tester);
    // La app se cierra: se retoma desde lo guardado (la entrada de la escena).
    final saved = store.files['save']!;
    expect(jsonDecode(saved)['scene'], 's6-naranjita');
    expect(c1.engine.scene.id, 's6-naranjita');
    final c = await _boot(tester, store: MemorySaveStore()..files['save'] = saved, start: '');
    final e = c.engine;
    expect(e.scene.id, 's6-naranjita');
    await tester.tap(find.textContaining('actualización disponible'));
    await _wait(tester);
    await _closeThoughts(tester, e);
    await _tap(tester, 'apklisto-update');
    await _wait(tester, 3500);
    await _closeThoughts(tester, e);
    await _home(tester, e);
    await _tap(tester, 'home-naranjita');
    await _tap(tester, 'naranjita-continue');
    await _toMyTx(tester, e);
    await _wait(tester, 4000);
  });

  test('ir por delante: abrir el bloque y encontrar la transacción cuando aún se espera el detalle', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final c = await GameController.load(store: MemorySaveStore(), start: _start);
    final e = c.engine;
    e.tapBanner();
    e.advance(); // a2, pensamiento
    expect(e.update('naranjita'), isTrue);
    e.installDone();
    e.goBack();
    e.goBack();
    e.openApp('naranjita');
    e.naranjitaContinue();
    e.advance(); // a5, pensamiento
    expect(e.awaits(AwaitKind.txDetails), isTrue);
    // El jugador va directo a su transacción: cumple el detalle y, al llegar, el bloque y la búsqueda.
    e.naranjitaFindTx();
    expect(e.awaits(AwaitKind.txDetails), isFalse);
    while (e.thought != null && !e.awaits(AwaitKind.findTx)) {
      if (e.currentLine?.id == 'c1') break;
      e.advance();
    }
    expect(e.awaits(AwaitKind.viewBlock), isFalse);
    expect(e.awaits(AwaitKind.findTx), isFalse);
    expect(e.storyApp, 'naranjita');
  });
}

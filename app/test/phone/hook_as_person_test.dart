// "Anzuelo" (capítulo 7) jugado entero como una persona, con toques, a 360×640: el SMS falso y
// Daylin (marcar anzuelos, Comparar el comprobante con el Historial, bloquearla), la tía falsa
// (llamar a Tía Marta desde su chat y colgar), el regalo del grupo (entrar a ver la web en Balsa), el
// soporte falso de Rolando (Mostrón › Chat › Disputas), el archivo por Bluetooth y "El sello", el PIN
// en Ajustes y las preguntas del final. Con CAP7_OUT=<carpeta> guarda capturas de pantallas clave.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/minigames/apk_check/apk_check_game.dart';
import 'package:despierta/minigames/hooks/hooks_game.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/phone_shell.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'person_driver.dart';

final _out = Platform.environment['CAP7_OUT'];

Future<void> shot(WidgetTester tester, String name) async {
  await wait(tester, 200);
  expect(tester.takeException(), isNull, reason: name);
  final out = _out;
  if (out == null) return;
  RenderObject? r = tester.renderObject(find.byType(PhoneShell));
  while (r != null && r is! RenderRepaintBoundary) {
    r = r.parent;
  }
  final ro = r! as RenderRepaintBoundary;
  final png = await tester.runAsync(() async {
    final image = await ro.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return bytes!;
  });
  Directory(out).createSync(recursive: true);
  File('$out/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
}

/// Toca [key] en el chat del minijuego, arrastrando hacia los mensajes de arriba si no se ve.
Future<void> tapInChat(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  for (var i = 0; i < 24 && f.evaluate().isEmpty; i++) {
    // Primero hacia abajo (los más nuevos) y después hacia arriba.
    await tester.drag(find.byKey(const ValueKey('hk-chat')), Offset(0, i < 6 ? -250 : 250));
    await tester.pump();
  }
  await tapKey(tester, key);
}

Future<void> _drainThoughts(WidgetTester tester, String key) async {
  for (var i = 0; i < 20 && has(key); i++) {
    await tapKey(tester, key);
  }
}

/// Una ronda de "Los anzuelos" con toques: un trozo inocente, todos los anzuelos, Seguir, Comparar
/// (si lo hay), una opción mala y la buena.
Future<void> playHooks(WidgetTester tester, GameController c, String name) async {
  final spec = c.engine.minigame! as HooksSpec;
  final scene = c.engine.scene.id;
  for (var i = 0; i < spec.messages.length; i++) {
    for (var j = 0; j < spec.messages[i].spans.length; j++) {
      if (spec.messages[i].spans[j].plain) continue;
      await tapInChat(tester, 'hk-span-$i-$j');
      await _drainThoughts(tester, 'hk-thought');
    }
  }
  await shot(tester, '$name-marcados');
  // La franja de arriba sigue en todas las etapas con su instrucción (script.md §12.14).
  expect(has('hk-strip-mark'), isTrue);
  await tapKey(tester, 'hk-next');
  await _drainThoughts(tester, 'hk-thought');
  if (spec.compare != null) {
    expect(has('hk-strip-compare'), isTrue);
    expect(find.text(c.engine.text(spec.stripCompare!)), findsOneWidget);
    await tapInChat(tester, 'hk-receipt');
    await shot(tester, '$name-foto');
    await tapKey(tester, 'hk-compare');
    expect(has('hk-close-hint'), isFalse);
    for (final f in ['card', 'time', 'op', 'name', 'amount']) {
      await tapKey(tester, 'hk-field-$f');
      if (f == 'card') await shot(tester, '$name-comparar');
      await _drainThoughts(tester, 'hk-thought');
    }
    // Con Comparar hecho, la pista para cerrar la foto.
    expect(has('hk-close-hint'), isTrue);
    expect(find.text(UiStrings.hooksCloseHint), findsOneWidget);
    await tapKey(tester, 'hk-close');
    await _drainThoughts(tester, 'hk-thought');
  }
  expect(has('hk-strip-choose'), isTrue);
  expect(find.text(c.engine.text(spec.stripChoose!)), findsOneWidget);
  await shot(tester, '$name-decidir');
  final bad = spec.choices.indexWhere((x) => !x.correct);
  if (bad >= 0) {
    await tapKey(tester, 'hk-choice-$bad');
    if (has('hk-page')) {
      await shot(tester, '$name-web');
      await tapKey(tester, 'balsa-field-1');
    }
    await _drainThoughts(tester, 'hk-thought');
  }
  await tapKey(tester, 'hk-choice-${spec.choices.indexWhere((x) => x.correct)}');
  await _drainThoughts(tester, 'hk-thought');
  await wait(tester);
  expect(c.engine.scene.id, isNot(scene));
}

/// "El sello" con toques.
Future<void> playSello(WidgetTester tester, GameController c) async {
  var wrong = false;
  for (var i = 0; i < 200 && c.engine.minigame is ApkCheckSpec; i++) {
    expect(tester.takeException(), isNull);
    if (has('apk-bubble')) {
      await tapKey(tester, 'apk-bubble');
    } else if (has('apk-warning')) {
      await shot(tester, '40-aviso-apps-desconocidas');
      await tapKey(tester, 'apk-warn-settings');
    } else if (has('apk-delete-ask')) {
      await tapKey(tester, 'apk-delete-confirm');
    } else if (has('apk-test-phone')) {
      await shot(tester, '44-telefono-de-pruebas');
      await tapKey(tester, 'apk-req-camera');
      while (has('apk-bubble')) {
        await tapKey(tester, 'apk-bubble');
      }
      await tapKey(tester, 'apk-req-sms');
      await tapKey(tester, 'apk-req-accessibility');
    } else if (has('apk-option-0')) {
      // La opción correcta, de la partida tal como va (su registro).
      final spec = c.engine.minigame! as ApkCheckSpec;
      final g = ApkCheckGame.replay(spec, c.engine.minigameLog, website: 'mostron.kvola');
      final correct = g.options!.indexWhere((o) => o.correct);
      if (!wrong) {
        wrong = true;
        await tapKey(tester, 'apk-option-${correct == 0 ? 1 : 0}');
      } else {
        wrong = false;
        await tapKey(tester, 'apk-option-$correct');
      }
    } else if (has('apk-finish')) {
      await tapKey(tester, 'apk-finish');
    } else if (has('apk-file')) {
      await tapKey(tester, 'apk-file');
      await shot(tester, '39-detalles-del-archivo');
    } else if (has('apk-seals')) {
      fail('Filas de sellos sin opciones');
    } else if (has('balsa-compare')) {
      await tapKey(tester, 'balsa-compare');
      await shot(tester, '43-sellos');
    } else if (has('balsa-link-mostron.kvola/descargas') && c.engine.minigameLog.contains('bar')) {
      await tapKey(tester, 'balsa-link-mostron.kvola/descargas');
    } else if (has('balsa-bar') && !c.engine.minigameLog.contains('bar')) {
      await tapKey(tester, 'balsa-bar');
      await shot(tester, '42-balsa-direccion');
    } else if (has('apk-website')) {
      await tapKey(tester, 'apk-website');
    } else if (has('apk-store-item')) {
      await tapKey(tester, 'apk-store-item');
      await shot(tester, '41-ficha-sitio-web');
    } else if (has('apk-home-apklisto')) {
      await tapKey(tester, 'apk-home-apklisto');
    } else if (has('apk-install') && !c.engine.minigameLog.contains('install')) {
      await tapKey(tester, 'apk-install');
    } else if (has('apk-row-publisher') && !c.engine.minigameLog.contains('row:publisher')) {
      await tapKey(tester, 'apk-row-publisher');
    } else if (has('apk-delete') && c.engine.minigameLog.contains('compare')) {
      await tapKey(tester, 'apk-delete');
    } else {
      await tapKey(tester, 'apk-nav-home');
    }
  }
  expect(c.engine.minigame, isNot(isA<ApkCheckSpec>()));
}

/// Lo propio del capítulo 7; false si no toca nada (lo hace [act]).
Future<bool> act7(WidgetTester tester, GameController c) async {
  final e = c.engine;
  final mg = e.minigame;
  if (mg is HooksSpec) {
    await playHooks(tester, c, e.scene.id);
    return true;
  }
  if (mg is ApkCheckSpec) {
    await playSello(tester, c);
    return true;
  }
  if (has('thought-overlay') || has('aside-overlay')) return false;
  final a = e.pendingAwait;
  if (has('bt-accept')) {
    await shot(tester, '38-bluetooth');
    await tapKey(tester, 'bt-accept');
    await wait(tester, 1200);
    return true;
  }
  switch (a?.kind) {
    case AwaitKind.app when a!.data == 'disputes':
      if (e.screenApp != 'mostron') {
        await goHome(tester, c);
        await tapKey(tester, 'home-mostron');
      }
      await tapKey(tester, 'mo-tab-chats');
      await tapKey(tester, 'mo-chats-disputes');
      await shot(tester, '30-mostron-disputas');
      return true;
    case AwaitKind.block:
      final conv = e.state.phone.chats.firstWhere((x) => x.name == a!.value);
      if (e.openChatKey != conv.key) {
        if (e.screenApp != conv.app) {
          await goHome(tester, c);
          await tapKey(tester, 'home-${conv.app}');
        } else if (e.openChatKey != null) {
          await tapKey(tester, 'chat-back');
        }
        await tapKey(tester, 'chat-${conv.key}');
      }
      await tapKey(tester, 'chat-menu');
      await tapKey(tester, 'chat-menu-block');
      await shot(tester, '1x-bloquear-${a!.value}');
      await tapKey(tester, 'block-confirm');
      return true;
    case AwaitKind.call:
      await goHome(tester, c);
      await tapKey(tester, 'home-teveotodus');
      if (e.openChatKey != null) await tapKey(tester, 'chat-back');
      // Desde el chat de siempre de Tía Marta: su número en la cabecera y Llamar.
      final real = e.conversationNamed('teveotodus', a!.value!)!;
      await tapKey(tester, 'chat-${real.key}');
      expect(find.byKey(const ValueKey('chat-number')), findsOneWidget);
      await shot(tester, '20-chat-tia-marta');
      await tapKey(tester, 'chat-call');
      await shot(tester, '21-llamada');
      return true;
    case AwaitKind.hangUp:
      await tapKey(tester, 'call-hang-up');
      return true;
    case AwaitKind.settings:
      if (e.screenApp != 'settings') {
        await goHome(tester, c);
        await tapKey(tester, 'home-settings');
      }
      await tapKey(tester, 'settings-security');
      await tapKey(tester, 'settings-screen-lock');
      await tapKey(tester, 'settings-lock-pin');
      for (var i = 0; i < 12; i++) {
        await tapKey(tester, 'pin-key-${i % 9}');
        if (i == 5) await shot(tester, '50-pin-repitelo');
      }
      return true;
    default:
      // Los subtítulos de la llamada avanzan con un toque en la pantalla.
      if (e.callWith != null && e.waitsForTap) {
        await tapCenter(tester);
        return true;
      }
      return false;
  }
}

Future<void> playChapter7(WidgetTester tester, GameController c) async {
  await wait(tester, 600);
  await shot(tester, '01-bloqueo-sms');
  final seen = <String>{};
  for (var i = 0; i < 900 && c.engine.phase != Phase.ended; i++) {
    expect(tester.takeException(), isNull, reason: '${c.engine.scene.id}/${c.engine.currentLine?.id}');
    final id = c.engine.scene.id;
    if (seen.add(id)) await shot(tester, '00-$id');
    if (await act7(tester, c)) continue;
    if (!await act(tester, c)) {
      await wait(tester);
      if (c.engine.phase == Phase.ended) break;
      if (!await act7(tester, c) && !await act(tester, c)) {
        fail('Atascado en ${c.engine.scene.id}/${c.engine.currentLine?.id} (${c.engine.pendingAwait?.kind})');
      }
    }
  }
  expect(c.engine.phase, Phase.ended);
  final p = c.engine.state.phone;
  expect(p.blocked, containsAll(['Daylin', '00058129']));
  expect(p.hooked, containsAll(['Daylin', '00058129', 'Regalos Naranjita', 'Soporte Mostrón']));
  expect(p.pinSet, isTrue);
  expect(p.files, isEmpty);
  expect(c.engine.state.vars['web_tentado'], 1);
  expect(c.engine.naranjita!.lightning.channel!.local, 9293);
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('el capítulo 7 entero, con toques', (tester) async {
    final c = await bootAt(tester, '07-the-hook/s1-manana');
    await playChapter7(tester, c);
  });

  // Sin desbordes en las pantallas nuevas: 360×640 y 420×876, con la letra a 1 y a 1,3.
  for (final (w, h, scale) in [(360.0, 640.0, 1.3), (420.0, 876.0, 1.0), (420.0, 876.0, 1.3)]) {
    testWidgets('el capítulo 7 entero a ${w.toInt()}×${h.toInt()}, letra $scale', (tester) async {
      tester.view.physicalSize = Size(w * 2, h * 2);
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final c = (await tester.runAsync(
        () => GameController.load(store: MemorySaveStore(), start: '07-the-hook/s1-manana'),
      ))!;
      await tester.pumpWidget(DespiertaApp(controller: c));
      await playChapter7(tester, c);
    });
  }
}

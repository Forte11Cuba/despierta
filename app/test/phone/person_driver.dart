// Ayudas para jugar un capítulo "como una persona" (toques en la pantalla) en los tests de
// widgets: arrancar en una escena, esperar, tocar por clave y hacer lo de siempre (avisos, abrir
// apps, instalar, pensamientos, viñetas, decisiones, pegar y enviar).

import 'dart:io';

import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/phone_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Las fuentes de verdad (Patrick Hand y Roboto de Flutter) en lugar de la de los tests, que es
/// más ancha y desborda filas que en el teléfono caben. Para `setUpAll`.
Future<void> loadTestFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File(f).readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  final root = Platform.environment['FLUTTER_ROOT'] ?? '';
  final mf = '$root/bin/cache/artifacts/material_fonts';
  await load('Handwriting', ['assets/fonts/PatrickHand-Regular.ttf']);
  if (File('$mf/Roboto-Regular.ttf').existsSync()) {
    await load('Roboto', ['$mf/Roboto-Regular.ttf', '$mf/Roboto-Bold.ttf', '$mf/Roboto-Italic.ttf']);
    await load('MaterialIcons', ['$mf/MaterialIcons-Regular.otf']);
  }
}

/// Teléfono de 360 × 640 dp.
Future<GameController> bootAt(WidgetTester tester, String start) async {
  tester.view.physicalSize = const Size(720, 1280);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final c = (await tester.runAsync(() => GameController.load(store: MemorySaveStore(), start: start)))!;
  await tester.pumpWidget(DespiertaApp(controller: c));
  return c;
}

/// Para el recorrido de pantallas (`screen_tour_test.dart`): se llama al final de cada [wait].
Future<void> Function()? afterWait;

Future<void> wait(WidgetTester tester, [int ms = 400]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  if (afterWait case final f?) await f();
}

bool has(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;

Future<void> dismissHint(WidgetTester tester) async {
  if (has('hint-bubble')) {
    await tester.tap(find.byKey(const ValueKey('hint-bubble')));
    await tester.pump();
  }
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await dismissHint(tester);
  final f = find.byKey(ValueKey(key));
  if (f.evaluate().isEmpty && find.byType(Scrollable).evaluate().isNotEmpty) {
    await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).last);
  }
  expect(f, findsWidgets, reason: key);
  await tester.ensureVisible(f.first);
  await tester.pump();
  await tester.tap(f.first);
  await wait(tester);
}

Future<void> tapCenter(WidgetTester tester) async {
  await dismissHint(tester);
  final shell = find.byType(PhoneShell);
  final box = shell.evaluate().isNotEmpty
      ? tester.getRect(shell.first)
      : Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);
  // Evita tocar por azar enlaces u otros InkWell pequeños (p. ej. un enlace de un chat en 420×876
  // con letra grande que cae justo en el centro al avanzar un diálogo).
  final avoid = <Rect>[];
  for (final e in find.byType(InkWell).evaluate()) {
    final ro = e.renderObject;
    if (ro is RenderBox && ro.hasSize) {
      final r = ro.localToGlobal(Offset.zero) & ro.size;
      if (r.width < box.width * 0.9 || r.height < box.height * 0.5) avoid.add(r);
    }
  }
  final candidates = [
    box.center,
    Offset(box.right - 12, box.center.dy),
    Offset(box.left + 12, box.center.dy),
    Offset(box.center.dx, box.top + 120),
    Offset(box.center.dx, box.bottom - 120),
  ];
  final target = candidates.firstWhere((p) => !avoid.any((r) => r.contains(p)), orElse: () => box.center);
  await tester.tapAt(target);
  await wait(tester, 200);
}

Future<void> goHome(WidgetTester tester, GameController c) async {
  for (var i = 0; i < 6 && c.engine.screenApp != 'home'; i++) {
    await tapKey(tester, 'nav-back');
  }
}

/// Lo que haría una persona con lo que ve, para las líneas de siempre. False si toca algo propio
/// del capítulo (lo hace el test a mano).
Future<bool> act(WidgetTester tester, GameController c) async {
  final e = c.engine;
  await dismissHint(tester);
  if (has('thought-overlay')) {
    await tapKey(tester, 'thought-overlay');
    return true;
  }
  if (e.scene.kind == 'minigame') return false;
  if (e.scene.kind == 'comic') {
    if (has('comic-reveal')) {
      await tapKey(tester, 'comic-reveal');
    } else {
      await tapCenter(tester);
    }
    return true;
  }
  final a = e.pendingAwait;
  if (e.banner != null && a?.kind == AwaitKind.notification) {
    final b = find.text(e.banner!.text);
    if (b.evaluate().isNotEmpty) await tester.tap(b.last);
    await wait(tester);
    return true;
  }
  switch (a?.kind) {
    case AwaitKind.app:
      await goHome(tester, c);
      await tapKey(tester, 'home-${a!.value}');
      if (has('naranjita-continue')) await tapKey(tester, 'naranjita-continue');
      // Marañón sin mints: el `await` se cumple en Añadir una mint.
      if (has('mr-add-mint')) await tapKey(tester, 'mr-add-mint');
      return true;
    case AwaitKind.install:
      await goHome(tester, c);
      await tapKey(tester, 'home-apklisto');
      await tapKey(tester, 'apklisto-row-action-${a!.value}');
      await wait(tester, 3500);
      return true;
    case AwaitKind.update:
      await tapKey(tester, 'apklisto-update');
      await wait(tester, 3500);
      return true;
    case AwaitKind.paste:
      if (e.openChatKey != e.pasteChat) {
        if (e.openChatKey != null) await tapKey(tester, 'chat-back');
        await tapKey(tester, 'chat-${e.pasteChat}');
      }
      await tapKey(tester, 'chat-paste');
      return true;
    case AwaitKind.send:
      await tapKey(tester, 'chat-send');
      return true;
    case null || AwaitKind.tap:
      if (has('choice-0')) {
        await tapKey(tester, 'choice-0');
        return true;
      }
      if (e.waitsForTap) {
        await tapCenter(tester);
        return true;
      }
      return false;
    default:
      return false;
  }
}

/// Toques de siempre hasta [done].
Future<void> until(WidgetTester tester, GameController c, bool Function() done) async {
  for (var i = 0; i < 400 && !done(); i++) {
    if (!await act(tester, c)) {
      await wait(tester);
      if (!done()) {
        fail('Atascado en ${c.engine.scene.id}/${c.engine.currentLine?.id} (${c.engine.pendingAwait?.kind})');
      }
    }
  }
  expect(done(), isTrue, reason: '${c.engine.scene.id}/${c.engine.currentLine?.id}');
}

// Interfaz de lo añadido tras jugar el Prólogo (script.md §2.4, §4, §8.2, §8.3, §10 y §11):
// pantalla de bloqueo sin narración, panel de objetivos, nube de pensamiento, pantalla de título,
// flecha del dólar y precios tachados.

import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/comic_view.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/hud.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engine/prologue_test.dart' show Bot, follow, ignore;

void main() {
  Future<GameController> boot(WidgetTester tester) async {
    final c = (await tester.runAsync(() => GameController.load(store: MemorySaveStore())))!;
    tester.view.physicalSize = const Size(720, 1520);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(DespiertaApp(controller: c));
    return c;
  }

  const panel = ValueKey('objective-panel');

  testWidgets('pantalla de bloqueo: solo hora, batería y el banner; sin narración', (tester) async {
    final c = await boot(tester);
    Bot(c.engine, pick: follow).run(until: (e) => e.screenApp == 'lockscreen');
    await tester.pump(const Duration(milliseconds: 300));
    final e = c.engine;
    expect(find.text(e.clock), findsWidgets);
    expect(find.byKey(const ValueKey('lock-battery')), findsOneWidget);
    expect(find.byType(CaptionBox), findsNothing);
    // El único texto del guion a la vista es el del banner.
    expect(e.banner, isNotNull);
    for (final l in e.scene.lines.where((l) => l.text != null && l.notify == null)) {
      expect(find.text(e.text(l.text!)), findsNothing);
    }
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('panel de objetivos: arriba, sin tapar el indicador ni las tarjetas', (tester) async {
    final c = await boot(tester);
    Bot(c.engine, pick: follow).run(until: (e) => e.objective != null && e.scene.kind == 'phone');
    await tester.pump();
    expect(find.byKey(panel), findsOneWidget);
    expect(find.descendant(of: find.byKey(panel), matching: find.text(c.engine.objective!)), findsOneWidget);

    // En la placita: panel, indicador y tarjetas a la vez, sin solaparse.
    Bot(c.engine, pick: follow).run(until: (e) => e.scene.id == 's4-mercado' && e.currentLine?.text != null);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(panel), findsOneWidget);
    final p = tester.getRect(find.byKey(panel));
    final hud = tester.getRect(find.byType(SalaryHud));
    final cards = tester.getRect(find.byType(PriceCards));
    expect(p.overlaps(hud), isFalse);
    expect(p.overlaps(cards), isFalse);
    expect(hud.overlaps(cards), isFalse);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('al cambiar de objetivo, el anterior se tacha un instante', (tester) async {
    final c = await boot(tester);
    Bot(c.engine, pick: follow).run(until: (e) => e.objective != null);
    await tester.pump();
    final old = c.engine.objective!;
    Bot(c.engine, pick: follow).run(until: (e) => e.objective != null && e.objective != old);
    await tester.pump();
    final struck = tester.widget<Text>(find.descendant(of: find.byKey(panel), matching: find.text(old)).last);
    expect(struck.style!.decoration, TextDecoration.lineThrough);
    await tester.pump(const Duration(seconds: 1));
    expect(find.descendant(of: find.byKey(panel), matching: find.text(c.engine.objective!)), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('pensamiento: nube en el teléfono y en la viñeta; nunca en un chat', (tester) async {
    final c = await boot(tester);
    final e = c.engine;
    Bot(e, pick: follow).run(until: (e) => e.thought != null && e.scene.kind == 'phone');
    await tester.pump();
    final t = e.thought!;
    expect(find.byKey(const ValueKey('thought-cloud')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('thought-cloud')), matching: find.text(t)), findsOneWidget);
    // Un toque la cierra, como cualquier línea.
    await tester.tapAt(const Offset(180, 400));
    await tester.pump();
    expect(find.text(t), findsNothing);
    for (final conv in e.state.phone.chats) {
      expect(conv.messages.map((m) => m.text), isNot(contains(t)));
    }

    Bot(e, pick: follow).run(until: (e) => e.thought != null && e.scene.kind == 'comic');
    await tester.pump();
    // Primero la imagen sola; un toque descubre el texto.
    if (find.byKey(const ValueKey('comic-reveal')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('comic-reveal')));
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.byKey(const ValueKey('thought-cloud')), findsOneWidget);
    expect(find.byKey(const ValueKey('comic-band')), findsNothing);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('pantalla de título: texto centrado, sin objetivo ni indicador', (tester) async {
    final c = await boot(tester);
    Bot(c.engine, pick: follow).run(until: (e) => e.scene.titleCard);
    await tester.pump();
    final text = c.engine.text(c.engine.scene.lines.first.text!);
    expect(find.byKey(const ValueKey('title-card')), findsOneWidget);
    expect(find.text(text), findsOneWidget);
    expect(find.byKey(panel), findsNothing);
    expect(find.byType(SalaryHud), findsNothing);
    await tester.tapAt(const Offset(180, 400));
    await tester.pump();
    expect(c.engine.scene.id, 's7-capitulo1');
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('indicador: el dólar destacado, con flecha un instante cuando sube', (tester) async {
    final c = await boot(tester);
    Bot(c.engine, pick: follow).run(until: (e) => e.hud == 'salary' && e.moment != null);
    await tester.pump(const Duration(seconds: 2));
    final m = c.engine.moment!;
    expect(find.text('1 USD = ${m.rate} CUP'), findsOneWidget);
    expect(find.textContaining('${c.engine.chapter.salary!.cup} CUP'), findsWidgets);
    expect(find.byKey(const ValueKey('hud-pill')), findsOneWidget, reason: 'Plegado: no tapa iconos');
    expect(find.byKey(const ValueKey('hud-rate-up')), findsNothing, reason: 'En E4 el dólar no sube');
    // Desplegado: lo que alcanza, usd_label y la fuente.
    await tester.tap(find.byType(SalaryHud));
    await tester.pump();
    expect(find.textContaining('Alcanza para:'), findsOneWidget);
    expect(find.textContaining('En dólares: ≈ '), findsOneWidget);

    // Primer salto: el contador sube el dólar mes a mes.
    Bot(c.engine, pick: ignore).run(until: (e) => e.scene.id == 'j1-amanecer' && e.state.momentId == '2026-06');
    // El contador va a su ritmo (un mes cada 0,7 s): se espera a que llegue a abril.
    for (var i = 0; i < 100 && c.hud.shown?.id != '2026-04'; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('hud-rate-up')), findsOneWidget);
    // Fotograma a fotograma: el contador sigue (mayo, junio) y la flecha se apaga 2 s después.
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const ValueKey('hud-rate-up')), findsNothing, reason: 'Solo un instante');
    expect(find.text('1 USD = ${c.engine.moment!.rate} CUP'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('placita: al subir, el precio viejo se tacha y el nuevo lleva flecha', (tester) async {
    final c = await boot(tester);
    Bot(c.engine, pick: follow).run(until: (e) => e.state.momentId == '2026-03-sube1' && e.currentLine?.text != null);
    await tester.pump(const Duration(seconds: 2));
    final before = c.engine.chapter.salary!.momentIndex['2026-03']!;
    final now = c.engine.moment!;
    expect(find.byKey(const ValueKey('price-up')), findsNWidgets(2));
    for (final p in ['huevo', 'arroz']) {
      final old = tester.widget<Text>(find.text('${before.prices[p]}'));
      expect(old.style!.decoration, TextDecoration.lineThrough);
      expect(find.text('${now.prices[p]} CUP'), findsOneWidget);
    }
    expect(c.engine.awaits(AwaitKind.card) || c.engine.waitsForTap, isTrue);
    await tester.pump(const Duration(seconds: 2));
  });
}

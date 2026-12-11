// Tests de interfaz para los ajustes del capítulo 6 ("Timbiriche"):
// 1. La lata con candado (`EscrowView`): nunca se duplican los 5 frijoles en `reset`.
// 2. Detalle de orden en `s3-comprar/b3`: aro lima resaltando las calificaciones del vendedor.
// 3. Crear orden (`Nueva orden`): pestañas Comprar/Vender BTC, Cuánto recibes, TuZona, Mercado/Fijo,
//    resumen, publicación por CUP o por sats y `prefill` en `venta2`.
// 4. Publicar orden vuelve al Libro con la tarjeta "Tu orden · Esperando" y el banner sin
//    tapar el título; al tocar el banner entra a Bloquear tus sats.
// 5. Bloquear tus sats -> Copiar factura -> Naranjita -> Enviar -> Lightning -> Pegar -> Pagar.

import 'dart:io';

import 'package:despierta/bitcoin_apps/mostron/mostron_app.dart' show MoColors;
import 'package:despierta/engine/debug_start.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/minigames/escrow/escrow_game.dart';
import 'package:despierta/minigames/escrow/escrow_view.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/guide_ring.dart';
import 'package:despierta/phone/phone_shell.dart';
import 'package:despierta/phone/theme.dart' show DColors;
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engine/chapter6_test.dart' show loadChapter6, step;
import '../fixtures/sites.dart';

List<Chapter> _allChapters() {
  final characters = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
  return [
    for (final f in knownChapterFolders)
      parseChapter(
        File('assets/content/chapters/$f/script.yaml').readAsStringSync(),
        questionsYaml: File('assets/content/chapters/$f/questions.yaml').existsSync()
            ? File('assets/content/chapters/$f/questions.yaml').readAsStringSync()
            : null,
        speakers: characters.keys.toSet(),
        folder: f,
        sites: contentSites,
      ),
  ];
}

Widget _shellApp(StoryEngine e, List<Chapter> chapters) {
  final c = GameController(chapters, e, MemorySaveStore());
  return MaterialApp(
    home: SizedBox(width: 412, height: 860, child: PhoneShell(c: c)),
  );
}

void main() {
  late List<Chapter> chapters;
  late Chapter ch6;

  setUpAll(() {
    chapters = _allChapters();
    ch6 = loadChapter6();
  });

  testWidgets('EscrowView: tras release y reset nunca hay dos grupos de 5 frijoles a la vez', (tester) async {
    final spec = ch6.minigames['lata'] as EscrowSpec;
    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(412, 860)),
          child: EscrowView(spec: spec, text: (t) => t.resolve(Gender.n), onComplete: () => completed = true),
        ),
      ),
    );
    await tester.pump();

    int visibleBeans() {
      var count = 0;
      for (var i = 0; i < 5; i++) {
        if (find.byKey(ValueKey('es-bean-$i')).evaluate().isNotEmpty) count++;
        if (find.byKey(ValueKey('es-there-$i')).evaluate().isNotEmpty) count++;
      }
      return count;
    }

    // Recorremos el minijuego paso a paso comprobando siempre que hay <= 5 frijoles visibles.
    for (var i = 0; i < 80 && !completed; i++) {
      expect(visibleBeans(), lessThanOrEqualTo(5));
      if (find.byKey(const ValueKey('es-lock')).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const ValueKey('es-lock')));
      } else if (find.byKey(const ValueKey('es-release')).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const ValueKey('es-release')));
      } else if (find.byKey(const ValueKey('es-finish')).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const ValueKey('es-finish')));
      } else if (find.byKey(const ValueKey('es-option-2')).evaluate().isNotEmpty) {
        // En choose (3 opciones): "Ninguno de los dos" (2); en ask (3 opciones): la 0 es correcta.
        final opt0 = find.byKey(const ValueKey('es-option-0'));
        final text0 = tester.widget<Text>(find.descendant(of: opt0, matching: find.byType(Text)).first).data ?? '';
        await tester.tap(text0.contains('devuelve') ? opt0 : find.byKey(const ValueKey('es-option-2')));
      } else if (find.byKey(const ValueKey('es-option-0')).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const ValueKey('es-option-0')));
      } else {
        await tester.tap(find.byKey(const ValueKey('escrow-table')));
      }
      await tester.pump(const Duration(milliseconds: 50));
      expect(visibleBeans(), lessThanOrEqualTo(5));
      await tester.pump(const Duration(milliseconds: 400));
      expect(visibleBeans(), lessThanOrEqualTo(5));
    }
    expect(completed, isTrue);
  });

  testWidgets('Mostrón: en s3-comprar/b3 se resalta el bloque de calificaciones del vendedor', (tester) async {
    final e = StoryEngine(chapter: ch6)..start();
    final tried = <String>{};
    for (var i = 0; i < 500 && !(e.scene.id == 's3-comprar' && e.currentLine?.id == 'b3'); i++) {
      step(e, tried);
    }
    await tester.pumpWidget(_shellApp(e, chapters));
    await tester.pump();

    final ring = tester.widget<GuideRing>(find.byKey(const ValueKey('mo-detail-rating-ring')));
    expect(ring.active, isTrue);

    e.advance();
    await tester.pump();
    final ringAfter = tester.widget<GuideRing>(find.byKey(const ValueKey('mo-detail-rating-ring')));
    expect(ringAfter.active, isFalse);
  });

  testWidgets('Mostrón Nueva orden + Libro + notificación + Copiar factura y pagar en Naranjita', (tester) async {
    // El teléfono entero en pantalla (412×860): con Mensajes y Balsa en el inicio, la tercera fila de
    // iconos queda por debajo de la superficie de prueba por defecto (800×600).
    tester.view.physicalSize = const Size(412, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final st = debugStateAt(chapters, chapters.firstWhere((c) => c.number == 6), 's4-tarde')!;
    final e = StoryEngine(chapter: chapters.firstWhere((c) => c.number == 6), state: st)..start();
    final tried = <String>{};
    for (var i = 0; i < 100 && !e.awaits(AwaitKind.createOrder); i++) {
      step(e, tried);
    }
    await tester.pumpWidget(_shellApp(e, chapters));
    await tester.pump();

    // Abrir Nueva orden desde el FAB "+".
    await tester.tap(find.byKey(const ValueKey('mo-fab')));
    await tester.pump();
    expect(find.text(UiStrings.moNewOrder), findsOneWidget);
    expect(find.text(UiStrings.moBuySats), findsOneWidget);
    expect(find.text(UiStrings.moSellSats), findsOneWidget);

    // Elegir Vender BTC, confirmar 2 580 CUP (atajo) y verificar el resumen.
    await tester.tap(find.byKey(const ValueKey('mo-side-sell')));
    await tester.pump();
    expect(find.text(UiStrings.moHowMuchReceive), findsOneWidget);
    // Con la orden del guion, el único atajo de pesos es el suyo (2 500): sin 1 000, 5 000 ni 10 000.
    expect(find.byType(ActionChip), findsOneWidget);
    expect(find.byKey(const ValueKey('mo-cup-suggest')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('mo-cup-suggest')));
    await tester.pump();
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pump();
    expect(find.text(UiStrings.moExactMarketPrice), findsOneWidget);
    // En Mercado, con una prima distinta de 0 % no se publica.
    tester.widget<Slider>(find.byKey(const ValueKey('mo-premium-slider'))).onChanged!(5);
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('mo-publish')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('mo-publish')), warnIfMissed: false);
    await tester.pump();
    expect(e.trade('venta1'), isNull, reason: 'Prima +5 %: la orden del guion no se publica');
    tester.widget<Slider>(find.byKey(const ValueKey('mo-premium-slider'))).onChanged!(0);
    await tester.pump();

    // Probar también pestaña Fijo con nota y sats.
    await tester.ensureVisible(find.byKey(const ValueKey('mo-price-fixed')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('mo-price-fixed')));
    await tester.pump();
    expect(find.text(UiStrings.moSatsYouSell), findsOneWidget);
    expect(find.text(UiStrings.moFixedNote), findsOneWidget);
    // Con 2 500 CUP elegidos, los sats del mes ya están puestos (sin el atajo de sats).
    expect(find.byKey(const ValueKey('mo-sats-suggest')), findsNothing);
    expect(
      tester.widget<TextField>(find.byKey(const ValueKey('mo-sats'))).controller!.text.replaceAll('\u00A0', ' '),
      '4 854',
    );
    expect(find.byKey(const ValueKey('mo-create-summary')), findsOneWidget);

    // Publicar orden: vuelve al Libro con la orden visible y llega la notificación.
    await tester.tap(find.byKey(const ValueKey('mo-publish')));
    await tester.pump();
    expect(e.mostronPage, 'book');
    expect(find.byKey(const ValueKey('mo-my-order-venta1')), findsOneWidget);
    // Publicada en Mercado (pesos fijos): "Precio de mercado", no "Monto fijo · por 4 854 sats".
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('mo-my-order-venta1')),
        matching: find.text(UiStrings.moMarketPrice),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Monto fijo'), findsNothing);
    expect(find.text(UiStrings.moYourOrderTaken), findsOneWidget);
    expect(find.text('Tomaron tu orden. Paga la factura para bloquear tus sats.'), findsOneWidget);

    // Tocar la notificación -> entra a Bloquear tus sats (sin banner tapando el título).
    await tester.tap(find.text('Tomaron tu orden. Paga la factura para bloquear tus sats.'));
    await tester.pump();
    expect(e.mostronPage, 'trade');
    expect(find.text(UiStrings.moLockTitle), findsOneWidget);

    // Cerrar el pensamiento o4 ("Tres coma ocho...").
    await tester.tap(find.byKey(const ValueKey('thought-overlay')));
    await tester.pump();

    // Copiar factura en Bloquear tus sats.
    expect(find.text(UiStrings.moCopyInvoice), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('mo-copy-invoice')));
    await tester.pump();
    expect(find.text(UiStrings.moInvoiceCopied), findsOneWidget);
    expect(e.clipboard, isNotNull);

    // Volver al inicio y abrir Naranjita -> Enviar -> Lightning -> Pegar -> Resumen -> Pagar.
    while (e.screenApp != 'home') {
      await tester.tap(find.byKey(const ValueKey('nav-back')));
      await tester.pump();
    }
    await tester.tap(find.byKey(const ValueKey('home-naranjita')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('nj-send')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('nj-send-ln')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('nj-paste-continue')));
    await tester.pump();

    // Resumen muestra 5 015 sats y la nota de retención.
    expect(find.byKey(const ValueKey('nj-summary-sats')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-hold-note')), findsOneWidget);

    // Pagar completa `await: lock` y actualiza disponible (4 278) y retenidos (5 015).
    await tester.ensureVisible(find.byKey(const ValueKey('nj-pay-confirm')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('nj-pay-confirm')));
    await tester.pump();
    expect(e.naranjita!.lightning.sendable, 4424);
    expect(e.naranjita!.lightning.held, 4869);
    expect(e.awaitedApp, 'mostron');
  });

  testWidgets('Mostrón Nueva orden: venta2 mantiene prefill de venta1', (tester) async {
    final st = debugStateAt(chapters, chapters.firstWhere((c) => c.number == 6), 's6-venta')!;
    final e = StoryEngine(chapter: chapters.firstWhere((c) => c.number == 6), state: st)..start();
    final tried = <String>{};
    for (var i = 0; i < 40 && !e.awaits(AwaitKind.createOrder); i++) {
      step(e, tried);
    }
    await tester.pumpWidget(_shellApp(e, chapters));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('mo-fab')));
    await tester.pump();

    // Ya viene pre-relleno (Vender BTC + 2 500 CUP / 4 854 sats + TuZona): se puede publicar directo.
    await tester.tap(find.byKey(const ValueKey('mo-publish')));
    await tester.pump();
    expect(e.mostronPage, 'book');
    expect(find.byKey(const ValueKey('mo-my-order-venta2')), findsOneWidget);
  });

  testWidgets('Bandeja de opciones de respuesta: Mostrón usa su paleta oscura/lima y TeVeoTodus/Susurro la suya', (
    tester,
  ) async {
    // 1. Mostrón (capítulo 6, s4-tarde hasta las opciones `c1` en el chat de la venta).
    final st = debugStateAt(chapters, ch6, 's4-tarde')!;
    final e = StoryEngine(chapter: ch6, state: st)..start();
    final tried = <String>{};
    for (var i = 0; i < 200 && !(e.screenApp == 'mostron' && e.choices != null); i++) {
      step(e, tried);
    }
    expect(e.screenApp, 'mostron');
    expect(e.choices, isNotNull);

    await tester.pumpWidget(_shellApp(e, chapters));
    await tester.pump();

    final moTray = tester.widget<Container>(find.byKey(const ValueKey('choices-tray')));
    final moDeco = moTray.decoration! as BoxDecoration;
    expect(moDeco.color, MoColors.bg);
    expect(moDeco.border!.top.color, MoColors.muted.withValues(alpha: 0.22));
    expect(moDeco.border!.top.width, 1);

    final moBtn = tester.widget<OutlinedButton>(find.byKey(const ValueKey('choice-0')));
    expect(moBtn.style!.backgroundColor!.resolve({}), MoColors.card);
    expect(moBtn.style!.foregroundColor!.resolve({}), MoColors.text);
    expect(moBtn.style!.overlayColor!.resolve({WidgetState.pressed}), MoColors.lime.withValues(alpha: 0.12));
    final moSide = moBtn.style!.side!.resolve({})!;
    expect(moSide.color, MoColors.lime.withValues(alpha: 0.7));
    expect(moSide.width, 1.4);

    // 2. TeVeoTodus y Susurro conservan sus respectivas paletas.
    StoryEngine choicesIn(String app) {
      final ch = parseChapter('''
chapter: 99
title: Test
scenes:
  - id: s1
    kind: phone
    app: $app
    contact: test
    lines:
      - id: c1
        choices:
          - text: Opcion
            goto: end
      - id: end
        speaker: player
        text: Listo
''', speakers: {'player', 'test'});
      return StoryEngine(chapter: ch)..start();
    }

    await tester.pumpWidget(_shellApp(choicesIn('teveotodus'), chapters));
    await tester.pump();
    final tvtTray = tester.widget<Container>(find.byKey(const ValueKey('choices-tray')));
    expect((tvtTray.decoration! as BoxDecoration).color, DColors.tvtBg);
    final tvtBtn = tester.widget<OutlinedButton>(find.byKey(const ValueKey('choice-0')));
    expect(tvtBtn.style!.foregroundColor!.resolve({}), DColors.tvtRedDark);
    expect(tvtBtn.style!.side!.resolve({})!.color, DColors.tvtRed);

    await tester.pumpWidget(_shellApp(choicesIn('susurro'), chapters));
    await tester.pump();
    final susTray = tester.widget<Container>(find.byKey(const ValueKey('choices-tray')));
    expect((susTray.decoration! as BoxDecoration).color, DColors.susBar);
    final susBtn = tester.widget<OutlinedButton>(find.byKey(const ValueKey('choice-0')));
    expect(susBtn.style!.foregroundColor!.resolve({}), DColors.susText);
  });
}

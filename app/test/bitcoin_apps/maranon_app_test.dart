// Marañón con la disposición de ElCaju (specs/05-the-blackout.md §7.2): el inicio (chip de la mint,
// saldo y "En fichas", Recibir · Escanear · Enviar, sin Historial), Recibir y Enviar con Fichas y
// Lightning (Lightning en gris "Sin conexión" sin datos), Enviar › Fichas sin datos con las fichas
// sugeridas marcadas, Enviar › Lightning con Pegar factura y Escanear siempre a la vista, Ajustes
// con "Mint activa", y el teléfono de "La cuadra" (Enviar › Fichas › Dar N).
//
// Para sacar capturas PNG (con Roboto y Patrick Hand):
//   MARANON_OUT=/ruta/de/salida flutter test test/bitcoin_apps/maranon_app_test.dart

import 'dart:io';
import 'dart:ui' as ui;

import 'package:despierta/bitcoin_apps/maranon/maranon_app.dart';
import 'package:despierta/bitcoin_apps/naranjita/lightning/ln_screens.dart' show SuggestField;
import 'package:despierta/engine/debug_start.dart';
import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/minigames/blackout/blackout_game.dart';
import 'package:despierta/minigames/blackout/blackout_view.dart';
import 'package:despierta/minigames/table/table_stage.dart' show TableButton;
import 'package:despierta/phone/theme.dart' show DColors;
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engine/chapter1_test.dart' show loadChapter1;
import '../engine/chapter2_test.dart' show loadChapter2;
import '../engine/chapter3_test.dart' show loadChapter3;
import '../engine/chapter4_test.dart' show loadChapter4;
import '../engine/chapter5_test.dart' show loadChapter5;

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      final bytes = File(p).readAsBytesSync();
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

void main() {
  final out = Platform.environment['MARANON_OUT'];
  final chapters = [loadChapter1(), loadChapter2(), loadChapter3(), loadChapter4(), loadChapter5()];
  final ch5 = chapters.last;

  StoryEngine engineAt(String scene) {
    final GameState st = debugStateAt(chapters, ch5, scene)!;
    return StoryEngine(chapter: ch5, state: st)..start();
  }

  setUpAll(_loadFonts);

  Future<void> Function(String) shooter(WidgetTester tester, GlobalKey boundary) => (name) async {
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    if (out == null) return;
    final ro = tester.renderObject<RenderRepaintBoundary>(find.byKey(boundary));
    final png = await tester.runAsync(() async {
      final image = await ro.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return bytes!;
    });
    Directory(out).createSync(recursive: true);
    File('$out/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  };

  Widget phone(GlobalKey boundary, Widget child) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(fontFamily: 'Roboto'),
    home: MediaQuery(
      data: const MediaQueryData(size: Size(360, 640), disableAnimations: true),
      child: Scaffold(
        body: RepaintBoundary(
          key: boundary,
          child: SizedBox.expand(child: child),
        ),
      ),
    ),
  );

  bool has(String k) => find.byKey(ValueKey(k)).evaluate().isNotEmpty;

  testWidgets('sin datos: inicio, Recibir y Enviar con Lightning en gris, Enviar › Fichas con las sugeridas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final e = engineAt('s3-cuadra');
    expect(e.offline, isTrue);
    e.state.maranon!.received = 2500;
    final boundary = GlobalKey();
    final shot = shooter(tester, boundary);
    await tester.pumpWidget(phone(boundary, MaranonApp(engine: e)));

    // Inicio.
    expect(has('mr-mint-chip'), isTrue);
    expect(find.text('La Esquina'), findsOneWidget);
    expect(has('mr-balance-2500') && has('mr-in-tokens'), isTrue);
    expect(find.text(UiStrings.mrReceived(2500)), findsOneWidget);
    expect(has('mr-your-tokens'), isTrue);
    expect(has('mr-receive') && has('mr-scan') && has('mr-send'), isTrue);
    for (final gone in ['mr-load', 'mr-pay', 'mr-melt']) {
      expect(has(gone), isFalse, reason: gone);
    }
    // Recibir · (Escanear) · Enviar en una fila, Escanear en medio.
    final r = tester.getCenter(find.byKey(const ValueKey('mr-receive')));
    final sc = tester.getCenter(find.byKey(const ValueKey('mr-scan')));
    final s = tester.getCenter(find.byKey(const ValueKey('mr-send')));
    expect(r.dx < sc.dx && sc.dx < s.dx, isTrue);
    expect((r.dy - s.dy).abs(), lessThan(1));
    await shot('inicio-sin-datos');

    // Recibir: Fichas y, segundo, Lightning en gris "Sin conexión".
    await tester.tap(find.byKey(const ValueKey('mr-receive')));
    await tester.pump();
    final ln = tester.widget<ListTile>(find.byKey(const ValueKey('mr-receive-ln')));
    expect(ln.enabled, isFalse);
    expect(
      find.descendant(of: find.byKey(const ValueKey('mr-receive-ln')), matching: find.text(UiStrings.mrNoConnection)),
      findsOneWidget,
    );
    expect(
      tester.getCenter(find.byKey(const ValueKey('mr-receive-tokens'))).dy,
      lessThan(tester.getCenter(find.byKey(const ValueKey('mr-receive-ln'))).dy),
    );
    await shot('recibir-sin-datos');
    // Recibir › Fichas, sin datos: Pegar y Escanear funcionan sin error de sin conexión.
    await tester.tap(find.byKey(const ValueKey('mr-receive-tokens')));
    await tester.pump();
    expect(find.text(UiStrings.mrNoConnection), findsNothing);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('mr-receive-paste'))).onPressed, isNotNull);
    expect(tester.widget<FilledButton>(find.byKey(const ValueKey('mr-receive-scan'))).onPressed, isNotNull);
    e.clipboard = 'cashuBtesttoken';
    await tester.tap(find.byKey(const ValueKey('mr-receive-paste')));
    await tester.pump();
    expect(find.text(UiStrings.mrStored), findsOneWidget);
    expect(find.text(UiStrings.mrNoConnection), findsNothing);
    await tester.tap(find.byKey(const ValueKey('mr-receive-scan')));
    await tester.pump();
    expect(has('mr-viewfinder'), isTrue);
    expect(find.text(UiStrings.mrNoConnection), findsNothing);
    await tester.tap(find.byTooltip(UiStrings.back));
    await tester.pump();
    await tester.tap(find.byTooltip(UiStrings.back));
    await tester.pump();
    await tester.tap(find.byTooltip(UiStrings.back));
    await tester.pump();

    // Escanear desde inicio, sin datos: abre el visor sin error de sin conexión.
    await tester.tap(find.byKey(const ValueKey('mr-scan')));
    await tester.pump();
    expect(has('mr-viewfinder'), isTrue);
    expect(find.text(UiStrings.mrNoConnection), findsNothing);
    await tester.tap(find.byTooltip(UiStrings.back));
    await tester.pump();

    // Enviar › Fichas, sin datos: 1 000 → la de 2 048 marcada y "Puedes dar 2 048".
    await tester.tap(find.byKey(const ValueKey('mr-send')));
    await tester.pump();
    expect(tester.widget<ListTile>(find.byKey(const ValueKey('mr-send-ln'))).enabled, isFalse);
    await shot('enviar-sin-datos');
    await tester.tap(find.byKey(const ValueKey('mr-send-tokens')));
    await tester.pump();
    await tester.enterText(find.byKey(const ValueKey('mr-send-amount')), '1000');
    await tester.pump();
    expect(find.text(UiStrings.mrOfflineOnlyOwn), findsOneWidget);
    expect(find.text(UiStrings.mrNoExact(1000, 2048)), findsOneWidget);
    expect(has('mr-token-marked-2048'), isTrue);
    expect(find.text(UiStrings.mrOfflineWarning), findsOneWidget);
    await shot('enviar-fichas-sin-datos');
  });

  testWidgets('con datos: Enviar › Lightning con Pegar factura y Escanear a la vista; Ajustes', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final e = engineAt('s4-pasar');
    expect(e.offline, isFalse);
    final boundary = GlobalKey();
    final shot = shooter(tester, boundary);
    await tester.pumpWidget(phone(boundary, MaranonApp(engine: e)));
    await shot('inicio-con-datos');
    await tester.tap(find.byKey(const ValueKey('mr-receive')));
    await tester.pump();
    expect(tester.widget<ListTile>(find.byKey(const ValueKey('mr-receive-ln'))).enabled, isTrue);
    await shot('recibir-con-datos');
    await tester.tap(find.byTooltip(UiStrings.back));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('mr-send')));
    await tester.pump();
    await shot('enviar-con-datos');
    await tester.tap(find.byKey(const ValueKey('mr-send-ln')));
    await tester.pump();
    expect(find.text(UiStrings.mrMeltAsk), findsOneWidget);
    expect(has('mr-paste') && has('mr-ln-scan'), isTrue);
    expect(
      tester.getCenter(find.byKey(const ValueKey('mr-melt-amount'))).dy,
      lessThan(tester.getCenter(find.byKey(const ValueKey('mr-paste'))).dy),
    );
    // El campo, en gris: ni el subrayado, ni el cursor, ni el borde de la sugerencia son naranjas.
    await tester.tap(find.byKey(const ValueKey('mr-melt-amount')));
    await tester.enterText(find.byKey(const ValueKey('mr-melt-amount')), '5');
    await tester.pump();
    expect(tester.widget<SuggestField>(find.byType(SuggestField)).accent, MrColors.accent);
    final tf = tester.widget<TextField>(find.byKey(const ValueKey('mr-melt-amount')));
    expect((tf.decoration!.focusedBorder! as UnderlineInputBorder).borderSide.color, MrColors.accent);
    expect(tf.cursorColor, MrColors.accent);
    await tester.enterText(find.byKey(const ValueKey('mr-melt-amount')), '500');
    await tester.pump();
    expect(find.text(UiStrings.mrQuote(500, 2)), findsOneWidget);
    await shot('enviar-lightning');
    await tester.tap(find.byTooltip(UiStrings.back));
    await tester.pump();
    await tester.tap(find.byTooltip(UiStrings.back));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('mr-settings')));
    await tester.pump();
    expect(find.textContaining(UiStrings.mrActiveMint), findsOneWidget);
    expect(has('mr-settings-add-mint'), isTrue);
    await shot('ajustes');
  });

  testWidgets('SuggestField en gris: el borde de la sugerencia, gris', (tester) async {
    final c = TextEditingController();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: SuggestField(
            fieldKey: const ValueKey('f'),
            label: 'x',
            controller: c,
            suggestion: '500',
            offerAlways: true,
            accent: MrColors.accent,
          ),
        ),
      ),
    );
    expect(tester.widget<ActionChip>(find.byKey(const ValueKey('f-suggest'))).side!.color, MrColors.accent);
  });

  test('SuggestField: en Naranjita, naranja por defecto', () {
    final c = TextEditingController();
    addTearDown(c.dispose);
    expect(SuggestField(label: 'x', controller: c).accent, DColors.orange);
  });

  testWidgets('"La cuadra": el teléfono del pago es Marañón › Enviar › Fichas, con Dar 2 048', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final spec = ch5.minigames['cuadra']! as BlackoutSpec;
    final boundary = GlobalKey();
    final shot = shooter(tester, boundary);
    await tester.pumpWidget(
      phone(
        boundary,
        BlackoutView(
          spec: spec,
          text: (g) => g.resolve(Gender.n),
          tokens: const [2048, 256, 128, 64, 4],
          mintName: 'La Esquina',
          folder: ch5.folder,
          onComplete: (_, _) {},
        ),
      ),
    );
    final scene = find.byKey(const ValueKey('blackout-scene'));
    for (var i = 0; i < 15 && !has('bo-idle'); i++) {
      await tester.tapAt(tester.getCenter(scene));
      await tester.pump(const Duration(milliseconds: 300));
    }
    final rect = tester.getRect(scene);
    final y = spec.spots.firstWhere((s) => s.id == 'yunior').rect;
    await tester.tapAt(Offset(rect.left + (y[0] + y[2] / 2) * rect.width, rect.top + (y[1] + y[3] / 2) * rect.height));
    await tester.pump(const Duration(milliseconds: 300));
    for (var i = 0; i < 15 && !has('bo-send'); i++) {
      await tester.tapAt(tester.getCenter(scene));
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(has('bo-send'), isTrue);
    await shot('cuadra-1-marañon');
    await tester.tap(find.byKey(const ValueKey('bo-send')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<TableButton>(find.byKey(const ValueKey('bo-send-ln'))).onPressed, isNull);
    await shot('cuadra-2-enviar');
    await tester.tap(find.byKey(const ValueKey('bo-send-tokens')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(UiStrings.mrSendTokensTitle(1000)), findsOneWidget);
    expect(find.text(UiStrings.mrOfflineOnlyOwn), findsOneWidget);
    expect(find.text(UiStrings.mrNoExact(1000, 2048)), findsOneWidget);
    expect(has('mr-token-marked-2048'), isTrue);
    expect(find.text('Dar ${UiStrings.groupThousands(2048)}'), findsOneWidget);
    expect(find.text(UiStrings.mrOfflineWarning), findsOneWidget);
    expect(has('bo-pass'), isFalse);
    await shot('cuadra-3-fichas');
  });
}

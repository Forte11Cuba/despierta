// "Palabras" en Mis notas (T-050), en el teléfono entero: la entrada aparece cuando ya hay alguna
// palabra aprendida, abre el diccionario sin hacer avanzar la historia, busca sin tildes y Atrás
// vuelve a las notas.
//
// Para sacar capturas PNG (con Roboto):
//   WORDS_OUT=/ruta/de/salida flutter test test/phone/words_ui_test.dart

import 'dart:io';
import 'dart:ui' as ui;

import 'package:despierta/phone/apps/words.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'person_driver.dart';

Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '';
  final mf = '$root/bin/cache/artifacts/material_fonts';
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      loader.addFont(Future.value(ByteData.view(File(p).readAsBytesSync().buffer)));
    }
    await loader.load();
  }

  if (File('$mf/Roboto-Regular.ttf').existsSync()) {
    await load('Roboto', ['$mf/Roboto-Regular.ttf', '$mf/Roboto-Bold.ttf']);
    await load('MaterialIcons', ['$mf/MaterialIcons-Regular.otf']);
  }
}

void main() {
  final out = Platform.environment['WORDS_OUT'];
  setUpAll(_loadFonts);

  /// Deja que se decodifiquen las imágenes de las fichas y, si se pide, guarda la captura.
  Future<void> settle(WidgetTester tester, [String? shot]) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    if (out == null || shot == null) return;
    final ro = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
    final png = await tester.runAsync(() async {
      final image = await ro.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return bytes!;
    });
    Directory(out).createSync(recursive: true);
    File('$out/$shot.png').writeAsBytesSync(png!.buffer.asUint8List());
  }

  Future<void> openNotes(WidgetTester tester, GameController c) async {
    if (c.engine.screenApp != 'home' && has('nav-back')) await goHome(tester, c);
    c.engine.openApp('notes');
    await tester.pump();
    expect(find.byKey(const ValueKey('notes-app')), findsOneWidget);
  }

  testWidgets('en el Prólogo solo se aprende "alias" (Susurro): Mis notas ya muestra la entrada', (tester) async {
    final c = await bootAt(tester, '00-prologue/s1-telefono');
    await wait(tester);
    expect(c.learnedWords.map((w) => w.term), ['alias']);
    await openNotes(tester, c);
    expect(find.byKey(const ValueKey('notes-words')), findsOneWidget);
    await tapKey(tester, 'notes-words');
    expect(find.byKey(const ValueKey('word-alias')), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('capítulo 2: Palabras abre el diccionario, busca y Atrás vuelve a las notas', (tester) async {
    final c = await bootAt(tester, '02-everyones-ledger/s6-naranjita');
    await wait(tester);
    final e = c.engine;
    final line = e.currentLine?.id;
    await openNotes(tester, c);
    expect(c.learnedWords.map((w) => w.term), containsAll(['bloque', 'huella', 'confirmación', 'wallet']));
    expect(c.learnedWords.map((w) => w.term), isNot(contains('semilla')));
    await settle(tester, '01-mis-notas');

    await tapKey(tester, 'notes-words');
    expect(find.byKey(const ValueKey('words-page')), findsOneWidget);
    expect(find.byKey(const ValueKey('word-bloque')), findsOneWidget);
    expect(find.byKey(const ValueKey('word-semilla')), findsNothing);
    await settle(tester, '02-palabras');

    // Busca sin tildes, también en la definición.
    await tester.enterText(find.byKey(const ValueKey('words-search')), 'sello');
    await settle(tester, '03-buscar-sello');
    expect(find.byKey(const ValueKey('word-huella')), findsOneWidget);
    expect(find.byKey(const ValueKey('word-cadena de bloques')), findsOneWidget); // "guarda el sello del anterior"
    expect(find.byKey(const ValueKey('word-wallet')), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('words-search')), 'CONFIRMACION');
    await tester.pump();
    expect(find.byKey(const ValueKey('word-confirmación')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('words-search')), 'zzz');
    await tester.pump();
    expect(find.byKey(const ValueKey('words-none')), findsOneWidget);

    // Atrás (el de la barra del teléfono) vuelve a Mis notas, no al inicio.
    await tapKey(tester, 'nav-back');
    expect(find.byKey(const ValueKey('words-page')), findsNothing);
    expect(find.byKey(const ValueKey('notes-app')), findsOneWidget);
    expect(e.screenApp, 'notes');
    // Y la flecha de la página también.
    await tapKey(tester, 'notes-words');
    // (Aquí el aviso de la historia tapa la flecha: se pulsa directamente.)
    tester.widget<IconButton>(find.byKey(const ValueKey('words-back'))).onPressed!();
    await tester.pump();
    expect(find.byKey(const ValueKey('notes-app')), findsOneWidget);
    // Mirar el diccionario no hace avanzar la historia.
    expect(e.currentLine?.id, line);
  });

  testWidgets('capítulo 5: fichas con imagen, dibujo del motor, marcador gris y `more`', (tester) async {
    final c = await bootAt(tester, '05-the-blackout/s6-faro');
    await wait(tester);
    await openNotes(tester, c);
    await tapKey(tester, 'notes-words');
    await settle(tester, '04-palabras-cap5');
    expect(find.byType(WordPicture), findsWidgets);
    // El nodo ya trae lo que se aprendió en el capítulo 4.
    await tester.enterText(find.byKey(const ValueKey('words-search')), 'nodo');
    await settle(tester, '05-buscar-nodo');
    expect(find.textContaining('En Lightning, un nodo es también'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('words-search')), 'cubo');
    await settle(tester, '06-buscar-cubo');
    await tester.enterText(find.byKey(const ValueKey('words-search')), 'canal');
    await settle(tester, '07-buscar-canal');
    await tester.enterText(find.byKey(const ValueKey('words-search')), 'wallet');
    await settle(tester, '08-buscar-wallet');
    // La palabra que coincide va primero; luego, las que la usan en su definición.
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('word-wallet'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey('word-clave privada'))).dy),
    );
    await tester.enterText(find.byKey(const ValueKey('words-search')), 'mint');
    await settle(tester, '09-buscar-mint');
    await tester.enterText(find.byKey(const ValueKey('words-search')), '');
    await tester.pump();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('word-semilla')),
      300,
      scrollable: find.descendant(of: find.byKey(const ValueKey('words-page')), matching: find.byType(Scrollable)).last,
    );
    await settle(tester, '10-palabras-semilla');
  });
}

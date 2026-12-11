// Guiños (script.md §8.5 y §8.6): la tarjeta de una cita (`quote`) en una viñeta y en "El sobre",
// y las piezas del kit sobre una viñeta (`props`), con la hoja de calendario.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/quotes.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/main.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:despierta/minigames/vouchers/vouchers_game.dart';
import 'package:despierta/phone/comic_view.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/quote_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/sites.dart';

void main() {
  final quotes = Quote.parseAll(File('assets/content/canon/quotes.yaml').readAsStringSync());

  test('el canon de citas: firma con comillas rectas', () {
    expect(quotes, isNotEmpty);
    final q = quotes['marti-hacer']!;
    expect(q.signature, 'José Martí, "Propósitos", 1881');
    for (final q in quotes.values) {
      // Sin comillas angulares (U+00AB, U+00BB).
      expect(q.text.contains('\u00ab') || q.text.contains('\u00bb'), isFalse, reason: q.id);
      expect(q.signature.contains('\u00ab'), isFalse);
    }
    expect(Quote.parseAll('quotes:\n  - {id: x, text: a, author: b, work: c, year: 1, certainty: media}'), isEmpty);
  });

  testWidgets('el cuadrito del capítulo 2: se toca si uno se fija, abre la cita y no mueve la historia', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final c = (await tester.runAsync(
      () => GameController.load(store: MemorySaveStore(), start: '02-everyones-ledger/s3-dados'),
    ))!;
    final e = c.engine;
    await tester.pumpWidget(DespiertaApp(controller: c));
    await tester.pump(const Duration(milliseconds: 300));
    expect(e.scene.quoteSpots.single.quote, 'marti-hacer');
    final line = e.currentLine?.id;
    expect(find.byType(QuoteCard), findsNothing, reason: 'La historia no lo anuncia ni lo abre');
    expect(find.bySemanticsLabel(UiStrings.quoteSpot), findsOneWidget);
    final spotRect = tester.getRect(find.byKey(const ValueKey('quote-spot-0')));
    expect(tester.getSemantics(find.bySemanticsLabel(UiStrings.quoteSpot)).rect.width, lessThan(120));
    expect(spotRect.width, lessThan(120));
    await tester.tap(find.byKey(const ValueKey('quote-spot-0')));
    await tester.pump();
    expect(find.byType(QuoteCard), findsOneWidget);
    expect(find.text('José Martí, "Propósitos", 1881'), findsOneWidget);
    expect(e.currentLine?.id, line, reason: 'Abrirla no avanza');
    expect(e.state.quotesRead, contains('marti-hacer'));
    // Cerrarla tampoco avanza.
    await tester.tap(find.byKey(const ValueKey('quote-spot-open')));
    await tester.pump();
    expect(find.byType(QuoteCard), findsNothing);
    expect(e.currentLine?.id, line);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('una cita larga cabe en 360×640: la placa se desplaza', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: QuoteCard(quotes['marti-moneda']!))));
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.getSize(find.byKey(const ValueKey('quote-marti-moneda'))).height, lessThanOrEqualTo(640));
  });

  test('El sobre: el cuadrito tocable va en hotspots, en fracciones de la mesa', () {
    final ch = parseChapter(
      File('assets/content/chapters/05-the-blackout/script.yaml').readAsStringSync(),
      folder: '05-the-blackout',
      sites: contentSites,
    );
    final spec = ch.minigames['sobre'] as VouchersSpec;
    expect(spec.hotspots.single.quote, 'marti-conocer');
    expect(spec.steps.any((s) => s.kind == VouchersStepKind.quote), isFalse);
  });

  testWidgets('props: la pieza sobre la viñeta y el calendario, sin año', (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    const cal = PropCalendar('Julio', 4, 31);
    expect(CalendarPainter.rowsFor(cal), 5);
    expect(CalendarPainter.rowsFor(const PropCalendar('Febrero', 1, 28)), 4);
    // Se pinta sin errores en una hoja pequeña.
    final rec = ui.PictureRecorder();
    const CalendarPainter(cal).paint(Canvas(rec), const Size(80, 100));
    rec.endRecording().dispose();
    await tester.pumpWidget(
      const MaterialApp(
        home: PropsOnImage(
          image: ColoredBox(color: Colors.grey),
          asset: 'assets/images/00-prologue/IMG-001.webp',
          props: [
            ComicProp('vale', [0.1, 0.1, 0.3, 0.2]),
            ComicProp('no-existe', [0.5, 0.5, 0.2, 0.2], calendar: cal),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('comic-prop-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('comic-calendar-1')), findsNothing, reason: 'Sin la pieza, nada');
    expect(tester.takeException(), isNull);
  });
}

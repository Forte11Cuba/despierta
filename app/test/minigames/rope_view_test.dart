// "La raya del precio" (view: rope) a 360×640: la subasta del capítulo 1 se juega entera tocando
// botones (y la predicción tocando una cuerda), con y sin animaciones.

import 'package:despierta/engine/model.dart';
import 'package:despierta/minigames/auction/auction_game.dart';
import 'package:despierta/minigames/auction/auction_rope_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:despierta/minigames/table/table_stage.dart';

import '../engine/chapter1_test.dart' show loadChapter1;
import '../phone/person_driver.dart' show loadTestFonts;

String _t(GText g) => g.resolve(Gender.n);

void main() {
  final press = loadChapter1().minigames['press']! as AuctionSpec;
  // Las fuentes de verdad: con la de los tests (más ancha) el título no cabe nunca.
  setUpAll(loadTestFonts);

  test('el capítulo 1 usa la raya del precio, con cuerdas en la predicción y remember', () {
    expect(press.view, 'rope');
    final steps = [for (final ph in press.phases) ...ph.steps];
    final predict = steps.firstWhere((s) => s.kind == AuctionStepKind.predict);
    expect(predict.options.map((o) => o.rope), containsAll(['down', 'same', 'up']));
    final remember = steps.firstWhere((s) => s.remember != null).remember!;
    expect(remember.amount, lessThan(steps.firstWhere((s) => s.remember != null).numbers.price!));
  });

  for (final still in [false, true]) {
    testWidgets('la subasta se juega entera a 360×640 (animaciones reducidas: $still)', (tester) async {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      var done = false;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(size: const Size(360, 640), disableAnimations: still),
            child: Scaffold(
              body: AuctionRopeView(spec: press, text: _t, onComplete: () => done = true),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      var sawRemember = false, sawHint = false;
      for (var i = 0; i < 200 && !done; i++) {
        Finder? f;
        for (final k in ['rope-ghost-up', 'rope-print', 'rope-bid', 'rope-watch', 'rope-buy', 'rope-finish']) {
          final c = find.byKey(ValueKey(k));
          if (c.evaluate().isNotEmpty) {
            f = c;
            break;
          }
        }
        if (f != null) {
          await tester.tap(f);
        } else {
          await tester.tapAt(const Offset(180, 300));
        }
        await tester.pumpAndSettle();
        if (find.byKey(const ValueKey('rope-remember')).evaluate().isNotEmpty) sawRemember = true;
        expect(tester.takeException(), isNull);
        // El título de la fase entra entero, también con el botón de pista al lado.
        for (final ph in press.phases) {
          if (ph.title == null) continue;
          for (final el in find.text(_t(ph.title!)).evaluate()) {
            final p = tester.renderObject<RenderParagraph>(
              find.descendant(of: find.byElementPredicate((e) => e == el), matching: find.byType(RichText)),
            );
            expect(p.didExceedMaxLines, isFalse, reason: 'Título cortado: ${_t(ph.title!)}');
          }
        }
        if (find.byKey(const ValueKey('rope-hint')).evaluate().isNotEmpty) sawHint = true;
      }
      expect(done, isTrue);
      expect(sawRemember, isTrue);
      expect(sawHint, isTrue);
    });
  }

  // Prueba de la persona en Linux (420×876): los fajos flotaban en medio, con un gran vacío debajo,
  // y los pollos eran iconos pequeños junto al rótulo. Ahora los fajos van pegados encima del globo
  // y los pollos, grandes y en el centro. También en 360×640, sin desbordes.
  for (final size in [const Size(360, 640), const Size(420, 876)]) {
    testWidgets(
      'a ${size.width.toInt()}×${size.height.toInt()}: fajos abajo, junto al globo, y pollos grandes en el centro',
      (tester) async {
        tester.view.physicalSize = size * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        var done = false;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AuctionRopeView(spec: press, text: _t, onComplete: () => done = true),
            ),
          ),
        );
        await tester.pumpAndSettle();
        var checked = 0;
        for (var i = 0; i < 200 && !done; i++) {
          expect(tester.takeException(), isNull);
          final speech = find.byKey(const ValueKey('rope-speech'));
          if (speech.evaluate().isNotEmpty) {
            final top = tester.getRect(speech).top;
            var labels = 0.0;
            for (final b in press.bidders) {
              final col = tester.getRect(find.byKey(ValueKey('rope-column-${b.id}')));
              final pocket = find.byWidgetPredicate(
                (w) =>
                    w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('rope-pocket-${b.id}-'),
              );
              labels = [labels, col.bottom, tester.getRect(pocket).bottom].reduce((a, b) => a > b ? a : b);
            }
            expect(labels, lessThanOrEqualTo(top), reason: 'Los fajos no tapan el globo');
            expect(top - labels, lessThan(100), reason: 'Los fajos van pegados encima del globo');
            checked++;
          }
          // Los pollos: grandes y centrados.
          final pollos = find.byWidgetPredicate((w) => w is KitObject && w.kit == 'pollo');
          expect(pollos, findsWidgets);
          final first = tester.getRect(pollos.first), last = tester.getRect(pollos.last);
          expect(first.height, greaterThanOrEqualTo(55));
          expect(((first.left + last.right) / 2 - size.width / 2).abs(), lessThan(12));
          // Los botones, dentro de la pantalla.
          for (final el in find.byType(TableButton).evaluate()) {
            expect(tester.getRect(find.byWidget(el.widget)).bottom, lessThanOrEqualTo(size.height));
          }

          Finder? f;
          for (final k in ['rope-ghost-up', 'rope-print', 'rope-bid', 'rope-watch', 'rope-buy', 'rope-finish']) {
            final c = find.byKey(ValueKey(k));
            if (c.evaluate().isNotEmpty) {
              f = c;
              break;
            }
          }
          if (f != null) {
            await tester.tap(f);
          } else {
            await tester.tapAt(Offset(size.width / 2, 300));
          }
          await tester.pumpAndSettle();
        }
        expect(done, isTrue);
        expect(checked, greaterThan(10));
      },
    );
  }
}

// "La raya del precio" (view: rope) a 360×640: la subasta del capítulo 1 se juega entera tocando
// botones (y la predicción tocando una cuerda), con y sin animaciones.

import 'package:despierta/engine/model.dart';
import 'package:despierta/minigames/auction/auction_game.dart';
import 'package:despierta/minigames/auction/auction_rope_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engine/chapter1_test.dart' show loadChapter1;

String _t(GText g) => g.resolve(Gender.n);

void main() {
  final press = loadChapter1().minigames['press']! as AuctionSpec;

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
      var sawRemember = false;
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
      }
      expect(done, isTrue);
      expect(sawRemember, isTrue);
    });
  }
}

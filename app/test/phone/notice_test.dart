// Aviso y créditos fuera del teléfono simulado (decisión de la persona, 9 dic 2026).

import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final wide in [false, true]) {
    testWidgets('la primera vez, el aviso con Entendido; después, créditos desde el "i" (ancho: $wide)', (
      tester,
    ) async {
      tester.view.physicalSize = wide ? const Size(2400, 1600) : const Size(720, 1520);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final store = MemorySaveStore();
      final c = (await tester.runAsync(() => GameController.load(store: store, notice: true)))!;
      await tester.pumpWidget(DespiertaApp(controller: c));
      await tester.pump();
      expect(find.text(UiStrings.outsideNotice), findsOneWidget);
      expect(find.byKey(const ValueKey('credits-button')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('notice-accept')));
      await tester.pump();
      expect(find.byKey(const ValueKey('notice-screen')), findsNothing);
      expect(store.files.containsKey('notice'), isTrue);
      // Los créditos, desde fuera de las apps.
      await tester.tap(find.byKey(const ValueKey('credits-button')));
      await tester.pumpAndSettle();
      expect(find.text(UiStrings.outsideNotice), findsOneWidget);
      expect(find.text(UiStrings.creditsLicense), findsOneWidget);
      expect(find.text(UiStrings.creditsBy), findsOneWidget);
      await tester.tap(find.text(UiStrings.close));
      await tester.pumpAndSettle();
      // La segunda vez, sin aviso.
      final again = (await tester.runAsync(() => GameController.load(store: store, notice: true)))!;
      expect(again.noticeSeen, isTrue);
      await tester.pump(const Duration(seconds: 2));
    });
  }

  test('el texto del aviso es el decidido', () {
    expect(
      UiStrings.outsideNotice,
      'Despierta es un curso. Los sats del juego no tienen valor real. '
      'Nunca escribas en el juego las palabras de una wallet de verdad.',
    );
  });
}

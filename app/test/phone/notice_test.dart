// Aviso, menú y créditos fuera del teléfono simulado (decisión de la persona, 9 dic 2026;
// specs/menu.md §3.1).

import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final wide in [false, true]) {
    testWidgets('la primera vez, el aviso con Entendido; después, el menú y sus créditos (ancho: $wide)', (
      tester,
    ) async {
      tester.view.physicalSize = wide ? const Size(2400, 1600) : const Size(720, 1520);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final store = MemorySaveStore();
      final c = (await tester.runAsync(() => GameController.open(store: store, notice: true)))!;
      await tester.pumpWidget(DespiertaApp(controller: c));
      await tester.pump();
      expect(find.text('Despierta.'), findsOneWidget);
      expect(find.byKey(const ValueKey('menu-screen')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('notice-accept')));
      await tester.pump();
      expect(find.byKey(const ValueKey('notice-screen')), findsNothing);
      expect(store.files.containsKey('notice'), isTrue);
      // Tras Entendido, el menú. Los créditos, desde el menú.
      expect(find.byKey(const ValueKey('menu-screen')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('menu-credits')));
      await tester.pumpAndSettle();
      expect(find.text('Despierta.'), findsOneWidget, reason: 'Sin partida, sin nombre');
      expect(find.text(UiStrings.creditsLicense), findsOneWidget);
      expect(find.text(UiStrings.creditsBy), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('menu-back')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('menu-screen')), findsOneWidget);
      // Mirar el aviso, el menú y los créditos no crea partida.
      expect(store.files.containsKey('save'), isFalse);
      // La segunda vez, sin aviso.
      final again = (await tester.runAsync(() => GameController.open(store: store, notice: true)))!;
      expect(again.noticeSeen, isTrue);
      await tester.pump(const Duration(seconds: 2));
    });
  }

  test('el aviso: "Despierta, {nombre}." como en el Prólogo; sin nombre, "Despierta."', () {
    expect(UiStrings.outsideNotice(), 'Despierta.');
    expect(UiStrings.outsideNotice('  '), 'Despierta.');
    expect(UiStrings.outsideNotice('Lía'), 'Despierta, Lía.');
  });
}

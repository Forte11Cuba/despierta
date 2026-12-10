// Los avisos de las apps del teléfono quedan dentro de su marco (PhoneNavigator) y su texto salta
// de línea a cualquier ancho. Caso real: Naranjita 1.3 sin conexión (capítulo 5), al tocar Pagar.
// Antes, el aviso se centraba en la ventana entera: con la ventana más ancha que el teléfono se
// salía del marco por los dos lados y el texto quedaba cortado.

import 'package:despierta/engine/model.dart';
import 'package:despierta/phone/phone_navigator.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'person_driver.dart';

bool inside(Rect outer, Rect inner) =>
    inner.left >= outer.left - 0.5 &&
    inner.top >= outer.top - 0.5 &&
    inner.right <= outer.right + 0.5 &&
    inner.bottom <= outer.bottom + 0.5;

void main() {
  const sizes = {
    '360×640 (teléfono)': Size(360, 640),
    'ventana estrecha': Size(260, 640),
    'ventana ancha (marco más estrecho que la ventana)': Size(1000, 760),
    'ventana ancha y baja': Size(900, 600),
  };
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    testWidgets('Sin conexión dentro del marco: $name', (tester) async {
      // Se llega a Enviar › Lightning a 360×640 (el conductor toca como en un teléfono) y luego se cambia la
      // ventana, como quien la estrecha o la ensancha en Linux.
      final c = await bootAt(tester, '05-the-blackout/s1-apagon');
      final e = c.engine;
      await until(tester, c, () => e.awaits(AwaitKind.tryPay));
      tester.view.physicalSize = size * 2;
      await wait(tester);
      await tapKey(tester, 'nj-send');
      await tapKey(tester, 'nj-send-ln');
      expect(tester.takeException(), isNull);

      final phone = tester.getRect(find.byType(PhoneNavigator));
      final panel = tester.getRect(
        find.descendant(of: find.byKey(const ValueKey('nj-offline')), matching: find.byType(Material)).first,
      );
      final text = tester.getRect(find.text(UiStrings.offlineLightning));
      final close = tester.getRect(find.byKey(const ValueKey('nj-offline-close')));
      expect(inside(phone, panel), isTrue, reason: 'panel $panel fuera del teléfono $phone');
      expect(inside(panel, text), isTrue, reason: 'texto $text fuera del panel $panel');
      expect(inside(panel, close), isTrue, reason: 'Cerrar $close fuera del panel $panel');
      // El texto no cabe en una línea en ninguno de estos anchos: tiene que saltar.
      expect(text.height, greaterThan(16 * 1.5), reason: 'el texto no salta de línea');

      await tapKey(tester, 'nj-offline-close');
      expect(find.text(UiStrings.offlineLightning), findsNothing);
      expect(e.awaits(AwaitKind.tryPay), isFalse);
    });
  }

  testWidgets('Atrás de Android cierra el aviso y no cambia de pantalla', (tester) async {
    final c = await bootAt(tester, '05-the-blackout/s1-apagon');
    final e = c.engine;
    await until(tester, c, () => e.awaits(AwaitKind.tryPay));
    final screen = e.screenApp;
    await tapKey(tester, 'nj-send');
    await tapKey(tester, 'nj-send-ln');
    expect(find.text(UiStrings.offlineLightning), findsOneWidget);
    await tester.binding.handlePopRoute();
    await wait(tester);
    expect(find.text(UiStrings.offlineLightning), findsNothing);
    expect(e.screenApp, screen);
  });
}

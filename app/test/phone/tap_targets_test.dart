// Zonas tocables de 48 dp en las pantallas que el recorrido de pantallas encontró pequeñas (10 dic
// 2026): la flecha de Atrás de los chats y la de la barra de abajo, y los botones Instalar / Abrir /
// Actualizar de Apklisto.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'person_driver.dart';

void main() {
  setUpAll(loadTestFonts);

  testWidgets('Atrás en un chat y en la barra de abajo: 48 × 48 dp', (tester) async {
    final c = await bootAt(tester, '01-melting-money/s3-faro');
    final e = c.engine;
    await wait(tester);
    e.openApp('teveotodus');
    await wait(tester);
    e.openChat(e.state.phone.chats.firstWhere((ch) => ch.app == 'teveotodus').key);
    await wait(tester);
    for (final key in ['chat-back', 'nav-back']) {
      final back = find.byKey(ValueKey(key));
      expect(back, findsOneWidget, reason: key);
      final size = tester.getSize(back);
      expect(size.width, greaterThanOrEqualTo(48), reason: key);
      expect(size.height, greaterThanOrEqualTo(48), reason: key);
    }
    // La flecha de abajo, entera dentro de la pantalla.
    expect(tester.getRect(find.byKey(const ValueKey('nav-back'))).bottom, lessThanOrEqualTo(640));
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Apklisto: Instalar y Abrir tienen 48 dp de alto para el dedo', (tester) async {
    final c = await bootAt(tester, '01-melting-money/s6-naranjita');
    final e = c.engine;
    await wait(tester);
    e.openApp('apklisto');
    await wait(tester);
    final rows = find.byWidgetPredicate(
      (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('apklisto-row-action-'),
    );
    expect(rows, findsWidgets);
    for (final el in rows.evaluate()) {
      final size = tester.getSize(find.byWidget(el.widget));
      expect(size.height, greaterThanOrEqualTo(48), reason: '${el.widget.key}');
    }
    await tester.pump(const Duration(seconds: 4));
  });
}

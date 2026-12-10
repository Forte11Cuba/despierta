// Movimientos de Naranjita a 360 dp con las fuentes de verdad (recorrido de pantallas, 10 dic 2026):
// "sats" nunca se queda solo en el segundo renglón del título, y el subtítulo de Abrir canal va en dos
// renglones enteros ("comisión 200" y "En el bloque N"), sin cortar.

import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'person_driver.dart';

void main() {
  setUpAll(loadTestFonts);

  test('keepUnit une la cifra y "sats" con un espacio que no parte', () {
    expect(UiStrings.keepUnit('Recibido · 21 000 sats'), 'Recibido · 21 000 sats');
    expect(UiStrings.keepUnit('1 sat'), '1 sat');
    expect(UiStrings.keepUnit('Pagado · sats de Mayra'), 'Pagado · sats de Mayra');
  });

  testWidgets('capítulo 5: las filas del inicio de Naranjita se leen enteras', (tester) async {
    final c = await bootAt(tester, '05-the-blackout/s1-naranjita');
    await wait(tester);
    c.engine.openApp('naranjita');
    await wait(tester);
    final open = find.byWidgetPredicate(
      (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('nj-open-'),
    );
    await tester.scrollUntilVisible(open, 120, scrollable: find.byType(Scrollable).last);
    await wait(tester);
    final paragraphs = find.descendant(of: open, matching: find.byType(RichText));
    var sawSub = false;
    for (final el in paragraphs.evaluate()) {
      final p = el.renderObject! as RenderParagraph;
      final text = p.text.toPlainText();
      expect(p.didExceedMaxLines, isFalse, reason: 'Cortado: $text');
      if (text.contains('sats')) expect(text, contains(' sats'), reason: text);
      if (text.contains(UiStrings.njInBlock(0).split(' ').first) && text.contains('\n')) sawSub = true;
    }
    expect(sawSub, isTrue, reason: 'comisión y bloque, cada uno en su renglón');
    await tester.pump(const Duration(seconds: 4));
  });
}

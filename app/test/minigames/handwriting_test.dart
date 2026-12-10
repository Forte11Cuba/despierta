// La letra a mano no se recorta: los rabos de p, g, q, y, j bajan del renglón (prueba de la
// persona, 10 dic 2026).

import 'package:despierta/minigames/backup/backup_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('la hoja de las 12 palabras no recorta los renglones', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: HandSheet(words: ['panel', 'pass', 'jungle', 'query'], written: 4, columns: 1, rowHeight: 15.5),
        ),
      ),
    );
    for (final t in tester.widgetList<Text>(find.byType(Text))) {
      expect(t.overflow, isNot(TextOverflow.clip), reason: t.data);
    }
    expect(find.text('1. panel'), findsOneWidget);
  });
}

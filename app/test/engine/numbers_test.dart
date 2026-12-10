// Las cifras con miles ("9 800", "10 000") no se parten entre dos renglones: el formateador de la
// app y el motor, al mostrar textos del guion, usan un espacio que no parte la línea (U+00A0).

import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'chapter4_test.dart' show loadChapter4;

const _nbsp = '\u00A0';

void main() {
  test('el formateador de cifras usa el espacio que no parte', () {
    expect(UiStrings.groupThousands(9800), '9${_nbsp}800');
    expect(UiStrings.groupThousands(10000000), '10${_nbsp}000${_nbsp}000');
    expect(UiStrings.groupThousands(-1500), '-1${_nbsp}500');
    expect(UiStrings.groupThousands(999), '999');
    expect(UiStrings.sats(8000), '8${_nbsp}000 sats');
  });

  test('keepNumbersTogether cambia solo el espacio de los miles', () {
    expect(keepNumbersTogether('puedo mandar 9 800 y recibir cero'), 'puedo mandar 9${_nbsp}800 y recibir cero');
    expect(keepNumbersTogether('10 000 000 sats'), '10${_nbsp}000${_nbsp}000 sats');
    expect(keepNumbersTogether('el 1 de 2'), 'el 1 de 2');
    expect(keepNumbersTogether('de 3 4000'), 'de 3 4000');
    expect(keepNumbersTogether('a las 10 30'), 'a las 10 30');
    expect(keepNumbersTogether('sin cifras'), 'sin cifras');
  });

  test('el motor muestra las cifras del guion sin partir', () {
    final ch = loadChapter4();
    final e = StoryEngine(chapter: ch, state: GameState.start(ch));
    final n3 = ch.sceneIndex['s4-factura']!;
    final line = n3.lines[n3.lineIndex['n3']!];
    final shown = e.text(line.text!);
    expect(shown, contains('9${_nbsp}800'));
    expect(shown, isNot(contains('9 800')));
  });

  testWidgets('"9 800" no se parte en un renglón estrecho', (tester) async {
    final text = keepNumbersTogether('El cubo, lleno: puedo mandar 9 800 y recibir cero.');
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 120,
            child: Text(text, key: const ValueKey('t'), style: const TextStyle(fontSize: 14)),
          ),
        ),
      ),
    );
    final render = tester.renderObject<RenderParagraph>(find.byKey(const ValueKey('t')));
    final start = text.indexOf('9$_nbsp');
    final boxes = render.getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: start + 5));
    expect(boxes.map((b) => b.top).toSet(), hasLength(1), reason: '"9 800" en un solo renglón');
  });
}

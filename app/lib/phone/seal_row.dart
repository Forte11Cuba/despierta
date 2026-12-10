// El sello de una app (script.md §2.13): ocho símbolos de una paleta fija de 16 (letras A a P). Es
// la paleta de los sellos del capítulo 2 ampliada: la forma sale de la letra (círculo, cuadrado,
// triángulo, rombo) y cada color lleva además su relleno (lleno, hueco, con punto, con raya), así los
// 16 se distinguen sin ver el color. El motor no calcula nada: dibuja lo que dice el guion.

import 'package:flutter/material.dart';

/// Los colores del sello del capítulo 2.
const sealColors = [Color(0xFF4F7CAC), Color(0xFF5E9C6A), Color(0xFFB0584F), Color(0xFF8A6BB0)];

/// Índice (0–15) de una letra del sello, o -1.
int sealIndex(String letter) {
  final c = letter.toUpperCase().codeUnitAt(0) - 65;
  return c >= 0 && c < 16 ? c : -1;
}

class SealRow extends StatelessWidget {
  const SealRow(this.value, {super.key, this.size = 22, this.highlight = const {}});

  /// 8 letras de A a P.
  final String value;
  final double size;

  /// Posiciones resaltadas (los símbolos que no coinciden al comparar).
  final Set<int> highlight;

  @override
  Widget build(BuildContext context) {
    final letters = value.split('');
    return Semantics(
      label: letters.join(' '),
      excludeSemantics: true,
      child: Wrap(
        spacing: size * 0.25,
        runSpacing: size * 0.25,
        children: [
          for (var i = 0; i < letters.length; i++)
            Container(
              key: ValueKey('seal-$i-${letters[i]}'),
              padding: EdgeInsets.all(size * 0.08),
              decoration: highlight.contains(i)
                  ? BoxDecoration(
                      border: Border.all(color: const Color(0xFFD0101B), width: 2),
                      borderRadius: BorderRadius.circular(4),
                    )
                  : null,
              child: CustomPaint(size: Size.square(size), painter: SealSymbol(sealIndex(letters[i]))),
            ),
        ],
      ),
    );
  }
}

class SealSymbol extends CustomPainter {
  const SealSymbol(this.index);

  final int index;

  @override
  void paint(Canvas canvas, Size size) {
    if (index < 0) return;
    final color = sealColors[(index ~/ 4) % 4];
    final style = index ~/ 4;
    final r = Offset.zero & size;
    final shape = switch (index % 4) {
      0 => Path()..addOval(r.deflate(1)),
      1 => Path()..addRect(r.deflate(size.width * 0.08)),
      2 =>
        Path()
          ..moveTo(r.center.dx, r.top + 1)
          ..lineTo(r.right - 1, r.bottom - 1)
          ..lineTo(r.left + 1, r.bottom - 1)
          ..close(),
      _ =>
        Path()
          ..moveTo(r.center.dx, r.top)
          ..lineTo(r.right, r.center.dy)
          ..lineTo(r.center.dx, r.bottom)
          ..lineTo(r.left, r.center.dy)
          ..close(),
    };
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.12;
    final mark = Paint()..color = Colors.white;
    switch (style) {
      case 0:
        canvas.drawPath(shape, fill);
      case 1:
        canvas.drawPath(shape, stroke);
      case 2:
        canvas.drawPath(shape, fill);
        final c = index % 4 == 2 ? Offset(r.center.dx, r.height * 0.66) : r.center;
        canvas.drawCircle(c, size.width * 0.13, mark);
      default:
        canvas.drawPath(shape, stroke);
        final y = index % 4 == 2 ? r.height * 0.7 : r.center.dy;
        canvas.drawLine(
          Offset(r.width * 0.3, y),
          Offset(r.width * 0.7, y),
          Paint()
            ..color = color
            ..strokeWidth = size.width * 0.12,
        );
    }
  }

  @override
  bool shouldRepaint(SealSymbol old) => old.index != index;
}

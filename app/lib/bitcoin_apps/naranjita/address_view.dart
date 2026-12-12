// Cómo se enseña una dirección: en grupos de 4 caracteres, con el principio y el final
// destacados (spec del capítulo 1, §7.1 y §7.3). Lo usan Naranjita (Recibir) y la caja de texto
// de las mensajerías al pegar. También el código QR, pintado sin imágenes ni widgets externos.

import 'package:flutter/material.dart';
import 'package:qr/qr.dart';

/// Grupos destacados: los tres primeros y los dos últimos (script.md §2.5).
const highlightedStart = 3;
const highlightedEnd = 2;

/// La dirección en grupos de 4.
List<String> addressGroups(String address) => [
  for (var i = 0; i < address.length; i += 4) address.substring(i, (i + 4).clamp(0, address.length)),
];

/// Dirección en grupos de 4, monoespaciada, con los [highlightedStart] primeros y [highlightedEnd] últimos grupos en
/// [highlight] y negrita. Con [highlightMiddle] (Naranjita 1.5 y la cajita), destaca también un grupo del medio.
class AddressText extends StatelessWidget {
  const AddressText(
    this.address, {
    super.key,
    required this.color,
    required this.highlight,
    this.fontSize = 17,
    this.textAlign = TextAlign.center,
    this.startGroups = highlightedStart,
    this.highlightMiddle = false,
    this.highlightBg,
  });

  final String address;

  /// Grupos destacados al principio. En una factura de Lightning, 0: el principio es igual en
  /// todas las del mismo importe y lo que se compara es el final (script.md §6).
  final int startGroups;
  final Color color;
  final Color highlight;
  final double fontSize;
  final TextAlign textAlign;

  /// Destaca también un grupo del medio (principio, medio y final; spec 08 §4.3 y §8.2).
  final bool highlightMiddle;

  /// Fondo opcional detrás de los grupos destacados (la cajita usa `#1C1F22`).
  final Color? highlightBg;

  @override
  Widget build(BuildContext context) {
    final groups = addressGroups(address);
    final midIndex = highlightMiddle && groups.length >= 5 ? groups.length ~/ 2 : -1;
    final startCount = highlightMiddle ? 1 : startGroups;
    final endCount = highlightMiddle ? 1 : highlightedEnd;
    final base = TextStyle(
      color: color,
      fontSize: fontSize,
      height: 1.5,
      fontFamily: 'monospace',
      fontFamilyFallback: const ['Courier', 'RobotoMono'],
      letterSpacing: 0.5,
    );
    final strong = base.copyWith(color: highlight, fontWeight: FontWeight.w700, backgroundColor: highlightBg);
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < groups.length; i++) ...[
            if (i > 0) TextSpan(text: ' ', style: base),
            TextSpan(
              text: groups[i],
              style: (i < startCount || i == midIndex || i >= groups.length - endCount) ? strong : base,
            ),
          ],
        ],
      ),
      textAlign: textAlign,
      key: const ValueKey('address-text'),
    );
  }
}

/// Código QR de [data], en módulos negros sobre blanco con margen de 4 módulos (zona tranquila).
class QrView extends StatelessWidget {
  const QrView(this.data, {super.key, this.size = 220});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _QrPainter(QrImage(QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.M))),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.qr);

  final QrImage qr;

  @override
  void paint(Canvas canvas, Size size) {
    const quiet = 4;
    final n = qr.moduleCount + quiet * 2;
    final m = size.width / n;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final dark = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    final path = Path();
    for (var r = 0; r < qr.moduleCount; r++) {
      for (var c = 0; c < qr.moduleCount; c++) {
        if (qr.isDark(r, c)) {
          // Un poco más grande para que no queden rayas entre módulos al redondear.
          path.addRect(Rect.fromLTWH((c + quiet) * m, (r + quiet) * m, m + 0.5, m + 0.5));
        }
      }
    }
    canvas.drawPath(path, dark);
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.qr != qr;
}

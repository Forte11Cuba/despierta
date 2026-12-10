import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../engine/model.dart';
import '../engine/story_engine.dart';
import 'theme.dart';
import 'ui_strings.dart';

/// Nombre visible de una app: el del canon o, si es una copia de Apklisto, el del guion.
String appLabel(StoryEngine e, String app) => e.chapter.phone.copy(app)?.name ?? UiStrings.appNames[app] ?? '';

/// Icono de una app (o el avatar de Faro).
///
/// Carga `assets/icons/<id>.webp` (cuadrado, 192 × 192 px, fondo transparente). Mientras el
/// archivo no exista, dibuja un marcador provisional muy simple. Sustituir un icono es solo
/// poner el archivo: no hace falta tocar el código.
class AppIcon extends StatelessWidget {
  const AppIcon(this.id, {super.key, this.size = 48});

  /// `tuzona`, `teveotodus`, `susurro`, `apklisto`, `faro` o `settings` (engranaje dibujado).
  final String id;
  final double size;

  /// Apps sin archivo de icono: se dibujan siempre.
  static const _drawn = {'settings', 'messages'};

  /// Apps cuyo archivo de icono no se llama como su id.
  static const _files = {'notes': 'notas', 'browser': 'balsa'};

  @override
  Widget build(BuildContext context) {
    if (_drawn.contains(id)) {
      return SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _PlaceholderIcon(id)),
      );
    }
    final px = (size * MediaQuery.devicePixelRatioOf(context)).round();
    final file = _files[id] ?? id;
    return SizedBox.square(
      dimension: size,
      child: Image.asset(
        'assets/icons/$file.webp',
        width: size,
        height: size,
        cacheWidth: px,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => CustomPaint(size: Size.square(size), painter: _PlaceholderIcon(id)),
      ),
    );
  }
}

/// Marcadores provisionales: un círculo de color con una forma básica, sin letras.
class _PlaceholderIcon extends CustomPainter {
  _PlaceholderIcon(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    final p = Paint()..isAntiAlias = true;
    switch (id) {
      case 'tuzona':
        canvas.drawCircle(c, r, p..color = DColors.fiatSlate);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: r, height: r * 0.7), Radius.circular(r * 0.1)),
          p..color = Colors.white,
        );
      case 'teveotodus':
        canvas.drawCircle(c, r, p..color = Colors.black);
        canvas.drawCircle(c, r * 0.5, p..color = DColors.tvtRed);
        canvas.drawCircle(c, r * 0.18, p..color = Colors.white);
      case 'settings':
        // Engranaje genérico: dientes, rueda y hueco.
        canvas.drawCircle(c, r, p..color = const Color(0xFF3A4046));
        p.color = const Color(0xFFDDE1E4);
        for (var i = 0; i < 8; i++) {
          canvas.save();
          canvas.translate(r, r);
          canvas.rotate(i * math.pi / 4);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(0, -r * 0.5), width: r * 0.26, height: r * 0.3),
              Radius.circular(r * 0.05),
            ),
            p,
          );
          canvas.restore();
        }
        canvas.drawCircle(c, r * 0.46, p);
        canvas.drawCircle(c, r * 0.2, p..color = const Color(0xFF3A4046));
      case 'susurro':
        canvas.drawCircle(c, r, p..color = const Color(0xFF2A2F34));
        for (var i = 0; i < 3; i++) {
          canvas.drawCircle(Offset(r * (0.55 + i * 0.45), r), r * (0.14 - i * 0.03), p..color = DColors.susText);
        }
      case 'faro':
        canvas.drawCircle(c, r, p..color = DColors.ink);
        final tower = Path()
          ..moveTo(r * 0.82, r * 1.6)
          ..lineTo(r * 0.9, r * 0.75)
          ..lineTo(r * 1.1, r * 0.75)
          ..lineTo(r * 1.18, r * 1.6)
          ..close();
        canvas.drawPath(tower, p..color = DColors.orange);
        canvas.drawCircle(Offset(r, r * 0.6), r * 0.14, p..color = DColors.orange);
      case 'maranon':
        // Un marañón gris claro con su semilla (spec del capítulo 5): nunca naranja.
        canvas.drawCircle(c, r, p..color = const Color(0xFF3A4046));
        canvas.drawOval(
          Rect.fromCenter(center: Offset(r, r * 1.15), width: r * 0.95, height: r * 0.8),
          p..color = const Color(0xFFD5D8DB),
        );
        final seed = Path()
          ..moveTo(r * 0.7, r * 0.75)
          ..quadraticBezierTo(r * 0.9, r * 0.2, r * 1.35, r * 0.45)
          ..quadraticBezierTo(r * 1.1, r * 0.7, r * 0.7, r * 0.75);
        canvas.drawPath(seed, p..color = const Color(0xFF9AA1A7));
      case 'messages':
        // Mensajes (SMS, script.md §2.11): un globo blanco sobre gris azulado. Dibujo propio.
        canvas.drawCircle(c, r, p..color = const Color(0xFF37474F));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(r, r * 0.92), width: r * 1.1, height: r * 0.8),
            Radius.circular(r * 0.22),
          ),
          p..color = Colors.white,
        );
        canvas.drawPath(
          Path()
            ..moveTo(r * 0.7, r * 1.25)
            ..lineTo(r * 0.62, r * 1.55)
            ..lineTo(r * 0.98, r * 1.28)
            ..close(),
          p,
        );
      default:
        canvas.drawCircle(c, r, p..color = Colors.grey);
    }
  }

  @override
  bool shouldRepaint(_PlaceholderIcon old) => old.id != id;
}

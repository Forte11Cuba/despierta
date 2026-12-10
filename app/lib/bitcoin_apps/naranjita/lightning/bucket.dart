// El cubo de agua: la metáfora visual de un canal de Lightning (decidido por la persona, 9 dic 2026).
//
// Un canal es un cubo. El agua (azul, como en los minijuegos; decidido el 9 dic 2026, script.md
// §2.5) es lo que está de tu lado, "Puedes enviar"; lo
// vacío es el lado del otro, "Puedes recibir". Pagar vacía el cubo; cobrar lo llena; el cubo (la
// capacidad) no cambia. Lo dibuja el motor con un CustomPainter: sin imágenes, sin animación
// continua. Solo se anima el nivel cuando cambia (una interpolación corta), y nada si el sistema
// pide quitar animaciones.
//
// Piezas reutilizables:
// - [SatsBucket]: un cubo (inicio de Naranjita, Ajustes › Canales, "La ruta": cubos entre casas).
// - [BucketPair]: dos cubos unidos por un tubo, cada uno con los sats de un lado (minijuego
//   "Canales"): lo que sale de uno entra en el otro y el total no cambia.
// - [BucketPainter] y [BucketPairPainter], por si un minijuego los pinta dentro de su propio lienzo.

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Colores del cubo.
abstract final class BucketColors {
  /// Azul agua, el mismo de las piezas `kit/cubo-N-lleno` ("Dos cubos", "La ruta").
  static const water = Color(0xFF4F9CC4);
  static const surface = Color(0xFF8CCCE2);
  static const outline = Color(0xFFD8CFC6);
  static const empty = Color(0x14FFFFFF);
}

/// Duración de la subida o bajada del agua.
const bucketAnimation = Duration(milliseconds: 700);

double _fraction(int fill, int capacity) => capacity <= 0 ? 0 : (fill / capacity).clamp(0.0, 1.0);

/// Un cubo con [fill] sats de agua sobre [capacity]. Al cambiar [fill], el agua sube o baja.
class SatsBucket extends StatelessWidget {
  const SatsBucket({
    super.key,
    required this.capacity,
    required this.fill,
    this.fillFrom,
    this.width = 72,
    this.height = 84,
    this.handle = true,
    this.dimmed = false,
    this.dashed = false,
    this.water = BucketColors.water,
    this.outline = BucketColors.outline,
    this.duration = bucketAnimation,
    this.semanticLabel,
  });

  /// Trazo discontinuo: un canal que aún espera su bloque (script.md §2.5).
  final bool dashed;

  final int capacity;

  /// Sats de tu lado (el agua).
  final int fill;

  /// Nivel del que parte el agua la primera vez que se dibuja (por ejemplo, el de antes de pagar en
  /// la pantalla "Pagado"). Null: aparece ya en [fill].
  final int? fillFrom;
  final double width;
  final double height;

  /// Asa encima del cubo (quitarla en tamaños pequeños, como en "La ruta").
  final bool handle;

  /// Atenuado (por ejemplo, un canal pendiente de su bloque).
  final bool dimmed;
  final Color water;
  final Color outline;
  final Duration duration;

  /// Lo que leen los lectores de pantalla.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final noAnim = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final target = _fraction(fill, capacity);
    return Semantics(
      label: semanticLabel,
      image: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: fillFrom == null ? null : _fraction(fillFrom!, capacity), end: target),
        duration: noAnim ? Duration.zero : duration,
        curve: Curves.easeInOut,
        builder: (context, f, _) => CustomPaint(
          size: Size(width, height),
          painter: BucketPainter(
            fraction: f,
            handle: handle,
            water: dimmed ? water.withValues(alpha: 0.45) : water,
            outline: outline,
            dashed: dashed,
            moving: (f - target).abs() > 0.001,
          ),
        ),
      ),
    );
  }
}

/// Pinta un cubo con el agua a [fraction] (0–1) de su altura, en el rectángulo que se le dé.
class BucketPainter extends CustomPainter {
  const BucketPainter({
    required this.fraction,
    this.handle = true,
    this.water = BucketColors.water,
    this.outline = BucketColors.outline,
    this.moving = false,
    this.dashed = false,
  });

  final bool dashed;
  final double fraction;
  final bool handle;
  final Color water;
  final Color outline;

  /// El agua se está moviendo: la superficie se inclina un poco.
  final bool moving;

  @override
  void paint(Canvas canvas, Size size) => paintBucket(canvas, Offset.zero & size);

  /// Pinta el cubo dentro de [r]. Devuelve el contorno del cubo (para unir tubos).
  Path paintBucket(Canvas canvas, Rect r) {
    final stroke = math.max(1.5, r.width / 28);
    final top = r.top + (handle ? r.height * 0.18 : stroke);
    final bottom = r.bottom - stroke / 2;
    final inset = r.width * 0.12;
    final body = Path()
      ..moveTo(r.left + stroke / 2, top)
      ..lineTo(r.right - stroke / 2, top)
      ..lineTo(r.right - inset, bottom)
      ..lineTo(r.left + inset, bottom)
      ..close();

    canvas.drawPath(body, Paint()..color = BucketColors.empty);

    final f = fraction.clamp(0.0, 1.0);
    if (f > 0) {
      final level = bottom - (bottom - top) * f;
      final tilt = moving ? r.height * 0.03 : 0.0;
      canvas.save();
      canvas.clipPath(body);
      final w = Path()
        ..moveTo(r.left, level - tilt)
        ..lineTo(r.right, level + tilt)
        ..lineTo(r.right, r.bottom)
        ..lineTo(r.left, r.bottom)
        ..close();
      canvas.drawPath(w, Paint()..color = water);
      canvas.drawLine(
        Offset(r.left, level - tilt),
        Offset(r.right, level + tilt),
        Paint()
          ..color = Color.lerp(water, Colors.white, 0.35)!
          ..strokeWidth = math.max(1.0, stroke * 0.8),
      );
      canvas.restore();
    }

    final line = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeJoin = StrokeJoin.round;
    if (dashed) {
      for (final m in body.computeMetrics()) {
        final dash = stroke * 3;
        for (var d = 0.0; d < m.length; d += dash * 2) {
          canvas.drawPath(m.extractPath(d, d + dash), line);
        }
      }
    } else {
      canvas.drawPath(body, line);
    }
    // Borde del cubo, un poco más grueso.
    canvas.drawLine(Offset(r.left, top), Offset(r.right, top), line..strokeWidth = stroke * 1.4);
    if (handle) {
      final h = Rect.fromLTRB(r.left + r.width * 0.16, r.top + stroke, r.right - r.width * 0.16, top + r.height * 0.2);
      canvas.drawArc(h, math.pi, math.pi, false, line..strokeWidth = stroke * 0.8);
    }
    return body;
  }

  @override
  bool shouldRepaint(BucketPainter old) =>
      old.fraction != fraction ||
      old.handle != handle ||
      old.water != water ||
      old.outline != outline ||
      old.moving != moving ||
      old.dashed != dashed;
}

/// Dos cubos unidos por un tubo (minijuego "Canales"): [left] sats en el de la izquierda y [right]
/// en el de la derecha. Cada cubo cabe el total del canal (`left + right`), como el canal entero:
/// lo que sale de uno entra en el otro. Mientras el agua se mueve, el tubo se ve lleno.
class BucketPair extends StatelessWidget {
  const BucketPair({
    super.key,
    required this.left,
    required this.right,
    this.width = 220,
    this.height = 90,
    this.duration = bucketAnimation,
    this.semanticLabel,
  });

  final int left;
  final int right;
  final double width;
  final double height;
  final Duration duration;
  final String? semanticLabel;

  int get total => left + right;

  @override
  Widget build(BuildContext context) {
    final noAnim = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final target = _fraction(left, total);
    return Semantics(
      label: semanticLabel,
      image: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: target),
        duration: noAnim ? Duration.zero : duration,
        curve: Curves.easeInOut,
        builder: (context, f, _) => CustomPaint(
          size: Size(width, height),
          painter: BucketPairPainter(leftFraction: f, flowing: (f - target).abs() > 0.001),
        ),
      ),
    );
  }
}

/// Pinta [BucketPair]: el cubo de la izquierda con [leftFraction] de agua y el de la derecha con el
/// resto, y el tubo entre los dos por abajo.
class BucketPairPainter extends CustomPainter {
  const BucketPairPainter({required this.leftFraction, this.flowing = false});

  final double leftFraction;
  final bool flowing;

  @override
  void paint(Canvas canvas, Size size) {
    final bw = size.width * 0.36;
    final pipeY = size.height * 0.84;
    final pipeH = math.max(4.0, size.height * 0.08);
    final pipe = Rect.fromLTRB(bw * 0.8, pipeY - pipeH / 2, size.width - bw * 0.8, pipeY + pipeH / 2);
    canvas.drawRect(pipe, Paint()..color = flowing ? BucketColors.water : BucketColors.empty);
    canvas.drawRect(
      pipe,
      Paint()
        ..color = BucketColors.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, bw / 28),
    );
    final f = leftFraction.clamp(0.0, 1.0);
    BucketPainter(
      fraction: f,
      handle: false,
      moving: flowing,
    ).paintBucket(canvas, Rect.fromLTWH(0, 0, bw, size.height));
    BucketPainter(
      fraction: 1 - f,
      handle: false,
      moving: flowing,
    ).paintBucket(canvas, Rect.fromLTWH(size.width - bw, 0, bw, size.height));
  }

  @override
  bool shouldRepaint(BucketPairPainter old) => old.leftFraction != leftFraction || old.flowing != flowing;
}

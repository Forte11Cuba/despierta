// Una pantalla dibujada en perspectiva: el motor pinta un widget plano y lo deforma con una
// homografía para que encaje en las 4 esquinas de la pantalla del dibujo (`screen_corners`,
// script.md §2.5 y §8.4). Sin paquetes: una `Matrix4` y el `Transform` de Flutter.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// La homografía que lleva el rectángulo `0,0 – size` a [quad] (arriba a la izquierda, arriba a
/// la derecha, abajo a la derecha, abajo a la izquierda), como una `Matrix4` para `Transform`.
///
/// Método de Heckbert (cuadrado unidad → cuadrilátero), compuesto con el escalado de [size] al
/// cuadrado unidad. Si el cuadrilátero es un paralelogramo, la transformación es afín.
Matrix4 quadTransform(Size size, List<Offset> quad) {
  assert(quad.length == 4);
  final [p0, p1, p2, p3] = quad;
  final dx1 = p1.dx - p2.dx, dx2 = p3.dx - p2.dx, dx3 = p0.dx - p1.dx + p2.dx - p3.dx;
  final dy1 = p1.dy - p2.dy, dy2 = p3.dy - p2.dy, dy3 = p0.dy - p1.dy + p2.dy - p3.dy;
  double g = 0, h = 0;
  final den = dx1 * dy2 - dx2 * dy1;
  if ((dx3.abs() > 1e-9 || dy3.abs() > 1e-9) && den.abs() > 1e-12) {
    g = (dx3 * dy2 - dx2 * dy3) / den;
    h = (dx1 * dy3 - dx3 * dy1) / den;
  }
  final a = p1.dx - p0.dx + g * p1.dx, b = p3.dx - p0.dx + h * p3.dx, c = p0.dx;
  final d = p1.dy - p0.dy + g * p1.dy, e = p3.dy - p0.dy + h * p3.dy, f = p0.dy;
  final sx = size.width == 0 ? 0.0 : 1 / size.width, sy = size.height == 0 ? 0.0 : 1 / size.height;
  // x' = (a·u + b·v + c) / (g·u + h·v + 1), con u = x/ancho y v = y/alto. La z no se toca.
  return Matrix4.zero()
    ..setEntry(0, 0, a * sx)
    ..setEntry(0, 1, b * sy)
    ..setEntry(0, 3, c)
    ..setEntry(1, 0, d * sx)
    ..setEntry(1, 1, e * sy)
    ..setEntry(1, 3, f)
    ..setEntry(2, 2, 1)
    ..setEntry(3, 0, g * sx)
    ..setEntry(3, 1, h * sy)
    ..setEntry(3, 3, 1);
}

/// Aplica [m] a un punto (con la división de perspectiva).
Offset projectPoint(Matrix4 m, Offset p) {
  final s = m.storage; // Por columnas.
  final x = s[0] * p.dx + s[4] * p.dy + s[12];
  final y = s[1] * p.dx + s[5] * p.dy + s[13];
  final w = s[3] * p.dx + s[7] * p.dy + s[15];
  return Offset(x / w, y / w);
}

/// Las 4 esquinas de una lista de 8 fracciones `[x0, y0, x1, y1, x2, y2, x3, y3]` (arriba a la
/// izquierda y en el sentido de las agujas del reloj), o `null` si la lista no vale.
List<Offset>? cornersFrom(List<double>? f) {
  if (f == null || f.length != 8) return null;
  return [for (var i = 0; i < 8; i += 2) Offset(f[i], f[i + 1])];
}

/// El tamaño "plano" de un cuadrilátero: la media de sus lados opuestos. En él se dibuja el
/// contenido antes de deformarlo, para que el texto salga a una escala parecida a la final.
Size quadSize(List<Offset> q) {
  double len(Offset a, Offset b) => (a - b).distance;
  return Size((len(q[0], q[1]) + len(q[3], q[2])) / 2, (len(q[0], q[3]) + len(q[1], q[2])) / 2);
}

/// [child] dibujado en un rectángulo plano de [quadSize] y deformado hasta [corners] (en
/// coordenadas del padre, que debe ser un `Stack`), recortado con esquinas redondeadas.
class QuadScreen extends StatelessWidget {
  const QuadScreen({super.key, required this.corners, required this.builder, this.radius = 0.06});

  final List<Offset> corners;
  final Widget Function(Size size) builder;

  /// Radio de las esquinas, como fracción del lado corto (0: sin recorte).
  final double radius;

  @override
  Widget build(BuildContext context) {
    final size = quadSize(corners);
    if (size.isEmpty) return const SizedBox.shrink();
    return Positioned(
      left: 0,
      top: 0,
      width: size.width,
      height: size.height,
      child: Transform(
        transform: quadTransform(size, corners),
        child: radius <= 0
            ? builder(size)
            : ClipRRect(
                borderRadius: BorderRadius.circular(math.min(size.width, size.height) * radius),
                child: builder(size),
              ),
      ),
    );
  }
}

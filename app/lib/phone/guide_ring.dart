import 'package:flutter/material.dart';

import 'theme.dart';

/// El aro naranja de las guías (script.md §2.2): marca lo que hay que tocar y **late**, crece y
/// se encoge suavemente en un ciclo de 1,2 s. Es un cambio de tamaño, no un parpadeo.
///
/// - Si el sistema pide reducir animaciones (`MediaQuery.disableAnimations`), el aro queda fijo.
/// - El latido no reconstruye nada: un [AnimationController] local repinta solo el aro (dentro de
///   un [RepaintBoundary]), no la pantalla.
/// - El aro se dibuja dentro de los límites del widget: [padding] deja el sitio para que crezca.
class GuideRing extends StatefulWidget {
  const GuideRing({
    super.key,
    required this.active,
    required this.child,
    this.shape = BoxShape.circle,
    this.radius = 14,
    this.strokeWidth = 2.5,
    this.fill = false,
    this.padding = const EdgeInsets.all(4),
    this.color = DColors.orange,
  });

  /// Color del aro. Naranja por defecto; sobre un botón naranja, uno claro para que se vea.
  final Color color;

  /// Sin guía no hay aro (ni animación).
  final bool active;
  final Widget child;
  final BoxShape shape;

  /// Radio de las esquinas con [BoxShape.rectangle].
  final double radius;
  final double strokeWidth;

  /// Relleno naranja translúcido dentro del aro (botones Atrás).
  final bool fill;
  final EdgeInsets padding;

  /// Duración de medio ciclo (crecer o encoger).
  static const half = Duration(milliseconds: 600);

  /// Cuánto se encoge el aro, en píxeles, desde su tamaño máximo.
  static const shrink = 3.0;

  @override
  State<GuideRing> createState() => GuideRingState();
}

class GuideRingState extends State<GuideRing> with SingleTickerProviderStateMixin {
  late final AnimationController _ctl = AnimationController(vsync: this, duration: GuideRing.half, value: 1);
  late final Animation<double> _curve = CurvedAnimation(parent: _ctl, curve: Curves.easeInOut);

  /// El aro está latiendo (para los tests).
  @visibleForTesting
  bool get pulsing => _ctl.isAnimating;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(GuideRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.active && !still) {
      if (!_ctl.isAnimating) _ctl.repeat(reverse: true);
    } else {
      _ctl
        ..stop()
        ..value = 1; // Fijo, a tamaño completo.
    }
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: widget.active
            ? _RingPainter(_curve, widget.shape, widget.radius, widget.strokeWidth, widget.fill, widget.color)
            : null,
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.t, this.shape, this.radius, this.strokeWidth, this.fill, this.color) : super(repaint: t);

  final Color color;

  final Animation<double> t;
  final BoxShape shape;
  final double radius;
  final double strokeWidth;
  final bool fill;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2 + GuideRing.shrink * (1 - t.value);
    final rect = (Offset.zero & size).deflate(inset);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true;
    final fillPaint = fill ? (Paint()..color = const Color(0x33F7931A)) : null;
    if (shape == BoxShape.circle) {
      final r = rect.shortestSide / 2;
      if (fillPaint != null) canvas.drawCircle(rect.center, r, fillPaint);
      canvas.drawCircle(rect.center, r, stroke);
    } else {
      final rr = RRect.fromRectAndRadius(rect, Radius.circular(radius));
      if (fillPaint != null) canvas.drawRRect(rr, fillPaint);
      canvas.drawRRect(rr, stroke);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.shape != shape || old.radius != radius || old.strokeWidth != strokeWidth || old.fill != fill;
}

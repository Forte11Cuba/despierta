import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'game_controller.dart';
import 'theme.dart';

/// Número que "gotea" al cambiar (efecto `melt`): el valor viejo cae y se desvanece.
class MeltText extends StatelessWidget {
  const MeltText(this.text, {super.key, required this.style, required this.melt});

  final String text;
  final TextStyle style;
  final bool melt;

  @override
  Widget build(BuildContext context) {
    final current = ValueKey(text);
    return AnimatedSwitcher(
      duration: melt ? const Duration(milliseconds: 450) : Duration.zero,
      layoutBuilder: (cur, prev) => Stack(alignment: Alignment.topLeft, children: [...prev, ?cur]),
      transitionBuilder: (child, anim) {
        if (child.key == current) return FadeTransition(opacity: anim, child: child);
        // Saliente: la animación va de 1 a 0; cae hacia abajo mientras se borra.
        return FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.9), end: Offset.zero).animate(anim),
            child: child,
          ),
        );
      },
      child: Text(text, key: current, style: style),
    );
  }
}

/// Matriz de saturación para `grayscale` (1 = color, 0 = gris).
ColorFilter saturation(double s) {
  const r = 0.2126, g = 0.7152, b = 0.0722;
  final i = 1 - s;
  return ColorFilter.matrix([
    r * i + s, g * i, b * i, 0, 0, //
    r * i, g * i + s, b * i, 0, 0, //
    r * i, g * i, b * i + s, 0, 0, //
    0, 0, 0, 1, 0,
  ]);
}

/// Intensidad del gris de las viñetas `grayscale` según `salto`.
double grayscaleSaturation(int salto) => (0.6 - 0.25 * salto).clamp(0.0, 1.0);

/// Destello naranja (`glitch`): una franja de la pantalla se desplaza un instante.
/// Un solo destello de 300 ms (menos de medio segundo y menos de 3 por segundo).
/// La franja crece con `salto`: en el 2.º salto tapa media pantalla.
class GlitchOverlay extends StatefulWidget {
  const GlitchOverlay({super.key, required this.controller});

  final GlitchController controller;

  @override
  State<GlitchOverlay> createState() => _GlitchOverlayState();
}

class _GlitchOverlayState extends State<GlitchOverlay> with SingleTickerProviderStateMixin {
  late final _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_fire);
  }

  void _fire() => _anim.forward(from: 0);

  @override
  void dispose() {
    widget.controller.removeListener(_fire);
    _anim.dispose();
    super.dispose();
  }

  static double bandFor(int salto) => const [0.2, 0.32, 0.5, 0.6][salto.clamp(0, 3)];

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _anim,
        builder: (context, _) {
          final t = _anim.value;
          if (!_anim.isAnimating || t >= 1) return const SizedBox.expand();
          // Sube rápido y se apaga: un solo destello.
          final a = t < 0.3 ? t / 0.3 : 1 - (t - 0.3) / 0.7;
          final band = bandFor(widget.controller.salto);
          return LayoutBuilder(
            builder: (context, c) {
              final h = c.maxHeight * band;
              final top = (c.maxHeight - h) / 2;
              return Stack(
                children: [
                  Positioned(
                    top: top,
                    height: h,
                    left: 18 * a,
                    right: -18 * a,
                    child: ColoredBox(color: DColors.orange.withValues(alpha: 0.35 * a)),
                  ),
                  Positioned(
                    top: top + h * 0.3,
                    height: 3,
                    left: 0,
                    right: 0,
                    child: ColoredBox(color: DColors.orange.withValues(alpha: 0.9 * a)),
                  ),
                  Positioned(
                    top: top + h * 0.8,
                    height: 2,
                    left: 0,
                    right: 0,
                    child: ColoredBox(color: Colors.white.withValues(alpha: 0.6 * a)),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// `effect: crack` (script.md §5): el teléfono se cae. La pantalla se inclina, se raja, parpadea y
/// se apaga en unos 1,5 s. Sin texto. Con animaciones reducidas, corte directo a negro. Mientras la
/// historia espera ([active]), la pantalla queda negra.
class CrackOverlay extends StatefulWidget {
  const CrackOverlay({super.key, required this.controller, required this.active});

  final ValueListenable<int> controller;
  final bool active;

  @override
  State<CrackOverlay> createState() => _CrackOverlayState();
}

class _CrackOverlayState extends State<CrackOverlay> with SingleTickerProviderStateMixin {
  late final _t = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_fire);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_fire);
    _t.dispose();
    super.dispose();
  }

  void _fire() {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _t.value = 1;
    } else {
      _t.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active && !_t.isAnimating) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _t,
        builder: (_, _) {
          final v = widget.active && !_t.isAnimating ? 1.0 : _t.value;
          // 0–0,3: se inclina · 0,3–0,6: se raja · 0,6–0,85: parpadea · 0,85–1: negro.
          final tilt = (v.clamp(0.0, 0.3) / 0.3) * 0.12;
          final cracks = v >= 0.3;
          final flicker = v > 0.6 && v < 0.85 && ((v * 40).floor().isEven);
          final dark = v >= 0.85 ? 1.0 : (flicker ? 0.7 : (v > 0.6 ? 0.35 : 0.0));
          return Transform.rotate(
            angle: tilt,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (cracks) CustomPaint(key: const ValueKey('crack'), painter: _CrackPainter()),
                ColoredBox(color: Color.fromRGBO(0, 0, 0, dark)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CrackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xCCFFFFFF)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    final c = Offset(size.width * 0.62, size.height * 0.38);
    const rays = [
      [Offset(0.1, 0.05), Offset(0.3, 0.1), Offset(0.45, 0.32)],
      [Offset(0.95, 0.2), Offset(0.8, 0.28)],
      [Offset(0.9, 0.85), Offset(0.75, 0.6)],
      [Offset(0.2, 0.9), Offset(0.4, 0.62), Offset(0.52, 0.5)],
      [Offset(0.05, 0.5), Offset(0.35, 0.45)],
    ];
    for (final ray in rays) {
      final path = Path()..moveTo(c.dx, c.dy);
      for (final o in ray.reversed) {
        path.lineTo(o.dx * size.width, o.dy * size.height);
      }
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(_CrackPainter old) => false;
}

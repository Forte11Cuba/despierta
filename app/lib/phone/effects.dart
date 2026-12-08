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

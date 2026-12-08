import 'dart:async';

import 'package:flutter/material.dart';

import 'theme.dart';
import 'ui_strings.dart';

/// Pistas (script.md §6.1): un globo de ayuda con el `hint` de la línea que espera.
///
/// - Sale tras [delay] sin progreso ([hintKey] no cambia), o antes con el botón "?".
/// - No tapa la pantalla ni bloquea los toques: solo el globo y el "?" reciben toques. Tocar el
///   globo lo cierra; si el jugador sigue parado, vuelve a salir tras otro [delay].
/// - No hace avanzar la historia.
/// - Sin pista ([hint] null), ni globo ni "?".
///
/// Color neutro (blanco y pizarra): el naranja es de las guías.
class HintLayer extends StatefulWidget {
  const HintLayer({super.key, required this.hint, required this.hintKey, required this.shown, this.atTop = false});

  final String? hint;

  /// Cambia cuando hay progreso (otra línea u otra pantalla de TuZona): reinicia el contador.
  final String hintKey;

  /// Se pone a true mientras el globo está a la vista (TuZona resalta su flecha con la pista de
  /// la tarjeta).
  final ValueNotifier<bool> shown;

  /// En las viñetas, arriba (abajo están las tarjetas de precio).
  final bool atTop;

  static const delay = Duration(seconds: 15);

  @override
  State<HintLayer> createState() => _HintLayerState();
}

class _HintLayerState extends State<HintLayer> {
  Timer? _timer;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void didUpdateWidget(HintLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hintKey != widget.hintKey || (oldWidget.hint == null) != (widget.hint == null)) {
      _open = false;
      _publish();
      _arm();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (widget.shown.value) {
      // Fuera de la fase de construcción: quien escucha puede reconstruirse.
      final shown = widget.shown;
      WidgetsBinding.instance.addPostFrameCallback((_) => shown.value = false);
    }
    super.dispose();
  }

  void _arm() {
    _timer?.cancel();
    _timer = widget.hint == null ? null : Timer(HintLayer.delay, () => _setOpen(true));
  }

  void _setOpen(bool v) {
    if (!mounted) return;
    setState(() => _open = v);
    _publish();
    if (!v) _arm();
  }

  /// Avisa fuera de la construcción (didUpdateWidget corre durante el build).
  void _publish() {
    final v = _open && widget.hint != null;
    if (widget.shown.value == v) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.shown.value = _open && widget.hint != null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hint = widget.hint;
    if (hint == null) return const SizedBox.shrink();
    const edge = 72.0; // Por encima de las barras de abajo de las apps.
    final top = widget.atTop ? 110.0 : null;
    final bottom = widget.atTop ? null : edge;
    return Stack(
      children: [
        if (_open)
          Positioned(
            left: 12,
            right: 56,
            top: top,
            bottom: bottom,
            child: Align(
              alignment: widget.atTop ? Alignment.topLeft : Alignment.bottomLeft,
              child: _Bubble(text: hint, onTap: () => _setOpen(false)),
            ),
          ),
        Positioned(
          right: 10,
          top: top,
          bottom: bottom,
          child: Align(
            alignment: widget.atTop ? Alignment.topRight : Alignment.bottomRight,
            child: _HelpButton(onTap: () => _setOpen(!_open)),
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('hint-bubble'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
        decoration: BoxDecoration(
          color: const Color(0xF7FFFFFF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFC9CED3)),
          boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 1, right: 8),
              child: Icon(Icons.lightbulb_outline, size: 20, color: DColors.fiatSlate),
            ),
            Flexible(
              child: Text(text, style: const TextStyle(fontSize: 15, color: DColors.fiatText, height: 1.3)),
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpButton extends StatelessWidget {
  const _HelpButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: UiStrings.hintButton,
      excludeSemantics: true,
      child: GestureDetector(
        key: const ValueKey('hint-button'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0x9930363C),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0x66FFFFFF)),
          ),
          child: const Text(
            '?',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

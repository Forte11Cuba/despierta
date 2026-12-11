import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'apps/barter_chat_view.dart' show SignAvatar;
import 'guide_ring.dart';
import 'theme.dart';
import 'ui_strings.dart';
import '../recording.dart' show kRecording;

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
  const HintLayer({
    super.key,
    required this.hint,
    required this.hintKey,
    required this.shown,
    this.atTop = false,
    this.delay = const Duration(seconds: 15),
    this.onClosed,
    this.autoOpen = true,
    this.showButton = true,
    this.toggle,
    this.pulse,
    this.sign,
  });

  /// `hint_sign` (script.md §6.1): la seña de quien da la pista, en el globo y en el "?".
  final String? sign;

  /// Se pone a true cuando, tras [delay] sin avanzar, el "?" late para ofrecer la pista. El globo
  /// ya no sale solo (pedido por la persona tras jugar el capítulo 3): solo al tocar el "?".
  final ValueNotifier<bool>? pulse;

  /// El "?" se dibuja aquí. Sin él, va en la barra de navegación del teléfono (para no tapar
  /// nada que se pueda tocar) y avisa por [toggle].
  final bool showButton;

  /// Cada cambio abre o cierra el globo (el "?" de la barra de navegación).
  final ValueListenable<int>? toggle;

  /// El globo sale solo tras [delay]. Sin él, solo con el "?" (pistas genéricas).
  final bool autoOpen;

  /// Espera hasta mostrar el globo (25–30 s en el trueque del teléfono, script.md §12.3.1).
  final Duration delay;

  /// Se cerró el globo (el trueque pasa a la pista siguiente).
  final VoidCallback? onClosed;

  final String? hint;

  /// Cambia cuando hay progreso (otra línea u otra pantalla de TuZona): reinicia el contador.
  final String hintKey;

  /// Se pone a true mientras el globo está a la vista (TuZona resalta su flecha con la pista de
  /// la tarjeta).
  final ValueNotifier<bool> shown;

  /// En las viñetas, arriba (abajo están las tarjetas de precio).
  final bool atTop;

  @override
  State<HintLayer> createState() => _HintLayerState();
}

class _HintLayerState extends State<HintLayer> {
  Timer? _timer;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    widget.toggle?.addListener(_toggled);
    _arm();
  }

  void _toggled() => _setOpen(!_open);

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
    widget.toggle?.removeListener(_toggled);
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
    _setPulse(false);
    _timer = widget.hint == null ? null : Timer(widget.delay, () => _setPulse(!_open));
  }

  void _setPulse(bool v) {
    final p = widget.pulse;
    if (p == null || p.value == v) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => p.value = v);
  }

  void _setOpen(bool v) {
    if (!mounted) return;
    final wasOpen = _open;
    setState(() => _open = v);
    if (v) _setPulse(false);
    _publish();
    if (!v) _arm();
    if (wasOpen && !v) widget.onClosed?.call();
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
    // En el teléfono (el "?" en la barra de navegación), el globo va arriba, donde casi nunca está
    // lo que hay que tocar; en las viñetas, arriba también.
    final atTop = widget.atTop || !widget.showButton;
    final top = atTop ? (widget.showButton ? 110.0 : 8.0) : null;
    final bottom = atTop ? null : edge;
    return Stack(
      children: [
        // Con el globo abierto, tocar fuera lo cierra (ese toque no hace nada más).
        if (_open)
          Positioned.fill(
            child: GestureDetector(
              key: const ValueKey('hint-outside'),
              behavior: HitTestBehavior.opaque,
              onTap: () => _setOpen(false),
            ),
          ),
        if (_open)
          Positioned(
            left: 12,
            right: 56,
            top: top,
            bottom: bottom,
            child: Align(
              alignment: atTop ? Alignment.topLeft : Alignment.bottomLeft,
              child: _Bubble(text: hint, sign: widget.sign, onTap: () => _setOpen(false)),
            ),
          ),
        if (widget.showButton)
          Positioned(
            right: 10,
            top: top,
            bottom: bottom,
            child: Align(
              alignment: widget.atTop ? Alignment.topRight : Alignment.bottomRight,
              child: ValueListenableBuilder<bool>(
                valueListenable: widget.pulse ?? ValueNotifier(false),
                builder: (_, p, _) => HelpButton(pulse: p, sign: widget.sign, onTap: () => _setOpen(!_open)),
              ),
            ),
          ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.onTap, this.sign});

  final String text;
  final String? sign;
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
            Padding(
              padding: const EdgeInsets.only(top: 1, right: 8),
              child: sign == null ? _bulb : SignAvatar(sign: sign, size: 28, fallback: _bulb),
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

const _bulb = Icon(Icons.lightbulb_outline, size: 20, color: DColors.fiatSlate);

/// El botón "?" de las pistas. Con [sign] (`hint_sign`), la seña de quien da la pista, con un "?"
/// pequeño encima.
class HelpButton extends StatelessWidget {
  const HelpButton({super.key, required this.onTap, this.pulse = false, this.sign});

  final VoidCallback onTap;
  final String? sign;

  /// El "?" late: hay una pista y el jugador lleva un rato sin avanzar.
  final bool pulse;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: UiStrings.hintButton,
      excludeSemantics: true,
      child: GuideRing(
        // En modo de grabación de pantalla, el "?" no late.
        active: pulse && !kRecording,
        padding: const EdgeInsets.all(2),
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
            child: sign == null
                ? _mark
                : Stack(
                    clipBehavior: Clip.none,
                    children: [
                      SignAvatar(sign: sign, size: 32, fallback: _mark),
                      const Positioned(
                        right: -4,
                        bottom: -4,
                        child: CircleAvatar(
                          radius: 8,
                          backgroundColor: Color(0xE630363C),
                          child: Text(
                            '?',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

const _mark = Text(
  '?',
  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
);

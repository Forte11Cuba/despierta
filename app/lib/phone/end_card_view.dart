// Tarjeta final fuera de la historia (`kind: end_card`, capítulo 9, specs/09-the-lighthouse.md §9.6).
//
// Único lugar del capítulo donde se nombra el juego. Si [showCreditsRoll] es true, muestra
// primero un rollo de créditos estilo película (con botón Saltar) y luego la tarjeta final
// con botones hacia "Apps de verdad" y "Volver al menú".

import 'package:flutter/material.dart';

import '../engine/model.dart';
import 'theme.dart';
import 'ui_strings.dart';

class EndCardView extends StatefulWidget {
  const EndCardView({
    super.key,
    required this.scene,
    required this.onButton,
    this.showCreditsRoll = false,
  });

  final Scene scene;
  final void Function(String buttonId) onButton;
  final bool showCreditsRoll;

  @override
  State<EndCardView> createState() => _EndCardViewState();
}

class _EndCardViewState extends State<EndCardView> with SingleTickerProviderStateMixin {
  late bool _rolling = widget.showCreditsRoll;
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 26),
  );
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    if (_rolling) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _startRoll());
    }
  }

  void _startRoll() {
    if (!mounted || !_rolling) return;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      setState(() => _rolling = false);
      return;
    }
    _anim.addListener(_tickScroll);
    _anim.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        Future<void>.delayed(const Duration(seconds: 2), () {
          if (mounted && _rolling) setState(() => _rolling = false);
        });
      }
    });
    _anim.forward();
  }

  void _tickScroll() {
    if (!_scroll.hasClients) return;
    final max = _scroll.position.maxScrollExtent;
    if (max > 0) _scroll.jumpTo(max * _anim.value);
  }

  void _skipRoll() {
    _anim.stop();
    setState(() => _rolling = false);
  }

  @override
  void dispose() {
    _anim.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = widget.scene;
    return Material(
      key: ValueKey('end-card-${scene.id}'),
      color: DColors.ink,
      child: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: _rolling ? _buildCreditsRoll() : _buildFinalCard(scene),
        ),
      ),
    );
  }

  Widget _buildCreditsRoll() {
    return LayoutBuilder(
      key: const ValueKey('end-card-credits-roll'),
      builder: (context, box) {
        final padH = box.maxHeight * 0.85;
        return Stack(
          children: [
            SingleChildScrollView(
              controller: _scroll,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: padH),
                  const Text(
                    'DESPIERTA',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: DColors.orange,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Un juego del curso Bitcoin Fácil · Cuba Bitcoin',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFFB8B4AC), fontSize: 13.5),
                  ),
                  const SizedBox(height: 44),
                  _creditSection('EL BARRIO', const [
                    'Faro',
                    'Mayra · Rolando · Pedrito',
                    'Tomás · Mercy · Dayana',
                    'Yunior · Yosvany',
                    'Tía Marta · Tía Carmen · La abuela',
                  ]),
                  const SizedBox(height: 36),
                  _creditSection('LOS CAPÍTULOS', const [
                    'Prólogo',
                    '1. El dinero que se derrite',
                    '2. El cuaderno de todos',
                    '3. Las doce palabras',
                    '4. El rayo',
                    '5. El apagón',
                    '6. Timbiriche',
                    '7. El anzuelo',
                    '8. Fortaleza',
                    '9. Faro',
                  ]),
                  const SizedBox(height: 36),
                  _creditSection('CONSTRUIDO SOBRE SOFTWARE LIBRE', const [
                    'Bitcoin · Lightning Network · Cashu',
                    'Nostr · Mostro',
                  ]),
                  const SizedBox(height: 56),
                  const Divider(color: Color(0xFF2D3137), indent: 48, endIndent: 48),
                  const SizedBox(height: 36),
                  const Text(
                    'Para quienes piensan y hablan sin miedo,\ny esperan volver a casa.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFF2ECE1),
                      fontSize: 16.5,
                      fontStyle: FontStyle.italic,
                      height: 1.55,
                    ),
                  ),
                  SizedBox(height: box.maxHeight * 0.42),
                ],
              ),
            ),
            // Degradado superior e inferior tipo cine.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 56,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [DColors.ink, DColors.ink.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 72,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [DColors.ink, DColors.ink.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 16,
              bottom: 14,
              child: TextButton(
                key: const ValueKey('end-card-skip-credits'),
                onPressed: _skipRoll,
                child: const Text(
                  UiStrings.skip,
                  style: TextStyle(color: Color(0xFF9EA3A8), fontSize: 13.5),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _creditSection(String heading, List<String> lines) {
    return Column(
      children: [
        Text(
          heading,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF8B9096),
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 10),
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              line,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFE6E2DA), fontSize: 14.5, height: 1.35),
            ),
          ),
      ],
    );
  }

  Widget _buildFinalCard(Scene scene) {
    return Padding(
      key: const ValueKey('end-card-final'),
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          if (scene.title != null)
            Text(
              scene.title!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          const SizedBox(height: 20),
          for (final p in scene.body)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                p,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFD6D2CA), fontSize: 15, height: 1.45),
              ),
            ),
          const Spacer(),
          for (var i = 0; i < scene.buttons.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: i == 0
                  ? FilledButton(
                      key: ValueKey('end-card-btn-${scene.buttons[i].id}'),
                      style: FilledButton.styleFrom(
                        backgroundColor: DColors.orange,
                        foregroundColor: Colors.black,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () => widget.onButton(scene.buttons[i].id),
                      child: Text(
                        scene.buttons[i].label,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    )
                  : OutlinedButton(
                      key: ValueKey('end-card-btn-${scene.buttons[i].id}'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF5A6068)),
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () => widget.onButton(scene.buttons[i].id),
                      child: Text(scene.buttons[i].label, style: const TextStyle(fontSize: 16)),
                    ),
            ),
          if (scene.credits != null) ...[
            const SizedBox(height: 12),
            Text(
              scene.credits!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF8B9096), fontSize: 12.5),
            ),
          ],
        ],
      ),
    );
  }
}

// Tarjeta final fuera de la historia (`kind: end_card`, capítulo 9, specs/09-the-lighthouse.md §9.6).
//
// Único lugar del capítulo donde se nombra el juego. Ofrece botones hacia "Apps de verdad" y
// "Volver al menú", más la línea de créditos.

import 'package:flutter/material.dart';

import '../engine/model.dart';
import 'theme.dart';

class EndCardView extends StatelessWidget {
  const EndCardView({
    super.key,
    required this.scene,
    required this.onButton,
  });

  final Scene scene;
  final void Function(String buttonId) onButton;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: ValueKey('end-card-${scene.id}'),
      color: DColors.ink,
      child: SafeArea(
        child: Padding(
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
                          onPressed: () => onButton(scene.buttons[i].id),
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
                          onPressed: () => onButton(scene.buttons[i].id),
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
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../engine/story_engine.dart';
import '../theme.dart';
import '../ui_strings.dart';

/// Pantalla de bloqueo (script.md §2 y §2.4): solo la hora y la batería en grande, de `clock` y
/// `battery`, y las notificaciones (el banner, encima). **No narra:** no muestra textos del guion.
class LockscreenApp extends StatelessWidget {
  const LockscreenApp({super.key, required this.engine});

  final StoryEngine engine;

  @override
  Widget build(BuildContext context) {
    const fg = Color(0xE6FFFFFF);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2B3138), Color(0xFF14171A)],
        ),
      ),
      child: Align(
        alignment: const Alignment(0, -0.35),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, color: Color(0x88FFFFFF), size: 22),
            const SizedBox(height: 12),
            Text(
              engine.clock,
              key: const ValueKey('lock-clock'),
              style: const TextStyle(color: fg, fontSize: 76, fontWeight: FontWeight.w200, height: 1.1),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(batteryIcon(engine.battery), color: const Color(0xB3FFFFFF), size: 20),
                const SizedBox(width: 4),
                Text(
                  UiStrings.battery(engine.battery),
                  key: const ValueKey('lock-battery'),
                  style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 17),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

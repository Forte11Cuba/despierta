import 'package:flutter/material.dart';

import '../../engine/story_engine.dart';
import '../app_icons.dart';
import '../guide_ring.dart';
import '../ui_strings.dart';

/// Pantalla de inicio, como en Android: los iconos de las apps instaladas en cuadrícula.
/// Sin contadores ni globos. El icono que espera el guion se marca con un aro naranja
/// (en el canon, el naranja es lo que guía).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.engine});

  final StoryEngine engine;

  @override
  Widget build(BuildContext context) {
    final awaited = engine.awaitedApp;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2B3138), Color(0xFF14171A)],
        ),
      ),
      child: GridView.count(
        crossAxisCount: 4,
        padding: const EdgeInsets.fromLTRB(12, 28, 12, 12),
        mainAxisSpacing: 18,
        childAspectRatio: 0.78,
        children: [
          for (final app in engine.installedApps)
            _HomeIcon(app: app, highlighted: awaited == app, onTap: () => engine.openApp(app)),
        ],
      ),
    );
  }
}

class _HomeIcon extends StatelessWidget {
  const _HomeIcon({required this.app, required this.highlighted, required this.onTap});

  final String app;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = UiStrings.appNames[app] ?? '';
    return Semantics(
      button: true,
      label: name,
      excludeSemantics: true,
      child: InkResponse(
        key: ValueKey('home-$app'),
        onTap: onTap,
        radius: 36,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GuideRing(active: highlighted, padding: const EdgeInsets.all(5), child: AppIcon(app, size: 52)),
            const SizedBox(height: 6),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

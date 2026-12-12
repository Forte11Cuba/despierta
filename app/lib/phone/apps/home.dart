import 'package:flutter/material.dart';

import '../../engine/model.dart';
import '../../engine/story_engine.dart';
import '../app_icons.dart';
import '../guide_ring.dart';
import '../phone_navigator.dart';
import '../ui_strings.dart';

/// Pantalla de inicio, como en Android: los iconos de las apps instaladas en cuadrícula.
/// Sin contadores ni globos. El icono que espera el guion se marca con un aro naranja
/// (en el canon, el naranja es lo que guía).
const _pinnedFirst = ['apklisto', 'browser'];
const _preinstalledAlpha = ['settings', 'messages', 'notes', 'susurro', 'teveotodus', 'tuzona'];

/// Orden de los iconos en la pantalla de inicio:
/// 1. Apklisto y Balsa.
/// 2. Resto de apps preinstaladas en orden alfabético (Ajustes, Mensajes, Mis notas, Susurro, TeVeoTodus, TuZona).
/// 3. Apps instaladas durante la historia al final, en el orden en que se instalan.
List<String> homeApps(List<String> installed) {
  final set = installed.toSet();
  final out = <String>[
    for (final a in _pinnedFirst)
      if (set.contains(a)) a,
    for (final a in _preinstalledAlpha)
      if (set.contains(a)) a,
  ];
  final placed = out.toSet();
  for (final a in installed) {
    if (!placed.contains(a)) out.add(a);
  }
  return out;
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.engine});

  final StoryEngine engine;

  @override
  Widget build(BuildContext context) {
    final awaited = engine.awaitedApp;
    // El teléfono viejo (`new_phone.look: old`, script.md §2.6): otro fondo, más gris.
    final old = engine.state.phoneLook == 'old';
    return DecoratedBox(
      key: ValueKey('home-look-${old ? 'old' : 'new'}'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: old ? const [Color(0xFF55585A), Color(0xFF2E3032)] : const [Color(0xFF2B3138), Color(0xFF14171A)],
        ),
      ),
      child: GridView.count(
        crossAxisCount: 4,
        padding: const EdgeInsets.fromLTRB(12, 28, 12, 12),
        mainAxisSpacing: 18,
        childAspectRatio: 0.78,
        children: [
          for (final app in homeApps(engine.installedApps))
            _HomeIcon(
              app: app,
              name: appLabel(engine, app),
              icon: engine.appIcon(app),
              highlighted:
                  awaited == app ||
                  (engine.awaits(AwaitKind.uninstall) && engine.pendingAwait!.value == app) ||
                  (app == 'naranjita' && engine.holdInvoiceCopied),
              onTap: () => engine.openApp(app),
              onLongPress: (pos) => _menu(context, pos, app),
            ),
        ],
      ),
    );
  }

  /// Menú al mantener pulsado un icono, como en Android: solo **Desinstalar**, que solo está
  /// activo en las copias (script.md §2.1). Mantener pulsado nunca abre la app.
  Future<void> _menu(BuildContext context, Offset pos, String app) async {
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(pos.dx, pos.dy, pos.dx, pos.dy),
      items: [
        PopupMenuItem(
          key: const ValueKey('home-menu-uninstall'),
          value: 'uninstall',
          enabled: engine.canUninstall(app),
          child: const Text(UiStrings.uninstall),
        ),
      ],
    );
    if (choice == 'uninstall' && context.mounted) {
      await confirmUninstall(context, engine, app);
    }
  }
}

/// Confirmación de **Desinstalar** (inicio y ficha de Apklisto, script.md §2.1).
Future<void> confirmUninstall(BuildContext context, StoryEngine engine, String app) async {
  final ok = await showPhoneDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      scrollable: true,
      content: Text(UiStrings.uninstallQuestion(appLabel(engine, app))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text(UiStrings.cancel)),
        TextButton(
          key: const ValueKey('uninstall-confirm'),
          onPressed: () => Navigator.pop(context, true),
          child: const Text(UiStrings.uninstall),
        ),
      ],
    ),
  );
  if (ok == true) engine.uninstall(app);
}

class _HomeIcon extends StatelessWidget {
  const _HomeIcon({
    required this.app,
    required this.name,
    required this.icon,
    required this.highlighted,
    required this.onTap,
    this.onLongPress,
  });

  final String app;
  final String name;
  final String icon;
  final bool highlighted;
  final VoidCallback onTap;
  final void Function(Offset globalPosition)? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: name,
      excludeSemantics: true,
      child: GestureDetector(
        onLongPressStart: onLongPress == null ? null : (d) => onLongPress!(d.globalPosition),
        child: InkResponse(
          key: ValueKey('home-$app'),
          onTap: onTap,
          radius: 36,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GuideRing(active: highlighted, padding: const EdgeInsets.all(5), child: AppIcon(icon, size: 52)),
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
      ),
    );
  }
}

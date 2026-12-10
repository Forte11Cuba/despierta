// "Apps de verdad" (specs/menu.md §3.8): la única pantalla de la app que nombra las apps reales.
// Fuera del teléfono. Arriba, un índice con el icono y el nombre de cada app del juego para saltar
// a ella. Los enlaces van enteros y, al tocarlos, se abren en el navegador del sistema (decidido
// por la persona el 10 dic 2026).

import 'package:flutter/material.dart';

import '../phone/app_icons.dart';
import '../phone/game_controller.dart';
import '../phone/ui_strings.dart';
import 'menu_screen.dart' show MenuColors, MenuPage;
import 'real_apps.dart';

/// Icono del juego de una app de `apps.yaml` (`naranjita_max` → `assets/icons/naranjita-max.webp`).
Widget gameAppIcon(String id, {double size = 36}) => AppIcon(id.replaceAll('_', '-'), size: size);

class RealAppsPage extends StatefulWidget {
  const RealAppsPage({super.key, required this.c});

  final GameController c;

  @override
  State<RealAppsPage> createState() => _RealAppsPageState();
}

class _RealAppsPageState extends State<RealAppsPage> {
  final _keys = <String, GlobalKey>{};

  void _jump(String id) {
    final ctx = _keys[id]?.currentContext;
    if (ctx != null) Scrollable.ensureVisible(ctx, alignment: 0.02);
  }

  Future<void> _open(String url) async {
    final ok = await widget.c.links.open(url);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(UiStrings.realLinkFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.c.realApps;
    final apps = widget.c.menuRealApps;
    for (final a in apps) {
      _keys.putIfAbsent(a.id, GlobalKey.new);
    }
    const body = TextStyle(color: MenuColors.light, fontSize: 15, height: 1.4);
    return MenuPage(
      title: UiStrings.menuRealApps,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // El índice: una fila que se desplaza, con el icono y el nombre de cada app.
          SizedBox(
            height: 48,
            // Pocas apps: una fila entera (no perezosa).
            child: SingleChildScrollView(
              key: const ValueKey('real-apps-index'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final a in apps)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        key: ValueKey('real-index-${a.id}'),
                        avatar: gameAppIcon(a.id, size: 22),
                        label: Text(a.name),
                        onPressed: () => _jump(a.id),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            // Pocas apps: una columna entera (no perezosa), para poder saltar a cualquiera.
            child: SingleChildScrollView(
              key: const ValueKey('real-apps'),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (data != null) ...[
                    Text(data.intro, style: body),
                    const SizedBox(height: 12),
                    for (final t in data.tips)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('•  ', style: body),
                            Expanded(child: Text(t, style: body)),
                          ],
                        ),
                      ),
                    const SizedBox(height: 10),
                  ],
                  for (final a in apps) _AppCard(a, key: _keys[a.id], onOpen: _open),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppCard extends StatelessWidget {
  const _AppCard(this.a, {super.key, required this.onOpen});

  final RealApp a;
  final void Function(String url) onOpen;

  @override
  Widget build(BuildContext context) {
    const body = TextStyle(color: MenuColors.light, fontSize: 15, height: 1.4);
    const small = TextStyle(color: MenuColors.muted, fontSize: 14, height: 1.35);
    final from = a.parodies != null
        ? UiStrings.realParodies(a.parodies!)
        : a.inspiredBy != null
        ? UiStrings.realInspiredBy(a.inspiredBy!)
        : null;
    return Container(
      key: ValueKey('real-app-${a.id}'),
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: MenuColors.card, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              gameAppIcon(a.id, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.name,
                      style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700),
                    ),
                    if (from != null) Text(from, style: small),
                  ],
                ),
              ),
            ],
          ),
          if (a.does.isNotEmpty) ...[const SizedBox(height: 8), Text(a.does, style: body)],
          if (a.honest != null) ...[const SizedBox(height: 8), Text(a.honest!, style: body)],
          if (a.note != null) ...[const SizedBox(height: 8), Text(a.note!, style: body)],
          for (final r in a.realLife) _Equivalent(r, onOpen: onOpen),
        ],
      ),
    );
  }
}

/// Avatar con la inicial de una app real (sus logos, si se ponen, se deciden aparte: marcas y
/// licencias).
class InitialAvatar extends StatelessWidget {
  const InitialAvatar(this.name, {super.key, this.size = 32});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: const BoxDecoration(color: Color(0xFF3D444C), shape: BoxShape.circle),
    child: Text(
      name.isEmpty ? '' : name.characters.first.toUpperCase(),
      style: TextStyle(color: Colors.white, fontSize: size * 0.48, fontWeight: FontWeight.w700),
    ),
  );
}

class _Equivalent extends StatelessWidget {
  const _Equivalent(this.r, {required this.onOpen});

  final RealEquivalent r;
  final void Function(String url) onOpen;

  @override
  Widget build(BuildContext context) {
    const body = TextStyle(color: MenuColors.light, fontSize: 15, height: 1.4);
    final tags = [?UiStrings.realCustody[r.custody], for (final l in r.layers) UiStrings.realLayers[l] ?? l];
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: MenuColors.inner, borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InitialAvatar(r.name),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  r.name,
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in tags)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF59616A)),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(t, style: const TextStyle(color: MenuColors.muted, fontSize: 13)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 6),
          Text(r.what, style: body),
          if (r.note != null) ...[const SizedBox(height: 6), Text(r.note!, style: body)],
          for (final l in r.links) ...[
            const SizedBox(height: 8),
            Text(l.where, style: const TextStyle(color: MenuColors.muted, fontSize: 13)),
            // Entero, sin cortar: el juego enseña a mirar la dirección entera antes de entrar.
            InkWell(
              key: ValueKey('real-link-${l.url}'),
              onTap: () => onOpen(l.url),
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        l.url,
                        softWrap: true,
                        style: const TextStyle(
                          color: Color(0xFFB9D4F0),
                          fontSize: 14,
                          fontFamily: 'monospace',
                          decoration: TextDecoration.underline,
                          decorationColor: Color(0xFFB9D4F0),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.open_in_new, size: 18, color: Color(0xFFB9D4F0)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

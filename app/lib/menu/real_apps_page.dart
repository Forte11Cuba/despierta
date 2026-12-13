// "Apps de verdad" (specs/menu.md §3.8): la única pantalla de la app que nombra las apps reales.
// Fuera del teléfono. Espejo visual de Palabras en modo oscuro: índice limpio en bloques → ficha
// de detalle (consejos o una app), manteniendo el scroll al volver. Los enlaces van enteros y, al
// tocarlos, se abren en el navegador del sistema (decidido por la persona el 10 dic 2026).

import 'package:flutter/material.dart';

import '../phone/app_icons.dart';
import '../phone/game_controller.dart';
import '../phone/theme.dart';
import '../phone/ui_strings.dart';
import 'menu_screen.dart' show MenuColors, menuTheme;
import 'real_apps.dart';

const _divider = Color(0xFF30363B);
const _bitcoinIds = {'naranjita', 'naranjita_max', 'maranon', 'mostron', 'cajita'};

/// Icono del juego de una app de `apps.yaml` (`naranjita_max` → `assets/icons/naranjita-max.webp`).
/// Para `cajita` (hardware wallet, sin icono de app) usa la ilustración del kit.
Widget gameAppIcon(String id, {double size = 36}) {
  if (id == 'cajita') {
    return Builder(
      builder: (context) {
        final px = (size * MediaQuery.devicePixelRatioOf(context)).round();
        return SizedBox.square(
          dimension: size,
          child: Image.asset(
            'assets/images/kit/cajita-frente.webp',
            width: size,
            height: size,
            fit: BoxFit.contain,
            cacheWidth: px,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => AppIcon('cajita', size: size),
          ),
        );
      },
    );
  }
  return AppIcon(id.replaceAll('_', '-'), size: size);
}

class RealAppsPage extends StatefulWidget {
  const RealAppsPage({super.key, required this.c});

  final GameController c;

  @override
  State<RealAppsPage> createState() => _RealAppsPageState();
}

class _RealAppsPageState extends State<RealAppsPage> {
  bool _tipsOpen = false;
  String? _openAppId;

  void _openTips() => setState(() {
    _tipsOpen = true;
    _openAppId = null;
  });

  void _openApp(String id) => setState(() {
    _tipsOpen = false;
    _openAppId = id;
  });

  void _closeDetail() => setState(() {
    _tipsOpen = false;
    _openAppId = null;
  });

  Future<void> _openLink(String url) async {
    final ok = await widget.c.links.open(url);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(UiStrings.realLinkFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.c.realApps;
    final apps = widget.c.menuRealApps;
    final openApp = _openAppId == null ? null : apps.where((a) => a.id == _openAppId).firstOrNull;
    final tipsOpen = _tipsOpen && data != null;
    final detailOpen = tipsOpen || openApp != null;

    return PopScope(
      canPop: !detailOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeDetail();
      },
      child: Theme(
        data: menuTheme,
        child: Scaffold(
          backgroundColor: DColors.ink,
          body: SafeArea(
            child: Stack(
              children: [
                // El índice sigue vivo debajo de la ficha: al volver, mismo scroll.
                Offstage(
                  offstage: detailOpen,
                  child: TickerMode(enabled: !detailOpen, child: _index(context, data, apps)),
                ),
                if (tipsOpen) _TipsDetail(data: data, onBack: _closeDetail),
                if (!tipsOpen && openApp != null) _AppDetail(a: openApp, onBack: _closeDetail, onOpen: _openLink),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _index(BuildContext context, RealApps? data, List<RealApp> apps) {
    final bitcoinApps = [
      for (final a in apps)
        if (_bitcoinIds.contains(a.id)) a,
    ];
    final otherApps = [
      for (final a in apps)
        if (!_bitcoinIds.contains(a.id)) a,
    ];
    final hasTips = data != null && (data.intro.isNotEmpty || data.tips.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 4),
          child: Row(
            children: [
              IconButton(
                key: const ValueKey('menu-back'),
                tooltip: UiStrings.back,
                icon: const Icon(Icons.arrow_back, color: MenuColors.light),
                onPressed: () => Navigator.pop(context),
              ),
              const Expanded(
                child: Text(
                  UiStrings.menuRealApps,
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                key: const PageStorageKey('real-apps-list'),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(4, 4, 4, 14),
                    child: Text(
                      UiStrings.realAppsDisclaimer,
                      style: TextStyle(color: MenuColors.muted, fontSize: 14, height: 1.4),
                    ),
                  ),
                  if (hasTips) _TipsRow(count: data.tips.length, onTap: _openTips),
                  if (bitcoinApps.isNotEmpty) ...[
                    const _GroupHeader(UiStrings.realAppsGroupBitcoin),
                    for (var i = 0; i < bitcoinApps.length; i++)
                      _AppRow(
                        bitcoinApps[i],
                        first: i == 0,
                        last: i == bitcoinApps.length - 1,
                        onTap: () => _openApp(bitcoinApps[i].id),
                      ),
                    if (otherApps.isNotEmpty) ...[
                      const _GroupHeader(UiStrings.realAppsGroupOther),
                      for (var i = 0; i < otherApps.length; i++)
                        _AppRow(
                          otherApps[i],
                          first: i == 0,
                          last: i == otherApps.length - 1,
                          onTap: () => _openApp(otherApps[i].id),
                        ),
                    ],
                  ] else if (apps.isNotEmpty) ...[
                    if (hasTips) const SizedBox(height: 14),
                    for (var i = 0; i < apps.length; i++)
                      _AppRow(apps[i], first: i == 0, last: i == apps.length - 1, onTap: () => _openApp(apps[i].id)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 18, 4, 6),
    child: Text(
      title,
      style: const TextStyle(color: MenuColors.muted, fontSize: 15, fontWeight: FontWeight.w700),
    ),
  );
}

class _TipsRow extends StatelessWidget {
  const _TipsRow({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    key: const ValueKey('real-apps-tips-row'),
    color: MenuColors.card,
    borderRadius: BorderRadius.circular(12),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: MenuColors.inner, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.shield_outlined, color: MenuColors.muted, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    UiStrings.realAppsTipsTitle,
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    UiStrings.realAppsTipsSub(count),
                    style: const TextStyle(color: MenuColors.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: MenuColors.muted),
          ],
        ),
      ),
    ),
  );
}

class _AppRow extends StatelessWidget {
  const _AppRow(this.a, {required this.first, required this.last, required this.onTap});

  final RealApp a;
  final bool first;
  final bool last;
  final VoidCallback onTap;

  static const _radius = Radius.circular(12);

  @override
  Widget build(BuildContext context) {
    return Material(
      key: ValueKey('real-app-${a.id}'),
      color: MenuColors.card,
      borderRadius: BorderRadius.vertical(top: first ? _radius : Radius.zero, bottom: last ? _radius : Radius.zero),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 58),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  gameAppIcon(a.id, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      a.name,
                      style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: MenuColors.muted),
                ],
              ),
            ),
            if (!first)
              const PositionedDirectional(
                top: 0,
                start: 64,
                end: 0,
                child: ColoredBox(color: _divider, child: SizedBox(height: 0.5)),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  const _DetailHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 8, 16, 4),
    child: Row(
      children: [
        IconButton(
          key: const ValueKey('real-apps-detail-back'),
          tooltip: UiStrings.back,
          icon: const Icon(Icons.arrow_back, color: MenuColors.light),
          onPressed: onBack,
        ),
        const Expanded(
          child: Text(
            UiStrings.menuRealApps,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: MenuColors.muted, fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _TipsDetail extends StatelessWidget {
  const _TipsDetail({required this.data, required this.onBack});

  final RealApps data;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    const introStyle = TextStyle(color: MenuColors.light, fontSize: 16, height: 1.45);
    const tipStyle = TextStyle(color: MenuColors.light, fontSize: 15, height: 1.45);
    return Column(
      key: const ValueKey('real-apps-tips-detail'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DetailHeader(onBack: onBack),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  const Text(
                    UiStrings.realAppsTipsTitle,
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
                  ),
                  if (data.intro.isNotEmpty) ...[const SizedBox(height: 12), Text(data.intro, style: introStyle)],
                  if (data.intro.isNotEmpty && data.tips.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const ColoredBox(color: _divider, child: SizedBox(height: 0.5)),
                    const SizedBox(height: 16),
                  ] else if (data.tips.isNotEmpty)
                    const SizedBox(height: 16),
                  for (final t in data.tips)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('•  ', style: tipStyle),
                          Expanded(child: Text(t, style: tipStyle)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AppDetail extends StatelessWidget {
  const _AppDetail({required this.a, required this.onBack, required this.onOpen});

  final RealApp a;
  final VoidCallback onBack;
  final void Function(String url) onOpen;

  @override
  Widget build(BuildContext context) {
    const body = TextStyle(color: MenuColors.light, fontSize: 16, height: 1.4);
    const small = TextStyle(color: MenuColors.muted, fontSize: 14, height: 1.35);
    const label = TextStyle(color: MenuColors.muted, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.3);
    final from = a.parodies != null
        ? UiStrings.realParodies(a.parodies!)
        : a.inspiredBy != null
        ? UiStrings.realInspiredBy(a.inspiredBy!)
        : null;

    return Column(
      key: ValueKey('real-app-detail-${a.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DetailHeader(onBack: onBack),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  Center(child: gameAppIcon(a.id, size: 88)),
                  const SizedBox(height: 16),
                  Text(
                    a.name,
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700),
                  ),
                  if (from != null) ...[const SizedBox(height: 4), Text(from, style: small)],
                  if (a.does.isNotEmpty) ...[const SizedBox(height: 12), Text(a.does, style: body)],
                  if (a.honest != null) ...[const SizedBox(height: 10), Text(a.honest!, style: body)],
                  if (a.note != null) ...[const SizedBox(height: 10), Text(a.note!, style: body)],
                  if (a.realLife.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const ColoredBox(color: _divider, child: SizedBox(height: 0.5)),
                    const SizedBox(height: 20),
                    const Text(UiStrings.realAppsInRealLife, style: label),
                    const SizedBox(height: 4),
                    for (final r in a.realLife) _Equivalent(r, onOpen: onOpen),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: MenuColors.card, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InitialAvatar(r.name, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  r.name,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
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
          const SizedBox(height: 8),
          Text(r.what, style: body),
          if (r.note != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: Color(0xFF454C54), width: 2)),
              ),
              child: Text(r.note!, style: const TextStyle(color: MenuColors.light, fontSize: 14, height: 1.4)),
            ),
          ],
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

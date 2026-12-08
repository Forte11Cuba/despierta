import 'package:flutter/material.dart';

import '../../engine/model.dart';
import '../../engine/story_engine.dart';
import '../app_icons.dart';
import '../ui_strings.dart';
import 'home.dart' show confirmUninstall;

const _green = Color(0xFF5E8C1A);
const _text = Color(0xFF22262A);
const _muted = Color(0xFF6B7178);

/// Una entrada de la tienda: una app de `phone.store` o una de sus copias (script.md §2.1).
class StoreEntry {
  const StoreEntry({
    required this.app,
    required this.name,
    required this.icon,
    required this.text,
    this.publisher,
    this.version,
    this.copy = false,
  });

  final String app;
  final String name;
  final String icon;
  final String text;
  final String? publisher;
  final String? version;

  /// Copia: sale arriba, como un anuncio (decisión de la persona, 8 dic 2026).
  final bool copy;
}

/// Lo que ofrece Apklisto ahora, en el orden de la búsqueda: las copias arriba, como anuncios, y
/// la app buena debajo.
List<StoreEntry> storeEntries(StoryEngine e) => [
  for (final i in e.storeItems) ...[
    for (final c in i.copies)
      if (e.copyOffered(i, c))
        StoreEntry(
          app: c.id,
          name: c.name,
          icon: c.icon ?? c.id,
          text: c.text,
          publisher: c.publisher,
          version: c.version,
          copy: true,
        ),
    StoreEntry(
      app: i.app,
      name: UiStrings.appNames[i.app] ?? '',
      icon: i.app,
      text: i.text,
      publisher: i.publisher,
      version: i.version,
    ),
  ],
];

/// Apklisto, la tienda del teléfono (script.md §2.2). El jugador toca el buscador y escribe;
/// la tienda sugiere nombres de `phone.store`. La ficha muestra icono, nombre, desarrollador,
/// versión, descripción e **Instalar** ("Descargando…", "Instalando…"), y después **Abrir**.
class ApklistoApp extends StatefulWidget {
  const ApklistoApp({super.key, required this.engine});

  final StoryEngine engine;

  @override
  State<ApklistoApp> createState() => _ApklistoAppState();
}

class _ApklistoAppState extends State<ApklistoApp> {
  late final _ctl = TextEditingController(text: widget.engine.apklistoQuery);
  final _focus = FocusNode();

  /// Ficha abierta. Se guarda en el motor para que siga ahí al salir y volver.
  String? get _selected => widget.engine.apklistoSelected;
  set _selected(String? v) => widget.engine.apklistoSelected = v;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    _ctl.addListener(() => widget.engine.apklistoQuery = _ctl.text);
  }

  @override
  void dispose() {
    _ctl.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<StoreEntry> get _suggestions {
    final q = _ctl.text.trim().toLowerCase();
    return [
      for (final i in storeEntries(widget.engine))
        if (i.name.toLowerCase().contains(q)) i,
    ];
  }

  void _pick(StoreEntry i) {
    _focus.unfocus();
    setState(() => _selected = i.app);
  }

  @override
  Widget build(BuildContext context) {
    final entries = storeEntries(widget.engine);
    final selected = entries.where((i) => i.app == _selected).firstOrNull;
    final searching = selected == null;
    final showSuggestions = searching && (_focus.hasFocus || _ctl.text.isNotEmpty);
    return Material(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: const Color(0xFFF2F6EC),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                const AppIcon('apklisto', size: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const ValueKey('apklisto-search'),
                    controller: _ctl,
                    focusNode: _focus,
                    autocorrect: false,
                    onTap: () => setState(() => _selected = null),
                    onChanged: (_) => setState(() => _selected = null),
                    onSubmitted: (_) {
                      final s = _suggestions;
                      if (s.length == 1) _pick(s.single);
                    },
                    style: const TextStyle(fontSize: 16, color: _text),
                    decoration: InputDecoration(
                      isDense: true,
                      prefixIcon: const Icon(Icons.search, color: _muted),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (showSuggestions)
            // Las sugerencias cuentan como parte del buscador: en Linux (y con ratón) tocar fuera
            // de un campo le quita el foco al bajar el dedo, y sin foco ni texto la lista
            // desaparecía antes de que llegara el toque.
            Expanded(
              child: TextFieldTapRegion(
                child: ListView(
                  children: [
                    for (final i in _suggestions)
                      ListTile(
                        key: ValueKey('apklisto-suggest-${i.app}'),
                        leading: AppIcon(i.icon, size: 40),
                        title: Row(
                          children: [
                            Flexible(
                              child: Text(i.name, style: const TextStyle(color: _text)),
                            ),
                            if (i.copy) ...[const SizedBox(width: 8), const _AdTag()],
                          ],
                        ),
                        subtitle: i.publisher == null
                            ? null
                            : Text(i.publisher!, style: const TextStyle(color: _muted, fontSize: 12.5)),
                        onTap: () => _pick(i),
                      ),
                  ],
                ),
              ),
            ),
          if (selected != null)
            Expanded(
              child: _Detail(key: ValueKey('detail-${selected.app}'), engine: widget.engine, item: selected),
            ),
        ],
      ),
    );
  }
}

class _AdTag extends StatelessWidget {
  const _AdTag({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        border: Border.all(color: _muted),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(UiStrings.sponsored, style: TextStyle(color: _muted, fontSize: 10.5)),
    );
  }
}

class _Detail extends StatefulWidget {
  const _Detail({super.key, required this.engine, required this.item});

  final StoryEngine engine;
  final StoreEntry item;

  @override
  State<_Detail> createState() => _DetailState();
}

class _DetailState extends State<_Detail> with SingleTickerProviderStateMixin {
  // Solo visual: el motor instala a los [StoryEngine.installTime] (lo para GameController).
  // Primero "Descargando…" (con una pausa a mitad), después "Instalando…".
  late final _progress = AnimationController(vsync: this, duration: StoryEngine.installTime)
    ..addListener(() => setState(() {}));

  @override
  void initState() {
    super.initState();
    if (widget.engine.installing == widget.item.app) _progress.forward();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _install() {
    if (widget.engine.install(widget.item.app)) _progress.forward(from: 0);
  }

  /// Avance de la barra: la descarga va hasta el 100 % con una pausa a mitad; la instalación,
  /// otra barra.
  (String, double) get _stage {
    final v = _progress.value;
    if (v < 0.65) {
      final d = v / 0.65;
      // Pausa entre el 40 % y el 60 % del tiempo de descarga.
      final shown = d < 0.4 ? d / 0.4 * 0.55 : (d < 0.6 ? 0.55 : 0.55 + (d - 0.6) / 0.4 * 0.45);
      return (UiStrings.downloading, shown);
    }
    return (UiStrings.installingNow, (v - 0.65) / 0.35);
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.engine;
    final item = widget.item;
    final app = item.app;
    final installed = e.isInstalled(app);
    final installing = e.installing == app;
    final canInstall =
        !installing &&
        e.installing == null &&
        (item.copy || (e.awaits(AwaitKind.install) && e.pendingAwait!.value == app));

    final Widget action;
    if (installing) {
      final (label, value) = _stage;
      action = Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: _muted, fontSize: 13)),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: value.clamp(0, 1),
              minHeight: 6,
              color: _green,
              backgroundColor: const Color(0xFFE3E8DC),
              borderRadius: BorderRadius.circular(3),
            ),
          ],
        ),
      );
    } else if (installed) {
      action = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            key: const ValueKey('apklisto-open'),
            style: FilledButton.styleFrom(backgroundColor: _green, minimumSize: const Size.fromHeight(48)),
            onPressed: () => e.openApp(app),
            child: const Text(UiStrings.open),
          ),
          if (e.canUninstall(app)) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              key: const ValueKey('apklisto-uninstall'),
              style: OutlinedButton.styleFrom(foregroundColor: _text, minimumSize: const Size.fromHeight(44)),
              onPressed: () => confirmUninstall(context, e, app),
              child: const Text(UiStrings.uninstall),
            ),
          ],
        ],
      );
    } else {
      action = FilledButton(
        key: const ValueKey('apklisto-install'),
        style: FilledButton.styleFrom(backgroundColor: _green, minimumSize: const Size.fromHeight(48)),
        onPressed: canInstall ? _install : null,
        child: const Text(UiStrings.install),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            AppIcon(item.icon, size: 64),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: _text),
                  ),
                  if (item.copy) ...[const SizedBox(height: 4), const _AdTag(key: ValueKey('apklisto-detail-ad'))],
                  if (item.publisher != null) ...[
                    const SizedBox(height: 4),
                    const Text(UiStrings.developer, style: TextStyle(fontSize: 12, color: _muted)),
                    Text(item.publisher!, style: const TextStyle(fontSize: 14, color: _green)),
                  ],
                  if (item.version != null)
                    Text(
                      UiStrings.storeVersion(item.version!),
                      key: ValueKey('apklisto-version-$app'),
                      style: const TextStyle(fontSize: 12.5, color: _muted),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        action,
        const SizedBox(height: 20),
        Text(item.text, style: const TextStyle(fontSize: 15.5, height: 1.4, color: _text)),
      ],
    );
  }
}

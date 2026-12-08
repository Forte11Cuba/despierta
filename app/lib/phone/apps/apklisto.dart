import 'package:flutter/material.dart';

import '../../engine/model.dart';
import '../../engine/story_engine.dart';
import '../app_icons.dart';
import '../ui_strings.dart';

const _green = Color(0xFF5E8C1A);
const _text = Color(0xFF22262A);
const _muted = Color(0xFF6B7178);

/// Apklisto, la tienda del teléfono (script.md §2.2). El jugador toca el buscador y escribe;
/// la tienda sugiere nombres de `phone.store`. La ficha muestra icono, nombre, desarrollador,
/// descripción y **Instalar** (con una barra de progreso breve), y después **Abrir**.
class ApklistoApp extends StatefulWidget {
  const ApklistoApp({super.key, required this.engine});

  final StoryEngine engine;

  @override
  State<ApklistoApp> createState() => _ApklistoAppState();
}

class _ApklistoAppState extends State<ApklistoApp> {
  final _ctl = TextEditingController();
  final _focus = FocusNode();
  StoreItem? _selected;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _ctl.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<StoreItem> get _suggestions {
    final q = _ctl.text.trim().toLowerCase();
    return [
      for (final i in widget.engine.chapter.phone.store)
        if ((UiStrings.appNames[i.app] ?? i.app).toLowerCase().contains(q)) i,
    ];
  }

  void _pick(StoreItem i) {
    _focus.unfocus();
    setState(() => _selected = i);
  }

  @override
  Widget build(BuildContext context) {
    final searching = _selected == null;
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
            TextFieldTapRegion(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final i in _suggestions)
                    ListTile(
                      key: ValueKey('apklisto-suggest-${i.app}'),
                      leading: const Icon(Icons.search, color: _muted),
                      title: Text(UiStrings.appNames[i.app] ?? '', style: const TextStyle(color: _text)),
                      onTap: () => _pick(i),
                    ),
                ],
              ),
            ),
          if (_selected != null)
            Expanded(
              child: _Detail(engine: widget.engine, item: _selected!),
            ),
        ],
      ),
    );
  }
}

class _Detail extends StatefulWidget {
  const _Detail({required this.engine, required this.item});

  final StoryEngine engine;
  final StoreItem item;

  @override
  State<_Detail> createState() => _DetailState();
}

class _DetailState extends State<_Detail> with SingleTickerProviderStateMixin {
  // Animación breve y solo visual: la historia ya siguió al tocar Instalar.
  late final _progress = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
    ..addListener(() => setState(() {}));

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _install() {
    if (widget.engine.install(widget.item.app)) _progress.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.engine;
    final app = widget.item.app;
    final installed = e.isInstalled(app);
    final installing = _progress.isAnimating;
    final canInstall = e.awaits(AwaitKind.install) && e.pendingAwait!.value == app;
    final publisher = widget.item.publisher;

    final Widget action;
    if (installing) {
      action = Padding(
        padding: const EdgeInsets.symmetric(vertical: 21),
        child: LinearProgressIndicator(
          value: _progress.value,
          minHeight: 6,
          color: _green,
          backgroundColor: const Color(0xFFE3E8DC),
          borderRadius: BorderRadius.circular(3),
        ),
      );
    } else if (installed) {
      action = FilledButton(
        key: const ValueKey('apklisto-open'),
        style: FilledButton.styleFrom(backgroundColor: _green, minimumSize: const Size.fromHeight(48)),
        onPressed: () => e.openApp(app),
        child: const Text(UiStrings.open),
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
            AppIcon(app, size: 64),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    UiStrings.appNames[app] ?? '',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: _text),
                  ),
                  if (publisher != null) ...[
                    const SizedBox(height: 4),
                    Text(UiStrings.developer, style: const TextStyle(fontSize: 12, color: _muted)),
                    Text(publisher, style: const TextStyle(fontSize: 14, color: _green)),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        action,
        const SizedBox(height: 20),
        Text(widget.item.text, style: const TextStyle(fontSize: 15.5, height: 1.4, color: _text)),
      ],
    );
  }
}

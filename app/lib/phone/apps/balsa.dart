// Balsa, el navegador del juego (script.md §2.10): una barra de dirección con candado, Atrás (el de
// Android) y la página. Solo abre las webs del catálogo común vigentes en el capítulo (§2.10.1) y las
// páginas que declara el capítulo, sin cargar nunca una web real. Sin datos (`network: offline`),
// "Sin conexión." en lugar de la página. Diseño propio:
// gris azulado y blanco, sin copiar ningún navegador real. [BalsaFrame] se usa también dentro de los
// minijuegos del capítulo 7.

import 'package:flutter/material.dart';

import '../../engine/model.dart';
import '../../engine/story_engine.dart';
import '../app_icons.dart';
import '../guide_ring.dart';
import '../seal_row.dart';
import '../ui_strings.dart';

const _bar = Color(0xFF2F3B45);
const _barText = Color(0xFFE8EDF1);
const _pageBg = Colors.white;
const _ink = Color(0xFF1F2A33);
const _muted = Color(0xFF6B7782);

/// Balsa como app del teléfono.
class BalsaApp extends StatelessWidget {
  const BalsaApp({super.key, required this.engine});

  final StoryEngine engine;

  @override
  Widget build(BuildContext context) {
    final e = engine;
    return BalsaFrame(
      url: e.browserUrl,
      page: e.browserPage,
      missing: e.browserMissing,
      barOpen: e.browserBarOpen,
      text: e.text,
      onTapBar: e.browserTapBar,
      onSubmit: e.browserGoTo,
      onLink: e.openUrl,
      onField: e.browserField,
      guideBar: e.awaits(AwaitKind.browserBar),
      guideLink: e.awaits(AwaitKind.browser) ? e.pendingAwait!.value : null,
      offline: e.offline,
      versionOf: e.webVersion,
    );
  }
}

/// La pantalla de Balsa: barra y página.
class BalsaFrame extends StatefulWidget {
  const BalsaFrame({
    super.key,
    required this.url,
    required this.page,
    required this.text,
    this.missing,
    this.barOpen = false,
    this.onTapBar,
    this.onSubmit,
    this.onLink,
    this.onField,
    this.onCompare,
    this.guideBar = false,
    this.guideLink,
    this.guideCompare = false,
    this.offline = false,
    this.versionOf,
  });

  /// La versión que enseña un bloque `version` (por defecto, la que resolvió el cargador).
  final String Function(WebBlock)? versionOf;

  /// Sin datos (script.md §2.10): "Sin conexión." en lugar de la página.
  final bool offline;

  final String? url;
  final WebPage? page;
  final String? missing;
  final bool barOpen;
  final String Function(GText) text;
  final VoidCallback? onTapBar;

  /// Una dirección escrita a mano (solo en la app; en los minijuegos, null).
  final void Function(String)? onSubmit;
  final void Function(String)? onLink;
  final VoidCallback? onField;

  /// **Comparar** junto al sello (minijuego `apk_check`).
  final VoidCallback? onCompare;
  final bool guideBar;

  /// El enlace que hay que tocar (aro de guía).
  final String? guideLink;
  final bool guideCompare;

  @override
  State<BalsaFrame> createState() => _BalsaFrameState();
}

class _BalsaFrameState extends State<BalsaFrame> {
  final _ctl = TextEditingController();
  bool _typing = false;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final url = w.url ?? '';
    return Material(
      key: const ValueKey('balsa'),
      color: _pageBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: _bar,
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: _typing && w.onSubmit != null ? _typingBar() : _bar2(url),
          ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _typingBar() {
    return TextField(
      key: const ValueKey('balsa-input'),
      controller: _ctl,
      autofocus: true,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.url,
      style: const TextStyle(color: _barText, fontSize: 15),
      cursorColor: _barText,
      decoration: InputDecoration(
        isDense: true,
        hintText: UiStrings.webAddressHint,
        hintStyle: const TextStyle(color: Color(0xFF9AA6B0)),
        filled: true,
        fillColor: const Color(0xFF3D4B57),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
      ),
      onSubmitted: (v) {
        setState(() => _typing = false);
        widget.onSubmit?.call(v);
      },
      onTapOutside: (_) => setState(() => _typing = false),
    );
  }

  Widget _bar2(String url) {
    final w = widget;
    final open = w.barOpen;
    final bar = InkWell(
      key: const ValueKey('balsa-bar'),
      borderRadius: BorderRadius.circular(18),
      onTap: w.onTapBar,
      onLongPress: w.onSubmit == null
          ? null
          : () {
              _ctl.text = url;
              setState(() => _typing = true);
            },
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: const Color(0xFF3D4B57), borderRadius: BorderRadius.circular(18)),
        child: Row(
          children: [
            // El candado sale en todas las páginas, también en las falsas (script.md §2.10).
            if (w.page != null && !w.offline)
              const Padding(
                padding: EdgeInsets.only(right: 6),
                child: Icon(
                  Icons.lock,
                  key: ValueKey('balsa-lock'),
                  size: 16,
                  color: _barText,
                  semanticLabel: UiStrings.webSecure,
                ),
              ),
            Expanded(
              child: Text(
                url,
                key: ValueKey(open ? 'balsa-url-full' : 'balsa-url'),
                // Al tocar la barra se ve la dirección entera, sin recortar.
                maxLines: open ? null : 1,
                softWrap: open,
                overflow: open ? TextOverflow.visible : TextOverflow.ellipsis,
                style: TextStyle(color: _barText, fontSize: open ? 16 : 15, fontWeight: FontWeight.w500),
              ),
            ),
            if (w.onSubmit != null)
              IconButton(
                key: const ValueKey('balsa-edit'),
                tooltip: UiStrings.webAddressHint,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.edit, size: 18, color: Color(0xFF9AA6B0)),
                onPressed: () {
                  _ctl.text = url;
                  setState(() => _typing = true);
                },
              ),
          ],
        ),
      ),
    );
    return GuideRing(active: w.guideBar, shape: BoxShape.rectangle, radius: 20, child: bar);
  }

  Widget _body() {
    final w = widget;
    final p = w.page;
    // Al abrirla sin más, la página en blanco (script.md §2.10).
    if (p == null && w.missing == null && (w.url ?? '').isEmpty) {
      return const SizedBox.expand(key: ValueKey('balsa-blank'));
    }
    if (p == null || w.offline) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            w.offline ? UiStrings.webOffline : UiStrings.webNotFound,
            key: ValueKey(w.offline ? 'balsa-offline' : 'balsa-not-found'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 16),
          ),
        ),
      );
    }
    return ListView(
      key: ValueKey('balsa-page-${p.url}'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [for (final b in p.blocks) _block(b)],
    );
  }

  Widget _block(WebBlock b) {
    final w = widget;
    String t() => b.text == null ? '' : w.text(b.text!);
    switch (b.kind) {
      case WebBlockKind.icon:
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Center(child: AppIcon(b.value, size: 72)),
        );
      case WebBlockKind.heading:
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            t(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: _ink, fontSize: 22, fontWeight: FontWeight.w700),
          ),
        );
      case WebBlockKind.text:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            t(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: _ink, fontSize: 15.5, height: 1.35),
          ),
        );
      case WebBlockKind.fields:
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: LayoutBuilder(
            builder: (context, box) {
              final cols = box.maxWidth >= 330 ? 3 : 2;
              final width = (box.maxWidth - (cols - 1) * 8) / cols;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 1; i <= b.count; i++)
                    Semantics(
                      button: true,
                      label: '${UiStrings.webField} $i',
                      excludeSemantics: true,
                      child: InkWell(
                        key: ValueKey('balsa-field-$i'),
                        onTap: w.onField,
                        child: Container(
                          width: width,
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          alignment: Alignment.centerLeft,
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFC3CBD2)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('$i.', style: const TextStyle(color: _muted, fontSize: 14)),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      case WebBlockKind.button:
        // No hace nada (script.md §2.10).
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: FilledButton(
            key: const ValueKey('balsa-button'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF3F7F5C),
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () {},
            child: Text(t()),
          ),
        );
      case WebBlockKind.link:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Center(
            child: GuideRing(
              active: w.guideLink == b.to,
              shape: BoxShape.rectangle,
              radius: 8,
              child: TextButton(
                key: ValueKey('balsa-link-${b.to}'),
                onPressed: b.to == null || w.onLink == null ? null : () => w.onLink!(b.to!),
                child: Text(
                  t(),
                  style: const TextStyle(color: Color(0xFF1565C0), decoration: TextDecoration.underline, fontSize: 16),
                ),
              ),
            ),
          ),
        );
      case WebBlockKind.version:
        // La versión publicada (script.md §2.10.1), ya resuelta por el cargador.
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            UiStrings.webVersion(w.versionOf?.call(b) ?? b.value),
            key: const ValueKey('balsa-version'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 14),
          ),
        );
      case WebBlockKind.seal:
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFFF1F4F6), borderRadius: BorderRadius.circular(10)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t(), style: const TextStyle(color: _muted, fontSize: 13)),
              const SizedBox(height: 8),
              SealRow(b.value, key: const ValueKey('balsa-seal')),
              if (w.onCompare != null) ...[
                const SizedBox(height: 10),
                GuideRing(
                  active: w.guideCompare,
                  shape: BoxShape.rectangle,
                  radius: 20,
                  child: OutlinedButton.icon(
                    key: const ValueKey('balsa-compare'),
                    onPressed: w.onCompare,
                    icon: const Icon(Icons.compare_arrows),
                    label: const Text(UiStrings.compareSeals),
                  ),
                ),
              ],
            ],
          ),
        );
    }
  }
}

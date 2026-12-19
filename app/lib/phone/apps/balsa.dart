// Balsa, el navegador del juego (script.md §2.10): una barra de dirección con candado, Atrás (el de
// Android) y la página. Solo abre las webs del catálogo común vigentes en el capítulo (§2.10.1) y las
// páginas que declara el capítulo, sin cargar nunca una web real. Sin datos (`network: offline`),
// "Sin conexión." en lugar de la página. Diseño propio:
// gris azulado y blanco, sin copiar ningún navegador real. [BalsaFrame] se usa también dentro de los
// minijuegos del capítulo 7.

import 'package:flutter/material.dart';

import '../../engine/cajita_state.dart';
import '../../engine/model.dart';
import '../../engine/story_engine.dart';
import '../app_icons.dart';
import '../guide_ring.dart';
import '../seal_row.dart';
import '../ui_strings.dart';
import 'balsa_blocks.dart';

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
      guideSearch: e.awaits(AwaitKind.browserSearch) ? e.pendingAwait!.value : null,
      offline: e.offline,
      versionOf: e.webVersion,
      searches: e.browserSearches,
      activeSearch: e.activeBrowserSearch,
      pageOf: e.chapter.phone.page,
      onSearch: e.browserSearch,
      cupRate: e.currentCupRate,
      mempoolState: e.mempoolState,
      chainTip: e.state.chain.tip,
      lastTx: e.cajitaOrNull?.lastTx,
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
    this.guideSearch,
    this.guideCompare = false,
    this.offline = false,
    this.versionOf,
    this.searches = const [],
    this.activeSearch,
    this.pageOf,
    this.onSearch,
    this.cupRate = 515,
    this.mempoolState = 'calm',
    this.chainTip,
    this.lastTx,
  });

  /// Búsquedas declaradas del capítulo (capítulo 8, §9.7). Solo se ofrecen estas.
  final List<WebSearch> searches;

  /// Búsqueda activa en pantalla de resultados.
  final WebSearch? activeSearch;

  /// Resuelve una url a su [WebPage] para pintar las tarjetas de resultados.
  final WebPage? Function(String?)? pageOf;

  /// Lanza una búsqueda declarada por su id.
  final void Function(String)? onSearch;

  /// Id de la búsqueda esperada (aro de guía).
  final String? guideSearch;

  /// Tasa CUP/USD del mes actual (para el bloque `product`).
  final int cupRate;

  /// Estado de la mempool (`calm` | `full`), altura de la cadena y tu pago (para La Cola).
  final String mempoolState;
  final int? chainTip;
  final PendingOnchainTx? lastTx;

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
  String? _selectedSearchId;
  bool _searchMenuOpen = false;

  WebSearch? get _selectedSearch {
    final list = widget.searches;
    if (list.isEmpty) return null;
    if (_selectedSearchId != null) {
      final found = list.where((s) => s.id == _selectedSearchId).firstOrNull;
      if (found != null) return found;
    }
    if (widget.guideSearch != null) {
      final guided = list.where((s) => s.id == widget.guideSearch).firstOrNull;
      if (guided != null) return guided;
    }
    return list.first;
  }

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
    // Pantalla de resultados de una búsqueda declarada (capítulo 8, §9.7).
    if (p == null && w.activeSearch != null) {
      if (w.offline) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              UiStrings.webOffline,
              key: ValueKey('balsa-offline'),
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 16),
            ),
          ),
        );
      }
      return _searchResults(w.activeSearch!);
    }
    // Al abrirla sin más: página en blanco (o con cuadro Buscar si el capítulo declara búsquedas).
    if (p == null && w.missing == null && (w.url ?? '').isEmpty) {
      if (w.searches.isNotEmpty) return _searchHome();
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
    final palette = _WebPalette.of(p);
    final themed = p.theme != null || p.accent != null || p.dark != null;
    return Container(
      color: palette.bg,
      child: ListView(
        key: ValueKey('balsa-page-${p.url}'),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          if (themed)
            Container(
              key: ValueKey('balsa-theme-header-${p.theme ?? 'custom'}'),
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: palette.headerBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: palette.accent.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: palette.accent, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      p.title.isNotEmpty ? p.title : p.url,
                      style: TextStyle(color: palette.headerInk, fontSize: 13.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          for (final b in p.blocks) _block(b, palette),
        ],
      ),
    );
  }

  Widget _block(WebBlock b, _WebPalette palette) {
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
            style: TextStyle(color: palette.ink, fontSize: 22, fontWeight: FontWeight.w700),
          ),
        );
      case WebBlockKind.text:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            t(),
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.ink, fontSize: 15.5, height: 1.35),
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
      case WebBlockKind.product:
        return b.product == null
            ? const SizedBox.shrink()
            : BalsaProductBlock(product: b.product!, text: w.text, cupRate: w.cupRate);
      case WebBlockKind.boards:
        return BalsaBoardsBlock(boards: b.boards, text: w.text);
      case WebBlockKind.limits:
        return BalsaLimitsBlock(body: t());
      case WebBlockKind.mempool:
        return BalsaMempoolBlock(mempoolState: w.mempoolState, chainTip: w.chainTip);
      case WebBlockKind.recentBlocks:
        return BalsaRecentBlocksBlock(chainTip: w.chainTip, lastTx: w.lastTx);
      case WebBlockKind.yourTx:
        return BalsaYourTxBlock(
          lastTx: w.lastTx,
          mempoolFloor: w.mempoolState == 'full' ? 4 : 1,
          chainTip: w.chainTip,
        );
    }
  }

  /// Página de inicio de Balsa con el cuadro Buscar (solo búsquedas declaradas en el guion).
  Widget _searchHome() {
    final w = widget;
    final selected = _selectedSearch!;
    return ListView(
      key: const ValueKey('balsa-search-home'),
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
      children: [
        const Center(
          child: Text(
            'Balsa',
            style: TextStyle(color: _bar, fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: 0.5),
          ),
        ),
        const SizedBox(height: 20),
        GuideRing(
          active: w.guideSearch != null,
          shape: BoxShape.rectangle,
          radius: 12,
          child: InkWell(
            key: const ValueKey('balsa-search-box'),
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _searchMenuOpen = !_searchMenuOpen),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6F8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFC3CBD2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 20, color: _muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      selected.query,
                      key: const ValueKey('balsa-search-query'),
                      style: const TextStyle(color: _ink, fontSize: 15.5),
                    ),
                  ),
                  if (w.searches.length > 1)
                    Icon(_searchMenuOpen ? Icons.expand_less : Icons.expand_more, size: 20, color: _muted),
                ],
              ),
            ),
          ),
        ),
        if (_searchMenuOpen) ...[
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFD5DDE3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final s in w.searches)
                  InkWell(
                    key: ValueKey('balsa-search-opt-${s.id}'),
                    onTap: () {
                      setState(() {
                        _selectedSearchId = s.id;
                        _searchMenuOpen = false;
                      });
                      w.onSearch?.call(s.id);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      child: Row(
                        children: [
                          const Icon(Icons.search, size: 17, color: _muted),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              s.query,
                              style: TextStyle(
                                color: _ink,
                                fontSize: 14.5,
                                fontWeight: s.id == selected.id ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const ValueKey('balsa-search-go'),
          style: FilledButton.styleFrom(backgroundColor: _bar, minimumSize: const Size.fromHeight(44)),
          onPressed: w.onSearch == null ? null : () => w.onSearch!(selected.id),
          icon: const Icon(Icons.search, size: 18),
          label: const Text(UiStrings.webSearchButton),
        ),
      ],
    );
  }

  /// Lista de resultados de una búsqueda declarada.
  Widget _searchResults(WebSearch search) {
    final w = widget;
    String approx(int usd) => UiStrings.webApproxCup(((usd * w.cupRate) / 100).round() * 100);
    return ListView(
      key: ValueKey('balsa-results-${search.id}'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(
          '${UiStrings.webSearchResults}: ${search.query}',
          style: const TextStyle(color: _muted, fontSize: 13.5, fontWeight: FontWeight.w600),
        ),
        if (search.summary != null) ...[
          const SizedBox(height: 10),
          Container(
            key: ValueKey('balsa-search-summary-${search.id}'),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FA),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFBBD3EA)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(Icons.info_outline, size: 18, color: Color(0xFF1E5A94)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    w.text(search.summary!),
                    style: const TextStyle(color: _ink, fontSize: 13.5, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        for (final url in search.results) _resultCard(url, w.pageOf?.call(url), approx),
      ],
    );
  }

  Widget _resultCard(String url, WebPage? p, String Function(int) approx) {
    final w = widget;
    final product = p?.blocks.where((b) => b.kind == WebBlockKind.product).firstOrNull?.product;
    final firstText = p?.blocks.where((b) => b.kind == WebBlockKind.text).firstOrNull?.text;
    final subtitle = product != null
        ? w.text(product.tagline)
        : firstText != null
        ? w.text(firstText)
        : '';
    final guided = w.guideLink == url;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GuideRing(
        active: guided,
        shape: BoxShape.rectangle,
        radius: 10,
        child: InkWell(
          key: ValueKey('balsa-result-$url'),
          borderRadius: BorderRadius.circular(10),
          onTap: w.onLink == null ? null : () => w.onLink!(url),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6F8),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFD5DDE3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p?.title ?? url,
                  style: const TextStyle(color: Color(0xFF1565C0), fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(url, style: const TextStyle(color: Color(0xFF3F7F5C), fontSize: 12.5)),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(subtitle, style: const TextStyle(color: _ink, fontSize: 14, height: 1.3)),
                ],
                if (product != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${UiStrings.webPriceUsd(product.priceUsd)} · ${approx(product.priceUsd)}',
                    style: const TextStyle(color: _muted, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Paleta visual propia de cada web `.kvola` (`theme`, `accent`, `dark`).
class _WebPalette {
  const _WebPalette({
    required this.bg,
    required this.ink,
    required this.headerBg,
    required this.headerInk,
    required this.accent,
  });

  final Color bg;
  final Color ink;
  final Color headerBg;
  final Color headerInk;
  final Color accent;

  static Color? _parseHex(String? raw) {
    if (raw == null) return null;
    final s = raw.trim().replaceFirst('#', '');
    if (s.length != 6) return null;
    final v = int.tryParse(s, radix: 16);
    return v == null ? null : Color(0xFF000000 | v);
  }

  static _WebPalette of(WebPage p) {
    final effectiveTheme =
        p.theme ?? (p.blocks.any((b) => b.kind == WebBlockKind.mempool) && p.dark == null ? 'crypto' : null);
    final base = switch (effectiveTheme) {
      'dark' => const _WebPalette(
        bg: Color(0xFF15181C),
        ink: Color(0xFFE6E9ED),
        headerBg: Color(0xFF20252B),
        headerInk: Color(0xFFF2F4F7),
        accent: Color(0xFF5FA8D3),
      ),
      'brass' => const _WebPalette(
        bg: Color(0xFF1A1814),
        ink: Color(0xFFF0E8D8),
        headerBg: Color(0xFF29241B),
        headerInk: Color(0xFFF5E6C4),
        accent: Color(0xFFE0C070),
      ),
      'warm' => const _WebPalette(
        bg: Color(0xFFFAF6F0),
        ink: Color(0xFF2E261E),
        headerBg: Color(0xFFF2E8DA),
        headerInk: Color(0xFF3A2D20),
        accent: Color(0xFFC96F28),
      ),
      'crypto' => const _WebPalette(
        bg: Color(0xFF12171D),
        ink: Color(0xFFE6EDF3),
        headerBg: Color(0xFF1B2430),
        headerInk: Color(0xFFF4F7FA),
        accent: Color(0xFFF7931A),
      ),
      'corporate' => const _WebPalette(
        bg: Color(0xFFF5F8FA),
        ink: Color(0xFF1B2B3A),
        headerBg: Color(0xFFE6EFF7),
        headerInk: Color(0xFF143554),
        accent: Color(0xFF1D6FA5),
      ),
      _ => const _WebPalette(
        bg: _pageBg,
        ink: _ink,
        headerBg: Color(0xFFF0F4F8),
        headerInk: _ink,
        accent: Color(0xFF2F6F9F),
      ),
    };
    final customAccent = _parseHex(p.accent);
    final forceDark = p.dark;
    if (customAccent == null && forceDark == null) return base;
    final isDark = forceDark ?? (p.theme == 'dark' || p.theme == 'brass' || p.theme == 'crypto');
    return _WebPalette(
      bg: isDark ? (base.bg.computeLuminance() < 0.2 ? base.bg : const Color(0xFF15181C)) : _pageBg,
      ink: isDark ? const Color(0xFFE6E9ED) : _ink,
      headerBg: isDark ? const Color(0xFF20252B) : const Color(0xFFF0F4F8),
      headerInk: isDark ? const Color(0xFFF2F4F7) : _ink,
      accent: customAccent ?? base.accent,
    );
  }
}

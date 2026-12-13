import 'package:flutter/material.dart';

import '../../bitcoin_apps/naranjita/lightning/bucket.dart';
import '../../engine/glossary.dart';
import '../../engine/model.dart';
import '../../minigames/dice/dice_view.dart' show SealView;
import '../app_icons.dart';
import '../ui_strings.dart';

const _ink = Color(0xFF1A1A1A);
const _muted = Color(0xFF6B6B6B);

/// Colores de la página: el papel de Mis notas (dentro del teléfono) o el oscuro del menú (fuera).
class _Palette {
  const _Palette({
    required this.page,
    required this.ink,
    required this.title,
    required this.muted,
    required this.field,
    required this.card,
    required this.body,
    required this.divider,
  });

  final Color page;
  final Color ink;
  final Color title;
  final Color muted;
  final Color field;
  final Color card;
  final Color body;

  /// Raya fina entre filas del índice.
  final Color divider;

  static const paper = _Palette(
    page: Color(0xFFF7F5EF),
    ink: _ink,
    title: Color(0xFF2B2B2B),
    muted: _muted,
    field: Colors.white,
    card: Colors.white,
    body: Color(0xFF333333),
    divider: Color(0xFFE6E2DA),
  );

  static const dark = _Palette(
    page: Color(0xFF14171A),
    ink: Colors.white,
    title: Colors.white,
    muted: Color(0xFFA9B0B6),
    field: Color(0xFF272C31),
    card: Color(0xFF1E2226),
    body: Color(0xFFE6E8EA),
    divider: Color(0xFF30363B),
  );
}

const _tile = Color(0xFFECE8E0);

/// Marcador de las fichas sin imagen en el menú oscuro: apagado, que no destaque.
const _placeholderDark = Color(0xFF2C3136);

/// "Palabras", dentro de Mis notas (T-050) y en el menú: las palabras que el jugador ya ha
/// aprendido, como un índice (T-097): en orden alfabético con letras de separación, cada fila solo
/// con la palabra. Al tocar una se abre su ficha (lámina grande si tiene imagen,
/// definición entera con lo que se ha ido añadiendo, dónde se aprendió y palabras relacionadas).
/// Volver de la ficha deja la lista como estaba (scroll y búsqueda). La búsqueda filtra por la
/// palabra y por la definición, sin tildes.
class WordsPage extends StatefulWidget {
  const WordsPage({
    super.key,
    required this.words,
    required this.gender,
    required this.onBack,
    this.emptyText,
    this.dark = false,
    this.openTerm,
    this.onOpen,
    this.chapterTitles = const {},
  });

  /// Con el estilo oscuro de las pantallas del menú (fuera del teléfono).
  final bool dark;

  final List<GlossaryEntry> words;

  /// Texto si aún no hay ninguna palabra aprendida (Palabras del menú, menu.md §3.7).
  final String? emptyText;
  final Gender gender;
  final VoidCallback onBack;

  /// La ficha abierta la lleva otro (en el teléfono, el motor, para que su Atrás funcione).
  /// `onOpen(término)` abre una ficha encima de la abierta; `onOpen(null)` es Atrás: vuelve a la
  /// ficha anterior o, si no hay, a la lista. Con [onOpen] null, la página lleva sola esa pila corta
  /// de fichas y Atrás de Android la va deshaciendo.
  final String? openTerm;
  final ValueChanged<String?>? onOpen;

  /// Título de cada capítulo por número, para "La aprendiste en" (vacío: no sale).
  final Map<int, String> chapterTitles;

  @override
  State<WordsPage> createState() => _WordsPageState();
}

class _WordsPageState extends State<WordsPage> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  /// Fichas abiertas en el menú (la última, encima). Vacía: la lista.
  final List<String> _localStack = [];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String? get _open => widget.onOpen != null ? widget.openTerm : _localStack.lastOrNull;

  /// Abre [term] encima de la ficha abierta o, con null, vuelve a la anterior (o a la lista).
  void _setOpen(String? term) {
    final cb = widget.onOpen;
    if (cb != null) {
      cb(term);
    } else {
      setState(() => pushWordStack(_localStack, term));
    }
  }

  bool _inText(GlossaryEntry w, String q) =>
      foldForSearch(w.definition).contains(q) || w.more.any((m) => foldForSearch(m.text).contains(q));

  /// Letra de separación: A–Z, Ñ o # (si empieza por un número).
  static String _letter(GlossaryEntry w) {
    final k = w.sortKey;
    if (k.startsWith('n~')) return 'Ñ';
    final c = k.isEmpty ? '' : k[0];
    return RegExp('[a-z]').hasMatch(c) ? c.toUpperCase() : '#';
  }

  @override
  Widget build(BuildContext context) {
    final pal = widget.dark ? _Palette.dark : _Palette.paper;
    final open = _open;
    final entry = open == null ? null : widget.words.where((w) => w.term == open).firstOrNull;
    final page = Material(
      key: const ValueKey('words-page'),
      color: pal.page,
      child: Stack(
        children: [
          // La lista sigue viva debajo de la ficha: al volver, mismo scroll y misma búsqueda.
          Offstage(
            offstage: entry != null,
            child: TickerMode(enabled: entry == null, child: _list(pal)),
          ),
          if (entry != null)
            _WordDetail(
              key: ValueKey('word-detail-${entry.term}'),
              w: entry,
              related: relatedWords(entry, widget.words),
              chapterTitle: widget.chapterTitles[entry.learnedAt.chapter],
              gender: widget.gender,
              pal: pal,
              onBack: () => _setOpen(null),
              onOpen: _setOpen,
            ),
        ],
      ),
    );
    if (widget.onOpen != null) return page;
    // En el menú, Atrás de Android deshace la pila de fichas antes de salir de Palabras.
    return PopScope(
      canPop: entry == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setOpen(null);
      },
      child: page,
    );
  }

  Widget _list(_Palette pal) {
    final q = foldForSearch(_query.trim());
    // Primero las palabras que coinciden; después, las que lo dicen en su definición.
    final shown = q.isEmpty
        ? widget.words
        : [
            for (final w in widget.words)
              if (w.sortKey.contains(q)) w,
            for (final w in widget.words)
              if (!w.sortKey.contains(q) && _inText(w, q)) w,
          ];
    // Sin búsqueda, con letras de separación; las palabras de cada letra (o todos los resultados de
    // la búsqueda) van juntas en un bloque redondeado, con rayas finas entre filas.
    final items = <Object>[];
    String? last;
    for (var i = 0; i < shown.length; i++) {
      final w = shown[i];
      final l = q.isEmpty ? _letter(w) : '';
      final first = i == 0 || l != last;
      if (q.isEmpty && first) items.add(l);
      last = l;
      final lastInGroup = i == shown.length - 1 || (q.isEmpty && _letter(shown[i + 1]) != l);
      items.add((w: w, first: first, last: lastInGroup));
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
          child: Row(
            children: [
              IconButton(
                key: const ValueKey('words-back'),
                tooltip: UiStrings.back,
                icon: Icon(Icons.arrow_back, color: pal.ink),
                onPressed: widget.onBack,
              ),
              Expanded(
                child: Text(
                  UiStrings.words,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: pal.title),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                UiStrings.wordsCount(widget.words.length),
                key: const ValueKey('words-count'),
                maxLines: 1,
                softWrap: false,
                style: TextStyle(fontSize: 14, color: pal.muted),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: TextField(
            key: const ValueKey('words-search'),
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            textInputAction: TextInputAction.search,
            style: TextStyle(fontSize: 16, color: pal.ink),
            decoration: InputDecoration(
              hintText: UiStrings.wordsSearch,
              hintStyle: TextStyle(color: pal.muted),
              prefixIcon: Icon(Icons.search, color: pal.muted),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      key: const ValueKey('words-search-clear'),
                      icon: Icon(Icons.close, color: pal.muted),
                      tooltip: UiStrings.wordsClearSearch,
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    ),
              isDense: true,
              filled: true,
              fillColor: pal.field,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
            ),
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    widget.words.isEmpty && widget.emptyText != null
                        ? widget.emptyText!
                        : UiStrings.wordsNone(_query.trim()),
                    key: const ValueKey('words-none'),
                    style: TextStyle(fontSize: 16, color: pal.muted),
                  ),
                )
              : ListView.builder(
                  key: const PageStorageKey('words-list'),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: items.length,
                  itemBuilder: (_, i) => switch (items[i]) {
                    (w: final GlossaryEntry w, first: final bool first, last: final bool lastRow) => _WordRow(
                      w,
                      pal: pal,
                      first: first,
                      last: lastRow,
                      onTap: () => _setOpen(w.term),
                    ),
                    final Object l => Padding(
                      key: ValueKey('words-letter-$l'),
                      padding: const EdgeInsets.fromLTRB(8, 14, 4, 6),
                      child: Text(
                        '$l',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: pal.muted),
                      ),
                    ),
                  },
                ),
        ),
      ],
    );
  }
}

/// Una fila del índice: solo la palabra (la explicación y la imagen, en la ficha). Las filas de una
/// letra forman un bloque: la primera y la última llevan las esquinas redondeadas y, entre filas, una
/// raya fina alineada al texto.
class _WordRow extends StatelessWidget {
  const _WordRow(
    this.w, {
    required this.pal,
    required this.first,
    required this.last,
    required this.onTap,
  });

  final _Palette pal;
  final GlossaryEntry w;
  final bool first;
  final bool last;
  final VoidCallback onTap;

  static const _radius = Radius.circular(12);
  static const _padH = 16.0;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: ValueKey('word-${w.term}'),
      color: pal.card,
      borderRadius: BorderRadius.vertical(top: first ? _radius : Radius.zero, bottom: last ? _radius : Radius.zero),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 50),
              padding: const EdgeInsets.symmetric(horizontal: _padH, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      w.term,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: pal.ink),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: pal.muted),
                ],
              ),
            ),
            if (!first)
              PositionedDirectional(
                top: 0,
                start: _padH,
                end: 0,
                child: ColoredBox(color: pal.divider, child: const SizedBox(height: 0.5)),
              ),
          ],
        ),
      ),
    );
  }
}

/// La ficha de una palabra: lámina grande, definición entera, dónde se aprendió y relacionadas.
class _WordDetail extends StatelessWidget {
  const _WordDetail({
    super.key,
    required this.w,
    required this.related,
    required this.chapterTitle,
    required this.gender,
    required this.pal,
    required this.onBack,
    required this.onOpen,
  });

  final GlossaryEntry w;
  final List<GlossaryEntry> related;
  final String? chapterTitle;
  final Gender gender;
  final _Palette pal;
  final VoidCallback onBack;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final body = TextStyle(fontSize: 17, height: 1.4, color: pal.body);
    final label = TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: pal.muted, letterSpacing: 0.3);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
          child: Row(
            children: [
              IconButton(
                key: const ValueKey('word-detail-back'),
                tooltip: UiStrings.back,
                icon: Icon(Icons.arrow_back, color: pal.ink),
                onPressed: onBack,
              ),
              Expanded(
                child: Text(
                  UiStrings.words,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: pal.muted),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              if (w.picture != null) ...[
                Center(
                  child: WordPicture(w.picture, gender: gender, size: 160, dark: pal == _Palette.dark),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                w.term,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: pal.ink),
              ),
              const SizedBox(height: 10),
              Text(w.definition, style: body),
              for (final m in w.more) ...[const SizedBox(height: 10), Text(m.text, style: body)],
              if (chapterTitle != null || related.isNotEmpty) ...[
                const SizedBox(height: 20),
                ColoredBox(color: pal.divider, child: const SizedBox(height: 0.5)),
              ],
              if (chapterTitle != null) ...[
                const SizedBox(height: 20),
                Text(UiStrings.wordLearnedIn, style: label),
                const SizedBox(height: 4),
                Text(
                  chapterTitle!,
                  key: const ValueKey('word-learned-in'),
                  style: TextStyle(fontSize: 16, color: pal.body),
                ),
              ],
              if (related.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(UiStrings.wordRelated, style: label),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final r in related)
                      Material(
                        key: ValueKey('word-related-${r.term}'),
                        color: pal.field,
                        shape: StadiumBorder(side: BorderSide(color: pal.divider)),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => onOpen(r.term),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                            child: Text(
                              r.term,
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: pal.ink),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// El dibujito de una ficha: una imagen del APK, una pieza que dibuja la app o, si aún no hay, un
/// cuadrado liso del tono del fondo de los dibujitos (apagado en el menú oscuro).
class WordPicture extends StatelessWidget {
  const WordPicture(this.picture, {super.key, required this.gender, this.size = 64, this.dark = false});

  final GlossaryPicture? picture;
  final Gender gender;
  final double size;

  /// En el menú oscuro (solo cambia el marcador de las fichas sin imagen).
  final bool dark;

  double get _radius => size >= 100 ? 16.0 : 10.0;

  Widget _empty(double size) => Container(
    key: const ValueKey('word-picture-empty'),
    width: size,
    height: size,
    decoration: BoxDecoration(color: dark ? _placeholderDark : _tile, borderRadius: BorderRadius.circular(_radius)),
  );

  @override
  Widget build(BuildContext context) {
    final p = picture;
    if (p == null) return _empty(size);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    // Una lámina de capítulo es una escena entera: se recorta al cuadrado, sin marco.
    if (p is AssetPicture && p.isScene) {
      return ClipRRect(
        key: const ValueKey('word-picture'),
        borderRadius: BorderRadius.circular(_radius),
        child: Image.asset(
          p.pathFor(gender),
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: (size * dpr).round(),
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) => _empty(size),
        ),
      );
    }
    final inner = size - 10;
    final Widget child = switch (p) {
      AssetPicture() => Image.asset(
        p.pathFor(gender),
        width: inner,
        height: inner,
        fit: BoxFit.contain,
        cacheWidth: (inner * dpr).round(),
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => _empty(inner),
      ),
      MotorPicture(drawing: MotorDrawing.naranjitaIcon) => AppIcon('naranjita', size: inner),
      // El sello no cabe entero en el dibujito pequeño del índice: se encoge (nunca se agranda).
      MotorPicture(drawing: MotorDrawing.seal) => SizedBox(
        width: inner,
        height: inner,
        child: const FittedBox(fit: BoxFit.scaleDown, child: SealView([0, 5, 10, 15], size: 11)),
      ),
      MotorPicture(drawing: MotorDrawing.bucket) => SatsBucket(
        capacity: 2,
        fill: 1,
        width: inner * 0.62,
        height: inner * 0.72,
        outline: const Color(0xFF8A8580),
        duration: Duration.zero,
      ),
      MotorPicture(drawing: MotorDrawing.bucketPair) => CustomPaint(
        size: Size(inner, inner * 0.5),
        painter: const BucketPairPainter(leftFraction: 0.6),
      ),
    };
    final bg = !dark
        ? _tile
        : p is MotorPicture
        ? const Color(0xFF272C31)
        : const Color(0xFFD8D3C8);
    return Container(
      key: const ValueKey('word-picture'),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(_radius)),
      child: child,
    );
  }
}

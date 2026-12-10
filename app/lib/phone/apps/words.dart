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
  });

  final Color page;
  final Color ink;
  final Color title;
  final Color muted;
  final Color field;
  final Color card;
  final Color body;

  static const paper = _Palette(
    page: Color(0xFFF7F5EF),
    ink: _ink,
    title: Color(0xFF2B2B2B),
    muted: _muted,
    field: Colors.white,
    card: Colors.white,
    body: Color(0xFF333333),
  );

  static const dark = _Palette(
    page: Color(0xFF14171A),
    ink: Colors.white,
    title: Colors.white,
    muted: Color(0xFFA9B0B6),
    field: Color(0xFF272C31),
    card: Color(0xFF1E2226),
    body: Color(0xFFE6E8EA),
  );
}

const _tile = Color(0xFFECE8E0);
const _placeholder = Color(0xFFDADADA);

/// "Palabras", dentro de Mis notas (T-050): las palabras que el jugador ya ha aprendido, en orden
/// alfabético, con su definición, lo que se ha ido añadiendo (`more`) y un dibujito. La búsqueda
/// filtra por la palabra y por la definición, sin tildes.
class WordsPage extends StatefulWidget {
  const WordsPage({
    super.key,
    required this.words,
    required this.gender,
    required this.onBack,
    this.emptyText,
    this.dark = false,
  });

  /// Con el estilo oscuro de las pantallas del menú (fuera del teléfono).
  final bool dark;

  final List<GlossaryEntry> words;

  /// Texto si aún no hay ninguna palabra aprendida (Palabras del menú, menu.md §3.7).
  final String? emptyText;
  final Gender gender;
  final VoidCallback onBack;

  @override
  State<WordsPage> createState() => _WordsPageState();
}

class _WordsPageState extends State<WordsPage> {
  String _query = '';

  bool _inText(GlossaryEntry w, String q) =>
      foldForSearch(w.definition).contains(q) || w.more.any((m) => foldForSearch(m.text).contains(q));

  @override
  Widget build(BuildContext context) {
    final pal = widget.dark ? _Palette.dark : _Palette.paper;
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
    return Material(
      key: const ValueKey('words-page'),
      color: pal.page,
      child: Column(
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
                Text(UiStrings.wordsCount(widget.words.length), style: TextStyle(fontSize: 14, color: pal.muted)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              key: const ValueKey('words-search'),
              onChanged: (v) => setState(() => _query = v),
              textInputAction: TextInputAction.search,
              style: TextStyle(fontSize: 16, color: pal.ink),
              decoration: InputDecoration(
                hintText: UiStrings.wordsSearch,
                hintStyle: TextStyle(color: pal.muted),
                prefixIcon: Icon(Icons.search, color: pal.muted),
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
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: shown.length,
                    itemBuilder: (_, i) => _WordCard(shown[i], gender: widget.gender, pal: pal),
                  ),
          ),
        ],
      ),
    );
  }
}

class _WordCard extends StatelessWidget {
  const _WordCard(this.w, {required this.gender, required this.pal});

  final _Palette pal;

  final GlossaryEntry w;
  final Gender gender;

  @override
  Widget build(BuildContext context) {
    final body = TextStyle(fontSize: 15, height: 1.35, color: pal.body);
    return Card(
      key: ValueKey('word-${w.term}'),
      color: pal.card,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WordPicture(w.picture, gender: gender),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    w.term,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: pal.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(w.definition, style: body),
                  for (final m in w.more) ...[const SizedBox(height: 6), Text(m.text, style: body)],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// El dibujito de una ficha: una imagen del APK, una pieza que dibuja la app o, si aún no hay, un
/// cuadrado gris liso (habrá una lámina de iconos encargada).
class WordPicture extends StatelessWidget {
  const WordPicture(this.picture, {super.key, required this.gender, this.size = 64});

  final GlossaryPicture? picture;
  final Gender gender;
  final double size;

  static Widget _empty(double size) => Container(
    key: const ValueKey('word-picture-empty'),
    width: size,
    height: size,
    decoration: BoxDecoration(color: _placeholder, borderRadius: BorderRadius.circular(10)),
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
        borderRadius: BorderRadius.circular(10),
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
      MotorPicture(drawing: MotorDrawing.seal) => const SealView([0, 5, 10, 15], size: 11),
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
    return Container(
      key: const ValueKey('word-picture'),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: _tile, borderRadius: BorderRadius.circular(10)),
      child: child,
    );
  }
}

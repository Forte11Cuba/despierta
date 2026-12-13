// El diccionario "Palabras" de Mis notas (T-050, decidido por la persona el 9 dic 2026).
//
// Sale de content/canon/glossary.yaml: solo entran los términos con `definition`. Cada uno se
// desbloquea al pasar por su `learned_in` ({chapter, scene}) y cada `more` añade su frase al
// llegar a su escena. No se guarda nada aparte: se calcula con el capítulo en curso y las escenas
// vistas, así que una partida antigua ya trae sus palabras.

import 'package:yaml/yaml.dart';

import 'model.dart';

/// Dónde se aprende algo: el capítulo y la escena del guion. Si el capítulo aún no tiene guion
/// (`spec:` en vez de `scene:`), [scene] es null y solo cuenta al pasar a un capítulo posterior.
class LearnedAt {
  const LearnedAt(this.chapter, this.scene);

  final int chapter;
  final String? scene;

  /// Ya se pasó por aquí: el capítulo quedó atrás o, en el capítulo en curso, la escena está entre
  /// [scenesHere] (las vistas y la actual).
  bool reached(int currentChapter, Set<String> scenesHere) =>
      chapter < currentChapter || (chapter == currentChapter && scene != null && scenesHere.contains(scene));

  static LearnedAt? parse(Object? v) {
    if (v is! Map || v['chapter'] is! int) return null;
    final s = v['scene'];
    return LearnedAt(v['chapter'] as int, s is String ? s : null);
  }
}

/// El dibujito de una ficha, tal como lo pide `image_idea` (ver [GlossaryPicture.resolve]).
sealed class GlossaryPicture {
  const GlossaryPicture();

  /// Lee `image_idea` y devuelve lo que ya existe, o null (marcador gris):
  ///
  /// - "Motor: …" con una pieza que la app ya dibuja: el icono de Naranjita, el sello de cuatro
  ///   símbolos, un cubo de agua o dos cubos unidos.
  /// - La primera referencia a un archivo que exista: `kit/<pieza>` (con `*` en las manos del
  ///   jugador, que se cambia por el género) o `<capítulo>/IMG-NNN`. Sin lista de assets (tests),
  ///   vale la primera referencia.
  ///
  /// `image_idea` es texto libre para quien encarga las imágenes: esto solo reconoce esas formas.
  static GlossaryPicture? resolve(String? idea, {Set<String>? assets}) {
    if (idea == null) return null;
    final lower = idea.toLowerCase();
    if (lower.startsWith('motor')) {
      final motor = switch (lower) {
        _ when lower.contains('icono de naranjita') => const MotorPicture(MotorDrawing.naranjitaIcon),
        _ when lower.contains('sello de cuatro') => const MotorPicture(MotorDrawing.seal),
        _ when lower.contains('dos cubos') => const MotorPicture(MotorDrawing.bucketPair),
        _ when lower.contains('cubo de agua') => const MotorPicture(MotorDrawing.bucket),
        _ => null,
      };
      if (motor != null) return motor;
    }
    for (final m in _ref.allMatches(idea)) {
      final pic = AssetPicture(m[1] != null ? 'assets/images/kit/${m[1]}.webp' : 'assets/images/${m[2]}/${m[3]}.webp');
      if (assets == null || assets.contains(pic.pathFor(Gender.n))) return pic;
    }
    return null;
  }

  static final _ref = RegExp(r'kit/([a-z0-9*]+(?:-[a-z0-9*]+)*)|(\d\d-[a-z0-9-]+)/(IMG-\d{3})');
}

/// Una imagen del APK (pieza del kit o lámina de un capítulo).
class AssetPicture extends GlossaryPicture {
  const AssetPicture(this.path);

  /// Ruta del asset; un `*` se cambia por el género (`hands-jugador-*-sujeta`).
  final String path;

  String pathFor(Gender g) => path.replaceAll('*', g.name);

  /// Una lámina de capítulo (`<capítulo>/IMG-NNN`), no una pieza del kit.
  bool get isScene => !path.contains('/kit/');
}

/// Piezas que dibuja la app.
enum MotorDrawing { naranjitaIcon, seal, bucket, bucketPair }

class MotorPicture extends GlossaryPicture {
  const MotorPicture(this.drawing);

  final MotorDrawing drawing;
}

/// Una ficha del diccionario.
class GlossaryEntry {
  const GlossaryEntry({
    required this.term,
    required this.definition,
    required this.learnedAt,
    this.more = const [],
    this.picture,
    this.imageIdea,
    this.related,
  });

  final String term;
  final String definition;
  final LearnedAt learnedAt;
  final List<({LearnedAt at, String text})> more;

  /// Null: marcador gris (aún no hay dibujito).
  final GlossaryPicture? picture;
  final String? imageIdea;

  /// `related` del glosario: las relacionadas, a mano. Null: se buscan en el texto ([relatedWords]).
  final List<String>? related;

  /// Clave para ordenar y buscar: minúsculas y sin tildes (la ñ, después de la n).
  String get sortKey => foldForSearch(term);
}

/// Las relacionadas de la ficha (T-097), solo entre [words] (las aprendidas): las de `related` en su
/// orden o, si no hay, las otras palabras que salen en el texto de [w] (definición y `more`, con o
/// sin plural), en el orden de [words].
List<GlossaryEntry> relatedWords(GlossaryEntry w, List<GlossaryEntry> words) {
  final manual = w.related;
  if (manual != null) {
    return [for (final t in manual) ?words.where((o) => o.term.toLowerCase() == t.toLowerCase()).firstOrNull];
  }
  final text = foldForSearch([w.definition, ...w.more.map((m) => m.text)].join(' '));
  return [
    for (final o in words)
      if (o.term != w.term && _mentions(text, o.sortKey)) o,
  ];
}

bool _mentions(String text, String key) =>
    RegExp('(^|[^a-z0-9~])${RegExp.escape(key)}(e?s)?(?![a-z0-9~])').hasMatch(text);

/// Cuántas fichas de Palabras se apilan como mucho (las más viejas se olvidan).
const wordStackMax = 8;

/// Pila de fichas de Palabras (T-097): [term] se abre encima; si ya estaba en la pila, se vuelve a
/// ella quitando las de encima (no se duplica). Con null, se quita la última (Atrás).
void pushWordStack(List<String> stack, String? term) {
  if (term == null) {
    if (stack.isNotEmpty) stack.removeLast();
    return;
  }
  final i = stack.indexOf(term);
  if (i >= 0) {
    stack.removeRange(i + 1, stack.length);
    return;
  }
  stack.add(term);
  if (stack.length > wordStackMax) stack.removeAt(0);
}

/// Minúsculas sin tildes ni diéresis; la ñ pasa a "n~" para que vaya después de la n.
String foldForSearch(String s) {
  const from = 'áéíóúüàèìòù';
  const to = 'aeiouuaeiou';
  final b = StringBuffer();
  for (final ch in s.toLowerCase().split('')) {
    final i = from.indexOf(ch);
    b.write(ch == 'ñ' ? 'n~' : (i >= 0 ? to[i] : ch));
  }
  return b.toString();
}

/// El glosario del canon, listo para el diccionario.
class Glossary {
  const Glossary(this.entries);

  static const empty = Glossary([]);

  /// Solo los términos con `definition` y `learned_in`, en orden alfabético.
  final List<GlossaryEntry> entries;

  /// Lee glossary.yaml. [assets]: los del APK, para elegir un dibujito que exista.
  factory Glossary.parse(String yamlText, {Set<String>? assets}) {
    final doc = loadYaml(yamlText);
    final terms = doc is Map && doc['terms'] is List ? doc['terms'] as List : const [];
    final out = <GlossaryEntry>[];
    for (final t in terms) {
      if (t is! Map || t['term'] is! String || t['definition'] is! String) continue;
      final at = LearnedAt.parse(t['learned_in']);
      if (at == null) continue;
      final idea = t['image_idea'] is String ? t['image_idea'] as String : null;
      out.add(
        GlossaryEntry(
          term: t['term'] as String,
          definition: (t['definition'] as String).trim(),
          learnedAt: at,
          more: [
            for (final m in (t['more'] is List ? t['more'] as List : const []))
              if (m is Map && m['text'] is String)
                if (LearnedAt.parse(m['learned_in']) case final mAt?) (at: mAt, text: (m['text'] as String).trim()),
          ],
          picture: GlossaryPicture.resolve(idea, assets: assets),
          imageIdea: idea,
          related: t['related'] is List
              ? [
                  for (final r in t['related'] as List)
                    if (r is String) r,
                ]
              : null,
        ),
      );
    }
    out.sort((a, b) => a.sortKey.compareTo(b.sortKey));
    return Glossary(List.unmodifiable(out));
  }

  /// Las fichas ya aprendidas, con solo los `more` a los que se ha llegado.
  List<GlossaryEntry> learned(int currentChapter, Set<String> scenesHere) => [
    for (final e in entries)
      if (e.learnedAt.reached(currentChapter, scenesHere))
        GlossaryEntry(
          term: e.term,
          definition: e.definition,
          learnedAt: e.learnedAt,
          more: [
            for (final m in e.more)
              if (m.at.reached(currentChapter, scenesHere)) m,
          ],
          picture: e.picture,
          imageIdea: e.imageIdea,
          related: e.related,
        ),
  ];
}

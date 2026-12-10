// Ficha de una historia (`content/story.yaml`): fase 0 de la librería de apps (auditoría del 9 dic
// 2026, §6) y menú de inicio (specs/menu.md §3.6 y §7). Dart puro: el motor no importa la interfaz.

import 'package:yaml/yaml.dart';

import 'model.dart';

/// Id de la historia que trae el APK. Sus partidas son `save` y `answers`, como antes del menú.
const bundledStoryId = 'despierta';

/// Nombre del archivo de partida de [storyId] (menu.md §7).
String saveNameFor(String storyId) => storyId == bundledStoryId ? 'save' : 'save-$storyId';

/// Nombre del archivo de respuestas de los diagnósticos de [storyId].
String answersNameFor(String storyId) => storyId == bundledStoryId ? 'answers' : 'answers-$storyId';

/// Aviso aceptado: común a todas las historias.
const noticeName = 'notice';

/// La última historia elegida en Historias.
const chosenStoryName = 'story';

/// La historia de una partida guardada. Una partida sin `story` (de antes del menú) es de *Despierta*.
String storyOfSave(Map<String, Object?> json) => (json['story'] as String?) ?? bundledStoryId;

class StoryManifest {
  const StoryManifest({
    required this.id,
    required this.title,
    this.tagline = '',
    this.version = '0.0.0',
    this.schemaVersion = 1,
    this.language = 'es',
    this.finalChapter,
    this.chapters = const [],
    this.cover,
  });

  final String id;
  final String title;
  final String tagline;
  final String version;
  final int schemaVersion;
  final String language;

  /// Con este capítulo terminado, la historia sale como "Terminada". Null: nunca (ficha sin él).
  final int? finalChapter;

  /// Carpetas de los capítulos, en orden.
  final List<String> chapters;

  /// Portada sin partida y con la historia terminada (`carpeta/IMG-NNN`).
  final String? cover;

  /// Formatos de guion que entiende este motor.
  static const supportedSchema = 1;

  static StoryManifest parse(String yaml) {
    final m = loadYaml(yaml);
    if (m is! Map) throw const FormatException('story.yaml: se esperaba un mapa');
    final id = m['id'];
    final title = m['title'];
    if (id is! String || !RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$').hasMatch(id)) {
      throw const FormatException('story.yaml: id no válido');
    }
    if (title is! String) throw const FormatException('story.yaml: falta title');
    final schema = (m['schema_version'] as num?)?.toInt() ?? 1;
    if (schema > supportedSchema) throw FormatException('story.yaml: schema_version $schema es más nuevo');
    return StoryManifest(
      id: id,
      title: title,
      tagline: (m['tagline'] as String?)?.trim() ?? '',
      version: '${m['version'] ?? '0.0.0'}',
      schemaVersion: schema,
      language: (m['language'] as String?) ?? 'es',
      finalChapter: (m['final_chapter'] as num?)?.toInt(),
      chapters: [for (final c in (m['chapters'] as List? ?? const [])) '$c'],
      cover: m['cover'] as String?,
    );
  }
}

/// Lo que el menú necesita saber de una partida, sin arrancar el motor (menu.md §3.2 y §7).
class SavedProgress {
  const SavedProgress({
    required this.chapter,
    required this.sceneId,
    required this.gender,
    required this.seen,
    required this.ended,
    this.name,
  });

  final Chapter chapter;

  /// El nombre del jugador (de "Configura tu teléfono"), si ya lo dio.
  final String? name;
  final String sceneId;
  final Gender? gender;
  final Set<String> seen;
  final bool ended;

  /// **Hay partida** si ya se pasó la configuración del teléfono: hay género, o se vio alguna
  /// escena que no es la de configurar (menu.md §3.2).
  bool get exists {
    if (gender != null) return true;
    final setup = {
      for (final s in chapter.scenes)
        if (s.kind == 'setup') s.id,
    };
    return seen.any((s) => !setup.contains(s));
  }

  /// La historia está terminada: se cerró su capítulo final.
  bool finishedIn(StoryManifest story) => ended && story.finalChapter != null && chapter.number >= story.finalChapter!;

  /// Lee una partida guardada de [storyId] contra los capítulos cargados. Null si no es de esta
  /// historia o su capítulo no está en el APK.
  static SavedProgress? fromJson(Map<String, Object?>? j, List<Chapter> chapters, String storyId) {
    if (j == null || storyOfSave(j) != storyId) return null;
    try {
      final ch = chapters.where((c) => c.id == j['chapter']).firstOrNull;
      if (ch == null) return null;
      final g = j['gender'] as String?;
      return SavedProgress(
        chapter: ch,
        sceneId: (j['scene'] as String?) ?? ch.scenes.first.id,
        gender: g == null ? null : Gender.values.where((v) => v.name == g).firstOrNull,
        seen: {...(j['seen'] as List? ?? const []).cast<String>()},
        ended: (j['ended'] as bool?) ?? false,
        name: j['name'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Portada del menú (menu.md §3.4) como `carpeta/IMG-NNN`: la viñeta que anuncia [chapterNumber]
/// al final del anterior (la escena `comic` con `image` y `next: end`). Para el Prólogo, sin
/// partida o si no se encuentra, la portada de la ficha.
String? coverFor(StoryManifest story, List<Chapter> chapters, int? chapterNumber) {
  if (chapterNumber == null || chapterNumber <= 0) return story.cover;
  final prev = chapters.where((c) => c.number == chapterNumber - 1).firstOrNull;
  final scene = prev?.scenes.lastWhere(
    (s) => s.kind == 'comic' && s.image != null && s.next == 'end',
    orElse: () => prev.scenes.first,
  );
  if (prev == null || scene == null || scene.next != 'end' || scene.image == null) return story.cover;
  final img = scene.image!;
  return img.contains('/') ? img : '${prev.folder}/$img';
}

import 'model.dart';
import 'phone_state.dart';

/// Lo que se guarda de la partida. Se guarda al entrar en cada escena, así que al volver
/// a abrir la app se retoma al principio de la misma escena, con el mismo salto.
class GameState {
  GameState({
    required this.chapterId,
    required this.sceneId,
    required this.vars,
    this.momentId,
    this.name,
    this.gender,
    Set<String>? seen,
    this.ended = false,
    this.endLine,
    this.clock = '6:40',
    this.battery = 23,
    this.objectiveLine,
    PhoneState? phone,
  }) : seen = seen ?? <String>{},
       phone = phone ?? PhoneState();

  String chapterId;
  String sceneId;
  Map<String, int> vars;

  /// Momento actual del indicador (`salary:`). Null: aún no hay momento.
  String? momentId;
  String? name;
  Gender? gender;

  /// Escenas ya vistas en cualquier intento: muestran el botón Saltar.
  Set<String> seen;
  bool ended;

  /// Última línea mostrada antes de `end` (`escena/línea`): al retomar, el final se queda en esa
  /// pantalla del guion con su texto (el motor no pone pantalla de cierre propia).
  String? endLine;

  /// Hora y batería de la barra de estado (script.md §2.4). No corren solas.
  String clock;
  int battery;

  /// Línea (`escena/línea`) cuyo `objective` está a la vista (script.md §10). Se guarda la
  /// referencia, no el texto, para que siga el género si se cambia en Ajustes. Null: sin panel.
  String? objectiveLine;

  /// Apps instaladas y conversaciones.
  PhoneState phone;

  factory GameState.start(Chapter ch) => GameState(
    chapterId: ch.id,
    sceneId: ch.scenes.first.id,
    vars: Map.of(ch.initialState),
    clock: ch.initialClock,
    battery: ch.initialBattery,
    phone: PhoneState.initial(ch.phone),
  );

  GameState copy() => GameState(
    chapterId: chapterId,
    sceneId: sceneId,
    vars: Map.of(vars),
    momentId: momentId,
    name: name,
    gender: gender,
    seen: Set.of(seen),
    ended: ended,
    endLine: endLine,
    clock: clock,
    battery: battery,
    objectiveLine: objectiveLine,
    phone: phone.copy(),
  );

  Map<String, Object?> toJson() => {
    'v': 1,
    'chapter': chapterId,
    'scene': sceneId,
    'vars': vars,
    'moment': momentId,
    'name': name,
    'gender': gender?.name,
    'seen': seen.toList()..sort(),
    'ended': ended,
    'end_line': endLine,
    'clock': clock,
    'battery': battery,
    'objective': objectiveLine,
    'phone': phone.toJson(),
  };

  /// Devuelve null si el guardado no sirve para este capítulo (por ejemplo, la escena ya no existe).
  static GameState? fromJson(Map<String, Object?> j, Chapter ch) {
    try {
      if (j['chapter'] != ch.id) return null;
      final scene = j['scene'] as String;
      if (!ch.sceneIndex.containsKey(scene)) return null;
      final vars = Map.of(ch.initialState);
      (j['vars'] as Map).forEach((k, v) {
        if (vars.containsKey(k)) vars[k as String] = (v as num).toInt();
      });
      final moment = j['moment'] as String?;
      final g = j['gender'] as String?;
      final p = j['phone'] as Map?;
      return GameState(
        chapterId: ch.id,
        sceneId: scene,
        vars: vars,
        momentId: ch.salary?.momentIndex.containsKey(moment) == true ? moment : null,
        name: j['name'] as String?,
        gender: g == null ? null : Gender.values.byName(g),
        seen: {...(j['seen'] as List? ?? const []).cast<String>()},
        ended: (j['ended'] as bool?) ?? false,
        endLine: j['end_line'] as String?,
        clock: (j['clock'] as String?) ?? ch.initialClock,
        battery: (j['battery'] as num?)?.toInt() ?? ch.initialBattery,
        objectiveLine: _lineExists(ch, j['objective'] as String?) ? j['objective'] as String? : null,
        phone: p == null ? PhoneState.initial(ch.phone) : PhoneState.fromJson(p),
      );
    } catch (_) {
      return null;
    }
  }
}

bool _lineExists(Chapter ch, String? ref) {
  final p = ref?.split('/');
  if (p == null || p.length != 2) return false;
  return ch.sceneIndex[p[0]]?.lineIndex.containsKey(p[1]) ?? false;
}

/// Respuestas de las pruebas. Se guardan aparte de la partida: sin nombre, sin número
/// y sin identificador del dispositivo (spec del Prólogo §7.3). Nunca salen del teléfono.
class QuizRecords {
  QuizRecords([Map<String, QuizRecord>? sets]) : sets = sets ?? {};

  final Map<String, QuizRecord> sets;

  Map<String, Object?> toJson() => {
    'v': 1,
    'sets': {for (final e in sets.entries) e.key: e.value.toJson()},
  };

  static QuizRecords fromJson(Map<String, Object?> j) {
    try {
      final sets = (j['sets'] as Map).map(
        (k, v) => MapEntry(k as String, QuizRecord.fromJson((v as Map).cast<String, Object?>())),
      );
      return QuizRecords(sets);
    } catch (_) {
      return QuizRecords();
    }
  }
}

class QuizRecord {
  QuizRecord({required this.takenInChapter, Map<String, String>? answers, this.complete = false})
    : answers = answers ?? {};

  /// Capítulo en el que se hizo (si se deja para luego, la comparación lo tiene en cuenta).
  final int takenInChapter;
  final Map<String, String> answers;
  bool complete;

  Map<String, Object?> toJson() => {'chapter': takenInChapter, 'answers': answers, 'complete': complete};

  static QuizRecord fromJson(Map<String, Object?> j) => QuizRecord(
    takenInChapter: j['chapter'] as int,
    answers: (j['answers'] as Map).cast<String, String>(),
    complete: (j['complete'] as bool?) ?? false,
  );
}

// "La hoja" (`type: backup`, script.md §12.7, specs/03-twelve-words.md §5): copiar la semilla al
// papel, comprobar la copia y guardarla. Las palabras NO vienen del guion: son las de la semilla que
// acaba de crear Naranjita (las pasa el motor). Dart puro; la interfaz está en backup_view.dart.
// No se pierde nunca: una respuesta equivocada enseña su texto y se vuelve a elegir.

import 'dart:math';

import '../../bitcoin_apps/naranjita/wallet/bip39_english.dart';
import '../../engine/model.dart';

class BackupStoreOption {
  const BackupStoreOption(this.item, this.text, this.feedback, {this.correct = false});

  final String item;
  final GText text;
  final GText feedback;
  final bool correct;
}

class BackupSpec {
  const BackupSpec({
    required this.labels,
    required this.thoughts,
    required this.hints,
    this.short = false,
    this.background,
    this.screenshotAfter,
    this.screenshotThought,
    this.screenshotChoices = const [],
    this.screenshotBlocked,
    this.afterCapture = const [],
    this.afterContinue = const [],
    this.storeThought,
    this.storeOptions = const [],
  });

  /// `look_away`, `show`, `write`, `done_writing`, `no_capture`, `verify_title`, `verify_ask`,
  /// `verify_wrong` ({n}: la posición) y `verified`.
  final Map<String, GText> labels;

  /// `start`, `first`, `last` (y `torn` con `short`).
  final Map<String, GText> thoughts;

  /// `show`, `write`, `verify` (y `screenshot`, `store`).
  final Map<String, GText> hints;

  /// Copia corta (rehacerla): sin captura ni dónde guardarla; la hoja vieja se rompe.
  final bool short;
  final String? background;

  final int? screenshotAfter;
  final GText? screenshotThought;
  final List<GText> screenshotChoices;
  final GText? screenshotBlocked;
  final List<GText> afterCapture;
  final List<GText> afterContinue;

  final GText? storeThought;
  final List<BackupStoreOption> storeOptions;

  static BackupSpec parse(Map m) {
    Map<String, GText> texts(Object? raw) => {
      for (final e in ((raw as Map?) ?? {}).entries) '${e.key}': gtextOf(e.value)!,
    };
    List<GText> list(Object? raw) => [for (final t in ((raw as List?) ?? const [])) gtextOf(t)!];
    final sc = m['screenshot'] as Map?;
    final st = m['store'] as Map?;
    return BackupSpec(
      labels: texts(m['labels']),
      thoughts: texts(m['thoughts']),
      hints: texts(m['hints']),
      short: m['short'] == true,
      background: (m['images'] as Map?)?['background']?.toString(),
      screenshotAfter: (sc?['after'] as num?)?.toInt(),
      screenshotThought: gtextOf(sc?['thought']),
      screenshotChoices: list(sc?['choices']),
      screenshotBlocked: gtextOf(sc?['blocked']),
      afterCapture: list(sc?['after_capture']),
      afterContinue: list(sc?['after_continue']),
      storeThought: gtextOf(st?['thought']),
      storeOptions: [
        for (final o in ((st?['options'] as List?) ?? const []).cast<Map>())
          BackupStoreOption(
            '${o['item']}',
            gtextOf(o['text'])!,
            gtextOf(o['feedback'])!,
            correct: o['correct'] == true,
          ),
      ],
    );
  }
}

enum BackupStage { lookAway, writing, screenshot, allShown, verify, store, done }

/// Una pregunta de "Comprueba tu copia": la posición (1–12) y cuatro opciones.
class VerifyQuestion {
  const VerifyQuestion(this.position, this.options);

  final int position;
  final List<String> options;
}

/// Preguntas de comprobación: [count] posiciones al azar, cada una con la palabra buena y tres
/// palabras BIP-39 que no están en la semilla, barajadas.
List<VerifyQuestion> verifyQuestions(List<String> words, int count, Random rnd) {
  final positions = [for (var i = 1; i <= words.length; i++) i]..shuffle(rnd);
  return [
    for (final p in positions.take(count.clamp(1, words.length)))
      VerifyQuestion(p, () {
        final opts = <String>{words[p - 1]};
        while (opts.length < 4) {
          final w = bip39English[rnd.nextInt(bip39English.length)];
          if (!words.contains(w)) opts.add(w);
        }
        return opts.toList()..shuffle(rnd);
      }()),
  ];
}

class BackupGame {
  BackupGame(this.spec, this.words, {int verifyWords = 3, Random? random})
    : questions = verifyQuestions(words, verifyWords, random ?? Random()) {
    _think(spec.thoughts['start']);
  }

  final BackupSpec spec;

  /// Las 12 palabras de la semilla (del motor, no del guion).
  final List<String> words;
  final List<VerifyQuestion> questions;

  BackupStage stage = BackupStage.lookAway;

  /// Palabras ya escritas en la hoja (0–12). La siguiente que enseña el teléfono es la [written] + 1.
  int written = 0;

  /// Pensamientos por leer, en orden (se cierran con un toque).
  final List<GText> thoughts = [];

  /// Aviso del teléfono tras la captura bloqueada (`blocked`), mientras se leen sus pensamientos.
  bool blockedShown = false;

  /// Pregunta de comprobación en curso.
  int question = 0;

  /// Respuesta equivocada a la vista (`verify_wrong`, con la posición).
  int? wrongAt;

  /// La copia está comprobada (brillo naranja en el borde de la hoja).
  bool verified = false;

  /// El sitio elegido (bien) para la hoja.
  String? storedIn;

  bool finished = false;

  /// La hoja vieja ya está rota (copia corta).
  bool torn = false;

  void _think(GText? t) {
    if (t != null) thoughts.add(t);
  }

  /// Pensamiento a la vista (el primero de la cola).
  GText? get thought => thoughts.firstOrNull;

  /// Clave de `hints` del paso en curso.
  String? get hintKey => thought != null
      ? null
      : switch (stage) {
          BackupStage.lookAway => 'show',
          BackupStage.writing || BackupStage.allShown => 'write',
          BackupStage.screenshot => 'screenshot',
          BackupStage.verify => 'verify',
          BackupStage.store => 'store',
          BackupStage.done => null,
        };

  /// Toque: cierra el pensamiento a la vista. Al cerrar el último de un paso que termina, sigue.
  void tap() {
    if (thoughts.isEmpty) return;
    thoughts.removeAt(0);
    if (thoughts.isNotEmpty) return;
    blockedShown = false;
    if (stage == BackupStage.done && !finished) finished = true;
  }

  /// **Mostrar**: las palabras dejan de estar tapadas.
  void show() {
    if (thought != null || stage != BackupStage.lookAway) return;
    stage = BackupStage.writing;
  }

  /// **Escribir**: la palabra a la vista pasa a la hoja.
  void write() {
    if (thought != null || stage != BackupStage.writing || written >= words.length) return;
    written++;
    if (written == 1) _think(spec.thoughts['first']);
    if (written == words.length) {
      _think(spec.thoughts['last']);
      stage = BackupStage.allShown;
      return;
    }
    if (!spec.short && spec.screenshotAfter == written && spec.screenshotChoices.length == 2) {
      _think(spec.screenshotThought);
      stage = BackupStage.screenshot;
    }
  }

  /// La tentación de la captura: 0, **Hacer una captura** (nunca se hace: la pantalla la
  /// bloquea); 1, **Seguir escribiendo**.
  void chooseScreenshot(int option) {
    if (thought != null || stage != BackupStage.screenshot) return;
    if (option == 0) {
      blockedShown = true;
      for (final t in spec.afterCapture) {
        _think(t);
      }
      if (thoughts.isEmpty) blockedShown = false;
    } else {
      for (final t in spec.afterContinue) {
        _think(t);
      }
    }
    stage = BackupStage.writing;
  }

  /// **Ya las escribí**: el teléfono tapa las palabras y pregunta por la copia.
  void doneWriting() {
    if (thought != null || stage != BackupStage.allShown) return;
    stage = BackupStage.verify;
  }

  VerifyQuestion? get currentQuestion =>
      stage == BackupStage.verify && question < questions.length ? questions[question] : null;

  /// Respuesta a la pregunta de comprobación.
  void answer(String word) {
    final q = currentQuestion;
    if (thought != null || q == null) return;
    if (word != words[q.position - 1]) {
      wrongAt = q.position;
      return;
    }
    wrongAt = null;
    question++;
    if (question < questions.length) return;
    verified = true;
    if (spec.short) {
      // La hoja vieja, en pedacitos; la nueva va al libro.
      torn = true;
      _think(spec.thoughts['torn']);
      stage = BackupStage.done;
      if (thoughts.isEmpty) finished = true;
    } else {
      stage = BackupStage.store;
      _think(spec.storeThought);
    }
  }

  /// Dónde se guarda la hoja doblada. Solo la opción correcta cierra el minijuego.
  void store(int option) {
    if (thought != null || stage != BackupStage.store || option < 0 || option >= spec.storeOptions.length) return;
    final o = spec.storeOptions[option];
    _think(o.feedback);
    if (o.correct) {
      storedIn = o.item;
      stage = BackupStage.done;
    }
  }
}

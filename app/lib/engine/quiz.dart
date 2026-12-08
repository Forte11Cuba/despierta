import 'game_state.dart';
import 'model.dart';

/// Una pasada por un conjunto de preguntas: una por pantalla, en el orden del archivo.
/// Se usa desde una escena `quiz` y desde Ajustes (diagnóstico dejado para luego).
class QuizSession {
  QuizSession(this.set, this.record);

  final QuizSet set;
  final QuizRecord record;
  int index = 0;

  bool get finished => index >= set.questions.length;
  Question? get current => finished ? null : set.questions[index];

  /// Guarda la respuesta de la pregunta actual y pasa a la siguiente.
  /// No se dice si es correcta: el diagnóstico no muestra resultados.
  void answer(String optionId) {
    final q = current;
    if (q == null || !q.options.any((o) => o.id == optionId)) return;
    record.answers[q.id] = optionId;
    index++;
    if (finished) record.complete = true;
  }
}

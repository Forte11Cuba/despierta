import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../engine/game_state.dart';
import '../../engine/model.dart';
import '../../engine/quiz.dart';
import '../app_icons.dart';
import '../game_controller.dart';
import '../phone_shell.dart' show PhoneFrame;
import '../quiz_view.dart';
import '../theme.dart';
import '../ui_strings.dart';

/// Ajustes del teléfono: cómo habla el juego y el diagnóstico que se dejó para luego.
class SettingsApp extends StatelessWidget {
  const SettingsApp({super.key, required this.c});

  final GameController c;

  @override
  Widget build(BuildContext context) {
    final e = c.engine;
    final genderLine = e.chapter.scenes
        .where((s) => s.kind == 'setup')
        .expand((s) => s.lines)
        .where((l) => l.input == 'gender')
        .firstOrNull;
    // El diagnóstico se ofrece aquí si ya se propuso en la historia y no se terminó.
    final quizScene = e.chapter.scenes.where((s) => s.kind == 'quiz').firstOrNull;
    final quizSet = quizScene == null ? null : e.chapter.quizzes[quizScene.quiz];
    final pendingQuiz =
        quizSet != null && e.state.seen.contains(quizScene!.id) && e.quizRecords.sets[quizSet.id]?.complete != true;

    return Material(
      color: const Color(0xFF1C1F22),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          const Row(
            children: [
              AppIcon('settings', size: 32),
              SizedBox(width: 12),
              Text(
                UiStrings.settings,
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          if (genderLine != null && e.state.gender != null) ...[
            const SizedBox(height: 20),
            Text(genderLine.text?.resolve(Gender.n) ?? '', style: const TextStyle(color: Color(0xFFB4BABF))),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final g in Gender.values)
                  ChoiceChip(
                    label: Text(genderLine.options[g] ?? ''),
                    selected: e.state.gender == g,
                    onSelected: (_) => e.setGender(g),
                  ),
              ],
            ),
          ],
          if (pendingQuiz) ...[
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.assignment_outlined, color: DColors.orange),
              title: Text(e.text(quizSet.title), style: const TextStyle(color: Colors.white)),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => LaterQuiz(c: c, set: quizSet),
                ),
              ),
            ),
          ],
          if (kDebugMode) ...[
            const SizedBox(height: 16),
            // Solo en depuración: no es texto del juego.
            TextButton.icon(
              icon: const Icon(Icons.restart_alt),
              label: const Text('debug: nueva partida'),
              onPressed: e.newGame,
            ),
          ],
        ],
      ),
    );
  }
}

/// Diagnóstico hecho más tarde, desde Ajustes. Anota el capítulo en que se hizo.
class LaterQuiz extends StatefulWidget {
  const LaterQuiz({super.key, required this.c, required this.set});

  final GameController c;
  final QuizSet set;

  @override
  State<LaterQuiz> createState() => _LaterQuizState();
}

class _LaterQuizState extends State<LaterQuiz> {
  QuizSession? session;

  @override
  Widget build(BuildContext context) {
    final e = widget.c.engine;
    final s = session;
    return PhoneFrame(
      child: Scaffold(
        backgroundColor: const Color(0xFF2E3236),
        body: SafeArea(
          child: QuizView(
            set: widget.set,
            text: e.text,
            session: s,
            stage: s == null ? QuizStage.intro : (s.finished ? QuizStage.done : QuizStage.question),
            onStart: () {
              widget.c.glitch.fire(e.salto);
              setState(() => session = QuizSession(widget.set, QuizRecord(takenInChapter: e.chapter.number)));
            },
            onLater: () => Navigator.pop(context),
            onAnswer: (id) {
              setState(() => s!.answer(id));
              if (s!.finished) widget.c.saveQuiz(s.record, widget.set.id);
            },
            onDone: () => Navigator.pop(context),
          ),
        ),
      ),
    );
  }
}

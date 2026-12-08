import 'package:flutter/material.dart';

import '../engine/model.dart';
import '../engine/quiz.dart';
import 'theme.dart';

enum QuizStage { intro, question, done }

/// Interfaz del "fallo" para las pruebas: fondo gris, detalles naranjas.
/// No muestra la nota ni qué respuestas son correctas.
class QuizView extends StatelessWidget {
  const QuizView({
    super.key,
    required this.set,
    required this.stage,
    required this.text,
    this.session,
    this.onStart,
    this.onLater,
    this.onAnswer,
    this.onDone,
  });

  final QuizSet set;
  final QuizStage stage;
  final QuizSession? session;
  final String Function(GText) text;
  final VoidCallback? onStart;
  final VoidCallback? onLater;
  final void Function(String optionId)? onAnswer;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF2E3236),
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
      child: switch (stage) {
        QuizStage.intro => _intro(),
        QuizStage.question => _question(),
        QuizStage.done => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onDone,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_outline, color: DColors.orange, size: 40),
                const SizedBox(height: 14),
                Text(text(set.done), textAlign: TextAlign.center, style: _titleStyle),
                const SizedBox(height: 18),
                const Icon(Icons.keyboard_arrow_down, color: Color(0x88FFFFFF)),
              ],
            ),
          ),
        ),
      },
    );
  }

  static const _titleStyle = TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600);

  Widget _intro() => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Container(height: 3, width: 40, color: DColors.orange, margin: const EdgeInsets.only(bottom: 16)),
      ),
      Text(text(set.title), style: _titleStyle),
      if (set.subtitle != null) ...[
        const SizedBox(height: 8),
        Text(text(set.subtitle!), style: const TextStyle(color: Color(0xFFB4BABF), fontSize: 14.5)),
      ],
      const SizedBox(height: 32),
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: DColors.orange,
          foregroundColor: Colors.black,
          minimumSize: const Size.fromHeight(50),
        ),
        onPressed: onStart,
        child: Text(text(set.start)),
      ),
      const SizedBox(height: 10),
      if (onLater != null)
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(50),
            side: const BorderSide(color: Color(0xFF6A7177)),
          ),
          onPressed: onLater,
          child: Text(text(set.later)),
        ),
    ],
  );

  Widget _question() {
    final s = session!;
    final q = s.current!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var i = 0; i < set.questions.length; i++)
              Expanded(
                child: Container(
                  height: 3,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  color: i <= s.index ? DColors.orange : const Color(0xFF4A5056),
                ),
              ),
          ],
        ),
        const SizedBox(height: 28),
        Text(text(q.text), style: const TextStyle(color: Colors.white, fontSize: 18.5, height: 1.35)),
        const SizedBox(height: 24),
        Expanded(
          child: ListView(
            children: [
              for (final o in q.options)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OutlinedButton(
                    key: ValueKey('${q.id}-${o.id}'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: o.dontKnow ? const Color(0xFFB4BABF) : Colors.white,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      side: const BorderSide(color: Color(0xFF5A6167)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => onAnswer?.call(o.id),
                    child: Text(text(o.text), style: const TextStyle(fontSize: 15.5, height: 1.3)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

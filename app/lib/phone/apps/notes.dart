import 'package:flutter/material.dart';

import '../app_icons.dart';
import '../game_controller.dart';
import '../ui_strings.dart';
import 'settings.dart' show openLaterQuiz;
import 'words.dart';

/// "Mis notas": la misma lista que la libreta, con el aspecto de una app de notas del teléfono.
/// Cada objetivo cumplido lleva ✅ delante; el actual, nada. Abrirla no hace avanzar la historia.
/// Si quedó un diagnóstico para luego, sale arriba y se retoma desde aquí (T-024).
/// Cuando ya se ha aprendido alguna palabra, "Palabras" abre el diccionario (T-050).
class NotesApp extends StatelessWidget {
  const NotesApp({super.key, required this.c});

  final GameController c;

  @override
  Widget build(BuildContext context) {
    final e = c.engine;
    final words = c.learnedWords;
    if (e.notesWords && words.isNotEmpty) {
      return WordsPage(words: words, gender: e.gender, onBack: () => e.showNotesWords(false));
    }
    final pages = c.notebookPages.reversed.toList(); // El capítulo actual, arriba.
    final quiz = c.pendingDiagnostic;
    return Material(
      key: const ValueKey('notes-app'),
      color: const Color(0xFFF7F5EF),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          Row(
            children: [
              const AppIcon('notes', size: 32),
              const SizedBox(width: 10),
              Text(
                UiStrings.appNames['notes']!,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF2B2B2B)),
              ),
            ],
          ),
          if (quiz != null) ...[
            const SizedBox(height: 14),
            Card(
              color: Colors.white,
              elevation: 0,
              child: ListTile(
                key: const ValueKey('notes-diagnostic'),
                leading: const Icon(Icons.assignment_outlined, color: Color(0xFFB86E00)),
                title: Text(
                  c.engine.text(quiz.title),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
                ),
                trailing: const Icon(Icons.chevron_right, color: Color(0xFF6B6B6B)),
                onTap: () => openLaterQuiz(context, c, quiz),
              ),
            ),
          ],
          if (words.isNotEmpty) ...[
            const SizedBox(height: 14),
            Card(
              color: Colors.white,
              elevation: 0,
              child: ListTile(
                key: const ValueKey('notes-words'),
                leading: const Icon(Icons.menu_book_outlined, color: Color(0xFF6B6B6B)),
                title: const Text(
                  UiStrings.words,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
                ),
                subtitle: Text(
                  UiStrings.wordsCount(words.length),
                  style: const TextStyle(fontSize: 14, color: Color(0xFF6B6B6B)),
                ),
                trailing: const Icon(Icons.chevron_right, color: Color(0xFF6B6B6B)),
                onTap: () => e.showNotesWords(true),
              ),
            ),
          ],
          for (final p in pages) ...[
            const SizedBox(height: 18),
            Text(
              p.title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF6B6B6B)),
            ),
            const SizedBox(height: 6),
            Card(
              color: Colors.white,
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final i in p.items)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          i.done ? '✅ ${i.text}' : i.text,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.3,
                            color: i.done ? const Color(0xFF555555) : const Color(0xFF1A1A1A),
                            fontWeight: i.done ? FontWeight.w400 : FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

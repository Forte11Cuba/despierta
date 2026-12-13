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
/// Desde el capítulo 8, incluye la chuleta rápida de 6 pasos para usar la cajita.
class NotesApp extends StatefulWidget {
  const NotesApp({super.key, required this.c});

  final GameController c;

  @override
  State<NotesApp> createState() => _NotesAppState();
}

class _NotesAppState extends State<NotesApp> {
  bool _showCajitaGuide = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final e = c.engine;
    final words = c.learnedWords;
    if (e.notesWords && words.isNotEmpty) {
      return WordsPage(
        words: words,
        gender: e.gender,
        onBack: () => e.showNotesWords(false),
        openTerm: e.notesWord,
        onOpen: e.openNotesWord,
        chapterTitles: c.chapterTitles,
      );
    }
    final hasCajitaGuide =
        e.chapter.id.startsWith('08-') || e.chapter.id.startsWith('09-') || e.state.cajita?.mnemonic != null;
    if (_showCajitaGuide && hasCajitaGuide) {
      return _CajitaGuidePage(onBack: () => setState(() => _showCajitaGuide = false));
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
          if (hasCajitaGuide) ...[
            const SizedBox(height: 10),
            Card(
              color: Colors.white,
              elevation: 0,
              child: ListTile(
                key: const ValueKey('notes-cajita-guide'),
                leading: const Icon(Icons.key_outlined, color: Color(0xFFB86E00)),
                title: const Text(
                  UiStrings.notesCajitaGuideTitle,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
                ),
                subtitle: const Text(
                  UiStrings.notesCajitaGuideSubtitle,
                  style: TextStyle(fontSize: 14, color: Color(0xFF6B6B6B)),
                ),
                trailing: const Icon(Icons.chevron_right, color: Color(0xFF6B6B6B)),
                onTap: () => setState(() => _showCajitaGuide = true),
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

/// Chuleta rápida de 6 pasos para configurar y usar la cajita (almacenamiento en frío).
class _CajitaGuidePage extends StatelessWidget {
  const _CajitaGuidePage({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const ValueKey('notes-cajita-guide-page'),
      color: const Color(0xFFF7F5EF),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
            child: Row(
              children: [
                IconButton(
                  key: const ValueKey('notes-cajita-back'),
                  tooltip: UiStrings.back,
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
                  onPressed: onBack,
                ),
                const Expanded(
                  child: Text(
                    UiStrings.notesCajitaGuideTitle,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF2B2B2B)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                const Card(
                  color: Colors.white,
                  elevation: 0,
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          UiStrings.notesCajitaGuideIntro,
                          style: TextStyle(fontSize: 15, height: 1.35, color: Color(0xFF1A1A1A)),
                        ),
                        SizedBox(height: 10),
                        Text(
                          UiStrings.notesCajitaGuideFlow,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFB86E00),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                for (final (title, body) in UiStrings.notesCajitaGuideSteps) ...[
                  const SizedBox(height: 10),
                  Card(
                    color: Colors.white,
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            body,
                            style: const TextStyle(fontSize: 14.5, height: 1.35, color: Color(0xFF333333)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

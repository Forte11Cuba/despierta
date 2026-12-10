import 'package:flutter/material.dart';

import '../../engine/game_state.dart';
import '../../engine/model.dart';
import '../../engine/quiz.dart';
import '../../engine/story_engine.dart';
import '../app_icons.dart';
import '../guide_ring.dart';
import '../game_controller.dart';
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
    // La configuración y el diagnóstico pueden ser de un capítulo anterior (el Prólogo).
    final played = c.playedChapters;
    final genderLine = played
        .expand((ch) => ch.scenes)
        .where((s) => s.kind == 'setup')
        .expand((s) => s.lines)
        .where((l) => l.input == 'gender')
        .firstOrNull;
    // El diagnóstico se ofrece aquí si ya se propuso en la historia y no se terminó.
    final quizSet = c.pendingDiagnostic;
    // Capítulo 7 (script.md §2.14): Seguridad › Bloqueo de pantalla.
    if (e.settingsPage != null) return _Security(e: e);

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
          if (quizSet != null) ...[
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.assignment_outlined, color: DColors.orange),
              title: Text(e.text(quizSet.title), style: const TextStyle(color: Colors.white)),
              onTap: () => openLaterQuiz(context, c, quizSet),
            ),
          ],
          const SizedBox(height: 12),
          GuideRing(
            active: e.guideScreenLock,
            shape: BoxShape.rectangle,
            radius: 10,
            child: ListTile(
              key: const ValueKey('settings-security'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: const Icon(Icons.security, color: Color(0xFFB4BABF)),
              title: const Text(UiStrings.security, style: TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.chevron_right, color: Color(0xFF7D848B)),
              onTap: () => e.settingsGo('security'),
            ),
          ),
          // Los botones de depuración se mudaron a Ajustes del menú (specs/menu.md §3.9).
        ],
      ),
    );
  }
}

/// Seguridad › Bloqueo de pantalla › PIN (script.md §2.14): seis puntos y un teclado con las
/// teclas en blanco; cada toque rellena un punto y no se ve ninguna cifra. El motor no guarda el PIN.
class _Security extends StatelessWidget {
  const _Security({required this.e});

  final StoryEngine e;

  @override
  Widget build(BuildContext context) {
    final page = e.settingsPage;
    const fg = Colors.white;
    Widget header(String title) => Row(
      children: [
        IconButton(
          key: const ValueKey('settings-back'),
          tooltip: UiStrings.back,
          icon: const Icon(Icons.arrow_back, color: fg),
          onPressed: e.goBack,
        ),
        Text(
          title,
          style: const TextStyle(color: fg, fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ],
    );
    final Widget body;
    switch (page) {
      case 'security':
        body = ListView(
          padding: const EdgeInsets.fromLTRB(8, 12, 16, 24),
          children: [
            header(UiStrings.security),
            const SizedBox(height: 12),
            GuideRing(
              active: e.guideScreenLock,
              shape: BoxShape.rectangle,
              radius: 10,
              child: ListTile(
                key: const ValueKey('settings-screen-lock'),
                title: const Text(UiStrings.screenLock, style: TextStyle(color: fg)),
                subtitle: Text(
                  e.pinSet ? UiStrings.lockPin : UiStrings.lockNone,
                  key: const ValueKey('settings-lock-state'),
                  style: const TextStyle(color: Color(0xFFB4BABF)),
                ),
                onTap: () => e.settingsGo('lock'),
              ),
            ),
          ],
        );
      case 'lock':
        body = ListView(
          padding: const EdgeInsets.fromLTRB(8, 12, 16, 24),
          children: [
            header(UiStrings.screenLock),
            const SizedBox(height: 12),
            ListTile(
              key: const ValueKey('settings-lock-none'),
              title: const Text(UiStrings.lockNone, style: TextStyle(color: fg)),
              trailing: e.pinSet ? null : const Icon(Icons.check, color: DColors.orange),
              onTap: e.pinNone,
            ),
            GuideRing(
              active: e.guideScreenLock,
              shape: BoxShape.rectangle,
              radius: 10,
              child: ListTile(
                key: const ValueKey('settings-lock-pin'),
                title: const Text(UiStrings.lockPin, style: TextStyle(color: fg)),
                trailing: e.pinSet ? const Icon(Icons.check, color: DColors.orange) : null,
                onTap: () => e.settingsGo('pin1'),
              ),
            ),
          ],
        );
      default:
        body = Column(
          children: [
            Align(alignment: Alignment.centerLeft, child: header(UiStrings.lockPin)),
            const Spacer(),
            Text(
              page == 'pin2' ? UiStrings.pinRepeat : UiStrings.pinNew,
              key: ValueKey('pin-title-$page'),
              style: const TextStyle(color: fg, fontSize: 18),
            ),
            const SizedBox(height: 18),
            PinDots(filled: e.pinDots),
            const Spacer(),
            PinPad(onTap: e.pinTap),
            const SizedBox(height: 20),
          ],
        );
    }
    return Material(color: const Color(0xFF1C1F22), child: body);
  }
}

/// Seis puntos: los rellenos, blancos.
class PinDots extends StatelessWidget {
  const PinDots({super.key, required this.filled, this.color = Colors.white});

  final int filled;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: ValueKey('pin-dots-$filled'),
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 6; i++)
          Container(
            width: 14,
            height: 14,
            margin: const EdgeInsets.symmetric(horizontal: 7),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < filled ? color : Colors.transparent,
              border: Border.all(color: color, width: 1.6),
            ),
          ),
      ],
    );
  }
}

/// El teclado del PIN con las teclas en blanco (así nadie teclea un PIN real).
class PinPad extends StatelessWidget {
  const PinPad({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < 4; r++)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var k = 0; k < 3; k++)
                if (r == 3 && k != 1)
                  const SizedBox(width: 76, height: 60)
                else
                  Semantics(
                    button: true,
                    label: UiStrings.pinKey,
                    excludeSemantics: true,
                    child: GestureDetector(
                      key: ValueKey('pin-key-${r * 3 + k}'),
                      onTap: onTap,
                      child: Container(
                        width: 60,
                        height: 52,
                        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF30353A),
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
      ],
    );
  }
}

/// Abre el diagnóstico aplazado (desde Ajustes, "Mis notas" o la libreta), en el navegador del
/// teléfono (PhoneNavigator).
Future<void> openLaterQuiz(BuildContext context, GameController c, QuizSet set) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => LaterQuiz(c: c, set: set),
  ),
);

/// Diagnóstico hecho más tarde, desde Ajustes, "Mis notas" o la libreta. Anota el capítulo en que
/// se hizo.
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
    // Se abre en el navegador del teléfono (PhoneNavigator): ya está dentro de su marco.
    return Scaffold(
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
    );
  }
}

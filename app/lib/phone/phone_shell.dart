import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../bitcoin_apps/naranjita/naranjita_app.dart';
import '../engine/model.dart';
import '../engine/story_engine.dart';
import '../minigames/barter/barter_game.dart';
import '../minigames/barter/barter_view.dart';
import '../minigames/auction/auction_game.dart';
import '../minigames/auction/auction_view.dart';
import 'apps/copy_app.dart';
import 'apps/notes.dart';
import 'notebook.dart';
import 'app_icons.dart';
import 'apps/apklisto.dart';
import 'apps/chat.dart';
import 'apps/home.dart';
import 'apps/lockscreen.dart';
import 'apps/settings.dart';
import 'apps/tuzona.dart';
import 'comic_view.dart';
import 'effects.dart';
import 'game_controller.dart';
import 'guide_ring.dart';
import 'hint_layer.dart';
import 'hud.dart';
import 'quiz_view.dart';
import 'setup_screen.dart';
import 'theme.dart';
import 'ui_strings.dart';

/// Atrás se resalta con el aro naranja que late (sin texto ni animación pesada) mientras el guion espera que el jugador vuelva al
/// inicio para abrir otra app. Decisión de la persona (8 de diciembre de 2026).
const highlightBackWhenAwaitingApp = true;

/// Pantallas que muestran la narración (`system`) en un recuadro encima.
const _captionScreens = {'home', 'apklisto', 'settings', 'naranjita', 'notes'};

/// El teléfono del juego. En pantallas anchas (Linux) se dibuja con forma de teléfono.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 600) return child;
        return ColoredBox(
          color: const Color(0xFF0B0C0D),
          child: Center(
            child: AspectRatio(
              aspectRatio: 9 / 19.5,
              child: ClipRRect(borderRadius: BorderRadius.circular(22), child: child),
            ),
          ),
        );
      },
    );
  }
}

class PhoneShell extends StatelessWidget {
  const PhoneShell({super.key, required this.c});

  final GameController c;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final e = c.engine;
        // En las preguntas no se muestra: taparía el enunciado.
        final hudMode = const [Phase.ended, Phase.quiz, Phase.quizDone].contains(e.phase) ? null : e.hud;
        final choices = e.choices;
        final dark = e.phase != Phase.setup;
        final caption = e.phase == Phase.story && _captionScreens.contains(e.screenApp) ? e.caption : null;
        final objective = e.objective;
        // El indicador y Saltar van debajo del panel de objetivos: nunca lo tapan ni los tapa.
        final top = 34.0 + (objective == null ? 0 : ObjectivePanel.height);
        final phoneThought = e.scene.kind == 'phone' ? e.thought : null;

        return PopScope(
          // El gesto o la tecla Atrás de Android hacen lo mismo que el botón Atrás.
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) e.goBack();
          },
          child: Scaffold(
            backgroundColor: DColors.ink,
            resizeToAvoidBottomInset: true,
            body: SafeArea(
              child: Stack(
                children: [
                  Column(
                    children: [
                      _StatusBar(
                        dark: dark,
                        clock: e.scene.kind == 'phone' && e.phase == Phase.story ? e.clock : null,
                        battery: e.battery,
                      ),
                      ObjectivePanel(text: objective, onTap: () => openNotebook(context, c)),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: e.waitsForTap ? e.advance : (c.canContinue ? c.continueToNext : null),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _content(context),
                              if (e.phase == Phase.story)
                                Positioned.fill(
                                  child: HintLayer(
                                    hint: e.hint,
                                    hintKey: e.hintKey,
                                    shown: c.hintShown,
                                    atTop: e.scene.kind == 'comic',
                                  ),
                                ),
                              if (caption != null)
                                Positioned(
                                  left: 12,
                                  right: 12,
                                  bottom: 16,
                                  child: CaptionBox(caption, tapHint: e.waitsForTap),
                                ),
                              // Pensamiento (script.md §11): nube encima de la pantalla, no es un
                              // mensaje. El toque pasa a través y lo cierra, como cualquier línea.
                              if (phoneThought != null)
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: ColoredBox(
                                      color: const Color(0x66000000),
                                      child: Center(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 24),
                                          child: ThoughtCloud(phoneThought, tapHint: e.waitsForTap),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (choices != null)
                        _Choices(
                          choices: choices,
                          onChoose: e.choose,
                          dark: e.scene.kind == 'comic' || e.screenApp == 'susurro',
                        ),
                      if (e.canGoBack)
                        _NavBar(onBack: e.goBack, highlighted: highlightBackWhenAwaitingApp && e.suggestsBack),
                    ],
                  ),
                  if (e.canSkip)
                    Positioned(
                      top: top,
                      left: 8,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xB3101214),
                          foregroundColor: Colors.white,
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: e.skipScene,
                        child: const Text(UiStrings.skip),
                      ),
                    ),
                  if (hudMode == 'salary')
                    Positioned(
                      top: top,
                      right: 8,
                      child: SalaryHud(hud: c.hud, text: e.text, center: false),
                    ),
                  if (hudMode == 'salary_center')
                    Positioned.fill(
                      top: 30,
                      child: IgnorePointer(
                        child: Center(
                          child: SalaryHud(hud: c.hud, text: e.text, center: true),
                        ),
                      ),
                    ),
                  if (e.banner != null)
                    Positioned(
                      top: 30,
                      left: 8,
                      right: 8,
                      child: _Banner(banner: e.banner!, onTap: e.tapBanner),
                    ),
                  Positioned.fill(child: GlitchOverlay(controller: c.glitch)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _content(BuildContext context) {
    final e = c.engine;
    switch (e.phase) {
      case Phase.setup:
        return SetupScreen(key: ValueKey(e.currentLine?.id), engine: e);
      case Phase.quizIntro:
        return QuizView(
          set: e.quizSet!,
          stage: QuizStage.intro,
          text: e.text,
          onStart: e.quizStart,
          onLater: e.quizLater,
        );
      case Phase.quiz:
        return QuizView(
          set: e.quizSet!,
          stage: QuizStage.question,
          text: e.text,
          session: e.quizSession,
          onAnswer: e.quizAnswer,
        );
      case Phase.quizDone:
        return QuizView(set: e.quizSet!, stage: QuizStage.done, text: e.text, onDone: e.advance);
      case Phase.ended:
        return Stack(
          fit: StackFit.expand,
          children: [
            EndView(scene: e.scene, text: e.endText, folder: e.chapter.folder, tapHint: c.canContinue),
            if (kDebugMode)
              // Solo en depuración: no es texto del juego.
              Positioned(
                top: 8,
                left: 8,
                child: TextButton(onPressed: c.newGame, child: const Text('debug: nueva partida')),
              ),
          ],
        );
      case Phase.story:
        if (e.scene.kind == 'comic') return ComicView(key: ValueKey('comic-${e.scene.id}'), c: c);
        final mg = e.minigame;
        if (mg is BarterSpec) {
          return BarterView(
            key: ValueKey('barter-${e.scene.id}'),
            spec: mg,
            text: e.text,
            background: e.scene.image,
            folder: e.chapter.folder,
            onComplete: e.completeMinigame,
          );
        }
        if (mg is AuctionSpec) {
          return AuctionView(
            key: ValueKey('auction-${e.scene.id}'),
            spec: mg,
            text: e.text,
            onComplete: e.completeMinigame,
          );
        }
        final copy = e.screenApp == null ? null : e.chapter.phone.copy(e.screenApp!);
        if (copy != null) return CopyAppScreen(copy: copy);
        final wallet = e.naranjita;
        if (e.screenApp == 'naranjita' && wallet != null) {
          return NaranjitaApp(
            key: const ValueKey('naranjita-app'),
            wallet: wallet,
            version: e.chapter.naranjitaVersion ?? '1.0',
            onStart: e.naranjitaStart,
            onCopy: (a) {
              e.copyAddress();
              Clipboard.setData(ClipboardData(text: a));
            },
            guideReceive: e.awaits(AwaitKind.copyAddress),
            guideCopy: e.awaits(AwaitKind.copyAddress),
          );
        }
        return switch (e.screenApp) {
          'lockscreen' => LockscreenApp(engine: e),
          'home' => HomeScreen(engine: e),
          'apklisto' => ApklistoApp(key: const ValueKey('apklisto'), engine: e),
          'settings' => SettingsApp(c: c),
          'notes' => NotesApp(c: c),
          'tuzona' => TuZonaApp(engine: e, hintShown: c.hintShown),
          final app? when chatApps.contains(app) => ChatApp(key: ValueKey(app), engine: e, app: app),
          // App sin pantalla todavía: vacía, nunca un id interno.
          _ => const ColoredBox(color: DColors.ink),
        };
    }
  }
}

/// Barra de estado (script.md §2.4): hora y batería de la escena, en las escenas `phone`.
class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.dark, required this.clock, required this.battery});

  final bool dark;

  /// Null fuera del teléfono (viñetas, configuración, pruebas): solo los iconos.
  final String? clock;
  final int battery;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? const Color(0xCCFFFFFF) : const Color(0xFF3A4046);
    return Container(
      height: 28,
      color: dark ? Colors.black : const Color(0xFFF4F5F6),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          if (clock != null) ...[
            Text(
              clock!,
              key: const ValueKey('status-clock'),
              style: TextStyle(color: fg, fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 8),
          ],
          Icon(Icons.signal_cellular_off, size: 14, color: fg),
          const SizedBox(width: 4),
          Icon(Icons.wifi_off, size: 14, color: fg),
          const Spacer(),
          if (clock != null) ...[
            Icon(batteryIcon(battery), size: 16, color: fg),
            const SizedBox(width: 2),
            Text(
              UiStrings.battery(battery),
              key: const ValueKey('status-battery'),
              style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ] else
            Icon(Icons.battery_2_bar, size: 16, color: fg),
        ],
      ),
    );
  }
}

/// Barra de navegación, como en Android: solo Atrás (de una conversación a la lista; de ahí, al inicio).
class _NavBar extends StatelessWidget {
  const _NavBar({required this.onBack, required this.highlighted});

  final VoidCallback onBack;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      height: 44,
      alignment: Alignment.center,
      child: GuideRing(
        active: highlighted,
        fill: true,
        strokeWidth: 1.5,
        padding: const EdgeInsets.all(2),
        child: IconButton(
          key: const ValueKey('nav-back'),
          tooltip: UiStrings.back,
          visualDensity: VisualDensity.compact,
          icon: Icon(Icons.arrow_back_ios_new, size: 18, color: highlighted ? DColors.orange : const Color(0xB3FFFFFF)),
          onPressed: onBack,
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.banner, required this.onTap});

  final NotificationBanner banner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(banner),
      tween: Tween(begin: -1, end: 0),
      duration: const Duration(milliseconds: 220),
      builder: (context, v, child) => FractionalTranslation(translation: Offset(0, v), child: child),
      child: Material(
        color: const Color(0xF2FAFAFA),
        elevation: 6,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppIcon(banner.app, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(banner.sender, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(banner.text, style: const TextStyle(fontSize: 14.5, height: 1.25)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({required this.choices, required this.onChoose, required this.dark});

  final List<String> choices;
  final void Function(int) onChoose;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: dark ? DColors.susBar : DColors.tvtBg,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < choices.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: dark ? DColors.susText : DColors.tvtRedDark,
                  side: BorderSide(color: dark ? const Color(0xFF4A5056) : DColors.tvtRed),
                  minimumSize: const Size.fromHeight(46),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                ),
                onPressed: () => onChoose(i),
                child: Text(choices[i], style: const TextStyle(fontSize: 15.5)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Panel de objetivos (script.md §10): una línea arriba, debajo de la barra de estado, con un
/// icono discreto. Al cambiar, el anterior se tacha un instante y entra el nuevo. No es naranja
/// (el naranja es de Faro y de las guías) ni es una pista. Con [text] null, se oculta.
class ObjectivePanel extends StatefulWidget {
  const ObjectivePanel({super.key, required this.text, this.onTap});

  static const height = 30.0;

  final String? text;

  /// Tocar el panel abre la libreta de objetivos.
  final VoidCallback? onTap;

  @override
  State<ObjectivePanel> createState() => _ObjectivePanelState();
}

class _ObjectivePanelState extends State<ObjectivePanel> with SingleTickerProviderStateMixin {
  /// Objetivo anterior, tachado mientras dura [_strike].
  String? _old;
  late final _strike = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() => _old = null);
    });

  @override
  void didUpdateWidget(ObjectivePanel old) {
    super.didUpdateWidget(old);
    if (old.text != null && widget.text != null && old.text != widget.text) {
      final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (!still) {
        _old = old.text;
        _strike.forward(from: 0);
      }
    } else if (widget.text == null) {
      _old = null;
      _strike.stop();
    }
  }

  @override
  void dispose() {
    _strike.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.text;
    if (t == null) return const SizedBox.shrink();
    final striking = _old != null;
    final shown = striking ? _old! : t;
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        key: const ValueKey('objective-panel'),
        height: ObjectivePanel.height,
        color: const Color(0xFF1E2226),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            const Icon(Icons.flag_outlined, size: 15, color: Color(0xFF9AA3AB)),
            const SizedBox(width: 8),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  shown,
                  key: ValueKey('objective-$shown-$striking'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: striking ? const Color(0xFF7D848B) : const Color(0xFFE2E5E8),
                    fontSize: 13,
                    decoration: striking ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

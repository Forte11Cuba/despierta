import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../bitcoin_apps/naranjita/features.dart';
import '../bitcoin_apps/naranjita/naranjita_app.dart';
import '../bitcoin_apps/naranjita/onchain/onchain_screens.dart' show NjV15Actions;
import '../engine/model.dart';
import '../engine/story_engine.dart';
import '../minigames/barter/barter_game.dart';
import '../minigames/barter/barter_view.dart';
import '../minigames/auction/auction_game.dart';
import '../minigames/auction/auction_rope_view.dart';
import '../minigames/auction/auction_view.dart';
import '../bitcoin_apps/naranjita/naranjita_backup.dart' show Nj12Actions;
import '../bitcoin_apps/naranjita/lightning/ln_screens.dart' show NjLnActions;
import '../bitcoin_apps/naranjita/lightning/ln_address_screens.dart' show NjLnAddressActions;
import '../bitcoin_apps/maranon/maranon_app.dart';
import '../minigames/blackout/blackout_game.dart';
import '../minigames/blackout/blackout_view.dart';
import '../minigames/channel/channel_game.dart';
import '../minigames/vouchers/vouchers_game.dart';
import '../minigames/vouchers/vouchers_view.dart';
import '../minigames/vouchers/envelope_view.dart';
import '../minigames/channel/channel_view.dart';
import '../minigames/route/route_game.dart';
import '../minigames/route/route_view.dart';
import '../minigames/backup/backup_game.dart';
import '../minigames/backup/backup_view.dart';
import '../minigames/dice/dice_game.dart';
import '../minigames/dice/dice_view.dart';
import '../minigames/ledger/ledger_game.dart';
import '../minigames/ledger/ledger_view.dart';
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
import 'secure_screen.dart';
import '../minigames/table/table_stage.dart' show TablePaper, TableInk, hand;
import 'setup_screen.dart';
import 'share_sheet.dart';
import 'apps/barter_chat_view.dart' show SignAvatar;
import 'apps/tuzona_details.dart';
import '../engine/tuzona_state.dart' show time12, tzAmount;
import '../bitcoin_apps/mostron/mostron_app.dart';
import '../minigames/escrow/escrow_game.dart';
import '../minigames/escrow/escrow_view.dart';
import '../minigames/dispute/dispute_game.dart';
import '../minigames/dispute/dispute_view.dart';
import '../minigames/hooks/hooks_game.dart';
import '../minigames/hooks/hooks_view.dart';
import '../minigames/apk_check/apk_check_game.dart';
import '../minigames/apk_check/apk_check_view.dart';
import '../menu/real_apps_page.dart';
import '../minigames/fortress/fortress_specs.dart';
import '../minigames/fortress/hw_setup_view.dart';
import '../minigames/fortress/hw_temporal_view.dart';
import '../minigames/fortress/mempool_view.dart';
import '../minigames/fortress/plate_view.dart';
import '../minigames/fortress/sign_view.dart';
import '../minigames/lighthouse/hw_restore_view.dart';
import '../minigames/lighthouse/lighthouse_specs.dart';
import '../minigames/lighthouse/luggage_view.dart';
import 'apps/balsa.dart';
import 'end_card_view.dart';
import 'theme.dart';
import 'ui_strings.dart';

/// Atrás se resalta con el aro naranja que late (sin texto ni animación pesada) mientras el guion espera que el jugador vuelva al
/// inicio para abrir otra app. Decisión de la persona (8 de diciembre de 2026).
const highlightBackWhenAwaitingApp = true;

/// Pantallas que muestran la narración (`system`) en un recuadro encima.
const _captionScreens = {'home', 'apklisto', 'settings', 'naranjita', 'notes'};

/// El teléfono del juego. En pantallas anchas (Linux) se dibuja con forma de teléfono.
/// La pastilla del botón de menú: oscura y con borde, para que no parezca de ninguna app del teléfono.
final _menuPill = BoxDecoration(
  color: const Color(0xCC101214),
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: const Color(0xB3FFFFFF)),
);

/// Lleva el botón de menú hasta la barra de estado del teléfono (solo en pantallas estrechas).
class _MenuScope extends InheritedWidget {
  const _MenuScope({required this.onMenu, required super.child});

  final VoidCallback? onMenu;

  static VoidCallback? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_MenuScope>()?.onMenu;

  @override
  bool updateShouldNotify(_MenuScope old) => old.onMenu != onMenu;
}

class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child, this.onMenu, this.sheet, this.cajita});

  final Widget child;

  /// "Tu hoja" (las 12 palabras a mano): fuera del marco, como un papel en la mesa. Null: no se ve.
  final List<String>? sheet;

  /// Capítulo 8: la cajita junto al teléfono (plano "teléfono + cajita", specs/08-the-fortress.md §8.1).
  final Widget? cajita;

  /// Vuelve al menú de inicio (fuera del teléfono simulado, specs/menu.md §3.10). En pantallas
  /// anchas, tres rayas con la palabra "Menú" junto al marco; en un teléfono de verdad, unas
  /// pequeñas a la izquierda de la barra de estado, que es del sistema y no de ninguna app.
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final narrow = c.maxWidth < 600;
        // Fuera del teléfono simulado: una pastilla oscura con borde (ninguna app del teléfono la
        // usa), con la palabra "Menú" junto al marco.
        final info = onMenu == null || narrow
            ? null
            : Material(
                type: MaterialType.transparency,
                child: Semantics(
                  button: true,
                  label: UiStrings.menuButton,
                  excludeSemantics: true,
                  child: Tooltip(
                    message: UiStrings.menuButton,
                    child: GestureDetector(
                      key: const ValueKey('menu-button'),
                      behavior: HitTestBehavior.opaque,
                      onTap: onMenu,
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: _menuPill,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.menu, color: Colors.white, size: 20),
                            SizedBox(width: 8),
                            Text(
                              UiStrings.menuButton,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
        final words = sheet;
        final device = cajita;
        if (c.maxWidth < 600) {
          // El teléfono se encoge un poco y la hoja o la cajita ocupan el borde de abajo, siempre
          // con la misma estructura para que el teléfono no se vuelva a montar.
          final phone = Column(
            children: [
              Expanded(child: child),
              if (device != null)
                Container(
                  width: double.infinity,
                  color: const Color(0xFF0B0C0D),
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                  alignment: Alignment.center,
                  child: device,
                ),
              if (words != null)
                SizedBox(
                  height: c.maxHeight * 0.2,
                  child: YourSheet(words: words),
                ),
            ],
          );
          // Las tres rayas las dibuja la barra de estado, a la izquierda.
          return _MenuScope(onMenu: onMenu, child: phone);
        }
        return ColoredBox(
          color: const Color(0xFF0B0C0D),
          child: Stack(
            children: [
              // El teléfono arriba y "Tu hoja" debajo, o la cajita al lado en pantallas anchas
              // (siempre la misma estructura: el teléfono no se vuelve a montar).
              Column(
                children: [
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: 9 / 19.5,
                              child: ClipRRect(borderRadius: BorderRadius.circular(22), child: child),
                            ),
                          ),
                        ),
                        if (device != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 20),
                            child: Center(child: device),
                          ),
                      ],
                    ),
                  ),
                  if (words != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 12),
                      child: SizedBox(
                        width: 380,
                        height: c.maxHeight * 0.24,
                        child: YourSheet(words: words),
                      ),
                    ),
                ],
              ),
              // Arriba a la izquierda, fuera del marco del teléfono.
              if (info != null) Positioned(top: 16, left: 16, child: info),
            ],
          ),
        );
      },
    );
  }
}

/// En un chat, el mensaje siguiente llega solo tras una pausa ([StoryEngine.autoAdvanceIn]). El
/// temporizador vive con la pantalla: se cancela al cerrarla.
class IncomingMessages extends StatefulWidget {
  const IncomingMessages({super.key, required this.c, required this.child});

  final GameController c;
  final Widget child;

  @override
  State<IncomingMessages> createState() => _IncomingMessagesState();
}

class _IncomingMessagesState extends State<IncomingMessages> {
  Timer? _timer;
  String? _key;
  double _textScale = 1;

  @override
  void initState() {
    super.initState();
    widget.c.addListener(_watch);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Escala de la letra del sistema, medida sobre el cuerpo de los chats (14 px): con la letra
    // grande los mensajes tardan más en llegar solos.
    _textScale = (MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling).scale(14) / 14;
    _watch();
  }

  @override
  void dispose() {
    widget.c.removeListener(_watch);
    _timer?.cancel();
    super.dispose();
  }

  void _watch() {
    final e = widget.c.engine;
    final pause = e.autoAdvanceIn;
    final key = pause == null ? null : '${identityHashCode(e)}/${e.lineKey}';
    if (key == _key) return;
    _timer?.cancel();
    _key = key;
    if (pause == null) return;
    _timer = Timer(StoryEngine.scaleIncomingPause(pause, _textScale), () {
      _key = null;
      final now = widget.c.engine;
      if (identical(now, e) && '${identityHashCode(now)}/${now.lineKey}' == key && now.autoAdvanceIn != null) {
        now.advance();
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class PhoneShell extends StatelessWidget {
  const PhoneShell({super.key, required this.c});

  final GameController c;

  @override
  Widget build(BuildContext context) {
    return IncomingMessages(c: c, child: _shell());
  }

  Widget _shell() {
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
        // Barra de navegación (Atrás y "?") en todas las escenas del teléfono.
        final phoneNav = e.phase == Phase.story && e.scene.kind == 'phone';
        final clock = phoneNav ? e.clock : null;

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
                        offline: e.offline,
                        clock: clock,
                        battery: e.battery,
                        hud: hudMode == 'salary',
                      ),
                      ObjectivePanel(text: objective, onTap: () => openNotebook(context, c)),
                      if (e.banner != null) const SizedBox(height: 68),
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
                                    hint: e.hint ?? e.fallbackHint,
                                    autoOpen: e.hint != null,
                                    hintKey: e.hintKey,
                                    shown: c.hintShown,
                                    // En Recuperar, arriba: abajo está el teclado.
                                    atTop:
                                        e.scene.kind == 'comic' ||
                                        (e.screenApp == 'naranjita' && e.naranjitaPage == 'restore'),
                                    delay: e.hintDelay,
                                    onClosed: e.hintClosed,
                                    // En el teléfono, el "?" va en la barra de navegación: así no
                                    // tapa nunca nada que se pueda tocar.
                                    showButton: !phoneNav,
                                    toggle: c.hintToggle,
                                    pulse: c.hintPulse,
                                    sign: e.hintSign,
                                  ),
                                ),
                              if (e.activePaper == 'decoy' && e.cajita.decoyPassphrase != null)
                                Positioned(
                                  left: 24,
                                  right: 24,
                                  top: 28,
                                  child: SecureScreen(
                                    child: TablePaper(
                                      key: const ValueKey('paper-decoy'),
                                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            e.cajita.decoyName,
                                            style: hand(14, color: TableInk.faded),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            e.cajita.decoyPassphrase!,
                                            style: hand(22),
                                          ),
                                        ],
                                      ),
                                    ),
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
                              // mensaje. El toque la cierra y no llega a la app de debajo (así no
                              // se toca sin querer un botón que estaba detrás).
                              // Quien está al lado (`aside`, script.md §7.3): globo pequeño con su seña,
                              // abajo, encima de la barra de acciones de la app. El toque lo cierra y no
                              // llega a la app de debajo.
                              if (e.aside != null && phoneThought == null)
                                Positioned.fill(
                                  child: GestureDetector(
                                    key: const ValueKey('aside-overlay'),
                                    behavior: HitTestBehavior.opaque,
                                    onTap: e.waitsForTap ? e.advance : null,
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: Padding(
                                        // En Mostrón, encima de su barra de acciones y de sus pestañas.
                                        padding: EdgeInsets.fromLTRB(12, 0, 12, e.screenApp == 'mostron' ? 132 : 84),
                                        child: _AsideBubble(sign: e.aside!.sign, text: e.aside!.text),
                                      ),
                                    ),
                                  ),
                                ),
                              // Capítulo 7: la hoja de Bluetooth (script.md §2.12) y el PIN al empezar
                              // el capítulo (§2.14).
                              if (e.bluetoothOffer != null || e.bluetoothReceiving)
                                Positioned.fill(child: _BluetoothSheet(engine: e)),
                              if (e.pinLocked) Positioned.fill(child: _PinLock(engine: e)),
                              if (phoneThought != null)
                                Positioned.fill(
                                  child: GestureDetector(
                                    key: const ValueKey('thought-overlay'),
                                    behavior: HitTestBehavior.opaque,
                                    onTap: e.waitsForTap ? e.advance : null,
                                    child: ColoredBox(
                                      color: const Color(0x66000000),
                                      // Sobre una pantalla con datos que hay que leer (los Detalles de
                                      // una transferencia), el pensamiento va abajo y no los tapa.
                                      child: Align(
                                        alignment: e.thoughtLow ? const Alignment(0, 0.96) : Alignment.center,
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
                          style: e.scene.kind == 'comic' || e.screenApp == 'susurro'
                              ? _ChoicesStyle.susurro
                              : e.screenApp == 'mostron'
                              ? _ChoicesStyle.mostron
                              : _ChoicesStyle.teveotodus,
                        ),
                      if (phoneNav)
                        _NavBar(
                          onBack: e.canGoBack ? e.goBack : null,
                          highlighted: highlightBackWhenAwaitingApp && e.suggestsBack,
                          onHint: (e.hint ?? e.fallbackHint) == null ? null : () => c.hintToggle.value++,
                          pulse: c.hintPulse,
                          hintSign: e.hintSign,
                        ),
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
                      top: 28 + (objective == null ? 0 : ObjectivePanel.height) + 2,
                      left: 8,
                      right: 8,
                      child: _Banner(banner: e.banner!, onTap: e.tapBanner),
                    ),
                  // Plegado, en el centro de la barra de estado (que es del sistema, no de ninguna app):
                  // así no tapa nunca iconos ni contenido. Desplegado, cae hacia abajo hasta que se toca
                  // (por encima de los avisos).
                  if (hudMode == 'salary')
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: _StatusBar(
                        dark: dark,
                        offline: e.offline,
                        clock: clock,
                        battery: e.battery,
                        hud: true,
                        overlay: SalaryHud(hud: c.hud, text: e.text, center: false),
                      ),
                    ),
                  Positioned.fill(child: GlitchOverlay(controller: c.glitch)),
                  Positioned.fill(
                    child: CrackOverlay(controller: c.crack, active: e.crackPending),
                  ),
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
        // El botón de depuración "nueva partida" se mudó a Ajustes del menú (specs/menu.md §3.9).
        return EndView(scene: e.scene, text: e.endText, folder: e.chapter.folder, tapHint: c.canContinue);
      case Phase.story:
        if (e.scene.kind == 'comic') return ComicView(key: ValueKey('comic-${e.scene.id}'), c: c);
        if (e.scene.kind == 'end_card') {
          return EndCardView(
            key: ValueKey('end-card-${e.scene.id}'),
            scene: e.scene,
            onButton: (id) {
              if (id == 'real_apps') {
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RealAppsPage(c: c)));
              } else if (id == 'menu') {
                _MenuScope.of(context)?.call();
              }
            },
          );
        }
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
        if (mg is AuctionSpec && mg.view == 'rope') {
          return AuctionRopeView(
            key: ValueKey('rope-${e.scene.id}'),
            spec: mg,
            text: e.text,
            initialLog: e.minigameLog,
            onLog: e.saveMinigame,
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
        if (mg is LedgerSpec) {
          return LedgerView(
            key: ValueKey('ledger-${e.scene.id}'),
            spec: mg,
            text: e.text,
            initialLog: e.minigameLog,
            onLog: e.saveMinigame,
            gender: e.gender.name,
            background: e.scene.image,
            folder: e.chapter.folder,
            onComplete: e.completeMinigame,
          );
        }
        if (mg is BackupSpec && e.naranjita?.mnemonic != null) {
          return BackupView(
            key: ValueKey('backup-${e.scene.id}'),
            spec: mg,
            words: e.naranjita!.mnemonic!.split(' '),
            text: e.text,
            gender: e.gender.name,
            folder: e.chapter.folder,
            verifyWords: e.chapter.naranjita?.verifyWords ?? 3,
            onComplete: e.completeBackup,
          );
        }
        if (mg is BlackoutSpec) {
          final mint = e.chapter.maranon?.mint(mg.mint);
          return BlackoutView(
            key: ValueKey('blackout-${e.scene.id}'),
            spec: mg,
            text: e.text,
            tokens: e.blackoutTokens(mg),
            paper: e.maranon?.paper ?? const {},
            mintName: mint?.name ?? mg.mint,
            mintUrl: mint?.url ?? 'https://mint.kvola',
            battery: e.battery,
            folder: e.chapter.folder,
            gender: e.gender.name,
            voucher: e.voucherDrawing,
            onComplete: e.completeMaranonMinigame,
          );
        }
        if (mg is VouchersSpec && mg.view == 'envelope') {
          // "El sobre" (script.md §12.11.1): no toca las fichas ni los vales del jugador.
          return EnvelopeView(
            key: ValueKey('envelope-${e.scene.id}'),
            spec: mg,
            quotes: c.quotes,
            onQuoteRead: e.quoteRead,
            text: e.text,
            vars: e.state.vars,
            folder: e.chapter.folder,
            gender: e.gender.name,
            onComplete: e.completeMinigame,
          );
        }
        if (mg is VouchersSpec) {
          final mr = e.chapter.maranon;
          return VouchersView(
            key: ValueKey('vouchers-${e.scene.id}'),
            spec: mg,
            text: e.text,
            tokens: e.maranon?.of(mg.mint) ?? const [],
            paper: e.maranon?.paper ?? const {},
            vars: e.state.vars,
            voucherTokens: {for (final v in mr?.vouchers ?? const <VoucherSpec>[]) v.id: v.tokens},
            voucherAmounts: {for (final v in mr?.vouchers ?? const <VoucherSpec>[]) v.id: v.amount},
            spentByOther: {
              for (final v in mr?.vouchers ?? const <VoucherSpec>[])
                if (v.spentByOther) v.id,
            },
            mintName: mr?.mint(mg.mint)?.name ?? mg.mint,
            voucher: e.voucherDrawing,
            folder: e.chapter.folder,
            gender: e.gender.name,
            onComplete: e.completeMaranonMinigame,
          );
        }
        if (mg is EscrowSpec) {
          return EscrowView(
            key: ValueKey('escrow-${e.scene.id}'),
            spec: mg,
            text: e.text,
            initialLog: e.minigameLog,
            onLog: e.saveMinigame,
            playerName: e.speakerName('player'),
            gender: e.gender.name,
            hintSign: e.hintSign,
            onComplete: e.completeMinigame,
          );
        }
        if (mg is DisputeSpec) {
          final hold = e.chapter.naranjita?.hold;
          return DisputeView(
            key: ValueKey('dispute-${e.scene.id}'),
            spec: mg,
            text: e.text,
            initialLog: e.minigameLog,
            onLog: e.saveMinigame,
            onResult: e.disputeResult,
            onComplete: e.completeMinigame,
            hintSign: e.hintSign,
            holdCanceled: hold == null ? null : e.text(hold.canceled),
            // La captura de tu Historial: lo que hay en él ahora (el pago de esta mañana y lo de
            // ayer; ningún ingreso de quien dice haber pagado).
            historyPreview: TzHistoryPreview(
              rows: [
                for (final x in e.tuzonaHistory.take(3))
                  (
                    x.incoming
                        ? UiStrings.tzReceived
                        : x.card != null
                        ? UiStrings.tzBankShort(x.bank ?? '', x.card!)
                        : (x.label ?? ''),
                    '${e.tzDate(x.day)} ${time12(x.time)}',
                    tzAmount(x.amount),
                  ),
              ],
            ),
          );
        }
        // Capítulo 7: "Los anzuelos" (script.md §12.14) y "El sello" (§12.15).
        if (mg is HooksSpec) {
          return HooksView(
            key: ValueKey('hooks-${e.scene.id}'),
            spec: mg,
            engine: e,
            initialLog: e.minigameLog,
            onLog: e.saveMinigame,
            onComplete: e.completeHooks,
          );
        }
        if (mg is ApkCheckSpec) {
          return ApkCheckView(
            key: ValueKey('apk-${e.scene.id}'),
            spec: mg,
            engine: e,
            initialLog: e.minigameLog,
            onLog: e.saveMinigame,
            onComplete: (vars, deleted) => e.completeApkCheck(vars, file: mg.fileName, deleted: deleted),
          );
        }
        if (mg is HwSetupSpec) {
          return HwSetupView(
            key: ValueKey('hw-setup-${e.scene.id}'),
            spec: mg,
            cajita: e.ensureCajitaWallet(),
            text: e.text,
            onComplete: e.completeFortressMinigame,
          );
        }
        if (mg is PlateSpec) {
          final c = e.ensureCajitaWallet();
          return PlateView(
            key: ValueKey('plate-${e.scene.id}'),
            spec: mg,
            words: (c.mnemonic ?? '').split(' '),
            text: e.text,
            onComplete: e.completeFortressMinigame,
          );
        }
        if (mg is SignSpec) {
          return SignView(
            key: ValueKey('sign-${e.scene.id}'),
            spec: mg,
            cajita: e.ensureCajitaWallet(),
            naranjitaAddress: e.naranjita?.address ?? 'bcrt1q7m3kx9fd2wq80hjslte4nv6yp5rcw2kd9qfea8u2',
            text: e.text,
            onComplete: e.completeFortressMinigame,
          );
        }
        if (mg is MempoolSpec) {
          return MempoolView(
            key: ValueKey('mempool-${e.scene.id}'),
            spec: mg,
            text: e.text,
            onComplete: e.completeFortressMinigame,
          );
        }
        if (mg is HwTemporalSpec) {
          return HwTemporalView(
            key: ValueKey('hw-temporal-${e.scene.id}'),
            spec: mg,
            cajita: e.ensureCajitaWallet(),
            text: e.text,
            onComplete: e.completeFortressMinigame,
          );
        }
        if (mg is LuggageSpec) {
          return LuggageView(
            key: ValueKey('luggage-${e.scene.id}'),
            spec: mg,
            text: e.text,
            onComplete: () => e.completeLuggage(mg),
          );
        }
        if (mg is HwRestoreSpec) {
          return HwRestoreView(
            key: ValueKey('hw-restore-${e.scene.id}'),
            spec: mg,
            cajita: e.ensureCajitaWallet(),
            text: e.text,
            onComplete: e.completeFortressMinigame,
          );
        }
        if (mg is ChannelSpec) {
          return ChannelView(
            key: ValueKey('channel-${e.scene.id}'),
            spec: mg,
            text: e.text,
            initialLog: e.minigameLog,
            onLog: e.saveMinigame,
            gender: e.gender.name,
            folder: e.chapter.folder,
            onComplete: e.completeMinigame,
          );
        }
        if (mg is RouteSpec) {
          return RouteView(
            key: ValueKey('route-${e.scene.id}'),
            spec: mg,
            text: e.text,
            initialLog: e.minigameLog,
            onLog: e.saveMinigame,
            onComplete: e.completeMinigame,
          );
        }
        if (mg is DiceSpec) {
          return DiceView(
            key: ValueKey('dice-${e.scene.id}'),
            spec: mg,
            text: e.text,
            initialLog: e.minigameLog,
            onLog: e.saveMinigame,
            gender: e.gender.name,
            background: e.scene.image,
            folder: e.chapter.folder,
            onComplete: e.completeMinigame,
          );
        }
        final copy = e.screenApp == null ? null : e.chapter.phone.copy(e.screenApp!);
        if (copy != null) return CopyAppScreen(copy: copy);
        final wallet = e.naranjita;
        if (e.screenApp == 'naranjita' && wallet != null) {
          return NaranjitaApp(
            key: ValueKey('naranjita-app${e.naranjitaOpenCode == null ? '' : '-${e.naranjitaOpenCode}'}'),
            openPayCode: e.naranjitaOpenCode,
            wallet: wallet,
            version: wallet.version,
            onStart: e.naranjitaStart,
            whatsNew: e.chapter.naranjita?.whatsNew == null ? null : e.text(e.chapter.naranjita!.whatsNew!),
            onContinue: e.naranjitaContinue,
            onTxDetails: e.naranjitaTxDetails,
            onViewBlock: e.naranjitaViewBlock,
            onFindTx: e.naranjitaFindTx,
            guideTx: e.awaits(AwaitKind.txDetails),
            guideViewBlock: e.awaits(AwaitKind.viewBlock),
            guideFindTx: e.awaits(AwaitKind.findTx),
            today: e.chapter.number,
            onPage: (p) => e.setNaranjitaPage(p.name),
            // Ajustes › Acerca de › Sitio web (script.md §2.10.1), si la web existe y hay navegador.
            onWebsite: switch (e.websiteOf('naranjita')) {
              final web? when e.isInstalled('browser') => () => e.openUrl(web),
              _ => null,
            },
            guideWebsite: e.awaits(AwaitKind.browser) && e.pendingAwait!.value == e.websiteOf('naranjita'),
            v12: !wallet.has(Feature.backup)
                ? null
                : Nj12Actions(
                    create: e.naranjitaCreate,
                    createTap: e.naranjitaCreateTap,
                    later: e.naranjitaLater,
                    restoreTap: e.naranjitaRestoreTap,
                    restore: e.naranjitaRestore,
                    wipe: e.naranjitaWipe,
                    verified: e.naranjitaVerified,
                    verifyWords: e.chapter.naranjita?.verifyWords ?? 3,
                    guideCreate: e.awaits(AwaitKind.createWallet),
                    guideWipe: e.awaits(AwaitKind.wipeWallet),
                    guideRestore: e.awaits(AwaitKind.restoreWallet),
                  ),
            // Naranjita 1.3: Lightning (script.md §2.5 y §6).
            offline: e.offline,
            onTryPay: e.naranjitaTryPay,
            ln: !wallet.has(Feature.lightning)
                ? null
                : NjLnActions(
                    openChannel: e.naranjitaOpenChannel,
                    createInvoice: e.naranjitaCreateInvoice,
                    copyInvoice: (code) {
                      e.naranjitaCopyInvoice(code);
                      Clipboard.setData(ClipboardData(text: code));
                    },
                    scan: e.naranjitaScan,
                    paste: () => e.clipboard,
                    checkPay: e.naranjitaCheckPay,
                    payInvoice: e.naranjitaPayInvoice,
                    lnDetails: e.naranjitaLnDetails,
                    pasted: e.naranjitaPasteInvoice,
                    fees: e.lnFees,
                    peer: e.chapter.naranjita?.lnPeer ?? '',
                    feeNote: e.chapter.naranjita?.lnFeeNote == null ? null : e.text(e.chapter.naranjita!.lnFeeNote!),
                    suggestOpen: e.lnSuggestOpen,
                    suggestAmount: e.lnSuggestAmount,
                    suggestNote: e.lnSuggestNote,
                    guideOpen: e.awaits(AwaitKind.openChannel),
                    guideReceiveLn: e.awaits(AwaitKind.createInvoice) || e.awaits(AwaitKind.createLnAddress),
                    guideCreate: e.awaits(AwaitKind.createInvoice),
                    guideCopy: e.awaits(AwaitKind.createInvoice),
                    guidePay: e.holdInvoiceCopied,
                    guideScan: e.awaits(AwaitKind.scan),
                    guidePayConfirm: e.awaits(AwaitKind.payInvoice) || e.awaits(AwaitKind.lock),
                    hold: switch (e.chapter.naranjita?.hold) {
                      final h? => {
                        'pending': e.text(h.pending),
                        'paid': e.text(h.paid),
                        'canceled': e.text(h.canceled),
                        'balance': e.text(h.balance),
                      },
                      null => null,
                    },
                    guideDetails: e.awaits(AwaitKind.lnDetails),
                  ),
            // Naranjita 1.4: la dirección Lightning (spec 06 §7.12).
            lnAddress: !wallet.has(Feature.lnAddressReceive) || e.lnAddressSpec == null
                ? null
                : NjLnAddressActions(
                    address: wallet.lnAddress,
                    domain: e.lnAddressSpec!.domain,
                    name: e.lnAddressOptions.name,
                    nameLabel: e.state.name,
                    nickname: e.lnAddressOptions.nickname,
                    create: e.naranjitaCreateLnAddress,
                    copy: () {
                      e.naranjitaCopyLnAddress();
                      final a = wallet.lnAddress;
                      if (a != null) Clipboard.setData(ClipboardData(text: a));
                    },
                    share: (context) {
                      final a = wallet.lnAddress;
                      if (a != null) showShareSheet(context, e, a);
                    },
                    guideCreate: e.awaits(AwaitKind.createLnAddress),
                    guideCopy: e.awaits(AwaitKind.copyLnAddress),
                    guideShare: e.awaits(AwaitKind.copyLnAddress),
                  ),
            // Naranjita 1.5: enviar por la cadena, comisiones dinámicas, Acelerar y Cajita solo mirar.
            v15: !wallet.has(Feature.sendOnchain)
                ? null
                : NjV15Actions(
                    cajita: e.ensureCajitaWallet(),
                    mempoolState: e.mempoolState,
                    vsize: e.chapter.naranjita?.onchainVsize ?? 140,
                    swapNote: e.chapter.naranjita?.onchainSwapNote == null
                        ? null
                        : e.text(e.chapter.naranjita!.onchainSwapNote!),
                    hwName:
                        (e.awaits(AwaitKind.hwAdd) && e.pendingAwait?.data is HwAddAwait
                            ? (e.pendingAwait!.data as HwAddAwait).name
                            : null) ??
                        (e.cajita.addedToNaranjita && !e.cajita.decoyAdded
                            ? e.cajita.decoyName
                            : e.chapter.naranjita?.hwName ?? 'Cajita'),
                    allowMultiple: e.chapter.naranjita?.hwAllowMultiple ?? false,
                    hwRemoveNote: e.chapter.naranjita?.hwRemoveNote == null
                        ? null
                        : e.text(e.chapter.naranjita!.hwRemoveNote!),
                    cajitaServer: e.cajitaServer,
                    serverStatus: c.cajitaServerStatus,
                    suggestAmount: e.onchainSuggestAmount,
                    addressVerified: c.cajitaAddressVerified,
                    signatureReceived: c.cajitaSignatureReceived,
                    paste: () => e.clipboard,
                    onCopyCajitaAddress: (addr) {
                      final isDecoy = e.cajita.decoyAddress != null && addr == e.cajita.decoyAddress;
                      e.copyCajitaAddress(isDecoy ? 'pequena' : 'cajita');
                      Clipboard.setData(ClipboardData(text: addr));
                    },
                    onOpenMempool: () => e.openUrl('lacola.kvola'),
                    onVerifyAddressOnDevice: c.requestCajitaVerifyAddress,
                    onSendOnchain: ({required to, required amount, required source, required fee}) =>
                        e.sendOnchain(to: to, amount: amount, source: source, fee: fee),
                    onWrongSource: e.naranjitaWrongSource,
                    onAccelerate: e.accelerateOnchain,
                    onRequestSign: c.requestCajitaSign,
                    onConfirmSignedSend: c.confirmCajitaSignedSend,
                    onHwAddStart: () {
                      if (!e.cajita.pinSet && !e.cajita.addedToNaranjita) c.requestCajitaPin(isNew: true);
                    },
                    onHwAddSave: e.hwAddToWallet,
                    onHwRemove: e.hwRemoveFromWallet,
                    onHwRemoveById: e.hwRemoveFromWallet,
                    guideHwAdd: e.awaits(AwaitKind.hwAdd),
                    guideHwCard:
                        (e.awaits(AwaitKind.copyAddress) && e.pendingAwait?.value == 'cajita') ||
                        e.awaits(AwaitKind.accelerate) ||
                        (e.awaits(AwaitKind.browser) && e.pendingAwait?.value == 'lacola.kvola'),
                    guideDecoyCard: e.awaits(AwaitKind.copyAddress) && e.pendingAwait?.value == 'pequena',
                    guideHwReceive:
                        e.awaits(AwaitKind.copyAddress) &&
                        (e.pendingAwait?.value == 'cajita' || e.pendingAwait?.value == 'pequena'),
                    guideHwCopy:
                        e.awaits(AwaitKind.copyAddress) &&
                        (e.pendingAwait?.value == 'cajita' || e.pendingAwait?.value == 'pequena'),
                    guideHwRemoveCajita: e.awaits(AwaitKind.hwRemove) && e.pendingAwait?.value == 'cajita',
                    guideHwRemovePequena: e.awaits(AwaitKind.hwRemove) && e.pendingAwait?.value == 'pequena',
                    guideSendOnchain: e.awaits(AwaitKind.sendOnchain),
                    guideViewQueue: e.awaits(AwaitKind.browser) && e.pendingAwait?.value == 'lacola.kvola',
                    guideVerifyOnDevice: e.awaits(AwaitKind.hwReceiveCheck),
                    guideAccelerate: e.awaits(AwaitKind.accelerate),
                    guideSign: e.awaits(AwaitKind.sign),
                    onSwap: e.swapSats,
                    suggestSwapAmount: e.swapSuggestAmount,
                    suggestSwapDirection: e.swapSuggestDirection,
                    guideSwap: e.awaits(AwaitKind.swap),
                  ),
            onCopy: (a) {
              e.copyAddress();
              Clipboard.setData(ClipboardData(text: a));
            },
            guideReceive: e.awaits(AwaitKind.copyAddress) && e.pendingAwait?.value != 'cajita',
            guideCopy: e.awaits(AwaitKind.copyAddress) && e.pendingAwait?.value != 'cajita',
          );
        }
        return switch (e.screenApp) {
          'lockscreen' => LockscreenApp(engine: e),
          'home' => HomeScreen(engine: e),
          'apklisto' => ApklistoApp(key: const ValueKey('apklisto'), engine: e),
          'settings' => SettingsApp(c: c),
          'notes' => NotesApp(c: c),
          'tuzona' => TuZonaApp(engine: e, hintShown: c.hintShown),
          'maranon' when e.maranon != null => MaranonApp(key: const ValueKey('maranon-app'), engine: e),
          'mostron' => MostronApp(key: const ValueKey('mostron-app'), engine: e),
          'browser' => BalsaApp(key: const ValueKey('balsa-app'), engine: e),
          final app? when chatApps.contains(app) => ChatApp(key: ValueKey(app), engine: e, app: app),
          // App sin pantalla todavía: vacía, nunca un id interno.
          _ => const ColoredBox(color: DColors.ink),
        };
    }
  }
}

/// Barra de estado (script.md §2.4): a la izquierda, el botón de menú del juego; en el centro, la
/// hora de la escena (en las escenas `phone`); a la derecha, juntos, señal, wifi y batería.
///
/// Con el indicador de la tasa en la barra ([hud]), el indicador va en el centro y la hora pasa a la
/// derecha, delante de los iconos. Si no cabe (pantallas de menos de [_percentMinWidth]), la batería
/// se queda sin porcentaje.
class _StatusBar extends StatelessWidget {
  const _StatusBar({
    required this.dark,
    required this.clock,
    required this.battery,
    this.offline = false,
    this.hud = false,
    this.overlay,
  });

  static const height = 28.0;

  /// La zona tocable del botón de menú: 48 dp de ancho, todo el alto de la barra.
  static const _menuWidth = 48.0;
  static const _percentMinWidth = 400.0;

  final bool dark;

  /// Sin datos en la historia (script.md §2.7): sin rayitas.
  final bool offline;

  /// Null fuera del teléfono (viñetas, configuración, minijuegos, pruebas): solo los iconos.
  final String? clock;
  final int battery;

  /// El indicador de la tasa ocupa el centro.
  final bool hud;

  /// El indicador mismo, encima de la barra: se coloca en el hueco del centro con los lados
  /// invisibles (miden lo mismo que en la barra) y, al desplegarse, cae hacia abajo.
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? const Color(0xCCFFFFFF) : const Color(0xFF3A4046);
    final onMenu = _MenuScope.of(context);
    final ghost = overlay != null;
    return LayoutBuilder(
      builder: (context, box) {
        final percent = !hud || box.maxWidth >= _percentMinWidth;
        final clockText = clock == null
            ? null
            : Text(
                clock!,
                key: ghost ? null : const ValueKey('status-clock'),
                maxLines: 1,
                style: TextStyle(color: fg, fontSize: 12.5, fontWeight: FontWeight.w600),
              );
        Widget icons = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hud && clockText != null) ...[clockText, const SizedBox(width: 8)],
            Icon(
              offline ? Icons.signal_cellular_off : Icons.signal_cellular_alt,
              key: ghost ? null : ValueKey('status-${offline ? 'offline' : 'online'}'),
              size: 14,
              color: fg,
            ),
            const SizedBox(width: 4),
            Icon(Icons.wifi_off, size: 14, color: fg),
            const SizedBox(width: 6),
            if (clock != null) ...[
              Icon(batteryIcon(battery), size: 16, color: fg),
              if (percent) ...[
                const SizedBox(width: 2),
                Text(
                  UiStrings.battery(battery),
                  key: ghost ? null : const ValueKey('status-battery'),
                  maxLines: 1,
                  style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ],
            ] else
              Icon(Icons.battery_2_bar, size: 16, color: fg),
          ],
        );
        final menu = onMenu == null || ghost ? const SizedBox(width: _menuWidth) : _StatusMenuButton(onMenu: onMenu);
        if (ghost) {
          // Los lados ocupan su sitio pero no se ven ni se tocan (el menú es un hueco de su ancho):
          // los toques fuera del indicador llegan a la barra de debajo.
          icons = Visibility.maintain(visible: false, child: icons);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                menu,
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
                    child: Align(alignment: Alignment.topCenter, child: overlay),
                  ),
                ),
                SizedBox(
                  height: height,
                  child: Center(child: icons),
                ),
              ],
            ),
          );
        }
        return Container(
          height: height,
          color: dark ? Colors.black : const Color(0xFFF4F5F6),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: hud
              ? Row(
                  children: [
                    menu,
                    // Por si la letra es muy grande: se encoge antes que desbordarse.
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(fit: BoxFit.scaleDown, child: icons),
                      ),
                    ),
                  ],
                )
              // Los dos lados miden lo mismo: la hora queda en el centro de verdad.
              : Row(
                  children: [
                    Expanded(
                      child: Align(alignment: Alignment.centerLeft, child: menu),
                    ),
                    ?clockText,
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(fit: BoxFit.scaleDown, child: icons),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

/// Las tres rayas del menú en la barra de estado: la pastilla es pequeña, la zona tocable no.
class _StatusMenuButton extends StatelessWidget {
  const _StatusMenuButton({required this.onMenu});

  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: UiStrings.menuButton,
      excludeSemantics: true,
      child: Tooltip(
        message: UiStrings.menuButton,
        child: GestureDetector(
          key: const ValueKey('menu-button'),
          behavior: HitTestBehavior.opaque,
          onTap: onMenu,
          child: SizedBox(
            width: _StatusBar._menuWidth,
            height: _StatusBar.height,
            child: Center(
              child: Container(
                height: 22,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: _menuPill,
                child: const Icon(Icons.menu, color: Colors.white, size: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Barra de navegación, como en Android: solo Atrás (de una conversación a la lista; de ahí, al inicio).
class _NavBar extends StatelessWidget {
  const _NavBar({required this.onBack, required this.highlighted, this.onHint, this.pulse, this.hintSign});

  /// `hint_sign`: la seña en el "?".
  final String? hintSign;

  /// El "?" late (ver [HintLayer.pulse]).
  final ValueListenable<bool>? pulse;

  /// Null en la pantalla de bloqueo: Atrás no hace nada.
  final VoidCallback? onBack;
  final bool highlighted;

  /// El "?" de las pistas, a la derecha. Null: no hay pista.
  final VoidCallback? onHint;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      // 48 dp: la flecha Atrás tiene la zona tocable que pide Android (recorrido de pantallas,
      // 10 dic 2026; antes 44 y la flecha se quedaba en 40 × 40).
      height: 48,
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (onBack != null) _back(),
          if (onHint != null)
            Positioned(
              right: 8,
              top: 5,
              child: ValueListenableBuilder<bool>(
                valueListenable: pulse ?? ValueNotifier(false),
                builder: (_, p, _) => HelpButton(pulse: p, sign: hintSign, onTap: onHint!),
              ),
            ),
        ],
      ),
    );
  }

  Widget _back() {
    return Container(
      alignment: Alignment.center,
      child: GuideRing(
        active: highlighted,
        fill: true,
        strokeWidth: 1.5,
        // Sin margen: el aro va por el borde de la zona tocable de 48 dp, dentro de la barra.
        padding: EdgeInsets.zero,
        child: IconButton(
          key: const ValueKey('nav-back'),
          tooltip: UiStrings.back,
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

class _ChoicesStyle {
  const _ChoicesStyle({
    required this.bg,
    required this.fg,
    required this.border,
    this.borderWidth = 1,
    this.buttonBg,
    this.overlay,
    this.topBorder,
    this.padding = const EdgeInsets.fromLTRB(12, 10, 12, 6),
    this.buttonPadding,
    this.fontWeight,
  });

  final Color bg, fg, border;
  final double borderWidth;
  final Color? buttonBg, overlay, topBorder;
  final EdgeInsets padding;
  final EdgeInsets? buttonPadding;
  final FontWeight? fontWeight;

  static const teveotodus = _ChoicesStyle(bg: DColors.tvtBg, fg: DColors.tvtRedDark, border: DColors.tvtRed);

  static const susurro = _ChoicesStyle(bg: DColors.susBar, fg: DColors.susText, border: Color(0xFF4A5056));

  static final mostron = _ChoicesStyle(
    bg: MoColors.bg,
    fg: MoColors.text,
    border: MoColors.lime.withValues(alpha: 0.7),
    borderWidth: 1.4,
    buttonBg: MoColors.card,
    overlay: MoColors.lime.withValues(alpha: 0.12),
    topBorder: MoColors.muted.withValues(alpha: 0.22),
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
    buttonPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    fontWeight: FontWeight.w500,
  );
}

class _Choices extends StatelessWidget {
  const _Choices({required this.choices, required this.onChoose, required this.style});

  final List<String> choices;
  final void Function(int) onChoose;
  final _ChoicesStyle style;

  @override
  Widget build(BuildContext context) {
    final buttonStyle =
        OutlinedButton.styleFrom(
          backgroundColor: style.buttonBg,
          foregroundColor: style.fg,
          side: BorderSide(color: style.border, width: style.borderWidth),
          minimumSize: const Size.fromHeight(46),
          padding: style.buttonPadding,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        ).copyWith(
          overlayColor: style.overlay == null
              ? null
              : WidgetStateProperty.resolveWith(
                  (s) => s.contains(WidgetState.pressed) || s.contains(WidgetState.focused)
                      ? style.overlay
                      : s.contains(WidgetState.hovered)
                      ? style.overlay!.withValues(alpha: 0.08)
                      : null,
                ),
        );
    return Container(
      key: const ValueKey('choices-tray'),
      decoration: BoxDecoration(
        color: style.bg,
        border: style.topBorder == null ? null : Border(top: BorderSide(color: style.topBorder!, width: 1)),
      ),
      padding: style.padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < choices.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: OutlinedButton(
                key: ValueKey('choice-$i'),
                style: buttonStyle,
                onPressed: () => onChoose(i),
                child: Text(
                  choices[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15.5, fontWeight: style.fontWeight),
                ),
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

/// "Tu hoja": las 12 palabras copiadas a mano, en papel, fuera del teléfono. Se amplía con un
/// toque. Protegida contra capturas.
class YourSheet extends StatelessWidget {
  const YourSheet({super.key, required this.words});

  final List<String> words;

  @override
  Widget build(BuildContext context) {
    Widget paper(double size) => TablePaper(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(UiStrings.yourSheet, style: hand(size * 0.85, color: TableInk.faded)),
          Flexible(
            child: HandSheet(words: words, size: size),
          ),
        ],
      ),
    );
    return SecureScreen(
      child: GestureDetector(
        key: const ValueKey('your-sheet'),
        onTap: () => showDialog<void>(
          context: context,
          builder: (ctx) => Dialog(
            backgroundColor: Colors.transparent,
            child: GestureDetector(
              key: const ValueKey('your-sheet-big'),
              onTap: () => Navigator.pop(ctx),
              child: SecureScreen(
                child: Material(type: MaterialType.transparency, child: paper(22)),
              ),
            ),
          ),
        ),
        child: Material(
          color: const Color(0xFF6E6A64),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Center(child: paper(15)),
          ),
        ),
      ),
    );
  }
}

/// El globo de quien está al lado (`aside`): su seña y su comentario, con la raya.
class _AsideBubble extends StatelessWidget {
  const _AsideBubble({required this.sign, required this.text});

  final String sign;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    key: ValueKey('aside-$sign'),
    padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
    decoration: BoxDecoration(
      color: const Color(0xFFF4F1EA),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFF8B939B)),
      boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 8, offset: Offset(0, 2))],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SignAvatar(
          sign: sign,
          size: 40,
          fallback: const CircleAvatar(radius: 20, backgroundColor: Color(0xFF8B939B)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: const TextStyle(color: TableInk.ink, fontSize: 15, height: 1.3)),
        ),
      ],
    ),
  );
}

/// La hoja de Bluetooth (script.md §2.12): imita la de Android sin copiar su diseño.
class _BluetoothSheet extends StatefulWidget {
  const _BluetoothSheet({required this.engine});

  final StoryEngine engine;

  @override
  State<_BluetoothSheet> createState() => _BluetoothSheetState();
}

class _BluetoothSheetState extends State<_BluetoothSheet> {
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.engine;
    final b = e.bluetoothOffer ?? e.currentLine?.bluetooth;
    if (b == null) return const SizedBox.shrink();
    final receiving = e.bluetoothReceiving;
    if (receiving && _timer == null) {
      // La barra breve (interfaz, menos de 1 s); después, "Archivo recibido".
      _timer = Timer(const Duration(milliseconds: 800), () {
        _timer = null;
        if (!mounted) return;
        final messenger = ScaffoldMessenger.maybeOf(context);
        final file = b.fileName;
        e.bluetoothReceived();
        messenger
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(UiStrings.btReceived(file)), duration: const Duration(seconds: 2)));
      });
    }
    return ColoredBox(
      color: const Color(0x66000000),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          key: const ValueKey('bt-sheet'),
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
          decoration: BoxDecoration(color: const Color(0xFFF7F8F9), borderRadius: BorderRadius.circular(20)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.bluetooth, color: Color(0xFF1C74CF), size: 30),
              const SizedBox(height: 10),
              Text(
                UiStrings.btOffer(b.from, b.fileName),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF1F2A33), fontSize: 16, height: 1.3),
              ),
              Text(
                b.fileSize,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF6B7782)),
              ),
              const SizedBox(height: 12),
              if (receiving) ...[
                const LinearProgressIndicator(key: ValueKey('bt-progress')),
                const SizedBox(height: 6),
                const Text(UiStrings.btReceiving, textAlign: TextAlign.center),
                const SizedBox(height: 10),
              ] else
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        key: const ValueKey('bt-refuse'),
                        onPressed: e.bluetoothRefuse,
                        child: const Text(UiStrings.btRefuse),
                      ),
                    ),
                    Expanded(
                      child: GuideRing(
                        active: true,
                        shape: BoxShape.rectangle,
                        radius: 22,
                        child: FilledButton(
                          key: const ValueKey('bt-accept'),
                          onPressed: e.bluetoothAccept,
                          child: const Text(UiStrings.btAccept),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Al empezar un capítulo con PIN (script.md §2.14): seis puntos que se rellenan con seis toques.
class _PinLock extends StatelessWidget {
  const _PinLock({required this.engine});

  final StoryEngine engine;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      key: const ValueKey('pin-lock'),
      color: const Color(0xFF15171A),
      child: Column(
        children: [
          const Spacer(),
          const Icon(Icons.lock_outline, color: Colors.white70),
          const SizedBox(height: 12),
          const Text(UiStrings.pinEnter, style: TextStyle(color: Colors.white, fontSize: 18)),
          const SizedBox(height: 18),
          PinDots(filled: engine.unlockDots),
          const Spacer(),
          PinPad(onTap: engine.unlockTap),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

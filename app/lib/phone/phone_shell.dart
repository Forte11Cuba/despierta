import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../bitcoin_apps/naranjita/features.dart';
import '../bitcoin_apps/naranjita/naranjita_app.dart';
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
import 'theme.dart';
import 'ui_strings.dart';

/// Atrás se resalta con el aro naranja que late (sin texto ni animación pesada) mientras el guion espera que el jugador vuelva al
/// inicio para abrir otra app. Decisión de la persona (8 de diciembre de 2026).
const highlightBackWhenAwaitingApp = true;

/// Pantallas que muestran la narración (`system`) en un recuadro encima.
const _captionScreens = {'home', 'apklisto', 'settings', 'naranjita', 'notes'};

/// El teléfono del juego. En pantallas anchas (Linux) se dibuja con forma de teléfono.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child, this.onMenu, this.sheet});

  final Widget child;

  /// "Tu hoja" (las 12 palabras a mano): fuera del marco, como un papel en la mesa. Null: no se ve.
  final List<String>? sheet;

  /// Vuelve al menú de inicio (fuera del teléfono simulado, specs/menu.md §3.10). En pantallas
  /// anchas, tres rayas junto al marco; en un teléfono de verdad, unas pequeñas en la barra de
  /// estado, que es del sistema y no de ninguna app.
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final narrow = c.maxWidth < 600;
        // Fuera del teléfono simulado: una pastilla oscura con borde (ninguna app del teléfono la
        // usa). En pantallas anchas, con la palabra "Menú" junto al marco.
        final info = onMenu == null
            ? null
            : Semantics(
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
                      height: narrow ? 26 : 40,
                      padding: EdgeInsets.symmetric(horizontal: narrow ? 8 : 14),
                      decoration: BoxDecoration(
                        color: const Color(0xCC101214),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xB3FFFFFF)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.menu, color: Colors.white, size: narrow ? 16 : 20),
                          if (!narrow) ...[
                            const SizedBox(width: 8),
                            const Text(
                              UiStrings.menuButton,
                              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
        final words = sheet;
        if (c.maxWidth < 600) {
          // El teléfono se encoge un poco y la hoja ocupa el borde de abajo, siempre a la vista.
          // Siempre la misma estructura: si la hoja apareciera envolviendo al teléfono, el teléfono
          // se volvería a montar y perdería la pantalla en la que está.
          final phone = Column(
            children: [
              Expanded(child: child),
              if (words != null)
                SizedBox(
                  height: c.maxHeight * 0.2,
                  child: YourSheet(words: words),
                ),
            ],
          );
          // Las tres rayas, en la barra de estado junto a la batería (el centro-izquierda es del indicador
          // "Tu dinero").
          return Stack(
            children: [
              phone,
              if (info != null)
                Positioned(
                  top: math.max(0, MediaQuery.paddingOf(context).top - 1),
                  right: 58,
                  child: info,
                ),
            ],
          );
        }
        return ColoredBox(
          color: const Color(0xFF0B0C0D),
          child: Stack(
            children: [
              // El teléfono arriba y "Tu hoja" debajo, como un papel en la mesa (siempre la misma
              // estructura: el teléfono no se vuelve a montar al aparecer la hoja).
              Column(
                children: [
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 9 / 19.5,
                        child: ClipRRect(borderRadius: BorderRadius.circular(22), child: child),
                      ),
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

  @override
  void initState() {
    super.initState();
    widget.c.addListener(_watch);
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
    _timer = Timer(pause, () {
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
                        clock: e.scene.kind == 'phone' && e.phase == Phase.story ? e.clock : null,
                        battery: e.battery,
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
                          dark: e.scene.kind == 'comic' || e.screenApp == 'susurro',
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
                  // Plegado, en la barra de estado (que es del sistema, no de ninguna app): así no
                  // tapa nunca iconos ni contenido. Desplegado, cae hacia abajo hasta que se toca (por encima
                  // de los avisos).
                  if (hudMode == 'salary')
                    Positioned(
                      top: 4,
                      left: 96,
                      child: SalaryHud(hud: c.hud, text: e.text, center: false),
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
          'maranon' when e.maranon != null => MaranonApp(key: const ValueKey('maranon-app'), engine: e),
          'mostron' => MostronApp(key: const ValueKey('mostron-app'), engine: e),
          final app? when chatApps.contains(app) => ChatApp(key: ValueKey(app), engine: e, app: app),
          // App sin pantalla todavía: vacía, nunca un id interno.
          _ => const ColoredBox(color: DColors.ink),
        };
    }
  }
}

/// Barra de estado (script.md §2.4): hora y batería de la escena, en las escenas `phone`.
class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.dark, required this.clock, required this.battery, this.offline = false});

  final bool dark;

  /// Sin datos en la historia (script.md §2.7): sin rayitas.
  final bool offline;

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
          Icon(
            offline ? Icons.signal_cellular_off : Icons.signal_cellular_alt,
            key: ValueKey('status-${offline ? 'offline' : 'online'}'),
            size: 14,
            color: fg,
          ),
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
      height: 44,
      alignment: Alignment.center,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (onBack != null) _back(),
          if (onHint != null)
            Positioned(
              right: 8,
              top: 3,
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
                key: ValueKey('choice-$i'),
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

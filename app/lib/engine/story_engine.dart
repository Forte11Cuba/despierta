// Motor de historia: ejecuta las escenas y líneas de un capítulo según content/schema/script.md.
//
// Dart puro. La interfaz (lib/phone/) lee el estado de presentación y llama a las acciones
// del jugador (advance, choose, openNotification…). Nada avanza por tiempo: el motor solo se
// mueve cuando la interfaz le pasa una acción. Las animaciones (glitch, goteo) son eventos que
// la interfaz reproduce sin frenar la historia.

import 'dart:math' show max, min;

import '../bitcoin_apps/cajita/cajita_wallet.dart';
import '../bitcoin_apps/naranjita/naranjita_state.dart';
import '../bitcoin_apps/naranjita/features.dart';
import '../bitcoin_apps/naranjita/lightning/ln_address.dart';
import '../bitcoin_apps/maranon/maranon_state.dart';
import '../bitcoin_apps/mostron/mostron_state.dart';
import '../minigames/dispute/dispute_game.dart' show DisputeSpec;
import '../minigames/fortress/fortress_specs.dart';
import '../minigames/lighthouse/lighthouse_specs.dart';
import 'tuzona_state.dart';
import '../bitcoin_apps/naranjita/lightning/invoice.dart' show gameMinutes, normalizeInvoice;
import '../bitcoin_apps/naranjita/lightning/ln_state.dart';
import '../bitcoin_apps/naranjita/wallet/naranjita_wallet.dart';
import '../minigames/backup/backup_game.dart';
import '../minigames/blackout/blackout_game.dart' show BlackoutGame, BlackoutSpec;
import '../bitcoin_apps/naranjita/wallet/bip39.dart' show validateMnemonic;
import '../minigames/barter/barter_chat.dart';
import '../phone/ui_strings.dart';
import '../minigames/barter/barter_game.dart';
import 'card.dart';
import 'cajita_state.dart';
import 'game_state.dart';
import 'glossary.dart' show pushWordStack;
import 'model.dart';
import 'phone_state.dart';

export 'phone_state.dart' show ChatMessage, Conversation, chatApps;
import 'quiz.dart';

part 'story_engine_hook.dart';
part 'story_engine_fortress.dart';

enum Phase { setup, story, quizIntro, quiz, quizDone, ended }

/// Pantallas de TuZona (script.md §2.3). Sus nombres son las claves de `hint` con `await: pay`
/// (script.md §6.1). `balance` no tiene pista: solo muestra el saldo.
enum TzPage { home, balance, transfer, card, friends, form, history, details }

/// Campo del formulario de TuZona que no vale al tocar ACEPTAR.
enum TzField { card, amount }

class NotificationBanner {
  const NotificationBanner({
    required this.app,
    required this.sender,
    required this.text,
    required this.opensApp,
    this.chatKey,
    this.photo,
  });

  /// Miniatura de la foto del mensaje (script.md §7.1).
  final String? photo;

  final String app;
  final String sender;
  final String text;

  /// Con `await: notification`, tocarlo abre la app. Sin él, solo se cierra.
  final bool opensApp;

  /// Conversación que abre (mensajerías).
  final String? chatKey;
}

sealed class EngineEvent {
  const EngineEvent();
}

/// Destello naranja. Su tamaño crece con `salto`.
/// `effect: crack` (script.md §5): el teléfono se cae, se raja y se apaga (unos 1,5 s).
class CrackEvent extends EngineEvent {
  const CrackEvent();
}

class GlitchEvent extends EngineEvent {
  const GlitchEvent(this.salto);
  final int salto;
}

/// El indicador pasa a otro momento (con goteo si [melt]).
class MomentEvent extends EngineEvent {
  const MomentEvent(this.momentId, {required this.melt});
  final String? momentId;
  final bool melt;
}

class StoryEngine {
  StoryEngine({
    required this.chapter,
    GameState? state,
    QuizRecords? quizRecords,
    this.characterNames = const {},
    this.onSave,
    this.onQuizSave,
    this.onWalletCreated,
    this.pastStore = const [],
  }) : state = state ?? GameState.start(chapter),
       quizRecords = quizRecords ?? QuizRecords();

  final Chapter chapter;
  GameState state;
  final QuizRecords quizRecords;
  final Map<String, String> characterNames;

  /// Se llama al entrar en cada escena con el estado que hay que guardar.
  final void Function(GameState)? onSave;
  final void Function(QuizRecords)? onQuizSave;

  /// Se llama al crear la wallet de Naranjita (y al retomar una sin dirección). Debe derivar la
  /// dirección fuera del hilo de la interfaz y llamar a [setNaranjitaAddress]. Sin él, se deriva
  /// aquí mismo (tests).
  final void Function(String mnemonic, String path)? onWalletCreated;

  /// Apps que ofrecía Apklisto en los capítulos anteriores (`phone.store`): siguen en la tienda.
  final List<StoreItem> pastStore;

  /// Se llama después de cada cambio visible.
  void Function()? onChange;

  // --- Estado de la escena en curso (no se guarda) ---
  late Scene scene;
  Phase phase = Phase.story;
  int _index = 0;
  bool _awaitDone = false;
  bool _loading = false;
  NotificationBanner? banner;
  QuizSession? quizSession;
  late GameState _entry;
  final List<EngineEvent> _events = [];

  /// Textos de las apps que no son mensajerías (bloqueo, TuZona…) en esta escena.
  final List<(String app, ChatMessage msg)> _screenLog = [];

  /// Última línea con texto que se mostró (`escena/línea`).
  String? _lastShown;

  // --- Navegación del teléfono (script.md §2.2) ---

  /// Lo que se ve: `lockscreen`, `home` o una app. Null en las viñetas.
  String? get screenApp => _screenApp;
  String? _screenApp;
  set screenApp(String? app) {
    _screenApp = app;
    if (app != null) _visitedApps.add(app);
  }

  /// Apps que el jugador ya ha tenido en pantalla en esta sesión: la pista dice "Vuelve a…" para
  /// esas y "Abre…" para las demás.
  final Set<String> _visitedApps = {};

  /// Conversación abierta en [screenApp] (null: la lista de chats).
  String? openChatKey;

  /// Apklisto recuerda la búsqueda y la ficha abierta al salir y volver, como en Android
  /// (T-024). Solo en memoria: no va en la partida guardada.
  String apklistoQuery = '';
  String? apklistoSelected;

  /// Mis notas: la página "Palabras" está abierta (Atrás vuelve a las notas). Solo en memoria.
  bool notesWords = false;

  /// Mis notas: abre o cierra la página "Palabras" (no hace avanzar la historia).
  void showNotesWords(bool open) {
    if (screenApp != 'notes' || notesWords == open) return;
    notesWords = open;
    notesWordStack.clear();
    _changed();
  }

  /// Mis notas › Palabras: las fichas abiertas, la última encima (vacía: la lista). Tocar una
  /// palabra relacionada apila su ficha; Atrás vuelve a la anterior (T-097). Solo en memoria.
  final List<String> notesWordStack = [];

  /// La ficha de Palabras que se ve (null: la lista).
  String? get notesWord => notesWordStack.lastOrNull;

  /// Abre una ficha de Palabras encima de la abierta o, con null, vuelve a la anterior (o a la lista).
  void openNotesWord(String? term) {
    if (!notesWords || (term != null && notesWord == term)) return;
    if (term == null && notesWordStack.isEmpty) return;
    pushWordStack(notesWordStack, term);
    _changed();
  }

  /// Susurro: el formulario "Añadir por alias" está abierto (encima de la lista).
  bool aliasFormOpen = false;

  /// Dónde está la historia: la app (y la conversación) donde se muestran las líneas.
  /// El jugador puede irse a mirar otras apps; la historia espera hasta que vuelva.
  String? storyApp;
  String? storyChat;

  // --- TuZona (script.md §2.3) ---

  /// Pantalla de TuZona. Se conserva al salir con Atrás: al reabrir TuZona vuelve donde estaba
  /// (script.md §2.2). Vuelve al inicio de TuZona al entrar en otra escena.
  TzPage tuzonaPage = TzPage.home;

  /// Por dónde se llegó al formulario: [TzPage.card], [TzPage.friends] o null (directo).
  TzPage? tuzonaVia;

  /// Cifras de la tarjeta que escribió el jugador, si llegó por "A una tarjeta".
  String? tuzonaCard;

  // --- Capítulo 7 (story_engine_hook.dart). Solo en memoria. ---

  /// Contactos de la mensajería a la vista, y la ficha de uno ([contactSheet]).
  bool contactsOpen = false;
  String? contactSheet;

  /// La llamada en curso (`await: {call: …}` → `hang_up`) y su chat.
  String? _callWith;
  String? _callChat;

  /// La barra de "Recibiendo…" de Bluetooth, y el último archivo recibido (para el aviso).
  bool bluetoothReceiving = false;
  String? lastReceivedFile;

  /// Pensamientos sueltos en cola (casillas de Balsa, `refuse` de Bluetooth): uno a uno, con un toque.
  final List<GText> _thoughtQueue = [];

  /// Ajustes: la página a la vista (`security`, `lock`, `pin1`, `pin2`; null: la lista) y los
  /// puntos rellenos del PIN.
  String? settingsPage;
  int pinDots = 0;

  /// Puntos del PIN al desbloquear el teléfono al empezar un capítulo.
  int unlockDots = 0;

  /// Balsa: la página a la vista, la búsqueda activa, la barra abierta y una dirección que no abre.
  String? browserUrl;
  String? browserSearchId;
  bool browserBarOpen = false;
  String? browserMissing;
  ({String? app, String? chat})? _browserFrom;
  final List<String> _browserHistory = [];

  /// Mostrón › Chat: la pestaña Disputas a la vista.
  bool mostronDisputes = false;

  // --- Portapapeles, caja de texto y pensamientos sueltos (no se guardan) ---

  /// Portapapeles del teléfono del juego (lo último copiado con **Copiar**).
  String? clipboard;

  /// Lo pegado en la caja de texto de una mensajería, a la espera de **Enviar** (script.md §6).
  String? composer;

  /// App que se está descargando e instalando en Apklisto (null: ninguna).
  String? installing;

  /// La descarga en curso es una actualización (**Actualizar**), no una instalación.
  bool updating = false;

  /// Lo que tarda en instalarse una app: "Descargando…" y "Instalando…" (decisión de la persona,
  /// 8 dic 2026). La interfaz llama a [installDone] al acabar, como con la ruedita de TuZona.
  static const installTime = Duration(milliseconds: 3000);

  // --- Arranque ------------------------------------------------------------------

  /// Empieza (o retoma) la partida en la escena guardada.
  void start() {
    _prepareNaranjita();
    _prepareMostron();
    final w = state.naranjita;
    if (w != null && w.address == null) _requestAddress(w);
    if (state.ended) {
      scene = chapter.sceneIndex[state.sceneId]!;
      phase = Phase.ended;
      _entry = state.copy();
      _changed();
      return;
    }
    _enterScene(state.sceneId, markSeen: false);
  }

  /// Borra la partida y empieza desde la configuración del teléfono.
  void newGame() {
    state = GameState.start(chapter);
    _prepareNaranjita();
    _prepareMostron();
    _events.add(const MomentEvent(null, melt: false));
    _enterScene(state.sceneId, markSeen: false);
  }

  // --- Lectura para la interfaz -----------------------------------------------------

  Gender get gender => state.gender ?? Gender.n;
  int get salto => state.vars['salto'] ?? 0;
  bool get loading => _loading;

  Line? get currentLine =>
      (phase == Phase.story || phase == Phase.setup) && _index < scene.lines.length ? scene.lines[_index] : null;

  /// Momento actual del indicador.
  Moment? get moment => chapter.salary?.momentIndex[state.momentId];

  /// `hud` de la escena en curso (oculto si el capítulo ya mandó `hud: none`).
  String? get hud => state.hudHidden ? null : scene.hud;

  /// Papel en pantalla (`paper: decoy` en el cap. 9).
  String? get activePaper => phase == Phase.story ? currentLine?.paper : null;

  /// Hora y batería de la barra de estado y de la pantalla de bloqueo (script.md §2.4).
  String get clock => state.clock;
  int get battery => state.battery;

  /// Tu dinero, con su moneda: lo mismo que `{salario}` y que el indicador (script.md §4).
  /// TuZona lo muestra en su inicio y en Balance (script.md §2.3).
  String get balance => fill('{salario}');

  /// Objetivo a la vista (script.md §10), ya resuelto; null si el panel está oculto. No se ve en
  /// `setup`, `quiz`, las pantallas de título ni tras el final.
  String? get objective {
    if (phase != Phase.story || scene.titleCard || (scene.kind != 'phone' && scene.kind != 'comic')) return null;
    final ref = state.objectiveLine?.split('/');
    if (ref == null || ref.length != 2) return null;
    final sc = chapter.sceneIndex[ref[0]];
    final idx = sc?.lineIndex[ref[1]];
    final o = idx == null ? null : sc!.lines[idx].objective;
    return o == null ? null : text(o);
  }

  /// Pensamiento del protagonista en espera (script.md §11). En el teléfono sale como nube
  /// encima de cualquier pantalla; en una viñeta, el recuadro tiene forma de nube.
  String? get thought {
    final f = flashThought;
    if (f != null && phase == Phase.story) return f;
    if (_thoughtQueue.isNotEmpty && phase == Phase.story) return text(_thoughtQueue.first);
    final l = currentLine;
    if (phase != Phase.story || l == null || !l.thought || l.text == null) return null;
    return text(l.text!);
  }

  /// Pensamiento que sale por un botón (Naranjita 1.2: `thoughts.later`…), sin ser una línea del
  /// guion: se cierra con un toque y la historia sigue donde estaba.
  String? flashThought;

  void _flash(GText? t) {
    if (t == null) return;
    flashThought = text(t);
    _changed();
  }

  /// El jugador está mirando el sitio donde sigue la historia.
  bool get atStory =>
      scene.kind != 'phone' || (screenApp == storyApp && (!chatApps.contains(storyApp) || openChatKey == storyChat));

  List<String> get installedApps {
    final apps = state.phone.installed(chapter.phone);
    if (apps.contains('notes')) return apps;
    final i = apps.indexOf('settings');
    return [...apps.take(i + 1), 'notes', ...apps.skip(i + 1)];
  }

  bool isInstalled(String app) => installedApps.contains(app);

  /// Conversaciones de una mensajería, la más reciente arriba.
  List<Conversation> conversations(String app) =>
      state.phone.chats.where((c) => c.app == app).toList()..sort((a, b) => b.updated.compareTo(a.updated));

  Conversation? conversation(String? key) =>
      key == null ? null : state.phone.chats.where((c) => c.key == key).firstOrNull;

  /// Nombre de la conversación. En Susurro, el contacto no tiene nombre hasta que habla Faro.
  String conversationTitle(Conversation c) {
    if (c.name != null) return c.name!;
    final contact = c.contact;
    if (contact == null || (c.app == 'susurro' && contact == 'unknown')) return '';
    return speakerName(contact);
  }

  /// Último mensaje (o el `preview` de un chat de ambiente).
  /// En los grupos lleva delante quién lo escribió (`sender`), como en una mensajería real.
  String conversationPreview(Conversation c) {
    final last = c.messages.where((m) => !m.isSeparator).lastOrNull;
    final text = last?.text ?? c.preview ?? '';
    final sender = last != null ? last.sender : c.previewSender;
    return sender == null ? text : '$sender: $text';
  }

  /// Mensajes de una app que no es mensajería (bloqueo, TuZona) en esta escena.
  List<ChatMessage> screenLog(String app) => [
    for (final (a, m) in _screenLog)
      if (a == app) m,
  ];

  /// Texto de la línea en espera, si se muestra como narración (viñetas y apps que no son chat).
  String? get caption {
    final l = currentLine;
    if (phase != Phase.story || l == null || l.text == null || _loading) return null;
    if (l.notify != null || l.aside != null || l.callWith != null) return null;
    if (scene.kind == 'comic') return text(l.text!);
    if (l.thought) return null; // En el teléfono, la nube (ver [thought]).
    if (scene.kind != 'phone' || !atStory) return null;
    final app = storyApp;
    if (chatApps.contains(app) || app == 'lockscreen') return null;
    if (app == 'tuzona' && l.speaker == 'tuzona') return null;
    return text(l.text!);
  }

  /// Botones de decisión. Solo se ven donde sigue la historia.
  List<String>? get choices {
    final l = currentLine;
    if (phase != Phase.story || l?.choices == null || !atStory) return null;
    return [for (final c in l!.choices!) text(c.text)];
  }

  AwaitSpec? get pendingAwait {
    final l = currentLine;
    if (phase != Phase.story || l?.awaitSpec == null || _awaitDone || _loading) return null;
    return l!.awaitSpec;
  }

  bool awaits(AwaitKind k) => pendingAwait?.kind == k;

  String? get awaitedApp => awaits(AwaitKind.app) ? pendingAwait!.value : null;

  /// La factura retenida de Mostrón ya está en el portapapeles mientras se espera `await: lock`.
  bool get holdInvoiceCopied {
    if (!awaits(AwaitKind.lock) || clipboard == null) return false;
    return state.mostron?.trades.values.any((t) => t.status == TradeStatus.waitingPayment && t.holdCode == clipboard) ??
        false;
  }

  /// La historia espera que el jugador vuelva al inicio para abrir otra app: Atrás se resalta.
  bool get suggestsBack {
    final a = awaitedApp;
    // Ya en la app que se espera (la bienvenida de Naranjita, que se cumple con Empezar): Atrás no.
    if (a != null && a != screenApp && scene.kind == 'phone' && screenApp != 'home' && screenApp != 'lockscreen') {
      return true;
    }
    if (holdInvoiceCopied && screenApp == 'mostron') return true;
    return false;
  }

  /// Pista de la línea que espera (script.md §6.1), ya resuelta; null si no hay. Con `await: pay`
  /// y una pista por pantalla, la de la pantalla de TuZona en la que está el jugador.
  String? get hint {
    final a = pendingAwait;
    if (a == null || scene.kind == 'setup') return null;
    final move = _satsElsewhere;
    if (move != null) return move;
    final l = currentLine!;
    final b = barter;
    if (b != null) {
      // Pistas según la jaba (script.md §12.3.1); la de la línea, solo antes del primer cambio.
      final h = b.hint;
      if (h != null) return text(h);
      return b.game.trades == 0 && l.hint != null ? text(l.hint!) : null;
    }
    final screens = l.hintScreens;
    if (screens != null) {
      if (screenApp != 'tuzona') return null;
      // "A un amigo" sin pista propia (sin amigos guardados): la de Transferir, que dice la vía buena.
      final h = screens[tuzonaPage.name] ?? (tuzonaPage == TzPage.friends ? screens['transfer'] : null);
      return h == null ? null : text(h);
    }
    return l.hint == null ? null : text(l.hint!);
  }

  /// La línea espera algo que necesita sats en una wallet (pagar, bloquear, pasar fichas) o hueco
  /// para cobrar, y no alcanza porque los sats están en la otra: la pista dice que los pase (juego
  /// libre, decidido el 10 dic 2026). Null si alcanza, o si pasarlos tampoco bastaría o no se
  /// puede ahora (sin datos, mint caída, sin Marañón).
  String? get _satsElsewhere {
    final a = pendingAwait;
    final w = state.naranjita, m = state.maranon, mint = maranonMint;
    if (a == null || w == null || m == null || mint == null || state.offline || m.down.contains(mint)) return null;
    final ln = w.lightning, chips = m.balance(mint);
    // Lo que llegaría a Naranjita al pasarle todas las fichas (menos la comisión), sin pasar del hueco.
    final fromChips = min(max(0, chips - _meltFee), ln.receivable);
    String? needInNaranjita(int need) =>
        ln.sendable < need && ln.sendable + fromChips >= need ? UiStrings.hintSatsInMaranon : null;
    // De Naranjita a Marañón, la mint no cobra comisión.
    String? needInMaranon(int need) =>
        chips < need && chips + ln.sendable >= need ? UiStrings.hintSatsInNaranjita : null;
    switch (a.kind) {
      case AwaitKind.payInvoice:
        final c = clipboard == null ? null : ln.find(clipboard!);
        final inv = c != null && !c.mine && !c.paid ? c : ln.lastToPay;
        return inv == null ? null : needInNaranjita(inv.sats + inv.fee);
      case AwaitKind.lock:
        final t = state.mostron?.trades.values
            .where((t) => t.status == TradeStatus.waitingPayment && t.holdCode != null)
            .firstOrNull;
        final inv = t == null ? null : ln.find(t.holdCode!);
        // El guion bloquea desde Naranjita (con fichas también se puede, pero la historia y sus
        // cifras cuentan con Naranjita).
        return inv == null || inv.paid ? null : needInNaranjita(inv.sats + inv.fee);
      case AwaitKind.haveTokens:
        final d = a.data;
        return d is HaveTokensAwait && m.mints.contains(d.mint) && !m.down.contains(d.mint)
            ? (m.balance(d.mint) < d.amount && m.balance(d.mint) + ln.sendable >= d.amount
                  ? UiStrings.hintSatsInNaranjita
                  : null)
            : null;
      case AwaitKind.haveRoom:
        final d = a.data;
        if (d is! HaveRoomAwait) return null;
        final need = _roomSats(d);
        return ln.receivable < need && ln.receivable + ln.sendable >= need ? UiStrings.hintNoRoomInNaranjita : null;
      case AwaitKind.meltQuote || AwaitKind.melt:
        final d = a.data;
        if (d is! MeltAwait) return null;
        return needInMaranon(d.amount + (a.kind == AwaitKind.melt ? d.fee : 0));
      case AwaitKind.createInvoice:
        // Cobrar en Naranjita necesita hueco en el canal: pasar sats a Marañón lo hace.
        final d = a.data;
        if (d is! CreateInvoiceAwait || ln.receivable >= d.amount) return null;
        return ln.receivable + ln.sendable >= d.amount ? UiStrings.hintNoRoomInNaranjita : null;
      default:
        return null;
    }
  }

  /// `have_tokens` cumplido: hay [HaveTokensAwait.amount] en fichas de su mint. También cuando
  /// pasar los sats de Naranjita no bastaría o no se puede ahora (la historia nunca se queda parada).
  bool _tokensReady(HaveTokensAwait t) {
    final m = state.maranon, w = state.naranjita;
    final chips = m?.balance(t.mint) ?? 0;
    if (chips >= t.amount) return true;
    if (m == null || w == null || state.offline || m.down.contains(t.mint) || !m.mints.contains(t.mint)) return true;
    return chips + w.lightning.sendable < t.amount;
  }

  /// Los sats de `have_room`.
  int _roomSats(HaveRoomAwait r) => r.sats ?? mostronLock(r.lock!);

  /// `have_room` cumplido: caben sus sats en Naranjita. También cuando pasar sats a Marañón no
  /// haría hueco bastante o no se puede ahora (la historia nunca se queda parada).
  bool _roomReady(HaveRoomAwait r) {
    final w = state.naranjita, m = state.maranon, mint = maranonMint;
    final need = _roomSats(r);
    final ln = w?.lightning;
    if (ln == null || ln.receivable >= need) return true;
    if (m == null || mint == null || state.offline || m.down.contains(mint)) return true;
    return ln.receivable + ln.sendable < need;
  }

  /// Tras pasar sats entre Naranjita y Marañón en juego libre: si se esperaba `have_tokens` o
  /// `have_room` y ya se cumple, la historia sigue. True si siguió.
  bool _recheckTokens() {
    final d = pendingAwait?.data;
    final ready = switch (d) {
      HaveTokensAwait() when awaits(AwaitKind.haveTokens) => _tokensReady(d),
      HaveRoomAwait() when awaits(AwaitKind.haveRoom) => _roomReady(d),
      _ => false,
    };
    if (!ready) return false;
    _finishLine();
    return true;
  }

  /// Pista del botón "?" cuando la línea no trae la suya (escenas del teléfono): dónde sigue la
  /// historia o que basta un toque. No sale sola: solo con el "?".
  String? get fallbackHint {
    if (phase != Phase.story || scene.kind != 'phone' || hint != null) return null;
    final app = awaitApp[pendingAwait?.kind] ?? storyApp;
    if (!atStory && app != null && currentLine?.thought != true) return _goToHint(app);
    if (waitsForTap) return UiStrings.hintTap;
    return null;
  }

  /// "Vuelve a…" / "Abre…": dónde sigue la historia (revisión del cap. 4, punto 19). Nunca un id.
  String _goToHint(String app) {
    if (app == 'home') return UiStrings.hintGoHome;
    // En la app de la historia, pero en otra conversación: la del chat.
    if (app == storyApp && screenApp == app && chatApps.contains(app) && storyChat != null) {
      final c = conversation(storyChat);
      final name = c == null ? '' : conversationTitle(c);
      return name.isEmpty ? UiStrings.hintGoToOtherChat : UiStrings.hintGoToChat(name);
    }
    final name = UiStrings.appNames[app] ?? chapter.phone.copy(app)?.name;
    if (name == null) return UiStrings.hintGoBack;
    return _visitedApps.contains(app) ? UiStrings.hintGoTo(name) : UiStrings.hintOpen(name);
  }

  /// Cambia cuando hay progreso: otra línea o, con una pista por pantalla, otra pantalla de TuZona.
  /// El contador del globo de ayuda se reinicia con él.
  String get hintKey {
    final b = barter;
    if (b != null) {
      final bag = (b.game.bag.entries.map((e) => '${e.key}${e.value}').toList()..sort()).join(',');
      return '${scene.id}/${currentLine?.id}/barter/$bag/${b.hintLevel}';
    }
    final l = currentLine;
    final page = l?.hintScreens != null && screenApp == 'tuzona' ? tuzonaPage.name : '';
    // La pista de pasar los sats a la otra wallet cuenta como otra pista: el globo se reinicia.
    final move = _satsElsewhere == null ? '' : '/move';
    return '${scene.id}/${l?.id}/$page$move';
  }

  /// Atrás se ve en las escenas `phone`, salvo en la pantalla de bloqueo.
  bool get canGoBack => phase == Phase.story && scene.kind == 'phone' && screenApp != 'lockscreen';

  /// Mientras se espera una acción concreta, el toque genérico no hace nada.
  bool get waitsForTap {
    if (phase != Phase.story) return phase == Phase.quizDone;
    if (flashThought != null || _asideQueue.isNotEmpty || _thoughtQueue.isNotEmpty) return true;
    if (pinLocked || bluetoothReceiving) return false;
    if (crackPending) return false;
    final l = currentLine;
    // La ruedita de TuZona se para sola (script.md §2.3): el toque no la acorta.
    if (_loading) return false;
    // Un banner sin `await` se puede ignorar desde cualquier pantalla; un pensamiento se ve
    // encima de cualquier pantalla y se cierra al tocar.
    final loose = (l?.notify != null || l?.thought == true || l?.aside != null) && l?.awaitSpec == null;
    if (!atStory && !loose) return false;
    if (l == null || l.choices != null) return false;
    final a = l.awaitSpec;
    return a == null || a.kind == AwaitKind.tap || _awaitDone;
  }

  /// Pausa antes de que llegue solo el mensaje siguiente de un chat: lo que se tarda en leer este
  /// (0,7 s más 30 ms por carácter, entre 0,9 y 3,5 s).
  static Duration incomingPause(String text) => Duration(milliseconds: (700 + 30 * text.runes.length).clamp(900, 3500));

  /// Tope de la pausa de un chat cuando se alarga por la letra grande.
  static const maxIncomingPause = Duration(seconds: 5);

  /// Con la letra del sistema más grande que la normal (`textScale` > 1) se lee más despacio: la
  /// pausa se multiplica por esa escala, hasta [maxIncomingPause]. Con escala 1 o menor no cambia.
  static Duration scaleIncomingPause(Duration pause, double textScale) {
    if (!(textScale > 1)) return pause;
    final ms = (pause.inMilliseconds * textScale).round();
    final cap = maxIncomingPause.inMilliseconds;
    return Duration(milliseconds: ms > cap ? cap : ms);
  }

  /// En un chat, los mensajes llegan solos (pedido por la persona tras jugar el capítulo 1, 9 dic
  /// 2026): si la línea en curso es un mensaje ya a la vista en la conversación donde está la
  /// historia, devuelve la pausa hasta pasar a la siguiente. Un toque también la pasa. No se
  /// aplica a pensamientos, decisiones, banners sin abrir ni líneas que esperan una acción.
  Duration? get autoAdvanceIn {
    if (phase != Phase.story || scene.kind != 'phone' || _loading || !waitsForTap) return null;
    final l = currentLine;
    if (l == null || l.text == null || l.thought || l.choices != null) return null;
    // Los subtítulos de una llamada avanzan con toques (script.md §7.4).
    if (l.callWith != null) return null;
    if (l.awaitSpec != null && !_awaitDone) return null;
    // Un `notify` cuenta como a la vista si su chat está abierto (llegó sin banner o se tocó el
    // banner); un banner sin abrir sigue pidiendo un toque.
    final notifyInView = _notifyInView(l);
    if (l.notify != null && !_awaitDone && !notifyInView) return null;
    if (l.aside != null) return null;
    final inMostronChat = l.trade != null && screenApp == 'mostron' && mostronPage == 'chat' && mostronSel == l.trade;
    if (!inMostronChat && !notifyInView && (!chatApps.contains(storyApp) || !atStory || storyChat == null)) {
      return null;
    }
    return incomingPause(text(l.text!));
  }

  /// Identifica la línea en curso (para no pasar otra por error con un temporizador viejo).
  String get lineKey => '${scene.id}/$_index/$_awaitDone';

  bool get canSkip =>
      phase == Phase.story &&
      scene.skippable &&
      scene.next != null &&
      (scene.kind == 'phone' || scene.kind == 'comic' || scene.kind == 'minigame') &&
      state.seen.contains(scene.id);

  /// Texto de la última línea mostrada antes de `end`. El motor no pone pantalla de cierre propia
  /// (script.md §1): al terminar, se queda en la última pantalla del guion con este texto.
  String get endText {
    final ref = state.endLine?.split('/');
    if (ref == null || ref.length != 2) return '';
    final sc = chapter.sceneIndex[ref[0]];
    final idx = sc?.lineIndex[ref[1]];
    final t = idx == null ? null : sc!.lines[idx].text;
    return t == null ? '' : text(t);
  }

  /// Sustituye los placeholders (`{nombre}`, `{salario}`, `{fichas}`, `{hueco}`…) y elige la
  /// variante de género.
  String text(GText t) => fill(t.resolve(gender));

  /// Además, el espacio de los miles ("9 800", "10 000") pasa a ser uno que no parte la línea
  /// ([keepNumbersTogether]): así una cifra nunca queda partida entre dos renglones.
  String fill(String s) => keepNumbersTogether(
    s
        .replaceAll('{nombre}', state.name ?? '')
        .replaceAll('{ln_address}', state.naranjita?.lnAddress ?? '')
        .replaceAll('{salario}', '${chapter.salary?.cupAt(state.momentId) ?? ''} CUP')
        // Lo que hay de verdad: las fichas de Marañón y el hueco de Naranjita (en juego libre se
        // pasan sats de una a otra, y una cifra fija del guion podría mentir).
        .replaceAll('{fichas}', UiStrings.groupThousands(state.maranon?.total ?? 0))
        .replaceAll('{hueco}', UiStrings.groupThousands(state.naranjita?.lightning.receivable ?? 0))
        .replaceAllMapped(_cupPlaceholder, (m) => cupText(m[1]!))
        .replaceAllMapped(_satsPlaceholder, (m) {
          final s = m[1] == 'lock' ? mostronLock(m[2]!) : orderSats(m[2]!) ?? 0;
          return UiStrings.sats(s);
        }),
  );

  /// Lo que ofrece Apklisto ahora: nada hasta [GameState.storeOpen]. Las copias de una app dejan
  /// de salir cuando la buena ya está instalada.
  List<StoreItem> get storeItems => state.storeOpen
      ? [
          for (final i in chapter.phone.store)
            if (!_updateHeld(i)) i,
        ]
      : const [];

  /// Una actualización no sale en Apklisto hasta la escena del guion que la pide (`await: {update:
  /// X}`): en el capítulo 6, la 1.4 de Naranjita llega en E6b aunque Apklisto se abra en E3 para
  /// instalar Mostrón. Si el capítulo no la pide en ninguna escena, sale desde el principio.
  bool _updateHeld(StoreItem i) {
    if (!updateAvailable(i)) return false;
    bool asks(Scene sc) => sc.lines.any((l) => l.awaitSpec?.kind == AwaitKind.update && l.awaitSpec?.value == i.app);
    final scenes = chapter.scenes.where(asks).toList();
    if (scenes.isEmpty) return false;
    return !scenes.any((sc) => sc == scene || state.seen.contains(sc.id));
  }

  /// La lista de la pantalla de inicio de Apklisto: lo que ofrece ahora el capítulo y lo que
  /// ofrecían los anteriores (sin repetir; las copias de los capítulos anteriores ya no salen).
  List<StoreItem> get shelfItems {
    final now = storeItems;
    final past = <String, StoreItem>{};
    for (final i in pastStore) {
      if (!now.any((n) => n.app == i.app)) {
        past[i.app] = StoreItem(i.app, i.text, publisher: i.publisher, version: i.version);
      }
    }
    return [...now, ...past.values];
  }

  /// La copia sale en Apklisto mientras no esté instalada la buena; y una copia desinstalada no
  /// vuelve a salir ni se puede reinstalar (script.md §2.1, 9 dic 2026).
  bool copyOffered(StoreItem item, StoreCopy c) =>
      isInstalled(c.id) || (!isInstalled(item.app) && !state.phone.removed.contains(c.id));

  /// Nombre visible de un personaje. Nunca el id interno: si falta, vacío.
  String speakerName(String speaker) => speaker == 'player' ? (state.name ?? '') : (characterNames[speaker] ?? '');

  /// Eventos de animación pendientes; la interfaz los recoge y los reproduce en orden.
  List<EngineEvent> takeEvents() {
    final out = List.of(_events);
    _events.clear();
    return out;
  }

  // --- Acciones del jugador -----------------------------------------------------------

  /// Toque genérico para seguir.
  void advance() {
    if (phase == Phase.quizDone) {
      _finishQuiz();
      return;
    }
    if (flashThought != null && phase == Phase.story) {
      flashThought = null;
      _changed();
      return;
    }
    if (_thoughtQueue.isNotEmpty && phase == Phase.story) {
      _thoughtQueue.removeAt(0);
      _changed();
      return;
    }
    if (_asideQueue.isNotEmpty && phase == Phase.story) {
      _asideQueue.removeAt(0);
      _changed();
      return;
    }
    if (crackPending) return;
    if (phase != Phase.story || !waitsForTap) return;
    _finishLine();
  }

  // --- El teléfono se cae (`effect: crack`) ---

  /// La animación de la caída está en curso: la historia sigue en [crackDone].
  bool crackPending = false;

  /// Lo que dura la caída (la interfaz llama a [crackDone]).
  static const crackTime = Duration(milliseconds: 1500);

  void crackDone() {
    if (!crackPending) return;
    crackPending = false;
    _index++;
    _run();
  }

  /// Duración de la ruedita de TuZona (propiedad `loading`, script.md §2.3).
  static const loadingTime = Duration(seconds: 5);

  /// La ruedita se para sola: la interfaz lo llama a los [loadingTime]. Excepción consciente a
  /// "nada avanza por tiempo": es respuesta de la interfaz, no de la historia.
  void loadingDone() {
    if (!_loading || phase != Phase.story) return;
    _loading = false;
    // Con `tuzona.loading`, la transferencia sale bien y queda en el Historial (script.md §2.3.1).
    final t = transfer;
    if (tuzonaWorks && t != null) {
      final amount = int.tryParse(transferAmount ?? '') ?? 0;
      final entry = TzEntry(
        amount: -amount,
        op: t.op ?? '',
        time: now24(),
        card: t.card,
        bank: t.bank,
        note: _typedNote ?? (t.note == null ? '' : fill(t.note!)),
        mobile: _typedMobile ?? t.mobile,
      );
      (state.tuzona ??= TuzonaState()).entries.add(entry);
      // Como EnZona: tras "Transferencia realizada", los Detalles de la transferencia.
      tuzonaDetail = entry;
      tuzonaPage = TzPage.details;
      _tzDetailsAfterPay = true;
    }
    _run();
  }

  /// Lo que gira la ruedita: `tuzona.loading` segundos (sale bien) o 5 (sale el error del guion).
  Duration get loadingDuration => Duration(seconds: chapter.tuzona?.loading ?? loadingTime.inSeconds);

  /// TuZona funciona en este capítulo (`tuzona.loading`).
  bool get tuzonaWorks => chapter.tuzona?.loading != null;

  void choose(int i) {
    final l = currentLine;
    if (phase != Phase.story || !atStory || l?.choices == null || i < 0 || i >= l!.choices!.length) return;
    _go(l.choices![i].goto);
  }

  /// Toque en el banner.
  void tapBanner() {
    final b = banner;
    if (b == null) return;
    if (!b.opensApp || !awaits(AwaitKind.notification)) {
      // Sin `await` (o con otro): tocar el banner abre su app, y el chat si es de mensajería, como
      // en un teléfono (decidido por la persona, 10 dic 2026). La historia sigue con el toque
      // normal; si el guion espera abrir esa app, se cumple como al tocar su icono.
      banner = null;
      _openFromBanner(b);
      _changed();
      return;
    }
    banner = null;
    if (b.app == 'mostron') {
      // El aviso de Mostrón abre el chat de la operación o la operación (script.md §2.9.2).
      final k = b.chatKey ?? '';
      if (k.startsWith('chat:')) mostronGo('chat', k.substring(5), notify: false);
      if (k.startsWith('trade:')) mostronGo('trade', k.substring(6), notify: false);
      _moveStory('mostron', null);
      _finishLine();
      return;
    }
    _moveStory(b.app, b.chatKey);
    // En una app que no es mensajería (Apklisto, Naranjita…), el aviso ya se leyó en el banner:
    // la línea se cumple al tocarlo. Si no, la historia esperaría un toque que el contenido de la
    // app se queda (bug del 9 dic 2026: la historia se quedaba en Apklisto).
    if (!chatApps.contains(b.app)) {
      if (b.app == 'apklisto') {
        final upd = storeItems.where(updateAvailable).firstOrNull;
        apklistoQuery = '';
        apklistoSelected = upd?.app;
      }
      _finishLine();
      return;
    }
    if (b.app == 'apklisto') {
      // El aviso de una actualización abre su ficha (script.md §2.1).
      final upd = storeItems.where(updateAvailable).firstOrNull;
      apklistoQuery = '';
      apklistoSelected = upd?.app;
    }
    _awaitDone = true; // El mensaje ya está en el chat: se lee y se toca para seguir.
    _changed();
  }

  void _openFromBanner(NotificationBanner b) {
    if (phase != Phase.story || scene.kind != 'phone' || !isInstalled(b.app)) return;
    openApp(b.app);
    if (screenApp != b.app) return;
    final k = b.chatKey;
    if (b.app == 'mostron') {
      if (k != null && k.startsWith('chat:')) mostronGo('chat', k.substring(5), notify: false);
      if (k != null && k.startsWith('trade:')) mostronGo('trade', k.substring(6), notify: false);
    } else if (k != null && chatApps.contains(b.app)) {
      openChat(k);
    }
  }

  /// Atrás, como en Android. Nunca hace avanzar la historia:
  /// - en una mensajería, desde una conversación (o desde "Añadir por alias") vuelve a la lista de chats;
  /// - desde la lista o desde cualquier otra app, vuelve a la pantalla de inicio.
  void goBack() {
    if (!canGoBack || screenApp == 'home') return;
    // En Apklisto, Atrás primero cierra la ficha y vuelve a la lista o a la búsqueda.
    if (screenApp == 'apklisto' && apklistoSelected != null) {
      apklistoSelected = null;
      _changed();
      return;
    }
    if (screenApp == 'mostron' && mostronBack()) {
      _changed();
      return;
    }
    if (screenApp == 'notes' && notesWords && notesWordStack.isNotEmpty) {
      notesWordStack.removeLast();
      _changed();
      return;
    }
    if (screenApp == 'notes' && notesWords) {
      notesWords = false;
      _changed();
      return;
    }
    // Capítulo 7: durante una llamada, Atrás no cuelga; Balsa vuelve a la página anterior; Ajustes
    // y Contactos, a la pantalla de antes.
    if (_callWith != null) return;
    if (screenApp == 'browser' && _browserBack()) {
      _changed();
      return;
    }
    if (screenApp == 'settings' && settingsPage != null) {
      settingsPage = switch (settingsPage) {
        'pin1' || 'pin2' => 'lock',
        'lock' => 'security',
        _ => null,
      };
      pinDots = 0;
      _changed();
      return;
    }
    if (chatApps.contains(screenApp) && contactSheet != null) {
      contactSheet = null;
      _changed();
      return;
    }
    if (chatApps.contains(screenApp) && contactsOpen && openChatKey == null) {
      contactsOpen = false;
      _changed();
      return;
    }
    if (chatApps.contains(screenApp) && (openChatKey != null || aliasFormOpen)) {
      openChatKey = null;
      aliasFormOpen = false;
    } else {
      if (screenApp == 'naranjita') naranjitaOpenCode = null;
      screenApp = 'home';
      openChatKey = null;
      aliasFormOpen = false;
    }
    _changed();
  }

  /// Susurro: abre el formulario "Añadir por alias" (Atrás lo cierra y vuelve a la lista).
  void openAliasForm() {
    if (screenApp != 'susurro' || openChatKey != null) return;
    aliasFormOpen = true;
    _changed();
  }

  /// Icono de la pantalla de inicio (o **Abrir** en Apklisto).
  ///
  /// - La app que espera el guion (`await: {app: …}`) se abre y la historia sigue.
  /// - La app donde está la historia se reabre donde estaba.
  /// - Cualquier otra app instalada se abre solo para mirar.
  void openApp(String app) {
    if (phase != Phase.story || scene.kind != 'phone') return;
    if (awaitedApp == app) {
      _moveStory(app, null);
      // Naranjita la primera vez: el `await` se cumple al tocar Empezar (script.md §2.5). Tras
      // actualizarla, al tocar Seguir en las Novedades (script.md §2.1).
      final w = state.naranjita;
      if (app == 'naranjita' && _naranjitaGate(w)) {
        _changed();
        return;
      }
      // Mostrón la primera vez: se cumple al tocar Empezar (script.md §2.9).
      if (app == 'mostron' && !(state.mostron?.welcomed ?? false)) {
        _changed();
        return;
      }
      // Marañón sin mints: se cumple al tocar Añadir una mint (script.md §2.8).
      if (app == 'maranon' && (state.maranon?.mints.isEmpty ?? true)) {
        _changed();
        return;
      }
      // `{app: mostron, screen: disputes}` (script.md §2.9.7): se cumple en Chat › Disputas.
      if (app == 'mostron' && pendingAwait!.data == 'disputes') {
        if (mostronPage == 'chats' && mostronDisputes) {
          _finishLine();
        } else {
          _changed();
        }
        return;
      }
      _finishLine();
      return;
    }
    aliasFormOpen = false;
    contactsOpen = false;
    contactSheet = null;
    if (app == 'settings') settingsPage = null;
    if (app == 'browser' && screenApp != 'browser') {
      _browserFrom = null;
      _browserHistory.clear();
    }
    final copy = chapter.phone.copy(app);
    if (copy != null && isInstalled(app)) {
      screenApp = app;
      openChatKey = null;
      // La primera vez, su escena de desvío (script.md §2.1).
      final d = copy.onOpen;
      // Solo mientras se espera instalar la app buena de la que es copia.
      final good = chapter.phone.store.where((i) => i.copies.contains(copy)).first.app;
      final waitingGood = awaits(AwaitKind.install) && pendingAwait!.value == good;
      if (d != null && waitingGood && !inDetour && !state.seen.contains(d) && chapter.sceneIndex.containsKey(d)) {
        _startDetour(d);
        return;
      }
    } else if (app == storyApp) {
      screenApp = storyApp;
      openChatKey = storyChat;
    } else if (isInstalled(app)) {
      screenApp = app;
      openChatKey = null;
    } else {
      return;
    }
    _changed();
  }

  /// Toque en una conversación de la lista.
  void openChat(String key) {
    final c = conversation(key);
    if (c == null || c.app != screenApp) return;
    openChatKey = key;
    aliasFormOpen = false;
    contactsOpen = false;
    contactSheet = null;
    // Abrir a mano el chat de un banner que no espera nada lo da por visto, como en un teléfono.
    final b = banner;
    if (b != null && !b.opensApp && b.chatKey == key) banner = null;
    _barterOpened(c);
    _changed();
  }

  // --- El trueque en el teléfono (`view: chat`, script.md §12.3.1) ---

  BarterChat? _barterChat;

  /// El trueque `view: chat` que espera la línea en curso (`await: {barter: …}`).
  BarterSpec? get barterSpec {
    final a = pendingAwait;
    if (a?.kind != AwaitKind.barter) return null;
    final mg = chapter.minigames[a!.value];
    return mg is BarterSpec && mg.chat ? mg : null;
  }

  /// Partida del trueque en curso (se retoma del guardado si se cerró la app a mitad).
  BarterChat? get barter {
    final s = barterSpec;
    if (s == null) return null;
    return _barterChat ??= state.barter == null ? BarterChat(s) : BarterChat.fromJson(s, state.barter!);
  }

  /// Nombre visible de un vecino del trueque (el de su chat privado).
  String barterName(BarterNeighbor n) => text(n.name);

  /// El vecino del trueque cuyo privado es [c], si lo es.
  BarterNeighbor? barterNeighborIn(Conversation? c) {
    final s = barterSpec;
    if (c == null || s == null || c.app != s.app || c.name == null) return null;
    return s.neighbors.where((n) => barterName(n) == c.name).firstOrNull;
  }

  /// Seña de un vecino (`phone.contacts`), por su nombre.
  String? signOf(String? name) =>
      name == null ? null : state.phone.signs[name] ?? state.phone.signs[state.phone.copies[name]];

  /// Avatar de un contacto que es el icono de una app (`phone.contacts[].icon`).
  String? iconOf(String? name) =>
      name == null ? null : state.phone.icons[name] ?? state.phone.icons[state.phone.copies[name]];

  /// [name] es un vecino del trueque en el teléfono de [app] (su publicación abre su privado).
  bool isBarterNeighborName(String name, String app) =>
      (barterSpec?.app == app) &&
      chapter.minigames.values.any(
        (m) => m is BarterSpec && m.chat && m.app == app && m.neighbors.any((n) => barterName(n) == name),
      );

  /// Tocar una publicación de un grupo de [sender]: abre su privado si es un vecino del trueque
  /// (script.md §7.1). Devuelve false si no lo es.
  bool openPrivate(String sender) {
    final app = screenApp;
    if (app == null || !chatApps.contains(app) || barterSpec == null) return false;
    final isNeighbor = chapter.minigames.values.any(
      (m) => m is BarterSpec && m.chat && m.app == app && m.neighbors.any((n) => barterName(n) == sender),
    );
    if (!isNeighbor) return false;
    final c = _named(app, sender);
    openChatKey = c.key;
    aliasFormOpen = false;
    _barterOpened(c);
    _changed();
    return true;
  }

  void _barterOpened(Conversation c) {
    final b = barter;
    final n = barterNeighborIn(c);
    if (b == null || n == null) return;
    _barterPost(n, b.open(n.id));
    _saveBarter();
  }

  void _barterPost(BarterNeighbor n, List<BarterMsg> msgs) {
    final s = barterSpec!;
    final c = _named(s.app!, barterName(n));
    for (final m in msgs) {
      final String body;
      if (m.caption != null) {
        final it = s.items[m.caption!.item];
        final label = it == null ? '' : text(it.label);
        body = it != null && it.divisible ? '${m.caption!.qty} $label' : label;
      } else {
        body = m.text == null ? '' : text(m.text!);
      }
      final msg = ChatMessage(
        serial: state.phone.serial++,
        speaker: m.player ? 'player' : 'system',
        speakerName: m.player ? speakerName('player') : barterName(n),
        text: body,
        received: !m.player,
        photo: m.photo,
      );
      c.messages.add(msg);
      c.updated = msg.serial;
    }
  }

  /// **Preguntar** en el privado de [id].
  void barterAsk(String id) => _barterDo(id, (b) => b.ask(id));

  /// **Ofrecer…** → **Enviar**: [qty] de [item] a [id].
  void barterOffer(String id, String item, int qty) => _barterDo(id, (b) => b.offer(id, item, qty));

  /// Respuesta rápida al trato con `offer` (Aceptar el trato / Mejor no).
  void barterConfirm(bool accept) {
    final b = barter;
    final c = b?.confirming;
    if (b == null || c == null) return;
    _barterDo(c.neighbor, (b) => b.confirm(accept));
  }

  void _barterDo(String id, List<BarterMsg> Function(BarterChat b) f) {
    final b = barter;
    if (b == null || phase != Phase.story) return;
    final n = b.neighbor(id);
    _barterPost(n, f(b));
    _saveBarter();
    _changed();
  }

  /// Fin de la mini viñeta de entrega: el cambio se aplica. Con el `goal` en la jaba, la línea que
  /// esperaba el trueque se cumple.
  void barterHandoverDone() {
    final b = barter;
    if (b == null || b.handover == null) return;
    b.handoverDone();
    if (b.won) {
      state.barter = null;
      _barterChat = null;
      _finishLine();
      return;
    }
    _saveBarter();
    _changed();
  }

  /// **Empezar el trueque otra vez** (callejón sin salida): jaba, vecinos y contador vuelven al
  /// principio; los mensajes de los privados se quedan, con una línea de separación.
  void barterRestart() {
    final b = barter;
    if (b == null || !b.deadEnd) return;
    b.restart();
    final s = barterSpec!;
    for (final n in s.neighbors) {
      final c = state.phone.chats.where((c) => c.app == s.app && c.name == barterName(n)).firstOrNull;
      if (c == null || c.messages.isEmpty) continue;
      c.messages.add(ChatMessage(serial: state.phone.serial++, speaker: 'system', speakerName: '', text: ''));
    }
    _saveBarter();
    _changed();
  }

  /// El globo de pista se cerró: la próxima vez, la pista siguiente.
  void hintClosed() {
    final b = barter;
    if (b == null) return;
    b.hintSeen();
    _changed();
  }

  /// Espera hasta la pista: 25–30 s en el trueque (leer chats lleva su tiempo), 15 s en el resto.
  Duration get hintDelay => barter != null ? const Duration(seconds: 27) : const Duration(seconds: 15);

  /// Guarda el trueque a mitad: la partida de la entrada de la escena, con el estado del trueque y
  /// los privados de los vecinos tal como están (script.md §12.3.1).
  void _saveBarter() {
    final b = barter;
    final s = barterSpec;
    if (b == null || s == null) return;
    state.barter = b.toJson();
    final saved = _entry.copy()..barter = state.barter;
    saved.phone.serial = state.phone.serial;
    for (final n in s.neighbors) {
      final live = state.phone.chats.where((c) => c.app == s.app && c.name == barterName(n)).firstOrNull;
      if (live == null) continue;
      saved.phone.chats
        ..removeWhere((c) => c.key == live.key)
        ..add(live.copy());
    }
    onSave?.call(saved);
  }

  /// Apklisto: **Instalar**. Solo instala lo que el guion espera (`await: {install: …}`).
  /// Empieza la descarga: la app queda instalada y la historia sigue en [installDone].
  bool install(String app) {
    if (installing != null || phase != Phase.story || screenApp != 'apklisto' || isInstalled(app)) return false;
    // Sin datos, Apklisto no descarga nada (script.md §2.7).
    if (state.offline) return false;
    // Las copias se instalan siempre; la app buena, solo cuando el guion la espera.
    final ok =
        (chapter.phone.copy(app) != null && !state.phone.removed.contains(app)) ||
        (awaits(AwaitKind.install) && pendingAwait!.value == app);
    if (!ok) return false;
    installing = app;
    _changed();
    return true;
  }

  /// Versión instalada de una app con versiones (hoy, solo Naranjita). Null: sin versiones.
  String? installedVersion(String app) => app == 'naranjita' && isInstalled(app) ? state.naranjita?.version : null;

  /// [item] es una actualización: la app está instalada y la tienda trae una versión mayor.
  bool updateAvailable(StoreItem item) {
    final have = installedVersion(item.app);
    final offer = item.version;
    return have != null && offer != null && compareVersions(offer, have) > 0;
  }

  /// Apklisto: **Actualizar** (script.md §2.1). Como instalar: "Descargando…", "Instalando…" y
  /// la historia sigue en [installDone]. Actualizar no borra nada.
  bool update(String app) {
    if (installing != null || phase != Phase.story || screenApp != 'apklisto') return false;
    final item = storeItems.where((i) => i.app == app).firstOrNull;
    if (item == null || !updateAvailable(item)) return false;
    installing = app;
    updating = true;
    _changed();
    return true;
  }

  void _applyUpdate(String app) {
    final item = chapter.phone.store.where((i) => i.app == app).firstOrNull;
    final w = state.naranjita;
    if (app != 'naranjita' || item?.version == null || w == null) return;
    w.version = item!.version!;
    w.whatsNewPending = true;
  }

  /// Fin de la descarga y la instalación (la interfaz lo llama a los [installTime]).
  void installDone() {
    final app = installing;
    if (app == null) return;
    installing = null;
    if (updating) {
      updating = false;
      _applyUpdate(app);
      if (awaits(AwaitKind.update) && pendingAwait!.value == app) {
        if (screenApp == 'apklisto') _storyHere();
        _finishLine();
      } else {
        _changed();
      }
      return;
    }
    _addApp(app);
    if (awaits(AwaitKind.install) && pendingAwait!.value == app) {
      if (screenApp == 'apklisto') _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  void _addApp(String app) {
    final copy = chapter.phone.copy(app);
    if (copy != null) state.vars.addAll(copy.onInstall);
    state.phone.removed.remove(app);
    if (!state.phone.installedExtra.contains(app)) state.phone.installedExtra.add(app);
    if (app == 'naranjita' && state.naranjita == null) {
      final version = chapter.naranjitaVersion ?? '1.0';
      // Desde la 1.2, instalar no crea la wallet: la Bienvenida ofrece crear o recuperar.
      final w = naranjitaHas(version, Feature.backup)
          ? NaranjitaState(version: version)
          : NaranjitaState(mnemonic: newGameMnemonic(), version: version);
      state.naranjita = w;
      _requestAddress(w);
    }
    if (app == 'maranon' && state.maranon == null) {
      state.maranon = MaranonState(version: chapter.maranon?.version ?? '1.0');
    }
    if (app == 'mostron') state.mostron ??= MostronState();
  }

  /// Icono de una app (`assets/icons/<id>.webp`).
  String appIcon(String app) {
    final c = chapter.phone.copy(app);
    return c == null ? app : (c.icon ?? c.id);
  }

  // --- Desvíos (script.md §2.1) ---

  /// Línea interrumpida por un desvío: al terminar el desvío, la historia vuelve ahí.
  ({String scene, int index, String? app, String? chat, Scene from})? _detourReturn;

  bool get inDetour => _detourReturn != null;

  void _startDetour(String sceneId) {
    _detourReturn = (scene: scene.id, index: _index, app: storyApp, chat: storyChat, from: scene);
    final here = screenApp;
    final d = chapter.sceneIndex[sceneId]!;
    scene = d;
    _index = 0;
    _awaitDone = false;
    banner = null;
    composer = null;
    storyApp = d.app ?? here;
    storyChat = null;
    screenApp = d.app ?? here;
    openChatKey = null;
    _run();
  }

  /// Fin del desvío: vuelve a la línea que esperaba, sin repetir la escena.
  void _endDetour() {
    final r = _detourReturn!;
    _detourReturn = null;
    state.seen.add(scene.id);
    scene = r.from;
    state.sceneId = r.scene;
    _index = r.index;
    _awaitDone = false;
    storyApp = r.app;
    storyChat = r.chat;
    _run();
  }

  // --- Naranjita (script.md §2.5) ---

  NaranjitaState? get naranjita => state.naranjita;

  void _requestAddress(NaranjitaState w) {
    final m = w.mnemonic;
    if (m == null) return;
    final path = w.receivePathNow;
    final cb = onWalletCreated;
    if (cb != null) {
      cb(m, path);
    } else {
      setNaranjitaAddress(m, deriveRegtestAddress(m, path: path), path: path);
    }
  }

  /// La dirección derivada de [mnemonic] en [path] ya está lista (si la wallet y la dirección que
  /// toca siguen siendo esas).
  void setNaranjitaAddress(String mnemonic, String address, {String path = receivePath}) {
    final w = state.naranjita;
    if (w == null || w.mnemonic != mnemonic || w.receivePathNow != path || !isGameAddress(address)) return;
    w.address = address;
    // También en el guardado de la escena: la dirección es una caché de la semilla.
    final saved = _entryReady ? _entry.naranjita : null;
    if (saved != null && saved.mnemonic == mnemonic && saved.receivePathNow == path) saved.address = address;
    _changed();
  }

  bool get _entryReady {
    try {
      _entry;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Bienvenida de Naranjita → **Empezar**.
  void naranjitaStart() {
    final w = state.naranjita;
    if (w == null || w.welcomed || screenApp != 'naranjita') return;
    w.welcomed = true;
    if (awaitedApp == 'naranjita') {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  /// La historia pasa a la app que está en pantalla (el jugador acaba de hacer en ella lo que
  /// esperaba el guion), para que las pistas no le manden a otro sitio.
  void _storyHere() {
    final app = screenApp;
    if (app == null || app == 'home' || app == 'lockscreen') return;
    storyApp = app;
    storyChat = chatApps.contains(app) ? openChatKey : null;
  }

  /// Novedades tras actualizar → **Seguir**.
  void naranjitaContinue() {
    final w = state.naranjita;
    if (w == null || !w.whatsNewPending || screenApp != 'naranjita') return;
    w.whatsNewPending = false;
    if (awaitedApp == 'naranjita') {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  /// Naranjita 1.1: tocar un movimiento (Detalles), **Ver el bloque** y la transacción del jugador
  /// dentro de su bloque (script.md §6). Fuera de su `await`, solo navegan (lo hace la interfaz).
  void naranjitaTxDetails() => _naranjitaAction(AwaitKind.txDetails);
  void naranjitaViewBlock() => _naranjitaAction(AwaitKind.viewBlock);
  void naranjitaFindTx() => _naranjitaAction(AwaitKind.findTx);

  /// Acciones de Naranjita que el jugador ya hizo antes de que el guion las pidiera en esta escena
  /// (por ejemplo, abrir el bloque mientras aún se espera otra cosa): cuando llega su línea, se
  /// cumple sola, como un `install` ya hecho.
  final Set<AwaitKind> _doneAhead = {};

  /// La app en la que se cumple cada acción del jugador (para que la historia y las pistas sepan
  /// dónde está).
  static const awaitApp = {
    AwaitKind.txDetails: 'naranjita',
    AwaitKind.viewBlock: 'naranjita',
    AwaitKind.findTx: 'naranjita',
    AwaitKind.copyAddress: 'naranjita',
    AwaitKind.createWallet: 'naranjita',
    AwaitKind.wipeWallet: 'naranjita',
    AwaitKind.restoreWallet: 'naranjita',
    AwaitKind.openChannel: 'naranjita',
    AwaitKind.createInvoice: 'naranjita',
    AwaitKind.scan: 'naranjita',
    AwaitKind.payInvoice: 'naranjita',
    AwaitKind.lnDetails: 'naranjita',
    AwaitKind.tryPay: 'naranjita',
    AwaitKind.pasteInvoice: 'naranjita',
    AwaitKind.createLnAddress: 'naranjita',
    AwaitKind.copyLnAddress: 'naranjita',
    AwaitKind.hwAdd: 'naranjita',
    AwaitKind.hwRemove: 'naranjita',
    AwaitKind.sendOnchain: 'naranjita',
    AwaitKind.accelerate: 'naranjita',
    AwaitKind.swap: 'naranjita',
    AwaitKind.addMint: 'maranon',
    AwaitKind.mintTokens: 'maranon',
    AwaitKind.meltQuote: 'maranon',
    AwaitKind.melt: 'maranon',
    AwaitKind.install: 'apklisto',
    AwaitKind.update: 'apklisto',
    AwaitKind.pay: 'tuzona',
    AwaitKind.retry: 'tuzona',
    AwaitKind.tuzonaMovements: 'tuzona',
    AwaitKind.chooseNode: 'mostron',
    AwaitKind.openOrder: 'mostron',
    AwaitKind.takeOrder: 'mostron',
    AwaitKind.submitInvoice: 'mostron',
    AwaitKind.fiatSent: 'mostron',
    AwaitKind.rate: 'mostron',
    AwaitKind.createOrder: 'mostron',
    AwaitKind.lock: 'mostron',
    AwaitKind.release: 'mostron',
    AwaitKind.releaseAttempt: 'mostron',
  };

  void _naranjitaAction(AwaitKind k) {
    if (phase != Phase.story || screenApp != 'naranjita') return;
    // Encontrar la transacción implica haber visto el bloque, y ver el bloque, el detalle.
    final implied = {
      k,
      if (k == AwaitKind.findTx) AwaitKind.viewBlock,
      if (k == AwaitKind.findTx || k == AwaitKind.viewBlock) AwaitKind.txDetails,
    };
    final pending = pendingAwait?.kind;
    if (pending == null || !implied.contains(pending)) {
      // Hecho por adelantado: cuando llegue su línea, se cumplirá sola.
      _doneAhead.addAll(implied);
      return;
    }
    // Lo que se esperaba (o algo que lo implica): la línea se cumple, y las siguientes que ya
    // están hechas pasan solas.
    _doneAhead.addAll(implied.difference({pending}));
    _storyHere();
    _finishLine();
  }

  /// Capítulo jugado suelto (`naranjita.fallback`) y cadena de la 1.1 (`chain.confirmations`),
  /// script.md §2.5. No hace nada si ya están.
  void _prepareNaranjita() {
    // `maranon.fallback` (script.md §2.9.6): Marañón con sus fichas, al empezar el capítulo suelto.
    final mr = chapter.maranon;
    if (mr?.fallbackMint != null &&
        state.maranon == null &&
        state.seen.isEmpty &&
        state.phoneLook == null &&
        chapter.phone.installed.contains('maranon')) {
      state.maranon = MaranonState(version: mr!.version)
        ..mints.add(mr.fallbackMint!)
        ..add(mr.fallbackMint!, mr.fallbackTokens);
    }
    final spec = chapter.naranjita;
    if (spec == null) return;
    // Solo al empezar el capítulo suelto: tras `new_phone` (o al retomar más adelante) no hay
    // Naranjita y no se vuelve a poner.
    if ((spec.fallbackReceive != null ||
            spec.fallbackChannel != null ||
            spec.fallbackOnchain != null ||
            spec.fallbackHwBalance.isNotEmpty) &&
        state.naranjita == null &&
        state.seen.isEmpty &&
        state.phoneLook == null) {
      final w = NaranjitaState(
        mnemonic: newGameMnemonic(),
        welcomed: true,
        version: spec.fallbackVersion ?? '1.0',
        movements: [
          if (spec.fallbackReceive != null)
            NaranjitaMovement(spec.fallbackReceive!, confirmed: true, day: chapter.number - 1),
          if (spec.fallbackOnchain != null)
            NaranjitaMovement(spec.fallbackOnchain!, confirmed: true, day: chapter.number - 1),
        ],
      );
      // `fallback.channel` (1.3): el canal ya confirmado, todo de tu lado (script.md §2.5).
      if (spec.fallbackChannel != null) {
        w.addConfirmedChannel(spec.fallbackChannel!, day: chapter.number - 1);
        // `fallback.local` (capítulo 6): lo que queda de tu lado; el resto, del otro lado.
        final local = spec.fallbackLocal;
        if (local != null) w.lightning.channel!.local = local.clamp(0, spec.fallbackChannel!);
      }
      // `fallback.verified` (1.2 o mayor): la copia, ya comprobada.
      if (spec.fallbackVerified) {
        w.verified = true;
        w.backupPrint = seedPrint(w.mnemonic!);
      }
      state.naranjita = w;
      if (!isInstalled('naranjita')) state.phone.installedExtra.add('naranjita');
      _requestAddress(w);
      // Capítulo 9 jugado suelto: Cajita ya vinculada con su saldo heredado del cap. 8.
      if (spec.fallbackHwBalance.isNotEmpty || spec.fallbackCajitaPassphraseOn) {
        final hwMap = spec.fallbackHwBalance;
        final hwBal = hwMap.isEmpty
            ? 0
            : (state.vars['acelero'] == 1 ? hwMap['acelero_1'] : hwMap['acelero_0']) ?? hwMap.values.first;
        final mode = state.strVars['cajita_modo'] ?? 'stored';
        final c = CajitaState(
          mode: mode,
          passphraseOn: spec.fallbackCajitaPassphraseOn,
          pinSet: mode == 'stored',
          addedToNaranjita: true,
          balanceSats: hwBal,
          movements: [if (hwBal > 0) CajitaMovement(amount: hwBal, incoming: true, blockHeight: 1)],
        );
        state.cajita = c;
        ensureCajitaWallet();
      }
    }
    final c = spec.confirmations;
    if (c != null && naranjitaHas(spec.version, Feature.blocks)) state.naranjita?.ensureChain(c);
    // Naranjita 1.4 sin dirección heredada (capítulo 7 o siguiente jugado suelto): la de
    // `ln_address` (el primer apodo, o `fallback.ln_address`). En el capítulo que la crea, no.
    final w = state.naranjita;
    final addr = spec.lnAddress;
    if (w != null && addr != null && w.has(Feature.lnAddressReceive) && w.lnAddress == null && !_createsLnAddress) {
      final fb = addr.fallbackAddress;
      if (fb != null) {
        final (name, domain) = splitLnAddress(fb);
        w.createLnAddress(name, domain);
      }
    }
  }

  /// Naranjita tiene una pantalla que hay que tocar antes de cumplir `await: {app: naranjita}`:
  /// la bienvenida de la 1.0 y la 1.1 (Empezar) o las Novedades tras actualizar (Seguir). En la
  /// 1.2 se cumple al llegar a la Bienvenida.
  bool _naranjitaGate(NaranjitaState? w) {
    if (w == null) return false;
    if (w.whatsNewPending) return true;
    return !w.has(Feature.backup) && !w.welcomed;
  }

  // --- Naranjita 1.2: copia de seguridad, borrar y recuperar (script.md §2.5) ---

  /// La palabra [n] (1–12) de la semilla actual (`seed_word`). Null sin wallet.
  String? seedWordAt(int n) {
    final words = state.naranjita?.mnemonic?.split(' ');
    return words == null || n < 1 || n > words.length ? null : words[n - 1];
  }

  /// Pantalla de Naranjita a la vista (la publica la interfaz): `verify` y `restore` sacan "Tu hoja".
  String? naranjitaPage;

  /// "Tu hoja" a la vista, fuera del marco del teléfono: en Comprueba tu copia y en Recuperar,
  /// solo con Naranjita en pantalla y si ya hay hoja.
  bool get sheetVisible =>
      phase == Phase.story &&
      scene.kind == 'phone' &&
      screenApp == 'naranjita' &&
      state.naranjita?.sheet != null &&
      (naranjitaPage == 'verify' || naranjitaPage == 'restore');

  void setNaranjitaPage(String? page) {
    if (naranjitaPage == page) return;
    naranjitaPage = page;
    _changed();
  }

  /// Bienvenida → **Crear una wallet nueva** → **Ver mis 12 palabras**: semilla nueva y, con
  /// `await: create_wallet`, la línea se cumple (sigue el minijuego `backup`). Mientras se espera
  /// `restore_wallet`, no crea nada: sale `thoughts.create_while_restoring`. Devuelve true si creó.
  bool naranjitaCreate() {
    final w = state.naranjita;
    if (phase != Phase.story || screenApp != 'naranjita' || w == null || w.hasWallet) return false;
    if (awaits(AwaitKind.restoreWallet)) {
      _flash(chapter.naranjita?.thoughtCreateWhileRestoring);
      return false;
    }
    w.create(newGameMnemonic());
    _requestAddress(w);
    if (awaits(AwaitKind.createWallet)) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
    return true;
  }

  /// **Crear una wallet nueva** en la Bienvenida: mientras se espera `restore_wallet` no se crea
  /// nada (pensamiento `create_while_restoring`) y se queda en la Bienvenida. True si se puede
  /// seguir al aviso de la copia.
  bool naranjitaCreateTap() {
    if (awaits(AwaitKind.restoreWallet)) {
      _flash(chapter.naranjita?.thoughtCreateWhileRestoring);
      return false;
    }
    return true;
  }

  /// **Más tarde** en "Antes de recibir, tu copia de seguridad": el pensamiento y la pantalla vuelve.
  void naranjitaLater() => _flash(chapter.naranjita?.thoughtLater);

  /// **Recuperar una wallet** mientras se espera crear una: sin palabras que poner (pensamiento).
  /// Devuelve true si se puede abrir Recuperar.
  bool naranjitaRestoreTap() {
    if (awaits(AwaitKind.createWallet)) {
      _flash(chapter.naranjita?.thoughtRestoreWithoutWords);
      return false;
    }
    return true;
  }

  /// **Borrar la wallet de este teléfono** (tras las dos confirmaciones).
  void naranjitaWipe() {
    final w = state.naranjita;
    if (phase != Phase.story || screenApp != 'naranjita' || w == null || !w.hasWallet) return;
    w.wipe();
    if (awaits(AwaitKind.wipeWallet)) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  /// **Recuperar** con [words]. Solo acepta una semilla que generó el juego en este teléfono;
  /// `restore_wallet` se cumple con la última semilla respaldada.
  RestoreResult naranjitaRestore(List<String> words) {
    final w = state.naranjita;
    if (w == null || w.hasWallet) return RestoreResult.invalid;
    final r = w.restore(words, validateMnemonic);
    if (r != RestoreResult.ok) return r;
    _requestAddress(w);
    if (awaits(AwaitKind.restoreWallet) && seedPrint(w.mnemonic!) == w.backupPrint) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
    return r;
  }

  /// "Comprueba tu copia" desde Naranjita (Ajustes o la franja "Sin copia de seguridad").
  void naranjitaVerified() {
    final w = state.naranjita;
    if (w == null || !w.hasWallet) return;
    w.verified = true;
    w.backupPrint = seedPrint(w.mnemonic!);
    _changed();
  }

  /// Fin del minijuego `backup`: la hoja queda escrita y la copia, comprobada.
  void completeBackup() {
    final mg = minigame;
    final w = state.naranjita;
    if (mg is! BackupSpec || w?.mnemonic == null) return;
    w!.backedUp(w.mnemonic!.split(' '), short: mg.short);
    completeMinigame();
  }

  /// `new_phone` (script.md §2.6): el teléfono de la historia cambia. Se vacían mensajes,
  /// contactos por alias y Naranjita entera (la semilla vieja se borra de verdad, sin huella). Se
  /// conservan nombre, género, variables, el indicador y las señas de los vecinos.
  void _newPhone(NewPhone np) {
    final old = state.phone;
    state.phone = PhoneState(
      chats: PhoneState.ambientChats(chapter.phone),
      serial: old.serial,
      inherited: List.of(np.installed),
      signs: Map.of(old.signs),
      icons: Map.of(old.icons),
    );
    // Las apps de `phone.installed` del capítulo ya no están: se quitan hasta que se instalen.
    for (final a in chapter.phone.installed) {
      if (!np.installed.contains(a)) state.phone.removed.add(a);
    }
    state.naranjita = null;
    state.phoneLook = np.look;
    state.storeOpen = false;
    storyChat = null;
    openChatKey = null;
  }

  // --- Naranjita 1.3: Lightning (lightning/ln_state.dart, script.md §2.5 y §6) ---

  bool get _inNaranjita => phase == Phase.story && screenApp == 'naranjita';

  /// `open_channel` que espera la línea actual, si la espera.
  OpenChannelAwait? get _openSpec => awaits(AwaitKind.openChannel) ? pendingAwait!.data as OpenChannelAwait? : null;

  /// `create_invoice` que espera la línea actual, si la espera.
  CreateInvoiceAwait? get _invoiceSpec =>
      awaits(AwaitKind.createInvoice) ? pendingAwait!.data as CreateInvoiceAwait? : null;

  /// Las comisiones de la cadena para abrir: las del `open_channel` que se espera, o las del
  /// primero del capítulo (para abrir sin que el guion lo pida), o solo la normal por defecto.
  Map<String, int> get lnFees {
    final spec =
        _openSpec ??
        chapter.scenes.expand((s) => s.lines).map((l) => l.awaitSpec?.data).whereType<OpenChannelAwait>().firstOrNull;
    return spec?.fees ?? const {'normal': defaultOpenFee};
  }

  /// Sugerencias del autocompletado (script.md §6): las del `await` que se espera.
  int? get lnSuggestOpen => _openSpec?.amount;
  int? get lnSuggestAmount => _invoiceSpec?.amount;
  String? get lnSuggestNote => _invoiceSpec?.note;

  /// La factura creada mientras se espera `create_invoice` (el `await` se cumple al copiarla).
  String? _awaitedInvoice;

  /// **Abrir** con [amount] sats de la cadena y la comisión [fee] (`low`, `normal`, `high`).
  /// Mientras se espera `open_channel`, otro importe no abre nada (pensamiento `other_amount`) y
  /// otra comisión que `expect`, tampoco (su pensamiento de `thoughts`). Null: abierto.
  LnError? naranjitaOpenChannel(int amount, String fee) {
    final w = state.naranjita;
    if (!_inNaranjita || w == null) return LnError.noChannel;
    final spec = _openSpec;
    if (spec != null) {
      if (amount != spec.amount) {
        _flash(spec.otherAmount);
        return null;
      }
      if (fee != spec.expect) {
        _flash(spec.thoughts[fee]);
        return null;
      }
    }
    final sats = lnFees[fee];
    if (sats == null) return LnError.tooSmall;
    final e = w.openChannel(amount, fee: sats, day: chapter.number, clock: state.clock);
    if (e != null) return e;
    if (spec != null) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
    return null;
  }

  /// **Crear factura**. Mientras se espera `create_invoice`, otro importe que `suggest.amount` no
  /// crea nada (pensamiento `other_amount`); la nota vacía es `suggest.note`.
  LnInvoice? naranjitaCreateInvoice(int amount, String note) {
    final w = state.naranjita;
    if (!_inNaranjita || w == null || amount <= 0) return null;
    final spec = _invoiceSpec;
    if (spec != null && amount != spec.amount) {
      _flash(spec.otherAmount);
      return null;
    }
    final inv = w.createInvoice(
      amount,
      note.trim().isEmpty ? (spec?.note ?? '') : note.trim(),
      day: chapter.number,
      clock: state.clock,
    );
    if (spec != null) _awaitedInvoice = inv.code;
    _changed();
    return inv;
  }

  /// Factura → **Copiar**: pasa al portapapeles del juego (y vale para `paste`). Cumple
  /// `create_invoice` si es la factura creada para él.
  void naranjitaCopyInvoice(String code) {
    if (!_inNaranjita) return;
    clipboard = code;
    if (awaits(AwaitKind.createInvoice) && _awaitedInvoice == code) {
      _awaitedInvoice = null;
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  /// La cámara de Naranjita lee la última factura de otra persona: cumple `scan`.
  String? naranjitaScan() {
    if (!_inNaranjita) return null;
    final code = state.naranjita?.lightning.lastToPay?.code;
    if (code == null) return null;
    _naranjitaAction(AwaitKind.scan);
    _changed();
    return code;
  }

  /// ¿Se puede pagar [code] ahora? Null: sí.
  LnError? naranjitaCheckPay(String code) {
    final w = state.naranjita;
    if (w == null) return LnError.noChannel;
    return w.lightning.checkPay(code, gameMinutes(chapter.number, state.clock));
  }

  /// **Pagar** en el Resumen: cumple `pay_invoice`.
  LnError? naranjitaPayInvoice(String code) {
    final w = state.naranjita;
    if (!_inNaranjita || w == null) return LnError.noChannel;
    final e = w.payInvoice(code, day: chapter.number, clock: state.clock);
    if (e != null) return e;
    // El bloqueo de Mostrón (factura retenida): la operación pasa a Activa y se cumple `lock`.
    if (w.lightning.find(code)?.hold ?? false) {
      naranjitaOpenCode = null;
      final t = state.mostron?.trades.values.where((t) => t.holdCode == normalizeInvoice(code)).firstOrNull;
      if (t != null) t.status = TradeStatus.active;
      if (awaits(AwaitKind.lock)) {
        _finishLine();
      } else {
        _changed();
      }
      return null;
    }
    // La factura de una mint (Cargar en Marañón): al pagarla, llegan las fichas.
    final m = state.maranon;
    final bill = m?.bills.remove(normalizeInvoice(code));
    if (m != null && bill != null) {
      m.add(bill.mint, bill.tokens);
      m.received = bill.amount;
    }
    if (awaits(AwaitKind.payInvoice)) {
      _storyHere();
      _finishLine();
    } else if (!_recheckTokens()) {
      _changed();
    }
    return null;
  }

  // --- Capítulo 5: sin datos y Marañón (script.md §2.7, §2.8 y §6) ---

  /// La historia está sin datos (`network: offline`).
  bool get offline => state.offline;

  /// `network`: al volver los datos, los mensajes del jugador que esperaban salen solos.
  void setNetwork({required bool online}) {
    state.offline = !online;
    if (!online) return;
    for (final c in state.phone.chats) {
      for (final m in c.messages) {
        m.pending = false;
      }
    }
  }

  MaranonState? get maranon => state.maranon;

  /// La mint que se abre por un enlace (`mint_link`): la interfaz enseña su ficha.
  String? maranonMintCard;

  /// Tocar el enlace de una mint en un mensaje. False si Marañón no está instalada (aviso del
  /// motor: "Instala Marañón para abrir este enlace.").
  bool openMintLink(String id) {
    if (phase != Phase.story || !isInstalled('maranon') || chapter.maranon?.mint(id) == null) return false;
    maranonMintCard = id;
    screenApp = 'maranon';
    openChatKey = null;
    _changed();
    return true;
  }

  /// Bienvenida de Marañón → **Añadir una mint**: cumple `await: {app: maranon}`.
  void maranonAddMintTap() {
    if (phase != Phase.story || screenApp != 'maranon') return;
    if (awaitedApp == 'maranon') {
      _storyHere();
      _finishLine();
    }
  }

  /// Ficha de la mint → **Añadir**: cumple `add_mint`.
  void maranonAddMint(String id) {
    final m = state.maranon;
    if (phase != Phase.story || screenApp != 'maranon' || m == null || state.offline) return;
    m.mints.add(id);
    maranonMintCard = null;
    if (awaits(AwaitKind.addMint) && pendingAwait!.value == id) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  MintTokensAwait? get _mintSpec => awaits(AwaitKind.mintTokens) ? pendingAwait!.data as MintTokensAwait? : null;
  MeltAwait? get _quoteSpec => awaits(AwaitKind.meltQuote) ? pendingAwait!.data as MeltAwait? : null;
  MeltAwait? get _meltSpec => awaits(AwaitKind.melt) ? pendingAwait!.data as MeltAwait? : null;

  /// Sugerencia de Cargar (`mint_tokens.suggest.amount`).
  int? get maranonSuggestLoad => _mintSpec?.amount;

  /// La mint de las fichas (la primera añadida).
  String? get maranonMint => state.maranon?.mints.firstOrNull;

  /// Recibir › Lightning (cargar) → **Crear factura**: la factura de la mint, para pagarla con Naranjita. Null si no
  /// se crea (otro importe que el del guion: pensamiento `other_amount`; sin datos; mint caída).
  String? maranonCreateBill(int amount) {
    final m = state.maranon, w = state.naranjita, mint = maranonMint;
    if (m == null || w == null || mint == null || state.offline || m.down.contains(mint) || amount <= 0) return null;
    final spec = _mintSpec;
    if (spec != null && amount != spec.amount) {
      _flash(spec.otherAmount);
      return null;
    }
    final name = chapter.maranon?.mint(mint)?.name ?? mint;
    final inv = w.addInvoiceFrom(
      name,
      amount,
      spec?.note ?? name,
      fee: spec?.fee ?? 0,
      day: chapter.number,
      clock: state.clock,
    );
    final tokens = spec != null && spec.tokens.isNotEmpty ? spec.tokens : powersOfTwo(amount);
    m.bills[inv.code] = MintBill(mint, tokens);
    _changed();
    return inv.code;
  }

  /// La factura de la carga → **Copiar**: cumple `mint_tokens`.
  void maranonCopyBill(String code) {
    clipboard = code;
    if (awaits(AwaitKind.mintTokens)) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  /// "Fichas recibidas: N sats", ya vista.
  void maranonReceivedSeen() {
    if (state.maranon?.received == null) return;
    state.maranon!.received = null;
    _changed();
  }

  /// Naranjita sin datos → **Pagar** (o Recibir por Lightning) → "Sin conexión…" cerrado: cumple
  /// `try_pay`.
  void naranjitaTryPay() => _naranjitaAction(AwaitKind.tryPay);

  /// Naranjita → Pagar → **Pegar factura** con lo copiado: cumple `paste_invoice`.
  void naranjitaPasteInvoice(String code) {
    if (clipboard != null && normalizeInvoice(code) == normalizeInvoice(clipboard!)) {
      _naranjitaAction(AwaitKind.pasteInvoice);
    }
  }

  /// Comisión estimada para pasar fichas a una wallet: la del `melt_quote` que se espera, o la del
  /// primero del capítulo.
  int get _meltFee =>
      (_quoteSpec ??
              chapter.scenes
                  .expand((s) => s.lines)
                  .where((l) => l.awaitSpec?.kind == AwaitKind.meltQuote)
                  .map((l) => l.awaitSpec!.data)
                  .whereType<MeltAwait>()
                  .firstOrNull)
          ?.fee ??
      0;

  /// Lo último cotizado en Enviar › Lightning (pasar a tu wallet): (fichas, comisión).
  (int, int)? maranonQuote;

  /// Enviar › Lightning, "¿Cuánto quieres pasar a tu wallet?" (campo opcional, se calcula al
  /// escribir) con [amount] en fichas: la estimación ("pide N − F"). Cumple
  /// `melt_quote`. Null si no se puede (sin datos, mint caída, no hay tantas fichas).
  (int, int)? maranonMeltQuote(int amount) {
    final m = state.maranon, mint = maranonMint;
    if (m == null || mint == null || state.offline || m.down.contains(mint)) return null;
    if (amount <= 0 || amount > m.balance(mint)) return null;
    final spec = _quoteSpec;
    if (spec != null && amount != spec.amount) return null;
    final q = (amount, spec?.fee ?? _meltFee);
    maranonQuote = q;
    if (spec != null) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
    return q;
  }

  /// Resumen de Enviar › Lightning con la factura [code] (de Naranjita, sin cobrar): (llega,
  /// comisión, fichas que salen). Null si no es una factura que se pueda pagar.
  (int, int, List<int>)? maranonMeltPreview(String code) {
    final m = state.maranon, w = state.naranjita, mint = maranonMint;
    if (m == null || w == null || mint == null) return null;
    final inv = w.lightning.find(code);
    // Una factura de Naranjita (pasar a tu wallet) o la retenida de Mostrón (bloquear al vender).
    if (inv == null || inv.paid || !(inv.mine || inv.hold)) return null;
    final spec = _meltSpec;
    final fee = spec?.fee ?? maranonQuote?.$2 ?? _meltFee;
    // Con datos, la mint da el cambio: si no hay fichas que sumen justo, salen las que menos pasan
    // y vuelve la diferencia en fichas nuevas (ver [maranonMelt]).
    // Las fichas del guion, si siguen todas en Marañón; si el jugador las movió (juego libre), las
    // que tenga ahora.
    final tokens = spec != null && spec.tokens.isNotEmpty && m.has(mint, spec.tokens)
        ? spec.tokens
        : m.exact(mint, inv.sats + fee) ?? m.suggest(mint, inv.sats + fee);
    if (tokens == null) return null;
    return (inv.sats, fee, tokens);
  }

  /// Enviar › Lightning › **Pagar**: las fichas salen de Marañón y pagan la factura de Naranjita. La factura se cobra
  /// con la línea `receive_ln` siguiente (script.md §6). Cumple `melt`.
  bool maranonMelt(String code) {
    final m = state.maranon, mint = maranonMint, w = state.naranjita;
    final p = maranonMeltPreview(code);
    if (m == null || w == null || mint == null || p == null || state.offline || m.down.contains(mint)) return false;
    final target = w.lightning.find(code);
    if (target != null && target.hold) return _maranonPayHold(code, p);
    final scripted = awaits(AwaitKind.melt);
    // Fuera del guion la factura se cobra ya: antes de sacar fichas, que Naranjita pueda recibirla.
    if (!scripted) {
      final inv = w.lightning.find(code);
      if (inv == null || inv.expiredAt(gameMinutes(chapter.number, state.clock))) return false;
      if (w.lightning.checkReceive(inv.sats) != null) return false;
    }
    if (!m.take(mint, p.$3)) return false;
    // El cambio, si las fichas pasan de lo que cuesta (con datos, la mint lo devuelve).
    final change = p.$3.fold(0, (a, t) => a + t) - p.$1 - p.$2;
    if (change > 0) m.tokens[mint] = [...m.of(mint), ...powersOfTwo(change)];
    maranonQuote = null;
    if (scripted) {
      // En el guion, la factura se cobra con la línea `receive_ln` siguiente (script.md §6).
      _storyHere();
      _finishLine();
    } else {
      // Juego libre: Naranjita cobra su factura ahora (sale en su historial de Lightning).
      w.receiveInvoice(code, day: chapter.number, clock: state.clock);
      if (!_recheckTokens()) _changed();
    }
    return true;
  }

  /// La factura retenida de Mostrón pagada con fichas: las fichas quedan pendientes en Marañón
  /// (como el pago retenido en Naranjita) hasta que se libera o se cancela; la operación pasa a
  /// Activa y se cumple `lock`. En la vida real depende de la mint (lo cuenta el manual).
  bool _maranonPayHold(String code, (int, int, List<int>) p) {
    final m = state.maranon!, mint = maranonMint!, w = state.naranjita!;
    final inv = w.lightning.find(code)!;
    if (!m.take(mint, p.$3)) return false;
    final change = p.$3.fold(0, (a, t) => a + t) - p.$1 - p.$2;
    if (change > 0) m.tokens[mint] = [...m.of(mint), ...powersOfTwo(change)];
    m.held[normalizeInvoice(code)] = MintBill(mint, powersOfTwo(p.$1 + p.$2));
    inv.paid = true;
    maranonQuote = null;
    final t = state.mostron?.trades.values.where((t) => t.holdCode == normalizeInvoice(code)).firstOrNull;
    if (t != null) t.status = TradeStatus.active;
    if (awaits(AwaitKind.lock)) {
      _finishLine();
    } else {
      _changed();
    }
    return true;
  }

  /// Libera ([paid]) o cancela el pago retenido de [code], esté en Naranjita o en Marañón.
  void _settleHold(String code, {required bool paid}) {
    state.naranjita?.settleHold(code, paid: paid);
    final m = state.maranon;
    final h = m?.held.remove(normalizeInvoice(code));
    if (m != null && h != null && !paid) m.add(h.mint, h.tokens);
  }

  /// Fin de "La cuadra a oscuras" o de "Los vales": las fichas y los vales en papel con los que
  /// acaba el minijuego.
  /// Las fichas con las que empieza "La cuadra" ([mg]): las del teléfono o, si con ellas no salen
  /// los pagos del guion (partida guardada con las fichas de antes del cambio del 9 dic 2026, o
  /// fichas que volvieron de Naranjita partidas de otra forma), las de la carga del capítulo
  /// (`mint_tokens.tokens`) y lo que sobre, en fichas. Nunca más sats de los que hay: si no llegan
  /// a la carga, las del teléfono. El minijuego vuelve a empezar con ellas, y al acabar quedan en
  /// el teléfono.
  List<int> blackoutTokens(BlackoutSpec mg) {
    final have = state.maranon?.of(mg.mint) ?? const <int>[];
    if (BlackoutGame.fits(mg, have)) return have;
    final loaded = chapter.scenes
        .expand((s) => s.lines)
        .map((l) => l.awaitSpec?.data)
        .whereType<MintTokensAwait>()
        .where((a) => a.mint == mg.mint && a.tokens.isNotEmpty)
        .lastOrNull;
    if (loaded == null) return have;
    final extra = have.fold<int>(0, (a, t) => a + t) - loaded.tokens.fold<int>(0, (a, t) => a + t);
    if (extra < 0) return have;
    return [...loaded.tokens, ...powersOfTwo(extra)];
  }

  void completeMaranonMinigame(List<int> tokens, Set<String> paper) {
    final m = state.maranon ??= MaranonState(version: chapter.maranon?.version ?? '1.0');
    final mint = maranonMint ?? chapter.maranon?.mints.firstOrNull?.id;
    if (mint != null) {
      m.mints.add(mint);
      m.tokens[mint] = List.of(tokens);
    }
    m.paper
      ..clear()
      ..addAll(paper);
    completeMinigame();
  }

  /// El vale que se ve en la viñeta en curso (línea `voucher`, script.md §8.4): su token falso.
  VoucherDrawing? get comicVoucher {
    final l = currentLine;
    final v = l?.voucher;
    if (scene.kind != 'comic' || v == null) return null;
    return voucherDrawing(v.id, screen: v.screen, corners: v.corners);
  }

  /// Un vale para dibujar: su token falso `cashuB…` (nunca uno real), su cifra y su mint.
  VoucherDrawing? voucherDrawing(String id, {List<double>? screen, List<double>? corners}) {
    final spec = chapter.maranon?.voucher(id);
    if (spec == null) return null;
    final mint = chapter.maranon?.mint(spec.mint);
    final url = mint?.url ?? 'https://mint.kvola';
    return (
      id: id,
      token: fakeCashuToken(id, url, spec.amount, tokens: spec.tokens),
      amount: spec.amount,
      mint: mint?.name ?? spec.mint,
      screen: screen,
      corners: corners,
    );
  }

  /// Se abrió el detalle de un pago Lightning: cumple `ln_details`.
  void naranjitaLnDetails(LnPayment p) => _naranjitaAction(AwaitKind.lnDetails);

  /// Líneas `receive_ln` y `receive_ln_fail`: pagan la última factura del jugador. Devuelve el
  /// error si no entra ("No cabe").
  LnError? lnReceive(int sats) {
    final w = state.naranjita;
    if (w == null) return LnError.noChannel;
    // La compra de Mostrón se cobra en Marañón (dio su factura): el `receive_ln` del guion no paga
    // a Naranjita; las fichas llegan con la liberación (`counterpart_marks: release`).
    final bills = state.maranon?.bills ?? const {};
    final viaMr = state.mostron?.trades.values
        .where((t) => t.buy && bills.containsKey(t.invoiceCode) && mostronReceive(t.order) == sats)
        .firstOrNull;
    if (viaMr != null ||
        (state.mostron?.trades.values.any((t) => t.toMaranon && mostronReceive(t.order) == sats) ?? false)) {
      for (final t in state.mostron!.trades.values) {
        if (t.toMaranon && mostronReceive(t.order) == sats) t.toMaranon = false;
      }
      return null;
    }
    return w.receiveLn(sats, day: chapter.number, clock: state.clock);
  }

  // --- Naranjita 1.4: la dirección Lightning (specs/06-the-plaza.md §7.12) ---

  /// El capítulo pide crear la dirección (`await: create_ln_address`).
  bool get _createsLnAddress =>
      chapter.scenes.any((sc) => sc.lines.any((l) => l.awaitSpec?.kind == AwaitKind.createLnAddress));

  /// `naranjita.ln_address` del capítulo (dominio y apodos).
  LnAddressSpec? get lnAddressSpec => chapter.naranjita?.lnAddress;

  /// Las dos opciones de **Crear mi dirección**: el nombre del jugador pasado a nombre de dirección
  /// (null si queda vacío) y el apodo que propone Naranjita (siempre el mismo para esta wallet).
  ({String? name, String? nickname}) get lnAddressOptions {
    final spec = lnAddressSpec;
    final w = state.naranjita;
    final key = w?.mnemonic == null ? (state.name ?? '') : seedPrint(w!.mnemonic!);
    return (name: lnNameFromPlayer(state.name), nickname: lnNicknameFor(spec?.nicknames ?? const [], key));
  }

  /// **Crear** en Crear mi dirección: con su nombre o con el apodo. Cumple `create_ln_address` y
  /// saca su pensamiento (`thoughts.name` o `thoughts.nickname`). Null si no se creó.
  String? naranjitaCreateLnAddress({required bool nickname}) {
    final w = state.naranjita;
    final spec = lnAddressSpec;
    if (!_inNaranjita || w == null || spec == null || !w.has(Feature.lnAddressReceive)) return null;
    final o = lnAddressOptions;
    final name = nickname ? o.nickname : (o.name ?? o.nickname);
    if (name == null) return null;
    final had = w.lnAddress != null;
    final a = w.createLnAddress(name, spec.domain);
    if (a == null || had) return a;
    if (awaits(AwaitKind.createLnAddress)) {
      final data = pendingAwait!.data;
      final th = data is CreateLnAddressAwait ? (nickname ? data.thoughtNickname : data.thoughtName) : null;
      _storyHere();
      _finishLine();
      _flash(th);
    } else {
      _changed();
    }
    return a;
  }

  /// Tu dirección Lightning → **Copiar**: pasa al portapapeles del juego (y vale para `paste`).
  void naranjitaCopyLnAddress() {
    final a = state.naranjita?.lnAddress;
    if (!_inNaranjita || a == null) return;
    clipboard = a;
    if (awaits(AwaitKind.copyLnAddress)) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  /// **Compartir**: las mensajerías instaladas y sus conversaciones (la hoja del sistema).
  List<({String app, List<Conversation> chats})> get shareTargets => [
    for (final app in chatApps)
      if (isInstalled(app)) (app: app, chats: conversations(app)),
  ];

  /// Compartir → [chatKey]: deja [text] escrito en la caja de esa conversación, sin enviar
  /// (script.md §2.5, "Naranjita 1.4"). Cuenta como Copiar + abrir esa mensajería + Pegar: cumple
  /// `copy_ln_address`, y las líneas `await: {app: <esa mensajería>}` y `paste` que siguen pasan
  /// solas si el chat es el que toca. Si no es el que toca, solo lo abre. Las mensajerías que la
  /// historia no abre en este capítulo (Susurro en el 6) no hacen nada: false.
  bool shareTo(String chatKey, String text) {
    if (phase != Phase.story || scene.kind != 'phone') return false;
    final c = conversation(chatKey);
    if (c == null) return false;
    final expected = chatKey == pasteChat;
    if (!expected && !_shareOpens(c.app)) return false;
    clipboard = text;
    screenApp = c.app;
    openChatKey = chatKey;
    if (expected && (awaits(AwaitKind.copyLnAddress) || awaits(AwaitKind.paste))) {
      composer = text;
      storyApp = c.app;
      storyChat = chatKey;
      _sharedInto = chatKey;
      _finishLine();
    } else if (awaits(AwaitKind.copyLnAddress)) {
      // Otro chat: la dirección queda copiada (cumple `copy_ln_address`) y `paste` espera.
      _finishLine();
    } else {
      _changed();
    }
    return true;
  }

  /// Conversación donde Compartir dejó la dirección escrita: el `paste` que sigue pasa solo.
  String? _sharedInto;

  /// Una mensajería que se puede abrir ahora: la que usa la historia en este capítulo (alguna escena
  /// o línea suya), no una que solo está instalada (Susurro en el capítulo 6).
  bool _shareOpens(String app) => chapter.scenes.any((sc) => sc.app == app || sc.lines.any((l) => l.notify == app));

  /// Lo que cobra una línea `receive_ln_address` (sats o lo bloqueado en `{lock: <orden>}`).
  int? receiveLnAddressSats(Line l) =>
      l.receiveLnAddress ?? (l.receiveLnAddressLock == null ? null : mostronLock(l.receiveLnAddressLock!));

  /// Línea `receive_ln_address`: un cobro a la dirección Lightning del jugador.
  LnError? lnReceiveAddress(int sats) {
    final w = state.naranjita;
    if (w == null) return LnError.noChannel;
    return w.receiveLnAddress(sats, day: chapter.number, clock: state.clock);
  }

  /// Línea `invoice`: la factura de otra persona, para escanear o pegar.
  LnInvoice? lnInvoiceFrom(InvoiceLine i) =>
      state.naranjita?.addInvoiceFrom(i.from, i.amount, i.note, fee: i.fee, day: chapter.number, clock: state.clock);

  /// La factura que se ve en la viñeta en curso (línea `invoice`): el motor la dibuja en la
  /// pantalla del teléfono de quien cobra (Naranjita: importe, nota y QR).
  LnInvoice? get comicInvoice {
    final l = currentLine;
    if (scene.kind != 'comic' || l?.invoice == null) return null;
    return state.naranjita?.lightning.lastToPay;
  }

  /// Recibir → **Copiar**: la dirección pasa al portapapeles del juego.
  void copyAddress() {
    final a = state.naranjita?.address;
    if (phase != Phase.story || screenApp != 'naranjita' || a == null) return;
    clipboard = a;
    if (awaits(AwaitKind.copyAddress)) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  /// Conversación donde se pega (script.md §6): la del último personaje que escribió en la
  /// mensajería de la historia (o en cualquiera, si la historia no está en una mensajería).
  String? get pasteChat {
    Conversation? best;
    var bestSerial = -1;
    for (final c in state.phone.chats) {
      if (chatApps.contains(storyApp) && c.app != storyApp) continue;
      for (final m in c.messages) {
        // De un personaje, o de una conversación de `from` (script.md §6, capítulo 4).
        if (m.speaker != 'player' && (m.speaker != 'system' || m.received) && m.serial > bestSerial) {
          best = c;
          bestSerial = m.serial;
        }
      }
    }
    return best?.key;
  }

  /// La conversación abierta es donde el guion espera **Pegar**.
  bool get canPaste => awaits(AwaitKind.paste) && clipboard != null && openChatKey != null && openChatKey == pasteChat;

  /// **Pegar**: lo copiado pasa a la caja de texto, sin enviarlo.
  void paste() {
    if (!canPaste) return;
    composer = clipboard;
    storyApp = screenApp;
    storyChat = openChatKey;
    _finishLine();
  }

  bool get canSend => awaits(AwaitKind.send) && composer != null && atStory;

  /// **Enviar** lo pegado: globo del jugador en la conversación.
  void send() {
    if (!canSend) return;
    final c = conversation(storyChat)!;
    final m = ChatMessage(
      serial: state.phone.serial++,
      speaker: 'player',
      speakerName: speakerName('player'),
      text: composer!,
    );
    c.messages.add(m);
    c.updated = m.serial;
    composer = null;
    _finishLine();
  }

  // --- Desinstalar ---

  /// Apps que se pueden desinstalar: solo las copias (decisión de la persona, 8 dic 2026).
  bool canUninstall(String app) => isInstalled(app) && chapter.phone.copy(app) != null;

  bool uninstall(String app) {
    if (phase != Phase.story || !canUninstall(app)) return false;
    if (!state.phone.removed.contains(app)) state.phone.removed.add(app);
    state.phone.installedExtra.remove(app);
    state.vars.addAll(chapter.phone.copy(app)!.onUninstall);
    if (screenApp == app) screenApp = 'home';
    if (awaits(AwaitKind.uninstall) && pendingAwait!.value == app) {
      _finishLine();
    } else {
      _changed();
    }
    return true;
  }

  // --- Capítulo 6: Mostrón (script.md §2.9) y TuZona que funciona (§2.3.1) ---

  /// Acciones que se hacen en la pantalla de una operación: al esperar una, Mostrón la abre.
  static const _tradeFocus = {
    AwaitKind.submitInvoice,
    AwaitKind.fiatSent,
    AwaitKind.rate,
    AwaitKind.lock,
    AwaitKind.release,
    AwaitKind.releaseAttempt,
  };

  /// La historia espera una acción de la pantalla de una operación (calificar, Fiat enviado…).
  bool get mostronTradeAction => pendingAwait != null && _tradeFocus.contains(pendingAwait!.kind);

  MostronSpec? get mostronSpec => chapter.mostron;
  MostronState? get mostron => state.mostron;

  /// Pantalla de Mostrón (`book`, `order`, `create`, `trade`, `chat`, `trades`, `chats`,
  /// `settings`) y la orden u operación que muestra. Solo en memoria.
  String mostronPage = 'book';
  String? mostronSel;

  /// Naranjita se abre en el Resumen de esta factura (**Abrir en mi wallet**).
  String? naranjitaOpenCode;

  /// Comentarios de quien está al lado que salen al tocar una orden que no se puede tomar
  /// (`refuse`, script.md §2.9.1). Se cierran con un toque, uno a uno.
  final List<AsideLine> _asideQueue = [];

  /// El comentario de quien está al lado (`aside`, script.md §7.3): su seña y su texto.
  ({String sign, String text})? get aside {
    if (phase != Phase.story || scene.kind != 'phone') return null;
    if (_asideQueue.isNotEmpty) return (sign: _asideQueue.first.sign, text: text(_asideQueue.first.text));
    final l = currentLine;
    if (l?.aside == null || l!.text == null || _loading) return null;
    return (sign: l.aside!, text: text(l.text!));
  }

  /// El mes del indicador (`2026-03`), del momento actual o, si aún no hay, del primero.
  String? get month {
    final id = state.momentId ?? chapter.salary?.moments.firstOrNull?.id;
    return id == null || id.length < 7 ? id : id.substring(0, 7);
  }

  /// Los pesos de una orden en el mes actual (uno o dos, si hay rango).
  List<int> cupOf(String id) => chapter.mostron?.order(id)?.cupAt(month) ?? const [];

  /// `{cup:<orden>}`: "770 CUP" o "480 – 1 450 CUP".
  String cupText(String id) {
    final c = cupOf(id);
    if (c.isEmpty) return '';
    return '${c.map(UiStrings.groupThousands).join(' – ')} CUP';
  }

  static final _cupPlaceholder = RegExp(r'\{cup:([a-z0-9-]+)\}');

  /// `{sats:<orden>}` ("4 854 sats") y `{lock:<orden>}` (lo bloqueado, con la media comisión: "4 869
  /// sats") de una orden de monto fijo, con la tasa del mes.
  static final _satsPlaceholder = RegExp(r'\{(sats|lock):([a-z0-9-]+)\}');

  /// La tarjeta y el banco del jugador (script.md §2.3.1): `tuzona.my_card` o la de siempre.
  String get myCard => chapter.tuzona?.myCard ?? UiStrings.tzMyCardNumber;
  String get myBank => chapter.tuzona?.myBank ?? UiStrings.tzMyBank;

  /// Comisión de Mostrón que paga cada parte (la mitad, script.md §2.9.5).
  int mostronFee(int sats) => chapter.mostron?.halfFee(sats) ?? 0;

  /// La operación de la orden [id], si existe.
  MostronTrade? trade(String? id) => state.mostron?.trade(id);

  /// Abre otra pantalla de Mostrón (no hace avanzar la historia).
  void mostronGo(String page, String? sel, {bool notify = true}) {
    mostronPage = page;
    mostronSel = sel;
    if (notify) _changed();
  }

  /// Atrás dentro de Mostrón: de una pantalla interior al Libro (o del chat a la operación).
  /// False si ya está en el Libro.
  bool mostronBack() {
    if (!(state.mostron?.welcomed ?? false)) return false;
    switch (mostronPage) {
      case 'book':
        return false;
      case 'chat' when mostronSel != null && trade(mostronSel) != null:
        mostronGo('trade', mostronSel, notify: false);
      case 'trade':
        mostronGo('trades', null, notify: false);
      default:
        mostronGo('book', null, notify: false);
    }
    return true;
  }

  bool get _inMostron => phase == Phase.story && scene.kind == 'phone' && screenApp == 'mostron';

  /// Primera vez → **Empezar**: cumple `await: {app: mostron}`.
  void mostronStart() {
    final m = state.mostron ??= MostronState();
    if (!_inMostron || m.welcomed) return;
    m.welcomed = true;
    mostronGo('book', null, notify: false);
    if (awaitedApp == 'mostron') {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  // --- "Elige tu nodo" (script.md §2.9.1, `mostron.node_picker`) ---

  /// La lista de nodos, si el capítulo la trae.
  NodePickerSpec? get nodePicker => chapter.mostron?.nodePicker;

  /// Tras Empezar, Mostrón pide elegir nodo antes del libro. Una partida que ya operaba sin elegir
  /// (guardada antes de esta pantalla) no la ve.
  bool get mostronNeedsNode {
    final m = state.mostron;
    return m != null && m.welcomed && nodePicker != null && m.node == null && m.trades.isEmpty;
  }

  /// El nodo en uso: el elegido o, en partidas de antes, el primero de la lista con el nombre de
  /// `mostron.node`.
  String? get mostronNode =>
      state.mostron?.node ??
      nodePicker?.nodes.where((n) => n.name == chapter.mostron?.node).firstOrNull?.id ??
      nodePicker?.nodes.firstOrNull?.id;

  /// ¿"Usar este nodo" con [id] se queda (empieza "Conectando con…")? False: el guion espera
  /// otro, o es el de Ajustes (el guion no cambia de nodo).
  bool mostronNodeOk(String id) {
    if (!mostronNeedsNode) return false;
    if (awaits(AwaitKind.chooseNode)) return pendingAwait!.value == id;
    return nodePicker?.node(id)?.refuse.isEmpty ?? false;
  }

  /// **Usar este nodo**. En la primera vez: el nodo que toca se queda (cumple `choose_node`); otro
  /// dice sus `refuse` y vuelve a la lista. En Ajustes: `stay_thought` y sigue en el mismo.
  void mostronChooseNode(String id) {
    final m = state.mostron;
    final spec = nodePicker;
    final n = spec?.node(id);
    if (!_inMostron || m == null || spec == null || n == null) return;
    if (!mostronNeedsNode) {
      if (id != mostronNode) _flash(spec.stayThought);
      return;
    }
    if (!mostronNodeOk(id)) {
      _asideQueue
        ..clear()
        ..addAll(n.refuse.where((r) => r.sign.isNotEmpty));
      final thought = n.refuse.where((r) => r.sign.isEmpty).firstOrNull;
      if (thought != null) {
        _flash(thought.text);
      } else {
        _changed();
      }
      return;
    }
    m.node = id;
    mostronGo('book', null, notify: false);
    if (awaits(AwaitKind.chooseNode)) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  /// Se cerró "Agregar nodo propio" (no se usa): su pensamiento.
  void mostronCustomNodeClosed() => _flash(nodePicker?.customThought);

  /// Toque en una tarjeta del Libro: su detalle (`open_order`) o, si no se puede tomar, los
  /// comentarios de `refuse` y se queda en el Libro.
  void mostronOpenOrder(String id) {
    final o = chapter.mostron?.order(id);
    if (!_inMostron || o == null) return;
    if (!o.takeable) {
      _asideQueue
        ..clear()
        ..addAll(o.refuse.where((r) => r.sign.isNotEmpty));
      _thoughtQueue
        ..clear()
        ..addAll(o.refuse.where((r) => r.sign.isEmpty).map((r) => r.text));
      _changed();
      return;
    }
    mostronGo('order', id, notify: false);
    if (awaits(AwaitKind.openOrder) && pendingAwait!.value == id) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  /// **Tomar orden**: solo la que espera el guion (`take_order`).
  bool mostronTakeOrder(String id) {
    if (!_inMostron || !awaits(AwaitKind.takeOrder) || pendingAwait!.value != id) return false;
    (state.mostron ??= MostronState()).open(id, buy: true, status: TradeStatus.waitingBuyerInvoice);
    mostronGo('trade', id, notify: false);
    _storyHere();
    _finishLine();
    return true;
  }

  /// Los sats de la orden de monto fijo [id] este mes: `fixed_sats`, o los de `fixed_cup` con la tasa
  /// del momento (marzo 2 500 CUP → 4 854). Null si no es de monto fijo.
  int? orderSats(String? id) {
    final ms = chapter.mostron;
    return ms?.order(id)?.satsAt(ms.usdBtc, chapter.salary?.rateAt(state.momentId));
  }

  /// Lo que pide Recibir tus sats: la orden menos la media comisión (1 500 → 1 495).
  int mostronReceive(String id) {
    final s = orderSats(id) ?? 0;
    return s - mostronFee(s);
  }

  /// Lo que bloquea quien vende: la orden más la media comisión (5 000 → 5 015).
  int mostronLock(String id) {
    final s = orderSats(id) ?? 0;
    return s + mostronFee(s);
  }

  /// La factura pegada en Recibir tus sats vale: es del jugador, sin cobrar y de ese importe.
  bool _isOwnLnAddress(String? code) {
    final addr = state.naranjita?.lnAddress;
    if (code == null || addr == null || addr.isEmpty) return false;
    return code.trim().toLowerCase() == addr.trim().toLowerCase();
  }

  bool mostronInvoiceOk(String id, String? code) {
    if (code == null) return false;
    if (_isOwnLnAddress(code)) return true;
    final inv = state.naranjita?.lightning.find(code);
    // De Naranjita o de Marañón (Recibir › Lightning: la factura de la mint).
    final ofMaranon = state.maranon?.bills.containsKey(normalizeInvoice(code)) ?? false;
    return inv != null && (inv.mine || ofMaranon) && !inv.paid && inv.sats == mostronReceive(id);
  }

  /// **Pegar**: lo copiado (la factura de Naranjita o tu dirección Lightning).
  String? get mostronPaste => clipboard;

  /// **Enviar factura** (`submit_invoice`): la operación pasa a esperar el bloqueo del vendedor.
  bool mostronSubmitInvoice(String id, String code) {
    final t = trade(id);
    if (!_inMostron || t == null || t.status != TradeStatus.waitingBuyerInvoice || !mostronInvoiceOk(id, code)) {
      return false;
    }
    t.status = TradeStatus.waitingPayment;
    if (_isOwnLnAddress(code)) {
      t.invoiceCode = code.trim().toLowerCase();
      // Genera en segundo plano la factura en Naranjita para que `receive_ln` la liquide al llegar.
      final w = state.naranjita;
      final sats = mostronReceive(id);
      if (w != null && sats > 0) {
        w.createInvoice(sats, 'Mostrón', day: chapter.number, clock: state.clock);
      }
    } else {
      t.invoiceCode = normalizeInvoice(code);
    }
    if (awaits(AwaitKind.submitInvoice)) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
    return true;
  }

  /// **Fiat enviado** (`fiat_sent`): cuando el guion lo espera o, antes, si ya se hizo en TuZona la
  /// transferencia de la orden (el `await: fiat_sent` se cumplirá solo, [_alreadyFiatSent]). Sin
  /// pagar no cambia nada y devuelve false (la interfaz avisa): marcarlo sin haber pagado es justo lo
  /// que no se hace.
  bool mostronFiatSent(String id) {
    final t = trade(id);
    if (!_inMostron || t == null || !t.buy || t.status != TradeStatus.active) return false;
    if (awaits(AwaitKind.fiatSent)) {
      t.status = TradeStatus.fiatSent;
      _storyHere();
      _finishLine();
      return true;
    }
    if (!tuzonaPaidFor(id)) return false;
    t.status = TradeStatus.fiatSent;
    _changed();
    return true;
  }

  /// La transferencia de TuZona de la orden [id] (`transfer.order`) ya está en el Historial.
  bool tuzonaPaidFor(String id) {
    final ops = {
      for (final s in chapter.scenes)
        if (s.transfer?.order == id && s.transfer?.op != null) s.transfer!.op!,
    };
    return state.tuzona?.entries.any((x) => ops.contains(x.op)) ?? false;
  }

  /// La compra más reciente ya está en fiat-sent cuando el guion llega a su `await: fiat_sent` (el
  /// jugador lo marcó tras pagar, antes de que el guion lo pidiera, o una partida guardada con el
  /// fallo antiguo): se cumple sola.
  bool get _alreadyFiatSent => state.mostron?.ordered.where((t) => t.buy).firstOrNull?.status == TradeStatus.fiatSent;

  /// **Enviar calificación** (`rate`): cualquier número de 1 a 5 vale.
  void mostronRate(String id, int stars) {
    final t = trade(id);
    if (!_inMostron || t == null || stars < 1 || stars > 5) return;
    t.stars = stars;
    if (awaits(AwaitKind.rate)) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  /// La escena aún va a pedir `await: rate` más adelante: hasta entonces, Mostrón no muestra la
  /// tarjeta de calificar (la abre sola al llegar, esquema §6). Así un toque para seguir no cae en
  /// las estrellas.
  bool get mostronRateLater {
    if (phase != Phase.story || awaits(AwaitKind.rate)) return false;
    final lines = scene.lines;
    for (var i = _index; i < lines.length; i++) {
      if (lines[i].awaitSpec?.kind == AwaitKind.rate) return true;
    }
    return false;
  }

  /// La seña de quien da la pista ahora (script.md §6.1), o null (pista neutra): la de la línea o
  /// la del minijuego, si la llevan; si no, la del capítulo. `none` quita la seña. Las pistas de
  /// `type: dispute` van siempre sin seña: allí quien sería la maestra hace de árbitro y no puede
  /// soplarle a una parte.
  String? get hintSign {
    String? pick(String? own) {
      final s = own ?? chapter.hintSign;
      return s == null || s == 'none' ? null : s;
    }

    if (scene.kind == 'minigame') {
      if (minigame is DisputeSpec) return null;
      return pick(chapter.minigameHintSigns[scene.minigame]);
    }
    return pick(currentLine?.hintSign);
  }

  /// La pantalla tiene arriba datos que hay que leer (los Detalles de una transferencia, con la
  /// tarjeta, el importe y el No.Operación): los pensamientos salen abajo para no taparlos.
  bool get thoughtLow => scene.kind == 'phone' && screenApp == 'tuzona' && tuzonaPage == TzPage.details;

  /// La compra más reciente ya está calificada: el jugador calificó en cuanto salió la tarjeta
  /// "Califica a…", antes de que el guion llegara a su `await: rate`. Cuando llega, se
  /// cumple sola (si no, la historia se quedaba esperando una calificación que ya no se puede dar).
  bool get _alreadyRated {
    final t = state.mostron?.ordered.where((t) => t.buy).firstOrNull;
    return t != null && t.status == TradeStatus.success && t.stars != null;
  }

  /// En `s3-comprar/b3`, Mayra señala las calificaciones del vendedor en el detalle de la orden.
  bool get highlightOrderRating => phase == Phase.story && scene.id == 's3-comprar' && currentLine?.id == 'b3';

  /// La orden que espera **Crear orden** (`create_order`), si la espera.
  MostronOrder? get mostronFormOrder =>
      awaits(AwaitKind.createOrder) ? chapter.mostron?.order(pendingAwait!.value) : null;

  /// **Publicar orden** con [side] y [sats]: solo la que espera el guion. Vuelve al Libro para
  /// mostrar la orden publicada antes de que llegue la notificación de que la tomaron.
  bool mostronCreateOrder(String side, int sats) {
    final o = mostronFormOrder;
    if (!_inMostron || o == null || side != o.side || sats != orderSats(o.id)) return false;
    (state.mostron ??= MostronState()).open(o.id, buy: false, status: TradeStatus.pending);
    mostronGo('book', null, notify: false);
    _storyHere();
    _finishLine();
    return true;
  }

  /// **Copiar factura** en Bloquear tus sats: copia la factura retenida al portapapeles del juego.
  void mostronCopyHoldInvoice(String id) {
    final code = trade(id)?.holdCode;
    if (!_inMostron || code == null) return;
    clipboard = code;
    _changed();
  }

  /// **Publicar orden** cuando el guion no espera ninguna (`create_order`): el formulario funciona,
  /// pero la orden no se publica: se vuelve al Libro (el aviso breve lo pone la interfaz, esquema
  /// §2.9). Así el "+" nunca es un botón muerto y la historia no recibe operaciones que no conoce.
  void mostronPublishOutside() {
    if (!_inMostron || mostronFormOrder != null) return;
    mostronGo('book', null);
  }

  /// **Cancelar operación** → **Sí, cancelar**. Antes del bloqueo, el pensamiento de la orden y su
  /// `cancel_set`; con los sats bloqueados, `locked_thoughts.cancel`. El guion no la completa.
  void mostronCancel(String id) {
    final t = trade(id), o = chapter.mostron?.order(id);
    if (!_inMostron || t == null || o == null) return;
    if (TradeStatus.locked.contains(t.status)) {
      _flash(chapter.mostron?.lockedCancel);
      return;
    }
    state.vars.addAll(o.cancelSet);
    _flash(o.cancelThought);
  }

  /// **Abrir disputa** → **Sí**: `locked_thoughts.dispute` (el guion no la abre).
  void mostronDispute(String id) {
    if (!_inMostron || trade(id) == null) return;
    _flash(chapter.mostron?.lockedDispute);
  }

  /// Con los sats bloqueados salen Cancelar y Abrir disputa solo si hay `locked_thoughts`.
  bool get mostronLockedButtons => chapter.mostron?.lockedCancel != null || chapter.mostron?.lockedDispute != null;

  /// La hoja "¿Liberar los sats?" → **Sí, liberar** ([confirm]) o **Volver**. Con `release`, libera;
  /// con `release_attempt`, se cumple sin liberar (script.md §6). Si el guion aún no lo pide (el
  /// jugador no ha comprobado su banco), Mostrón no libera, la historia no se mueve y devuelve false:
  /// la interfaz avisa de que primero compruebe el banco.
  bool mostronRelease(String id, {required bool confirm}) {
    final t = trade(id);
    if (!_inMostron || t == null || t.buy) return false;
    if (awaits(AwaitKind.releaseAttempt)) {
      _storyHere();
      _finishLine();
      return true;
    }
    if (!confirm || !awaits(AwaitKind.release) || t.status != TradeStatus.fiatSent) return false;
    if (t.holdCode != null) _settleHold(t.holdCode!, paid: true);
    t.status = TradeStatus.success;
    _storyHere();
    _finishLine();
    return true;
  }

  /// Lo que hace la otra parte (`counterpart_marks`, script.md §2.9.3).
  void _counterpartMarks(String id, String mark) {
    final m = state.mostron ??= MostronState();
    final o = chapter.mostron?.order(id);
    var t = m.trade(id);
    switch (mark) {
      case 'take':
        t ??= m.open(id, buy: false, status: TradeStatus.pending);
        t.status = TradeStatus.waitingPayment;
        final w = state.naranjita;
        if (w != null && o != null && o.fixed) {
          final name = UiStrings.appNames['mostron'] ?? 'Mostrón';
          t.holdCode = w
              .addInvoiceFrom(name, mostronLock(id), name, day: chapter.number, clock: state.clock, hold: true)
              .code;
        }
      case 'lock':
        t ??= m.open(id, buy: true, status: TradeStatus.waitingPayment);
        t.status = TradeStatus.active;
      case 'fiat_sent':
        t?.status = TradeStatus.fiatSent;
      case 'release':
        t?.status = TradeStatus.success;
        // Compra con factura de Marañón: las fichas llegan a Marañón.
        final m2 = state.maranon, code = t?.invoiceCode;
        final bill = code == null ? null : m2?.bills.remove(code);
        if (t != null && m2 != null && bill != null && t.buy) {
          m2.add(bill.mint, bill.tokens);
          m2.received = bill.amount;
          state.naranjita?.lightning.find(code!)?.paid = true;
          t.toMaranon = true;
        }
      case 'dispute':
        t?.status = TradeStatus.dispute;
    }
    // Con `take` (orden publicada por el jugador), Mostrón se queda en el Libro hasta que el
    // jugador toque el aviso de notificación o abra la operación.
    if (screenApp == 'mostron' && mark != 'take') mostronGo('trade', id, notify: false);
  }

  /// El fallo del minijuego `dispute` (script.md §12.13): `cancel` devuelve lo retenido; `settle`
  /// lo paga. La orden no vuelve al libro.
  void disputeResult(String result) {
    final mg = minigame;
    final id = mg is DisputeSpec ? mg.trade : null;
    final t = trade(id);
    if (t == null || TradeStatus.closed.contains(t.status)) return;
    final cancel = result != 'settle';
    if (t.holdCode != null) _settleHold(t.holdCode!, paid: !cancel);
    t.status = cancel ? TradeStatus.canceledByAdmin : TradeStatus.settledByAdmin;
    _changed();
  }

  /// La conversación de una operación (app `mostron`), con el alias de la otra parte.
  Conversation _tradeChat(String id) {
    final key = 'mt:$id';
    return state.phone.chats.where((c) => c.key == key).firstOrNull ??
        _add(Conversation(app: 'mostron', key: key, name: chapter.mostron?.order(id)?.counterpartAlias ?? ''));
  }

  /// Los mensajes del chat de una operación.
  List<ChatMessage> tradeMessages(String id) =>
      state.phone.chats.where((c) => c.key == 'mt:$id').firstOrNull?.messages ?? const [];

  // TuZona: Historial y Detalles.

  /// El movimiento de los Detalles.
  TzEntry? tuzonaDetail;

  /// Los Detalles se abrieron solos tras "Transferencia realizada".
  bool _tzDetailsAfterPay = false;

  /// El importe del formulario: todo el saldo (`transfer.all`), el `cup` de `transfer.order` o `transfer.amount`.
  String? get transferAmount {
    final t = transfer;
    if (t?.all == true) {
      final cup = chapter.salary?.cupAt(state.momentId);
      return cup != null ? '$cup' : null;
    }
    if (t?.order != null) return '${cupOf(t!.order!).firstOrNull ?? ''}';
    return t?.amount;
  }

  void _tuzonaMove(TzLineMove m, {required bool incoming}) {
    final cup = cupOf(m.order).firstOrNull ?? 0;
    (state.tuzona ??= TuzonaState()).entries.add(
      TzEntry(
        amount: incoming ? cup : -cup,
        op: m.op,
        time: now24(),
        card: m.toCard,
        bank: m.bank,
        note: m.note == null ? '' : fill(m.note!),
        mobile: m.mobile,
      ),
    );
  }

  /// La hora del teléfono en 24 horas. Las 7 son de mañana si ninguna escena anterior del capítulo
  /// lleva una hora de 8 a 12 (el capítulo empieza de mañana).
  String now24([int addMinutes = 0]) {
    final at = chapter.scenes.indexOf(scene);
    final before = at < 0 ? const <Scene>[] : chapter.scenes.take(at);
    final afternoon = before.any((s) {
      final h = int.tryParse(s.clock?.split(':').first ?? '') ?? 0;
      return h >= 8 && h <= 12;
    });
    return clockTo24(state.clock, addMinutes: addMinutes, sevenIsMorning: !afternoon);
  }

  /// El Historial: lo de hoy y lo de ayer, lo más reciente arriba.
  List<TzEntry> get tuzonaHistory {
    final all = [
      for (final m in chapter.tuzona?.movements ?? const <TzMovementSpec>[]) TzEntry.fromSpec(m, month: month),
      ...?state.tuzona?.entries,
    ];
    int key(TzEntry e) =>
        (switch (e.day) {
              'anteayer' => 0,
              'ayer' => 1,
              _ => 2,
            }) *
            10000 +
        e.minutes;
    final indexed = [for (var i = 0; i < all.length; i++) (i, all[i])];
    indexed.sort((a, b) {
      final c = key(b.$2).compareTo(key(a.$2));
      return c != 0 ? c : b.$1.compareTo(a.$1);
    });
    return [for (final x in indexed) x.$2];
  }

  /// La fecha de "hoy" (un día fijo del mes del indicador) y de "ayer": "14/03/2026".
  String tzDate(String day) {
    final m = month ?? '2026-03';
    final p = m.split('-');
    final d = switch (day) {
      'anteayer' => 12,
      'ayer' => 13,
      _ => 14,
    };
    return '$d/${p.length > 1 ? p[1] : '03'}/${p.first}';
  }

  /// Transferir → **Historial**: cumple `tuzona_movements`.
  void tuzonaOpenHistory() {
    if (!_inTuzona) return;
    tuzonaPage = TzPage.history;
    if (awaits(AwaitKind.tuzonaMovements)) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  /// Un movimiento del Historial → sus Detalles.
  void tuzonaOpenDetails(TzEntry e) {
    if (!_inTuzona) return;
    tuzonaDetail = e;
    _tzDetailsAfterPay = false;
    _tzGo(TzPage.details);
  }

  // --- Minijuegos (script.md §12) ---

  /// Datos del minijuego de la escena en curso (`BarterSpec` o `AuctionSpec`).
  Object? get minigame => scene.kind == 'minigame' && phase == Phase.story ? chapter.minigames[scene.minigame] : null;

  /// Acciones ya hechas en el minijuego en curso (para retomarlo a mitad).
  List<String> get minigameLog => state.minigameScene == scene.id ? List.of(state.minigameLog ?? const []) : const [];

  /// El jugador hizo algo en el minijuego: se guarda la partida con sus acciones.
  void saveMinigame(List<String> log) {
    if (minigame == null) return;
    state
      ..minigameScene = scene.id
      ..minigameLog = List.of(log);
    onSave?.call(
      _entry.copy()
        ..minigameScene = scene.id
        ..minigameLog = List.of(log),
    );
  }

  /// El minijuego se completó: la escena sigue por `next`.
  void completeMinigame() {
    if (minigame == null) return;
    state
      ..minigameScene = null
      ..minigameLog = null;
    _go(scene.next ?? 'end');
  }

  /// Susurro: "Añadir por alias". Devuelve false si el alias no coincide.
  bool confirmAlias(String alias) {
    if (!awaits(AwaitKind.alias) || screenApp != 'susurro') return false;
    if (alias.trim().toLowerCase() != pendingAwait!.value!.toLowerCase()) return false;
    // El contacto ya existe, aunque aún no tiene nombre (solo el avatar).
    final c = _create('susurro', contact: 'unknown', alias: true);
    _moveStory('susurro', c.key);
    _finishLine();
    return true;
  }

  /// Datos de la transferencia de la escena (solo en escenas `tuzona`).
  TransferSpec? get transfer => scene.kind == 'phone' && scene.app == 'tuzona' ? scene.transfer : null;

  bool get _inTuzona => phase == Phase.story && screenApp == 'tuzona';

  void _tzGo(TzPage page, {TzPage? via}) {
    if (page == TzPage.form) tuzonaVia = via;
    tuzonaPage = page;
    _changed();
  }

  /// Inicio de TuZona → Transferir.
  void tuzonaTransfer() {
    if (_inTuzona) _tzGo(TzPage.transfer);
  }

  /// "A una tarjeta": con `card`, pide el número; sin él, abre el formulario.
  void tuzonaToCard() {
    if (!_inTuzona) return;
    tuzonaCard = null;
    transfer?.card == null ? _tzGo(TzPage.form) : _tzGo(TzPage.card);
  }

  /// "A un amigo": la lista `friends`. Sin ella, la lista sale vacía: "A un amigo" es para quien ya
  /// tienes guardado, y a alguien que no conoces (la otra parte de Mostrón) se le paga "A una
  /// tarjeta" (revisión del capítulo 6). Sin `card` tampoco hay otra vía: entonces, el formulario.
  void tuzonaToFriend() {
    if (!_inTuzona) return;
    tuzonaCard = null;
    final t = transfer;
    if (t?.friends == null && t?.card == null) {
      _tzGo(TzPage.form, via: TzPage.friends);
    } else {
      _tzGo(TzPage.friends);
    }
  }

  /// Número escrito (o pegado) en el campo No. Tarjeta del formulario "A una tarjeta". Si sus cifras
  /// coinciden con `card`, la pantalla pasa a [TzPage.form] (pista `form`) y devuelve true; si no,
  /// vuelve a [TzPage.card] (pista `card`) y devuelve false (con 16 cifras, la interfaz muestra
  /// `card_error`). Sin límite de intentos.
  bool tuzonaEnterCard(String input) {
    final card = transfer?.card;
    final onCard = tuzonaPage == TzPage.card || (tuzonaPage == TzPage.form && tuzonaVia == TzPage.card);
    if (!_inTuzona || !onCard || card == null) return false;
    if (cardDigits(input) != card) {
      if (tuzonaPage != TzPage.card) {
        tuzonaCard = null;
        _tzGo(TzPage.card);
      }
      return false;
    }
    if (tuzonaPage == TzPage.form) return true;
    tuzonaCard = card;
    _tzGo(TzPage.form, via: TzPage.card);
    return true;
  }

  /// Toque en un amigo de la lista. Solo `to` abre el formulario (con sus datos); devuelve false
  /// con cualquier otro nombre.
  bool tuzonaPickFriend(String name) {
    if (!_inTuzona || tuzonaPage != TzPage.friends || name != transfer?.to) return false;
    _tzGo(TzPage.form, via: TzPage.friends);
    return true;
  }

  /// Inicio de TuZona → Balance: el mismo saldo, sin avanzar la historia.
  void tuzonaBalance() {
    if (_inTuzona && tuzonaPage == TzPage.home) _tzGo(TzPage.balance);
  }

  /// Flecha de la barra de TuZona: retrocede una pantalla dentro de la app.
  void tuzonaBack() {
    if (!_inTuzona) return;
    switch (tuzonaPage) {
      case TzPage.balance:
        _tzGo(TzPage.home);
      case TzPage.form:
        _tzGo(tuzonaVia ?? TzPage.transfer);
      case TzPage.card || TzPage.friends:
        _tzGo(TzPage.transfer);
      case TzPage.transfer:
        _tzGo(TzPage.home);
      case TzPage.history:
        _tzGo(TzPage.transfer);
      // Los que se abrieron solos tras pagar se cierran al inicio (esquema §2.3.1); los de una
      // fila, al Historial.
      case TzPage.details:
        _tzGo(_tzDetailsAfterPay ? TzPage.home : TzPage.history);
      case TzPage.home:
        break;
    }
  }

  void pay() => _tuzonaAction(AwaitKind.pay);

  /// Lo que el jugador escribió en el formulario de TuZona (con `tuzona.loading`): el móvil a
  /// confirmar y la descripción, para el Historial y los Detalles.
  String? _typedMobile;
  String? _typedNote;

  /// **ACEPTAR** con lo que escribió el jugador en el formulario (revisión del cap. 6: los campos no
  /// vienen rellenos). Comprueba la tarjeta (`card`, salvo por la vía de amigos, donde ya está) y el
  /// importe (`transfer.amount` o el `cup` de `transfer.order`). Devuelve qué campo falla
  /// ([TzField.card] o [TzField.amount]) sin enviar nada, o null si salió (es [pay]).
  TzField? payTyped({String card = '', required String amount, String mobile = '', String note = ''}) {
    if (!awaits(AwaitKind.pay) || screenApp != 'tuzona') return null;
    final t = transfer;
    if (tuzonaVia != TzPage.friends && t?.card != null && cardDigits(card) != t!.card) return TzField.card;
    final want = int.tryParse(transferAmount ?? '');
    // "770", "770.00" o "770,00" (el banco muestra dos decimales).
    final got = double.tryParse(amount.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.'));
    if (want != null && got != want.toDouble()) return TzField.amount;
    _typedMobile = mobile.trim().isEmpty ? null : mobile.trim();
    _typedNote = note.trim();
    pay();
    return null;
  }

  void retry() => _tuzonaAction(AwaitKind.retry);

  void tapCard(String product) {
    if (!awaits(AwaitKind.card)) return;
    _finishLine();
  }

  /// Botón Saltar: va a `next` aplicando el último `salary:` y el último `objective:` de la escena,
  /// sin animación (script.md §1). La hora y la batería ya se aplicaron al entrar.
  void skipScene() {
    if (!canSkip) return;
    bool ok(Line l) => l.condition == null || l.condition!.eval(state.vars, state.strVars);
    final last = scene.lines.lastWhere((l) => l.salary != null && ok(l), orElse: () => Line(id: ''));
    if (last.salary != null) {
      state.momentId = last.salary;
      _events.add(MomentEvent(last.salary, melt: false));
    }
    final obj = scene.lines.lastWhere((l) => l.hasObjective && ok(l), orElse: () => Line(id: ''));
    if (obj.hasObjective) _applyObjective(obj);
    _go(scene.next!);
  }

  void _applyObjective(Line l) {
    final ref = l.objective == null ? null : '${scene.id}/${l.id}';
    state.objectiveLine = ref;
    // La libreta: un objetivo nuevo se escribe al final, salvo que repita el último.
    if (ref != null) {
      final last = state.objectiveLog.lastOrNull;
      final lastText = last == null ? null : objectiveText(chapter, last)?.resolve(Gender.n);
      if (lastText != l.objective!.resolve(Gender.n)) state.objectiveLog.add(ref);
    }
  }

  /// Una línea de la libreta.
  ({String text, bool done})? _note(String ref, bool current) {
    final t = objectiveText(chapter, ref);
    return t == null ? null : (text: text(t), done: !current);
  }

  /// La página de la libreta de este capítulo: los cumplidos y, al final, el actual.
  List<({String text, bool done})> get notebookPage {
    final log = state.objectiveLog;
    return [for (var i = 0; i < log.length; i++) ?_note(log[i], i == log.length - 1 && state.objectiveLine != null)];
  }

  /// Apps de la pantalla de inicio: también "Mis notas", que existe desde el Prólogo sin que el
  /// guion la instale (decidido el 8 dic 2026). Va detrás de Ajustes.

  // Configuración del teléfono (kind: setup).

  /// Devuelve false si el nombre no tiene entre 1 y 20 caracteres.
  bool submitName(String name) {
    final n = name.trim();
    if (phase != Phase.setup || currentLine?.input != 'name') return false;
    if (n.isEmpty || n.characters > 20) return false;
    state.name = n;
    _nextSetupLine();
    return true;
  }

  void submitGender(Gender g) {
    if (phase != Phase.setup || currentLine?.input != 'gender') return;
    state.gender = g;
    _nextSetupLine();
  }

  /// Ajustes: cambiar cómo habla el juego. Se guarda enseguida.
  /// Un pensamiento suelto que se cierra con un toque y no mueve la historia (el `thought` de un
  /// guiño, script.md §8.5).
  void flashText(GText t) => _flash(t);

  /// Se abrió la tarjeta de un guiño (script.md §8.5): se apunta, para un logro futuro. No cambia
  /// la historia.
  void quoteRead(String id) {
    if (!state.quotesRead.add(id)) return;
    _entry.quotesRead.add(id);
    onSave?.call(_entry.copy());
  }

  void setGender(Gender g) {
    state.gender = g;
    _entry.gender = g;
    onSave?.call(_entry.copy());
    _changed();
  }

  // Pruebas (kind: quiz).

  QuizSet? get quizSet => scene.kind == 'quiz' ? chapter.quizzes[scene.quiz] : null;

  void quizStart() {
    if (phase != Phase.quizIntro) return;
    final set = quizSet!;
    quizSession = QuizSession(set, QuizRecord(takenInChapter: chapter.number));
    _events.add(GlitchEvent(salto));
    phase = Phase.quiz;
    _changed();
  }

  void quizLater() {
    if (phase != Phase.quizIntro) return;
    _go(scene.onSkip!);
  }

  void quizAnswer(String optionId) {
    final s = quizSession;
    if (phase != Phase.quiz || s == null) return;
    s.answer(optionId);
    if (s.finished) {
      quizRecords.sets[s.set.id] = s.record;
      onQuizSave?.call(quizRecords);
      phase = Phase.quizDone;
    }
    _changed();
  }

  void _finishQuiz() {
    quizSession = null;
    _go(scene.next!);
  }

  // --- Ejecución -------------------------------------------------------------------

  void _enterScene(String id, {bool markSeen = true}) {
    if (markSeen) state.seen.add(scene.id);
    _detourReturn = null;
    scene = chapter.sceneIndex[id]!;
    state.sceneId = id;
    _index = 0;
    _awaitDone = false;
    _loading = false;
    banner = null;
    _screenLog.clear();
    quizSession = null;
    screenApp = scene.kind == 'phone' ? scene.app : null;
    storyApp = screenApp;
    storyChat = null;
    openChatKey = null;
    aliasFormOpen = false;
    tuzonaPage = TzPage.home;
    tuzonaVia = null;
    tuzonaCard = null;
    composer = null;
    _sharedInto = null;
    _barterChat = null;
    _doneAhead.clear();
    flashThought = null;
    _asideQueue.clear();
    _thoughtQueue.clear();
    contactsOpen = false;
    contactSheet = null;
    settingsPage = null;
    pinDots = 0;
    bluetoothReceiving = false;
    _callWith = null;
    _callChat = null;
    naranjitaOpenCode = null;
    tuzonaDetail = null;
    _typedMobile = null;
    _typedNote = null;
    crackPending = false;
    if (installing != null) {
      if (updating) {
        _applyUpdate(installing!);
      } else {
        _addApp(installing!);
      }
    }
    installing = null;
    updating = false;
    if (scene.kind == 'phone') {
      if (scene.clock != null) state.clock = scene.clock!;
      if (scene.battery != null) state.battery = scene.battery!;
    }
    _entry = state.copy();
    onSave?.call(_entry.copy());
    switch (scene.kind) {
      case 'setup':
        phase = Phase.setup;
        _changed();
      case 'quiz':
        phase = Phase.quizIntro;
        _changed();
      case 'minigame':
        // Espera a [completeMinigame]: no tiene líneas (script.md §12.1).
        phase = Phase.story;
        _changed();
      case 'end_card':
        // Tarjeta final del juego (capítulo 9): fuera de la historia, sin líneas.
        phase = Phase.story;
        _changed();
      default:
        phase = Phase.story;
        _run();
    }
  }

  /// Ejecuta líneas hasta llegar a una que espera al jugador.
  void _run() {
    for (var guard = 0; guard < 10000; guard++) {
      if (_index >= scene.lines.length) {
        if (scene.detour && inDetour) {
          _endDetour();
          return;
        }
        _go(scene.next ?? 'end');
        return;
      }
      final l = scene.lines[_index];
      _awaitDone = false;
      if (l.condition != null && !l.condition!.eval(state.vars, state.strVars)) {
        _index++;
        continue;
      }
      if (l.salary != null) {
        state.momentId = l.salary;
        _events.add(MomentEvent(l.salary, melt: l.effect == 'melt'));
      }
      if (l.effect == 'glitch') _events.add(GlitchEvent(salto));
      // `new_phone` (script.md §2.6): se aplica como `receive`, antes del texto.
      if (l.newPhone != null) _newPhone(l.newPhone!);
      // `effect: crack`: la historia espera a que acabe la caída.
      if (l.effect == 'crack') {
        crackPending = true;
        banner = null;
        _events.add(const CrackEvent());
        _changed();
        return;
      }
      if (l.hasObjective) _applyObjective(l);
      final w = state.naranjita;
      if (l.receive != null && w != null) {
        if (w.receive(l.receive!, day: chapter.number, clock: state.clock)) _requestAddress(w);
      }
      if (l.confirm && w != null) w.confirmLast();
      if (l.block != null) {
        if (w != null) {
          w.addBlocks(l.block!);
        } else {
          state.chain.advance(l.block!);
        }
        _applyFortressBlock();
      }
      // Capítulo 5: datos y mint caída (script.md §2.7 y §2.8).
      if (l.network != null) setNetwork(online: l.network == 'online');
      if (l.mintDown != null) state.maranon?.down.add(l.mintDown!);
      // Capítulo 8: estado de la mempool y del servidor de la cajita (specs/08-the-fortress.md §15).
      if (l.mempool != null) state.mempoolState = l.mempool!;
      if (l.cajitaServer != null) {
        state.cajitaServer = l.cajitaServer!;
        if (l.cajitaServer == 'down' && state.cajita != null) {
          state.cajita!.unlocked = false;
        }
      }
      // Capítulo 9: ocultar indicador, tachar lista de viaje y silencio de Faro.
      if (l.hud == 'none') state.hudHidden = true;
      if (l.checklistDone != null) state.checklistDone.add(l.checklistDone!);
      if (l.silent) state.faroSilent = true;
      // Naranjita 1.3 (script.md §2.5): cobros de Lightning y la factura de otra persona.
      if (l.receiveLnFail != null) lnReceive(l.receiveLnFail!);
      if (l.receiveLn != null) lnReceive(l.receiveLn!);
      if (l.invoice != null) lnInvoiceFrom(l.invoice!);
      // Naranjita 1.4: un cobro a la dirección Lightning (spec 06 §7.12).
      final lnAddrSats = receiveLnAddressSats(l);
      if (lnAddrSats != null) lnReceiveAddress(lnAddrSats);
      // Capítulo 6: lo que hace la otra parte en Mostrón y los movimientos de TuZona de fuera de
      // cámara (script.md §2.9.3 y §2.3.1).
      if (l.trade != null && l.counterpartMarks != null) _counterpartMarks(l.trade!, l.counterpartMarks!);
      if (l.tuzonaIncome != null) _tuzonaMove(l.tuzonaIncome!, incoming: true);
      if (l.tuzonaOutgoing != null) _tuzonaMove(l.tuzonaOutgoing!, incoming: false);
      // Capítulo 7: la línea gris "se unió con el enlace de invitación" (script.md §7.4).
      if (l.joined != null) _joined(l.joined!);
      final a = l.awaitSpec;
      if (a?.kind == AwaitKind.install ||
          a?.kind == AwaitKind.update ||
          l.notify == 'apklisto' ||
          (a?.kind == AwaitKind.app && a?.value == 'apklisto')) {
        state.storeOpen = true;
      }
      // `await: {app: X}` con X ya en pantalla: el jugador ya está ahí (la abrió antes de que el
      // guion lo pidiera). La historia pasa a X y la línea se cumple, salvo Naranjita con su
      // bienvenida o sus Novedades por tocar (se cumple al tocar Empezar o Seguir).
      if (a?.kind == AwaitKind.app &&
          l.text == null &&
          scene.kind == 'phone' &&
          screenApp == a!.value &&
          (a.data != 'disputes' || (mostronPage == 'chats' && mostronDisputes))) {
        _storyHere();
        final w = state.naranjita;
        final pendingScreen = a.value == 'naranjita' && _naranjitaGate(w);
        if (!pendingScreen) {
          if (!_applySetAndGoto(l)) return;
          continue;
        }
      }
      // Compartir ya dejó la dirección en la caja de ese chat: `paste` pasa solo (script.md §2.5).
      if (a?.kind == AwaitKind.paste && l.text == null && _sharedInto != null) {
        final shared = _sharedInto;
        _sharedInto = null;
        if (shared == openChatKey && composer != null) {
          storyApp = screenApp;
          storyChat = shared;
          if (!_applySetAndGoto(l)) return;
          continue;
        }
      }
      // `have_tokens` con las fichas ya en Marañón (o sin forma de pasarlas) pasa sola.
      if (a?.kind == AwaitKind.haveTokens && l.text == null && _tokensReady(a!.data as HaveTokensAwait)) {
        if (!_applySetAndGoto(l)) return;
        continue;
      }
      // `have_room` con hueco en Naranjita (o sin forma de hacerlo) pasa sola.
      if (a?.kind == AwaitKind.haveRoom && l.text == null && _roomReady(a!.data as HaveRoomAwait)) {
        if (!_applySetAndGoto(l)) return;
        continue;
      }
      // `create_ln_address` con la dirección ya creada pasa sola.
      if (a?.kind == AwaitKind.createLnAddress && l.text == null && state.naranjita?.lnAddress != null) {
        if (!_applySetAndGoto(l)) return;
        continue;
      }
      // Una acción de Naranjita que el jugador ya hizo en esta escena pasa sola.
      if (a != null && l.text == null && _doneAhead.remove(a.kind)) {
        storyApp = awaitApp[a.kind] ?? storyApp;
        storyChat = null;
        if (!_applySetAndGoto(l)) return;
        continue;
      }
      // Un `install`, `update`, `uninstall`, `rate` o `fiat_sent` que ya se cumplió pasa solo.
      if (l.text == null &&
          ((a?.kind == AwaitKind.install && isInstalled(a!.value!)) ||
              (a?.kind == AwaitKind.update && _updated(a!.value!)) ||
              (a?.kind == AwaitKind.uninstall && !isInstalled(a!.value!)) ||
              (a?.kind == AwaitKind.rate && _alreadyRated) ||
              (a?.kind == AwaitKind.fiatSent && _alreadyFiatSent) ||
              // Capítulo 7: el PIN ya puesto y el chat ya bloqueado pasan solos.
              (a?.kind == AwaitKind.settings && state.phone.pinSet) ||
              (a?.kind == AwaitKind.block && state.phone.blocked.contains(a!.value)) ||
              // Capítulo 8: si el cable de la cajita ya estaba enchufado, `hw_cable` pasa solo.
              (a?.kind == AwaitKind.hwCable && (state.cajita?.connected ?? false)))) {
        if (!_applySetAndGoto(l)) return;
        continue;
      }
      if (l.waits) {
        // Una acción de Mostrón sobre una operación: la pantalla de la operación, si Mostrón está
        // a la vista (así el botón que hay que tocar se ve).
        if (a != null && _tradeFocus.contains(a.kind) && screenApp == 'mostron') {
          final t = state.mostron?.ordered.firstOrNull;
          if (t != null) mostronGo('trade', t.order, notify: false);
        }
        _present(l);
        _changed();
        return;
      }
      if (!_applySetAndGoto(l)) return;
    }
    throw StateError('Bucle sin fin en ${scene.id}');
  }

  /// La app ya está en la versión que ofrece la tienda (o no hay nada que actualizar).
  bool _updated(String app) {
    final item = chapter.phone.store.where((i) => i.app == app).firstOrNull;
    return item == null || !updateAvailable(item) && !(installing == app && updating);
  }

  /// Conversación de mensajería a la que fue el último `notify` presentado.
  String? _notifyChat;

  /// El chat del último `notify` está abierto en pantalla.
  bool get _notifyChatOnScreen =>
      _notifyChat != null && scene.kind == 'phone' && chatApps.contains(screenApp) && openChatKey == _notifyChat;

  /// La línea en curso es un `notify` de mensajería sin `await` cuyo chat está a la vista: se lee
  /// igual que un mensaje del chat de la historia.
  bool _notifyInView(Line l) =>
      l.notify != null &&
      chatApps.contains(l.notify) &&
      l.awaitSpec == null &&
      banner == null &&
      _lastShown == '${scene.id}/${l.id}' &&
      _notifyChatOnScreen &&
      conversation(_notifyChat)?.app == l.notify;

  void _present(Line l) {
    _notifyChat = null;
    if (l.text == null && l.seedWord == null) return;
    _lastShown = '${scene.id}/${l.id}';
    // Un pensamiento no va a ningún chat ni a ninguna pantalla (script.md §11). Los subtítulos de
    // una llamada tampoco: salen en la pantalla de la llamada (script.md §7.4).
    if (l.thought || l.callWith != null) return;
    // Mostrón: la línea va al chat de la operación (script.md §2.9.2).
    if (l.trade != null && (l.speaker == 'counterpart' || l.speaker == 'player')) {
      final c = _tradeChat(l.trade!);
      final m = _message(l);
      c.messages.add(m);
      c.updated = m.serial;
      if (l.notify != null) {
        banner = NotificationBanner(
          app: l.notify!,
          sender: l.speaker == 'player' ? speakerName('player') : (c.name ?? ''),
          text: text(l.text!),
          opensApp: l.awaitSpec?.kind == AwaitKind.notification,
          chatKey: 'chat:${l.trade}',
        );
      } else if (screenApp == 'mostron') {
        mostronGo('chat', l.trade, notify: false);
      }
      return;
    }
    if (l.notify != null) {
      final app = l.notify!;
      Conversation? c;
      if (chatApps.contains(app)) c = _addMessage(l, app);
      _notifyChat = c?.key;
      // Con ese chat ya en pantalla, el mensaje entra en él sin banner, como en un teléfono. La
      // historia no se mueve: sigue en su app (la pista sigue diciendo dónde volver).
      if (c != null && l.awaitSpec == null && _notifyChatOnScreen) return;
      banner = NotificationBanner(
        app: app,
        sender:
            l.from ??
            (l.speaker == 'system' ? (UiStrings.appNames[app] ?? speakerName(l.speaker!)) : speakerName(l.speaker!)),
        text: l.sender == null ? text(l.text!) : '${l.sender}: ${text(l.text!)}',
        opensApp: l.awaitSpec?.kind == AwaitKind.notification,
        chatKey: c?.key ?? (l.trade != null ? 'trade:${l.trade}' : null),
        photo: l.photo,
      );
      return;
    }
    final app = storyApp;
    if (scene.kind != 'phone' || app == null) return;
    // `from` sin `notify` (script.md §2.2): globo en el chat de `from`, que el motor abre si no
    // está en pantalla. Va a la mensajería de la historia o, si la historia está en otra app, a
    // la mensajería donde ya existe ese chat.
    if (l.from != null) {
      final chatApp = chatApps.contains(app) ? app : state.phone.chats.where((c) => c.name == l.from).firstOrNull?.app;
      if (chatApp != null) {
        final c = _addMessage(l, chatApp);
        _moveStory(chatApp, c.key);
        return;
      }
    }
    if (chatApps.contains(app)) {
      final c = _addMessage(l, app);
      storyChat = c.key;
      if (screenApp == app) openChatKey = c.key;
    } else {
      _screenLog.add((app, _message(l)));
    }
  }

  ChatMessage _message(Line l) {
    final sp = l.speaker ?? 'system';
    final alias = l.trade == null ? null : chapter.mostron?.order(l.trade)?.counterpartAlias;
    final r = l.receipt;
    return ChatMessage(
        serial: state.phone.serial++,
        speaker: sp,
        speakerName: sp == 'counterpart' && alias != null ? alias : speakerName(sp),
        receipt: r,
        // `seed_word` (script.md §2.5): la palabra la pone el motor, de la semilla actual.
        text: l.seedWord != null ? (seedWordAt(l.seedWord!) ?? '') : text(l.text!),
        sender: l.sender,
        // Con `from` (script.md §2.2) es un globo: recibido salvo que hable `player`, aunque el
        // `speaker` sea `system`.
        received: l.from != null && sp != 'player',
        photo: l.photo,
        surface: l.surface,
        // Sin datos, lo que escribe el jugador espera con el reloj de "sin enviar" (script.md §2.7).
        pending: state.offline && sp == 'player',
        mintLink: l.mintLink,
        voucher: l.photo != null ? l.voucher?.id : null,
        line: '${scene.id}/${l.id}',
        forwarded: l.forwarded,
        link: l.link,
        screenshot: l.screenshot,
        delivery: l.delivery,
      )
      ..receiptAt = r == null ? null : now24(r.timeOffsetMin)
      // Fuera de Mostrón (capítulo 7, script.md §2.15), el importe va en el comprobante.
      ..receiptCup = r == null ? null : (l.trade == null ? r.amount : cupOf(l.trade!).firstOrNull);
  }

  /// Añade la línea a su conversación (script.md §2.2, "A qué chat va cada línea").
  Conversation _addMessage(Line l, String app) {
    final c = l.from != null ? _named(app, l.from!) : _conversationFor(app, l.speaker ?? 'system');
    final m = _message(l);
    c.messages.add(m);
    c.updated = m.serial;
    return c;
  }

  Conversation _conversationFor(String app, String speaker) {
    final open = storyApp == app ? conversation(storyChat) : null;
    final character = speaker != 'player' && speaker != 'system';
    final chats = state.phone.chats.where((c) => c.app == app && c.name == null);
    if (!character) {
      if (open != null) return open;
      final latest = chats.toList()..sort((a, b) => b.updated.compareTo(a.updated));
      return latest.firstOrNull ?? _create(app);
    }
    // El contacto sin nombre (el número desconocido) pasa a ser quien habla después.
    if (open != null &&
        open.name == null &&
        (open.contact == speaker || open.contact == 'unknown' || open.contact == null)) {
      open.contact = speaker;
      return open;
    }
    return chats.where((c) => c.contact == speaker).firstOrNull ?? _create(app, contact: speaker);
  }

  /// `joined` (script.md §7.4): línea gris del motor en ese grupo, sin banner.
  void _joined(JoinedSpec j) {
    final app = state.phone.chats.where((c) => c.name == j.group).firstOrNull?.app ?? 'teveotodus';
    final c = _named(app, j.group);
    final m = ChatMessage(
      serial: state.phone.serial++,
      speaker: 'system',
      speakerName: '',
      text: UiStrings.joinedViaLink(j.number),
    );
    c.messages.add(m);
    c.updated = m.serial;
  }

  Conversation _named(String app, String name) =>
      state.phone.chats.where((c) => c.app == app && c.name == name).firstOrNull ??
      _add(Conversation(app: app, key: 'n:$name', name: name));

  Conversation _create(String app, {String? contact, bool alias = false}) => _add(
    Conversation(
      app: app,
      key: 'c${state.phone.serial++}',
      contact: contact,
      alias: alias,
      updated: state.phone.serial,
    ),
  );

  Conversation _add(Conversation c) {
    state.phone.chats.add(c);
    return c;
  }

  /// La historia pasa a otra app (y conversación), y el jugador la ve.
  void _moveStory(String app, String? chat) {
    storyApp = app;
    storyChat = chat;
    screenApp = app;
    openChatKey = chat;
    aliasFormOpen = false;
  }

  void _tuzonaAction(AwaitKind k) {
    if (!awaits(k) || screenApp != 'tuzona') return;
    final l = currentLine!;
    banner = null;
    // Lo que sigue (ruedita, error, Reintentar) va sobre el formulario.
    tuzonaPage = TzPage.form;
    if (!_applySetAndGoto(l)) return;
    // Propiedad `loading` de TuZona: la ruedita gira y la interfaz la para a los 5 s
    // ([loadingDone]).
    _loading = true;
    _changed();
  }

  void _finishLine() {
    final l = currentLine;
    if (l == null) return;
    banner = null;
    if (_applySetAndGoto(l)) _run();
  }

  /// Aplica `set` y después `goto` (o pasa a la línea siguiente).
  /// Devuelve true si hay que seguir ejecutando esta escena; false si ya se fue a otra.
  bool _applySetAndGoto(Line l) {
    state.vars.addAll(l.set);
    if (l.setStr.isNotEmpty) {
      state.strVars.addAll(l.setStr);
      final mode = l.setStr['cajita_modo'];
      if (mode != null && state.cajita != null) state.cajita!.mode = mode;
    }
    final g = l.goto;
    if (g == null) {
      _index++;
      return true;
    }
    final idx = scene.lineIndex[g];
    if (idx != null) {
      _index = idx;
      return true;
    }
    _go(g);
    return false;
  }

  /// Va a una línea de la escena, a otra escena, a `end` o a `lose`.
  void _go(String target) {
    banner = null;
    _loading = false;
    final idx = scene.lineIndex[target];
    if (idx != null && phase == Phase.story) {
      _index = idx;
      _run();
      return;
    }
    if (target == 'end') {
      state.seen.add(scene.id);
      state.ended = true;
      state.endLine = _lastShown;
      phase = Phase.ended;
      _entry = state.copy();
      onSave?.call(_entry.copy());
      _changed();
      return;
    }
    if (target == 'lose') {
      state.seen.add(scene.id);
      final derrotas = (state.vars['derrotas'] ?? 0) + 1;
      state.vars = GameState.startVars(chapter, state.inherited)..['derrotas'] = derrotas;
      state.strVars = GameState.startStrVars(chapter, state.inheritedStr);
      state.momentId = null;
      state.objectiveLine = null;
      state.objectiveLog.clear();
      state.clock = chapter.initialClock;
      state.battery = chapter.initialBattery;
      // Se conservan las apps instaladas y los contactos por alias; los mensajes se vacían.
      state.phone.resetChats(chapter.phone);
      _events.add(const MomentEvent(null, melt: false));
      _enterScene(chapter.restartScene.id);
      return;
    }
    _enterScene(target);
  }

  void _nextSetupLine() {
    _index++;
    if (_index >= scene.lines.length) {
      _go(scene.next ?? 'end');
    } else {
      _changed();
    }
  }

  void _changed() => onChange?.call();
}

extension on String {
  int get characters => runes.length;
}

/// El espacio entre dígitos de una cifra con miles ("9 800", "10 000"), cambiado por U+00A0, que no
/// parte la línea. Solo cuando detrás van exactamente tres dígitos: "el 1 de 2" no cambia.
String keepNumbersTogether(String s) => s.replaceAll(_thousandsSpace, '\u00A0');

final _thousandsSpace = RegExp(r'(?<=\d) (?=\d{3}(?!\d))');

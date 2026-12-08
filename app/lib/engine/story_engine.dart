// Motor de historia: ejecuta las escenas y líneas de un capítulo según content/schema/script.md.
//
// Dart puro. La interfaz (lib/phone/) lee el estado de presentación y llama a las acciones
// del jugador (advance, choose, openNotification…). Nada avanza por tiempo: el motor solo se
// mueve cuando la interfaz le pasa una acción. Las animaciones (glitch, goteo) son eventos que
// la interfaz reproduce sin frenar la historia.

import '../bitcoin_apps/naranjita/naranjita_state.dart';
import '../bitcoin_apps/naranjita/wallet/naranjita_wallet.dart';
import 'card.dart';
import 'game_state.dart';
import 'model.dart';
import 'phone_state.dart';

export 'phone_state.dart' show ChatMessage, Conversation, chatApps;
import 'quiz.dart';

enum Phase { setup, story, quizIntro, quiz, quizDone, ended }

/// Pantallas de TuZona (script.md §2.3). Sus nombres son las claves de `hint` con `await: pay`
/// (script.md §6.1). `balance` no tiene pista: solo muestra el saldo.
enum TzPage { home, balance, transfer, card, friends, form }

class NotificationBanner {
  const NotificationBanner({
    required this.app,
    required this.sender,
    required this.text,
    required this.opensApp,
    this.chatKey,
  });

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
  final void Function(String mnemonic)? onWalletCreated;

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
  String? screenApp;

  /// Conversación abierta en [screenApp] (null: la lista de chats).
  String? openChatKey;

  /// Apklisto recuerda la búsqueda y la ficha abierta al salir y volver, como en Android
  /// (T-024). Solo en memoria: no va en la partida guardada.
  String apklistoQuery = '';
  String? apklistoSelected;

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

  // --- Portapapeles, caja de texto y pensamientos sueltos (no se guardan) ---

  /// Portapapeles del teléfono del juego (lo último copiado con **Copiar**).
  String? clipboard;

  /// Lo pegado en la caja de texto de una mensajería, a la espera de **Enviar** (script.md §6).
  String? composer;

  /// App que se está descargando e instalando en Apklisto (null: ninguna).
  String? installing;

  /// Lo que tarda en instalarse una app: "Descargando…" y "Instalando…" (decisión de la persona,
  /// 8 dic 2026). La interfaz llama a [installDone] al acabar, como con la ruedita de TuZona.
  static const installTime = Duration(milliseconds: 3000);

  // --- Arranque ------------------------------------------------------------------

  /// Empieza (o retoma) la partida en la escena guardada.
  void start() {
    final w = state.naranjita;
    if (w != null && w.address == null) _requestAddress(w.mnemonic);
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

  /// `hud` de la escena en curso.
  String? get hud => scene.hud;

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
    final l = currentLine;
    if (phase != Phase.story || l == null || !l.thought || l.text == null) return null;
    return text(l.text!);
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
    final last = c.messages.lastOrNull;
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
    if (l.notify != null) return null;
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

  /// La historia espera que el jugador vuelva al inicio para abrir otra app: Atrás se resalta.
  bool get suggestsBack {
    final a = awaitedApp;
    return a != null && scene.kind == 'phone' && screenApp != 'home' && screenApp != 'lockscreen';
  }

  /// Pista de la línea que espera (script.md §6.1), ya resuelta; null si no hay. Con `await: pay`
  /// y una pista por pantalla, la de la pantalla de TuZona en la que está el jugador.
  String? get hint {
    final a = pendingAwait;
    if (a == null || scene.kind == 'setup') return null;
    final l = currentLine!;
    final screens = l.hintScreens;
    if (screens != null) {
      if (screenApp != 'tuzona') return null;
      final h = screens[tuzonaPage.name];
      return h == null ? null : text(h);
    }
    return l.hint == null ? null : text(l.hint!);
  }

  /// Cambia cuando hay progreso: otra línea o, con una pista por pantalla, otra pantalla de TuZona.
  /// El contador del globo de ayuda se reinicia con él.
  String get hintKey {
    final l = currentLine;
    final page = l?.hintScreens != null && screenApp == 'tuzona' ? tuzonaPage.name : '';
    return '${scene.id}/${l?.id}/$page';
  }

  /// Atrás se ve en las escenas `phone`, salvo en la pantalla de bloqueo.
  bool get canGoBack => phase == Phase.story && scene.kind == 'phone' && screenApp != 'lockscreen';

  /// Mientras se espera una acción concreta, el toque genérico no hace nada.
  bool get waitsForTap {
    if (phase != Phase.story) return phase == Phase.quizDone;
    final l = currentLine;
    // La ruedita de TuZona se para sola (script.md §2.3): el toque no la acorta.
    if (_loading) return false;
    // Un banner sin `await` se puede ignorar desde cualquier pantalla; un pensamiento se ve
    // encima de cualquier pantalla y se cierra al tocar.
    final loose = (l?.notify != null || l?.thought == true) && l?.awaitSpec == null;
    if (!atStory && !loose) return false;
    if (l == null || l.choices != null) return false;
    final a = l.awaitSpec;
    return a == null || a.kind == AwaitKind.tap || _awaitDone;
  }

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

  /// Sustituye `{nombre}` y `{salario}` y elige la variante de género.
  String text(GText t) => fill(t.resolve(gender));

  String fill(String s) => s
      .replaceAll('{nombre}', state.name ?? '')
      .replaceAll('{salario}', '${chapter.salary?.cupAt(state.momentId) ?? ''} CUP');

  /// Lo que ofrece Apklisto ahora: nada hasta [GameState.storeOpen]. Las copias de una app dejan
  /// de salir cuando la buena ya está instalada.
  List<StoreItem> get storeItems => state.storeOpen ? chapter.phone.store : const [];

  bool copyOffered(StoreItem item, StoreCopy c) => !isInstalled(item.app) || isInstalled(c.id);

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
    if (phase != Phase.story || !waitsForTap) return;
    _finishLine();
  }

  /// Duración de la ruedita de TuZona (propiedad `loading`, script.md §2.3).
  static const loadingTime = Duration(seconds: 5);

  /// La ruedita se para sola: la interfaz lo llama a los [loadingTime]. Excepción consciente a
  /// "nada avanza por tiempo": es respuesta de la interfaz, no de la historia.
  void loadingDone() {
    if (!_loading || phase != Phase.story) return;
    _loading = false;
    _run();
  }

  void choose(int i) {
    final l = currentLine;
    if (phase != Phase.story || !atStory || l?.choices == null || i < 0 || i >= l!.choices!.length) return;
    _go(l.choices![i].goto);
  }

  /// Toque en el banner.
  void tapBanner() {
    final b = banner;
    if (b == null) return;
    if (!b.opensApp) {
      // Sin `await`, tocar el banner solo lo cierra; la historia sigue con el toque normal.
      banner = null;
      _changed();
      return;
    }
    if (!awaits(AwaitKind.notification)) return;
    banner = null;
    _moveStory(b.app, b.chatKey);
    _awaitDone = true; // El mensaje ya está en el chat: se lee y se toca para seguir.
    _changed();
  }

  /// Atrás, como en Android. Nunca hace avanzar la historia:
  /// - en una mensajería, desde una conversación (o desde "Añadir por alias") vuelve a la lista de chats;
  /// - desde la lista o desde cualquier otra app, vuelve a la pantalla de inicio.
  void goBack() {
    if (!canGoBack || screenApp == 'home') return;
    if (chatApps.contains(screenApp) && (openChatKey != null || aliasFormOpen)) {
      openChatKey = null;
      aliasFormOpen = false;
    } else {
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
      // Naranjita la primera vez: el `await` se cumple al tocar Empezar (script.md §2.5).
      if (app == 'naranjita' && state.naranjita?.welcomed != true) {
        _changed();
        return;
      }
      _finishLine();
      return;
    }
    aliasFormOpen = false;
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
    _changed();
  }

  /// Apklisto: **Instalar**. Solo instala lo que el guion espera (`await: {install: …}`).
  /// Empieza la descarga: la app queda instalada y la historia sigue en [installDone].
  bool install(String app) {
    if (installing != null || phase != Phase.story || screenApp != 'apklisto' || isInstalled(app)) return false;
    // Las copias se instalan siempre; la app buena, solo cuando el guion la espera.
    final ok = chapter.phone.copy(app) != null || (awaits(AwaitKind.install) && pendingAwait!.value == app);
    if (!ok) return false;
    installing = app;
    _changed();
    return true;
  }

  /// Fin de la descarga y la instalación (la interfaz lo llama a los [installTime]).
  void installDone() {
    final app = installing;
    if (app == null) return;
    installing = null;
    _addApp(app);
    if (awaits(AwaitKind.install) && pendingAwait!.value == app) {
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
      final w = NaranjitaState(mnemonic: newGameMnemonic());
      state.naranjita = w;
      _requestAddress(w.mnemonic);
    }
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

  void _requestAddress(String mnemonic) {
    final cb = onWalletCreated;
    if (cb != null) {
      cb(mnemonic);
    } else {
      setNaranjitaAddress(mnemonic, deriveRegtestAddress(mnemonic));
    }
  }

  /// La dirección derivada de [mnemonic] ya está lista (si la wallet sigue siendo esa).
  void setNaranjitaAddress(String mnemonic, String address) {
    final w = state.naranjita;
    if (w == null || w.mnemonic != mnemonic || !isGameAddress(address)) return;
    w.address = address;
    // También en el guardado de la escena: la dirección es una caché de la semilla.
    if (_entryReady && _entry.naranjita?.mnemonic == mnemonic) _entry.naranjita!.address = address;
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
      _finishLine();
    } else {
      _changed();
    }
  }

  /// Recibir → **Copiar**: la dirección pasa al portapapeles del juego.
  void copyAddress() {
    final a = state.naranjita?.address;
    if (phase != Phase.story || screenApp != 'naranjita' || a == null) return;
    clipboard = a;
    if (awaits(AwaitKind.copyAddress)) {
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
        if (m.speaker != 'player' && m.speaker != 'system' && m.serial > bestSerial) {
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

  // --- Minijuegos (script.md §12) ---

  /// Datos del minijuego de la escena en curso (`BarterSpec` o `AuctionSpec`).
  Object? get minigame => scene.kind == 'minigame' && phase == Phase.story ? chapter.minigames[scene.minigame] : null;

  /// El minijuego se completó: la escena sigue por `next`.
  void completeMinigame() {
    if (minigame == null) return;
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

  /// "A un amigo": con `friends`, la lista; sin ella, el formulario.
  void tuzonaToFriend() {
    if (!_inTuzona) return;
    tuzonaCard = null;
    transfer?.friends == null ? _tzGo(TzPage.form, via: TzPage.friends) : _tzGo(TzPage.friends);
  }

  /// Número escrito en "A una tarjeta". Si sus cifras coinciden con `card`, abre el formulario y
  /// devuelve true; si no, false (la interfaz muestra `card_error`). Sin límite de intentos.
  bool tuzonaEnterCard(String input) {
    final card = transfer?.card;
    if (!_inTuzona || tuzonaPage != TzPage.card || card == null) return false;
    if (cardDigits(input) != card) return false;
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
      case TzPage.home:
        break;
    }
  }

  void pay() => _tuzonaAction(AwaitKind.pay);
  void retry() => _tuzonaAction(AwaitKind.retry);

  void tapCard(String product) {
    if (!awaits(AwaitKind.card)) return;
    _finishLine();
  }

  /// Botón Saltar: va a `next` aplicando el último `salary:` y el último `objective:` de la escena,
  /// sin animación (script.md §1). La hora y la batería ya se aplicaron al entrar.
  void skipScene() {
    if (!canSkip) return;
    bool ok(Line l) => l.condition == null || l.condition!.eval(state.vars);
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
  /// guion la instale (pedido por el director, 8 dic 2026). Va detrás de Ajustes.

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
    if (installing != null) _addApp(installing!);
    installing = null;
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
      if (l.condition != null && !l.condition!.eval(state.vars)) {
        _index++;
        continue;
      }
      if (l.salary != null) {
        state.momentId = l.salary;
        _events.add(MomentEvent(l.salary, melt: l.effect == 'melt'));
      }
      if (l.effect == 'glitch') _events.add(GlitchEvent(salto));
      if (l.hasObjective) _applyObjective(l);
      final w = state.naranjita;
      if (l.receive != null && w != null) w.movements.add(NaranjitaMovement(l.receive!));
      if (l.confirm && w != null) w.lastPending?.confirmed = true;
      final a = l.awaitSpec;
      if (a?.kind == AwaitKind.install || (a?.kind == AwaitKind.app && a?.value == 'apklisto')) state.storeOpen = true;
      // Un `install` o `uninstall` que ya se cumplió pasa solo.
      if (l.text == null &&
          ((a?.kind == AwaitKind.install && isInstalled(a!.value!)) ||
              (a?.kind == AwaitKind.uninstall && !isInstalled(a!.value!)))) {
        if (!_applySetAndGoto(l)) return;
        continue;
      }
      if (l.waits) {
        _present(l);
        _changed();
        return;
      }
      if (!_applySetAndGoto(l)) return;
    }
    throw StateError('Bucle sin fin en ${scene.id}');
  }

  void _present(Line l) {
    if (l.text == null) return;
    _lastShown = '${scene.id}/${l.id}';
    // Un pensamiento no va a ningún chat ni a ninguna pantalla (script.md §11).
    if (l.thought) return;
    if (l.notify != null) {
      final app = l.notify!;
      Conversation? c;
      if (chatApps.contains(app)) c = _addMessage(l, app);
      banner = NotificationBanner(
        app: app,
        sender: l.from ?? speakerName(l.speaker!),
        text: l.sender == null ? text(l.text!) : '${l.sender}: ${text(l.text!)}',
        opensApp: l.awaitSpec?.kind == AwaitKind.notification,
        chatKey: c?.key,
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
    return ChatMessage(
      serial: state.phone.serial++,
      speaker: sp,
      speakerName: speakerName(sp),
      text: text(l.text!),
      sender: l.sender,
      // Con `from` (script.md §2.2) es un globo: recibido salvo que hable `player`, aunque el
      // `speaker` sea `system`.
      received: l.from != null && sp != 'player',
    );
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

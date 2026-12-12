// Capítulo 7, "Anzuelo" (script.md §2.9.7 a §2.16, §6 "Capítulo 7" y §7.4): Balsa, Mensajes,
// Bluetooth, el bloqueo de pantalla, bloquear y llamar en TeVeoTodus, los contactos de los Agentes,
// la tarjeta de Disputas de Mostrón y los minijuegos `hooks` y `apk_check`. Parte del motor (accede a
// su estado privado). Dart puro.

part of 'story_engine.dart';

extension HookEngine on StoryEngine {
  // --- Contactos (script.md §2.16) ---

  /// El número de un contacto (`phone.contacts[].number`), si lo tiene.
  String? numberOf(String? name) => name == null ? null : state.phone.numbers[name];

  /// El contacto lleva el anzuelo (un minijuego `hooks` lo marcó).
  bool isHooked(String? name) => name != null && state.phone.hooked.contains(name);

  /// El chat está bloqueado.
  bool isBlocked(String? name) => name != null && state.phone.blocked.contains(name);

  /// Los contactos de una mensajería para la lista de **Contactos**: los vecinos con seña y las
  /// conversaciones con una persona que ya hay en esa app. Sin grupos.
  List<String> contactsOf(String app) {
    final out = <String>{
      for (final n in chapter.phone.contactOrder)
        if (state.phone.signs.containsKey(n)) n,
      ...state.phone.signs.keys,
      for (final c in state.phone.chats)
        if (c.app == app && c.name != null && !c.isGroup && !c.ambient) c.name!,
    };
    final list = out.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }

  /// Abre (o crea) el chat con [name] en la mensajería en pantalla.
  void openContactChat(String name) {
    final app = screenApp;
    if (app == null || !chatApps.contains(app)) return;
    contactsOpen = false;
    contactSheet = null;
    final c = _named(app, name);
    openChat(c.key);
  }

  void showContacts(bool open) {
    if (!chatApps.contains(screenApp)) return;
    contactsOpen = open;
    contactSheet = null;
    _changed();
  }

  void showContact(String? name) {
    contactSheet = name;
    _changed();
  }

  // --- Bloquear (script.md §6 y §7.4) ---

  /// El chat se puede bloquear: el capítulo lo pide en alguna línea, o ya está bloqueado.
  bool canBlock(Conversation c) {
    final n = c.name;
    if (n == null || c.isGroup) return false;
    if (isBlocked(n)) return true;
    return chapter.scenes.any(
      (s) => s.lines.any((l) => l.awaitSpec?.kind == AwaitKind.block && l.awaitSpec?.value == n),
    );
  }

  /// Bloquea el chat [key] (tras la confirmación).
  void blockChat(String key) {
    final c = conversation(key);
    if (c == null || c.name == null || phase != Phase.story) return;
    state.phone.blocked.add(c.name!);
    if (awaits(AwaitKind.block) && pendingAwait!.value == c.name) {
      storyApp = screenApp;
      storyChat = key;
      _finishLine();
      return;
    }
    _changed();
  }

  // --- Llamadas (script.md §7.4) ---

  /// El contacto de la llamada en curso. Null: sin llamada.
  String? get callWith => _callWith;

  /// El subtítulo de la llamada: la línea en curso con `call.with`. [player]: lo dice el jugador.
  ({String text, bool player})? get callSubtitle {
    final l = currentLine;
    if (_callWith == null || l?.callWith == null || l!.text == null || phase != Phase.story) return null;
    return (text: text(l.text!), player: l.speaker == 'player');
  }

  /// Toque en **Llamar** de un contacto. Solo llama cuando la historia lo espera.
  bool startCall(String name) {
    if (phase != Phase.story || !awaits(AwaitKind.call) || pendingAwait!.value != name) return false;
    final app = chatApps.contains(screenApp) ? screenApp! : 'teveotodus';
    _callWith = name;
    _callChat = _named(app, name).key;
    contactsOpen = false;
    contactSheet = null;
    storyApp = app;
    storyChat = openChatKey;
    screenApp = app;
    _finishLine();
    return true;
  }

  /// **Colgar**. [seconds]: lo que duró (una fila "Llamada de voz" en el chat).
  void hangUp({int seconds = 0}) {
    if (_callWith == null || !awaits(AwaitKind.hangUp)) return;
    final c = conversation(_callChat);
    if (c != null) {
      final m = ChatMessage(
        serial: state.phone.serial++,
        speaker: 'system',
        speakerName: '',
        text: UiStrings.voiceCall(seconds),
      );
      c.messages.add(m);
      c.updated = m.serial;
    }
    _callWith = null;
    _callChat = null;
    _finishLine();
  }

  // --- Bluetooth (script.md §2.12) ---

  /// La hoja "X quiere enviarte un archivo", a la vista.
  BluetoothSpec? get bluetoothOffer {
    final l = currentLine;
    if (phase != Phase.story || scene.kind != 'phone' || l?.bluetooth == null) return null;
    if (!awaits(AwaitKind.bluetooth) || _asideQueue.isNotEmpty || _thoughtQueue.isNotEmpty) return null;
    return l!.bluetooth;
  }

  /// **Aceptar**: la barra breve (la interfaz llama a [bluetoothReceived] al acabar).
  void bluetoothAccept() {
    if (bluetoothOffer == null) return;
    bluetoothReceiving = true;
    _changed();
  }

  /// Fin de la barra: el archivo queda en el teléfono y la línea se cumple.
  void bluetoothReceived() {
    final b = currentLine?.bluetooth;
    if (!bluetoothReceiving || b == null) return;
    bluetoothReceiving = false;
    if (!state.phone.files.contains(b.fileName)) state.phone.files.add(b.fileName);
    lastReceivedFile = b.fileName;
    _finishLine();
  }

  /// **Rechazar**: las líneas de `refuse` y, al cerrarlas, la hoja vuelve a salir.
  void bluetoothRefuse() {
    final b = bluetoothOffer;
    if (b == null) return;
    for (final r in b.refuse) {
      if (r.sign.isEmpty) {
        _thoughtQueue.add(r.text);
      } else {
        _asideQueue.add(r);
      }
    }
    _changed();
  }

  // --- Ajustes: el bloqueo de pantalla (script.md §2.14) ---

  bool get pinSet => state.phone.pinSet;

  /// Ajustes › Seguridad (`security`), › Bloqueo de pantalla (`lock`), › PIN (`pin1` y, al
  /// repetirlo, `pin2`). Null: la lista de Ajustes.
  void settingsGo(String? page) {
    if (screenApp != 'settings') return;
    settingsPage = page;
    pinDots = 0;
    _changed();
  }

  /// Un toque en el teclado del PIN (las teclas no tienen cifras): rellena un punto.
  void pinTap() {
    if (screenApp != 'settings' || (settingsPage != 'pin1' && settingsPage != 'pin2')) return;
    pinDots++;
    if (pinDots < 6) {
      _changed();
      return;
    }
    pinDots = 0;
    if (settingsPage == 'pin1') {
      settingsPage = 'pin2';
      _changed();
      return;
    }
    state.phone.pinSet = true;
    settingsPage = 'lock';
    if (awaits(AwaitKind.settings)) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  /// **Ninguno** en Bloqueo de pantalla.
  void pinNone() {
    if (screenApp != 'settings' || settingsPage != 'lock') return;
    state.phone.pinSet = false;
    _changed();
  }

  /// La historia espera el bloqueo de pantalla: Ajustes resalta el camino.
  bool get guideScreenLock => awaits(AwaitKind.settings) && !pinSet;

  /// Al empezar un capítulo con PIN (o en una línea `await: unlock_pin`), la pantalla de bloqueo
  /// lo pide (seis toques).
  bool get pinLocked =>
      phase == Phase.story && scene.kind == 'phone' && (state.pinPending || awaits(AwaitKind.unlockPin));

  void unlockTap() {
    if (!pinLocked) return;
    unlockDots++;
    if (unlockDots >= 6) {
      unlockDots = 0;
      state.pinPending = false;
      if (awaits(AwaitKind.unlockPin)) {
        _storyHere();
        _finishLine();
        return;
      }
    }
    _changed();
  }

  // --- Balsa (script.md §2.10) ---

  /// La página que enseña Balsa (null: la página en blanco).
  WebPage? get browserPage => chapter.phone.page(browserUrl);

  /// Abre [url] en Balsa (un enlace de un chat, el **Sitio web** de una ficha o un enlace de otra
  /// página). Durante un minijuego `hooks`, el enlace solo se abre con su opción `browse`.
  bool openUrl(String url) {
    if (phase != Phase.story || scene.kind != 'phone') return false;
    if (chapter.phone.page(url) == null || !isInstalled('browser')) return false;
    if (screenApp != 'browser') {
      _browserFrom = (app: screenApp, chat: openChatKey);
      _browserHistory.clear();
    } else if (browserUrl != null && browserUrl != url) {
      _browserHistory.add(browserUrl!);
    }
    browserUrl = url;
    browserBarOpen = false;
    browserMissing = null;
    screenApp = 'browser';
    openChatKey = null;
    // Sin datos, Balsa enseña "Sin conexión." en lugar de la página: la página no se ha visto.
    final want = awaits(AwaitKind.browser) ? pendingAwait!.value : null;
    final activeRes = activeBrowserSearch?.results;
    final matchesStoreGroup = want != null && activeRes != null && activeRes.contains(want) && activeRes.contains(url);
    if (!state.offline && want != null && (want == url || matchesStoreGroup)) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
    return true;
  }

  /// Toque en la barra: la dirección entera (o se cierra).
  void browserTapBar() {
    if (screenApp != 'browser') return;
    browserBarOpen = !browserBarOpen;
    if (browserBarOpen &&
        browserUrl != null &&
        !state.offline &&
        awaits(AwaitKind.browserBar) &&
        pendingAwait!.value == browserUrl) {
      _storyHere();
      _finishLine();
      return;
    }
    _changed();
  }

  /// Una dirección escrita a mano en la barra. Solo se abren las que declara el capítulo.
  void browserGoTo(String typed) {
    if (screenApp != 'browser') return;
    final url = normalizeUrl(typed);
    if (chapter.phone.page(url) != null) {
      openUrl(url);
      return;
    }
    if (browserUrl != null) _browserHistory.add(browserUrl!);
    browserUrl = null;
    browserMissing = typed.trim();
    browserBarOpen = false;
    _changed();
  }

  /// Toque en una casilla: salen sus pensamientos y Balsa se cierra.
  void browserField() {
    final p = browserPage;
    final f = p?.fields;
    if (screenApp != 'browser' || f == null) return;
    _thoughtQueue.addAll(f.think);
    _closeBrowser();
    _changed();
  }

  /// Atrás en Balsa: la página anterior, los resultados de búsqueda, la página de inicio o la app
  /// de antes.
  bool _browserBack() {
    if (_browserHistory.isNotEmpty) {
      browserUrl = _browserHistory.removeLast();
      browserMissing = null;
      browserBarOpen = false;
      return true;
    }
    if ((browserUrl != null || browserMissing != null) && browserSearchId != null) {
      browserUrl = null;
      browserMissing = null;
      browserBarOpen = false;
      return true;
    }
    if (browserUrl == null && browserSearchId != null) {
      browserSearchId = null;
      browserMissing = null;
      browserBarOpen = false;
      return true;
    }
    _closeBrowser();
    return true;
  }

  void _closeBrowser() {
    final from = _browserFrom;
    _browserFrom = null;
    _browserHistory.clear();
    browserUrl = null;
    browserSearchId = null;
    browserMissing = null;
    browserBarOpen = false;
    if (from != null && from.app != null && from.app != 'browser') {
      screenApp = from.app;
      openChatKey = from.chat;
    } else {
      screenApp = 'home';
      openChatKey = null;
    }
  }

  /// El **Sitio web** de la ficha de [id] (una app o una copia): el `website` del guion si lo pone,
  /// si no el del catálogo común (script.md §2.10.1). Null si su página no existe en el capítulo.
  String? websiteOf(String id) {
    final p = chapter.phone;
    final url = p.store.where((i) => i.app == id).firstOrNull?.website ?? p.websites[id];
    return p.page(url) == null ? null : url;
  }

  /// La versión que enseña el bloque `version` de una web (script.md §2.10.1): la publicada en el
  /// capítulo, salvo que Apklisto aún no la ofrezca porque la actualización llega más adelante en el
  /// capítulo (`await: {update: …}`); entonces, la publicada antes.
  String webVersion(WebBlock b) {
    final id = b.to;
    if (id == null) return b.value;
    final item = chapter.phone.store.where((i) => i.app == id && i.version == b.value).firstOrNull;
    if (item != null && !storeItems.contains(item)) return chapter.phone.previousVersions[id] ?? b.value;
    return b.value;
  }

  /// **Sitio web** de una ficha de Apklisto.
  bool openWebsite(StoreItem item) {
    final w = websiteOf(item.app);
    if (w == null) return false;
    return openUrl(w);
  }

  // --- Mostrón: Chat › Disputas (script.md §2.9.7) ---

  /// La historia espera `{app: mostron, screen: disputes}`.
  bool get awaitsDisputes =>
      awaits(AwaitKind.app) && pendingAwait!.value == 'mostron' && pendingAwait!.data == 'disputes';

  /// Pestaña **Mensajes** o **Disputas** de Chat.
  void mostronChatsTab({required bool disputes}) {
    mostronDisputes = disputes;
    mostronGo('chats', null, notify: false);
    if (disputes && awaitsDisputes && screenApp == 'mostron') {
      _storyHere();
      _finishLine();
      return;
    }
    _changed();
  }

  /// `mostron.fallback.disputes`: disputas cerradas para el capítulo jugado suelto.
  void _prepareMostron() {
    final spec = chapter.mostron;
    if (spec == null || spec.fallbackDisputes.isEmpty || state.seen.isNotEmpty) return;
    if (!chapter.phone.installed.contains('mostron')) return;
    final m = state.mostron ??= MostronState();
    if (m.trades.isNotEmpty) return;
    m.welcomed = true;
    m.node ??= spec.nodePicker?.nodes.where((n) => n.name == spec.node).firstOrNull?.id;
    for (final (alias, result) in spec.fallbackDisputes) {
      m.open(
        'fallback-$alias',
        buy: false,
        status: result == 'settle' ? TradeStatus.settledByAdmin : TradeStatus.canceledByAdmin,
      );
    }
  }

  // --- Minijuegos del capítulo 7 ---

  /// El texto de una línea del guion (`escena/línea`), ya resuelto.
  String lineText(String ref) {
    final p = ref.split('/');
    if (p.length != 2) return '';
    final sc = chapter.sceneIndex[p[0]];
    final i = sc?.lineIndex[p[1]];
    final t = i == null ? null : sc!.lines[i].text;
    return t == null ? '' : text(t);
  }

  /// La línea del guion `escena/línea`.
  Line? lineAt(String ref) {
    final p = ref.split('/');
    if (p.length != 2) return null;
    final sc = chapter.sceneIndex[p[0]];
    final i = sc?.lineIndex[p[1]];
    return i == null ? null : sc!.lines[i];
  }

  /// La conversación [name] de [app], si existe.
  Conversation? conversationNamed(String app, String name) =>
      state.phone.chats.where((c) => c.app == app && c.name == name).firstOrNull;

  /// Fin de una ronda de "Los anzuelos": sus variables y el anzuelo en el avatar del Agente.
  void completeHooks(Map<String, int> vars, String markAgent) {
    if (minigame == null) return;
    state.vars.addAll(vars);
    if (markAgent.isNotEmpty) state.phone.hooked.add(markAgent);
    completeMinigame();
  }

  /// Fin de "El sello": sus variables y, si se borró, el archivo fuera del teléfono.
  void completeApkCheck(Map<String, int> vars, {required String file, required bool deleted}) {
    if (minigame == null) return;
    state.vars.addAll(vars);
    if (deleted) state.phone.files.remove(file);
    completeMinigame();
  }
}

/// Una dirección escrita a mano, sin esquema ni barra final: `https://Mostron.kvola/` → `mostron.kvola`.
String normalizeUrl(String typed) {
  var u = typed.trim().toLowerCase();
  u = u.replaceFirst(RegExp(r'^[a-z]+://'), '');
  while (u.endsWith('/')) {
    u = u.substring(0, u.length - 1);
  }
  return u;
}

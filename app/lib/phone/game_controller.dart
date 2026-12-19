import 'dart:async';

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../engine/debug_start.dart';
import '../engine/game_state.dart';
import '../engine/glossary.dart';
import '../engine/loader.dart';
import '../engine/model.dart';
import '../engine/storage/save_store.dart';
import '../bitcoin_apps/cajita/cajita_controller.dart';
import '../bitcoin_apps/cajita/cajita_wallet.dart';
import '../bitcoin_apps/naranjita/wallet/naranjita_wallet.dart';
import '../engine/story_engine.dart';
import '../engine/quotes.dart';
import '../engine/story_manifest.dart';
import '../menu/link_opener.dart';
import '../menu/real_apps.dart';
import '../recording.dart' show kStartAllowed;
import 'comic_view.dart' show imageVariantsOf;
import 'ui_strings.dart';

const _contentRoot = 'assets/content';

/// Capítulos que conoce la app si el manifiesto de assets no se puede leer (tests).
const knownChapterFolders = [
  '00-prologue',
  '01-melting-money',
  '02-everyones-ledger',
  '03-twelve-words',
  '04-the-lightning',
  '05-the-blackout',
  '06-the-plaza',
  '07-the-hook',
  '08-the-fortress',
  '09-the-lighthouse',
];

/// La ficha si no se puede leer `story.yaml` (un test con otro bundle): solo id y título.
const _fallbackStory = StoryManifest(id: bundledStoryId, title: UiStrings.appTitle);

/// Une el motor con la interfaz: reparte los eventos de animación, guarda la partida y pasa de
/// un capítulo al siguiente (script.md §13). Desde el menú de inicio (specs/menu.md), el motor no
/// arranca hasta que se elige Continuar o Nueva partida ([resume], [newGame]).
class GameController extends ChangeNotifier {
  GameController(
    this.chapters,
    StoryEngine? engine,
    this.store, {
    this.characters = const {},
    this.imageVariants = const {},
    this.glossary = Glossary.empty,
    this.story = _fallbackStory,
    this.realApps,
    this.quotes = const {},
    this._saved,
    QuizRecords? records,
  }) : _records = records ?? QuizRecords() {
    if (engine != null) {
      _attach(engine);
      inPhone = true;
    }
  }

  /// Todos los capítulos, en orden (carpetas `00-…`, `01-…`).
  final List<Chapter> chapters;
  final SaveStore store;
  final Map<String, String> characters;

  /// Variantes por género de las imágenes del guion que van en el APK (`IMG-NNN-m.webp`…,
  /// script.md §8.0). Vacío si no se pudo leer el manifiesto: entonces, la imagen base.
  final Set<String> imageVariants;

  /// El glosario del canon para el diccionario "Palabras" de Mis notas (T-050).
  final Glossary glossary;

  /// La ficha de la historia (`content/story.yaml`; fase 0 de la librería).
  final StoryManifest story;

  /// "Apps de verdad" del menú (`content/canon/apps.yaml`). Null si no se pudo leer.
  final RealApps? realApps;

  /// Citas del canon (`content/canon/quotes.yaml`, script.md §8.5), por id. Vacío si no se pudo leer.
  final Map<String, Quote> quotes;

  /// Abre los enlaces de "Apps de verdad" en el navegador del sistema (los tests ponen uno falso).
  LinkOpener links = LinkOpener.platform();

  /// La partida guardada mientras el motor está parado (el menú la lee sin arrancarlo).
  Map<String, Object?>? _saved;
  QuizRecords _records;

  /// Depuración (`START=`): la partida en esa escena, para el primer [resume].
  (Chapter, GameState)? _debugStart;

  StoryEngine? _engine;
  StoryEngine get engine => _engine!;

  /// El motor ya arrancó (Continuar o Nueva partida).
  bool get started => _engine != null;

  /// Se ve el teléfono; si no, el menú de inicio.
  bool inPhone = false;

  /// Hay una escena de depuración (`START=`) esperando: `main` abre el teléfono directamente.
  bool get hasDebugStart => _debugStart != null;

  late HudController hud;
  final glitch = GlitchController();

  /// Cada caída del teléfono (`effect: crack`): la interfaz la anima.
  final crack = ValueNotifier<int>(0);

  /// El globo de ayuda está a la vista (script.md §6.1). Lo publica la capa de pistas.
  final hintShown = ValueNotifier<bool>(false);

  // Capítulo 8: controlador de la cajita y coordinación con Naranjita 1.5.
  CajitaController? _cajita;
  bool cajitaAddressVerified = false;
  bool cajitaSignatureReceived = false;
  String? cajitaServerStatus;

  /// Controlador activo de la cajita (se crea bajo demanda cuando la escena usa `device: cajita`).
  CajitaController get cajitaController {
    final e = engine;
    final c = e.ensureCajitaWallet();
    final existing = _cajita;
    if (existing != null && identical(existing.state, c)) {
      existing.serverUp = e.cajitaServer == 'up';
      _syncCajitaForAwait(existing);
      return existing;
    }
    existing?.dispose();
    return _cajita = CajitaController(
      state: c,
      serverUp: e.cajitaServer == 'up',
      autoTimers: !_underTest,
      onCableChanged: (connected) {
        if (connected) {
          e.hwConnectCable();
          if (e.awaits(AwaitKind.hwUnlock) || e.awaits(AwaitKind.hwPassphrase)) {
            _cajita?.requestPinForConnection(isNew: false);
          }
        } else {
          e.hwUnplug();
        }
        notifyListeners();
      },
      onPassphraseEnabled: () {
        e.hwEnablePassphrase();
        notifyListeners();
      },
      onPinSaved: () {
        cajitaServerStatus = null;
        e.hwSetPin();
        notifyListeners();
      },
      onUnlocked: (matches) {
        if (e.awaits(AwaitKind.hwPassphrase)) {
          final pass = (_cajita?.passphraseDraft ?? '').trim();
          final spec = e.pendingAwait?.data is HwPassphraseAwait ? e.pendingAwait!.data as HwPassphraseAwait : null;
          if (spec?.role == 'decoy') {
            final real = (c.passphrase ?? '').trim();
            final seedWords = (c.mnemonic ?? '').split(RegExp(r'\s+')).toSet();
            if (pass.length < 8 || pass == real || seedWords.contains(pass.toLowerCase())) {
              _cajita?.startPassphraseForUnlock();
              notifyListeners();
              return;
            }
          }
          e.hwSubmitPassphrase(pass);
        } else if (e.awaits(AwaitKind.hwTemporal)) {
          if (matches) {
            cajitaServerStatus = null;
            e.hwCompleteTemporal();
          } else {
            cajitaServerStatus = UiStrings.njHwMatchWrong;
            _cajita?.startPassphraseForUnlock();
          }
        } else {
          cajitaServerStatus = matches ? UiStrings.njHwMatchOk : UiStrings.njHwMatchWrong;
          e.hwUnlock();
        }
        notifyListeners();
      },
      onTempWordPicked: (picked) {
        final words = c.mnemonic?.trim().split(RegExp(r'\s+')) ?? const <String>[];
        if (words.isNotEmpty && picked != words.first) {
          _cajita?.startWordKeyboard(1);
          notifyListeners();
          return;
        }
        // Sincronizar huella por si la partida guardada traía la huella vieja sin contraseña extra.
        final pass = c.passphrase ?? '';
        if (c.mnemonic != null && pass.isNotEmpty) {
          final acct = deriveCajitaAccount(c.mnemonic!, passphrase: pass, addressIndex: c.addressIndex);
          c
            ..watchFingerprint = acct.fingerprint
            ..address = acct.address;
        }
        final spec = e.pendingAwait?.data is HwTemporalAwait ? e.pendingAwait!.data as HwTemporalAwait : null;
        if (spec?.skipPassphrase == true || !c.passphraseOn) {
          e.hwCompleteTemporal();
          _cajita?.finishBoot();
        } else {
          _cajita?.startPassphraseForUnlock();
        }
        notifyListeners();
      },
      onServerFailed: () {
        cajitaServerStatus = UiStrings.njHwServerDown;
        e.hwUnlock();
        notifyListeners();
      },
      onAddressVerified: (accepted) {
        if (accepted) {
          cajitaAddressVerified = true;
          e.hwConfirmReceiveAddress();
          notifyListeners();
        }
      },
      onSignResult: (signed) {
        cajitaSignatureReceived = signed;
        notifyListeners();
      },
      onReset: () {
        e.hwReset();
        notifyListeners();
      },
    );
  }

  /// En `hw_passphrase` de señuelo (`s6-senuelo`), abre directo la entrada de contraseña extra
  /// sin obligar a desenchufar ni reescribir palabras.
  void _syncCajitaForAwait(CajitaController ctrl) {
    final e = engine;
    if (!e.awaits(AwaitKind.hwPassphrase)) return;
    final spec = e.pendingAwait?.data is HwPassphraseAwait ? e.pendingAwait!.data as HwPassphraseAwait : null;
    if (spec?.role != 'decoy') return;
    if (ctrl.screen == CajitaScreen.home || ctrl.screen == CajitaScreen.off) {
      ctrl.state.connected = true;
      ctrl.startPassphraseForUnlock();
    }
  }

  /// ¿Debe mostrarse la cajita junto al teléfono en la escena actual?
  bool get showCajitaDevice =>
      started && engine.phase == Phase.story && engine.scene.kind == 'phone' && engine.scene.device == 'cajita';

  void requestCajitaPin({bool isNew = false}) {
    cajitaServerStatus = UiStrings.njHwAskingServer;
    cajitaController.requestPinForConnection(isNew: isNew);
    notifyListeners();
  }

  void requestCajitaVerifyAddress(String address) {
    cajitaAddressVerified = false;
    cajitaController.requestVerifyAddress(address);
    notifyListeners();
  }

  void requestCajitaSign({required int amount, required String toAddress, required int feeSats}) {
    cajitaSignatureReceived = false;
    cajitaController.requestSign(CajitaSignRequest(amountSats: amount, toAddress: toAddress, feeSats: feeSats));
    notifyListeners();
  }

  void confirmCajitaSignedSend() {
    cajitaSignatureReceived = false;
    engine.signWithCajita();
    notifyListeners();
  }

  /// Ya se aceptó el aviso de fuera del teléfono ("Entendido").
  bool noticeSeen = true;

  String get _saveName => saveNameFor(story.id);

  /// La instantánea del estado al empezar el capítulo en curso (para Reiniciar el capítulo).
  String get _startName => '$_saveName-start';

  void _snapshot(GameState st) => store.write(_startName, {...st.toJson(), 'story': story.id});
  String get _answersName => answersNameFor(story.id);

  void acceptNotice() {
    noticeSeen = true;
    store.write(noticeName, {'seen': true});
    notifyListeners();
  }

  static bool get _underTest => !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  /// El "?" de la barra de navegación: cada toque abre o cierra el globo de la pista.
  final hintToggle = ValueNotifier<int>(0);

  /// El "?" late: lleva un rato sin avanzar y hay pista.
  final hintPulse = ValueNotifier<bool>(false);

  /// Solo en depuración o en modo de grabación (`RECORDING=true`, ver `recording.dart`):
  /// `--dart-define=START=<capítulo>/<escena>` empieza en esa escena y
  /// `--dart-define=GENDER=m|f|n` elige el género (por defecto, n).
  static const debugStart = String.fromEnvironment('START');
  static const debugGender = String.fromEnvironment('GENDER', defaultValue: 'n');

  /// Carga la historia y retoma la partida guardada, con el teléfono a la vista (tests y
  /// herramientas). La app usa [open] y el menú.
  static Future<GameController> load({
    AssetBundle? bundle,
    SaveStore? store,
    List<String>? folders,
    String start = kStartAllowed ? debugStart : '',
    String gender = debugGender,
    bool? notice,
  }) async {
    final c = await open(bundle: bundle, store: store, folders: folders, start: start, gender: gender, notice: notice);
    c.resume();
    return c;
  }

  /// Carga la historia (capítulos, glosario, ficha) y lee la partida guardada **sin arrancar el
  /// motor** (menu.md §3.1): abrir el menú y cerrar la app no escribe nada.
  static Future<GameController> open({
    AssetBundle? bundle,
    SaveStore? store,
    List<String>? folders,
    String start = kStartAllowed ? debugStart : '',
    String gender = debugGender,
    bool? notice,
  }) async {
    final b = bundle ?? rootBundle;
    final s = store ?? await SaveStore.platform();
    final characters = parseCharacters(await b.loadString('$_contentRoot/canon/characters.yaml'));
    final chapters = <Chapter>[];
    final assets = await _assetList(b);
    // Sin glosario (un APK viejo o un test con otro bundle), Mis notas no muestra Palabras.
    var glossary = Glossary.empty;
    try {
      glossary = Glossary.parse(await b.loadString('$_contentRoot/canon/glossary.yaml'), assets: assets);
    } catch (_) {}
    var story = _fallbackStory;
    try {
      story = StoryManifest.parse(await b.loadString('$_contentRoot/story.yaml'));
    } catch (_) {}
    var quotes = const <String, Quote>{};
    try {
      quotes = Quote.parseAll(await b.loadString('$_contentRoot/canon/quotes.yaml'));
    } catch (_) {}
    // El catálogo común de webs de Balsa (script.md §2.10.1). Sin él, solo las páginas del guion.
    var sites = WebCatalog.empty;
    try {
      sites = parseWebCatalog(await b.loadString('$_contentRoot/web/sites.yaml'));
    } catch (_) {}
    RealApps? realApps;
    try {
      realApps = RealApps.parse(await b.loadString('$_contentRoot/canon/apps.yaml'));
    } catch (_) {}
    for (final f in folders ?? chapterFolders(assets, order: story.chapters)) {
      final dir = '$_contentRoot/chapters/$f';
      // No todos los capítulos tienen preguntas. Sin manifiesto, se prueba a leerlas.
      String? questions;
      if (assets == null || assets.contains('$dir/questions.yaml')) {
        try {
          questions = await b.loadString('$dir/questions.yaml');
        } catch (_) {
          questions = null;
        }
      }
      chapters.add(
        parseChapter(
          await b.loadString('$dir/script.yaml'),
          questionsYaml: questions,
          speakers: characters.keys.toSet(),
          folder: f,
          sites: sites,
        ),
      );
    }
    final saved = await s.read(saveNameFor(story.id));
    // El aviso de fuera del teléfono, la primera vez (en los tests, solo si se pide).
    final askNotice = notice ?? !_underTest;
    final noticeSeen = !askNotice || (await s.read(noticeName)) != null;
    final answers = await s.read(answersNameFor(story.id));
    final c = GameController(
      chapters,
      null,
      s,
      characters: characters,
      imageVariants: imageVariantsOf(assets ?? const {}),
      glossary: glossary,
      story: story,
      realApps: realApps,
      quotes: quotes,
      saved: saved == null || storyOfSave(saved) != story.id ? null : saved,
      records: answers == null ? null : QuizRecords.fromJson(answers),
    )..noticeSeen = noticeSeen;
    // Depuración: partida nueva en `<capítulo>/<escena>` (se ignora en release salvo en modo de grabación).
    if (kStartAllowed && start.contains('/')) {
      final (folder, scene) = (start.substring(0, start.indexOf('/')), start.substring(start.indexOf('/') + 1));
      final ch = chapters.where((c) => c.folder == folder || c.id == folder).firstOrNull;
      final g = Gender.values.where((v) => v.name == gender).firstOrNull ?? Gender.n;
      final st = ch == null ? null : debugStateAt(chapters, ch, scene, gender: g);
      if (st != null) {
        c._debugStart = (ch!, st);
      } else {
        debugPrint(
          'START=$start: no existe esa escena (formato <capítulo>/<escena>, p. ej. 01-melting-money/s4-imprenta)',
        );
      }
    }
    return c;
  }

  static Future<Set<String>?> _assetList(AssetBundle b) async {
    try {
      return (await AssetManifest.loadFromAssetBundle(b)).listAssets().toSet();
    } catch (_) {
      return null;
    }
  }

  /// Carpetas de `content/chapters/` que empaqueta la app, en el orden de la ficha ([order]) o,
  /// sin ficha, por nombre. Sin manifiesto, la lista conocida.
  static List<String> chapterFolders(Set<String>? assets, {List<String> order = const []}) {
    final re = RegExp(r'^assets/content/chapters/([^/]+)/script\.yaml$');
    final found = [
      for (final a in assets ?? const <String>{})
        if (re.firstMatch(a) case final m?) m[1]!,
    ]..sort();
    if (found.isEmpty) return knownChapterFolders;
    if (order.isEmpty) return found;
    // Primero las de la ficha, en su orden; después, las que no nombra (por nombre).
    return [
      for (final f in order)
        if (found.contains(f)) f,
      for (final f in found)
        if (!order.contains(f)) f,
    ];
  }

  // --- Menú de inicio (specs/menu.md) ---------------------------------------------------

  /// La partida en curso: la del motor, si arrancó; si no, la guardada.
  SavedProgress? get progress {
    final e = _engine;
    if (e != null) {
      final st = e.state;
      return SavedProgress(
        chapter: e.chapter,
        sceneId: st.sceneId,
        gender: st.gender,
        seen: st.seen,
        ended: st.ended,
        name: st.name,
      );
    }
    final d = _debugStart;
    if (d != null) {
      final st = d.$2;
      return SavedProgress(
        chapter: d.$1,
        sceneId: st.sceneId,
        gender: st.gender,
        seen: st.seen,
        ended: st.ended,
        name: st.name,
      );
    }
    return SavedProgress.fromJson(_saved, chapters, story.id);
  }

  /// **Hay partida** (menu.md §3.2): ya se pasó "Configura tu teléfono".
  bool get hasGame => progress?.exists ?? false;

  /// Se terminó el capítulo final de la historia (menu.md §3.6).
  bool get finished => progress?.finishedIn(story) ?? false;

  /// El nombre del jugador, si ya lo dio (para el aviso de fuera del teléfono).
  String? get playerName => progress?.name;

  /// Género del jugador para los textos y las imágenes; sin partida, neutro.
  Gender get gender => _engine?.gender ?? progress?.gender ?? Gender.n;

  /// Capítulo alcanzado: el de la partida, o el Prólogo sin partida.
  Chapter? get currentChapter => hasGame ? progress!.chapter : null;

  /// Portada del menú (menu.md §3.4) como `carpeta/IMG-NNN`.
  String? get menuCover => finished ? story.cover : coverFor(story, chapters, currentChapter?.number);

  /// Palabras del menú (menu.md §3.7): las aprendidas en la partida; terminada, todas; sin partida,
  /// ninguna.
  List<GlossaryEntry> get menuWords {
    if (!hasGame) return const [];
    if (finished) return glossary.learned(1 << 30, const {});
    final p = progress!;
    return glossary.learned(p.chapter.number, {...p.seen, p.sceneId});
  }

  /// Apps de verdad (menu.md §3.8): solo las de capítulos ya alcanzados.
  List<RealApp> get menuRealApps {
    final all = realApps?.apps ?? const <RealApp>[];
    if (finished) return all;
    final reached = currentChapter?.number ?? 0;
    return [
      for (final a in all)
        if (a.chapter <= reached) a,
    ];
  }

  /// La línea de "¿Cómo quieres que te hablemos?" del guion (escena `setup`).
  Line? get genderLine => chapters
      .expand((ch) => ch.scenes)
      .where((s) => s.kind == 'setup')
      .expand((s) => s.lines)
      .where((l) => l.input == 'gender')
      .firstOrNull;

  /// Cambia el género desde Ajustes del menú: en el motor, si arrancó; si no, en la partida guardada.
  void setGender(Gender g) {
    final e = _engine;
    if (e != null) {
      e.setGender(g);
    } else if (_saved != null) {
      _saved = {..._saved!, 'gender': g.name};
      store.write(_saveName, _saved!);
    } else if (_debugStart != null) {
      _debugStart!.$2.gender = g;
    }
    notifyListeners();
  }

  /// Continuar: arranca el motor en la partida guardada (o lo deja como estaba) y abre el teléfono.
  void resume() {
    if (_engine == null) {
      var chapter = chapters.first;
      GameState? state;
      final d = _debugStart;
      if (d != null) {
        (chapter, state) = d;
        _debugStart = null;
        _snapshot(state);
      } else if (_saved case final saved?) {
        for (final ch in chapters) {
          final st = GameState.fromJson(saved, ch);
          if (st != null) {
            chapter = ch;
            state = st;
            break;
          }
        }
      }
      _attach(_newEngine(chapter, state, _records));
      engine.start();
    }
    inPhone = true;
    notifyListeners();
  }

  /// Nueva partida (menu.md §3.5): borra la partida y las respuestas de esta historia y abre el
  /// teléfono en "Configura tu teléfono".
  void newGame() {
    _clearGame();
    _attach(_newEngine(chapters.first, null, _records));
    engine.newGame();
    _snapshot(engine.state);
    inPhone = true;
    notifyListeners();
  }

  /// Reiniciar el capítulo (desde Ajustes del menú): vuelve al principio del capítulo en curso con
  /// lo que había al empezarlo (wallets, teléfono, apps, nombre y género) y borra las respuestas de
  /// sus diagnósticos. Lo de los capítulos anteriores se queda. Las citas ya leídas se conservan.
  ///
  /// Partidas de antes de la instantánea: se rehace el principio del capítulo como el salto de
  /// depuración ([debugStateAt], lo que dejan los capítulos anteriores según los guiones), con el
  /// nombre y el género de la partida; la wallet de Naranjita, si la hay, sale con 12 palabras nuevas.
  Future<bool> restartChapter() async {
    final p = progress;
    if (p == null || !p.exists) return false;
    final ch = p.chapter;
    final keepName = p.name, keepGender = p.gender, read = {...?_engine?.state.quotesRead};
    final snap = await store.read(_startName);
    var st = snap == null || storyOfSave(snap) != story.id ? null : GameState.fromJson(snap, ch);
    if (st != null) {
      // La instantánea es del principio del capítulo: la escena, la primera.
      st.sceneId = ch.scenes.first.id;
      st.ended = false;
    } else {
      st = debugStateAt(chapters, ch, ch.scenes.first.id, gender: keepGender ?? Gender.n);
      if (st == null) return false;
      st.name = keepName;
      st.gender = keepGender;
      _snapshot(st);
    }
    st.quotesRead.addAll(read);
    final records = _engine?.quizRecords ?? _records;
    for (final q in ch.quizzes.values) {
      records.sets.remove(q.id);
    }
    _records = records;
    store.write(_answersName, records.toJson());
    _stopEngine();
    _saved = null;
    _debugStart = null;
    _attach(_newEngine(ch, st, records));
    engine.start();
    store.write(_saveName, {...engine.state.toJson(), 'story': story.id});
    inPhone = true;
    notifyListeners();
    return true;
  }

  /// Borrar la partida (menu.md §3.9): solo la de esta historia; el aviso se queda.
  void deleteGame() {
    _clearGame();
    inPhone = false;
    notifyListeners();
  }

  /// Vuelve al menú. La partida ya está guardada (se guarda en cada paso).
  void openMenu() {
    inPhone = false;
    notifyListeners();
  }

  /// Elige la historia del menú (menu.md §3.6). Hoy solo hay una: se recuerda igualmente.
  void chooseStory(String id) {
    store.write(chosenStoryName, {'id': id});
    notifyListeners();
  }

  void _clearGame() {
    _stopEngine();
    _saved = null;
    _debugStart = null;
    _records = QuizRecords();
    store.delete(_saveName);
    store.delete(_answersName);
    store.delete(_startName);
  }

  void _stopEngine() {
    if (_engine == null) return;
    _loadingTimer?.cancel();
    _loadingTimer = null;
    _installTimer?.cancel();
    _installTimer = null;
    _crackTimer?.cancel();
    _crackTimer = null;
    _engine!.onChange = null;
    hud.dispose();
    _engine = null;
  }

  StoryEngine _newEngine(Chapter chapter, GameState? state, QuizRecords records) => StoryEngine(
    chapter: chapter,
    pastStore: [
      for (final ch in chapters)
        if (ch.number < chapter.number) ...ch.phone.store,
    ],
    state: state,
    quizRecords: records,
    characterNames: characters,
    // La partida lleva el id de su historia (fase 0 de la librería). Una sin él es de Despierta.
    onSave: (st) => store.write(_saveName, {...st.toJson(), 'story': story.id}),
    onQuizSave: (q) => store.write(_answersName, q.toJson()),
    onWalletCreated: _deriveLater,
  );

  static GameController? _current;

  /// Deriva la dirección fuera del hilo de la interfaz (PBKDF2 tarda en un teléfono barato).
  static void _deriveLater(String mnemonic, String path) {
    compute(_derive, [mnemonic, path]).then((address) {
      _current?._engine?.setNaranjitaAddress(mnemonic, address, path: path);
    });
  }

  static String _derive(List<String> a) => deriveRegtestAddress(a[0], path: a[1]);

  void _attach(StoryEngine e) {
    _current = this;
    _engine = e;
    hud = HudController(e.chapter.salary, e.state.momentId);
    e.onChange = _onEngine;
  }

  int get chapterIndex => chapters.indexWhere((c) => c.id == engine.chapter.id);

  /// Capítulos jugados hasta el actual (incluido): la libreta y Ajustes los hojean.
  List<Chapter> get playedChapters => chapters.sublist(0, chapterIndex + 1);

  /// El diagnóstico que se dejó para luego (T-024): el primero de los capítulos jugados cuya
  /// escena `quiz` ya se propuso y que no se terminó. Se retoma desde Ajustes, desde "Mis notas"
  /// y desde la libreta (que se abre también en las viñetas).
  QuizSet? get pendingDiagnostic {
    final e = engine;
    final ch = playedChapters.where((ch) => ch.scenes.any((s) => s.kind == 'quiz')).firstOrNull;
    if (ch == null) return null;
    final scene = ch.scenes.firstWhere((s) => s.kind == 'quiz');
    final set = ch.quizzes[scene.quiz];
    if (set == null) return null;
    final proposed = ch != e.chapter || e.state.seen.contains(scene.id);
    return proposed && e.quizRecords.sets[set.id]?.complete != true ? set : null;
  }

  Chapter? get nextChapter {
    final i = chapterIndex;
    return i >= 0 && i + 1 < chapters.length ? chapters[i + 1] : null;
  }

  /// Al terminar un capítulo con otro detrás, el toque en la pantalla final pasa al siguiente.
  bool get canContinue => engine.phase == Phase.ended && nextChapter != null;

  /// Empieza el capítulo siguiente heredando lo que dice script.md §13.
  void continueToNext() {
    final next = nextChapter;
    if (!canContinue || next == null) return;
    final prev = engine;
    final state = GameState.continueFrom(prev.state, prev.chapter, next);
    _snapshot(state);
    final old = hud;
    _attach(_newEngine(next, state, prev.quizRecords));
    old.dispose();
    engine.start();
    notifyListeners();
  }

  /// Solo en depuración: partida nueva en [sceneId] del capítulo actual, con el estado de
  /// [debugStateAt].
  void debugGoTo(String sceneId) {
    final ch = engine.chapter;
    final st = debugStateAt(chapters, ch, sceneId, gender: engine.state.gender ?? Gender.n);
    if (st == null) return;
    final old = hud;
    _attach(_newEngine(ch, st, engine.quizRecords));
    old.dispose();
    engine.start();
    notifyListeners();
  }

  /// Guarda las respuestas de un diagnóstico hecho desde Ajustes.
  void saveQuiz(QuizRecord record, String setId) {
    engine.quizRecords.sets[setId] = record;
    store.write(_answersName, engine.quizRecords.toJson());
    notifyListeners();
  }

  void _onEngine() {
    for (final ev in engine.takeEvents()) {
      switch (ev) {
        case MomentEvent(:final momentId, :final melt):
          hud.show(momentId, melt: melt);
        case GlitchEvent(:final salto):
          glitch.fire(salto);
        case CrackEvent():
          crack.value++;
      }
    }
    _watchLoading();
    _watchInstall();
    _watchCrack();
    if (_cajita != null) _syncCajitaForAwait(_cajita!);
    notifyListeners();
  }

  Timer? _crackTimer;

  /// La caída dura [StoryEngine.crackTime]; después, la historia sigue.
  void _watchCrack() {
    if (!engine.crackPending) {
      _crackTimer?.cancel();
      _crackTimer = null;
      return;
    }
    _crackTimer ??= Timer(StoryEngine.crackTime, () {
      _crackTimer = null;
      engine.crackDone();
    });
  }

  Timer? _loadingTimer;
  Timer? _installTimer;

  /// La ruedita de TuZona se para sola a los 5 s (script.md §2.3).
  void _watchLoading() {
    if (!engine.loading) {
      _loadingTimer?.cancel();
      _loadingTimer = null;
      return;
    }
    _loadingTimer ??= Timer(engine.loadingDuration, () {
      _loadingTimer = null;
      engine.loadingDone();
    });
  }

  /// Descargar e instalar tarda unos 3 s (script.md §2.1). Respuesta de la interfaz, como la ruedita.
  void _watchInstall() {
    if (engine.installing == null) {
      _installTimer?.cancel();
      _installTimer = null;
      return;
    }
    _installTimer ??= Timer(StoryEngine.installTime, () {
      _installTimer = null;
      engine.installDone();
    });
  }

  @override
  void dispose() {
    _cajita?.dispose();
    _loadingTimer?.cancel();
    _installTimer?.cancel();
    if (_engine != null) hud.dispose();
    glitch.dispose();
    _crackTimer?.cancel();
    crack.dispose();
    hintShown.dispose();
    hintToggle.dispose();
    hintPulse.dispose();
    if (_current == this) _current = null;
    super.dispose();
  }
}

/// Lo que enseña el indicador. Con `melt`, recorre los momentos uno a uno como un contador.
/// Es solo visual: la historia no espera a que termine.
class HudController extends ChangeNotifier {
  HudController(this.salary, String? initial) : _shown = salary?.momentIndex[initial];

  static const step = Duration(milliseconds: 700);

  final SalaryBlock? salary;
  Moment? _shown;

  /// Momento anterior al que se ve, si se llegó con goteo: las tarjetas tachan su precio
  /// (script.md §8.2). Null tras un cambio sin animación (saltar, perder).
  Moment? previous;

  /// Sube cada vez que el dólar sube con goteo: el indicador muestra un instante la flecha
  /// (script.md §4). 0: aún no ha subido.
  int rateUps = 0;
  bool melting = false;
  final _queue = <Moment?>[];
  Timer? _timer;

  Moment? get shown => _shown;

  void show(String? momentId, {required bool melt}) {
    final m = salary?.momentIndex[momentId];
    if (!melt) {
      _timer?.cancel();
      _timer = null;
      _queue.clear();
      _shown = m;
      previous = null;
      melting = false;
      notifyListeners();
      return;
    }
    _queue.add(m);
    if (_timer == null) _next();
  }

  void _next() {
    if (_queue.isEmpty) {
      _timer = null;
      melting = false;
      notifyListeners();
      return;
    }
    final next = _queue.removeAt(0);
    previous = _shown;
    if (previous != null && next != null && next.rate > previous!.rate) rateUps++;
    _shown = next;
    melting = true;
    notifyListeners();
    _timer = Timer(step, _next);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class GlitchController extends ChangeNotifier {
  int serial = 0;
  int salto = 0;

  void fire(int s) {
    salto = s;
    serial++;
    notifyListeners();
  }
}

/// Una página de la libreta (o una sección de "Mis notas"): el capítulo y sus objetivos.
class NotebookSheet {
  const NotebookSheet(this.title, this.items);

  final String title;
  final List<({String text, bool done})> items;
}

extension NotebookPages on GameController {
  /// Páginas de la libreta: las de los capítulos anteriores (todo cumplido) y la del actual.
  List<NotebookSheet> get notebookPages {
    final e = engine;
    final g = e.gender.name;
    return [
      for (final p in e.state.notebook)
        NotebookSheet(UiStrings.chapterTitle(p.number, p.title), [
          for (final i in p.items) (text: e.fill(i[g] ?? i['n'] ?? ''), done: true),
        ]),
      NotebookSheet(UiStrings.chapterTitle(e.chapter.number, e.chapter.title), e.notebookPage),
      if (e.state.checklistItems.isNotEmpty)
        NotebookSheet(e.state.checklistTitle ?? 'Antes de irme', [
          for (final item in e.state.checklistItems)
            (text: item['text'] ?? '', done: e.state.checklistDone.contains(item['id'])),
        ]),
    ];
  }

  /// Fichas del diccionario "Palabras" ya aprendidas: las de capítulos anteriores y, en este, las
  /// de las escenas vistas y la actual.
  /// Título de cada capítulo por número, para la ficha de Palabras ("La aprendiste en", T-097).
  Map<int, String> get chapterTitles => {
    for (final ch in chapters) ch.number: UiStrings.chapterTitle(ch.number, ch.title),
  };

  List<GlossaryEntry> get learnedWords =>
      glossary.learned(engine.chapter.number, {...engine.state.seen, engine.state.sceneId});
}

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
import '../bitcoin_apps/naranjita/wallet/naranjita_wallet.dart';
import '../engine/story_engine.dart';
import 'comic_view.dart' show imageVariantsOf;
import 'ui_strings.dart';

const _contentRoot = 'assets/content';
const _saveName = 'save';
const _answersName = 'answers';
const _noticeName = 'notice';

/// Capítulos que conoce la app si el manifiesto de assets no se puede leer (tests).
const knownChapterFolders = [
  '00-prologue',
  '01-melting-money',
  '02-everyones-ledger',
  '03-twelve-words',
  '04-the-lightning',
  '05-the-blackout',
  '06-the-plaza',
];

/// Une el motor con la interfaz: reparte los eventos de animación, guarda la partida y pasa de
/// un capítulo al siguiente (script.md §13).
class GameController extends ChangeNotifier {
  GameController(
    this.chapters,
    StoryEngine engine,
    this.store, {
    this.characters = const {},
    this.imageVariants = const {},
    this.glossary = Glossary.empty,
  }) {
    _attach(engine);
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

  late StoryEngine engine;
  late HudController hud;
  final glitch = GlitchController();

  /// Cada caída del teléfono (`effect: crack`): la interfaz la anima.
  final crack = ValueNotifier<int>(0);

  /// El globo de ayuda está a la vista (script.md §6.1). Lo publica la capa de pistas.
  final hintShown = ValueNotifier<bool>(false);

  /// Ya se aceptó el aviso de fuera del teléfono ("Entendido").
  bool noticeSeen = true;

  void acceptNotice() {
    noticeSeen = true;
    store.write(_noticeName, {'seen': true});
    notifyListeners();
  }

  static bool get _underTest => !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  /// El "?" de la barra de navegación: cada toque abre o cierra el globo de la pista.
  final hintToggle = ValueNotifier<int>(0);

  /// El "?" late: lleva un rato sin avanzar y hay pista.
  final hintPulse = ValueNotifier<bool>(false);

  /// Solo en depuración: `--dart-define=START=<capítulo>/<escena>` empieza en esa escena y
  /// `--dart-define=GENDER=m|f|n` elige el género (por defecto, n).
  static const debugStart = String.fromEnvironment('START');
  static const debugGender = String.fromEnvironment('GENDER', defaultValue: 'n');

  /// Carga los capítulos desde los assets y retoma la partida guardada, si la hay.
  static Future<GameController> load({
    AssetBundle? bundle,
    SaveStore? store,
    List<String>? folders,
    String start = kDebugMode ? debugStart : '',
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
    for (final f in folders ?? chapterFolders(assets)) {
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
        ),
      );
    }
    final savedJson = await s.read(_saveName);
    var chapter = chapters.first;
    GameState? saved;
    if (savedJson != null) {
      for (final ch in chapters) {
        final st = GameState.fromJson(savedJson, ch);
        if (st != null) {
          chapter = ch;
          saved = st;
          break;
        }
      }
    }
    // Depuración: partida nueva en `<capítulo>/<escena>` (se ignora en release).
    if (kDebugMode && start.contains('/')) {
      final (folder, scene) = (start.substring(0, start.indexOf('/')), start.substring(start.indexOf('/') + 1));
      final ch = chapters.where((c) => c.folder == folder || c.id == folder).firstOrNull;
      final g = Gender.values.where((v) => v.name == gender).firstOrNull ?? Gender.n;
      final st = ch == null ? null : debugStateAt(chapters, ch, scene, gender: g);
      if (st != null) {
        chapter = ch!;
        saved = st;
      } else {
        debugPrint(
          'START=$start: no existe esa escena (formato <capítulo>/<escena>, p. ej. 01-melting-money/s4-imprenta)',
        );
      }
    }
    // El aviso de fuera del teléfono, la primera vez (en los tests, solo si se pide).
    final askNotice = notice ?? !_underTest;
    final noticeSeen = !askNotice || (await s.read(_noticeName)) != null;
    final answers = await s.read(_answersName);
    final records = answers == null ? QuizRecords() : QuizRecords.fromJson(answers);
    final c = GameController(
      chapters,
      _newEngine(chapter, saved, records, characters, s, chapters),
      s,
      characters: characters,
      imageVariants: imageVariantsOf(assets ?? const {}),
      glossary: glossary,
    )..noticeSeen = noticeSeen;
    c.engine.start();
    return c;
  }

  static Future<Set<String>?> _assetList(AssetBundle b) async {
    try {
      return (await AssetManifest.loadFromAssetBundle(b)).listAssets().toSet();
    } catch (_) {
      return null;
    }
  }

  /// Carpetas de `content/chapters/` que empaqueta la app, en orden. Sin manifiesto, la lista conocida.
  static List<String> chapterFolders(Set<String>? assets) {
    final re = RegExp(r'^assets/content/chapters/([^/]+)/script\.yaml$');
    final out = [
      for (final a in assets ?? const <String>{})
        if (re.firstMatch(a) case final m?) m[1]!,
    ]..sort();
    return out.isEmpty ? knownChapterFolders : out;
  }

  static StoryEngine _newEngine(
    Chapter chapter,
    GameState? state,
    QuizRecords records,
    Map<String, String> characters,
    SaveStore s,
    List<Chapter> chapters,
  ) => StoryEngine(
    chapter: chapter,
    pastStore: [
      for (final ch in chapters)
        if (ch.number < chapter.number) ...ch.phone.store,
    ],
    state: state,
    quizRecords: records,
    characterNames: characters,
    onSave: (st) => s.write(_saveName, st.toJson()),
    onQuizSave: (q) => s.write(_answersName, q.toJson()),
    onWalletCreated: _deriveLater,
  );

  static GameController? _current;

  /// Deriva la dirección fuera del hilo de la interfaz (PBKDF2 tarda en un teléfono barato).
  static void _deriveLater(String mnemonic, String path) {
    compute(_derive, [mnemonic, path]).then((address) {
      _current?.engine.setNaranjitaAddress(mnemonic, address, path: path);
    });
  }

  static String _derive(List<String> a) => deriveRegtestAddress(a[0], path: a[1]);

  void _attach(StoryEngine e) {
    _current = this;
    engine = e;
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
    final old = hud;
    _attach(_newEngine(next, state, prev.quizRecords, characters, store, chapters));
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
    _attach(_newEngine(ch, st, engine.quizRecords, characters, store, chapters));
    old.dispose();
    engine.start();
    notifyListeners();
  }

  /// Solo en depuración: borra la partida y vuelve al primer capítulo.
  void newGame() {
    final first = chapters.first;
    final old = hud;
    _attach(_newEngine(first, null, engine.quizRecords, characters, store, chapters));
    old.dispose();
    engine.newGame();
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
    _loadingTimer?.cancel();
    _installTimer?.cancel();
    hud.dispose();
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
    ];
  }

  /// Fichas del diccionario "Palabras" ya aprendidas: las de capítulos anteriores y, en este, las
  /// de las escenas vistas y la actual.
  List<GlossaryEntry> get learnedWords =>
      glossary.learned(engine.chapter.number, {...engine.state.seen, engine.state.sceneId});
}

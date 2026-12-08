import 'comic_view.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../engine/game_state.dart';
import '../engine/loader.dart';
import '../engine/model.dart';
import '../engine/storage/save_store.dart';
import '../engine/story_engine.dart';

const _contentRoot = 'assets/content';
const _saveName = 'save';
const _answersName = 'answers';

/// Une el motor con la interfaz: reparte los eventos de animación y guarda la partida.
class GameController extends ChangeNotifier {
  GameController(this.engine, this.store) {
    hud = HudController(engine.chapter.salary, engine.state.momentId);
    engine.onChange = _onEngine;
  }

  final StoryEngine engine;
  final SaveStore store;
  late final HudController hud;
  final glitch = GlitchController();

  /// El globo de ayuda está a la vista (script.md §6.1). Lo publica la capa de pistas.
  final hintShown = ValueNotifier<bool>(false);

  /// Carga el Prólogo desde los assets y retoma la partida guardada, si la hay.
  static Future<GameController> load({AssetBundle? bundle, SaveStore? store}) async {
    final b = bundle ?? rootBundle;
    final s = store ?? await SaveStore.platform();
    final characters = parseCharacters(await b.loadString('$_contentRoot/canon/characters.yaml'));
    const dir = '$_contentRoot/chapters/00-prologue';
    SceneImage.chapterFolder = '00-prologue'; // las imágenes viven en assets/images/<capítulo>/
    final chapter = parseChapter(
      await b.loadString('$dir/script.yaml'),
      questionsYaml: await b.loadString('$dir/questions.yaml'),
      speakers: characters.keys.toSet(),
    );
    final savedJson = await s.read(_saveName);
    final saved = savedJson == null ? null : GameState.fromJson(savedJson, chapter);
    final answers = await s.read(_answersName);
    final engine = StoryEngine(
      chapter: chapter,
      state: saved,
      quizRecords: answers == null ? null : QuizRecords.fromJson(answers),
      characterNames: characters,
      onSave: (st) => s.write(_saveName, st.toJson()),
      onQuizSave: (q) => s.write(_answersName, q.toJson()),
    );
    final c = GameController(engine, s);
    engine.start();
    return c;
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
      }
    }
    _watchLoading();
    notifyListeners();
  }

  Timer? _loadingTimer;

  /// La ruedita de TuZona se para sola a los 5 s (script.md §2.3): única cosa que avanza por tiempo.
  void _watchLoading() {
    if (!engine.loading) {
      _loadingTimer?.cancel();
      _loadingTimer = null;
      return;
    }
    _loadingTimer ??= Timer(StoryEngine.loadingTime, () {
      _loadingTimer = null;
      engine.loadingDone();
    });
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    hud.dispose();
    glitch.dispose();
    hintShown.dispose();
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

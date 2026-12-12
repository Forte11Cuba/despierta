import '../bitcoin_apps/maranon/maranon_state.dart';
import '../bitcoin_apps/mostron/mostron_state.dart';
import 'tuzona_state.dart';
import '../bitcoin_apps/naranjita/naranjita_chain.dart';
import '../bitcoin_apps/naranjita/naranjita_state.dart';
import 'cajita_state.dart';
import 'model.dart';
import 'phone_state.dart';

/// Lo que se guarda de la partida. Se guarda al entrar en cada escena, así que al volver
/// a abrir la app se retoma al principio de la misma escena, con el mismo salto.
class GameState {
  GameState({
    required this.chapterId,
    required this.sceneId,
    required this.vars,
    Map<String, String>? strVars,
    this.momentId,
    this.name,
    this.gender,
    Set<String>? seen,
    this.ended = false,
    this.endLine,
    this.clock = '6:40',
    this.battery = 23,
    this.objectiveLine,
    PhoneState? phone,
    NaranjitaState? naranjita,
    SimChain? chain,
    Map<String, int>? inherited,
    Map<String, String>? inheritedStr,
    this.storeOpen = false,
    List<String>? objectiveLog,
    List<NotebookPage>? notebook,
    this.barter,
    this.minigameScene,
    this.minigameLog,
    this.phoneLook,
    this.maranon,
    this.offline = false,
    this.mostron,
    this.tuzona,
    Set<String>? quotesRead,
    this.pinPending = false,
    this.mempoolState = 'calm',
    this.cajitaServer = 'up',
    this.cajita,
    this.hudHidden = false,
    this.faroSilent = false,
    this.checklistTitle,
    List<Map<String, String>>? checklistItems,
    Set<String>? checklistDone,
  }) : strVars = strVars ?? {},
       seen = seen ?? <String>{},
       quotesRead = quotesRead ?? <String>{},
       checklistItems = checklistItems ?? [],
       checklistDone = checklistDone ?? <String>{},
       phone = phone ?? PhoneState(),
       inherited = inherited ?? {},
       inheritedStr = inheritedStr ?? {},
       objectiveLog = objectiveLog ?? [],
       notebook = notebook ?? [],
       chain = chain ?? SimChain() {
    this.naranjita = naranjita;
  }

  String chapterId;
  String sceneId;
  Map<String, int> vars;
  Map<String, String> strVars;

  /// Momento actual del indicador (`salary:`). Null: aún no hay momento.
  String? momentId;
  String? name;
  Gender? gender;

  /// Escenas ya vistas en cualquier intento: muestran el botón Saltar.
  Set<String> seen;

  /// Con PIN puesto (script.md §2.14), al empezar el capítulo la pantalla de bloqueo lo pide una vez.
  bool pinPending;

  /// Citas de los guiños que el jugador ya abrió (script.md §8.5). Se hereda de capítulo en capítulo.
  Set<String> quotesRead;

  // Capítulo 9 ("Faro"): HUD apagado (`hud: none`), silencio de Faro (`silent: true`) y lista
  // "Antes de irme" en Mis notas (`checklist_done`).
  bool hudHidden;
  bool faroSilent;
  String? checklistTitle;
  final List<Map<String, String>> checklistItems;
  final Set<String> checklistDone;
  bool ended;

  /// Última línea mostrada antes de `end` (`escena/línea`): al retomar, el final se queda en esa
  /// pantalla del guion con su texto (el motor no pone pantalla de cierre propia).
  String? endLine;

  /// Hora y batería de la barra de estado (script.md §2.4). No corren solas.
  String clock;
  int battery;

  /// Línea (`escena/línea`) cuyo `objective` está a la vista (script.md §10). Se guarda la
  /// referencia, no el texto, para que siga el género si se cambia en Ajustes. Null: sin panel.
  String? objectiveLine;

  /// Apps instaladas y conversaciones.
  PhoneState phone;

  /// Apklisto ya ofrece las apps de `phone.store` del capítulo: la historia llegó a la primera
  /// línea que espera abrir Apklisto o instalar algo. Antes, la búsqueda no las muestra.
  bool storeOpen;

  /// La libreta: objetivos de este capítulo en orden de aparición (`escena/línea`). Todos están
  /// cumplidos menos el último, si sigue a la vista ([objectiveLine]).
  List<String> objectiveLog;

  /// Páginas de la libreta de los capítulos anteriores, ya cerradas.
  List<NotebookPage> notebook;

  /// Trueque en el teléfono a mitad (`view: chat`, script.md §12.3.1): jaba, vecinos, contador,
  /// pistas. Null si no hay uno en curso.
  Map<String, Object?>? barter;

  /// Minijuego a mitad: su escena y las acciones del jugador, que se repiten al volver.
  String? minigameScene;
  List<String>? minigameLog;

  /// Aspecto del teléfono de la historia (`new_phone.look`: `old`). Null: el de siempre.
  String? phoneLook;

  /// Marañón (script.md §2.8): mints, fichas y vales. Null hasta que se instala. Se hereda.
  MaranonState? maranon;

  /// La historia está sin datos (`network: offline`, script.md §2.7). No se hereda.
  bool offline;

  /// Mostrón (script.md §2.9): primera vez y operaciones. Null hasta que se instala. Se hereda.
  MostronState? mostron;

  /// TuZona que funciona (script.md §2.3.1): el Historial de este capítulo. No se hereda.
  TuzonaState? tuzona;

  /// Capítulo 8 (specs/08-the-fortress.md §15): estado de la mempool (`calm` | `full`) y del
  /// servidor de la cajita (`up` | `down`). No se heredan entre capítulos.
  String mempoolState;
  String cajitaServer;

  /// Capítulo 8: hardware wallet ("la cajita"). Null hasta el capítulo 8. Se hereda.
  CajitaState? cajita;

  /// Wallet de Naranjita (semilla, dirección, movimientos). Null hasta que se instala.
  NaranjitaState? get naranjita => _naranjita;
  NaranjitaState? _naranjita;

  /// Al poner una wallet, se engancha a la cadena de la partida. Si traía altura propia (partida
  /// guardada antes de la cadena global) o movimientos en bloques más altos, la cadena sube hasta
  /// ahí: nunca baja.
  set naranjita(NaranjitaState? w) {
    _naranjita = w;
    if (w == null || identical(w.chain, chain)) return;
    chain
      ..raiseTo(w.tip)
      ..raiseTo(w.highestBlock);
    w.chain = chain;
    w.syncChain();
  }

  /// La cadena simulada de la partida (Naranjita 1.1 en adelante): una sola para todas las
  /// semillas y teléfonos, y su altura solo crece (script.md §2.5).
  final SimChain chain;

  /// Valores de `inherit` que llegaron del capítulo anterior (script.md §13). Tras `lose`, esas
  /// variables vuelven a estos valores y no a los de `state`.
  Map<String, int> inherited;
  Map<String, String> inheritedStr;

  /// Variables al empezar el capítulo (y tras `lose`): `state` más lo heredado.
  static Map<String, int> startVars(Chapter ch, Map<String, int> inherited) => {
    ...ch.initialState,
    for (final v in ch.inherit)
      if (inherited.containsKey(v)) v: inherited[v]!,
  };

  static Map<String, String> startStrVars(Chapter ch, Map<String, String> inheritedStr) => {
    ...ch.initialStrState,
    for (final v in ch.inherit)
      if (inheritedStr.containsKey(v)) v: inheritedStr[v]!,
  };

  factory GameState.start(Chapter ch) => GameState(
    chapterId: ch.id,
    sceneId: ch.scenes.first.id,
    vars: Map.of(ch.initialState),
    strVars: Map.of(ch.initialStrState),
    clock: ch.initialClock,
    battery: ch.initialBattery,
    phone: PhoneState.initial(ch.phone),
  );

  /// Empieza [ch] a continuación de [prev] (script.md §13): nombre, género, teléfono, Naranjita y
  /// las variables de `inherit`. El objetivo, el indicador, la hora y la batería empiezan de cero.
  factory GameState.continueFrom(GameState prev, Chapter prevChapter, Chapter ch) {
    final prevInstalled = prev.phone.installed(prevChapter.phone);
    final inherited = {
      for (final v in ch.inherit)
        if (prev.vars.containsKey(v)) v: prev.vars[v]!,
    };
    final inheritedStr = {
      for (final v in ch.inherit)
        if (prev.strVars.containsKey(v)) v: prev.strVars[v]!,
    };
    return GameState(
      chapterId: ch.id,
      sceneId: ch.scenes.first.id,
      vars: startVars(ch, inherited),
      strVars: startStrVars(ch, inheritedStr),
      inherited: inherited,
      inheritedStr: inheritedStr,
      name: prev.name,
      gender: prev.gender,
      clock: ch.initialClock,
      battery: ch.initialBattery,
      phone: PhoneState.continued(prev.phone, prevInstalled, ch.phone),
      naranjita: prev.naranjita?.copy(),
      chain: prev.chain.copy(),
      notebook: [...prev.notebook, NotebookPage.close(prevChapter, prev.objectiveLog)],
      phoneLook: prev.phoneLook,
      maranon: prev.maranon?.copy(),
      mostron: prev.mostron?.copy(),
      cajita: prev.cajita?.copy(),
      quotesRead: Set.of(prev.quotesRead),
      pinPending: prev.phone.pinSet,
    );
  }

  GameState copy() => GameState(
    chapterId: chapterId,
    sceneId: sceneId,
    vars: Map.of(vars),
    strVars: Map.of(strVars),
    momentId: momentId,
    name: name,
    gender: gender,
    seen: Set.of(seen),
    ended: ended,
    endLine: endLine,
    clock: clock,
    battery: battery,
    objectiveLine: objectiveLine,
    phone: phone.copy(),
    naranjita: naranjita?.copy(),
    chain: chain.copy(),
    inherited: Map.of(inherited),
    inheritedStr: Map.of(inheritedStr),
    storeOpen: storeOpen,
    objectiveLog: List.of(objectiveLog),
    notebook: List.of(notebook),
    barter: barter == null ? null : Map.of(barter!),
    minigameScene: minigameScene,
    minigameLog: minigameLog == null ? null : List.of(minigameLog!),
    phoneLook: phoneLook,
    maranon: maranon?.copy(),
    offline: offline,
    mostron: mostron?.copy(),
    tuzona: tuzona?.copy(),
    quotesRead: Set.of(quotesRead),
    pinPending: pinPending,
    mempoolState: mempoolState,
    cajitaServer: cajitaServer,
    cajita: cajita?.copy(),
    hudHidden: hudHidden,
    faroSilent: faroSilent,
    checklistTitle: checklistTitle,
    checklistItems: [for (final i in checklistItems) Map.of(i)],
    checklistDone: Set.of(checklistDone),
  );

  Map<String, Object?> toJson() => {
    'v': 1,
    'chapter': chapterId,
    'scene': sceneId,
    'vars': vars,
    if (strVars.isNotEmpty) 'str_vars': strVars,
    'moment': momentId,
    'name': name,
    'gender': gender?.name,
    'seen': seen.toList()..sort(),
    'ended': ended,
    'end_line': endLine,
    'clock': clock,
    'battery': battery,
    'objective': objectiveLine,
    'phone': phone.toJson(),
    'naranjita': naranjita?.toJson(),
    'chain_tip': ?chain.tip,
    'inherited': inherited,
    if (inheritedStr.isNotEmpty) 'inherited_str': inheritedStr,
    'store_open': storeOpen,
    'objectives': objectiveLog,
    'notebook': [for (final p in notebook) p.toJson()],
    'barter': ?barter,
    'minigame_scene': ?minigameScene,
    'minigame_log': ?minigameLog,
    'look': ?phoneLook,
    'maranon': ?maranon?.toJson(),
    if (offline) 'offline': true,
    'mostron': ?mostron?.toJson(),
    'tuzona': ?tuzona?.toJson(),
    if (quotesRead.isNotEmpty) 'quotes_read': quotesRead.toList()..sort(),
    if (pinPending) 'pin_pending': true,
    if (mempoolState != 'calm') 'mempool': mempoolState,
    if (cajitaServer != 'up') 'cajita_server': cajitaServer,
    'cajita': ?cajita?.toJson(),
    if (hudHidden) 'hud_hidden': true,
    if (faroSilent) 'faro_silent': true,
    'checklist_title': ?checklistTitle,
    if (checklistItems.isNotEmpty) 'checklist_items': checklistItems,
    if (checklistDone.isNotEmpty) 'checklist_done': checklistDone.toList()..sort(),
  };

  /// Devuelve null si el guardado no es de este capítulo. Si la escena guardada ya no existe, se
  /// retoma con [_resumeScene].
  static GameState? fromJson(Map<String, Object?> j, Chapter ch) {
    try {
      if (j['chapter'] != ch.id) return null;
      final scene = _resumeScene(ch, j['scene'] as String);
      final inherited = {
        for (final e in ((j['inherited'] as Map?) ?? {}).entries) '${e.key}': (e.value as num).toInt(),
      };
      final inheritedStr = {
        for (final e in ((j['inherited_str'] as Map?) ?? {}).entries) '${e.key}': '${e.value}',
      };
      final vars = GameState.startVars(ch, inherited);
      (j['vars'] as Map).forEach((k, v) {
        if (vars.containsKey(k)) vars[k as String] = (v as num).toInt();
      });
      final strVars = GameState.startStrVars(ch, inheritedStr);
      ((j['str_vars'] as Map?) ?? {}).forEach((k, v) {
        if (strVars.containsKey(k)) strVars['$k'] = '$v';
      });
      final moment = j['moment'] as String?;
      final g = j['gender'] as String?;
      final p = j['phone'] as Map?;
      return GameState(
        chapterId: ch.id,
        sceneId: scene,
        vars: vars,
        strVars: strVars,
        momentId: ch.salary?.momentIndex.containsKey(moment) == true ? moment : null,
        name: j['name'] as String?,
        gender: g == null ? null : Gender.values.byName(g),
        seen: {...(j['seen'] as List? ?? const []).cast<String>()},
        ended: (j['ended'] as bool?) ?? false,
        endLine: j['end_line'] as String?,
        clock: (j['clock'] as String?) ?? ch.initialClock,
        battery: (j['battery'] as num?)?.toInt() ?? ch.initialBattery,
        objectiveLine: _lineExists(ch, j['objective'] as String?) ? j['objective'] as String? : null,
        phone: p == null ? PhoneState.initial(ch.phone) : PhoneState.fromJson(p),
        naranjita: j['naranjita'] == null ? null : NaranjitaState.fromJson(j['naranjita'] as Map),
        // Sin `chain_tip` (partidas anteriores): la de la wallet guardada, al engancharla.
        chain: SimChain((j['chain_tip'] as num?)?.toInt()),
        inherited: inherited,
        inheritedStr: inheritedStr,
        storeOpen: (j['store_open'] as bool?) ?? false,
        objectiveLog: [
          for (final r in (j['objectives'] as List? ?? const []).cast<String>())
            if (_lineExists(ch, r)) r,
        ],
        notebook: [for (final p in (j['notebook'] as List? ?? const [])) NotebookPage.fromJson(p as Map)],
        barter: (j['barter'] as Map?)?.cast<String, Object?>(),
        minigameScene: j['minigame_scene'] as String?,
        minigameLog: (j['minigame_log'] as List?)?.cast<String>(),
        phoneLook: j['look'] as String?,
        maranon: j['maranon'] == null ? null : MaranonState.fromJson(j['maranon'] as Map),
        offline: (j['offline'] as bool?) ?? false,
        mostron: j['mostron'] == null ? null : MostronState.fromJson(j['mostron'] as Map),
        tuzona: j['tuzona'] == null ? null : TuzonaState.fromJson(j['tuzona'] as Map),
        quotesRead: {...(j['quotes_read'] as List? ?? const []).cast<String>()},
        pinPending: j['pin_pending'] == true,
        mempoolState: j['mempool'] == 'full' ? 'full' : 'calm',
        cajitaServer: j['cajita_server'] == 'down' ? 'down' : 'up',
        cajita: j['cajita'] == null ? null : CajitaState.fromJson(j['cajita'] as Map),
        hudHidden: j['hud_hidden'] == true,
        faroSilent: j['faro_silent'] == true,
        checklistTitle: j['checklist_title'] as String?,
        checklistItems: [
          for (final item in (j['checklist_items'] as List? ?? const [])) (item as Map).cast<String, String>(),
        ],
        checklistDone: {...(j['checklist_done'] as List? ?? const []).cast<String>()},
      );
    } catch (_) {
      return null;
    }
  }
}

/// Escenas que cambiaron de id en un guion ya publicado: `capítulo → {id viejo: id nuevo}`.
/// Solo ids (el texto sigue en `content/`). El cap. 6 quitó a Faro: `s7-faro` pasó a ser `s7-noche`.
const renamedScenes = <String, Map<String, String>>{
  'la-plaza': {'s7-faro': 's7-noche'},
};

/// Escena en la que se retoma un guardado. Las partidas se guardan al entrar en una escena, así que
/// basta con que la escena exista; si cambió de id se va a la nueva, y si ya no existe, al principio
/// del capítulo (mejor que perder la partida y volver al Prólogo).
String _resumeScene(Chapter ch, String saved) {
  if (ch.sceneIndex.containsKey(saved)) return saved;
  final renamed = renamedScenes[ch.id]?[saved];
  if (renamed != null && ch.sceneIndex.containsKey(renamed)) return renamed;
  return ch.scenes.first.id;
}

bool _lineExists(Chapter ch, String? ref) {
  final p = ref?.split('/');
  if (p == null || p.length != 2) return false;
  return ch.sceneIndex[p[0]]?.lineIndex.containsKey(p[1]) ?? false;
}

/// Respuestas de las pruebas. Se guardan aparte de la partida: sin nombre, sin número
/// y sin identificador del dispositivo (spec del Prólogo §7.3). Nunca salen del teléfono.
class QuizRecords {
  QuizRecords([Map<String, QuizRecord>? sets]) : sets = sets ?? {};

  final Map<String, QuizRecord> sets;

  Map<String, Object?> toJson() => {
    'v': 1,
    'sets': {for (final e in sets.entries) e.key: e.value.toJson()},
  };

  static QuizRecords fromJson(Map<String, Object?> j) {
    try {
      final sets = (j['sets'] as Map).map(
        (k, v) => MapEntry(k as String, QuizRecord.fromJson((v as Map).cast<String, Object?>())),
      );
      return QuizRecords(sets);
    } catch (_) {
      return QuizRecords();
    }
  }
}

class QuizRecord {
  QuizRecord({required this.takenInChapter, Map<String, String>? answers, this.complete = false})
    : answers = answers ?? {};

  /// Capítulo en el que se hizo (si se deja para luego, la comparación lo tiene en cuenta).
  final int takenInChapter;
  final Map<String, String> answers;
  bool complete;

  Map<String, Object?> toJson() => {'chapter': takenInChapter, 'answers': answers, 'complete': complete};

  static QuizRecord fromJson(Map<String, Object?> j) => QuizRecord(
    takenInChapter: j['chapter'] as int,
    answers: (j['answers'] as Map).cast<String, String>(),
    complete: (j['complete'] as bool?) ?? false,
  );
}

/// Una página cerrada de la libreta: el título del capítulo y sus objetivos, todos cumplidos.
/// Guarda las tres variantes de cada texto para que siga el género si se cambia en Ajustes.
class NotebookPage {
  const NotebookPage(this.number, this.title, this.items);

  factory NotebookPage.close(Chapter ch, List<String> log) => NotebookPage(ch.number, ch.title, [
    for (final ref in log)
      if (objectiveText(ch, ref) case final t?) {for (final g in Gender.values) g.name: t.resolve(g)},
  ]);

  final int number;
  final String title;
  final List<Map<String, String>> items;

  Map<String, Object?> toJson() => {'n': number, 'title': title, 'items': items};

  static NotebookPage fromJson(Map j) => NotebookPage((j['n'] as num).toInt(), j['title'] as String, [
    for (final i in (j['items'] as List)) (i as Map).cast<String, String>(),
  ]);
}

/// Texto del `objective` de la línea `escena/línea`, si lo tiene.
GText? objectiveText(Chapter ch, String ref) {
  final p = ref.split('/');
  if (p.length != 2) return null;
  final sc = ch.sceneIndex[p[0]];
  final i = sc?.lineIndex[p[1]];
  return i == null ? null : sc!.lines[i].objective;
}

// "El sello" (script.md §12.15): el archivo que llegó por Bluetooth, el aviso de apps desconocidas,
// la ficha de Apklisto y la web de quien hizo la app en Balsa, comparar los sellos enteros, borrar el
// archivo y, al final, el teléfono de pruebas de quien guía. El juego nunca instala el archivo. Dart
// puro; la interfaz, en apk_check_view.dart.

import '../../engine/model.dart';

/// Un globo: de quien guía (`name` = `guide.id`) o una nube del jugador ([thought]).
class ApkSay {
  const ApkSay(this.name, this.text, {this.thought = false});

  final String name;
  final GText text;
  final bool thought;

  static ApkSay parse(Map m) => ApkSay('${m['name']}', gtextOf(m['text'])!, thought: m['thought'] == true);
}

class ApkOption {
  const ApkOption(this.text, {this.correct = false, this.reply, this.wrong = const [], this.set = const {}});

  final GText text;
  final bool correct;
  final ApkSay? reply;
  final List<ApkSay> wrong;
  final Map<String, int> set;
}

enum ApkStepKind {
  say,
  think,
  openFile,
  tryInstall,
  tap,
  ask,
  openSite,
  tapBar,
  openPage,
  compareSeals,
  deleteFile,
  testPhone,
  finish,
}

class ApkStep {
  const ApkStep(
    this.kind, {
    this.say,
    this.options = const [],
    this.field,
    this.url,
    this.settings = const [],
    this.settingsSet = const {},
    this.cancel = const [],
  });

  final ApkStepKind kind;
  final ApkSay? say;
  final List<ApkOption> options;

  /// `tap.field`: `publisher`, `origin` o `seal`.
  final String? field;

  /// `open_site`, `tap_bar` y `open_page`.
  final String? url;

  /// `try_install`: los globos de Ajustes y de Cancelar.
  final List<ApkSay> settings;
  final Map<String, int> settingsSet;
  final List<ApkSay> cancel;

  /// Nombre del paso en el guion (y en `hints`).
  String get key => switch (kind) {
    ApkStepKind.openFile => 'open_file',
    ApkStepKind.tryInstall => 'try_install',
    ApkStepKind.openSite => 'open_site',
    ApkStepKind.tapBar => 'tap_bar',
    ApkStepKind.openPage => 'open_page',
    ApkStepKind.compareSeals => 'compare_seals',
    ApkStepKind.deleteFile => 'delete_file',
    ApkStepKind.testPhone => 'test_phone',
    _ => kind.name,
  };

  static Map<String, int> _ints(Object? raw) => {
    for (final e in ((raw as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt(),
  };

  static List<ApkOption> _options(Object? raw) => [
    for (final o in (((raw as Map?)?['options'] as List?) ?? const []).cast<Map>())
      ApkOption(
        gtextOf(o['text'])!,
        correct: o['correct'] == true,
        reply: o['reply'] == null ? null : ApkSay.parse(o['reply'] as Map),
        wrong: [for (final w in ((o['wrong'] as List?) ?? const []).cast<Map>()) ApkSay.parse(w)],
        set: _ints(o['set']),
      ),
  ];

  static ApkStep parse(Map m) {
    final key = m.keys.first as String;
    final v = m[key];
    List<ApkSay> says(Object? l) => [for (final x in ((l as List?) ?? const []).cast<Map>()) ApkSay.parse(x)];
    return switch (key) {
      'say' => ApkStep(ApkStepKind.say, say: ApkSay.parse(v as Map)),
      'think' => ApkStep(ApkStepKind.think, say: ApkSay('tu', gtextOf(v)!, thought: true)),
      'open_file' => const ApkStep(ApkStepKind.openFile),
      'try_install' => ApkStep(
        ApkStepKind.tryInstall,
        settings: says((v as Map)['settings']),
        settingsSet: _ints(v['settings_set']),
        cancel: says(v['cancel']),
      ),
      'tap' => ApkStep(ApkStepKind.tap, field: '${(v as Map)['field']}'),
      'ask' => ApkStep(ApkStepKind.ask, options: _options(v)),
      'open_site' => ApkStep(ApkStepKind.openSite, url: '${(v as Map)['url']}'),
      'tap_bar' => ApkStep(ApkStepKind.tapBar, url: '${(v as Map)['url']}'),
      'open_page' => ApkStep(ApkStepKind.openPage, url: '${(v as Map)['url']}'),
      'compare_seals' => ApkStep(ApkStepKind.compareSeals, options: _options(v)),
      'delete_file' => const ApkStep(ApkStepKind.deleteFile),
      'test_phone' => const ApkStep(ApkStepKind.testPhone),
      'finish' => const ApkStep(ApkStepKind.finish),
      _ => throw FormatException('paso desconocido: $key'),
    };
  }
}

class ApkRequest {
  const ApkRequest(this.id, this.text, {this.odd = false});

  final String id;
  final GText text;
  final bool odd;
}

class ApkCheckSpec {
  const ApkCheckSpec({
    required this.guideId,
    required this.guideName,
    required this.guideSign,
    required this.fileName,
    required this.fileSize,
    required this.fileOrigin,
    required this.fileFrom,
    required this.filePublisher,
    required this.fileSeal,
    required this.officialPage,
    required this.storeApp,
    required this.testAppName,
    required this.requests,
    required this.need,
    required this.steps,
    this.normal,
    this.hints = const {},
  });

  final String guideId;
  final String guideName;
  final String guideSign;
  final String fileName;
  final String fileSize;

  /// `bluetooth` (lo único que hay en el capítulo 7).
  final String fileOrigin;
  final String fileFrom;

  /// Null: "(no consta)".
  final String? filePublisher;

  /// 8 letras de A a P (script.md §2.13).
  final String fileSeal;

  /// La página de `phone.web` con el sello oficial.
  final String officialPage;
  final String storeApp;
  final String testAppName;
  final List<ApkRequest> requests;
  final GText? normal;
  final int need;
  final List<ApkStep> steps;
  final Map<String, GText> hints;

  static ApkCheckSpec parse(Map m) {
    final guide = (m['guide'] as Map?) ?? const {};
    final file = (m['file'] as Map?) ?? const {};
    final test = (m['test_phone'] as Map?) ?? const {};
    return ApkCheckSpec(
      guideId: '${guide['id'] ?? ''}',
      guideName: '${guide['name'] ?? ''}',
      guideSign: '${guide['sign'] ?? guide['id'] ?? ''}',
      fileName: '${file['name'] ?? ''}',
      fileSize: '${file['size'] ?? ''}',
      fileOrigin: '${file['origin'] ?? 'bluetooth'}',
      fileFrom: '${file['from'] ?? ''}',
      filePublisher: file['publisher']?.toString(),
      fileSeal: '${file['seal'] ?? ''}',
      officialPage: '${(m['official'] as Map?)?['page'] ?? ''}',
      storeApp: '${m['store_app'] ?? ''}',
      testAppName: '${test['app_name'] ?? ''}',
      requests: [
        for (final r in ((test['requests'] as List?) ?? const []).cast<Map>())
          ApkRequest('${r['id']}', gtextOf(r['text'])!, odd: r['odd'] == true),
      ],
      normal: gtextOf(test['normal']),
      need: (m['need'] as num?)?.toInt() ?? 1,
      steps: [for (final s in ((m['steps'] as List?) ?? const []).cast<Map>()) ApkStep.parse(s)],
      hints: {for (final e in ((m['hints'] as Map?) ?? const {}).entries) '${e.key}': gtextOf(e.value)!},
    );
  }
}

/// Lo que se ve en el teléfono durante el minijuego.
enum ApkScreen { files, details, home, store, storeItem, browser }

/// La partida. Se rehace con [replay] a partir de las acciones guardadas.
class ApkCheckGame {
  ApkCheckGame(this.spec) {
    _settle();
  }

  final ApkCheckSpec spec;

  /// Acciones: `tap`, `file`, `install`, `warn:settings`, `warn:cancel`, `row:<campo>`, `o<i>`,
  /// `home`, `store`, `item`, `site`, `bar`, `link:<url>`, `compare`, `delete`, `confirm`,
  /// `req:<id>`, `finish`.
  final List<String> log = [];

  int index = 0;

  /// Globos por leer (el primero se ve); con [_reAsk], se vuelve a preguntar al vaciarse.
  final List<ApkSay> queue = [];
  bool _reAsk = false;

  ApkScreen screen = ApkScreen.files;

  /// El aviso de apps desconocidas, a la vista.
  bool warning = false;

  /// La hoja "¿Borrar …?", a la vista.
  bool confirmDelete = false;
  bool fileDeleted = false;

  /// Balsa: la página abierta y si la barra enseña la dirección entera.
  String? url;
  bool barOpen = false;

  /// Las dos filas de sellos, a la vista.
  bool comparing = false;

  /// El teléfono de pruebas, a la vista, y las peticiones marcadas.
  bool testPhone = false;
  final Set<String> markedRequests = {};
  final Map<String, int> vars = {};
  bool finished = false;

  ApkStep? get step => index < spec.steps.length ? spec.steps[index] : null;

  ApkStepKind? get waiting => queue.isEmpty ? step?.kind : null;

  /// El globo que se ve.
  ApkSay? get bubble {
    if (queue.isNotEmpty) return queue.first;
    final s = step;
    return s != null && (s.kind == ApkStepKind.say || s.kind == ApkStepKind.think) ? s.say : null;
  }

  bool get waitsTap => bubble != null;

  /// Opciones a la vista (`ask` y, con las filas a la vista, `compare_seals`).
  List<ApkOption>? get options {
    final s = step;
    if (queue.isNotEmpty || s == null) return null;
    if (s.kind == ApkStepKind.ask) return s.options;
    if (s.kind == ApkStepKind.compareSeals && comparing) return s.options;
    return null;
  }

  GText? get hint {
    final s = step;
    if (s == null || queue.isNotEmpty || s.kind == ApkStepKind.say || s.kind == ApkStepKind.think) return null;
    return spec.hints[s.key];
  }

  void tap() {
    if (queue.isNotEmpty) {
      log.add('tap');
      queue.removeAt(0);
      if (queue.isEmpty) {
        if (_reAsk) {
          _reAsk = false;
        } else {
          _next();
        }
      }
      return;
    }
    final s = step;
    if (s != null && (s.kind == ApkStepKind.say || s.kind == ApkStepKind.think)) {
      log.add('tap');
      _next();
    }
  }

  bool _is(ApkStepKind k) => waiting == k;

  /// Toque en el archivo recibido: Detalles del archivo.
  void openFile() {
    if (fileDeleted || screen != ApkScreen.files) return;
    log.add('file');
    screen = ApkScreen.details;
    if (_is(ApkStepKind.openFile)) _next();
  }

  /// **Instalar**: sale el aviso de apps desconocidas. Nunca instala.
  void install() {
    if (screen != ApkScreen.details || fileDeleted || warning || queue.isNotEmpty) return;
    log.add('install');
    warning = true;
  }

  /// **Ajustes** (no activa nada) o **Cancelar** en el aviso.
  void warningAnswer({required bool settings}) {
    if (!warning) return;
    log.add(settings ? 'warn:settings' : 'warn:cancel');
    warning = false;
    if (!_is(ApkStepKind.tryInstall)) return;
    final s = step!;
    if (settings) vars.addAll(s.settingsSet);
    final says = settings ? s.settings : s.cancel;
    if (says.isEmpty) {
      _next();
    } else {
      queue.addAll(says);
    }
  }

  /// Toque en una fila de Detalles (`publisher`, `origin`, `seal`).
  void tapRow(String field) {
    if (screen != ApkScreen.details || queue.isNotEmpty) return;
    log.add('row:$field');
    if (_is(ApkStepKind.tap) && step!.field == field) _next();
  }

  void choose(int i) {
    final opts = options;
    if (opts == null || i < 0 || i >= opts.length) return;
    log.add('o$i');
    final o = opts[i];
    if (o.correct) {
      comparing = false;
      if (o.reply != null) {
        queue.add(o.reply!);
      } else {
        _next();
      }
      return;
    }
    vars.addAll(o.set);
    queue.addAll(o.wrong);
    _reAsk = queue.isNotEmpty;
  }

  /// Ir a la pantalla de inicio (para abrir Apklisto) o volver a los archivos.
  void goHome() {
    if (queue.isNotEmpty) return;
    log.add('home');
    screen = ApkScreen.home;
    barOpen = false;
  }

  void goFiles() {
    if (queue.isNotEmpty) return;
    log.add('files');
    screen = fileDeleted ? ApkScreen.files : ApkScreen.details;
  }

  void openStore() {
    if (screen != ApkScreen.home) return;
    log.add('store');
    screen = ApkScreen.store;
  }

  void openStoreItem() {
    if (screen != ApkScreen.store) return;
    log.add('item');
    screen = ApkScreen.storeItem;
  }

  /// **Sitio web** de la ficha: Balsa en esa página.
  void openWebsite(String website) {
    if (screen != ApkScreen.storeItem) return;
    log.add('site');
    _browse(website);
    if (_is(ApkStepKind.openSite) && step!.url == website) _next();
  }

  /// Toque en la barra de Balsa: la dirección entera.
  void tapBar() {
    if (screen != ApkScreen.browser || queue.isNotEmpty) return;
    log.add('bar');
    barOpen = !barOpen;
    if (barOpen && _is(ApkStepKind.tapBar) && step!.url == url) _next();
  }

  /// Un enlace de una página declarada.
  void followLink(String to) {
    if (screen != ApkScreen.browser || queue.isNotEmpty) return;
    log.add('link:$to');
    _browse(to);
    if (_is(ApkStepKind.openPage) && step!.url == to) _next();
  }

  void _browse(String to) {
    screen = ApkScreen.browser;
    url = to;
    barOpen = false;
    comparing = false;
  }

  /// **Comparar**, junto al sello oficial.
  void compare() {
    if (screen != ApkScreen.browser || url != spec.officialPage || !_is(ApkStepKind.compareSeals)) return;
    log.add('compare');
    comparing = true;
  }

  /// **Borrar** en Detalles: la confirmación.
  void delete() {
    if (fileDeleted || screen != ApkScreen.details || queue.isNotEmpty) return;
    log.add('delete');
    confirmDelete = true;
  }

  void confirmDeleteAnswer(bool yes) {
    if (!confirmDelete) return;
    log.add(yes ? 'confirm' : 'keep');
    confirmDelete = false;
    if (!yes) return;
    fileDeleted = true;
    screen = ApkScreen.files;
    if (_is(ApkStepKind.deleteFile)) _next();
  }

  /// Toque en una petición del teléfono de pruebas: se marca si es rara; si no, `normal`.
  void tapRequest(String id) {
    if (!testPhone || queue.isNotEmpty) return;
    final r = spec.requests.where((x) => x.id == id).firstOrNull;
    if (r == null) return;
    log.add('req:$id');
    if (!r.odd) {
      final n = spec.normal;
      if (n != null) {
        queue.add(ApkSay(spec.guideId, n));
        _reAsk = true;
      }
      return;
    }
    markedRequests.add(id);
    if (markedRequests.length >= spec.need) {
      testPhone = false;
      _next();
    }
  }

  void finish() {
    if (!_is(ApkStepKind.finish)) return;
    log.add('finish');
    finished = true;
  }

  void _next() {
    index++;
    _settle();
  }

  /// Lo que la pantalla tiene que enseñar al llegar a cada paso.
  void _settle() {
    final s = step;
    if (s?.kind == ApkStepKind.testPhone) testPhone = true;
    if (s?.kind == ApkStepKind.deleteFile && !fileDeleted) {
      screen = ApkScreen.details;
      comparing = false;
    }
  }

  static ApkCheckGame replay(ApkCheckSpec spec, List<String> actions, {String? website}) {
    final g = ApkCheckGame(spec);
    for (final a in actions) {
      if (a.startsWith('row:')) {
        g.tapRow(a.substring(4));
      } else if (a.startsWith('link:')) {
        g.followLink(a.substring(5));
      } else if (a.startsWith('req:')) {
        g.tapRequest(a.substring(4));
      } else if (a.startsWith('o')) {
        g.choose(int.tryParse(a.substring(1)) ?? -1);
      } else {
        switch (a) {
          case 'tap':
            g.tap();
          case 'file':
            g.openFile();
          case 'install':
            g.install();
          case 'warn:settings':
            g.warningAnswer(settings: true);
          case 'warn:cancel':
            g.warningAnswer(settings: false);
          case 'home':
            g.goHome();
          case 'files':
            g.goFiles();
          case 'store':
            g.openStore();
          case 'item':
            g.openStoreItem();
          case 'site':
            if (website != null) g.openWebsite(website);
          case 'bar':
            g.tapBar();
          case 'compare':
            g.compare();
          case 'delete':
            g.delete();
          case 'confirm':
            g.confirmDeleteAnswer(true);
          case 'keep':
            g.confirmDeleteAnswer(false);
          case 'finish':
            g.finish();
        }
      }
    }
    return g;
  }
}

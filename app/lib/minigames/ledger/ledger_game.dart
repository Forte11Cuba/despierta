// El libro de todos (script.md §12.5, specs/02-everyones-ledger.md §5): datos del guion y avance
// por pasos. Las cuentas las lleva el motor (quien paga − importe, quien cobra + importe) y si un
// pago se puede anotar lo decide el motor mirando las cuentas; las cifras escritas del guion
// (`valid`, `balances`) las comprueba `tools/lint-content`. No se pierde nunca: una respuesta
// equivocada enseña su texto y se vuelve a elegir. Dart puro; la interfaz está en ledger_view.dart.

import '../../engine/model.dart';

class LedgerPerson {
  const LedgerPerson(this.id, {this.name, this.player = false});

  final String id;

  /// Sin `name`, el jugador: `labels.you`.
  final GText? name;
  final bool player;
}

/// Lo que dice un vecino en su globo (`say`, `wrong`).
class LedgerSay {
  const LedgerSay(this.name, this.text);

  /// Id de `people`.
  final String name;
  final GText text;

  static LedgerSay parse(Map m) => LedgerSay('${m['name']}', gtextOf(m['text'])!);
}

class LedgerPayment {
  const LedgerPayment({
    this.id,
    required this.from,
    required this.to,
    required this.amount,
    required this.text,
    required this.line,
    this.valid,
    this.balances = const {},
    this.wrong,
    this.option,
  });

  /// Solo en un doble gasto.
  final String? id;
  final String from;
  final String to;
  final int amount;

  /// El anuncio, en el globo de [from].
  final GText text;

  /// Lo que se escribe en los cuadernos.
  final GText line;

  /// Escrito en el guion (lo comprueba el lint); el motor decide con las cuentas.
  final bool? valid;
  final Map<String, int> balances;
  final LedgerSay? wrong;

  /// Botón del doble gasto.
  final GText? option;

  static LedgerPayment parse(Map m) => LedgerPayment(
    id: m['id']?.toString(),
    from: '${m['from']}',
    to: '${m['to']}',
    amount: (m['amount'] as num).toInt(),
    text: gtextOf(m['text'])!,
    line: gtextOf(m['line'])!,
    valid: m['valid'] as bool?,
    balances: {for (final e in ((m['balances'] as Map?) ?? {}).entries) '${e.key}': (e.value as num).toInt()},
    wrong: m['wrong'] == null ? null : LedgerSay.parse(m['wrong'] as Map),
    option: gtextOf(m['option']),
  );
}

enum LedgerStepKind { say, payment, doubleSpend, finish }

class LedgerStep {
  const LedgerStep(
    this.kind, {
    this.say,
    this.payment,
    this.question,
    this.payments = const [],
    this.both,
    this.bothWrong,
    this.split = const {},
  });

  final LedgerStepKind kind;
  final LedgerSay? say;
  final LedgerPayment? payment;

  // Doble gasto.
  final GText? question;
  final List<LedgerPayment> payments;
  final GText? both;
  final GText? bothWrong;

  /// Cuaderno de abajo → id del pago que anotó.
  final Map<String, String> split;

  static LedgerStep parse(Map m) {
    final key = m.keys.single as String;
    final v = m[key];
    switch (key) {
      case 'say':
        return LedgerStep(LedgerStepKind.say, say: LedgerSay.parse(v as Map));
      case 'payment':
        return LedgerStep(LedgerStepKind.payment, payment: LedgerPayment.parse(v as Map));
      case 'double_spend':
        final d = v as Map;
        return LedgerStep(
          LedgerStepKind.doubleSpend,
          question: gtextOf(d['question']),
          payments: [for (final p in (d['payments'] as List).cast<Map>()) LedgerPayment.parse(p)],
          both: gtextOf(d['both']),
          bothWrong: gtextOf(d['both_wrong']),
          split: {for (final e in ((d['split'] as Map?) ?? {}).entries) '${e.key}': '${e.value}'},
        );
      case 'finish':
        return const LedgerStep(LedgerStepKind.finish);
    }
    throw FormatException('paso desconocido: $key');
  }
}

class LedgerSpec {
  const LedgerSpec({
    required this.labels,
    required this.people,
    required this.start,
    required this.hints,
    required this.steps,
  });

  /// `accounts`, `payments`, `you`, `points`, `record`, `reject`, `finish`.
  final Map<String, GText> labels;
  final List<LedgerPerson> people;
  final Map<String, int> start;

  /// `payment` (por niveles), `double_spend`, `finish`. Cada una, una lista de niveles.
  final Map<String, List<GText>> hints;
  final List<LedgerStep> steps;

  LedgerPerson get player => people.firstWhere((p) => p.player);
  List<LedgerPerson> get others => [
    for (final p in people)
      if (!p.player) p,
  ];
  LedgerPerson person(String id) => people.firstWhere((p) => p.id == id);

  static LedgerSpec parse(Map m) => LedgerSpec(
    labels: {for (final e in ((m['labels'] as Map?) ?? {}).entries) '${e.key}': gtextOf(e.value)!},
    people: [
      for (final p in (m['people'] as List).cast<Map>())
        LedgerPerson('${p['id']}', name: gtextOf(p['name']), player: p['player'] == true),
    ],
    start: {for (final e in (m['start'] as Map).entries) '${e.key}': (e.value as num).toInt()},
    hints: {
      for (final e in ((m['hints'] as Map?) ?? {}).entries)
        '${e.key}': e.value is List ? [for (final h in e.value as List) gtextOf(h)!] : [gtextOf(e.value)!],
    },
    steps: [for (final s in (m['steps'] as List).cast<Map>()) LedgerStep.parse(s)],
  );
}

/// Una línea escrita en un cuaderno.
class LedgerEntry {
  const LedgerEntry(this.line, {this.paymentId});

  final GText line;

  /// En el doble gasto, el pago que es (para ver qué cuadernos coinciden).
  final String? paymentId;
}

/// Lo que se enseña tras elegir mal: el globo de un vecino o, sin [name], un recuadro.
class LedgerFeedback {
  const LedgerFeedback(this.text, {this.name});

  final GText text;
  final String? name;
}

class LedgerGame {
  /// Acciones del jugador, en orden: con ellas se retoma el minijuego a mitad (se guardan con la
  /// partida y se repiten al volver).
  final List<String> log = [];

  /// Repite [actions] sobre una partida nueva.
  void replay(List<String> actions) {
    for (final a in actions) {
      final parts = a.split(':');
      switch (parts[0]) {
        case 'tap':
          tap();
        case 'record':
          record();
        case 'reject':
          reject();
        case 'choose':
          choose(int.parse(parts[1]));
        case 'finish':
          finish();
      }
    }
  }

  LedgerGame(this.spec) : accounts = Map.of(spec.start), notebooks = {for (final p in spec.others) p.id: []};

  final LedgerSpec spec;

  /// Puntos de cada uno en tu cuaderno.
  final Map<String, int> accounts;

  /// Líneas de tu cuaderno ("Pagos de esta noche"), en orden.
  final List<LedgerEntry> lines = [];

  /// Líneas de los cuadernos de abajo.
  final Map<String, List<LedgerEntry>> notebooks;

  int step = 0;
  bool finished = false;

  /// Respuesta equivocada a la vista (se vuelve a elegir).
  LedgerFeedback? feedback;

  /// Tras el doble gasto, los cuadernos de abajo ya se repartieron y se espera un toque.
  bool splitShown = false;

  /// El pago del doble gasto que anotó el jugador.
  String? chosen;

  LedgerStep? get current => step < spec.steps.length ? spec.steps[step] : null;

  /// ¿Le alcanza a quien paga? Lo decide el motor con las cuentas de tu cuaderno.
  bool affords(LedgerPayment p) => (accounts[p.from] ?? 0) >= p.amount;

  /// Total de puntos de todas las cuentas (no cambia con los pagos).
  int get total => accounts.values.fold(0, (a, b) => a + b);

  bool get waitsTap => !finished && (splitShown || current?.kind == LedgerStepKind.say);

  /// El paso espera un botón (con su pista).
  bool get waitsButton => !finished && !splitShown && current != null && current!.kind != LedgerStepKind.say;

  /// Clave de `hints` del paso en curso.
  String? get hintKey => !waitsButton
      ? null
      : switch (current!.kind) {
          LedgerStepKind.payment => 'payment',
          LedgerStepKind.doubleSpend => 'double_spend',
          LedgerStepKind.finish => 'finish',
          LedgerStepKind.say => null,
        };

  /// ¿Coincide el cuaderno de [person] con el tuyo en el doble gasto? Null si aún no hay reparto.
  bool? matches(String person) {
    if (chosen == null) return null;
    final last = notebooks[person]?.lastOrNull?.paymentId;
    return last == null ? null : last == chosen;
  }

  void tap() {
    log.add('tap');
    if (!waitsTap) return;
    splitShown = false;
    _next();
  }

  void _next() {
    feedback = null;
    step++;
  }

  void _write(LedgerPayment p, {bool everyone = true}) {
    accounts[p.from] = accounts[p.from]! - p.amount;
    accounts[p.to] = accounts[p.to]! + p.amount;
    lines.add(LedgerEntry(p.line, paymentId: p.id));
    if (everyone) {
      for (final n in notebooks.values) {
        n.add(LedgerEntry(p.line, paymentId: p.id));
      }
    }
  }

  /// **Anotar**.
  void record() {
    log.add('record');
    final p = current?.payment;
    if (!waitsButton || p == null) return;
    if (affords(p)) {
      _write(p);
      _next();
    } else {
      feedback = _wrong(p);
    }
  }

  /// **No le alcanza**.
  void reject() {
    log.add('reject');
    final p = current?.payment;
    if (!waitsButton || p == null) return;
    if (!affords(p)) {
      _next();
    } else {
      feedback = _wrong(p);
    }
  }

  LedgerFeedback? _wrong(LedgerPayment p) =>
      p.wrong == null ? null : LedgerFeedback(p.wrong!.text, name: p.wrong!.name);

  /// Doble gasto: 0 y 1, los pagos; 2, **Anotar los dos** (nunca se acepta: a quien paga no le
  /// alcanza para los dos).
  void choose(int option) {
    log.add('choose:$option');
    final s = current;
    if (!waitsButton || s?.kind != LedgerStepKind.doubleSpend) return;
    if (s == null) return;
    if (option < 0 || option >= s.payments.length) {
      final a = s.payments.first, b = s.payments.last;
      final both = (accounts[a.from] ?? 0) >= a.amount + b.amount;
      if (!both && s.bothWrong != null) feedback = LedgerFeedback(s.bothWrong!);
      return;
    }
    final p = s.payments[option];
    if (!affords(p)) return;
    feedback = null;
    chosen = p.id;
    _write(p, everyone: false);
    for (final e in s.split.entries) {
      final pay = s.payments.where((x) => x.id == e.value).firstOrNull;
      if (pay != null) notebooks[e.key]?.add(LedgerEntry(pay.line, paymentId: pay.id));
    }
    splitShown = true;
  }

  /// **Terminar**.
  void finish() {
    log.add('finish');
    if (!waitsButton || current?.kind != LedgerStepKind.finish) return;
    finished = true;
  }
}

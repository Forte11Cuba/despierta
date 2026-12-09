// Minar con dados (script.md §12.6, specs/02-everyones-ledger.md §6): datos del guion y avance por
// pasos. Los dados del ganador van escritos; el motor rellena las tiradas perdedoras con dados que
// suman más que `target`. Comprobar (dados, pagos y premio del minero), el sello de cada página y
// el premio que se parte a la mitad los calcula el motor; que las cifras escritas cuadren con
// ellos lo comprueba `tools/lint-content`. No se pierde nunca: el botón equivocado enseña su texto
// y se vuelve a elegir. Dart puro; la interfaz está en dice_view.dart.

import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../engine/model.dart';

class DicePerson {
  const DicePerson(this.id, {this.name, this.player = false});

  final String id;
  final GText? name;
  final bool player;
}

class DiceSay {
  const DiceSay(this.name, this.text);

  final String? name;
  final GText text;
}

/// Un pago de una página.
class DiceLine {
  const DiceLine(this.from, this.to, this.amount, [this.text]);

  final String from;
  final String to;
  final int amount;
  final GText? text;

  bool same(DiceLine o) => o.from == from && o.to == to && o.amount == amount;

  static DiceLine parse(Map m) =>
      DiceLine('${m['from']}', '${m['to']}', (m['amount'] as num).toInt(), gtextOf(m['text']));
}

class DiceRule {
  const DiceRule({
    required this.text,
    required this.target,
    required this.reward,
    required this.halvingEvery,
    required this.firstPage,
  });

  final List<GText> text;

  /// Gana quien saque esto o menos con dos dados.
  final int target;

  /// Premio de las primeras páginas.
  final int reward;
  final int halvingEvery;

  /// Primera página que se juega; las anteriores ya están escritas.
  final int firstPage;

  /// Premio de la página [page]: la mitad cada [halvingEvery] páginas, **sin redondear** (50, 25,
  /// 12,5, 6,25…; decidido el 9 dic 2026: los puntos se parten, como los sats). Entero si lo es.
  num rewardFor(int page) {
    var r = reward.toDouble();
    for (var i = 0; i < (page - 1) ~/ halvingEvery; i++) {
      r /= 2;
    }
    return r == r.roundToDouble() ? r.toInt() : r;
  }

  /// El tope al que se acerca el total sin llegar nunca: [halvingEvery] × [reward] × 2 (400).
  num get limit => halvingEvery * reward * 2;

  /// Suma de los premios de las páginas 1 a [page].
  num totalUpTo(int page) {
    num sum = 0;
    for (var p = 1; p <= page; p++) {
      sum += rewardFor(p);
    }
    return sum;
  }

  static DiceRule parse(Map m) => DiceRule(
    text: [for (final t in (m['text'] as List)) gtextOf(t)!],
    target: (m['target'] as num).toInt(),
    reward: (m['reward'] as num).toInt(),
    halvingEvery: (m['halving_every'] as num).toInt(),
    firstPage: (m['first_page'] as num).toInt(),
  );
}

class DiceRound {
  const DiceRound({
    required this.rolls,
    required this.winner,
    required this.dice,
    required this.number,
    required this.lines,
    required this.reward,
    this.valid,
    this.auto = false,
    this.strike,
    this.reason,
    this.wrong,
  });

  final int rolls;
  final String winner;
  final (int, int) dice;
  final int number;
  final List<DiceLine> lines;
  final num reward;

  /// Escrito (lo comprueba el lint). El motor decide con [DiceGame.check].
  final bool? valid;
  final bool auto;
  final DiceLine? strike;
  final GText? reason;
  final GText? wrong;
}

class DiceTamper {
  const DiceTamper(this.page, this.remove, this.broken);

  final int page;
  final DiceLine remove;

  /// Opcional: la página siguiente, que se marca en rojo. Null si no hay.
  final int? broken;
}

class DiceScheduleRow {
  const DiceScheduleRow(this.from, this.to, this.reward);

  final int from;

  /// Null en el último tramo ("Desde la página 25").
  final int? to;
  final num reward;
}

class DiceOption {
  const DiceOption(this.text, {this.correct = false});

  final GText text;
  final bool correct;
}

enum DiceStepKind { say, round, tamper, predict, schedule, verdict, finish }

class DiceStep {
  const DiceStep(
    this.kind, {
    this.say,
    this.round,
    this.tamper,
    this.options = const [],
    this.rows = const [],
    this.limit,
    this.right,
    this.wrong,
  });

  final DiceStepKind kind;

  /// `say` y la pregunta de `predict` (con su `name`, si lo tiene).
  final DiceSay? say;
  final DiceRound? round;
  final DiceTamper? tamper;
  final List<DiceOption> options;
  final List<DiceScheduleRow> rows;

  /// `schedule.limit`: el tope de la barra (400).
  final num? limit;
  final GText? right;
  final GText? wrong;

  static DiceStep parse(Map m) {
    final key = m.keys.single as String;
    final v = m[key];
    switch (key) {
      case 'say':
        final s = v as Map;
        return DiceStep(DiceStepKind.say, say: DiceSay(s['name']?.toString(), gtextOf(s['text'])!));
      case 'round':
        final r = v as Map;
        final page = r['page'] as Map;
        final dice = r['dice'] as List;
        return DiceStep(
          DiceStepKind.round,
          round: DiceRound(
            rolls: (r['rolls'] as num).toInt(),
            winner: '${r['winner']}',
            dice: ((dice[0] as num).toInt(), (dice[1] as num).toInt()),
            number: (page['number'] as num).toInt(),
            lines: [for (final l in ((page['lines'] as List?) ?? const []).cast<Map>()) DiceLine.parse(l)],
            reward: page['reward'] as num,
            valid: r['valid'] as bool?,
            auto: r['auto'] == true,
            strike: r['strike'] == null ? null : DiceLine.parse(r['strike'] as Map),
            reason: gtextOf(r['reason']),
            wrong: gtextOf(r['wrong']),
          ),
        );
      case 'tamper':
        final t = v as Map;
        return DiceStep(
          DiceStepKind.tamper,
          tamper: DiceTamper(
            (t['page'] as num).toInt(),
            DiceLine.parse(t['remove'] as Map),
            (t['broken'] as num?)?.toInt(),
          ),
        );
      case 'predict':
        final p = v as Map;
        return DiceStep(
          DiceStepKind.predict,
          say: DiceSay(p['name']?.toString(), gtextOf(p['text'])!),
          options: [
            for (final o in (p['options'] as List).cast<Map>())
              DiceOption(gtextOf(o['text'])!, correct: o['correct'] == true),
          ],
        );
      case 'schedule':
        final s = v as Map;
        return DiceStep(
          DiceStepKind.schedule,
          rows: [
            for (final r in (s['rows'] as List).cast<Map>())
              DiceScheduleRow((r['from'] as num).toInt(), (r['to'] as num?)?.toInt(), r['reward'] as num),
          ],
          limit: s['limit'] as num?,
        );
      case 'verdict':
        final d = v as Map;
        return DiceStep(DiceStepKind.verdict, right: gtextOf(d['right']), wrong: gtextOf(d['wrong']));
      case 'finish':
        return const DiceStep(DiceStepKind.finish);
    }
    throw FormatException('paso desconocido: $key');
  }
}

class DiceSpec {
  const DiceSpec({
    required this.labels,
    required this.rule,
    required this.miners,
    required this.checkers,
    required this.start,
    required this.hints,
    required this.steps,
  });

  final Map<String, GText> labels;
  final DiceRule rule;
  final List<DicePerson> miners;
  final List<DicePerson> checkers;
  final Map<String, num> start;
  final Map<String, GText> hints;
  final List<DiceStep> steps;

  DicePerson get player => miners.firstWhere((p) => p.player);
  DicePerson? person(String id) => [...miners, ...checkers].where((p) => p.id == id).firstOrNull;

  static DiceSpec parse(Map m) {
    List<DicePerson> people(Object? raw) => [
      for (final p in ((raw as List?) ?? const []).cast<Map>())
        DicePerson('${p['id']}', name: gtextOf(p['name']), player: p['player'] == true),
    ];
    return DiceSpec(
      labels: {for (final e in ((m['labels'] as Map?) ?? {}).entries) '${e.key}': gtextOf(e.value)!},
      rule: DiceRule.parse(m['rule'] as Map),
      miners: people(m['miners']),
      checkers: people(m['checkers']),
      start: {for (final e in (m['start'] as Map).entries) '${e.key}': e.value as num},
      hints: {for (final e in ((m['hints'] as Map?) ?? {}).entries) '${e.key}': gtextOf(e.value)!},
      steps: [for (final s in (m['steps'] as List).cast<Map>()) DiceStep.parse(s)],
    );
  }
}

/// Sello de una página: cuatro símbolos, cada uno con forma (0–3) y color (0–3). No es texto.
typedef Seal = List<int>;

/// Sello derivado del contenido de la página y del sello de la anterior. Cambia si cambia
/// cualquier línea, el premio, el ganador o la página de abajo.
Seal pageSeal(int number, List<DiceLine> lines, num reward, String? winner, Seal prev) {
  final content = [
    'p$number',
    for (final l in lines) '${l.from}>${l.to}:${l.amount}',
    'r$reward',
    'w${winner ?? ''}',
    's${prev.join(',')}',
  ].join('|');
  final h = sha256.convert(utf8.encode(content)).bytes;
  return [for (var i = 0; i < 4; i++) h[i] % 16];
}

/// Una página de la cadena.
class DicePage {
  DicePage({
    required this.number,
    required this.lines,
    required this.reward,
    required this.winner,
    required this.prevSeal,
  }) : seal = pageSeal(number, lines, reward, winner, prevSeal);

  final int number;
  final List<DiceLine> lines;
  final num reward;

  /// Null en las páginas de otras noches.
  final String? winner;

  /// El sello de la anterior, tal como estaba al escribir esta.
  final Seal prevSeal;
  final Seal seal;
}

/// Resultado de **Comprobar**.
class DiceCheck {
  const DiceCheck({required this.dice, required this.payments, required this.reward});

  final bool dice;
  final bool payments;
  final bool reward;

  bool get valid => dice && payments && reward;
}

enum RoundPhase { rolling, open, checked }

class DiceGame {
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
        case 'roll':
          roll();
        case 'doCheck':
          doCheck();
        case 'explain':
          explain();
        case 'copy':
          copy();
        case 'reject':
          reject();
        case 'tamper':
          tamper();
        case 'choose':
          choose(int.parse(parts[1]));
        case 'schedule':
          schedule();
        case 'finish':
          finish();
      }
    }
  }

  DiceGame(this.spec) : accounts = Map.of(spec.start) {
    Seal prev = const [0, 0, 0, 0];
    for (var n = 1; n < spec.rule.firstPage; n++) {
      final p = DicePage(number: n, lines: const [], reward: spec.rule.rewardFor(n), winner: null, prevSeal: prev);
      chain.add(p);
      prev = p.seal;
    }
    _arrive();
  }

  final DiceSpec spec;
  final Map<String, num> accounts;

  /// Páginas copiadas, la más antigua primero (las de otras noches incluidas).
  final List<DicePage> chain = [];

  /// La última página rechazada, apartada en gris.
  DicePage? rejected;

  /// Pagos tachados en los cuadernos (el otro lado del doble gasto).
  final List<DiceLine> struck = [];

  int step = 0;
  bool finished = false;

  // --- Ronda en curso ---
  RoundPhase phase = RoundPhase.rolling;
  int rollsDone = 0;

  /// Dados a la vista de cada minero (la última tirada). Vacío antes de tirar.
  Map<String, (int, int)> dice = {};

  /// La página del ganador, abierta en grande.
  DicePage? open;
  DiceCheck? check;

  /// Texto a la vista: `wrong`, `reason` o una respuesta. Sin nombre: recuadro.
  GText? feedback;

  // --- El sello (tamper) ---
  /// Página cambiada mientras se leen los comentarios: su sello nuevo. Null: nada cambiado.
  DiceTamper? tampered;
  Seal? tamperedSeal;

  // --- Predicción y halving ---
  int? predicted;
  bool scheduleShown = false;

  DiceStep? get current => step < spec.steps.length ? spec.steps[step] : null;
  DiceRound? get round => current?.round;

  /// Total de puntos de las cuentas: 150 → 200 → 225.
  num get total => accounts.values.fold<num>(0, (a, b) => a + b);

  /// El botón que espera el paso: `roll`, `check`, `decide` (copiar o rechazar), `tamper`,
  /// `predict`, `schedule` o `finish`. Null si avanza con un toque.
  String? get waiting {
    final s = current;
    if (finished || s == null) return null;
    switch (s.kind) {
      case DiceStepKind.round:
        if (phase == RoundPhase.rolling) return 'roll';
        if (s.round!.auto) return null;
        return phase == RoundPhase.open ? 'check' : 'decide';
      case DiceStepKind.tamper:
        return 'tamper';
      case DiceStepKind.predict:
        return 'predict';
      case DiceStepKind.schedule:
        return 'schedule';
      case DiceStepKind.finish:
        return 'finish';
      case DiceStepKind.say || DiceStepKind.verdict:
        return null;
    }
  }

  bool get waitsTap => !finished && current != null && waiting == null;

  /// La página tal como la ve todo el mundo en la cadena, con el sello que corresponde (el
  /// cambiado, durante el `tamper`).
  Seal sealOf(DicePage p) => tampered?.page == p.number && tamperedSeal != null ? tamperedSeal! : p.seal;

  /// La página guardaba un sello que ya no coincide con el de la anterior (se marca en rojo).
  bool broken(DicePage p) {
    final i = chain.indexOf(p);
    if (i <= 0) return false;
    final below = sealOf(chain[i - 1]);
    for (var k = 0; k < 4; k++) {
      if (below[k] != p.prevSeal[k]) return true;
    }
    return false;
  }

  /// La línea quitada en el `tamper` (se ve borrada en la página).
  bool removed(DicePage p, DiceLine l) => tampered?.page == p.number && tampered!.remove.same(l);

  /// Comprueba una página con las cuentas de ahora: dados, pagos (en orden) y premio.
  DiceCheck checkPage(DiceRound r) {
    final acc = Map.of(accounts);
    var pays = true;
    for (final l in r.lines) {
      if ((acc[l.from] ?? 0) < l.amount) pays = false;
      acc[l.from] = (acc[l.from] ?? 0) - l.amount;
      acc[l.to] = (acc[l.to] ?? 0) + l.amount;
    }
    return DiceCheck(
      dice: r.dice.$1 + r.dice.$2 <= spec.rule.target,
      payments: pays,
      reward: r.reward == spec.rule.rewardFor(r.number),
    );
  }

  /// Dados perdedores, siempre los mismos para la misma tirada: suman más que `target`.
  (int, int) fillerDice(int round, int roll, int miner) {
    final losing = [
      for (var a = 1; a <= 6; a++)
        for (var b = 1; b <= 6; b++)
          if (a + b > spec.rule.target) (a, b),
    ];
    final seed = (round * 7919 + roll * 104729 + miner * 1299709) & 0x7fffffff;
    final mixed = (seed ^ (seed >> 7)) * 2654435761 & 0x7fffffff;
    return losing[mixed % losing.length];
  }

  void _arrive() {
    final s = current;
    // El tamper dura mientras se leen los comentarios: la página vuelve a como estaba.
    if (s != null && s.kind != DiceStepKind.say) {
      tampered = null;
      tamperedSeal = null;
    }
    if (s?.kind == DiceStepKind.round) {
      phase = RoundPhase.rolling;
      rollsDone = 0;
      dice = {};
      open = null;
      check = null;
    }
  }

  void _next() {
    feedback = null;
    step++;
    _arrive();
  }

  void tap() {
    log.add('tap');
    if (!waitsTap) return;
    final r = round;
    if (r != null && r.auto && phase != RoundPhase.rolling) {
      _copy(r);
    }
    _next();
  }

  /// **Tirar**: los dados de todos a la vez. En la última tirada gana `winner` con sus dados.
  void roll() {
    log.add('roll');
    final r = round;
    if (waiting != 'roll' || r == null) return;
    rollsDone++;
    final last = rollsDone >= r.rolls;
    dice = {
      for (var i = 0; i < spec.miners.length; i++)
        spec.miners[i].id: last && spec.miners[i].id == r.winner ? r.dice : fillerDice(step, rollsDone, i),
    };
    if (last) {
      open = DicePage(number: r.number, lines: r.lines, reward: r.reward, winner: r.winner, prevSeal: chain.last.seal);
      phase = RoundPhase.open;
      // Si gana el jugador, los demás la comprueban y la copian sin botones.
      if (r.auto) {
        check = checkPage(r);
        phase = RoundPhase.checked;
      }
    }
  }

  /// **Comprobar**.
  void doCheck() {
    log.add('doCheck');
    final r = round;
    if (waiting != 'check' || r == null) return;
    check = checkPage(r);
    phase = RoundPhase.checked;
  }

  /// Toque en un ✗ de la lista: su `reason`.
  void explain() {
    log.add('explain');
    final r = round;
    if (r == null || check == null || check!.valid || r.reason == null) return;
    feedback = r.reason;
  }

  void _copy(DiceRound r) {
    for (final l in r.lines) {
      accounts[l.from] = accounts[l.from]! - l.amount;
      accounts[l.to] = accounts[l.to]! + l.amount;
    }
    accounts[r.winner] = accounts[r.winner]! + r.reward;
    chain.add(open!);
    rejected = null;
    if (r.strike != null) struck.add(r.strike!);
    open = null;
  }

  /// **Copiar la página**.
  void copy() {
    log.add('copy');
    final r = round;
    if (waiting != 'decide' || r == null) return;
    if (check!.valid) {
      _copy(r);
      _next();
    } else {
      feedback = r.wrong;
    }
  }

  /// **Rechazar**.
  void reject() {
    log.add('reject');
    final r = round;
    if (waiting != 'decide' || r == null) return;
    if (!check!.valid) {
      rejected = open;
      open = null;
      _next();
    } else {
      feedback = r.wrong;
    }
  }

  /// **A ver qué pasa**: la línea se borra de la página vieja y su sello cambia.
  void tamper() {
    log.add('tamper');
    final t = current?.tamper;
    if (waiting != 'tamper' || t == null) return;
    final page = chain.where((p) => p.number == t.page).firstOrNull;
    if (page == null) return;
    tampered = t;
    tamperedSeal = pageSeal(
      page.number,
      [
        for (final l in page.lines)
          if (!t.remove.same(l)) l,
      ],
      page.reward,
      page.winner,
      page.prevSeal,
    );
    _next();
    // Los comentarios se leen con la página cambiada: no se restaura al llegar a un `say`.
  }

  void choose(int option) {
    log.add('choose:$option');
    final s = current;
    if (waiting != 'predict' || option < 0 || option >= s!.options.length) return;
    predicted = option;
    _next();
  }

  bool get predictedRight {
    final p = predicted;
    if (p == null) return false;
    final s = spec.steps.firstWhere((s) => s.kind == DiceStepKind.predict);
    return s.options[p].correct;
  }

  /// **Pasar páginas**: la tabla del premio y la barra del total, que se para en [DiceRule.total].
  void schedule() {
    log.add('schedule');
    if (waiting != 'schedule') return;
    scheduleShown = true;
    _next();
  }

  /// El tope de la barra: el del guion (`schedule.limit`, el lint comprueba que es el de la regla).
  num? get scheduleLimit => spec.steps.where((s) => s.kind == DiceStepKind.schedule).firstOrNull?.limit;

  /// La tabla que se enseña: la del guion (el lint comprueba que es la de la regla).
  List<DiceScheduleRow> get scheduleRows =>
      spec.steps.where((s) => s.kind == DiceStepKind.schedule).firstOrNull?.rows ?? const [];

  void finish() {
    log.add('finish');
    if (waiting != 'finish') return;
    finished = true;
  }

  /// Texto del `verdict` en curso.
  GText? get verdictText {
    final s = current;
    if (s?.kind != DiceStepKind.verdict) return null;
    return predictedRight ? s!.right : s!.wrong;
  }
}

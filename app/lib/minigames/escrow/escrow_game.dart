// "La lata con candado" (script.md §12.12, specs/06-the-plaza.md §5): la garantía de Mostrón con una
// lata, un candado y una llave sobre la mesa del portal de Mayra. Quien vende mete sus frijoles en la
// lata antes de cobrar; los billetes van directos a su mano; al liberar, la lata se abre hacia quien
// compra; si se cancela, vuelven. No se pierde nunca. Dart puro; la interfaz, en escrow_view.dart.

import '../../engine/model.dart';

/// Un globo de la mesa: `tu` (el jugador) o un id de `seats`; [thought]: nube del jugador.
class EscrowSay {
  const EscrowSay(this.name, this.text, {this.thought = false});

  final String name;
  final GText text;
  final bool thought;

  static EscrowSay parse(Map m) => EscrowSay('${m['name']}', gtextOf(m['text'])!, thought: m['thought'] == true);
}

class EscrowOption {
  const EscrowOption(this.text, {this.correct = false, this.play, this.reply, this.wrong = const []});

  final GText text;
  final bool correct;

  /// `money_crosses` o `goods_cross` (solo en `choose`).
  final String? play;
  final EscrowSay? reply;
  final List<EscrowSay> wrong;
}

enum EscrowStepKind { say, think, choose, ask, lock, payFiat, release, reset, cancel, finish }

class EscrowStep {
  const EscrowStep(
    this.kind, {
    this.condition,
    this.say,
    this.options = const [],
    this.hint,
    this.seat,
    this.goods = 0,
    this.lockReset = false,
  });

  final EscrowStepKind kind;
  final Condition? condition;
  final EscrowSay? say;
  final List<EscrowOption> options;

  /// Pista de ese paso (`ask.hint`, `choose.hint`): manda sobre `hints`.
  final GText? hint;

  /// `pay_fiat.from` y `release.to`.
  final String? seat;

  /// `reset.goods` y `reset.lock`.
  final int goods;
  final bool lockReset;

  static EscrowStep parse(Map m) {
    final cond = m['if'] == null ? null : Condition.tryParse('${m['if']}');
    final key = m.keys.firstWhere((k) => k != 'if') as String;
    final v = m[key];
    List<EscrowOption> opts(Object? l) => [
      for (final o in ((l as List?) ?? const []).cast<Map>())
        EscrowOption(
          gtextOf(o['text'])!,
          correct: o['correct'] == true,
          play: o['play']?.toString(),
          reply: o['reply'] == null ? null : EscrowSay.parse(o['reply'] as Map),
          wrong: [for (final w in ((o['wrong'] as List?) ?? const []).cast<Map>()) EscrowSay.parse(w)],
        ),
    ];
    return switch (key) {
      'say' => EscrowStep(EscrowStepKind.say, condition: cond, say: EscrowSay.parse(v as Map)),
      'think' => EscrowStep(EscrowStepKind.think, condition: cond, say: EscrowSay('tu', gtextOf(v)!, thought: true)),
      'choose' => EscrowStep(
        EscrowStepKind.choose,
        condition: cond,
        options: opts((v as Map)['options']),
        hint: gtextOf(v['hint']),
      ),
      'ask' => EscrowStep(
        EscrowStepKind.ask,
        condition: cond,
        options: opts((v as Map)['options']),
        hint: gtextOf(v['hint']),
      ),
      'lock' => EscrowStep(EscrowStepKind.lock, condition: cond),
      'pay_fiat' => EscrowStep(EscrowStepKind.payFiat, condition: cond, seat: '${(v as Map)['from']}'),
      'release' => EscrowStep(EscrowStepKind.release, condition: cond, seat: '${(v as Map)['to']}'),
      'reset' => EscrowStep(
        EscrowStepKind.reset,
        condition: cond,
        goods: ((v as Map)['goods'] as num?)?.toInt() ?? 0,
        lockReset: v['lock'] == true,
      ),
      'cancel' => EscrowStep(EscrowStepKind.cancel, condition: cond),
      'finish' => EscrowStep(EscrowStepKind.finish, condition: cond),
      _ => throw FormatException('paso desconocido: $key'),
    };
  }
}

class EscrowSeat {
  const EscrowSeat(this.id, this.name, this.sign, this.side);

  final String id;
  final GText name;
  final String sign;

  /// `there` (al otro lado de la raya) o `key` (quien tiene la llave).
  final String side;
}

class EscrowSpec {
  const EscrowSpec({
    required this.labels,
    required this.seats,
    required this.goodsItem,
    required this.goodsCount,
    required this.moneyItem,
    required this.moneySeat,
    required this.steps,
    this.background,
    this.kit = const {},
    this.hints = const {},
  });

  /// `here`, `there`, `lock`, `release`.
  final Map<String, GText> labels;
  final List<EscrowSeat> seats;
  final String goodsItem;
  final int goodsCount;
  final String moneyItem;
  final String moneySeat;
  final List<EscrowStep> steps;

  /// `images.background` (formato de §8.0) y las piezas del kit (`closed`, `open`, `lock`,
  /// `unlocked`, `key`).
  final String? background;
  final Map<String, String> kit;

  /// Pista por tipo de paso (`choose`, `ask`, `lock`, `release`, `finish`).
  final Map<String, GText> hints;

  EscrowSeat? seat(String id) => seats.where((s) => s.id == id).firstOrNull;
  EscrowSeat? get there => seats.where((s) => s.side == 'there').firstOrNull;
  EscrowSeat? get keeper => seats.where((s) => s.side == 'key').firstOrNull;

  static EscrowSpec parse(Map m) {
    final images = (m['images'] as Map?) ?? const {};
    final goods = (m['goods'] as Map?) ?? const {};
    final money = (m['money'] as Map?) ?? const {};
    return EscrowSpec(
      labels: {for (final e in ((m['labels'] as Map?) ?? const {}).entries) '${e.key}': gtextOf(e.value)!},
      seats: [
        for (final s in ((m['seats'] as List?) ?? const []).cast<Map>())
          EscrowSeat('${s['id']}', gtextOf(s['name'])!, '${s['sign'] ?? s['id']}', '${s['side']}'),
      ],
      goodsItem: '${goods['item'] ?? 'frijol'}',
      goodsCount: (goods['count'] as num?)?.toInt() ?? 5,
      moneyItem: '${money['item'] ?? 'billete'}',
      moneySeat: '${money['seat'] ?? ''}',
      steps: [for (final s in ((m['steps'] as List?) ?? const []).cast<Map>()) EscrowStep.parse(s)],
      background: images['background']?.toString(),
      kit: {for (final e in ((images['kit'] as Map?) ?? const {}).entries) '${e.key}': '${e.value}'},
      hints: {for (final e in ((m['hints'] as Map?) ?? const {}).entries) '${e.key}': gtextOf(e.value)!},
    );
  }
}

/// Dónde está cada cosa sobre la mesa.
class EscrowTable {
  /// Frijoles delante del jugador, dentro de la lata y delante del sitio `there` (con el brillo
  /// naranja: ya son suyos).
  int here = 0;
  int inCan = 0;
  int there = 0;

  /// La lata cerrada con el candado (la llave, en la mano de `key`).
  bool closed = false;

  /// Los billetes están en la mano del jugador (cruzaron la raya).
  bool moneyHere = false;
}

/// La partida: el paso en curso, los globos que quedan por leer y la mesa. Se reconstruye con
/// [replay] a partir de las acciones guardadas (para retomarla a mitad).
class EscrowGame {
  EscrowGame(this.spec) {
    table.here = spec.goodsCount;
    _settle();
  }

  final EscrowSpec spec;
  final EscrowTable table = EscrowTable();
  final Map<String, int> vars = {};

  /// Acciones del jugador: `tap`, `o<i>`, `lock`, `release`, `finish`.
  final List<String> log = [];

  int index = 0;

  /// Globos por leer antes de seguir (respuestas, errores). El primero se ve.
  final List<EscrowSay> queue = [];

  /// Tras un error en `ask`, se vuelve a preguntar cuando se vacíe [queue].
  bool _reAsk = false;

  /// Animación en curso de `choose` (`money_crosses`, `goods_cross`), mientras se lee la respuesta.
  String? play;

  /// Cuántas veces se ejecutó `reset` (la interfaz anima el regreso de los mismos frijoles).
  int resetCount = 0;

  /// Si el último `reset` volvió a cerrar los frijoles en la lata (`lock: true`).
  bool lastResetLocked = false;

  bool finished = false;

  EscrowStep? get step => index < spec.steps.length ? spec.steps[index] : null;

  /// El globo que se ve: el de la cola o el del paso `say`/`think`.
  EscrowSay? get bubble {
    if (queue.isNotEmpty) return queue.first;
    final s = step;
    return s != null && (s.kind == EscrowStepKind.say || s.kind == EscrowStepKind.think) ? s.say : null;
  }

  /// Opciones a la vista (`choose` o `ask`), solo con la cola vacía.
  List<EscrowOption>? get options {
    final s = step;
    if (queue.isNotEmpty || s == null) return null;
    return s.kind == EscrowStepKind.choose || s.kind == EscrowStepKind.ask ? s.options : null;
  }

  /// Botón que espera el paso (`lock`, `release`, `finish`), o null.
  EscrowStepKind? get button {
    final s = step;
    if (queue.isNotEmpty || s == null) return null;
    return const {EscrowStepKind.lock, EscrowStepKind.release, EscrowStepKind.finish}.contains(s.kind) ? s.kind : null;
  }

  /// Un toque sirve para seguir (hay un globo o los billetes por cruzar).
  bool get waitsTap => queue.isNotEmpty || bubble != null || step?.kind == EscrowStepKind.payFiat;

  /// La pista del paso en curso.
  GText? get hint {
    final s = step;
    if (s == null || queue.isNotEmpty) return null;
    return s.hint ?? spec.hints[_hintKey(s.kind)];
  }

  static String _hintKey(EscrowStepKind k) => switch (k) {
    EscrowStepKind.payFiat => 'pay_fiat',
    _ => k.name,
  };

  void tap() {
    if (queue.isNotEmpty) {
      log.add('tap');
      queue.removeAt(0);
      if (queue.isEmpty) {
        play = null;
        if (_reAsk) {
          _reAsk = false;
        } else {
          _next();
        }
      }
      return;
    }
    final s = step;
    if (s == null) return;
    if (s.kind == EscrowStepKind.say || s.kind == EscrowStepKind.think) {
      log.add('tap');
      _next();
    } else if (s.kind == EscrowStepKind.payFiat) {
      log.add('tap');
      table.moneyHere = true;
      _next();
    }
  }

  void choose(int i) {
    final opts = options;
    if (opts == null || i < 0 || i >= opts.length) return;
    log.add('o$i');
    final o = opts[i];
    final s = step!;
    if (s.kind == EscrowStepKind.choose || o.correct) {
      play = s.kind == EscrowStepKind.choose ? o.play : null;
      if (o.reply != null) {
        queue.add(o.reply!);
      } else {
        _next();
      }
      return;
    }
    queue.addAll(o.wrong);
    _reAsk = queue.isNotEmpty;
  }

  void lock() {
    if (button != EscrowStepKind.lock || table.here <= 0) return;
    log.add('lock');
    _lockGoods();
    _next();
  }

  void release() {
    if (button != EscrowStepKind.release) return;
    log.add('release');
    table
      ..there += table.inCan
      ..inCan = 0
      ..closed = false;
    _next();
  }

  void finish() {
    if (button != EscrowStepKind.finish) return;
    log.add('finish');
    finished = true;
  }

  void _lockGoods() {
    table
      ..inCan += table.here
      ..here = 0
      ..closed = true;
  }

  void _next() {
    index++;
    _settle();
  }

  /// Aplica los pasos que no esperan al jugador (`reset`, `cancel`) y los que no cumplen su `if`.
  void _settle() {
    while (true) {
      final s = step;
      if (s == null) return;
      if (s.condition != null && !s.condition!.eval(vars)) {
        index++;
        continue;
      }
      switch (s.kind) {
        case EscrowStepKind.reset:
          table
            ..there = 0
            ..inCan = 0
            ..here = s.goods
            ..closed = false
            ..moneyHere = false;
          if (s.lockReset) _lockGoods();
          resetCount++;
          lastResetLocked = s.lockReset;
          index++;
        case EscrowStepKind.cancel:
          table
            ..here += table.inCan
            ..inCan = 0
            ..closed = false;
          index++;
        default:
          return;
      }
    }
  }

  /// Rehace la partida con las acciones guardadas.
  static EscrowGame replay(EscrowSpec spec, List<String> actions) {
    final g = EscrowGame(spec);
    for (final a in actions) {
      switch (a) {
        case 'tap':
          g.tap();
        case 'lock':
          g.lock();
        case 'release':
          g.release();
        case 'finish':
          g.finish();
        default:
          if (a.startsWith('o')) g.choose(int.tryParse(a.substring(1)) ?? -1);
      }
    }
    return g;
  }
}

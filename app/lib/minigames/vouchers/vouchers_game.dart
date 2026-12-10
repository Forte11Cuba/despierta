// "Los vales" (script.md §12.11, specs/05-the-blackout.md §6): canjear un vale con datos, ver cómo
// a otra persona no le vale el suyo y decidir cuánto dejar en fichas. Las fichas que da cada vale
// las fija el guion (`maranon.vouchers[].tokens`). No se pierde nunca. Dart puro; la interfaz, en
// vouchers_view.dart.

import '../../engine/model.dart';
import '../ledger/ledger_game.dart' show LedgerSay;

enum VouchersStepKind {
  think,
  say,
  choice,
  scan,
  otherScan,
  pass,
  ask,
  keep,
  finish,
  // Vista `envelope` ("El sobre", script.md §12.11.1): envelope_game.dart.
  write,
  seal,
  stamp,
  open,
  give,
  redeem,

  /// La tarjeta de una cita (script.md §8.5); espera un toque.
  quote,
}

/// Lo que pasa al cobrar en la ventanilla (`redeem.result`).
enum RedeemResult { paid, spent, forged }

class VouchersOption {
  const VouchersOption(this.text, {this.correct = false, this.amount = 0, this.reply});

  final GText text;
  final bool correct;
  final int amount;
  final LedgerSay? reply;
}

class VouchersStep {
  const VouchersStep(
    this.kind, {
    this.condition,
    this.text,
    this.say,
    this.voucher,
    this.check = const [],
    this.seat,
    this.from,
    this.to,
    this.amount = 0,
    this.options = const [],
    this.wrong,
    this.texts = const [],
    this.by,
    this.result,
    this.photo = false,
    this.forged = false,
    this.quote,
  });

  final VouchersStepKind kind;
  final Condition? condition;

  /// `think`, `ask.thought`, `keep.thought`.
  final GText? text;
  final LedgerSay? say;
  final String? voucher;
  final List<int> check;
  final String? seat;
  final String? from;
  final String? to;
  final int amount;
  final List<VouchersOption> options;
  final LedgerSay? wrong;

  /// `think` de `write`, `seal`, `stamp`, `open` y `redeem` (texto o lista), en orden.
  final List<GText> texts;

  /// `redeem.by`: un id de `seats` u `other` (una mano anónima).
  final String? by;
  final RedeemResult? result;
  final bool photo;
  final bool forged;

  /// `quote`: id de `content/canon/quotes.yaml`.
  final String? quote;

  static List<GText> _texts(Object? v) => [
    if (v is List)
      for (final t in v) ?gtextOf(t)
    else if (v != null)
      ?gtextOf(v),
  ];

  static VouchersStep parse(Map m) {
    final cond = m['if'] == null ? null : Condition.tryParse('${m['if']}');
    final key = m.keys.firstWhere((k) => k != 'if') as String;
    final v = m[key];
    LedgerSay? say(Object? r) => r == null ? null : LedgerSay.parse(r as Map);
    List<VouchersOption> opts(Object? l) => [
      for (final o in ((l as List?) ?? const []).cast<Map>())
        VouchersOption(
          gtextOf(o['text'])!,
          correct: o['correct'] == true,
          amount: (o['amount'] as num?)?.toInt() ?? 0,
          reply: say(o['reply']),
        ),
    ];
    return switch (key) {
      'think' => VouchersStep(VouchersStepKind.think, condition: cond, text: gtextOf(v)),
      'say' => VouchersStep(VouchersStepKind.say, condition: cond, say: say(v)),
      'choice' => VouchersStep(VouchersStepKind.choice, condition: cond, options: opts((v as Map)['options'])),
      'scan' => VouchersStep(
        VouchersStepKind.scan,
        condition: cond,
        voucher: '${(v as Map)['voucher']}',
        check: [for (final t in (v['check'] as List? ?? const [])) (t as num).toInt()],
      ),
      'other_scan' => VouchersStep(
        VouchersStepKind.otherScan,
        condition: cond,
        seat: '${(v as Map)['seat']}',
        voucher: '${v['voucher']}',
      ),
      'pass' => VouchersStep(
        VouchersStepKind.pass,
        condition: cond,
        from: '${(v as Map)['from']}',
        to: '${v['to']}',
        amount: (v['amount'] as num).toInt(),
      ),
      'ask' => VouchersStep(
        VouchersStepKind.ask,
        condition: cond,
        text: gtextOf((v as Map)['thought']),
        options: opts(v['options']),
        wrong: say(v['wrong']),
      ),
      'keep' => VouchersStep(
        VouchersStepKind.keep,
        condition: cond,
        text: gtextOf((v as Map)['thought']),
        amount: (v['balance'] as num?)?.toInt() ?? 0,
        options: opts(v['options']),
      ),
      'write' || 'seal' || 'stamp' || 'open' => VouchersStep(
        VouchersStepKind.values.byName(key),
        condition: cond,
        texts: _texts((v as Map?)?['think']),
      ),
      'give' => VouchersStep(
        VouchersStepKind.give,
        condition: cond,
        to: '${(v as Map)['to']}',
        say: say(v['say']),
      ),
      'redeem' => VouchersStep(
        VouchersStepKind.redeem,
        condition: cond,
        by: '${(v as Map)['by']}',
        result: RedeemResult.values.byName('${v['result']}'),
        photo: v['photo'] == true,
        forged: v['forged'] == true,
        texts: _texts(v['think']),
      ),
      'quote' => VouchersStep(VouchersStepKind.quote, condition: cond, quote: '$v'),
      _ => VouchersStep(VouchersStepKind.finish, condition: cond),
    };
  }
}

class VouchersSeat {
  const VouchersSeat(this.id, this.name, this.sign);

  final String id;
  final GText name;
  final String sign;
}

class VouchersSpec {
  const VouchersSpec({
    required this.mint,
    required this.labels,
    required this.seats,
    required this.table,
    required this.steps,
    this.hints = const {},
    this.background,
    this.view,
    this.amount = 0,
    this.kit = const {},
    this.hotspots = const [],
  });

  /// Vista `envelope`: cuadritos con una cita que se pueden tocar (fracciones del lienzo de la mesa).
  final List<QuoteSpot> hotspots;

  /// `envelope` ("El sobre", script.md §12.11.1) o null (la mesa de "Los vales").
  final String? view;

  /// Valor de la ficha del sobre (`envelope`).
  final int amount;

  /// Piezas del kit de la vista `envelope` (`slip`, `envelope`, `stamp`, `book`, `booth`, `photo`).
  final Map<String, String> kit;

  final String mint;
  final Map<String, GText> labels;
  final List<VouchersSeat> seats;
  final List<String> table;
  final List<VouchersStep> steps;
  final Map<String, GText> hints;
  final String? background;

  static VouchersSpec parse(Map m) => VouchersSpec(
    mint: '${m['mint']}',
    labels: {for (final e in (m['labels'] as Map).entries) '${e.key}': gtextOf(e.value)!},
    seats: [
      for (final s in ((m['seats'] as List?) ?? const []).cast<Map>())
        VouchersSeat('${s['id']}', gtextOf(s['name'])!, '${s['sign']}'),
    ],
    table: [for (final t in (m['table'] as List? ?? const [])) '$t'],
    steps: [for (final s in (m['steps'] as List).cast<Map>()) VouchersStep.parse(s)],
    hints: {for (final e in ((m['hints'] as Map?) ?? const {}).entries) '${e.key}': gtextOf(e.value)!},
    background: (m['images'] as Map?)?['background']?.toString(),
    view: m['view']?.toString(),
    amount: (m['amount'] as num?)?.toInt() ?? 0,
    kit: {for (final e in (((m['images'] as Map?)?['kit'] as Map?) ?? const {}).entries) '${e.key}': '${e.value}'},
    hotspots: [for (final q in ((m['hotspots'] as List?) ?? const [])) ?QuoteSpot.parse(q)],
  );
}

/// Dónde va un escaneo: comprobando con la mint (≈ 1 s, interfaz) y el resultado.
enum ScanPhase { idle, checking, done }

class VouchersGame {
  VouchersGame(
    this.spec, {
    required List<int> tokens,
    Set<String>? paper,
    this.vars = const {},
    this.voucherTokens = const {},
    this.spentByOther = const {},
  }) : tokens = List.of(tokens),
       paper = {...?paper} {
    _skip();
  }

  final VouchersSpec spec;
  final Map<String, int> vars;

  /// Fichas que da cada vale al canjearlo y si otro ya lo cobró (de `maranon.vouchers`).
  final Map<String, List<int>> voucherTokens;
  final Set<String> spentByOther;

  final List<int> tokens;
  final Set<String> paper;

  /// Vales ya canjeados (se arrugan y se apartan).
  final Set<String> redeemed = {};
  int step = 0;
  ScanPhase scan = ScanPhase.idle;

  /// Lo que dice alguien (fallo de `ask`, `reply` de `keep` o de `choice`): un toque lo cierra.
  LedgerSay? feedback;
  bool _advanceAfterFeedback = false;
  bool finished = false;

  VouchersStep? get current => step < spec.steps.length ? spec.steps[step] : null;

  int get balance => tokens.fold(0, (a, t) => a + t);

  /// Salta los pasos con `if` falso.
  void _skip() {
    while (current != null && current!.condition != null && !current!.condition!.eval(vars)) {
      step++;
    }
  }

  void _next() {
    step++;
    scan = ScanPhase.idle;
    _skip();
  }

  /// El paso espera un botón o tocar un vale (no un toque cualquiera).
  bool get waitsButton {
    final s = current;
    if (s == null || feedback != null) return false;
    return switch (s.kind) {
      VouchersStepKind.choice || VouchersStepKind.ask || VouchersStepKind.keep || VouchersStepKind.finish => true,
      VouchersStepKind.scan => scan == ScanPhase.idle,
      _ => false,
    };
  }

  String? get hintKey => switch (current?.kind) {
    VouchersStepKind.scan => 'scan',
    VouchersStepKind.ask => 'ask',
    VouchersStepKind.keep => 'keep',
    VouchersStepKind.choice => 'choice',
    VouchersStepKind.finish => 'finish',
    _ => null,
  };

  void tap() {
    if (feedback != null) {
      feedback = null;
      if (_advanceAfterFeedback) {
        _advanceAfterFeedback = false;
        _next();
      }
      return;
    }
    final s = current;
    if (s == null) return;
    switch (s.kind) {
      case VouchersStepKind.think || VouchersStepKind.say || VouchersStepKind.otherScan || VouchersStepKind.pass:
        _next();
      case VouchersStepKind.scan:
        if (scan == ScanPhase.done) _next();
      default:
        break;
    }
  }

  /// Tocar un vale de la mesa: empieza "Comprobando con la mint…".
  bool touchVoucher(String id) {
    final s = current;
    if (s?.kind != VouchersStepKind.scan || s!.voucher != id || scan != ScanPhase.idle) return false;
    scan = ScanPhase.checking;
    return true;
  }

  /// Fin de la comprobación: el vale se canjea (sus fichas entran) y las de `check`, también.
  void scanDone() {
    final s = current;
    if (s?.kind != VouchersStepKind.scan || scan != ScanPhase.checking) return;
    tokens.addAll(voucherTokens[s!.voucher] ?? const []);
    paper.remove(s.voucher);
    redeemed.add(s.voucher!);
    scan = ScanPhase.done;
  }

  /// Elegir una opción de `choice`, `ask` o `keep`. Devuelve si sigue (la buena, o cualquiera en
  /// `choice`).
  bool choose(int i) {
    final s = current;
    if (s == null || feedback != null) return false;
    final o = s.options[i];
    switch (s.kind) {
      case VouchersStepKind.choice:
        if (o.reply != null) {
          feedback = o.reply;
          _advanceAfterFeedback = true;
        } else {
          _next();
        }
        return true;
      case VouchersStepKind.ask:
        if (o.correct) {
          _next();
          return true;
        }
        feedback = s.wrong;
        return false;
      case VouchersStepKind.keep:
        feedback = o.reply;
        _advanceAfterFeedback = o.correct;
        if (o.reply == null && o.correct) _next();
        return o.correct;
      default:
        return false;
    }
  }

  void finish() {
    if (current?.kind == VouchersStepKind.finish) finished = true;
  }
}

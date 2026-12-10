// "La cuadra a oscuras" (script.md §12.10, specs/05-the-blackout.md §5): la cuadra de noche, sin
// datos, con una linterna. Cada sitio tocable es una parada con sus pasos (globos, pensamientos, un
// pago sin conexión, un cobro, la pantalla del teléfono de otro, una elección). Las fichas las fija
// el guion; el motor las saca del teléfono y las mete (el lint comprueba que cuadran). No se pierde
// nunca. Dart puro; la interfaz, en blackout_view.dart.

import '../../engine/model.dart';
import '../ledger/ledger_game.dart' show LedgerSay;

enum BlackoutStepKind { say, think, pay, receive, show, choice }

class BlackoutChoice {
  const BlackoutChoice(this.text, {this.reply});

  final GText text;
  final LedgerSay? reply;
}

class BlackoutStep {
  const BlackoutStep(
    this.kind, {
    this.say,
    this.text,
    this.amount = 0,
    this.tokens = const [],
    this.give,
    this.gets,
    this.voucher,
    this.showMint,
    this.showName,
    this.unit,
    this.note,
    this.options = const [],
  });

  final BlackoutStepKind kind;
  final LedgerSay? say;

  /// `think`, o el `thought` de un pago.
  final GText? text;
  final int amount;
  final List<int> tokens;
  final int? give;
  final String? gets;
  final String? voucher;
  final String? showMint;
  final String? showName;
  final String? unit;
  final GText? note;
  final List<BlackoutChoice> options;

  static List<int> _ints(Object? l) => [for (final t in (l as List? ?? const [])) (t as num).toInt()];

  static BlackoutStep parse(Map m) {
    final key = m.keys.single as String;
    final v = m[key];
    switch (key) {
      case 'say':
        return BlackoutStep(BlackoutStepKind.say, say: LedgerSay.parse(v as Map));
      case 'think':
        return BlackoutStep(BlackoutStepKind.think, text: gtextOf(v));
      case 'pay':
        final p = v as Map;
        return BlackoutStep(
          BlackoutStepKind.pay,
          amount: (p['amount'] as num).toInt(),
          tokens: _ints(p['tokens']),
          give: (p['give'] as num?)?.toInt(),
          text: gtextOf(p['thought']),
          gets: p['gets']?.toString(),
        );
      case 'receive':
        final r = v as Map;
        return BlackoutStep(
          BlackoutStepKind.receive,
          tokens: _ints(r['tokens']),
          voucher: r['voucher']?.toString(),
          gets: r['gets']?.toString(),
        );
      case 'show':
        final s = v as Map;
        return BlackoutStep(
          BlackoutStepKind.show,
          showMint: s['mint']?.toString(),
          showName: s['name']?.toString(),
          unit: s['unit']?.toString(),
          amount: ((s['amount'] as num?) ?? 0).round(),
          note: gtextOf(s['note']),
        );
      default:
        return BlackoutStep(
          BlackoutStepKind.choice,
          options: [
            for (final o in ((v as Map)['options'] as List).cast<Map>())
              BlackoutChoice(
                gtextOf(o['text'])!,
                reply: o['reply'] == null ? null : LedgerSay.parse(o['reply'] as Map),
              ),
          ],
        );
    }
  }
}

class BlackoutSpot {
  const BlackoutSpot({
    required this.id,
    required this.rect,
    this.name,
    this.sign,
    this.after,
    this.notYet,
    this.steps = const [],
  });

  final String id;

  /// Fracciones de la imagen: x, y, ancho, alto.
  final List<double> rect;
  final String? name;
  final String? sign;
  final String? after;
  final LedgerSay? notYet;
  final List<BlackoutStep> steps;

  bool contains(double x, double y) => x >= rect[0] && x <= rect[0] + rect[2] && y >= rect[1] && y <= rect[1] + rect[3];
}

class BlackoutLight {
  const BlackoutLight(this.id, this.rect, this.cold);

  final String id;
  final List<double> rect;

  /// `cold` (blanco frío) o `cream` (crema pálido). Nunca ámbar ni naranja.
  final bool cold;
}

List<double> _rect(Object? r) => [for (final x in (r as List)) (x as num).toDouble()];

class BlackoutSpec {
  const BlackoutSpec({
    required this.background,
    this.handover,
    this.torch = 140,
    required this.mint,
    required this.labels,
    this.intro,
    this.lights = const [],
    required this.spots,
    required this.required,
    required this.goal,
    this.end = const [],
    this.hints = const [],
  });

  final String background;
  final String? handover;
  final double torch;
  final String mint;
  final Map<String, GText> labels;
  final GText? intro;
  final List<BlackoutLight> lights;
  final List<BlackoutSpot> spots;
  final List<String> required;
  final List<String> goal;
  final List<GText> end;
  final List<GText> hints;

  static BlackoutSpec parse(Map m) {
    final images = (m['images'] as Map?) ?? const {};
    return BlackoutSpec(
      background: '${images['background']}',
      handover: images['handover']?.toString(),
      torch: ((m['torch'] as num?) ?? 140).toDouble(),
      mint: '${m['mint']}',
      labels: {for (final e in (m['labels'] as Map).entries) '${e.key}': gtextOf(e.value)!},
      intro: gtextOf(m['intro']),
      lights: [
        for (final l in ((m['lights'] as List?) ?? const []).cast<Map>())
          BlackoutLight('${l['id']}', _rect(l['rect']), l['color'] == 'cold'),
      ],
      spots: [
        for (final s in (m['spots'] as List).cast<Map>())
          BlackoutSpot(
            id: '${s['id']}',
            rect: _rect(s['rect']),
            name: s['name']?.toString(),
            sign: s['sign']?.toString(),
            after: s['after']?.toString(),
            notYet: s['not_yet'] == null ? null : LedgerSay.parse(s['not_yet'] as Map),
            steps: [for (final st in (s['steps'] as List).cast<Map>()) BlackoutStep.parse(st)],
          ),
      ],
      required: [for (final r in (m['required'] as List)) '$r'],
      goal: [for (final g in (m['goal'] as List)) '$g'],
      end: [for (final e in ((m['end'] as List?) ?? const [])) gtextOf(e)!],
      hints: [for (final h in ((m['hints'] as List?) ?? const [])) gtextOf(h)!],
    );
  }
}

/// Dónde va un pago o un cobro dentro de su paso.
enum PayPhase {
  /// El teléfono sube con Marañón: Enviar › Fichas, el importe, tus fichas, "no tienes fichas
  /// exactas" si hace falta, **Dar N** y el aviso.
  phone,

  /// El QR grande con las fichas.
  qr,

  /// La entrega (la mini viñeta de las manos).
  handover,
}

class BlackoutGame {
  /// Con las fichas [tokens] se pueden hacer todos los pagos del minijuego, parada a parada (con
  /// los vueltos de por medio). Si no (una partida guardada con las fichas de antes de que el guion
  /// las cambiara), se empieza con las del guion para no atascarse.
  static bool fits(BlackoutSpec spec, List<int> tokens) {
    final have = List.of(tokens);
    for (final spot in spec.spots) {
      for (final s in spot.steps) {
        if (s.kind == BlackoutStepKind.pay) {
          for (final t in s.tokens) {
            if (!have.remove(t)) return false;
          }
        } else if (s.kind == BlackoutStepKind.receive) {
          have.addAll(s.tokens);
        }
      }
    }
    return true;
  }

  BlackoutGame(this.spec, {required List<int> tokens, Set<String>? paper})
    : tokens = List.of(tokens),
      paper = {...?paper} {
    if (spec.intro != null) talk.add(LedgerSay('tu', spec.intro!));
  }

  final BlackoutSpec spec;

  /// Fichas del teléfono, vales en papel y objetos de la jaba.
  final List<int> tokens;
  final Set<String> paper;
  final List<String> bag = [];

  /// Paradas terminadas.
  final Set<String> done = {};

  /// La parada en curso y su paso.
  BlackoutSpot? spot;
  int step = 0;
  PayPhase payPhase = PayPhase.phone;

  /// Respuesta de una elección a la vista (se cierra con un toque).
  LedgerSay? reply;

  /// Globos sueltos (intro, `not_yet`, el final): un toque pasa al siguiente. `tu`: pensamiento.
  final List<LedgerSay> talk = [];

  bool ended = false;
  bool finished = false;

  BlackoutStep? get current => spot == null || step >= spot!.steps.length ? null : spot!.steps[step];

  int get balance => tokens.fold(0, (a, t) => a + t);

  /// Las paradas obligatorias están hechas y los objetos de `goal` están en la jaba.
  bool get complete => spec.required.every(done.contains) && spec.goal.every(bag.contains);

  /// Tocar un sitio (con la luz encima). Devuelve la parada, si había una.
  BlackoutSpot? touch(double x, double y) {
    if (spot != null || talk.isNotEmpty || ended) return null;
    final s = spec.spots.where((s) => s.contains(x, y)).firstOrNull;
    if (s == null) return null;
    if (done.contains(s.id)) return s;
    if (s.after != null && !done.contains(s.after)) {
      if (s.notYet != null) talk.add(s.notYet!);
      return s;
    }
    spot = s;
    step = 0;
    payPhase = PayPhase.phone;
    _skipNothing();
    return s;
  }

  void _skipNothing() {
    if (current == null && spot != null) _closeSpot();
  }

  void _next() {
    step++;
    payPhase = PayPhase.phone;
    reply = null;
    if (current == null) _closeSpot();
  }

  void _closeSpot() {
    done.add(spot!.id);
    spot = null;
    step = 0;
    if (complete && !ended) {
      ended = true;
      talk.addAll([for (final e in spec.end) LedgerSay('tu', e)]);
    }
  }

  /// Un toque fuera de los botones: pasa un globo, un pensamiento, la pantalla de otro, la entrega.
  void tap() {
    if (talk.isNotEmpty) {
      talk.removeAt(0);
      if (talk.isEmpty && ended) finished = true;
      return;
    }
    if (reply != null) {
      _next();
      return;
    }
    final s = current;
    if (s == null) return;
    switch (s.kind) {
      case BlackoutStepKind.say || BlackoutStepKind.think || BlackoutStepKind.show:
        _next();
      case BlackoutStepKind.pay:
        if (payPhase == PayPhase.qr) {
          payPhase = PayPhase.handover;
        } else if (payPhase == PayPhase.handover) {
          for (final t in s.tokens) {
            tokens.remove(t);
          }
          if (s.gets != null) bag.add(s.gets!);
          _next();
        }
      case BlackoutStepKind.receive:
        if (payPhase == PayPhase.phone) {
          payPhase = PayPhase.handover;
        } else {
          tokens.addAll(s.tokens);
          if (s.voucher != null) paper.add(s.voucher!);
          if (s.gets != null) bag.add(s.gets!);
          _next();
        }
      case BlackoutStepKind.choice:
        break;
    }
  }

  /// El pago del paso es exacto (las fichas suman el importe).
  bool get exact {
    final s = current;
    return s != null && s.give == null;
  }

  /// Enviar › Fichas › **Dar N** (exacto o sin cambio): el QR grande.
  void pass() {
    if (current?.kind == BlackoutStepKind.pay && payPhase == PayPhase.phone) payPhase = PayPhase.qr;
  }

  void choose(int i) {
    final s = current;
    if (s?.kind != BlackoutStepKind.choice || reply != null) return;
    final r = s!.options[i].reply;
    if (r == null) {
      _next();
    } else {
      reply = r;
    }
  }
}

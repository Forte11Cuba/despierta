// "Las pruebas" (script.md §12.13, specs/06-the-plaza.md §6): la disputa, en Mostrón › Chat ›
// Disputas. Un chat aparte entre el jugador y el árbitro: adjuntar la prueba que sale del banco
// (nunca las palabras), escribir y esperar el fallo. No se pierde nunca. Dart puro; la interfaz, en
// dispute_view.dart.

import '../../engine/model.dart';

enum DisputeStepKind { waitArbiter, say, think, attach, write, result, finish }

/// Un globo del chat de la disputa: del árbitro (`arbitro`) o del jugador (`tu`).
class DisputeSay {
  const DisputeSay(this.name, this.text, {this.thought = false});

  final String name;
  final GText text;
  final bool thought;

  static DisputeSay parse(Map m) => DisputeSay('${m['name']}', gtextOf(m['text'])!, thought: m['thought'] == true);
}

class DisputeOption {
  const DisputeOption(this.id, this.text, {this.correct = false, this.wrong});

  final String id;
  final GText text;
  final bool correct;
  final DisputeSay? wrong;
}

class DisputeStep {
  const DisputeStep(this.kind, {this.say, this.text, this.options = const [], this.result});

  final DisputeStepKind kind;
  final DisputeSay? say;

  /// `think` y `write.text`.
  final GText? text;
  final List<DisputeOption> options;

  /// `cancel` o `settle`.
  final String? result;

  static DisputeStep parse(Map m) {
    final key = m.keys.first as String;
    final v = m[key];
    return switch (key) {
      'wait_arbiter' => const DisputeStep(DisputeStepKind.waitArbiter),
      'say' => DisputeStep(DisputeStepKind.say, say: DisputeSay.parse(v as Map)),
      'think' => DisputeStep(DisputeStepKind.think, text: gtextOf(v)),
      'attach' => DisputeStep(
        DisputeStepKind.attach,
        options: [
          for (final o in (((v as Map)['options'] as List?) ?? const []).cast<Map>())
            DisputeOption(
              '${o['id']}',
              gtextOf(o['text'])!,
              correct: o['correct'] == true,
              wrong: o['wrong'] == null ? null : DisputeSay.parse(o['wrong'] as Map),
            ),
        ],
      ),
      'write' => DisputeStep(DisputeStepKind.write, text: gtextOf((v as Map)['text'])),
      'result' => DisputeStep(DisputeStepKind.result, result: '$v'),
      'finish' => const DisputeStep(DisputeStepKind.finish),
      _ => throw FormatException('paso desconocido: $key'),
    };
  }
}

class DisputeSpec {
  const DisputeSpec({
    required this.trade,
    required this.labels,
    required this.steps,
    this.hints = const {},
    this.arbiterName,
    this.arbiterSign,
  });

  /// La orden de `mostron.my_orders` en disputa.
  final String trade;

  /// `arbiter: {name, sign}` (script.md §12.13): el árbitro con nombre y seña. Sin él, anónimo,
  /// con la balanza.
  final GText? arbiterName;
  final String? arbiterSign;

  /// `header`, `waiting`, `taken`, `attach`.
  final Map<String, GText> labels;
  final List<DisputeStep> steps;
  final Map<String, GText> hints;

  static DisputeSpec parse(Map m) => DisputeSpec(
    trade: '${m['trade']}',
    arbiterName: gtextOf((m['arbiter'] as Map?)?['name']),
    arbiterSign: (m['arbiter'] as Map?)?['sign']?.toString(),
    labels: {for (final e in ((m['labels'] as Map?) ?? const {}).entries) '${e.key}': gtextOf(e.value)!},
    steps: [for (final s in ((m['steps'] as List?) ?? const []).cast<Map>()) DisputeStep.parse(s)],
    hints: {for (final e in ((m['hints'] as Map?) ?? const {}).entries) '${e.key}': gtextOf(e.value)!},
  );
}

/// Lo que se ve en el chat de la disputa.
sealed class DisputeEntry {
  const DisputeEntry();
}

/// Línea gris del sistema (`labels.waiting`, `labels.taken`).
class DisputeNote extends DisputeEntry {
  const DisputeNote(this.label);
  final String label;
}

/// Globo del árbitro o del jugador.
class DisputeBubble extends DisputeEntry {
  const DisputeBubble(this.say);
  final DisputeSay say;
}

/// La prueba adjunta (su miniatura la dibuja la interfaz).
class DisputeAttachment extends DisputeEntry {
  const DisputeAttachment(this.option);
  final DisputeOption option;
}

/// El fallo del árbitro.
class DisputeVerdict extends DisputeEntry {
  const DisputeVerdict(this.result);
  final String result;
}

class DisputeGame {
  DisputeGame(this.spec);

  final DisputeSpec spec;
  final List<DisputeEntry> entries = [];

  /// Acciones del jugador: `arrived`, `tap`, `a<i>`, `write`, `finish`.
  final List<String> log = [];
  int index = 0;

  /// Pensamiento a la vista (nube), de un `think` o de una opción frenada.
  GText? thought;

  /// El árbitro ya llegó (tras `labels.waiting`).
  bool arrived = false;
  bool finished = false;

  /// El fallo ya se dio: `cancel` o `settle`.
  String? result;

  DisputeStep? get step => index < spec.steps.length ? spec.steps[index] : null;

  /// La hoja de Adjuntar se puede abrir.
  bool get canAttach => thought == null && step?.kind == DisputeStepKind.attach;
  bool get canWrite => thought == null && step?.kind == DisputeStepKind.write;
  bool get canFinish => thought == null && step?.kind == DisputeStepKind.finish;

  /// Esperando que se asigne un árbitro (≈ 1 s de interfaz: la vista llama a [arrive]).
  bool get waiting => step?.kind == DisputeStepKind.waitArbiter && !arrived;

  /// Un toque sigue: globo del árbitro, pensamiento o fallo por leer.
  bool get waitsTap =>
      thought != null ||
      const {DisputeStepKind.say, DisputeStepKind.think, DisputeStepKind.result}.contains(step?.kind);

  GText? get hint {
    final k = step?.kind;
    return switch (k) {
      DisputeStepKind.attach => spec.hints['attach'],
      DisputeStepKind.write => spec.hints['write'],
      DisputeStepKind.finish => spec.hints['finish'],
      _ => null,
    };
  }

  /// Muestra lo que trae el paso en curso (sin esperar al jugador) y se para en el que espera.
  void start() => _show();

  void _show() {
    final s = step;
    if (s == null) return;
    switch (s.kind) {
      case DisputeStepKind.waitArbiter:
        entries.add(DisputeNote('waiting'));
      case DisputeStepKind.say:
        entries.add(DisputeBubble(s.say!));
      case DisputeStepKind.think:
        thought = s.text;
      case DisputeStepKind.result:
        result = s.result;
        entries.add(DisputeVerdict(s.result ?? 'cancel'));
      default:
        break;
    }
  }

  void _next() {
    index++;
    _show();
  }

  void arrive() {
    if (!waiting) return;
    log.add('arrived');
    arrived = true;
    entries.add(const DisputeNote('taken'));
    _next();
  }

  void tap() {
    if (thought != null) {
      log.add('tap');
      final wasStep = step?.kind == DisputeStepKind.think;
      thought = null;
      if (wasStep) _next();
      return;
    }
    if (!waitsTap) return;
    log.add('tap');
    _next();
  }

  /// Adjunta la opción [i]. La correcta se ve en el chat y sigue; las demás, su `wrong`.
  void attach(int i) {
    final s = step;
    if (!canAttach || i < 0 || i >= s!.options.length) return;
    log.add('a$i');
    final o = s.options[i];
    if (o.correct) {
      entries.add(DisputeAttachment(o));
      _next();
      return;
    }
    final w = o.wrong;
    if (w == null) return;
    if (w.thought) {
      thought = w.text;
    } else {
      entries.add(DisputeBubble(w));
    }
  }

  void write() {
    final s = step;
    if (!canWrite) return;
    log.add('write');
    entries.add(DisputeBubble(DisputeSay('tu', s!.text!)));
    _next();
  }

  void finish() {
    if (!canFinish) return;
    log.add('finish');
    finished = true;
  }

  static DisputeGame replay(DisputeSpec spec, List<String> actions) {
    final g = DisputeGame(spec)..start();
    for (final a in actions) {
      switch (a) {
        case 'arrived':
          g.arrive();
        case 'tap':
          g.tap();
        case 'write':
          g.write();
        case 'finish':
          g.finish();
        default:
          if (a.startsWith('a')) g.attach(int.tryParse(a.substring(1)) ?? -1);
      }
    }
    return g;
  }
}

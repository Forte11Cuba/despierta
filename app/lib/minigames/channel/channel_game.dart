// "Dos cubos" (script.md §12.8, specs/04-the-lightning.md §5): un canal de Lightning como dos
// cubos unidos por un tubo. Datos del guion y avance por pasos. El agua la lleva el motor (abrir:
// de tu jarra a tu cubo; pasar: de un cubo al otro; cerrar: cada cubo a su jarra); las cifras
// escritas del guion (`channel`, `hands`) las comprueba `tools/lint-content`. Si un pago cabe lo
// decide el motor mirando el agua. No se pierde nunca. Dart puro; la interfaz, en channel_view.dart.

import '../../engine/model.dart';
import '../ledger/ledger_game.dart' show LedgerSay;

/// Id del jugador en `start`, `pay` y `say`.
const channelYou = 'tu';

enum ChannelStepKind { say, open, pay, ask, close, finish }

class ChannelOption {
  const ChannelOption(this.text, {this.correct = false});

  final GText text;
  final bool correct;
}

class ChannelStep {
  const ChannelStep(
    this.kind, {
    this.say,
    this.amount = 0,
    this.line,
    this.from,
    this.to,
    this.refuse,
    this.ask,
    this.options = const [],
    this.wrong,
  });

  final ChannelStepKind kind;
  final LedgerSay? say;
  final int amount;

  /// Lo que escribe la libreta (`open` y `close`).
  final GText? line;
  final String? from;
  final String? to;
  final GText? refuse;

  /// `ask`: quién pregunta y qué; sus opciones y el texto del fallo.
  final LedgerSay? ask;
  final List<ChannelOption> options;
  final GText? wrong;

  static ChannelStep parse(Map m) {
    final key = m.keys.single as String;
    final v = m[key];
    switch (key) {
      case 'say':
        return ChannelStep(ChannelStepKind.say, say: LedgerSay.parse(v as Map));
      case 'open':
        final o = v as Map;
        return ChannelStep(ChannelStepKind.open, amount: (o['amount'] as num).toInt(), line: gtextOf(o['line']));
      case 'pay':
        final p = v as Map;
        return ChannelStep(
          ChannelStepKind.pay,
          from: '${p['from']}',
          to: '${p['to']}',
          amount: (p['amount'] as num).toInt(),
          refuse: gtextOf(p['refuse']),
        );
      case 'ask':
        final a = v as Map;
        return ChannelStep(
          ChannelStepKind.ask,
          ask: LedgerSay('${a['name']}', gtextOf(a['text'])!),
          options: [
            for (final o in (a['options'] as List).cast<Map>())
              ChannelOption(gtextOf(o['text'])!, correct: o['correct'] == true),
          ],
          wrong: gtextOf(a['wrong']),
        );
      case 'close':
        return ChannelStep(ChannelStepKind.close, line: gtextOf((v as Map)['line']));
      default:
        return const ChannelStep(ChannelStepKind.finish);
    }
  }
}

class ChannelSpec {
  const ChannelSpec({
    required this.otherId,
    required this.otherName,
    required this.labels,
    required this.start,
    required this.hints,
    required this.steps,
    this.background,
  });

  final String otherId;
  final GText otherName;
  final Map<String, GText> labels;

  /// Agua de cada jarra antes de abrir.
  final Map<String, int> start;
  final Map<String, GText> hints;
  final List<ChannelStep> steps;

  /// `images.background` (IMG-NNN o `<carpeta>/IMG-NNN`).
  final String? background;

  static ChannelSpec parse(Map m) {
    final other = m['other'] as Map;
    return ChannelSpec(
      otherId: '${other['id']}',
      otherName: gtextOf(other['name'])!,
      labels: {for (final e in (m['labels'] as Map).entries) '${e.key}': gtextOf(e.value)!},
      start: {for (final e in (m['start'] as Map).entries) '${e.key}': (e.value as num).toInt()},
      hints: {for (final e in ((m['hints'] as Map?) ?? const {}).entries) '${e.key}': gtextOf(e.value)!},
      steps: [for (final s in (m['steps'] as List).cast<Map>()) ChannelStep.parse(s)],
      background: (m['images'] as Map?)?['background']?.toString(),
    );
  }
}

/// La partida: en qué paso va, el agua de jarras y cubos y lo escrito en la libreta.
class ChannelGame {
  ChannelGame(this.spec) : jars = Map.of(spec.start);

  final ChannelSpec spec;
  int step = 0;

  /// Agua fuera del canal (las jarras).
  final Map<String, int> jars;

  /// Agua de cada cubo. Null antes de abrir y después de cerrar.
  Map<String, int>? cubes;

  /// Líneas escritas en la libreta (`open.line`, `close.line`).
  final List<GText> chainLines = [];

  /// Lo que dice alguien por un fallo (`refuse`, `wrong`): sale en su globo hasta el siguiente toque.
  LedgerSay? feedback;

  /// Total del canal (lo que se puso al abrir).
  int total = 0;

  /// Acciones hechas (para retomar a mitad): una por paso que avanza.
  final List<String> log = [];

  bool done = false;

  ChannelStep? get current => step < spec.steps.length ? spec.steps[step] : null;

  /// El paso espera un botón del jugador (no un toque en la mesa).
  bool get waitsButton {
    final s = current;
    if (s == null || feedback != null) return false;
    return switch (s.kind) {
      ChannelStepKind.open || ChannelStepKind.close || ChannelStepKind.finish || ChannelStepKind.ask => true,
      ChannelStepKind.pay => s.from == channelYou,
      ChannelStepKind.say => false,
    };
  }

  /// Clave de `hints` del paso.
  String? get hintKey => switch (current?.kind) {
    ChannelStepKind.open => 'open',
    ChannelStepKind.pay => 'pay',
    ChannelStepKind.ask => 'ask',
    ChannelStepKind.close => 'close',
    ChannelStepKind.finish => 'finish',
    _ => null,
  };

  /// ¿Cabe el pago del paso? (lo decide el agua, no el guion).
  bool canPay(ChannelStep s) => (cubes?[s.from] ?? 0) >= s.amount;

  void _next() {
    step++;
    log.add('n');
  }

  /// Un toque en la mesa: cierra un fallo, pasa un `say` o el pago de la otra persona.
  void tap() {
    if (feedback != null) {
      feedback = null;
      // Tras un pago que no cabe, la historia sigue.
      if (current?.kind == ChannelStepKind.pay) _next();
      return;
    }
    final s = current;
    if (s == null) return;
    if (s.kind == ChannelStepKind.say) _next();
    if (s.kind == ChannelStepKind.pay && s.from != channelYou) _pay(s);
  }

  void open() {
    final s = current;
    if (s?.kind != ChannelStepKind.open) return;
    final amount = s!.amount.clamp(0, jars[channelYou] ?? 0);
    jars[channelYou] = (jars[channelYou] ?? 0) - amount;
    cubes = {channelYou: amount, spec.otherId: 0};
    total = amount;
    if (s.line != null) chainLines.add(s.line!);
    _next();
  }

  /// **Pasar** (el jugador paga).
  void pay() {
    final s = current;
    if (s?.kind != ChannelStepKind.pay || s!.from != channelYou || feedback != null) return;
    _pay(s);
  }

  void _pay(ChannelStep s) {
    if (!canPay(s)) {
      feedback = LedgerSay(spec.otherId, s.refuse ?? const GText.plain(''));
      return;
    }
    cubes![s.from!] = cubes![s.from!]! - s.amount;
    cubes![s.to!] = (cubes![s.to!] ?? 0) + s.amount;
    _next();
  }

  /// Elegir la opción [i] de un `ask`. Devuelve si era la buena.
  bool answer(int i) {
    final s = current;
    if (s?.kind != ChannelStepKind.ask) return false;
    if (s!.options[i].correct) {
      feedback = null;
      _next();
      return true;
    }
    feedback = LedgerSay(s.ask!.name, s.wrong ?? const GText.plain(''));
    return false;
  }

  void close() {
    final s = current;
    if (s?.kind != ChannelStepKind.close || cubes == null) return;
    for (final e in cubes!.entries) {
      jars[e.key] = (jars[e.key] ?? 0) + e.value;
    }
    cubes = null;
    if (s!.line != null) chainLines.add(s.line!);
    _next();
  }

  void finish() {
    if (current?.kind != ChannelStepKind.finish) return;
    done = true;
    log.add('n');
  }

  /// Rehace [actions] (al retomar): cada una es un paso que avanzó.
  void replay(List<String> actions) {
    for (var i = 0; i < actions.length && !done; i++) {
      final s = current;
      if (s == null) break;
      final before = log.length;
      switch (s.kind) {
        case ChannelStepKind.say:
          tap();
        case ChannelStepKind.open:
          open();
        case ChannelStepKind.pay:
          if (s.from == channelYou) {
            pay();
          } else {
            tap();
          }
          if (feedback != null) tap();
        case ChannelStepKind.ask:
          answer(s.options.indexWhere((o) => o.correct));
        case ChannelStepKind.close:
          close();
        case ChannelStepKind.finish:
          finish();
      }
      if (log.length == before) break;
    }
    feedback = null;
  }
}

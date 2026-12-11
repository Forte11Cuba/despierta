// "Los anzuelos" (script.md §12.14): una ronda sobre el chat de verdad. Los mensajes del Agente se
// parten en trozos que se tocan; los que llevan `hook` son anzuelos. Después, en la ronda 1, Comparar
// el comprobante con el Historial; al final, decidir qué hacer. Sin cronómetro y sin derrota. Dart
// puro; la interfaz, en hooks_view.dart.

import '../../engine/model.dart';

/// Las nueve etiquetas de los anzuelos (script.md §12.14). El texto lo pone la interfaz.
const hookKinds = {
  'rush',
  'impersonates',
  'asks_payment',
  'asks_words',
  'link_or_file',
  'promises_gift',
  'blocks_check',
  'knows_your_story',
  'doesnt_add_up',
};

class HooksSpan {
  const HooksSpan(this.text, {this.hook, this.why, this.think, this.reply, this.plain = false});

  final GText text;

  /// Una de [hookKinds]: el trozo es un anzuelo.
  final String? hook;
  final GText? why;
  final GText? think;

  /// Al tocar un trozo inocente, este texto en lugar de `innocent`.
  final GText? reply;

  /// Texto de unión: no se toca.
  final bool plain;

  bool get tappable => !plain;
}

class HooksMessage {
  const HooksMessage(this.line, this.spans);

  /// `<escena>/<línea>` del guion.
  final String line;
  final List<HooksSpan> spans;
}

/// `compare` (ronda 1): los pensamientos de cada campo del comprobante.
class HooksCompare {
  const HooksCompare({
    required this.receipt,
    this.card = const [],
    this.time,
    this.op,
    this.name,
    this.same,
    this.done,
    this.exit,
  });

  /// `<escena>/<línea>` de la línea con `receipt.compare: true`.
  final String receipt;
  final List<GText> card;
  final GText? time, op, name, same, done, exit;
}

class HooksChoice {
  const HooksChoice(this.text, {this.think = const [], this.set = const {}, this.correct = false, this.browse});

  final GText text;
  final List<GText> think;
  final Map<String, int> set;
  final bool correct;

  /// Abre esa página de Balsa (con casillas).
  final String? browse;
}

class HooksSpec {
  const HooksSpec({
    required this.chatApp,
    required this.chatName,
    required this.need,
    required this.messages,
    required this.choices,
    required this.markAgent,
    this.intro,
    this.next,
    this.stripCompare,
    this.stripChoose,
    this.innocent,
    this.reached,
    this.compare,
    this.hintMark = const [],
    this.hintCompare,
    this.hintChoose,
  });

  final String chatApp;
  final String chatName;
  final GText? intro;
  final GText? next;

  /// La franja de arriba en Comparar y en Decidir (`labels.compare`, `labels.choose`).
  final GText? stripCompare;
  final GText? stripChoose;
  final int need;
  final GText? innocent;
  final List<HooksMessage> messages;
  final GText? reached;
  final HooksCompare? compare;
  final List<HooksChoice> choices;

  /// El contacto que queda con el anzuelo al terminar (script.md §2.16).
  final String markAgent;
  final List<GText> hintMark;
  final GText? hintCompare;
  final GText? hintChoose;

  static List<GText> _texts(Object? raw) => switch (raw) {
    null => const [],
    final List l => [for (final x in l) gtextOf(x)!],
    _ => [gtextOf(raw)!],
  };

  static HooksSpec parse(Map m) {
    final chat = (m['chat'] as Map?) ?? const {};
    final labels = (m['labels'] as Map?) ?? const {};
    final hints = (m['hints'] as Map?) ?? const {};
    final cmp = m['compare'] as Map?;
    return HooksSpec(
      chatApp: '${chat['app'] ?? 'teveotodus'}',
      chatName: '${chat['name'] ?? ''}',
      intro: gtextOf(labels['intro']),
      next: gtextOf(labels['next']),
      stripCompare: gtextOf(labels['compare']),
      stripChoose: gtextOf(labels['choose']),
      need: (m['need'] as num?)?.toInt() ?? 1,
      innocent: gtextOf(m['innocent']),
      reached: gtextOf(m['reached']),
      messages: [
        for (final x in ((m['messages'] as List?) ?? const []).cast<Map>())
          HooksMessage('${x['line']}', [
            for (final s in ((x['spans'] as List?) ?? const []).cast<Map>())
              HooksSpan(
                gtextOf(s['text']) ?? const GText.plain(''),
                hook: s['hook']?.toString(),
                why: gtextOf(s['why']),
                think: gtextOf(s['think']),
                reply: gtextOf(s['reply']),
                plain: s['plain'] == true,
              ),
          ]),
      ],
      compare: cmp == null
          ? null
          : HooksCompare(
              receipt: '${cmp['receipt']}',
              card: _texts(cmp['card']),
              time: gtextOf(cmp['time']),
              op: gtextOf(cmp['op']),
              name: gtextOf(cmp['name']),
              same: gtextOf(cmp['same']),
              done: gtextOf(cmp['done']),
              exit: gtextOf(cmp['exit']),
            ),
      choices: [
        for (final c in ((m['choices'] as List?) ?? const []).cast<Map>())
          HooksChoice(
            gtextOf(c['text']) ?? const GText.plain(''),
            think: _texts(c['think']),
            set: {for (final e in ((c['set'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt()},
            correct: c['correct'] == true,
            browse: c['browse']?.toString(),
          ),
      ],
      markAgent: '${m['mark_agent'] ?? chat['name'] ?? ''}',
      hintMark: _texts(hints['mark']),
      hintCompare: gtextOf(hints['compare']),
      hintChoose: gtextOf(hints['choose']),
    );
  }
}

enum HooksStage { mark, compare, choose, done }

/// Campos del comprobante que se tocan en Comparar.
enum CompareField { card, time, op, name, amount, bank, date }

/// La partida de una ronda. Se rehace con [replay] a partir de las acciones guardadas.
class HooksGame {
  HooksGame(this.spec, {this.pageThink = const {}});

  final HooksSpec spec;

  /// Los pensamientos de las casillas de cada página de `browse` (url → textos).
  final Map<String, List<GText>> pageThink;

  /// Acciones: `s<mensaje>.<trozo>`, `next`, `open`, `cmp`, `c:<campo>`, `close`, `o<i>`, `field`,
  /// `back`, `tap`.
  final List<String> log = [];

  HooksStage stage = HooksStage.mark;

  /// Trozos marcados como anzuelo (`mensaje.trozo`), en orden.
  final List<String> marked = [];

  /// Pensamientos del jugador por leer (el primero se ve).
  final List<GText> thoughts = [];

  /// La foto del comprobante está abierta (con o sin Comparar).
  bool receiptOpen = false;
  bool comparing = false;
  final Set<CompareField> touched = {};
  bool _doneShown = false;

  /// La página de Balsa abierta por una opción con `browse`.
  String? browsing;

  /// Variables que se aplican al terminar (las `set` de las opciones).
  final Map<String, int> vars = {};

  /// Cuántos trozos se tocaron sin ser anzuelo (para la pista).
  int innocentTaps = 0;

  bool get finished => stage == HooksStage.done && thoughts.isEmpty;

  int get hookCount => marked.length;

  bool get canNext => stage == HooksStage.mark && hookCount >= spec.need && thoughts.isEmpty;

  bool isMarked(int msg, int span) => marked.contains('$msg.$span');

  /// La pista de lo que toca ahora.
  GText? get hint {
    if (thoughts.isNotEmpty) return null;
    switch (stage) {
      case HooksStage.mark:
        if (spec.hintMark.isEmpty) return null;
        return spec.hintMark[hookCount.clamp(0, spec.hintMark.length - 1)];
      case HooksStage.compare:
        return spec.hintCompare;
      case HooksStage.choose:
        return browsing != null ? null : spec.hintChoose;
      case HooksStage.done:
        return null;
    }
  }

  /// Un toque cierra el pensamiento en pantalla.
  void tap() {
    if (thoughts.isEmpty) return;
    log.add('tap');
    thoughts.removeAt(0);
  }

  /// Toque en el trozo [span] del mensaje [msg].
  void tapSpan(int msg, int span) {
    if (stage != HooksStage.mark || thoughts.isNotEmpty) return;
    if (msg < 0 || msg >= spec.messages.length) return;
    final spans = spec.messages[msg].spans;
    if (span < 0 || span >= spans.length) return;
    final s = spans[span];
    if (s.plain) return;
    log.add('s$msg.$span');
    if (s.hook != null) {
      if (isMarked(msg, span)) return;
      marked.add('$msg.$span');
      if (s.think != null) thoughts.add(s.think!);
      return;
    }
    innocentTaps++;
    final t = s.reply ?? spec.innocent;
    if (t != null) thoughts.add(t);
  }

  /// **Seguir**, con los anzuelos que pide `need`.
  void next() {
    if (!canNext) return;
    log.add('next');
    if (spec.reached != null) thoughts.add(spec.reached!);
    stage = spec.compare != null ? HooksStage.compare : HooksStage.choose;
  }

  /// Abre la foto del comprobante (solo en Comparar).
  void openReceipt() {
    if (stage != HooksStage.compare || thoughts.isNotEmpty || receiptOpen) return;
    log.add('open');
    receiptOpen = true;
  }

  /// **Comparar con mi Historial**.
  void startCompare() {
    if (!receiptOpen || comparing) return;
    log.add('cmp');
    comparing = true;
  }

  bool get compareDone =>
      touched.contains(CompareField.card) && touched.contains(CompareField.time) && touched.contains(CompareField.op);

  /// Toque en un campo del comprobante, en Comparar.
  void touch(CompareField f) {
    final c = spec.compare;
    if (!comparing || c == null || thoughts.isNotEmpty) return;
    log.add('c:${f.name}');
    final first = touched.add(f);
    switch (f) {
      case CompareField.card:
        thoughts.addAll(c.card);
      case CompareField.time:
        if (c.time != null) thoughts.add(c.time!);
      case CompareField.op:
        if (c.op != null) thoughts.add(c.op!);
      case CompareField.name:
        if (c.name != null) thoughts.add(c.name!);
      case CompareField.amount || CompareField.bank || CompareField.date:
        if (c.same != null) thoughts.add(c.same!);
    }
    if (first && compareDone && !_doneShown) {
      _doneShown = true;
      if (c.done != null) thoughts.add(c.done!);
    }
  }

  /// Cierra la foto (o la vista Comparar). Con Comparar hecho, sale `exit` y toca decidir.
  void close() {
    if (!receiptOpen || thoughts.isNotEmpty) return;
    log.add('close');
    receiptOpen = false;
    comparing = false;
    if (compareDone && stage == HooksStage.compare) {
      final exit = spec.compare?.exit;
      if (exit != null) thoughts.add(exit);
      stage = HooksStage.choose;
    }
  }

  /// Una opción de Decidir.
  void choose(int i) {
    if (stage != HooksStage.choose || thoughts.isNotEmpty || browsing != null) return;
    if (i < 0 || i >= spec.choices.length) return;
    log.add('o$i');
    final c = spec.choices[i];
    if (c.browse != null) {
      browsing = c.browse;
      _pendingSet = c.set;
      return;
    }
    vars.addAll(c.set);
    thoughts.addAll(c.think);
    if (c.correct) stage = HooksStage.done;
  }

  Map<String, int> _pendingSet = const {};

  /// Toque en una casilla de la página abierta: salen sus pensamientos y Balsa se cierra.
  void tapField() {
    final url = browsing;
    if (url == null || thoughts.isNotEmpty) return;
    log.add('field');
    thoughts.addAll(pageThink[url] ?? const []);
    vars.addAll(_pendingSet);
    _pendingSet = const {};
    browsing = null;
  }

  /// Atrás en la página: se cierra sin más (como la casilla, aplica `set`: ya entró a mirar).
  void closePage() {
    if (browsing == null) return;
    log.add('back');
    vars.addAll(_pendingSet);
    _pendingSet = const {};
    browsing = null;
  }

  static HooksGame replay(HooksSpec spec, List<String> actions, {Map<String, List<GText>> pageThink = const {}}) {
    final g = HooksGame(spec, pageThink: pageThink);
    for (final a in actions) {
      if (a.startsWith('s')) {
        final p = a.substring(1).split('.');
        if (p.length == 2) g.tapSpan(int.tryParse(p[0]) ?? -1, int.tryParse(p[1]) ?? -1);
      } else if (a.startsWith('c:')) {
        final f = CompareField.values.where((x) => x.name == a.substring(2)).firstOrNull;
        if (f != null) g.touch(f);
      } else if (a.startsWith('o')) {
        g.choose(int.tryParse(a.substring(1)) ?? -1);
      } else {
        switch (a) {
          case 'tap':
            g.tap();
          case 'next':
            g.next();
          case 'open':
            g.openReceipt();
          case 'cmp':
            g.startCompare();
          case 'close':
            g.close();
          case 'field':
            g.tapField();
          case 'back':
            g.closePage();
        }
      }
    }
    return g;
  }
}

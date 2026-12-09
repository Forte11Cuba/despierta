// La imprenta y la subasta (script.md §12.4, specs/01-melting-money.md §6): datos del guion y
// avance por pasos. **Nada se calcula aquí:** cada paso trae sus cifras escritas (bolsillos,
// precio, ganadores) y el motor solo las enseña. Que cuadren lo comprueba `tools/lint-content`.
// Dart puro; la interfaz está en auction_view.dart.

import '../../engine/model.dart';

/// Una tarjeta de bolsillo (`bidders`). La del jugador no tiene `name`: usa `labels.you`.
class AuctionBidder {
  const AuctionBidder(this.id, {this.name, this.player = false});

  final String id;
  final GText? name;
  final bool player;
}

/// Cifras que cambian en un paso: solo las que se escriben.
class AuctionNumbers {
  const AuctionNumbers({this.goods, this.price, this.pocket = const {}, this.bag});

  final int? goods;
  final int? price;
  final Map<String, int> pocket;
  final int? bag;

  static AuctionNumbers parse(Map? m) {
    if (m == null) return const AuctionNumbers();
    return AuctionNumbers(
      goods: (m['goods'] as num?)?.toInt(),
      price: (m['price'] as num?)?.toInt(),
      pocket: {for (final e in ((m['pocket'] as Map?) ?? {}).entries) '${e.key}': (e.value as num).toInt()},
      bag: (m['bag'] as num?)?.toInt(),
    );
  }
}

enum AuctionStepKind { say, predict, print, auction, verdict, news, buy, finish }

class AuctionOption {
  const AuctionOption(this.text, {this.correct = false, this.rope});

  final GText text;
  final bool correct;

  /// `view: rope`: la cuerda fantasma de esta opción (`down`, `same` o `up`).
  final String? rope;
}

/// `remember` de una subasta (script.md §12.4.1): la cifra de antes, tachada junto al fajo.
class AuctionRemember {
  const AuctionRemember(this.bidder, this.amount, this.text);

  final String bidder;
  final int amount;
  final GText text;
}

class AuctionStep {
  const AuctionStep(
    this.kind, {
    this.text,
    this.numbers = const AuctionNumbers(),
    this.options = const [],
    this.right,
    this.wrong,
    this.bidders,
    this.winners = const [],
    this.remember,
  });

  final AuctionStepKind kind;

  /// `say`, `predict.text`, `auction.text`, `news.text`, `buy.text`.
  final GText? text;
  final AuctionNumbers numbers;
  final List<AuctionOption> options;

  /// `verdict`.
  final GText? right;
  final GText? wrong;

  /// `auction.bidders`: quién puja. Null: todos.
  final List<String>? bidders;

  /// `auction.winners`.
  final List<String> winners;

  /// `auction.remember`.
  final AuctionRemember? remember;

  /// Espera un botón (con su pista); `say`, `verdict` y `news` avanzan con un toque.
  bool get waitsButton => const {
    AuctionStepKind.predict,
    AuctionStepKind.print,
    AuctionStepKind.auction,
    AuctionStepKind.buy,
    AuctionStepKind.finish,
  }.contains(kind);

  static AuctionStep parse(Map m) {
    final key = m.keys.single as String;
    final kind = AuctionStepKind.values.byName(key);
    final v = m[key];
    switch (kind) {
      case AuctionStepKind.say:
        return AuctionStep(kind, text: gtextOf(v));
      case AuctionStepKind.predict:
        final p = v as Map;
        return AuctionStep(
          kind,
          text: gtextOf(p['text']),
          options: [
            for (final o in (p['options'] as List).cast<Map>())
              AuctionOption(
                gtextOf(o['text'])!,
                correct: (o['correct'] as bool?) ?? false,
                rope: o['rope']?.toString(),
              ),
          ],
        );
      case AuctionStepKind.verdict:
        final p = v as Map;
        return AuctionStep(kind, right: gtextOf(p['right']), wrong: gtextOf(p['wrong']));
      case AuctionStepKind.finish:
        return const AuctionStep(AuctionStepKind.finish);
      case AuctionStepKind.auction:
        final p = v as Map;
        return AuctionStep(
          kind,
          text: gtextOf(p['text']),
          numbers: AuctionNumbers(price: (p['price'] as num).toInt()),
          bidders: (p['bidders'] as List?)?.map((e) => '$e').toList(),
          winners: [for (final w in (p['winners'] as List)) '$w'],
          remember: p['remember'] == null
              ? null
              : AuctionRemember(
                  '${(p['remember'] as Map)['bidder']}',
                  ((p['remember'] as Map)['amount'] as num).toInt(),
                  gtextOf((p['remember'] as Map)['text'])!,
                ),
        );
      case AuctionStepKind.print || AuctionStepKind.news || AuctionStepKind.buy:
        final p = v as Map;
        return AuctionStep(kind, text: gtextOf(p['text']), numbers: AuctionNumbers.parse(p));
    }
  }
}

class AuctionPhase {
  const AuctionPhase({required this.id, this.title, required this.start, required this.steps});

  final String id;
  final GText? title;
  final AuctionNumbers start;
  final List<AuctionStep> steps;
}

class AuctionSpec {
  const AuctionSpec({
    required this.labels,
    required this.one,
    required this.many,
    required this.bidders,
    required this.hints,
    required this.phases,
    this.view = 'cards',
    this.stall,
  });

  /// `cards` (tarjetas) o `rope` ("la raya del precio", script.md §12.4.1).
  final String view;

  /// `images.stall`: fondo de la placita (IMG-NNN).
  final String? stall;

  /// `goods`, `price`, `pocket`, `money`, `you`, `won`, `lost`, `bag`, `print`, `bid`, `watch`,
  /// `buy`, `finish`.
  final Map<String, GText> labels;

  /// `item.one` / `item.many`.
  final GText one;
  final GText many;
  final List<AuctionBidder> bidders;

  /// `predict`, `print`, `bid`, `watch`, `buy`, `finish`.
  final Map<String, GText> hints;
  final List<AuctionPhase> phases;

  AuctionBidder get player => bidders.firstWhere((b) => b.player);

  static AuctionSpec parse(Map m) {
    final item = m['item'] as Map;
    return AuctionSpec(
      labels: {for (final e in ((m['labels'] as Map?) ?? {}).entries) '${e.key}': gtextOf(e.value)!},
      one: gtextOf(item['one'])!,
      many: gtextOf(item['many'])!,
      bidders: [
        for (final b in (m['bidders'] as List).cast<Map>())
          AuctionBidder('${b['id']}', name: gtextOf(b['name']), player: b['player'] == true),
      ],
      hints: {for (final e in ((m['hints'] as Map?) ?? {}).entries) '${e.key}': gtextOf(e.value)!},
      phases: [
        for (final ph in (m['phases'] as List).cast<Map>())
          AuctionPhase(
            id: '${ph['id']}',
            title: gtextOf(ph['title']),
            start: AuctionNumbers.parse(ph['start'] as Map?),
            steps: [for (final st in (ph['steps'] as List).cast<Map>()) AuctionStep.parse(st)],
          ),
      ],
      view: '${m['view'] ?? 'cards'}',
      stall: (m['images'] as Map?)?['stall']?.toString(),
    );
  }
}

/// Resultado a la vista de la última subasta: quién pujó y quién se lleva uno.
class AuctionResult {
  const AuctionResult({required this.bidders, required this.winners});

  final Set<String> bidders;
  final Set<String> winners;
}

/// Estado a la vista y avance por pasos. No se puede perder: solo se avanza.
class AuctionGame {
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
        case 'choose':
          choose(int.parse(parts[1]));
        case 'print':
          print();
        case 'auction':
          auction();
        case 'buy':
          buy();
        case 'finish':
          finish();
      }
    }
  }

  AuctionGame(this.spec) {
    _enterPhase(0);
  }

  final AuctionSpec spec;

  int phase = 0;

  /// Paso en curso de la fase. Igual a `steps.length`: fase terminada, un toque pasa a la siguiente.
  int step = 0;
  bool finished = false;

  int goods = 0;
  int price = 0;

  /// Precio antes del último cambio (se tacha, con flecha). Null si no ha cambiado en la fase.
  int? previousPrice;

  Map<String, int> pocket = {};

  /// Bolsillos antes del último cambio (el número viejo se tacha).
  Map<String, int> previousPocket = {};

  /// Pollos en la jaba del jugador.
  int bag = 0;

  /// La última subasta, mientras sus pujas siguen a la vista (hasta que cambia un bolsillo).
  AuctionResult? result;

  /// Tras **Pujar**, **Mirar la subasta** o **Ir a la placita**, su texto sigue a la vista con el
  /// resultado y se avanza con un toque.
  bool showingResult = false;

  /// Opción elegida en la predicción (índice), si ya se eligió.
  int? predicted;

  /// Cuántas veces se imprimió en la fase (para el dibujo de la imprenta).
  int prints = 0;

  bool _predictedCorrect = false;

  AuctionPhase get currentPhase => spec.phases[phase];
  AuctionStep? get current => step < currentPhase.steps.length ? currentPhase.steps[step] : null;

  /// El botón que espera el paso en curso, o null si avanza con un toque.
  AuctionStepKind? get waitingButton {
    final s = current;
    if (showingResult || s == null || !s.waitsButton) return null;
    return s.kind;
  }

  /// En el paso `auction` en curso, ¿puja el jugador? (si no, el botón es **Mirar la subasta**).
  bool get playerBids {
    final s = current;
    if (s?.kind != AuctionStepKind.auction) return false;
    return s!.bidders == null || s.bidders!.contains(spec.player.id);
  }

  /// Espera un toque genérico (texto que se lee, resultado a la vista o fin de fase).
  bool get waitsTap =>
      !finished && (showingResult || (current == null ? phase + 1 < spec.phases.length : !current!.waitsButton));

  void _enterPhase(int i) {
    phase = i;
    step = 0;
    goods = 0;
    price = 0;
    previousPrice = null;
    pocket = {};
    previousPocket = {};
    bag = 0;
    result = null;
    prints = 0;
    final s = spec.phases[i].start;
    goods = s.goods ?? 0;
    price = s.price ?? 0;
    pocket = Map.of(s.pocket);
    bag = s.bag ?? 0;
    _arrive();
  }

  /// Aplica las cifras escritas del paso. Un bolsillo que cambia borra las pujas de la vista.
  void _apply(AuctionNumbers n) {
    if (n.goods != null) goods = n.goods!;
    if (n.price != null && n.price != price) {
      previousPrice = price;
      price = n.price!;
    }
    if (n.pocket.isNotEmpty) {
      previousPocket = {
        for (final e in n.pocket.entries)
          if (pocket[e.key] != e.value && pocket.containsKey(e.key)) e.key: pocket[e.key]!,
      };
      pocket = {...pocket, ...n.pocket};
      result = null;
    }
    if (n.bag != null) bag = n.bag!;
  }

  void _next() {
    step++;
    _arrive();
  }

  /// Una noticia se aplica al llegar: el recuadro y el cambio se ven a la vez.
  void _arrive() {
    final s = current;
    if (s?.kind == AuctionStepKind.news) _apply(s!.numbers);
  }

  /// Toque genérico: lee el texto en curso, cierra un resultado o pasa a la fase siguiente.
  void tap() {
    log.add('tap');
    if (!waitsTap) return;
    if (showingResult) {
      showingResult = false;
      _next();
      return;
    }
    if (current == null) {
      _enterPhase(phase + 1);
      return;
    }
    _next();
  }

  void choose(int option) {
    log.add('choose:$option');
    final s = current;
    if (waitingButton != AuctionStepKind.predict || option < 0 || option >= s!.options.length) return;
    predicted = option;
    _predictedCorrect = s.options[option].correct;
    _next();
  }

  void print() {
    log.add('print');
    final s = current;
    if (waitingButton != AuctionStepKind.print) return;
    _apply(s!.numbers);
    prints++;
    _next();
  }

  /// **Pujar** o **Mirar la subasta**: enseña las pujas, el precio y quién se lleva uno.
  /// No descuenta pesos ni pollos (script.md §12.4).
  void auction() {
    log.add('auction');
    final s = current;
    if (waitingButton != AuctionStepKind.auction) return;
    previousPocket = {};
    result = AuctionResult(
      bidders: (s!.bidders ?? [for (final b in spec.bidders) b.id]).toSet(),
      winners: s.winners.toSet(),
    );
    _apply(s.numbers);
    showingResult = true;
  }

  /// **Ir a la placita**: el jugador compra sin subasta. Las cifras que quedan vienen escritas.
  void buy() {
    log.add('buy');
    final s = current;
    if (waitingButton != AuctionStepKind.buy) return;
    _apply(s!.numbers);
    if (s.text != null) {
      showingResult = true;
    } else {
      _next();
    }
  }

  void finish() {
    log.add('finish');
    if (waitingButton != AuctionStepKind.finish) return;
    finished = true;
  }

  /// Texto de `verdict` según la predicción.
  GText? verdict(AuctionStep s) => _predictedCorrect ? s.right : s.wrong;
}

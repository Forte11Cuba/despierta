// "La ruta" (script.md §12.9, specs/04-the-lightning.md §6): el barrio a bolígrafo, casas con
// canales (un tubo con un cubo en cada punta) y el agua de cada lado. El jugador traza una ruta
// casa a casa y paga; el agua cruza tramo a tramo y, si en un tramo no hay agua bastante, vuelve
// tramo a tramo a quien paga. Nivel `receive`: el cobro no cabe hasta que el jugador paga primero
// y hace hueco. Si un tramo aguanta lo decide el motor mirando el agua; las cifras escritas del
// guion (`hops`, `valid`, `fails_at`) las comprueba `tools/lint-content`. Sin comisiones en el
// capítulo 4 (`fees` se lee y se aplica, para niveles posteriores). No se pierde nunca. Dart puro.

import '../../engine/model.dart';
import '../ledger/ledger_game.dart' show LedgerSay;

class RouteNode {
  const RouteNode(this.id, {this.name, this.player = false, this.sign, this.icon, this.big = false, this.edge = false});

  final String id;
  final GText? name;
  final bool player;
  final String? sign;
  final String? icon;
  final bool big;
  final bool edge;
}

/// Clave de un canal: sus dos casas en orden.
String channelKey(String a, String b) => a.compareTo(b) < 0 ? '$a|$b' : '$b|$a';

class RouteChannel {
  const RouteChannel(this.a, this.b, this.water);

  final String a;
  final String b;
  final Map<String, int> water;

  String get key => channelKey(a, b);
}

class RouteOption {
  const RouteOption(this.path, this.text);

  final List<String> path;
  final GText text;
}

class RouteLevel {
  const RouteLevel({
    required this.id,
    this.title,
    this.say = const [],
    required this.channels,
    required this.from,
    required this.to,
    required this.amount,
    this.fees = const {},
    required this.routes,
    this.after = const [],
    this.hint,
    this.receive = false,
    this.makeRoomSay = const [],
    this.makeRoomTo,
    this.makeRoomAmount = 0,
    this.retryText,
  });

  final String id;
  final GText? title;
  final List<LedgerSay> say;
  final List<RouteChannel> channels;
  final String from;
  final String to;
  final int amount;
  final Map<String, int> fees;
  final List<RouteOption> routes;
  final List<LedgerSay> after;
  final GText? hint;
  final bool receive;
  final List<LedgerSay> makeRoomSay;
  final String? makeRoomTo;
  final int makeRoomAmount;
  final GText? retryText;

  static List<LedgerSay> _says(Object? raw) => [
    for (final s in ((raw as List?) ?? const []).cast<Map>()) LedgerSay.parse(s),
  ];

  static RouteLevel parse(Map m) {
    final pay = m['payment'] as Map;
    final mr = m['make_room'] as Map?;
    return RouteLevel(
      id: '${m['id']}',
      title: gtextOf(m['title']),
      say: _says(m['say']),
      channels: [
        for (final c in (m['channels'] as List).cast<Map>())
          RouteChannel('${(c['nodes'] as List)[0]}', '${(c['nodes'] as List)[1]}', {
            for (final e in (c['water'] as Map).entries) '${e.key}': (e.value as num).toInt(),
          }),
      ],
      from: '${pay['from']}',
      to: '${pay['to']}',
      amount: (pay['amount'] as num).toInt(),
      fees: {for (final e in ((m['fees'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt()},
      routes: [
        for (final r in (m['routes'] as List).cast<Map>())
          RouteOption([for (final n in r['path'] as List) '$n'], gtextOf(r['text'])!),
      ],
      after: _says(m['after']),
      hint: gtextOf(m['hint']),
      receive: m['mode'] == 'receive',
      makeRoomSay: _says(mr?['say']),
      makeRoomTo: (mr?['payment'] as Map?)?['to']?.toString(),
      makeRoomAmount: ((mr?['payment'] as Map?)?['amount'] as num?)?.toInt() ?? 0,
      retryText: gtextOf((m['retry'] as Map?)?['text']),
    );
  }
}

class RouteSpec {
  const RouteSpec({required this.labels, required this.nodes, required this.levels, this.finish});

  final Map<String, GText> labels;
  final List<RouteNode> nodes;
  final List<RouteLevel> levels;
  final LedgerSay? finish;

  String get player => nodes.firstWhere((n) => n.player).id;

  static RouteSpec parse(Map m) => RouteSpec(
    labels: {for (final e in (m['labels'] as Map).entries) '${e.key}': gtextOf(e.value)!},
    nodes: [
      for (final n in (m['nodes'] as List).cast<Map>())
        RouteNode(
          '${n['id']}',
          name: gtextOf(n['name']),
          player: n['player'] == true,
          sign: n['sign']?.toString(),
          icon: n['icon']?.toString(),
          big: n['big'] == true,
          edge: n['edge'] == true,
        ),
    ],
    levels: [for (final l in (m['levels'] as List).cast<Map>()) RouteLevel.parse(l)],
    finish: m['finish'] == null ? null : LedgerSay.parse(m['finish'] as Map),
  );
}

/// Qué espera la partida ahora.
enum RoutePhase {
  /// Globos: un toque pasa al siguiente.
  talk,

  /// Trazar la ruta y **Pagar** (también para hacer hueco en el nivel `receive`).
  pay,

  /// **Recibir** (nivel `receive`: el primer intento y, con hueco, el segundo).
  receive,

  /// El agua corre (lo anima la interfaz con [RouteGame.step]).
  flowing,

  /// **Siguiente**.
  next,

  /// **Terminar**.
  finish,

  done,
}

/// Un pago en marcha: la ruta, el agua de cada tramo y el primer tramo que no aguanta (1 = el
/// primero; null: aguanta entero).
class RouteFlow {
  RouteFlow(this.path, this.hops, this.failsAt, {required this.kind});

  final List<String> path;
  final List<int> hops;
  final int? failsAt;

  /// `pay`, `makeRoom`, `receive` o `retry`.
  final String kind;

  /// Tramos con el agua ya cruzada (0..hops.length).
  int crossed = 0;

  /// Volviendo hacia quien paga.
  bool returning = false;

  bool get ok => failsAt == null;
}

class RouteGame {
  RouteGame(this.spec) {
    _startLevel(0);
  }

  final RouteSpec spec;
  int level = 0;
  RoutePhase phase = RoutePhase.talk;

  /// Agua de cada canal del nivel: clave → casa → litros.
  final Map<String, Map<String, int>> water = {};

  /// Globos por mostrar; el primero está a la vista.
  final List<LedgerSay> talk = [];
  RoutePhase _afterTalk = RoutePhase.pay;

  /// La ruta tocada hasta ahora.
  final List<String> path = [];

  /// La última ruta que funcionó (en naranja) y el tramo marcado en gris (1 = el primero).
  List<String>? lit;
  int? greyHop;
  RouteFlow? flow;

  /// Nivel `receive`: ya se hizo hueco (el siguiente **Recibir** cruza).
  bool roomMade = false;

  /// Niveles terminados (para retomar a mitad).
  final List<String> log = [];

  RouteLevel get current => spec.levels[level];

  /// Quién paga y quién cobra en lo que se traza ahora.
  String get payFrom => current.receive ? spec.player : current.from;
  String get payTo => current.receive ? current.makeRoomTo! : current.to;
  int get payAmount => current.receive ? current.makeRoomAmount : current.amount;

  void _startLevel(int i) {
    level = i;
    water
      ..clear()
      ..addAll({for (final c in current.channels) c.key: Map.of(c.water)});
    path.clear();
    lit = null;
    greyHop = null;
    flow = null;
    roomMade = false;
    _say(current.say, current.receive ? RoutePhase.receive : RoutePhase.pay);
  }

  void _say(List<LedgerSay> says, RoutePhase then) {
    talk
      ..clear()
      ..addAll(says);
    _afterTalk = then;
    phase = talk.isEmpty ? then : RoutePhase.talk;
  }

  /// Hay canal entre [a] y [b] en este nivel.
  bool linked(String a, String b) => water.containsKey(channelKey(a, b));

  /// Casas que salen en este nivel (las de sus canales).
  Set<String> get nodesInLevel => {
    for (final c in current.channels) ...[c.a, c.b],
  };

  /// Un toque en el papel: pasa un globo.
  void tap() {
    if (phase != RoutePhase.talk) return;
    if (talk.isNotEmpty) talk.removeAt(0);
    if (talk.isEmpty) phase = _afterTalk;
  }

  /// Tocar una casa al trazar. Devuelve si entró en la ruta.
  bool touch(String id) {
    if (phase != RoutePhase.pay) return false;
    if (path.isEmpty) {
      if (id != payFrom) return false;
      path.add(id);
      return true;
    }
    if (path.contains(id) || !linked(path.last, id)) return false;
    path.add(id);
    lit = null;
    greyHop = null;
    return true;
  }

  void clear() {
    if (phase != RoutePhase.pay) return;
    path.clear();
    lit = null;
    greyHop = null;
  }

  bool get canPay => phase == RoutePhase.pay && path.length >= 2 && path.last == payTo;

  /// Agua de cada tramo: el último lleva el importe; cada anterior, lo del siguiente más la
  /// comisión de la casa entre los dos.
  List<int> hopsFor(List<String> p, int amount) {
    final hops = [amount];
    for (var k = p.length - 2; k > 0; k--) {
      hops.insert(0, hops.first + (current.fees[p[k]] ?? 0));
    }
    return hops;
  }

  int? _firstFail(List<String> p, List<int> hops) {
    for (var k = 0; k < p.length - 1; k++) {
      if ((water[channelKey(p[k], p[k + 1])]?[p[k]] ?? 0) < hops[k]) return k + 1;
    }
    return null;
  }

  RouteFlow _flow(List<String> p, int amount, String kind) {
    final hops = hopsFor(p, amount);
    final f = RouteFlow(List.of(p), hops, _firstFail(p, hops), kind: kind);
    flow = f;
    phase = RoutePhase.flowing;
    lit = null;
    greyHop = null;
    return f;
  }

  /// **Pagar** con la ruta trazada.
  RouteFlow? pay() {
    if (!canPay) return null;
    return _flow(path, payAmount, current.receive ? 'makeRoom' : 'pay');
  }

  /// **Recibir** (nivel `receive`): se prueba la ruta escrita.
  RouteFlow? receive() {
    if (phase != RoutePhase.receive) return null;
    return _flow(current.routes.first.path, current.amount, roomMade ? 'retry' : 'receive');
  }

  /// Un paso del agua (la interfaz lo llama cada pocos cientos de ms, o seguido sin animaciones).
  /// Devuelve false cuando el pago terminó.
  bool step() {
    final f = flow;
    if (f == null) return false;
    if (!f.returning) {
      final k = f.crossed;
      if (k < f.hops.length && (f.failsAt == null || k + 1 < f.failsAt!)) {
        _move(f.path[k], f.path[k + 1], f.hops[k]);
        f.crossed++;
        return true;
      }
      if (f.ok) {
        _done(f);
        return false;
      }
      greyHop = f.failsAt;
      f.returning = true;
      return true;
    }
    if (f.crossed > 0) {
      f.crossed--;
      final k = f.crossed;
      _move(f.path[k + 1], f.path[k], f.hops[k]);
      return true;
    }
    _done(f);
    return false;
  }

  void _move(String a, String b, int amount) {
    final w = water[channelKey(a, b)]!;
    w[a] = (w[a] ?? 0) - amount;
    w[b] = (w[b] ?? 0) + amount;
  }

  /// Hace todos los pasos de golpe (sin animaciones y en los tests).
  void runFlow() {
    while (step()) {}
  }

  GText? _routeText(List<String> p) {
    for (final r in current.routes) {
      if (r.path.length == p.length && List.generate(p.length, (i) => r.path[i] == p[i]).every((x) => x)) {
        return r.text;
      }
    }
    return null;
  }

  void _done(RouteFlow f) {
    flow = null;
    final speaker =
        current.say.firstOrNull?.name ??
        spec.nodes.where((n) => !n.player && n.sign != null).firstOrNull?.id ??
        spec.player;
    LedgerSay say(GText? t) => LedgerSay(speaker, t ?? const GText.plain(''));
    switch (f.kind) {
      case 'pay':
        if (f.ok) {
          lit = f.path;
          _say([if (_routeText(f.path) != null) say(_routeText(f.path)), ...current.after], RoutePhase.next);
        } else {
          path.clear();
          _say([if (_routeText(f.path) != null) say(_routeText(f.path))], RoutePhase.pay);
        }
      case 'receive':
        _say([say(_routeText(f.path)), ...current.makeRoomSay], RoutePhase.pay);
      case 'makeRoom':
        if (f.ok) {
          lit = f.path;
          roomMade = true;
          path.clear();
          phase = RoutePhase.receive;
        } else {
          path.clear();
          phase = RoutePhase.pay;
        }
      case 'retry':
        lit = f.path;
        _say([say(current.retryText), ...current.after], RoutePhase.next);
    }
  }

  /// **Siguiente** (o, en el último nivel, el globo final y **Terminar**).
  void next() {
    if (phase != RoutePhase.next) return;
    log.add(current.id);
    if (level + 1 < spec.levels.length) {
      _startLevel(level + 1);
    } else {
      path.clear();
      lit = null;
      _say([?spec.finish], RoutePhase.finish);
    }
  }

  void finish() {
    if (phase == RoutePhase.finish) phase = RoutePhase.done;
  }

  /// Retoma en el primer nivel sin terminar.
  void replay(List<String> done) {
    final n = done.where((id) => spec.levels.any((l) => l.id == id)).toSet().length;
    if (n == 0) return;
    log.addAll(done);
    if (n >= spec.levels.length) {
      _startLevel(spec.levels.length - 1);
      _say([?spec.finish], RoutePhase.finish);
    } else {
      _startLevel(n);
    }
  }
}

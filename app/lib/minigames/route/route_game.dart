// "La ruta" (script.md §12.9, specs/04-the-lightning.md §6): el barrio a bolígrafo, casas (nodos)
// unidas por canales (rayas) con dos carriles, uno por dueño, y las gotas de cada uno en el suyo.
// El jugador traza una ruta casa a casa y paga; las gotas cruzan tramo a tramo al carril del otro
// y, si en un tramo no hay bastantes en el carril del que manda, vuelven tramo a tramo a quien
// paga. Nivel `receive`: el cobro no cabe hasta que el jugador paga primero y hace hueco. Nivel
// `split`: el pago no cabe entero por ninguna ruta; tras el primer fallo, el jugador lo manda por
// partes (las gotas esperan en camino) y, cuando está todo, llega todo a la vez.
// Si un tramo aguanta lo decide el motor mirando las gotas; las cifras escritas del guion (`hops`,
// `valid`, `fails_at`, `fits`) las comprueba `tools/lint-content`. Sin comisiones en el capítulo 4
// (`fees` se lee y se aplica, para niveles posteriores). No se pierde nunca. Dart puro.

import '../../engine/model.dart';
import '../ledger/ledger_game.dart' show LedgerSay;

class RouteNode {
  const RouteNode(this.id, {this.name, this.player = false, this.sign, this.icon, this.big = false});

  final String id;
  final GText? name;
  final bool player;
  final String? sign;
  final String? icon;
  final bool big;
}

/// Clave de un canal: sus dos casas en orden.
String channelKey(String a, String b) => a.compareTo(b) < 0 ? '$a|$b' : '$b|$a';

class RouteChannel {
  const RouteChannel(this.a, this.b, this.water);

  final String a;
  final String b;
  final Map<String, int> water;

  String get key => channelKey(a, b);

  /// Capacidad: lo de los dos lados.
  int get capacity => water.values.fold(0, (s, v) => s + v);
}

class RouteOption {
  const RouteOption(this.path, this.text, {this.fits});

  final List<String> path;
  final GText text;

  /// Solo en `split`: lo que cabe por aquí (para el texto y el lint; el motor lo calcula).
  final int? fits;
}

enum RouteMode { pay, receive, split }

/// Una celda de la rejilla del plano: columna 0–8, fila 0–12.
typedef RouteCell = ({int col, int row});

class RouteLevel {
  const RouteLevel({
    required this.id,
    this.title,
    this.say = const [],
    this.layout = const {},
    required this.channels,
    required this.from,
    required this.to,
    required this.amount,
    this.fees = const {},
    required this.routes,
    this.after = const [],
    this.hint,
    this.mode = RouteMode.pay,
    this.makeRoomSay = const [],
    this.makeRoomTo,
    this.makeRoomAmount = 0,
    this.retryText,
    this.splitSay = const [],
    this.splitHeld,
    this.splitFull,
    this.splitDone,
    this.splitHint,
  });

  final String id;
  final GText? title;
  final List<LedgerSay> say;

  /// Dónde va cada casa (solo se dibujan estas).
  final Map<String, RouteCell> layout;
  final List<RouteChannel> channels;
  final String from;
  final String to;
  final int amount;
  final Map<String, int> fees;
  final List<RouteOption> routes;
  final List<LedgerSay> after;
  final GText? hint;
  final RouteMode mode;
  final List<LedgerSay> makeRoomSay;
  final String? makeRoomTo;
  final int makeRoomAmount;
  final GText? retryText;
  final List<LedgerSay> splitSay;
  final GText? splitHeld;
  final GText? splitFull;
  final GText? splitDone;
  final GText? splitHint;

  bool get receive => mode == RouteMode.receive;
  bool get split => mode == RouteMode.split;

  static List<LedgerSay> _says(Object? raw) => [
    for (final s in ((raw as List?) ?? const []).cast<Map>()) LedgerSay.parse(s),
  ];

  static RouteLevel parse(Map m) {
    final pay = m['payment'] as Map;
    final mr = m['make_room'] as Map?;
    final sp = m['split'] as Map?;
    return RouteLevel(
      id: '${m['id']}',
      title: gtextOf(m['title']),
      say: _says(m['say']),
      layout: {
        for (final e in ((m['layout'] as Map?) ?? const {}).entries)
          '${e.key}': (col: ((e.value as List)[0] as num).toInt(), row: ((e.value as List)[1] as num).toInt()),
      },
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
          RouteOption(
            [for (final n in r['path'] as List) '$n'],
            gtextOf(r['text'])!,
            fits: (r['fits'] as num?)?.toInt(),
          ),
      ],
      after: _says(m['after']),
      hint: gtextOf(m['hint']),
      mode: switch (m['mode']) {
        'receive' => RouteMode.receive,
        'split' => RouteMode.split,
        _ => RouteMode.pay,
      },
      makeRoomSay: _says(mr?['say']),
      makeRoomTo: (mr?['payment'] as Map?)?['to']?.toString(),
      makeRoomAmount: ((mr?['payment'] as Map?)?['amount'] as num?)?.toInt() ?? 0,
      retryText: gtextOf((m['retry'] as Map?)?['text']),
      splitSay: _says(sp?['say']),
      splitHeld: gtextOf(sp?['held']),
      splitFull: gtextOf(sp?['full']),
      splitDone: gtextOf(sp?['done']),
      splitHint: gtextOf(sp?['hint']),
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
          // `edge` (obsoleto desde el 10 dic 2026) no se lee: si un guion lo trae, lint-content da error.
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

  /// Trazar la ruta y **Pagar** (también para hacer hueco en el nivel `receive`, y **Mandar** una
  /// parte en el nivel `split`).
  pay,

  /// **Recibir** (nivel `receive`: el primer intento y, con hueco, el segundo).
  receive,

  /// Las gotas corren (lo anima la interfaz con [RouteGame.step]).
  flowing,

  /// **Siguiente**.
  next,

  /// **Terminar**.
  finish,

  done,
}

/// Gotas que se mueven en un paso: de la casa [from] a la casa [to] por su canal. [fromHeld]: salen
/// de las que esperan en camino sobre la raya (no del carril de [from]); [toHeld]: se quedan en
/// camino sobre la raya (no entran en el carril de [to]).
class RouteMove {
  const RouteMove(this.from, this.to, this.n, {this.fromHeld = false, this.toHeld = false});

  final String from;
  final String to;
  final int n;
  final bool fromHeld;
  final bool toHeld;

  @override
  String toString() => 'RouteMove($from→$to $n${fromHeld ? ' held→' : ''}${toHeld ? ' →held' : ''})';
}

/// Un pago en marcha: la ruta, las gotas de cada tramo y el primer tramo que no aguanta (1 = el
/// primero; null: aguanta entero).
class RouteFlow {
  RouteFlow(this.path, this.hops, this.failsAt, {required this.kind, this.landing = const []});

  final List<String> path;
  final List<int> hops;
  final int? failsAt;

  /// `pay`, `makeRoom`, `receive`, `retry` o `land` (nivel `split`: todo lo que espera en camino
  /// entra a la vez).
  final String kind;

  /// Solo en `land`: lo que entra a la vez.
  final List<RouteMove> landing;

  /// Tramos con las gotas ya cruzadas (0..hops.length).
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

  /// Gotas de cada canal del nivel, en el carril de cada casa: clave → casa → gotas.
  final Map<String, Map<String, int>> water = {};

  /// Nivel `split`: gotas que esperan en camino sobre cada canal, por la casa de cuyo carril
  /// salieron: clave → casa que manda → gotas.
  final Map<String, Map<String, int>> held = {};

  /// Globos por mostrar; el primero está a la vista.
  final List<LedgerSay> talk = [];
  RoutePhase _afterTalk = RoutePhase.pay;

  /// El último globo antes de trazar o recibir (la instrucción: "Págame 3. Toca tu casa…"). Se
  /// queda a la vista mientras el jugador traza, para que no tenga que recordarlo; se quita al
  /// pagar o recibir.
  LedgerSay? pinned;

  /// La ruta tocada hasta ahora.
  final List<String> path = [];

  /// Las rutas que funcionaron (en naranja).
  final List<List<String>> litRoutes = [];

  /// El tramo marcado en gris (las dos casas, en el sentido del pago), hasta que se traza de nuevo.
  (String, String)? grey;

  /// El tramo en gris parpadea (nivel `split`, ruta sin sitio).
  bool greyBlink = false;
  RouteFlow? flow;

  /// Nivel `receive`: ya se hizo hueco (el siguiente **Recibir** cruza).
  bool roomMade = false;

  /// Nivel `split`: ya falló el intento entero (el botón pasa a **Mandar** N).
  bool splitOn = false;

  /// Nivel `split`: lo que ya espera en camino hacia quien cobra.
  int sent = 0;

  /// Nivel `split`: la última parte mandada (la interfaz la anima de su carril a la raya).
  List<RouteMove>? lastPart;
  int parts = 0;
  final List<List<String>> _partRoutes = [];

  /// Niveles terminados (para retomar a mitad).
  final List<String> log = [];

  RouteLevel get current => spec.levels[level];

  /// La primera ruta en naranja (o null).
  List<String>? get lit => litRoutes.firstOrNull;

  /// El tramo gris como número de tramo del pago en marcha (1 = el primero).
  int? get greyHop {
    final g = grey, f = flow;
    if (g == null || f == null) return null;
    for (var k = 0; k + 1 < f.path.length; k++) {
      if (f.path[k] == g.$1 && f.path[k + 1] == g.$2) return k + 1;
    }
    return null;
  }

  /// La pista de ahora: en `split`, tras el primer fallo, `split.hint` (si existe).
  GText? get hint => splitOn && current.splitHint != null ? current.splitHint : current.hint;

  /// Quién paga y quién cobra en lo que se traza ahora.
  String get payFrom => current.receive ? spec.player : current.from;
  String get payTo => current.receive ? current.makeRoomTo! : current.to;
  int get payAmount => current.receive ? current.makeRoomAmount : current.amount;

  void _startLevel(int i) {
    level = i;
    water
      ..clear()
      ..addAll({for (final c in current.channels) c.key: Map.of(c.water)});
    held.clear();
    path.clear();
    litRoutes.clear();
    grey = null;
    greyBlink = false;
    flow = null;
    roomMade = false;
    splitOn = false;
    sent = 0;
    parts = 0;
    lastPart = null;
    _partRoutes.clear();
    pinned = null;
    _say(current.say, current.receive ? RoutePhase.receive : RoutePhase.pay);
  }

  void _say(List<LedgerSay> says, RoutePhase then) {
    talk
      ..clear()
      ..addAll(says);
    _afterTalk = then;
    phase = talk.isEmpty ? then : RoutePhase.talk;
    if (then == RoutePhase.pay || then == RoutePhase.receive) {
      if (says.isNotEmpty) pinned = says.last;
    } else {
      pinned = null;
    }
  }

  /// Lo que sigue a los globos de ahora.
  RoutePhase get afterTalk => _afterTalk;

  /// Hay canal entre [a] y [b] en este nivel.
  bool linked(String a, String b) => water.containsKey(channelKey(a, b));

  /// Casas que salen en este nivel: las de su `layout` (o, sin él, las de sus canales).
  Set<String> get nodesInLevel => current.layout.isNotEmpty
      ? current.layout.keys.toSet()
      : {
          for (final c in current.channels) ...[c.a, c.b],
        };

  /// Un toque en el papel: pasa un globo.
  void tap() {
    if (phase != RoutePhase.talk) return;
    if (talk.isNotEmpty) talk.removeAt(0);
    if (talk.isEmpty) phase = _afterTalk;
  }

  /// Tocar una casa al trazar. Devuelve si entró en la ruta.
  ///
  /// Con un globo a la vista, tocar una casa es como tocar el papel: pasa el globo. Si era el
  /// último y toca trazar, el toque cuenta además como el primero de la ruta (el globo acaba de
  /// decir "Toca tu casa…": la persona toca su casa, no el papel). Tocar otra vez la casa de quien
  /// paga empieza la ruta de nuevo.
  bool touch(String id) {
    if (phase == RoutePhase.talk) {
      tap();
      if (phase != RoutePhase.pay) return false;
    }
    if (phase != RoutePhase.pay) return false;
    if (path.isEmpty || (id == payFrom && path.length > 1)) {
      if (id != payFrom) return false;
      path
        ..clear()
        ..add(id);
      _ungrey();
      return true;
    }
    if (path.contains(id) || !linked(path.last, id)) return false;
    path.add(id);
    _ungrey();
    _checkFull();
    return true;
  }

  void _ungrey() {
    grey = null;
    greyBlink = false;
  }

  /// Nivel `split`, tras el primer fallo: una ruta completa sin sitio parpadea en gris en su primer
  /// tramo sin gotas libres, sale `split.full` y se borra.
  void _checkFull() {
    if (!current.split || !splitOn || path.last != payTo) return;
    if (partFor(path) > 0) return;
    for (var k = 0; k + 1 < path.length; k++) {
      if (free(path[k], path[k + 1]) <= 0) {
        grey = (path[k], path[k + 1]);
        break;
      }
    }
    greyBlink = true;
    path.clear();
    _say([if (current.splitFull != null) _line(current.splitFull)], RoutePhase.pay);
  }

  void clear() {
    if (phase != RoutePhase.pay) return;
    path.clear();
    _ungrey();
  }

  bool get canPay => phase == RoutePhase.pay && path.length >= 2 && path.last == payTo;

  /// Nivel `split`: el botón ya es **Mandar** N.
  bool get sendsPart => current.split && splitOn;

  /// Gotas libres en el carril de [a] hacia [b]: las del carril menos las que ya esperan en camino.
  /// (Las del carril ya no cuentan las que salieron: [held] solo dice cuántas esperan.)
  int free(String a, String b) => water[channelKey(a, b)]?[a] ?? 0;

  /// Nivel `split`: lo que se manda por [p] = min(lo que falta, gotas libres en el carril del que
  /// manda en cada tramo).
  int partFor(List<String> p) {
    var n = current.amount - sent;
    for (var k = 0; k + 1 < p.length; k++) {
      final f = free(p[k], p[k + 1]);
      if (f < n) n = f;
    }
    return n < 0 ? 0 : n;
  }

  /// Gotas de cada tramo: el último lleva el importe; cada anterior, lo del siguiente más la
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
      if (free(p[k], p[k + 1]) < hops[k]) return k + 1;
    }
    return null;
  }

  RouteFlow _flow(List<String> p, int amount, String kind) {
    final hops = hopsFor(p, amount);
    final f = RouteFlow(List.of(p), hops, _firstFail(p, hops), kind: kind);
    flow = f;
    phase = RoutePhase.flowing;
    pinned = null;
    litRoutes.clear();
    _ungrey();
    lastPart = null;
    return f;
  }

  /// **Pagar** con la ruta trazada (en `split`, tras el primer fallo, manda una parte: [sendPart]).
  RouteFlow? pay() {
    if (!canPay) return null;
    if (sendsPart) {
      sendPart();
      return flow;
    }
    return _flow(path, payAmount, current.receive ? 'makeRoom' : 'pay');
  }

  /// Nivel `split`: **Mandar** N por la ruta trazada. Las gotas salen del carril del que manda en
  /// cada tramo y se quedan en camino; la ruta se borra. Cuando lo que espera llega al total, entra
  /// todo a la vez (un [flow] `land`).
  List<RouteMove>? sendPart() {
    if (!canPay || !sendsPart) return null;
    final n = partFor(path);
    if (n <= 0) {
      _checkFull();
      return null;
    }
    final moves = <RouteMove>[];
    for (var k = 0; k + 1 < path.length; k++) {
      final a = path[k], b = path[k + 1];
      final key = channelKey(a, b);
      water[key]![a] = water[key]![a]! - n;
      held.putIfAbsent(key, () => {})[a] = (held[key]![a] ?? 0) + n;
      moves.add(RouteMove(a, b, n, toHeld: true));
    }
    sent += n;
    parts++;
    _partRoutes.add(List.of(path));
    lastPart = moves;
    path.clear();
    _ungrey();
    pinned = null;
    if (sent >= current.amount) {
      _land();
    } else {
      _say([if (parts == 1 && current.splitHeld != null) _line(current.splitHeld)], RoutePhase.pay);
    }
    return moves;
  }

  /// Todo lo que espera en camino entra a la vez en el carril de quien recibe en cada tramo.
  void _land() {
    final landing = <RouteMove>[];
    for (final c in current.channels) {
      final h = held[c.key];
      if (h == null) continue;
      for (final e in h.entries) {
        if (e.value <= 0) continue;
        final to = e.key == c.a ? c.b : c.a;
        landing.add(RouteMove(e.key, to, e.value, fromHeld: true));
      }
    }
    flow = RouteFlow(const [], const [], null, kind: 'land', landing: landing);
    phase = RoutePhase.flowing;
  }

  /// **Recibir** (nivel `receive`): se prueba la ruta escrita.
  RouteFlow? receive() {
    if (phase != RoutePhase.receive) return null;
    return _flow(current.routes.first.path, current.amount, roomMade ? 'retry' : 'receive');
  }

  bool _advances(RouteFlow f) => f.crossed < f.hops.length && (f.failsAt == null || f.crossed + 1 < f.failsAt!);

  /// Un paso de las gotas (la interfaz lo llama cada pocos cientos de ms, o seguido sin
  /// animaciones). Devuelve false cuando el pago terminó.
  bool step() {
    final f = flow;
    if (f == null) return false;
    if (f.kind == 'land') {
      if (f.crossed == 0) {
        for (final m in f.landing) {
          final key = channelKey(m.from, m.to);
          water[key]![m.to] = (water[key]![m.to] ?? 0) + m.n;
        }
        held.clear();
        f.crossed = 1;
        return true;
      }
      _done(f);
      return false;
    }
    if (!f.returning) {
      if (_advances(f)) {
        final k = f.crossed;
        _move(f.path[k], f.path[k + 1], f.hops[k]);
        f.crossed++;
        return true;
      }
      if (f.ok) {
        _done(f);
        return false;
      }
      grey = (f.path[f.failsAt! - 1], f.path[f.failsAt!]);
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

  /// Lo que moverá el siguiente [step] (vacío si ese paso no mueve gotas: marcar el tramo en gris
  /// o terminar). La interfaz lo usa para que las gotas crucen.
  List<RouteMove> get nextMoves {
    final f = flow;
    if (f == null) return const [];
    if (f.kind == 'land') return f.crossed == 0 ? f.landing : const [];
    if (!f.returning) {
      final k = f.crossed;
      if (_advances(f)) return [RouteMove(f.path[k], f.path[k + 1], f.hops[k])];
      return const [];
    }
    if (f.crossed > 0) {
      final k = f.crossed - 1;
      return [RouteMove(f.path[k + 1], f.path[k], f.hops[k])];
    }
    return const [];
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

  String get _speaker => _speakerOf(current);

  String _speakerOf(RouteLevel lv) =>
      lv.say.firstOrNull?.name ?? spec.nodes.where((n) => !n.player && n.sign != null).firstOrNull?.id ?? spec.player;

  LedgerSay _line(GText? t) => LedgerSay(_speaker, t ?? const GText.plain(''));

  /// Todos los globos que puede sacar el nivel [i] (con quien los dice) y sus pistas (sin nombre):
  /// la interfaz les deja un sitio fijo al empezar el nivel, para que el papel no cambie de tamaño
  /// a mitad. Lo mismo que dicen [_startLevel], [_done], [next] y [replay].
  ({List<LedgerSay> says, List<GText> hints}) bubblesOf(int i) {
    final lv = spec.levels[i];
    LedgerSay line(GText t) => LedgerSay(_speakerOf(lv), t);
    return (
      says: [
        ...lv.say,
        ...lv.after,
        ...lv.makeRoomSay,
        ...lv.splitSay,
        for (final r in lv.routes) line(r.text),
        for (final t in [lv.retryText, lv.splitHeld, lv.splitFull, lv.splitDone])
          if (t != null) line(t),
        if (i == spec.levels.length - 1) ?spec.finish,
      ],
      hints: [?lv.hint, ?lv.splitHint],
    );
  }

  void _done(RouteFlow f) {
    flow = null;
    switch (f.kind) {
      case 'pay':
        final text = _routeText(f.path);
        if (f.ok) {
          litRoutes.add(f.path);
          _say([if (text != null) _line(text), ...current.after], RoutePhase.next);
        } else if (current.split && !splitOn) {
          // Primer fallo del pago entero: la ruta se queda y el botón pasa a Mandar N.
          splitOn = true;
          path
            ..clear()
            ..addAll(f.path);
          _say([if (text != null) _line(text), ...current.splitSay], RoutePhase.pay);
        } else {
          path.clear();
          _say([if (text != null) _line(text)], RoutePhase.pay);
        }
      case 'land':
        litRoutes.addAll(_partRoutes);
        _say([if (current.splitDone != null) _line(current.splitDone), ...current.after], RoutePhase.next);
      case 'receive':
        _say([_line(_routeText(f.path)), ...current.makeRoomSay], RoutePhase.pay);
      case 'makeRoom':
        path.clear();
        if (f.ok) {
          litRoutes.add(f.path);
          roomMade = true;
          phase = RoutePhase.receive;
        } else {
          phase = RoutePhase.pay;
        }
      case 'retry':
        litRoutes.add(f.path);
        _say([_line(current.retryText), ...current.after], RoutePhase.next);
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
      litRoutes.clear();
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

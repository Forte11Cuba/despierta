// La secuencia de las gotas de "La ruta" (script.md §12.9, "Al pagar"): cuándo sale y llega cada
// gota, qué cifra cambia en cada momento, los pulsos de las casas, el rebote del fallo y, en el
// nivel `split`, las gotas que esperan en camino, se rellenan y entran a la vez.
//
// Dart puro y sin geometría: solo tiempos (ms), filas e índices. La interfaz lo dibuja todo en un
// `CustomPainter` con un solo `AnimationController` (t = valor × [RouteMotion.total]). El estado
// de la partida ([RouteGame]) no cambia por esto: la secuencia va del estado de antes al de
// después, y al acabar la interfaz aplica el pago (`runFlow`).
//
// Cada carril es una cola con la puerta junto a la casa de su dueño (donde va su cifra): las gotas
// que mandas salen por la puerta (la cifra resta 1 en ese momento y la fila se corre hacia la
// casa), corren por la raya hasta la puerta del otro carril y entran (su cifra suma 1; su fila se
// corre un sitio para dejarle hueco). Con dos filas, cada fila es una cola: sale de la que tiene
// más y entra en la que tiene menos, para que sigan parejas.

import 'dart:math' as math;

import 'route_game.dart';

/// Entre gota y gota que sale (como un chorrito).
const routeDropStagger = 50.0;

/// Lo más que tarda una gota en hacer su recorrido (deslizarse a la raya, correr y salir).
const routeCrossTime = Duration(milliseconds: 600);

/// Lo menos que tarda una gota (con muchas gotas, el chorrito es más largo y cada una, más rápida).
const routeCrossMin = 350.0;

/// Lo que dura un tramo entero, de la primera gota que sale a la última que llega (0,7–0,9 s).
const routeHopTime = Duration(milliseconds: 800);

/// Lo más que se alarga el chorrito de un tramo (con muchas gotas, se aprietan).
const routeStaggerSpan = 500.0;

/// Entre la llegada al intermediario (su pulso) y la salida de sus gotas por el siguiente tramo.
const routeHopGap = 120.0;

/// El pulso de una casa.
const routePulseTime = 260.0;

/// Lo que se alarga el viaje de una gota que choca y vuelve.
const routeBounceExtra = 220.0;

/// En qué parte del viaje choca la gota que rebota.
const routeBounceHit = 0.55;

/// Nivel `split`: espera antes de rellenarse, lo que tardan en rellenarse y en entrar a la vez.
const routeFillWait = 150.0;
const routeFillTime = 320.0;
const routeLandTime = 600.0;

/// Lo que tarda una fila en correrse un sitio cuando entran varias gotas a la vez.
const routeLandShift = 200.0;

/// Tiempos de un tramo con [n] gotas: entre gota y gota y lo que tarda cada una.
({double stagger, double travel}) routeHopTiming(int n) {
  final stagger = n <= 1 ? 0.0 : math.min(routeDropStagger, routeStaggerSpan / (n - 1));
  final travel = (routeHopTime.inMilliseconds - (n - 1) * stagger).clamp(
    routeCrossMin,
    routeCrossTime.inMilliseconds.toDouble(),
  );
  return (stagger: stagger, travel: travel);
}

/// Suave al empezar y al acabar (0..1 → 0..1).
double routeEase(double x) {
  final t = x.clamp(0.0, 1.0);
  return t < 0.5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;
}

/// 0 antes de [a], 1 después de [b], suave entre los dos.
double routeSmooth(double x, double a, double b) {
  if (b <= a) return x >= b ? 1 : 0;
  final t = ((x - a) / (b - a)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

/// Un carril: el de `owner` en su canal con `other`.
typedef RouteLaneId = (String owner, String other);

/// Una gota que entra o sale por la puerta de una fila. [shift]: lo que tarda la fila en correrse.
class RouteRowEvent {
  const RouteRowEvent(this.at, {required this.arrival, required this.shift});

  final double at;
  final bool arrival;
  final double shift;
}

/// Las filas de un carril durante la secuencia.
class RouteLaneMotion {
  RouteLaneMotion(this.initial, this.rows)
    : rowInitial = rowCounts(initial, rows),
      events = [for (var r = 0; r < math.max(1, rows); r++) <RouteRowEvent>[]] {
    _now = List.of(rowInitial);
  }

  /// Gotas al empezar.
  final int initial;

  /// 1 o 2 filas.
  final int rows;
  final List<int> rowInitial;
  final List<List<RouteRowEvent>> events;
  late final List<int> _now;

  /// Cómo se reparten [c] gotas en [rows] filas: la primera, con la que sobra.
  static List<int> rowCounts(int c, int rows) => rows >= 2 ? [(c + 1) ~/ 2, c ~/ 2] : [c];

  /// Fila de la que sale la siguiente gota: la que tiene más (con empate, la segunda).
  int _takeRow() => rows >= 2 && _now[1] >= _now[0] ? 1 : 0;

  /// Fila en la que entra la siguiente: la que tiene menos (con empate, la primera).
  int _putRow() => rows >= 2 && _now[1] < _now[0] ? 1 : 0;

  int _depart(double at, double shift) {
    final r = _takeRow();
    _now[r]--;
    events[r].add(RouteRowEvent(at, arrival: false, shift: shift));
    return r;
  }

  int _arrive(double at, double shift) {
    final r = _putRow();
    _now[r]++;
    events[r].add(RouteRowEvent(at, arrival: true, shift: shift));
    return r;
  }

  /// Gotas en el carril en el momento [t] (la cifra): cada salida resta 1 y cada llegada suma 1.
  int countAt(double t) {
    var n = initial;
    for (final row in events) {
      for (final e in row) {
        if (e.at <= t) n += e.arrival ? 1 : -1;
      }
    }
    return n;
  }

  /// Gotas en reposo en la fila [row] en el momento [t], como índices desde la puerta (0 = junto a
  /// la cifra), con decimales mientras la fila se corre.
  List<double> indicesAt(int row, double t) {
    final evs = [...events[row]]..sort((a, b) => a.at.compareTo(b.at));
    // Cuándo entró cada gota que está ahora en la fila (de la puerta hacia fuera).
    final since = List<double>.filled(rowInitial[row], double.negativeInfinity, growable: true);
    for (final e in evs) {
      if (e.at > t) break;
      if (e.arrival) {
        since.insert(0, e.at);
      } else if (since.isNotEmpty) {
        since.removeAt(0);
      }
    }
    return [for (var j = 0; j < since.length; j++) j + _offset(evs, since[j], t)];
  }

  /// Lo que le falta a una gota (que entró en [since]) para llegar a su sitio: tras una salida, la
  /// fila se corre hacia la puerta; antes de una llegada, se corre hacia fuera para dejar hueco.
  static double _offset(List<RouteRowEvent> evs, double since, double t) {
    var o = 0.0;
    for (final e in evs) {
      if (e.arrival) {
        if (e.at <= t) continue;
        final w = math.max(e.at - e.shift, since);
        if (t >= w && e.at > w) o += routeEase((t - w) / (e.at - w));
      } else {
        if (e.at > t || e.at < since) continue;
        if (t < e.at + e.shift) o += 1 - routeEase((t - e.at) / e.shift);
      }
    }
    return o;
  }
}

/// Las gotas en camino de un tramo (nivel `split`), por la casa que las manda.
class RouteHeldMotion {
  RouteHeldMotion(this.initial) : _now = initial;

  final int initial;
  final List<(double, int)> events = [];
  int _now;

  int countAt(double t) {
    var n = initial;
    for (final (at, d) in events) {
      if (at <= t) n += d;
    }
    return n;
  }
}

enum RouteFlightKind {
  /// De un carril al del otro: a la raya, por la raya y al otro lado.
  cross,

  /// Nivel `split`: del carril del que manda a la raya, donde se queda esperando (hueca).
  toHeld,

  /// Nivel `split`: de la raya, ya rellena, al carril de quien recibe.
  fromHeld,

  /// Fallo: corre hasta la casa que no puede pasar, choca y vuelve a su carril.
  bounce,
}

/// Una gota en el aire. Sale del carril (`from`, `to`) (o, si es [RouteFlightKind.fromHeld], de
/// las que esperan en ese tramo) y llega al carril (`to`, `from`) (o a las que esperan; si es
/// [RouteFlightKind.bounce], vuelve al carril de donde salió).
class RouteFlight {
  const RouteFlight(
    this.kind,
    this.from,
    this.to, {
    required this.start,
    required this.end,
    required this.fromRow,
    required this.fromIndex,
    required this.toRow,
    required this.toIndex,
  });

  final RouteFlightKind kind;
  final String from;
  final String to;
  final double start;
  final double end;

  /// Fila e índice de donde sale (en `fromHeld`, el índice entre las que esperan).
  final int fromRow;
  final double fromIndex;

  /// Fila e índice adonde llega (en `toHeld`, el índice entre las que esperan).
  final int toRow;
  final double toIndex;

  /// Lo que lleva hecho en [t] (0..1).
  double progress(double t) => end <= start ? 1 : ((t - start) / (end - start)).clamp(0.0, 1.0);

  bool flying(double t) => t >= start && t < end;

  @override
  String toString() =>
      'RouteFlight(${kind.name} $from→$to ${start.round()}–${end.round()} '
      '$fromRow:${fromIndex.toStringAsFixed(1)}→$toRow:${toIndex.toStringAsFixed(1)})';
}

/// El pulso de una casa: al llegarle gotas que va a pagar (`bounce: false`) o al no poder pasar.
class RoutePulse {
  const RoutePulse(this.house, this.at, {this.bounce = false});

  final String house;
  final double at;
  final bool bounce;

  @override
  String toString() => 'RoutePulse($house ${at.round()}${bounce ? ' rebote' : ''})';
}

/// La secuencia entera.
class RouteMotion {
  RouteMotion._(this._rowsOf, Map<String, Map<String, int>> water, Map<String, Map<String, int>> held)
    : _water = water,
      _held = held;

  final int Function(String owner, String other) _rowsOf;
  final Map<String, Map<String, int>> _water;
  final Map<String, Map<String, int>> _held;

  final Map<RouteLaneId, RouteLaneMotion> lanes = {};

  /// Las que esperan en camino, por tramo en el sentido del pago (`from`, `to`).
  final Map<RouteLaneId, RouteHeldMotion> held = {};
  final List<RouteFlight> flights = [];
  final List<RoutePulse> pulses = [];

  /// El tramo que no aguanta (en el sentido del pago; el mismo que marca [RouteGame.grey]) y desde
  /// cuándo se ve en gris: cuando las gotas chocan con la casa que no puede pasar por él.
  (String, String)? grey;
  double greyAt = 0;

  /// Nivel `split`: cuándo se rellenan las que esperan (null si no toca).
  double? fillStart;
  double? fillEnd;

  /// Lo que dura todo (ms).
  double total = 0;

  /// Construye la secuencia desde el estado de antes ([water] y [held], como en [RouteGame]): una
  /// parte que se manda ([part], nivel `split`) y después el pago en marcha ([flow]: `pay`,
  /// `makeRoom`, `receive`, `retry` o `land`). [rowsOf]: cuántas filas tiene cada carril (1 o 2).
  /// [payee]: quien cobra en `land` (su casa da el pulso cuando entra todo).
  static RouteMotion build({
    required Map<String, Map<String, int>> water,
    Map<String, Map<String, int>> held = const {},
    required int Function(String owner, String other) rowsOf,
    List<RouteMove>? part,
    RouteFlow? flow,
    String? payee,
  }) {
    final m = RouteMotion._(rowsOf, water, held);
    var t = 0.0;
    if (part != null && part.isNotEmpty) t = m._part(part, t);
    if (flow != null) {
      if (flow.kind == 'land') {
        t = m._land(flow.landing, t + (part != null && part.isNotEmpty ? routeFillWait : 0), payee);
      } else {
        t = m._flow(flow, t);
      }
    }
    m.total = math.max(t, 1);
    return m;
  }

  RouteLaneMotion _lane(String owner, String other) => lanes.putIfAbsent((
    owner,
    other,
  ), () => RouteLaneMotion(_water[channelKey(owner, other)]?[owner] ?? 0, _rowsOf(owner, other).clamp(1, 2)));

  RouteHeldMotion _heldOf(String from, String to) =>
      held.putIfAbsent((from, to), () => RouteHeldMotion(_held[channelKey(from, to)]?[from] ?? 0));

  /// Un tramo normal: [n] gotas de [a] a [b], escalonadas. Devuelve cuándo llega la última.
  double _cross(String a, String b, int n, double t0) {
    final (:stagger, :travel) = routeHopTiming(n);
    final shift = n <= 1 ? 120.0 : stagger;
    final src = _lane(a, b), dst = _lane(b, a);
    var last = t0;
    for (var i = 0; i < n; i++) {
      final start = t0 + i * stagger, end = start + travel;
      final fromIndex = _frontIndex(src, start);
      final fromRow = src._depart(start, shift);
      final toRow = dst._arrive(end, shift);
      flights.add(
        RouteFlight(
          RouteFlightKind.cross,
          a,
          b,
          start: start,
          end: end,
          fromRow: fromRow,
          fromIndex: fromIndex[fromRow],
          toRow: toRow,
          toIndex: 0,
        ),
      );
      last = end;
    }
    return last;
  }

  /// Dónde está la gota de la puerta de cada fila justo antes de [t] (si la fila aún se corre).
  static List<double> _frontIndex(RouteLaneMotion l, double t) => [
    for (var r = 0; r < l.events.length; r++) l.indicesAt(r, t - 0.001).firstOrNull ?? 0,
  ];

  /// Fallo: [n] gotas de [a] corren hasta [b], que no puede pasar (el tramo [fail] no aguanta);
  /// chocan y vuelven a [a].
  double _bounce(String a, String b, int n, double t0, (String, String) fail) {
    final (:stagger, :travel) = routeHopTiming(n);
    final shift = n <= 1 ? 120.0 : stagger;
    final lane = _lane(a, b);
    final long = travel + routeBounceExtra;
    var last = t0;
    final starts = <(double, int, double)>[];
    for (var i = 0; i < n; i++) {
      final start = t0 + i * stagger;
      final fromIndex = _frontIndex(lane, start);
      final row = lane._depart(start, shift);
      starts.add((start, row, fromIndex[row]));
    }
    pulses.add(RoutePulse(b, t0 + long * routeBounceHit, bounce: true));
    grey = fail;
    greyAt = t0 + long * routeBounceHit;
    for (final (start, fromRow, fromIndex) in starts) {
      final end = start + long;
      final toRow = lane._arrive(end, shift);
      flights.add(
        RouteFlight(
          RouteFlightKind.bounce,
          a,
          b,
          start: start,
          end: end,
          fromRow: fromRow,
          fromIndex: fromIndex,
          toRow: toRow,
          toIndex: 0,
        ),
      );
      last = end;
    }
    return last;
  }

  double _flow(RouteFlow f, double t) {
    final p = f.path, hops = f.hops;
    final good = f.ok ? hops.length : f.failsAt! - 2;
    for (var h = 0; h < good; h++) {
      t = _cross(p[h], p[h + 1], hops[h], t);
      if (h + 1 < hops.length) {
        pulses.add(RoutePulse(p[h + 1], t));
        t += routeHopGap;
      }
    }
    if (f.ok) return t + 100;
    if (good < 0) {
      // No sale ni del primer carril: la casa de quien paga rebota y el tramo se pone gris.
      pulses.add(RoutePulse(p[0], t, bounce: true));
      grey = (p[0], p[1]);
      greyAt = t;
      return t + routePulseTime + 200;
    }
    t = _bounce(p[good], p[good + 1], hops[good], t, (p[good + 1], p[good + 2]));
    // Vuelven tramo a tramo por donde vinieron: cada intermediario devuelve las que le llegaron.
    for (var h = good - 1; h >= 0; h--) {
      pulses.add(RoutePulse(p[h + 1], t));
      t += routeHopGap;
      t = _cross(p[h + 1], p[h], hops[h], t);
    }
    return t + 100;
  }

  /// Nivel `split`: una parte, tramo a tramo; en cada tramo, las gotas del que manda salen a la
  /// raya y se quedan esperando (huecas). Cada intermediario da su pulso y manda las suyas.
  double _part(List<RouteMove> moves, double t) {
    for (var k = 0; k < moves.length; k++) {
      final mv = moves[k];
      final (:stagger, :travel) = routeHopTiming(mv.n);
      final shift = mv.n <= 1 ? 120.0 : stagger;
      final src = _lane(mv.from, mv.to);
      final h = _heldOf(mv.from, mv.to);
      var last = t;
      for (var i = 0; i < mv.n; i++) {
        final start = t + i * stagger, end = start + travel;
        final fromIndex = _frontIndex(src, start);
        final row = src._depart(start, shift);
        final slot = h._now++;
        h.events.add((end, 1));
        flights.add(
          RouteFlight(
            RouteFlightKind.toHeld,
            mv.from,
            mv.to,
            start: start,
            end: end,
            fromRow: row,
            fromIndex: fromIndex[row],
            toRow: 0,
            toIndex: slot.toDouble(),
          ),
        );
        last = end;
      }
      t = last;
      if (k + 1 < moves.length) {
        pulses.add(RoutePulse(mv.to, t));
        t += routeHopGap;
      }
    }
    return t;
  }

  /// Nivel `split`: todo lo que espera se rellena y entra a la vez en el carril de quien recibe en
  /// cada tramo.
  double _land(List<RouteMove> landing, double t, String? payee) {
    fillStart = t;
    fillEnd = t + routeFillTime;
    t = fillEnd! + 80;
    final end = t + routeLandTime;
    for (final mv in landing) {
      final h = _heldOf(mv.from, mv.to);
      final n = h._now;
      h.events.add((t, -n));
      h._now = 0;
      final dst = _lane(mv.to, mv.from);
      final rows = <int>[for (var i = 0; i < n; i++) dst._arrive(end, routeLandShift)];
      for (var i = 0; i < n; i++) {
        // Entran a la vez: la última que entra en cada fila queda junto a la puerta.
        final later = rows.sublist(i + 1).where((r) => r == rows[i]).length;
        flights.add(
          RouteFlight(
            RouteFlightKind.fromHeld,
            mv.from,
            mv.to,
            start: t,
            end: end,
            fromRow: 0,
            fromIndex: i.toDouble(),
            toRow: rows[i],
            toIndex: later.toDouble(),
          ),
        );
      }
    }
    if (payee != null) pulses.add(RoutePulse(payee, end));
    return end + 100;
  }
}

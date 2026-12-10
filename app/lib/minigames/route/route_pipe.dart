// "La ruta" con TUBERÍAS (aprobada por la persona el 10 dic 2026; sustituye a los carriles): cada canal es un
// tubo entre las dos casas y las gotas van dentro, en una sola fila, como un ábaco. Las de un
// extremo son de su dueño; las del otro, del otro; entre los dos grupos, un hueco que se mueve al
// pagar. El total del tubo no cambia nunca. Las dos cifras de un tubo van del mismo lado, cada una
// junto a la casa de su dueño.
//
// Al pagar, fiel a Lightning (informe del 9 dic 2026, "análisis ruta cuerda"):
// - hacia delante, tramo a tramo: en cada tubo, las gotas de quien manda se deslizan al centro y se
//   quedan apartadas (huecas, laten); el intermediario da un pulso y aparta las SUYAS en el
//   siguiente tubo;
// - al llegar (la liquidación), del último tramo al primero y UN TUBO CADA VEZ: pulso de quien
//   cobra, sus apartadas pasan a su punta; pulso de la casa anterior (el secreto va hacia atrás),
//   las del tubo anterior pasan a la suya… hasta la de quien paga;
// - si un tramo no puede: tiembla y queda gris, y las apartadas vuelven del centro a la punta de
//   quien las mandó, del último tramo al primero (nunca entran en la del intermediario);
// - nivel `split`: cada parte se queda apartada en sus tubos; al completar, igual que arriba, tubo a
//   tubo hacia atrás desde quien cobra, los dos caminos a la vez (el tramo común, una sola vez).
//
// Medidas (informe de escala del 9 dic 2026): gota `clamp(D × f, 9, 14)` por nivel, paso 1,35 ×
// gota, gotas entre el 35 % y el 65 % del tubo, tubo 1,6 × gota por dentro y ≤ 0,55 × D por fuera.
//
// Aquí solo la geometría de un tubo ([PipeTube]) y la secuencia ([PipeMotion], tiempos y sitios,
// sin dibujo). Lo dibuja `route_view.dart`. Dart puro (salvo `Offset` y `Path`).

import 'dart:math' as math;
import 'dart:ui' show Offset, Path, Radius;

import 'route_game.dart';
import 'route_motion.dart' show RoutePulse, routeHopGap, routeHopTiming;

/// Medidas del tubo de un nivel (informe de escala del 9 dic 2026). La gota sale de
/// la casa: `clamp(D × f, 9, 14)`, con D el diámetro de la casa y f según cuántos tubos tenga el
/// nivel ([forLevel]); el tubo, 1,6 × gota por dentro, sin pasar de 0,55 × D por fuera; las paredes,
/// con el mismo trazo que el aro de la casa.
class PipeDims {
  const PipeDims(this.drop, {this.innerHalf});

  /// La gota más pequeña y la más grande.
  static const minDrop = 9.0;
  static const maxDrop = 14.0;
  static const base = PipeDims(minDrop);

  /// Alto de la gota (punta arriba); el ancho es 0,78 × alto.
  final double drop;

  /// Las apartadas, un 7 % más grandes.
  static const heldScale = 1.07;

  /// Paredes: el trazo del aro de la casa (`RouteDims.ray`).
  static const wall = 2.0;

  /// f de la regla de la gota: 1 tubo, 2–3, 4 o más.
  static double factor(int tubes) => tubes <= 1 ? 0.36 : (tubes <= 3 ? 0.30 : 0.27);

  /// Paso entre gotas, en gotas (a lo largo del tubo): el normal y el más apretado.
  static const stepFactor = 1.35;
  static const minStepFactor = 1.15;

  /// Paso de las apartadas, en gotas, como mínimo.
  static const heldStepFactor = 1.2;

  /// Lo que ocupan las gotas de un tubo lleno, respecto a su largo útil: entre esto y [maxFill]
  /// (el resto es aire).
  static const minFill = 0.35;
  static const maxFill = 0.65;

  /// Hueco central mínimo, en pasos.
  static const minGapSteps = 2.0;

  /// Tubo compacto (pantalla pequeña, 10 dic 2026): si con la gota de 9 no se llega a las reglas,
  /// las gotas se juntan hasta tocarse (paso de 1 gota, como las cuentas de un ábaco) y llenan hasta
  /// el 85 % del tubo, pero siempre con el hueco de dos pasos.
  static const compactStepFactor = 1.0;
  static const compactMaxFill = 0.85;

  /// Medio ancho interior, si no es el de 1,6 × gota ([forLevel] lo limita por la casa).
  final double? innerHalf;

  /// Medio ancho interior (de la línea media a la cara interior de la pared).
  double get inner => innerHalf ?? drop * 0.8;

  /// Entre la boca del tubo (el borde del círculo) y la primera gota.
  double get endPad => drop * 0.375;

  /// Entre la pared y la cifra.
  static const figureGap = 3.0;

  /// Lo que ocupa una gota de alto 1 a lo largo de un tubo de dirección [u] (punta arriba siempre).
  static double along(Offset u) => u.dy.abs() + u.dx.abs() * 0.78;

  /// Lo que ocupa una gota a lo largo de un tubo de dirección [u].
  double extent(Offset u) => along(u) * drop;

  /// El paso de un tubo de largo útil [usable] con [capacity] gotas de [ext] a lo largo: 1,35 gotas;
  /// si las gotas pasan del 65 % del largo, menos (hasta 1,15); si no llegan al 35 %, más. Si ni
  /// así queda un hueco de dos pasos, se juntan (hasta tocarse, [compactStepFactor]) para que quede;
  /// si tampoco, se aprietan (pantalla muy pequeña): nunca barra.
  static double stepFor(double usable, int capacity, double ext) {
    if (capacity <= 0) return ext;
    var s = stepFactor * ext;
    if (capacity * s > maxFill * usable) s = math.max(minStepFactor * ext, maxFill * usable / capacity);
    if (capacity * s < minFill * usable) s = minFill * usable / capacity;
    if (usable - capacity * s < minGapSteps * s) {
      // No queda hueco de dos pasos (pantalla pequeña): primero se juntan las gotas (hasta tocarse)
      // y queda el hueco de dos pasos; si tampoco, se achica el hueco (hasta un paso) con el paso
      // mínimo y, al final, se aprietan las gotas (nunca barra).
      final two = usable / (capacity + minGapSteps);
      s = two >= compactStepFactor * ext - 1e-9
          ? two
          : math.max(math.min(minStepFactor * ext, usable / (capacity + 1)), ext * 0.6);
    }
    return s;
  }

  /// Caben las [capacity] gotas de [ext] en [usable] con el paso mínimo, sin pasar del 65 % y con
  /// un hueco de dos pasos.
  static bool fitsIn(double usable, int capacity, double ext) {
    if (capacity <= 0) return true;
    final s = stepFor(usable, capacity, ext);
    return s >= minStepFactor * ext - 1e-9 &&
        capacity * s <= maxFill * usable + 1e-9 &&
        usable - capacity * s >= minGapSteps * s - 1e-9;
  }

  /// Caben como tubo compacto: gotas que se tocan como mucho, hasta el 85 % y con un hueco de dos
  /// pasos (para pantallas pequeñas, cuando no se llega a [fitsIn] ni con la gota de 9).
  static bool fitsCompact(double usable, int capacity, double ext) {
    if (capacity <= 0) return true;
    final s = stepFor(usable, capacity, ext);
    return s >= compactStepFactor * ext - 1e-9 &&
        capacity * s <= compactMaxFill * usable + 1e-9 &&
        usable - capacity * s >= minGapSteps * s - 1e-9;
  }

  /// La gota de un nivel con casas de diámetro [house] y estos [tubes] (dirección, largo de boca a
  /// boca, capacidad): `clamp(D × f, 9, 14)` (nunca más del 40 % de D), en medios dp hacia abajo; si
  /// en algún tubo las gotas no caben ([fitsIn]), medio dp menos cada vez, hasta 9. El tubo: 1,6 ×
  /// gota por dentro, sin pasar de 0,55 × D por fuera (pero siempre con aire alrededor de la gota).
  static PipeDims forLevel(double house, List<(Offset u, double length, int capacity)> tubes) {
    var d = (house * factor(tubes.length)).clamp(minDrop, maxDrop).toDouble();
    d = math.min(d, house * 0.4);
    d = math.max(minDrop, (d * 2).floorToDouble() / 2);
    bool fits(double d) => tubes.every((t) {
      final usable = math.max(0.0, t.$2 - 2 * d * 0.375);
      return fitsIn(usable, t.$3, along(t.$1) * d);
    });
    while (d > minDrop && !fits(d)) {
      d -= 0.5;
    }
    final inner = math.max(d / 2 + 1.5, math.min(d * 0.8, (0.55 * house - 2 * wall) / 2));
    return PipeDims(d, innerHalf: inner);
  }

  @override
  bool operator ==(Object other) => other is PipeDims && other.drop == drop && other.inner == inner;

  @override
  int get hashCode => Object.hash(drop, inner);
}

/// Un tubo: de la boca de [a] a la de [b], con [capacity] gotas.
class PipeTube {
  PipeTube({
    required this.a,
    required this.b,
    required this.from,
    required this.to,
    required this.capacity,
    this.dims = PipeDims.base,
  });

  final String a;
  final String b;

  /// Bocas del tubo, sobre el borde de los círculos.
  final Offset from;
  final Offset to;
  final int capacity;
  final PipeDims dims;

  late final Offset u = () {
    final d = to - from;
    return d.distance == 0 ? const Offset(0, -1) : d / d.distance;
  }();

  /// A la derecha yendo de [a] a [b].
  Offset get n => Offset(-u.dy, u.dx);

  /// Largo útil (entre los márgenes de las bocas).
  late final double usable = math.max(0, (to - from).distance - 2 * dims.endPad);

  late final double ext = dims.extent(u);

  /// Paso entre gotas ([PipeDims.stepFor]).
  late final double step = PipeDims.stepFor(usable, capacity, ext);

  /// Paso entre apartadas: el de las gotas, y al menos 1,2 gotas.
  late final double heldStep = math.max(step, PipeDims.heldStepFactor * ext);

  /// Con las reglas no caben y van juntas, tocándose, con el hueco de dos pasos ([PipeDims.fitsCompact]).
  bool get compact => !PipeDims.fitsIn(usable, capacity, ext) && PipeDims.fitsCompact(usable, capacity, ext);

  /// Ni como tubo compacto: van apretadas.
  bool get tight => !PipeDims.fitsIn(usable, capacity, ext) && !PipeDims.fitsCompact(usable, capacity, ext);

  /// Lo que ocupan las gotas del tubo lleno respecto a su largo útil.
  double get fill => usable <= 0 ? 1 : capacity * step / usable;

  Offset get _start => from + u * dims.endPad;

  /// Centro de la gota [k] de [owner], contada desde su boca (0 = junto a su casa).
  Offset slot(String owner, num k) {
    final d = step * (k + 0.5);
    return owner == a ? _start + u * d : to - u * (dims.endPad + d);
  }

  /// Centro de la apartada [k] (0 = la más cercana a [sender]), centradas entre el grupo de quien
  /// manda ([senderLeft]) y el de quien recibe ([receiverHas]).
  Offset heldSlot(String sender, int senderLeft, int receiverHas, int held, num k) {
    final senderEnd = senderLeft * step, receiverStart = usable - receiverHas * step;
    final mid = (senderEnd + receiverStart) / 2;
    final d = mid + heldStep * (k + 0.5 - held / 2);
    return _start + u * (sender == a ? d : usable - d);
  }

  /// El cuerpo del tubo (para el fondo y la franja gris), calculado una vez.
  late final Path body = () {
    final w = n * (dims.inner + PipeDims.wall / 2);
    return Path()
      ..moveTo((from + w).dx, (from + w).dy)
      ..lineTo((to + w).dx, (to + w).dy)
      ..lineTo((to - w).dx, (to - w).dy)
      ..lineTo((from - w).dx, (from - w).dy)
      ..close();
  }();
}

/// La forma de gota, punta arriba, de alto [h], centrada en el origen (una por tamaño, en caché).
Path pipeDropShape(double h) => _shapes.putIfAbsent(h, () {
  final r = h * 0.39;
  final cy = h / 2 - r;
  final tip = -h / 2;
  final d = cy - tip;
  final a = math.acos(r / d);
  final tx = r * math.sin(a), ty = cy - r * math.cos(a);
  return Path()
    ..moveTo(0, tip)
    ..quadraticBezierTo(tx * 0.55, (tip + ty) / 2, tx, ty)
    ..arcToPoint(Offset(-tx, ty), radius: Radius.circular(r), largeArc: true)
    ..quadraticBezierTo(-tx * 0.55, (tip + ty) / 2, 0, tip)
    ..close();
});
final Map<double, Path> _shapes = {};

/// Dónde está una gota de un tubo: el grupo de [PipeGroup.a], el de [PipeGroup.b] (contadas
/// desde su boca) o las apartadas (desde quien las mandó).
enum PipeGroup { a, b, held }

typedef PipePlace = (PipeGroup group, int index);

/// Lo que hay en un tubo en reposo.
class PipeConfig {
  const PipeConfig(this.na, this.nb, this.nh, {this.heldFromA = true});

  final int na;
  final int nb;
  final int nh;

  /// Las apartadas salieron de la punta de `a` (si no, de la de `b`).
  final bool heldFromA;

  int count(PipeGroup g) => switch (g) {
    PipeGroup.a => na,
    PipeGroup.b => nb,
    PipeGroup.held => nh,
  };

  PipeConfig copy({int? na, int? nb, int? nh, bool? heldFromA}) =>
      PipeConfig(na ?? this.na, nb ?? this.nb, nh ?? this.nh, heldFromA: heldFromA ?? this.heldFromA);

  /// Todos los sitios ocupados.
  List<PipePlace> get places => [
    for (var k = 0; k < na; k++) (PipeGroup.a, k),
    for (var k = 0; k < nh; k++) (PipeGroup.held, k),
    for (var k = 0; k < nb; k++) (PipeGroup.b, k),
  ];

  @override
  String toString() => 'PipeConfig($na|$nh${nh > 0 ? (heldFromA ? '←a' : '←b') : ''}|$nb)';
}

/// Una gota durante un paso: de [from] (en la configuración de antes) a [to] (en la de después),
/// entre [start] y [end] (iguales si no se mueve).
class PipeToken {
  const PipeToken(this.from, this.to, this.start, this.end);

  final PipePlace from;
  final PipePlace to;
  final double start;
  final double end;

  bool get moves => from != to;

  double progress(double t) => end <= start ? (t >= end ? 1 : 0) : ((t - start) / (end - start)).clamp(0.0, 1.0);
}

/// Un paso de un tubo: de [before] a [after].
class PipeStep {
  const PipeStep(this.start, this.end, this.before, this.after, this.tokens);

  final double start;
  final double end;
  final PipeConfig before;
  final PipeConfig after;
  final List<PipeToken> tokens;
}

/// Los pasos de un tubo, en orden y sin solaparse.
class PipeTrack {
  PipeTrack(this.initial) : current = initial;

  final PipeConfig initial;
  PipeConfig current;
  final List<PipeStep> steps = [];

  /// El paso en marcha en [t] (o null).
  PipeStep? stepAt(double t) {
    for (final s in steps) {
      if (t >= s.start && t < s.end) return s;
    }
    return null;
  }

  /// Lo que hay en reposo en [t] (fuera de un paso).
  PipeConfig configAt(double t) {
    var c = initial;
    for (final s in steps) {
      if (s.end <= t) c = s.after;
    }
    return c;
  }

  /// La cifra del grupo [g] en [t]: las que se van restan al salir; las que llegan suman al llegar.
  int countAt(PipeGroup g, double t) {
    final s = stepAt(t);
    if (s == null) return configAt(t).count(g);
    var n = 0;
    for (final k in s.tokens) {
      if (k.to.$1 == g && (k.from.$1 == g || t >= k.end)) n++;
    }
    return n;
  }
}

/// La secuencia entera de un pago con tuberías.
class PipeMotion {
  PipeMotion._(this._ends);

  /// Las dos casas de cada canal (clave → (a, b)).
  final Map<String, (String, String)> _ends;

  final Map<String, PipeTrack> tracks = {};
  final List<RoutePulse> pulses = [];

  /// El tramo que no puede (en el sentido del pago) y cuándo empieza a temblar y a ponerse gris.
  (String, String)? grey;
  double greyAt = 0;

  /// Lo que dura todo (ms).
  double total = 0;

  /// Lo que tarda en apartarse, respecto a un tramo de antes ([routeHopTiming]).
  static const holdScale = 0.7;

  /// Lo que tiembla el tramo que no puede.
  static const trembleTime = 420.0;

  /// Lo que tardan las apartadas en volver a la punta de quien las mandó (al fallar), y entre tubo
  /// y tubo.
  static const releaseTime = 320.0;
  static const releaseGap = 140.0;
  static const releaseStagger = 20.0;

  /// Entre el pulso de quien cobra y el paso de las apartadas.
  static const payeeGap = 60.0;

  /// Liquidación: lo que tardan las apartadas de un tubo en pasar a la punta de quien cobra (una
  /// tras otra, [settleStagger] entre ellas). Un tubo cada vez.
  static const settleTime = 550.0;
  static const settleStagger = 40.0;

  /// Nivel `split`: espera antes de la liquidación.
  static const landWait = 150.0;

  /// Construye la secuencia desde el estado de antes ([water] y [held], como en [RouteGame]): una
  /// parte que se manda ([part], nivel `split`) y después el pago en marcha ([flow]). [channels]:
  /// los canales del nivel. [payee]: quien cobra en `land`.
  static PipeMotion build({
    required List<RouteChannel> channels,
    required Map<String, Map<String, int>> water,
    Map<String, Map<String, int>> held = const {},
    List<RouteMove>? part,
    RouteFlow? flow,
    String? payee,
  }) {
    final m = PipeMotion._({for (final c in channels) c.key: (c.a, c.b)});
    for (final c in channels) {
      final w = water[c.key] ?? const {}, h = held[c.key] ?? const {};
      final ha = h[c.a] ?? 0, hb = h[c.b] ?? 0;
      m.tracks[c.key] = PipeTrack(PipeConfig(w[c.a] ?? 0, w[c.b] ?? 0, ha + hb, heldFromA: hb == 0));
    }
    var t = 0.0;
    final sentPart = part != null && part.isNotEmpty;
    if (sentPart) t = m._part(part, t);
    if (flow != null) {
      t = flow.kind == 'land' ? m._land(flow.landing, t + (sentPart ? landWait : 0), payee) : m._flow(flow, t);
    }
    m.total = math.max(t, 1);
    return m;
  }

  /// El grupo de [owner] en el canal [key].
  PipeGroup group(String key, String owner) => _ends[key]?.$1 == owner ? PipeGroup.a : PipeGroup.b;

  /// Aparta [n] gotas de la punta de [from] en su tubo con [to]: se deslizan escalonadas al centro
  /// (la de delante primero). Devuelve cuándo llega la última.
  double _hold(String from, String to, int n, double t0) {
    final key = channelKey(from, to);
    final track = tracks[key];
    if (track == null || n <= 0) return t0;
    final c = track.current;
    final sg = group(key, from), rg = sg == PipeGroup.a ? PipeGroup.b : PipeGroup.a;
    final nS = c.count(sg), nR = c.count(rg);
    n = math.min(n, nS);
    if (n <= 0) return t0;
    // Hasta el centro hay menos camino que de casa a casa: el 70 % del tiempo de un tramo
    // (así el pago entero, ida y vuelta, dura lo que antes).
    final timing = routeHopTiming(n);
    final stagger = timing.stagger * holdScale, travel = timing.travel * holdScale;
    final end = t0 + (n - 1) * stagger + travel;
    final tokens = <PipeToken>[
      for (var k = 0; k < nS - n; k++) PipeToken((sg, k), (sg, k), t0, t0),
      // La i-ésima que sale (0 = la de delante, junto al hueco) queda la más cercana a quien recibe.
      for (var i = 0; i < n; i++)
        PipeToken((sg, nS - 1 - i), (PipeGroup.held, n - 1 - i), t0 + i * stagger, t0 + i * stagger + travel),
      // Las que ya estaban apartadas se corren para dejarles sitio y seguir centradas.
      for (var k = 0; k < c.nh; k++) PipeToken((PipeGroup.held, k), (PipeGroup.held, k + n), t0, end),
      for (var k = 0; k < nR; k++) PipeToken((rg, k), (rg, k), t0, t0),
    ];
    final after = sg == PipeGroup.a
        ? c.copy(na: nS - n, nh: c.nh + n, heldFromA: true)
        : c.copy(nb: nS - n, nh: c.nh + n, heldFromA: false);
    track.steps.add(PipeStep(t0, end, c, after, tokens));
    track.current = after;
    return end;
  }

  /// Las apartadas del tubo [key] pasan a la punta de quien recibe ([toSender] false) o vuelven a
  /// la de quien las mandó. La más cercana a su destino sale primero. Devuelve cuándo acaban.
  double _release(
    String key,
    double t0, {
    required bool toSender,
    double time = releaseTime,
    double stagger = releaseStagger,
  }) {
    final track = tracks[key];
    if (track == null) return t0;
    final c = track.current;
    if (c.nh <= 0) return t0;
    final sg = c.heldFromA ? PipeGroup.a : PipeGroup.b, rg = sg == PipeGroup.a ? PipeGroup.b : PipeGroup.a;
    final dest = toSender ? sg : rg, other = toSender ? rg : sg;
    final nD = c.count(dest), nO = c.count(other), nh = c.nh;
    var end = t0;
    final tokens = <PipeToken>[
      for (var k = 0; k < nD; k++) PipeToken((dest, k), (dest, k), t0, t0),
      for (var k = 0; k < nO; k++) PipeToken((other, k), (other, k), t0, t0),
    ];
    for (var k = 0; k < nh; k++) {
      // Hacia quien manda, la apartada 0 es la más cercana; hacia quien recibe, la última.
      final order = toSender ? k : nh - 1 - k;
      final s = t0 + order * stagger, e = s + time;
      tokens.add(PipeToken((PipeGroup.held, k), (dest, nD + order), s, e));
      end = math.max(end, e);
    }
    final after = dest == PipeGroup.a ? c.copy(na: nD + nh, nh: 0) : c.copy(nb: nD + nh, nh: 0);
    track.steps.add(PipeStep(t0, end, c, after, tokens));
    track.current = after;
    return end;
  }

  double _flow(RouteFlow f, double t) {
    final p = f.path, hops = f.hops;
    if (p.length < 2) return t;
    final good = f.ok ? hops.length : f.failsAt! - 1;
    for (var h = 0; h < good; h++) {
      t = _hold(p[h], p[h + 1], hops[h], t);
      // Pulso de la casa siguiente: si es intermediaria, aparta luego las suyas; si cobra, pasan.
      if (h + 1 < good) {
        pulses.add(RoutePulse(p[h + 1], t));
        t += routeHopGap;
      } else if (f.ok) {
        pulses.add(RoutePulse(p[h + 1], t));
        t += payeeGap;
      }
    }
    if (f.ok) return _settle([for (var h = 0; h < good; h++) RouteMove(p[h], p[h + 1], hops[h])], t) + 100;
    // El tramo que no puede tiembla y se queda gris (la casa que no puede pasar, un rebote).
    pulses.add(RoutePulse(p[good], t, bounce: true));
    grey = (p[good], p[good + 1]);
    greyAt = t;
    t += trembleTime;
    // Vuelven a quien las mandó en cada tubo, del último tramo al primero.
    var end = t;
    for (var h = good - 1; h >= 0; h--) {
      end = math.max(end, _release(channelKey(p[h], p[h + 1]), t, toSender: true));
      t += releaseGap;
    }
    return end + 100;
  }

  /// Nivel `split`: una parte, tramo a tramo; cada intermediario da su pulso y aparta las suyas.
  double _part(List<RouteMove> moves, double t) {
    for (var k = 0; k < moves.length; k++) {
      final mv = moves[k];
      t = _hold(mv.from, mv.to, mv.n, t);
      if (k + 1 < moves.length) {
        pulses.add(RoutePulse(mv.to, t));
        t += routeHopGap;
      }
    }
    return t;
  }

  /// Nivel `split`: pulso de quien cobra y la liquidación de todas las partes.
  double _land(List<RouteMove> landing, double t, String? payee) {
    if (payee != null) pulses.add(RoutePulse(payee, t));
    t += payeeGap;
    return _settle(landing, t) + 100;
  }

  /// La liquidación, hacia atrás desde quien cobra (su pulso ya está en [t]): en cada vuelta, los
  /// tubos de [moves] que llegan a las casas que acaban de dar su pulso pasan sus apartadas a la
  /// punta de quien recibe (a la vez si son de caminos distintos); luego da su pulso la casa de
  /// enfrente y sigue el tubo anterior. Un tubo cada vez por camino.
  double _settle(List<RouteMove> moves, double t) {
    final left = List.of(moves);
    var at = {for (final mv in moves) mv.to}.difference({for (final mv in moves) mv.from});
    while (left.isNotEmpty) {
      var wave = [
        for (final mv in left)
          if (at.contains(mv.to)) mv,
      ];
      // Por si acaso (no debería pasar): un tramo suelto, el último que quede.
      if (wave.isEmpty) wave = [left.last];
      left.removeWhere(wave.contains);
      var end = t;
      final keys = <String>{};
      for (final mv in wave) {
        final key = channelKey(mv.from, mv.to);
        if (!keys.add(key)) continue;
        end = math.max(end, _release(key, t, toSender: false, time: settleTime, stagger: settleStagger));
      }
      at = {for (final mv in wave) mv.from};
      for (final h in at) {
        pulses.add(RoutePulse(h, end));
      }
      t = end + routeHopGap;
    }
    return t;
  }
}

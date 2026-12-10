// Interfaz de "La ruta" (script.md §12.9): el barrio a bolígrafo sobre papel cuadriculado, todo
// dibujado por el motor (sin imágenes salvo las señas y el icono de Naranjita). Cada nivel coloca
// sus casas en una rejilla de columnas 0–8 y filas 0–12 (`layout`; 0, 8 y 12, sobre el borde);
// cada casa es un círculo con su seña y su nombre; cada canal, una sola línea recta. Las gotas de
// cada dueño van a su derecha, pegadas a la línea, en una fila recta (dos filas si no caben en una;
// una barra si tampoco), con su cifra al principio, junto a su casa. El "carril" es solo esa
// posición: no se dibuja. La ruta tocada se marca a tinta, la que funcionó en naranja y el tramo sin
// gotas bastantes en gris rayado. Al pagar, las gotas salen escalonadas, se deslizan a la raya,
// corren por ella y salen al otro lado; el intermediario da un pulso y paga con las suyas por el
// siguiente tramo (la secuencia: route_motion.dart). Con animaciones reducidas, cambian de carril
// sin moverse. Nivel `split`: las gotas en camino, huecas sobre la raya (laten), y "N de total"
// junto a quien cobra. Arriba, los globos de Tomás; abajo, los botones. Tocar casa a casa.
//
// Rendimiento (teléfonos de 2–3 GB): todo lo que se mueve se dibuja en un solo CustomPainter con un
// solo AnimationController por secuencia; ningún widget se reconstruye en cada frame, sin
// saveLayer ni sombras; el plano se calcula una vez por tamaño y nivel, y las cifras se maquetan
// una vez (caché).

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../../bitcoin_apps/naranjita/lightning/bucket.dart' show BucketColors;
import '../../engine/model.dart';
import '../../phone/app_icons.dart';
import '../../phone/ui_strings.dart';
import '../table/table_stage.dart';
import 'route_game.dart';
import 'route_motion.dart';
import 'route_pipe.dart';

export 'route_motion.dart' show routeCrossTime, routeHopTime;

const routeHintDelay = Duration(seconds: 15);

/// Alto de la franja de los globos, entre el título y el papel (con tuberías, el máximo).
const routeBubbleBand = 132.0;

/// Latido de las gotas en camino (nivel `split`): un ciclo lento, a pocos fotogramas por segundo.
const routeBeatTick = Duration(milliseconds: 80);
const routeBeatPeriod = 1600;

/// Rejilla del plano: columnas 0–8 y filas 0–12 (esquema §12.9).
const routeCols = 9;
const routeRows = 13;

/// Medidas del plano (dp), del esquema §12.9.
abstract final class RouteDims {
  static const house = 20.0;
  static const bigHouse = 28.0;

  /// Eje de la primera fila de gotas de cada uno, a un lado de la raya (el carril es solo una
  /// posición: no se dibuja), y el de la segunda, más lejos.
  static const laneOffset = 10.0;
  static const laneOffset2 = 22.0;

  /// Alto de una gota (en reposo y cruzando) y de las que esperan en camino.
  static const drop = 11.0;
  static const heldDrop = 9.0;

  /// Lo menos entre dos gotas que esperan en camino (si no, barra hueca).
  static const heldMinSlot = 9.5;
  static const figureRoom = 20.0;

  /// Entre la raya y el borde interior de una cifra (deja sitio a las gotas en camino).
  static const figureGap = 5.0;

  /// Lo menos que mide la casilla de una gota; si no cabe en una fila, dos; si tampoco, barra.
  static const minSlot = 12.0;

  /// Con dos filas, las gotas acaban [rowInset] antes del final del carril (para no acercarse a la
  /// cifra de otro canal en la casa de enfrente).
  static const rowInset = 8.0;
  static const ray = 2.0;
  static const traced = 3.5;
  static const nameSize = 12.0;
  static const figureSize = 13.0;
  static const nameChars = 10;
}

/// Colores del agua: lo tuyo en el azul de "Dos cubos"; lo de los demás, ese azul al 55 %.
abstract final class RouteColors {
  static const mine = BucketColors.water;
  static final others = BucketColors.water.withValues(alpha: 0.55);
  static const empty = TableInk.faded;
  static final grey = TableInk.ink.withValues(alpha: 0.4);
}

/// Un carril: el de [owner] en su canal con [other]. Empieza en [base], sobre la raya a `s` de la
/// casa de su dueño, y va [length] dp en la dirección [u]; las filas, a su derecha ([n]). Primero
/// la cifra ([RouteDims.figureRoom]); detrás, las gotas: en una fila si la casilla mide al menos
/// [RouteDims.minSlot]; si no, en dos (en zigzag: 0 y 1 en la primera columna, 2 y 3 en la
/// segunda…); si tampoco, una barra.
class RouteLane {
  RouteLane({
    required this.owner,
    required this.other,
    required this.base,
    required this.u,
    required this.length,
    required this.capacity,
  });

  final String owner;
  final String other;
  final Offset base;
  final Offset u;

  /// Largo del carril (entre las dos `s`).
  final double length;
  final int capacity;

  /// A la derecha de quien sale de su casa.
  Offset get n => Offset(-u.dy, u.dx);
  Offset get end => base + u * length;

  /// Lo que se reparte entre las gotas (el largo menos el sitio de la cifra).
  double get usable => math.max(0, length - RouteDims.figureRoom);

  /// 1 o 2 filas; 0, barra.
  late final int rows = _rows();

  int _rows() {
    if (capacity <= 0 || usable / capacity >= RouteDims.minSlot) return 1;
    if ((usable - RouteDims.rowInset) / ((capacity + 1) ~/ 2) >= RouteDims.minSlot) return 2;
    return 0;
  }

  bool get bar => rows == 0;

  /// Casillas a lo largo de cada fila.
  int get cols => rows == 2 ? (capacity + 1) ~/ 2 : capacity;

  /// Lo que ocupa cada gota a lo largo.
  double get slot {
    if (capacity <= 0) return usable;
    return rows == 2 ? (usable - RouteDims.rowInset) / cols : usable / capacity;
  }

  static double rowOffset(int row) => row == 0 ? RouteDims.laneOffset : RouteDims.laneOffset2;

  /// Hasta dónde llegan las gotas a su lado de la raya.
  double get extent => (rows == 2 ? RouteDims.laneOffset2 : RouteDims.laneOffset) + RouteDims.drop / 2;

  /// Centro de una gota de la fila [row] en la casilla [x] (0 = junto a la cifra; con decimales,
  /// mientras la fila se corre).
  Offset pos(int row, double x) =>
      base + u * (RouteDims.figureRoom + slot * (x + 0.5)) + n * rowOffset(rows == 2 ? row : 0);

  /// Centro de la gota [k] en reposo (0 = la más cercana a su casa; con dos filas, en zigzag).
  Offset drop(int k) => rows == 2 ? pos(k % 2, (k ~/ 2).toDouble()) : pos(0, k.toDouble());

  /// El punto de la raya a la altura de [p].
  Offset onRay(Offset p) {
    final d = p - base;
    return base + u * (d.dx * u.dx + d.dy * u.dy);
  }

  /// Dónde empieza la fila (detrás de la cifra) y dónde acaba la barra de [n] gotas, desde el
  /// principio del carril.
  static const rowStart = RouteDims.figureRoom;
  double rowEnd(int n) => rowStart + (capacity <= 0 ? 0 : usable * n / capacity);

  /// Centro del sitio de la cifra: al principio del carril, junto a la casa de su dueño (siempre
  /// ahí, también con 0), a la altura de la primera fila. El painter la aparta de la raya hasta que
  /// su borde interior queda a [RouteDims.figureGap].
  Offset get figure => base + u * (RouteDims.figureRoom / 2) + n * RouteDims.laneOffset;

  /// El rectángulo de la cifra, de [size] de tamaño (como la dibuja el painter).
  Rect figureRect(Size size) {
    final half = n.dx.abs() * size.width / 2 + n.dy.abs() * size.height / 2;
    final c = base + u * (RouteDims.figureRoom / 2) + n * (RouteDims.figureGap + half);
    return Rect.fromCenter(center: c, width: size.width, height: size.height);
  }

  /// El rectángulo de una gota en reposo con centro [c].
  static Rect dropRect(Offset c, [double h = RouteDims.drop]) => Rect.fromCenter(center: c, width: h * 0.78, height: h);
}

/// La geometría de un nivel: dónde va cada casa, sus rayas, los carriles, los nombres y la
/// etiqueta "N de total". Dart puro sobre [size] (la zona del plano).
class RoutePlan {
  RoutePlan({
    required this.size,
    required this.level,
    required this.nodes,
    required this.names,
    required this.measure,
    this.figure = const Size(20, 17),
    this.pipe = false,
  }) {
    if (!pipe) {
      _build(EdgeInsets.zero);
      return;
    }
    _fitPipe();
  }

  /// Con tuberías, radio de la casa: el 5,5 % del ancho del papel, entre 18 y 24 dp (la grande,
  /// × [bigScale]).
  static double pipeHouse(Size paper) => (paper.width * 0.055).clamp(18.0, 24.0);
  static const bigScale = 1.35;

  /// Con tuberías, letra de los nombres: de 12 a 14 sp, con la casa.
  static double pipeNameSize(Size paper) => 12 + 2 * (pipeHouse(paper) - 18) / 6;

  /// Márgenes del encaje (del borde del papel al centro de las casas de ese lado, más el radio):
  /// arriba y abajo; a los lados, con el nombre al costado o sin él.
  static const fitMarginV = 26.0;
  static const fitMarginNamed = 56.0;
  static const fitMarginSide = 12.0;

  /// Ningún tubo (de centro a centro) pasa de este tanto del alto del papel.
  static const maxTube = 0.75;

  /// La casa `edge`, cortada por el borde: su centro, a este tanto del radio hacia dentro (se ve
  /// un 55–56 %).
  static const edgeInset = 0.1;

  /// La casa [id] va cortada por el borde (solo con tuberías).
  bool isEdge(String id) => pipe && (nodes[id]?.edge ?? false);

  /// El borde del papel en el que va la casa `edge` [id] (por su sitio en la rejilla), o null.
  AxisDirection? _edgeSide(String id) {
    if (!isEdge(id)) return null;
    final c = level.layout[id]!;
    if (c.row == 0) return AxisDirection.up;
    if (c.row == routeRows - 1) return AxisDirection.down;
    if (c.col == 0) return AxisDirection.left;
    if (c.col == routeCols - 1) return AxisDirection.right;
    return null;
  }

  /// Con tuberías: la caja de los centros de las casas, estirada al papel (cada eje por separado y
  /// centrada), con los márgenes de [fitMarginV], [fitMarginNamed] y [fitMarginSide]; ningún tubo
  /// pasa de [maxTube] del alto. Si aun así sale algo (letra grande), ese lado se mete un poco más.
  void _fitPipe() {
    final cells = level.layout;
    if (cells.isEmpty) {
      _build(EdgeInsets.zero);
      return;
    }
    final c0 = cells.values.map((c) => c.col).reduce(math.min), c1 = cells.values.map((c) => c.col).reduce(math.max);
    final r0 = cells.values.map((c) => c.row).reduce(math.min), r1 = cells.values.map((c) => c.row).reduce(math.max);
    bool atEdge(Iterable<String> ids, AxisDirection d) => ids.isNotEmpty && ids.every((id) => _edgeSide(id) == d);
    Iterable<String> where(bool Function(RouteCell c) f) => [
      for (final e in cells.entries)
        if (f(e.value)) e.key,
    ];
    final left = where((c) => c.col == c0), right = where((c) => c.col == c1);
    final top = where((c) => c.row == r0), bottom = where((c) => c.row == r1);
    _anchor = {
      if (atEdge(left, AxisDirection.left)) AxisDirection.left,
      if (atEdge(right, AxisDirection.right)) AxisDirection.right,
      if (atEdge(top, AxisDirection.up)) AxisDirection.up,
      if (atEdge(bottom, AxisDirection.down)) AxisDirection.down,
    };
    double edgeM(Iterable<String> ids) => ids.map((id) => radius(id) * edgeInset).reduce(math.max);
    double vM(Iterable<String> ids, AxisDirection d) =>
        _anchor.contains(d) ? edgeM(ids) : ids.map((id) => radius(id) + fitMarginV).reduce(math.max);
    double hM(Iterable<String> ids, AxisDirection d, Set<String> named) => _anchor.contains(d)
        ? edgeM(ids)
        : ids.map((id) => radius(id) + (named.contains(id) ? fitMarginNamed : fitMarginSide)).reduce(math.max);
    EdgeInsets base(Set<String> named) => EdgeInsets.fromLTRB(
      hM(left, AxisDirection.left, named),
      vM(top, AxisDirection.up),
      hM(right, AxisDirection.right, named),
      vM(bottom, AxisDirection.down),
    );

    // Primero sin nombres al costado; luego, con los que hayan ido al costado en las columnas de
    // los extremos.
    var m = base(const {});
    _build(m);
    final named = {
      for (final id in [...left, ...right])
        if (labels[id] != null && _nameBeside(id)) id,
    };
    if (named.isNotEmpty) {
      m = base(named);
      _build(m);
    }
    for (var i = 0; i < 12; i++) {
      final need = _overflow();
      if (need.horizontal + need.vertical < 0.01) break;
      double grow(double now, double add, AxisDirection d) => add <= 0 || _anchor.contains(d) ? now : now + add + 0.5;
      final next = EdgeInsets.fromLTRB(
        grow(m.left, need.left, AxisDirection.left),
        grow(m.top, need.top, AxisDirection.up),
        grow(m.right, need.right, AxisDirection.right),
        grow(m.bottom, need.bottom, AxisDirection.down),
      );
      if (next == m || next.horizontal > size.width * 0.8 || next.vertical > size.height * 0.8) break;
      m = next;
      _build(m);
    }
  }

  /// Bordes en los que va pegada una casa `edge` (ese lado no se centra ni se mete).
  Set<AxisDirection> _anchor = const {};

  /// El nombre de [id] va al costado (a la izquierda o a la derecha del círculo).
  bool _nameBeside(String id) {
    final l = labels[id]?.$1;
    if (l == null) return false;
    final p = at[id]!, r = radius(id);
    return l.right <= p.dx - r * 0.5 || l.left >= p.dx + r * 0.5;
  }

  /// Con tuberías: dónde va cada casa con la caja de los centros dentro de [m] (de cada borde al
  /// centro de las casas de ese lado). Cada eje por separado; si un tubo pasara de [maxTube] del
  /// alto, ese eje se encoge y se centra (o se pega al borde de la casa `edge`).
  void _placePipe(EdgeInsets m) {
    final cells = level.layout;
    final c0 = cells.values.map((c) => c.col).reduce(math.min), c1 = cells.values.map((c) => c.col).reduce(math.max);
    final r0 = cells.values.map((c) => c.row).reduce(math.min), r1 = cells.values.map((c) => c.row).reduce(math.max);
    var longC = 0, longR = 0;
    for (final c in level.channels) {
      final a = cells[c.a], b = cells[c.b];
      if (a == null || b == null) continue;
      longC = math.max(longC, (a.col - b.col).abs());
      longR = math.max(longR, (a.row - b.row).abs());
    }
    (double, double) axis(
      int lo,
      int hi,
      double total,
      double mLo,
      double mHi,
      int long,
      AxisDirection dLo,
      AxisDirection dHi,
    ) {
      final room = math.max(0.0, total - mLo - mHi);
      if (hi == lo) return (mLo + room / 2, 0);
      var k = room / (hi - lo);
      if (long > 0) k = math.min(k, maxTube * size.height / long);
      final used = k * (hi - lo);
      final start = _anchor.contains(dLo)
          ? mLo
          : _anchor.contains(dHi)
          ? total - mHi - used
          : mLo + (room - used) / 2;
      return (start, k);
    }

    final (x0, kx) = axis(c0, c1, size.width, m.left, m.right, longC, AxisDirection.left, AxisDirection.right);
    final (y0, ky) = axis(r0, r1, size.height, m.top, m.bottom, longR, AxisDirection.up, AxisDirection.down);
    for (final e in cells.entries) {
      at[e.key] = Offset(x0 + (e.value.col - c0) * kx, y0 + (e.value.row - r0) * ky);
    }
  }

  /// Coloca todo: sin tuberías, la rejilla dentro de [m] (márgenes del papel); con tuberías, la caja
  /// de las casas ([_placePipe]).
  void _build(EdgeInsets m) {
    margins = m;
    at.clear();
    rays.clear();
    lanes.clear();
    labels.clear();
    tubes.clear();
    figureSide.clear();
    _figureAlong.clear();
    _tags.clear();
    _obstacleCache = null;
    if (pipe) {
      _placePipe(m);
    } else {
      // Rejilla por líneas: la columna 0 y la 8, y la fila 0 y la 12, caen sobre el borde del papel
      // (ahí solo va la casa `edge`, cortada por el borde).
      final cw = (size.width - m.horizontal) / (routeCols - 1), ch = (size.height - m.vertical) / (routeRows - 1);
      for (final e in level.layout.entries) {
        at[e.key] = Offset(m.left + e.value.col * cw, m.top + e.value.row * ch);
      }
    }
    for (final c in level.channels) {
      if (!at.containsKey(c.a) || !at.containsKey(c.b)) continue;
      rays.putIfAbsent(c.a, () => []).add(_unit(at[c.b]! - at[c.a]!));
      rays.putIfAbsent(c.b, () => []).add(_unit(at[c.a]! - at[c.b]!));
    }
    if (pipe) {
      dims = PipeDims.forLevel(2 * pipeHouse(size), [
        for (final c in level.channels)
          if (at.containsKey(c.a) && at.containsKey(c.b))
            (_unit(at[c.b]! - at[c.a]!), (ray(c.a, c.b).$2 - ray(c.a, c.b).$1).distance, c.capacity),
      ]);
    }
    for (final c in level.channels) {
      if (!at.containsKey(c.a) || !at.containsKey(c.b)) continue;
      lanes[(c.a, c.b)] = _lane(c, c.a, c.b);
      lanes[(c.b, c.a)] = _lane(c, c.b, c.a);
      if (pipe) {
        final (p, q) = ray(c.a, c.b);
        tubes[c.key] = PipeTube(a: c.a, b: c.b, from: p, to: q, capacity: c.capacity, dims: dims);
      }
    }
    if (pipe) {
      // Primero los nombres sin cifras (para saber cuáles van al costado), luego las cifras del lado
      // contrario y, al final, los nombres de verdad (que no pisen las cifras).
      _withoutFigures = true;
      for (final id in at.keys) {
        labels[id] = _placeName(id);
      }
      final first = Map.of(labels);
      _withoutFigures = false;
      _obstacleCache = null;
      _pickFigureSides(first);
      labels.clear();
      _obstacleCache = null;
    }
    for (final id in at.keys) {
      labels[id] = _placeName(id);
    }
  }

  /// Mientras se colocan los primeros nombres (antes de elegir el lado de las cifras).
  bool _withoutFigures = false;

  /// Cuánto sale del papel por cada lado lo que dibujan las casas ([outline]).
  EdgeInsets _overflow() {
    var l = 0.0, t = 0.0, r = 0.0, b = 0.0;
    for (final id in at.keys) {
      for (final rect in outline(id)) {
        l = math.max(l, -rect.left);
        t = math.max(t, -rect.top);
        r = math.max(r, rect.right - size.width);
        b = math.max(b, rect.bottom - size.height);
      }
    }
    return EdgeInsets.fromLTRB(l, t, r, b);
  }

  /// Lo que dibuja la casa [id] y no puede salir del papel: su círculo (con el aro de la ruta
  /// buena), su nombre y, con tuberías, sus cifras.
  /// (La casa `edge` sale a propósito: solo cuentan su nombre y su cifra.)
  List<Rect> outline(String id) => [
    if (!isEdge(id)) Rect.fromCircle(center: at[id]!, radius: radius(id) + 4),
    if (labels[id] != null) labels[id]!.$1,
    for (final t in tubes.values)
      if (t.a == id) pipeFigureRect(t.a, t.b, figure) else if (t.b == id) pipeFigureRect(t.b, t.a, figure),
  ];

  /// Márgenes de la rejilla dentro del papel (cero sin tuberías).
  EdgeInsets margins = EdgeInsets.zero;

  /// Medidas de los tubos de este nivel (con tuberías).
  PipeDims dims = PipeDims.base;

  final Size size;
  final RouteLevel level;
  final Map<String, RouteNode> nodes;
  final Map<String, String> names;

  /// Ancho y alto de un texto en la letra de los nombres (con la escala de texto).
  final Size Function(String text) measure;

  /// Tamaño de una cifra de dos dígitos (con la escala de texto): lo que no pueden pisar los nombres.
  final Size figure;

  final Map<String, Offset> at = {};
  final Map<String, List<Offset>> rays = {};
  final Map<(String, String), RouteLane> lanes = {};
  final Map<String, (Rect, String)> labels = {};

  /// Con tuberías (`ROUTE_PIPE`): cada canal es un tubo con las gotas dentro.
  final bool pipe;
  final Map<String, PipeTube> tubes = {};

  /// De qué lado del tubo van sus dos cifras: +1, a la derecha de `a` hacia `b` (`tube.n`); -1, a la
  /// izquierda.
  final Map<String, double> figureSide = {};

  /// Centro de la cifra de [owner] en su tubo con [other], de [size] de tamaño: junto a su casa
  /// (a [figureClear] de su círculo como poco), fuera de la pared, del lado de [figureSide].
  Offset pipeFigure(String owner, String other, Size size) {
    final key = channelKey(owner, other);
    final t = tubes[key]!;
    final side = t.n * (figureSide[key] ?? 1);
    final along = t.u.dx.abs() * size.width / 2 + t.u.dy.abs() * size.height / 2;
    final across = side.dx.abs() * size.width / 2 + side.dy.abs() * size.height / 2;
    final mouth = owner == t.a ? t.from : t.to;
    final dir = owner == t.a ? t.u : -t.u;
    final base = mouth + side * (dims.inner + PipeDims.wall + PipeDims.figureGap + across);
    final k = _figureAlong.putIfAbsent((owner, other, size), () {
      // Se aleja de la casa por el tubo hasta quedar a [figureClear] de su círculo.
      final p = at[owner]!, r = radius(owner) + figureClear;
      var k = along + 3;
      for (var i = 0; i < 80; i++) {
        final rect = Rect.fromCenter(center: base + dir * k, width: size.width, height: size.height);
        final dx = math.max(0.0, math.max(rect.left - p.dx, p.dx - rect.right));
        final dy = math.max(0.0, math.max(rect.top - p.dy, p.dy - rect.bottom));
        if (dx * dx + dy * dy >= r * r) break;
        k += 0.5;
      }
      return k;
    });
    return base + dir * k;
  }

  /// Lo menos entre una cifra y el círculo de su casa.
  static const figureClear = 8.0;
  final Map<(String, String, Size), double> _figureAlong = {};

  Rect pipeFigureRect(String owner, String other, Size size) =>
      Rect.fromCenter(center: pipeFigure(owner, other, size), width: size.width, height: size.height);

  /// Para cada tubo, el lado de las cifras: el contrario al de los nombres que van al costado de
  /// sus casas ([names]: los nombres colocados sin cifras), y el que menos choca con casas,
  /// nombres, otros tubos y el borde; si empatan, el de fuera (lejos del centro de las casas); si
  /// también, a la derecha de `a`.
  void _pickFigureSides(Map<String, (Rect, String)> names) {
    final houses = [for (final e in at.entries) Rect.fromCircle(center: e.value, radius: radius(e.key) + 1)];
    final centroid = at.values.fold(Offset.zero, (s, p) => s + p) / math.max(1, at.length).toDouble();
    // Hacia dónde va el nombre de cada casa (cero si va encima o debajo del tubo, en su eje).
    Offset nameDir(String id) {
      final l = names[id]?.$1;
      if (l == null) return Offset.zero;
      final d = l.center - at[id]!;
      return d.distance == 0 ? Offset.zero : d / d.distance;
    }

    for (final e in tubes.entries) {
      final t = e.value;
      final strips = [
        for (final o in tubes.entries)
          if (o.key != e.key) ..._strip(o.value.from, o.value.to, dims.inner + PipeDims.wall + 1),
      ];
      int score(double side) {
        figureSide[e.key] = side;
        _figureAlong.clear();
        final sv = t.n * side;
        var bad = 0;
        for (final (o, x) in [(t.a, t.b), (t.b, t.a)]) {
          final r = pipeFigureRect(o, x, figure);
          if (!_inside(r)) bad += 2;
          bad += houses.where((h) => h.overlaps(r)).length * 2;
          bad += names.values.where((n) => n.$1.overlaps(r)).length * 2;
          if (strips.any((s) => s.overlaps(r))) bad++;
          // Del lado contrario al nombre de su casa, si va al costado del tubo.
          final nd = nameDir(o);
          if (nd.dx * sv.dx + nd.dy * sv.dy > 0.5) bad += 3;
        }
        return bad;
      }

      final right = score(1), left = score(-1);
      double side;
      if (right != left) {
        side = right < left ? 1 : -1;
      } else {
        final mid = (t.from + t.to) / 2 - centroid;
        final d = mid.dx * t.n.dx + mid.dy * t.n.dy;
        side = d.abs() < 1 ? 1 : d.sign;
      }
      figureSide[e.key] = side;
    }
    _figureAlong.clear();
  }

  static Offset _unit(Offset d) => d.distance == 0 ? const Offset(0, -1) : d / d.distance;

  double radius(String id) {
    final big = nodes[id]?.big ?? false;
    if (pipe) return pipeHouse(size) * (big ? bigScale : 1);
    return big ? RouteDims.bigHouse : RouteDims.house;
  }

  /// `s`: dónde empiezan los carriles de una casa, desde su centro. max(radio + 8, 14 / tan(θ/2) +
  /// 12), con θ el ángulo más pequeño entre dos rayas de la casa.
  double s(String id) {
    final r = rays[id] ?? const [];
    var theta = math.pi;
    for (var i = 0; i < r.length; i++) {
      for (var j = i + 1; j < r.length; j++) {
        final cos = (r[i].dx * r[j].dx + r[i].dy * r[j].dy).clamp(-1.0, 1.0);
        theta = math.min(theta, math.acos(cos));
      }
    }
    final byAngle = theta >= math.pi - 1e-6 ? 0.0 : 14 / math.tan(theta / 2) + 12;
    return math.max(radius(id) + 8, byAngle);
  }

  RouteLane _lane(RouteChannel c, String owner, String other) {
    final a = at[owner]!, b = at[other]!;
    final u = _unit(b - a);
    final sa = s(owner), sb = s(other);
    return RouteLane(
      owner: owner,
      other: other,
      base: a + u * sa,
      u: u,
      length: math.max(0, (b - a).distance - sa - sb),
      capacity: c.capacity,
    );
  }

  /// La raya de un canal, de borde a borde de los círculos.
  (Offset, Offset) ray(String a, String b) {
    final u = _unit(at[b]! - at[a]!);
    return (at[a]! + u * radius(a), at[b]! - u * radius(b));
  }

  /// Gotas en camino de [from] a [to] (nivel `split`): sitios para las que caben a lo largo del
  /// carril (min(capacidad, importe)), centrados en él, desde el lado de quien manda.
  int heldSlots(String from, String to) {
    final lane = lanes[(from, to)]!;
    return math.max(1, math.min(lane.capacity, level.amount));
  }

  double heldSlot(String from, String to) {
    final lane = lanes[(from, to)]!;
    return math.min(13.0, lane.length / heldSlots(from, to));
  }

  /// Si no caben como gotas, las que esperan son una barra hueca.
  bool heldBar(String from, String to) => heldSlot(from, to) < RouteDims.heldMinSlot;

  /// Centro de la gota en camino [k] (0 = la más cercana a quien manda), sobre la raya.
  Offset heldPos(String from, String to, double k) {
    final lane = lanes[(from, to)]!;
    final slot = heldSlot(from, to);
    return lane.base + lane.u * (lane.length / 2 + slot * (k + 0.5 - heldSlots(from, to) / 2));
  }

  /// La cifra de las gotas en camino de [from] a [to]: en el centro del carril, fuera de las filas
  /// de quien recibe (su borde interior, a [RouteDims.figureGap] de ellas), de [size] de tamaño.
  Rect heldFigureRect(String from, String to, Size size) {
    final lane = lanes[(from, to)]!, recv = lanes[(to, from)]!;
    final half = recv.n.dx.abs() * size.width / 2 + recv.n.dy.abs() * size.height / 2;
    final c = lane.base + lane.u * (lane.length / 2) + recv.n * (recv.extent + RouteDims.figureGap + half);
    return Rect.fromCenter(center: c, width: size.width, height: size.height);
  }

  /// Tramos por los que puede ir un pago (en su sentido): donde puede haber gotas en camino.
  late final Set<(String, String)> paidHops = {
    for (final r in level.routes)
      for (var k = 0; k + 1 < r.path.length; k++) (r.path[k], r.path[k + 1]),
  };

  /// Lo que no se puede pisar: los círculos, las rayas, los carriles con sus gotas y cifras y, en
  /// el nivel `split`, la cifra de las gotas en camino.
  List<Rect> get _obstacles => _obstacleCache ??= pipe
      ? _pipeObstacles()
      : [
          if (level.split)
            for (final (a, b) in paidHops)
              if (lanes.containsKey((a, b))) heldFigureRect(a, b, figure),
          for (final e in at.entries) Rect.fromCircle(center: e.value, radius: radius(e.key) + 1),
          for (final c in level.channels)
            if (at.containsKey(c.a) && at.containsKey(c.b)) ...[
              ..._strip(ray(c.a, c.b).$1, ray(c.a, c.b).$2, 2),
              for (final l in [lanes[(c.a, c.b)]!, lanes[(c.b, c.a)]!])
                if (l.length > 0) ...[
                  ..._strip(l.base + l.n * (l.extent / 2), l.end + l.n * (l.extent / 2), l.extent / 2 + 1),
                  l.figureRect(figure),
                ],
            ],
        ];

  List<Rect>? _obstacleCache;

  /// Con tuberías: los círculos, los tubos y las cifras.
  List<Rect> _pipeObstacles() => [
    for (final e in at.entries) Rect.fromCircle(center: e.value, radius: radius(e.key) + 1),
    for (final t in tubes.values) ...[
      ..._strip(t.from, t.to, dims.inner + PipeDims.wall + 1),
      if (!_withoutFigures) ...[pipeFigureRect(t.a, t.b, figure), pipeFigureRect(t.b, t.a, figure)],
    ],
  ];

  /// Un segmento con [half] dp a cada lado, como rectángulos (uno si es recto; si es diagonal,
  /// varios pequeños a lo largo).
  static List<Rect> _strip(Offset p, Offset q, double half) {
    final d = q - p;
    if (d.dx.abs() < 0.5 || d.dy.abs() < 0.5) return [Rect.fromPoints(p, q).inflate(half)];
    final n = math.max(2, (d.distance / 4).ceil());
    return [for (var k = 0; k <= n; k++) Rect.fromCircle(center: Offset.lerp(p, q, k / n)!, radius: half)];
  }

  bool _collides(Rect r) => _obstacles.any((o) => o.overlaps(r));

  bool _inside(Rect r) => r.left >= 0 && r.top >= 0 && r.right <= size.width && r.bottom <= size.height;

  /// [text] en dos líneas, partido por el espacio que deja la línea más larga más corta.
  static String split2(String text, Size Function(String) measure) {
    final words = text.split(' ');
    if (words.length < 2) return text;
    String best = text;
    var bestW = double.infinity;
    for (var i = 1; i < words.length; i++) {
      final a = words.sublist(0, i).join(' '), b = words.sublist(i).join(' ');
      final w = math.max(measure(a).width, measure(b).width);
      if (w < bestW) {
        bestW = w;
        best = '$a\n$b';
      }
    }
    return best;
  }

  /// Los sitios del nombre, en orden: debajo (si no sale una raya hacia abajo), encima (si no sale
  /// hacia arriba) y al lado con más sitio.
  List<String> _sides(String id) {
    final r = rays[id] ?? const [];
    final cos40 = math.cos(40 * math.pi / 180);
    bool towards(Offset d) => r.any((v) => v.dx * d.dx + v.dy * d.dy > cos40);
    final p = at[id]!;
    final sides = [if (!towards(const Offset(0, 1))) 'below', if (!towards(const Offset(0, -1))) 'above'];
    final lr = [if (!towards(const Offset(1, 0))) 'right', if (!towards(const Offset(-1, 0))) 'left']
      ..sort((a, b) => (a == 'left' ? -p.dx : p.dx - size.width).compareTo(b == 'left' ? -p.dx : p.dx - size.width));
    return [...sides, ...lr];
  }

  Rect _rectAt(String id, String side, Size t) {
    final p = at[id]!, r = radius(id);
    Rect rect = switch (side) {
      'below' => Rect.fromLTWH(p.dx - t.width / 2, p.dy + r + 2, t.width, t.height),
      'above' => Rect.fromLTWH(p.dx - t.width / 2, p.dy - r - 2 - t.height, t.width, t.height),
      'right' => Rect.fromLTWH(p.dx + r + 4, p.dy - t.height / 2, t.width, t.height),
      _ => Rect.fromLTWH(p.dx - r - 4 - t.width, p.dy - t.height / 2, t.width, t.height),
    };
    // Arriba o abajo, se corre hacia dentro del papel; al lado, también en vertical.
    if (side == 'below' || side == 'above') {
      final dx = rect.left < 0 ? -rect.left : (rect.right > size.width ? size.width - rect.right : 0.0);
      rect = rect.shift(Offset(dx, 0));
    } else {
      final dy = rect.top < 0 ? -rect.top : (rect.bottom > size.height ? size.height - rect.bottom : 0.0);
      rect = rect.shift(Offset(0, dy));
    }
    return rect;
  }

  (Rect, String) _placeName(String id) {
    final name = names[id] ?? '';
    final one = measure(name);
    // Con tuberías, el nombre del jugador, siempre debajo (dentro del papel).
    if (pipe && (nodes[id]?.player ?? false)) {
      final r = _rectAt(id, 'below', one);
      return (r.shift(Offset(0, math.min(0, size.height - r.bottom))), name);
    }
    final twoText = split2(name, measure);
    final two = twoText == name ? one : _measureLines(twoText);
    final sides = _sides(id);
    final taken = [for (final l in labels.values) l.$1];
    bool ok(Rect r) => _inside(r) && !_collides(r) && !taken.any((t) => t.overlaps(r));
    for (final side in sides.isEmpty ? const ['below'] : sides) {
      final r1 = _rectAt(id, side, one);
      if (ok(r1)) return (r1, name);
      final r2 = _rectAt(id, side, two);
      if (ok(r2)) return (r2, twoText);
    }
    // Ni debajo, ni encima, ni al lado: en diagonal, alejándose de la casa hasta un sitio limpio.
    for (final d in const [Offset(-1, 1), Offset(1, 1), Offset(-1, -1), Offset(1, -1)]) {
      for (final t in [one, two]) {
        for (var dist = radius(id) * 0.7; dist < radius(id) + 40; dist += 2) {
          final p = at[id]! + d * dist;
          final r = Rect.fromLTWH(
            d.dx > 0 ? p.dx : p.dx - t.width,
            d.dy > 0 ? p.dy : p.dy - t.height,
            t.width,
            t.height,
          );
          if (ok(r)) return (r, identical(t, one) ? name : twoText);
        }
      }
    }
    // Sin sitio limpio: el primer lado, en dos líneas (la letra se encoge si hace falta).
    final side = sides.isEmpty ? 'below' : sides.first;
    final r = _rectAt(id, side, two);
    return (
      Rect.fromLTRB(
        math.max(0, r.left),
        math.max(0, r.top),
        math.min(size.width, r.right),
        math.min(size.height, r.bottom),
      ),
      twoText,
    );
  }

  Size _measureLines(String text) {
    final lines = text.split('\n').map(measure).toList();
    return Size(lines.map((s) => s.width).reduce(math.max), lines.fold(0.0, (h, s) => h + s.height));
  }

  /// Sitio de la etiqueta "N de total" junto a [id], de [tag] de tamaño: encima del nombre si va
  /// encima (o encima del círculo si el nombre va debajo); si ahí no cabe, abajo a la derecha, abajo
  /// a la izquierda, arriba a un lado o al lado: en cada dirección se aleja de la casa hasta que no
  /// pisa casas, nombres, rayas ni carriles.
  Rect tagRect(String id, Size tag) => _tags.putIfAbsent((id, tag), () => _tagRect(id, tag));
  final Map<(String, Size), Rect> _tags = {};

  Rect _tagRect(String id, Size tag) {
    final p = at[id]!, r = radius(id);
    final name = labels[id]?.$1;
    final top = name != null && name.bottom <= p.dy - r ? name.top : p.dy - r;
    final above = Rect.fromLTWH(p.dx - tag.width / 2, top - 3 - tag.height, tag.width, tag.height);
    final names = [for (final l in labels.values) l.$1];
    bool clear(Rect c) => _inside(c) && !_collides(c) && !names.any((n) => n.overlaps(c));
    if (clear(above)) return above;
    const dirs = [
      Offset(1, 1),
      Offset(-1, 1),
      Offset(1, -1),
      Offset(-1, -1),
      Offset(1, 0),
      Offset(-1, 0),
      Offset(0, 1),
    ];
    for (final d in dirs) {
      for (var dist = r; dist < r + 70; dist += 2) {
        // La esquina de la etiqueta más cercana a la casa, a [dist] en esa dirección.
        final corner = p + Offset(d.dx * dist, d.dy * dist);
        final left = d.dx > 0 ? corner.dx : (d.dx < 0 ? corner.dx - tag.width : corner.dx - tag.width / 2);
        final topY = d.dy > 0 ? corner.dy : (d.dy < 0 ? corner.dy - tag.height : corner.dy - tag.height / 2);
        final c = Rect.fromLTWH(left, topY, tag.width, tag.height);
        if (clear(c)) return c;
      }
    }
    // Ni así: el sitio limpio más cercano a la casa, en cualquier dirección (con letra grande, las
    // gotas en dos filas dejan menos sitio en diagonal).
    Rect? best;
    var bestD = double.infinity;
    for (var dy = -150.0; dy <= 150; dy += 4) {
      for (var dx = -150.0; dx <= 150; dx += 4) {
        final c = Rect.fromCenter(center: p + Offset(dx, dy), width: tag.width, height: tag.height);
        final d = dx * dx + dy * dy;
        if (d < bestD && clear(c)) {
          best = c;
          bestD = d;
        }
      }
    }
    if (best != null) return best;
    // Sin sitio limpio: abajo a la derecha, dentro del papel.
    final c = Rect.fromLTWH(p.dx + r, p.dy + r * 0.5, tag.width, tag.height);
    return c.shift(Offset(math.min(0, size.width - c.right), math.min(0, size.height - c.bottom)));
  }
}

class RouteView extends StatefulWidget {
  const RouteView({
    super.key,
    required this.spec,
    required this.text,
    required this.onComplete,
    this.initialLog = const [],
    this.onLog,
    this.pipe = routePipeOn,
  });

  final RouteSpec spec;

  /// Con tuberías (en pruebas): por defecto, lo que diga `--dart-define=ROUTE_PIPE=1`.
  final bool pipe;
  final String Function(GText) text;
  final VoidCallback onComplete;
  final List<String> initialLog;
  final void Function(List<String> log)? onLog;

  @override
  State<RouteView> createState() => _RouteViewState();
}

class _RouteViewState extends State<RouteView> with TickerProviderStateMixin {
  late final RouteGame game = RouteGame(widget.spec)..replay(widget.initialLog);
  late final Map<String, RouteNode> nodes = {for (final n in widget.spec.nodes) n.id: n};
  Timer? _hintTimer;
  bool _hint = false;

  /// La secuencia de las gotas en marcha (null en reposo) y su único controlador.
  RouteMotion? _motion;

  /// Lo mismo con tuberías.
  PipeMotion? _pipeMotion;
  late final AnimationController _seq = AnimationController(vsync: this)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _endSequence();
    });

  /// Cambia cada vez que cambia la partida: el painter solo se repinta entonces (o con la
  /// animación).
  int _rev = 0;

  /// Destello del botón cuando pasa a **Mandar** y parpadeo del tramo sin sitio.
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  /// Latido de las gotas en camino: un temporizador lento (no un controlador a 60 fps).
  final ValueNotifier<int> _beat = ValueNotifier(0);
  Timer? _beatTimer;

  /// El plano del último tamaño y nivel (se calcula una vez) y las cifras ya maquetadas.
  RoutePlan? _planCache;
  Object? _planKey;
  _Figures? _figures;

  /// Con tuberías: alto de la franja de los globos en este nivel y su clave (nivel, ancho, letra).
  double? _band;
  Object? _bandKey;

  bool get _reduced => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Alto de la franja de los globos (entre el título y el papel). Sin tuberías, [routeBubbleBand]
  /// siempre. Con tuberías, el del globo más alto que puede salir en este nivel (hasta
  /// [routeBubbleBand]): si sobra sitio, el papel sube y el plano gana alto. Se calcula al empezar
  /// el nivel y no cambia hasta el siguiente, así que el plano no se recoloca a mitad de nivel ni
  /// durante una animación.
  double _bandHeight(BuildContext context, double width) {
    if (!widget.pipe) return routeBubbleBand;
    final key = (game.level, width, MediaQuery.textScalerOf(context), DefaultTextStyle.of(context).style.fontFamily);
    if (_bandKey == key) return _band!;
    final b = game.bubblesOf(game.level);
    var h = 0.0;
    for (final s in b.says) {
      // Con la flecha de "pasa al siguiente": cada globo sale así al menos una vez.
      h = math.max(h, TableBubble.heightFor(context, name: name(s.name), text: t(s.text), more: true, width: width));
    }
    for (final g in b.hints) {
      h = math.max(h, TableBubble.heightFor(context, text: t(g), width: width));
    }
    _bandKey = key;
    return _band = math.min(routeBubbleBand, h.ceilToDouble());
  }

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _beatTimer?.cancel();
    _seq.dispose();
    _flash.dispose();
    _blink.dispose();
    _beat.dispose();
    _figures?.dispose();
    super.dispose();
  }

  String t(GText g) => widget.text(g);
  String label(String k) => widget.spec.labels[k] == null ? '' : t(widget.spec.labels[k]!);

  /// Nombre de una casa en los globos y los botones.
  String name(String id) {
    final n = nodes[id];
    if (n == null) return '';
    return n.player || n.name == null ? label('you') : t(n.name!);
  }

  /// Nombre en el plano: el del jugador, cortado a 10 letras con "…".
  String planName(String id) {
    final s = name(id);
    if (!(nodes[id]?.player ?? false) || s.characters.length <= RouteDims.nameChars) return s;
    return '${s.characters.take(RouteDims.nameChars)}…';
  }

  void _arm() {
    _hintTimer?.cancel();
    _hint = false;
    if (game.phase == RoutePhase.pay || game.phase == RoutePhase.receive) {
      _hintTimer = Timer(routeHintDelay, () {
        if (mounted) setState(() => _hint = true);
      });
    }
  }

  static Map<String, Map<String, int>> _copy(Map<String, Map<String, int>> m) => {
    for (final e in m.entries) e.key: Map.of(e.value),
  };

  void _do(void Function() f) {
    final phase = game.phase, level = game.level, splitOn = game.splitOn, parts = game.parts;
    final logged = game.log.length;
    // El estado de antes: la secuencia va de aquí al de después.
    final water = _copy(game.water), held = _copy(game.held);
    setState(() {
      f();
      _rev++;
      if (game.level != level) _stopSequence();
    });
    if (game.log.length != logged) widget.onLog?.call(List.of(game.log));
    if (game.phase != phase || game.level != level) _arm();
    if (_reduced) {
      if (game.phase == RoutePhase.flowing) {
        setState(() {
          game.runFlow();
          _rev++;
        });
        _arm();
      }
    } else {
      if (game.splitOn && !splitOn) _flash.forward(from: 0);
      if (game.greyBlink && !_blink.isAnimating) _blink.forward(from: 0);
      final part = game.parts != parts ? game.lastPart : null;
      final flow = game.phase == RoutePhase.flowing ? game.flow : null;
      if (part != null || flow != null) _startSequence(water, held, part, flow);
    }
    _syncBeat();
    if (game.phase == RoutePhase.done) widget.onComplete();
  }

  void _startSequence(
    Map<String, Map<String, int>> water,
    Map<String, Map<String, int>> held,
    List<RouteMove>? part,
    RouteFlow? flow,
  ) {
    if (widget.pipe) {
      final pm = PipeMotion.build(
        channels: game.current.channels,
        water: water,
        held: held,
        part: part,
        flow: flow,
        payee: game.current.to,
      );
      setState(() => _pipeMotion = pm);
      _seq
        ..duration = Duration(milliseconds: pm.total.ceil())
        ..forward(from: 0);
      return;
    }
    final plan = _planCache;
    final m = RouteMotion.build(
      water: water,
      held: held,
      rowsOf: (owner, other) => plan?.lanes[(owner, other)]?.rows ?? 1,
      part: part,
      flow: flow,
      payee: game.current.to,
    );
    setState(() => _motion = m);
    _seq
      ..duration = Duration(milliseconds: m.total.ceil())
      ..forward(from: 0);
  }

  void _stopSequence() {
    _seq.stop();
    _motion = null;
    _pipeMotion = null;
  }

  /// Al acabar la secuencia: el pago se aplica de verdad (sale su globo) y las gotas quedan en
  /// reposo en su carril.
  void _endSequence() {
    if (!mounted || (_motion == null && _pipeMotion == null)) return;
    final splitOn = game.splitOn;
    setState(() {
      _motion = null;
      _pipeMotion = null;
      _rev++;
      if (game.phase == RoutePhase.flowing) game.runFlow();
    });
    if (game.splitOn && !splitOn) _flash.forward(from: 0);
    _arm();
    _syncBeat();
  }

  /// El latido va solo mientras hay gotas esperando en camino (y con animaciones).
  void _syncBeat() {
    final on = !_reduced && game.held.values.any((h) => h.values.any((n) => n > 0));
    if (on == (_beatTimer != null)) return;
    setState(() {
      _beatTimer?.cancel();
      _beatTimer = on ? Timer.periodic(routeBeatTick, (_) => _beat.value++) : null;
    });
  }

  static Widget _payRow(Widget pay, Widget clear) => Row(
    children: [
      Expanded(flex: 3, child: pay),
      const SizedBox(width: 8),
      Expanded(flex: 2, child: clear),
    ],
  );

  /// Con tuberías: todos los botones que pueden salir en este nivel, sin acción ni clave (no se
  /// ven ni se tocan; los buscadores de los tests tampoco los ven). Junto a los de ahora, en un
  /// [IndexedStack], dan a la zona de los botones el alto del más alto: así el papel no cambia de
  /// tamaño a mitad de nivel (un botón de dos líneas, con letra grande, lo encogía al trazar y lo
  /// estiraba al empezar a cruzar las gotas, y el plano se recolocaba).
  List<Widget> _levelButtons() {
    final lv = game.current;
    final pays = [
      if (lv.receive)
        '${label('pay')} ${lv.makeRoomAmount} a ${name(lv.makeRoomTo ?? '')}'
      else
        '${label('pay')} ${lv.amount} a ${name(lv.to)}',
      if (lv.split) ...[label('part'), for (var k = 1; k <= lv.amount; k++) '${label('part')} $k'],
    ];
    return [
      TableButton(label('next'), onPressed: null),
      for (final p in pays)
        _payRow(TableButton(p, onPressed: null), TableButton(label('clear'), primary: false, onPressed: null)),
      if (lv.receive) TableButton('${label('receive')} ${lv.amount}', onPressed: null),
      if (game.level == widget.spec.levels.length - 1) TableButton(label('finish'), onPressed: null),
    ];
  }

  Widget _payButton() {
    final String text;
    if (game.sendsPart) {
      text = game.canPay ? '${label('part')} ${game.partFor(game.path)}' : label('part');
    } else {
      text = '${label('pay')} ${game.payAmount} a ${name(game.payTo)}';
    }
    final button = TableButton(
      text,
      key: const ValueKey('route-pay'),
      onPressed: game.canPay ? () => _do(() => game.pay()) : null,
    );
    return AnimatedBuilder(
      animation: _flash,
      builder: (context, child) {
        final v = _flash.isAnimating ? math.sin(_flash.value * math.pi * 3).abs() : 0.0;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              if (v > 0) BoxShadow(color: Colors.white.withValues(alpha: 0.8 * v), blurRadius: 14, spreadRadius: 3),
            ],
          ),
          child: child,
        );
      },
      child: button,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lv = game.current;
    final say = game.phase == RoutePhase.talk ? game.talk.firstOrNull : null;
    final pinned = game.phase == RoutePhase.pay || game.phase == RoutePhase.receive ? game.pinned : null;
    final buttons = <Widget>[];
    switch (game.phase) {
      case RoutePhase.pay:
        buttons.add(
          _payRow(
            _payButton(),
            TableButton(
              label('clear'),
              key: const ValueKey('route-clear'),
              primary: false,
              onPressed: game.path.isEmpty ? null : () => _do(game.clear),
            ),
          ),
        );
      case RoutePhase.receive:
        buttons.add(
          TableButton(
            '${label('receive')} ${lv.amount}',
            key: const ValueKey('route-receive'),
            onPressed: () => _do(() => game.receive()),
          ),
        );
      case RoutePhase.next:
        buttons.add(TableButton(label('next'), key: const ValueKey('route-next'), onPressed: () => _do(game.next)));
      case RoutePhase.finish:
        if (say == null) {
          buttons.add(
            TableButton(label('finish'), key: const ValueKey('route-finish'), onPressed: () => _do(game.finish)),
          );
        }
      // Con un globo a la vista, también un botón: tocar el papel pasa el globo, pero no todo el
      // mundo lo adivina (en Linux, la persona se quedó parada aquí).
      case RoutePhase.talk:
        buttons.add(TableButton(label('next'), key: const ValueKey('route-talk-next'), onPressed: () => _do(game.tap)));
      case RoutePhase.flowing || RoutePhase.done:
        // Sin botón, el mismo hueco: que el papel no salte mientras cruzan las gotas.
        buttons.add(const SizedBox(height: 48));
    }
    final hint = game.hint;

    return GestureDetector(
      key: const ValueKey('route-paper'),
      behavior: HitTestBehavior.opaque,
      onTap: game.phase == RoutePhase.talk ? () => _do(game.tap) : null,
      child: ColoredBox(
        color: const Color(0xFF15181B),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 36,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          lv.title == null ? '' : t(lv.title!),
                          key: ValueKey('route-level-${lv.id}'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: hand(18, color: Colors.white70),
                        ),
                      ),
                      if (game.phase == RoutePhase.pay || game.phase == RoutePhase.receive)
                        IconButton(
                          key: const ValueKey('route-hint'),
                          tooltip: UiStrings.hintButton,
                          onPressed: () => setState(() => _hint = true),
                          icon: const Icon(Icons.help_outline, color: Colors.white),
                        ),
                    ],
                  ),
                ),
                LayoutBuilder(
                  builder: (context, box) => SizedBox(
                    height: _bandHeight(context, box.maxWidth),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: SingleChildScrollView(
                        child: say != null
                            ? TableBubble(
                                key: const ValueKey('route-say'),
                                name: name(say.name),
                                text: t(say.text),
                                more: true,
                              )
                            : _hint && hint != null
                            ? TableBubble(key: const ValueKey('route-hint-text'), text: t(hint))
                            : pinned != null
                            ? TableBubble(
                                key: const ValueKey('route-pinned'),
                                name: name(pinned.name),
                                text: t(pinned.text),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: TablePaper(
                    padding: EdgeInsets.zero,
                    child: LayoutBuilder(builder: (context, box) => _plan(context, box.biggest)),
                  ),
                ),
                const SizedBox(height: 8),
                if (widget.pipe)
                  IndexedStack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: buttons,
                      ),
                      ..._levelButtons(),
                    ],
                  )
                else
                  ...buttons,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _plan(BuildContext context, Size size) {
    final lv = game.current;
    final scaler = MediaQuery.textScalerOf(context);
    final nameStyle = hand(widget.pipe ? RoutePlan.pipeNameSize(size) : RouteDims.nameSize);
    Size measure(String s) {
      final tp = TextPainter(
        text: TextSpan(text: s, style: nameStyle),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      return Size(tp.width + 2, tp.height);
    }

    final inLevel = game.nodesInLevel;
    final fontFamily = DefaultTextStyle.of(context).style.fontFamily;
    final key = (size, game.level, scaler, fontFamily);
    if (_planKey != key || _figures == null) {
      _figures?.dispose();
      _figures = _Figures(scaler, fontFamily);
      _planCache = RoutePlan(
        size: size,
        level: lv,
        nodes: nodes,
        names: {for (final id in inLevel) id: planName(id)},
        measure: measure,
        figure: _figures!.size('88'),
        pipe: widget.pipe,
      );
      _planKey = key;
    }
    final plan = _planCache!;
    final lit = {for (final r in game.litRoutes) ...r};
    final showTag = lv.split && game.sent > 0 && game.held.isNotEmpty;
    final tagText = '${game.sent} ${label('of')} ${lv.amount}';
    final tagStyle = TextStyle(color: RouteColors.mine, fontSize: RouteDims.figureSize, fontWeight: FontWeight.w700);
    Rect? tag;
    if (showTag && plan.at.containsKey(lv.to)) {
      final tp = TextPainter(
        text: TextSpan(text: tagText, style: tagStyle),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      tag = plan.tagRect(lv.to, Size(tp.width + 12, tp.height + 6));
    }

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(
          child: CustomPaint(
            key: const ValueKey('route-plan'),
            painter: widget.pipe
                ? _PipePainter(
                    plan: plan,
                    game: game,
                    player: widget.spec.player,
                    motion: _pipeMotion,
                    seq: _seq,
                    blink: _blink,
                    beat: _beat,
                    beating: _beatTimer != null,
                    figures: _figures!,
                    rev: _rev,
                  )
                : _StreetsPainter(
                    plan: plan,
                    game: game,
                    player: widget.spec.player,
                    motion: _motion,
                    seq: _seq,
                    blink: _blink,
                    beat: _beat,
                    beating: _beatTimer != null,
                    figures: _figures!,
                    rev: _rev,
                  ),
          ),
        ),
        for (final id in inLevel)
          if (plan.at.containsKey(id)) ...[
            _houseAt(plan, id, lit.contains(id)),
            Positioned.fromRect(
              rect: plan.labels[id]!.$1,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _do(() => game.touch(id)),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    plan.labels[id]!.$2,
                    key: ValueKey('route-name-$id'),
                    textAlign: TextAlign.center,
                    style: nameStyle,
                  ),
                ),
              ),
            ),
          ],
        if (tag != null)
          Positioned.fromRect(
            rect: tag,
            child: CustomPaint(
              key: const ValueKey('route-part-tag'),
              painter: const _DashedBox(),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(tagText, style: tagStyle),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _houseAt(RoutePlan plan, String id, bool lit) {
    final node = nodes[id]!;
    final p = plan.at[id]!;
    final r = plan.radius(id);
    final hit = math.max(r * 2, 48.0);
    if (plan.isEdge(id)) {
      // Cortada por el borde: sin aro de selección, y la zona de toque, entera dentro del papel.
      final box = Rect.fromCenter(center: p, width: hit, height: hit);
      final dx = box.left < 0 ? -box.left : math.min(0.0, plan.size.width - box.right);
      final dy = box.top < 0 ? -box.top : math.min(0.0, plan.size.height - box.bottom);
      return Positioned.fill(
        child: Stack(
          // Del tamaño del papel: recorta la parte de la casa que queda fuera.
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned.fromRect(
              rect: box,
              child: IgnorePointer(
                child: _House(node: node, radius: r, selected: false, lit: false, onTap: null),
              ),
            ),
            Positioned.fromRect(
              rect: box.shift(Offset(dx, dy)),
              child: GestureDetector(
                key: ValueKey('route-node-${node.id}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _do(() => game.touch(id)),
              ),
            ),
          ],
        ),
      );
    }
    return Positioned(
      left: p.dx - hit / 2,
      top: p.dy - hit / 2,
      width: hit,
      height: hit,
      child: _House(
        node: node,
        radius: r,
        selected: game.path.contains(id),
        lit: lit,
        onTap: () => _do(() => game.touch(id)),
      ),
    );
  }
}

/// Una casa: círculo de 40 dp (56 la grande) con la seña, el icono o, la del jugador, un punto.
class _House extends StatelessWidget {
  const _House({
    required this.node,
    required this.radius,
    required this.selected,
    required this.lit,
    required this.onTap,
  });

  final RouteNode node;
  final double radius;
  final bool selected;
  final bool lit;

  /// Sin [onTap], solo el dibujo (la casa `edge` con tuberías tiene su zona de toque aparte).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final side = radius * 2;
    final inner = side - 14;
    final circle = Center(
      child: Container(
        width: side + (lit ? 8 : 0),
        height: side + (lit ? 8 : 0),
        decoration: lit
            ? BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: TableInk.orange, width: 3),
              )
            : null,
        alignment: Alignment.center,
        child: Container(
          width: side,
          height: side,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFDCD6C8) : TableInk.paper,
            shape: BoxShape.circle,
            border: Border.all(color: TableInk.ink, width: selected ? RouteDims.traced : RouteDims.ray),
          ),
          alignment: Alignment.center,
          child: node.icon != null
              ? ClipOval(child: AppIcon(node.icon!, size: inner))
              : node.sign != null
              ? SizedBox.square(
                  dimension: inner,
                  child: KitObject('sign-${node.sign}', width: inner),
                )
              : node.player
              ? Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(color: TableInk.ink, shape: BoxShape.circle),
                )
              : null,
        ),
      ),
    );
    if (onTap == null) return circle;
    return GestureDetector(
      key: ValueKey('route-node-${node.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: circle,
    );
  }
}

/// Contorno discontinuo de la etiqueta "N de total".
class _DashedBox extends CustomPainter {
  const _DashedBox();

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6));
    canvas.drawRRect(rr, Paint()..color = TableInk.paper);
    final p = Paint()
      ..color = RouteColors.mine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    for (final m in (Path()..addRRect(rr)).computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 7) {
        canvas.drawPath(m.extractPath(d, math.min(d + 4, m.length)), p);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBox old) => false;
}

/// Cifras ya maquetadas, una vez por texto y color (no en cada fotograma).
class _Figures {
  _Figures(this.scaler, this.fontFamily);

  final TextScaler scaler;
  final String? fontFamily;
  final Map<(String, int), TextPainter> _cache = {};

  TextPainter get(String s, Color color) {
    final k = (s, color.toARGB32());
    final hit = _cache[k];
    if (hit != null) return hit;
    if (_cache.length > 64) dispose();
    return _cache[k] = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontFamily: fontFamily,
          color: color,
          fontSize: RouteDims.figureSize,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
  }

  Size size(String s) => get(s, TableInk.ink).size;

  void dispose() {
    for (final tp in _cache.values) {
      tp.dispose();
    }
    _cache.clear();
  }
}

/// La forma de gota, punta arriba, de [RouteDims.drop] de alto, centrada en el origen: un círculo
/// abajo y dos lados rectos hasta la punta.
final Path _dropShape = () {
  const h = RouteDims.drop, r = h * 0.39;
  const cy = h / 2 - r; // centro del círculo
  const tip = -h / 2;
  // Puntos de tangencia desde la punta.
  final d = cy - tip;
  final a = math.acos(r / d);
  final tx = r * math.sin(a), ty = cy - r * math.cos(a);
  return Path()
    ..moveTo(0, tip)
    ..quadraticBezierTo(tx * 0.55, (tip + ty) / 2, tx, ty)
    ..arcToPoint(Offset(-tx, ty), radius: const Radius.circular(r), largeArc: true)
    ..quadraticBezierTo(-tx * 0.55, (tip + ty) / 2, 0, tip)
    ..close();
}();

/// Los canales: la raya, sus dos carriles con las gotas y las cifras, las gotas en camino, la ruta
/// trazada a tinta, la buena en naranja, el tramo que no aguanta en gris, los pulsos de las casas y
/// las gotas que viajan. Todo lo que se mueve sale de [motion] en el momento `seq × total`.
class _StreetsPainter extends CustomPainter {
  _StreetsPainter({
    required this.plan,
    required this.game,
    required this.player,
    required this.motion,
    required this.seq,
    required this.blink,
    required this.beat,
    required this.beating,
    required this.figures,
    required this.rev,
  }) : super(repaint: Listenable.merge([seq, blink, beat]));

  final RoutePlan plan;
  final RouteGame game;
  final String player;
  final RouteMotion? motion;
  final Animation<double> seq;
  final Animation<double> blink;
  final ValueListenable<int> beat;

  /// Las gotas en camino laten (con animaciones).
  final bool beating;
  final _Figures figures;
  final int rev;

  static final Paint _fill = Paint();
  static final Paint _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  static Paint _stroke(Color c, double w) => _line
    ..color = c
    ..strokeWidth = w;

  /// Una gota con centro [c]: rellena de [color] (con [fill] de opacidad del relleno) y, si
  /// [outline], con contorno de 1,5 dp.
  static void drop(
    Canvas canvas,
    Offset c,
    Color color, {
    double size = RouteDims.drop,
    double fill = 1,
    bool outline = false,
    bool paper = false,
  }) {
    final k = size / RouteDims.drop;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    if (k != 1) canvas.scale(k);
    if (paper) canvas.drawPath(_dropShape, _fill..color = TableInk.paper);
    if (fill > 0) {
      canvas.drawPath(_dropShape, _fill..color = color.withValues(alpha: color.a * fill.clamp(0.0, 1.0)));
    }
    if (outline) canvas.drawPath(_dropShape, _stroke(color, 1.5 / k));
    canvas.restore();
  }

  /// La cifra de un carril: centrada en [center] y apartada de la raya (por la normal [away]) hasta
  /// que su borde interior queda a [RouteDims.figureGap].
  void _text(Canvas canvas, String s, Offset center, Color color, {required Offset away}) {
    final tp = figures.get(s, color);
    final half = away.dx.abs() * tp.width / 2 + away.dy.abs() * tp.height / 2;
    final c = center + away * (RouteDims.figureGap + half - RouteDims.laneOffset);
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
  }

  Color _water(String owner) => owner == player ? RouteColors.mine : RouteColors.others;

  /// El punto a [q] (0..1) del camino [pts], por su largo.
  static Offset _along(List<Offset> pts, double q) {
    final segs = <double>[];
    var total = 0.0;
    for (var i = 0; i + 1 < pts.length; i++) {
      final d = (pts[i + 1] - pts[i]).distance;
      segs.add(d);
      total += d;
    }
    if (total <= 0) return pts.last;
    var left = q.clamp(0.0, 1.0) * total;
    for (var i = 0; i < segs.length; i++) {
      if (left <= segs[i] || i == segs.length - 1) {
        return Offset.lerp(pts[i], pts[i + 1], segs[i] <= 0 ? 1 : (left / segs[i]).clamp(0.0, 1.0))!;
      }
      left -= segs[i];
    }
    return pts.last;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final lv = game.current;
    final m = motion;
    final t = m == null ? 0.0 : seq.value * m.total;
    final mg = m?.grey;
    final greyNow = mg != null && t >= m!.greyAt;
    final grey = game.grey ?? (greyNow ? mg : null);
    var greyAlpha = blink.isAnimating ? (0.25 + 0.75 * (0.5 + 0.5 * math.cos(blink.value * math.pi * 6))) : 1.0;
    if (game.grey == null && greyNow) greyAlpha *= routeSmooth(t, m.greyAt, m.greyAt + 220);
    bool isGrey(String a, String b) => grey != null && channelKey(grey.$1, grey.$2) == channelKey(a, b);

    // Rutas que funcionaron (naranja) y la trazada (tinta gruesa).
    final litHops = <String>{
      for (final r in game.litRoutes)
        for (var k = 0; k + 1 < r.length; k++) channelKey(r[k], r[k + 1]),
    };
    final traced = <String>{for (var k = 0; k + 1 < game.path.length; k++) channelKey(game.path[k], game.path[k + 1])};

    // Latido de las que esperan: escala y opacidad suaves, lentas.
    final wave = beating && (m?.fillStart == null)
        ? 0.5 -
              0.5 *
                  math.cos(
                    2 * math.pi * ((beat.value * routeBeatTick.inMilliseconds) % routeBeatPeriod) / routeBeatPeriod,
                  )
        : 0.0;
    final fill = m?.fillStart == null ? 0.0 : routeSmooth(t, m!.fillStart!, m.fillEnd!);

    for (final c in lv.channels) {
      if (!plan.at.containsKey(c.a) || !plan.at.containsKey(c.b)) continue;
      final (p, q) = plan.ray(c.a, c.b);
      final greyHere = isGrey(c.a, c.b);
      final la = plan.lanes[(c.a, c.b)]!, lb = plan.lanes[(c.b, c.a)]!;

      // El tramo que falla: una franja gris rayada sobre la raya y sus dos carriles.
      if (greyHere && greyAlpha > 0) {
        final u = (q - p) / math.max(1, (q - p).distance);
        final n = Offset(-u.dy, u.dx);
        final half = math.max(la.extent, lb.extent) + 1;
        final band = Path()
          ..moveTo((p + n * half).dx, (p + n * half).dy)
          ..lineTo((q + n * half).dx, (q + n * half).dy)
          ..lineTo((q - n * half).dx, (q - n * half).dy)
          ..lineTo((p - n * half).dx, (p - n * half).dy)
          ..close();
        canvas.save();
        canvas.clipPath(band);
        canvas.drawPath(band, _fill..color = RouteColors.grey.withValues(alpha: 0.18 * greyAlpha));
        final stripe = _stroke(RouteColors.grey.withValues(alpha: 0.5 * greyAlpha), 1.4);
        final len = (q - p).distance;
        for (var d = -2 * half; d < len + 2 * half; d += 7) {
          canvas.drawLine(p + u * d - n * half, p + u * (d + 2 * half) + n * half, stripe);
        }
        canvas.restore();
      }

      // La raya.
      final Color rayColor;
      final double rayWidth;
      if (greyHere) {
        rayColor = RouteColors.grey.withValues(alpha: 0.4 * greyAlpha + 0.2);
        rayWidth = RouteDims.traced;
      } else if (litHops.contains(c.key)) {
        rayColor = TableInk.orange;
        rayWidth = RouteDims.traced;
      } else if (traced.contains(c.key)) {
        rayColor = TableInk.ink;
        rayWidth = RouteDims.traced;
      } else {
        rayColor = TableInk.ink;
        rayWidth = RouteDims.ray;
      }
      canvas.drawLine(p, q, _stroke(rayColor, rayWidth));

      // Gotas y cifra de cada carril (durante la secuencia, las que están en reposo en ese momento).
      final w = game.water[c.key] ?? const {};
      for (final lane in [la, lb]) {
        final owner = lane.owner;
        final lm = m?.lanes[(owner, lane.other)];
        final n = lm != null ? lm.countAt(t) : (w[owner] ?? 0);
        final color = greyHere ? RouteColors.grey : _water(owner);
        if (lane.bar) {
          if (n > 0) {
            canvas.drawLine(
              lane.base + lane.n * RouteDims.laneOffset + lane.u * (RouteLane.rowStart + 2),
              lane.base + lane.n * RouteDims.laneOffset + lane.u * math.max(RouteLane.rowStart + 2, lane.rowEnd(n) - 2),
              _stroke(color, RouteDims.drop * 0.8),
            );
          }
        } else if (lm != null) {
          for (var r = 0; r < lm.events.length; r++) {
            for (final x in lm.indicesAt(r, t)) {
              drop(canvas, lane.pos(r, x), color);
            }
          }
        } else {
          for (var k = 0; k < n; k++) {
            drop(canvas, lane.drop(k), color);
          }
        }
        _text(canvas, '$n', lane.figure, n == 0 ? RouteColors.empty : color, away: lane.n);
      }

      // Gotas en camino (nivel `split`): huecas sobre la raya, con su cifra fuera, del lado de
      // quien recibe.
      for (final (owner, other) in [(c.a, c.b), (c.b, c.a)]) {
        final hm = m?.held[(owner, other)];
        final n = hm != null ? hm.countAt(t) : (game.held[c.key]?[owner] ?? 0);
        if (n <= 0) continue;
        final lane = plan.lanes[(owner, other)]!;
        final alpha = 1 - 0.35 * wave;
        final color = BucketColors.water.withValues(alpha: alpha);
        if (plan.heldBar(owner, other)) {
          final slots = plan.heldSlots(owner, other);
          final len = lane.length * n / slots;
          final from = plan.heldPos(owner, other, 0) - lane.u * (plan.heldSlot(owner, other) / 2);
          final mid = from + lane.u * (len / 2);
          canvas.save();
          canvas.translate(mid.dx, mid.dy);
          canvas.rotate(math.atan2(lane.u.dy, lane.u.dx));
          final r = RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: len, height: RouteDims.heldDrop * (1 + 0.07 * wave)),
            const Radius.circular(RouteDims.heldDrop / 2),
          );
          canvas.drawRRect(r, _fill..color = TableInk.paper);
          if (fill > 0) canvas.drawRRect(r, _fill..color = BucketColors.water.withValues(alpha: fill));
          canvas.drawRRect(r, _stroke(color, 1.5));
          canvas.restore();
        } else {
          for (var k = 0; k < n; k++) {
            drop(
              canvas,
              plan.heldPos(owner, other, k.toDouble()),
              color,
              size: RouteDims.heldDrop * (1 + 0.07 * wave),
              fill: fill,
              outline: true,
              paper: true,
            );
          }
        }
        // La cifra, en el centro del carril, fuera de las filas de quien recibe.
        final tp = figures.get('$n', RouteColors.others);
        final at = plan.heldFigureRect(owner, other, tp.size).topLeft;
        canvas.drawRRect(
          RRect.fromRectAndRadius((at & tp.size).inflate(2), const Radius.circular(3)),
          _fill..color = TableInk.paper,
        );
        tp.paint(canvas, at);
      }
    }

    if (m == null) return;

    // Pulsos de las casas: un aro que crece desde el círculo (azul al recibir; tinta al chocar).
    for (final pulse in m.pulses) {
      if (t < pulse.at || t >= pulse.at + routePulseTime) continue;
      final at = plan.at[pulse.house];
      if (at == null) continue;
      final k = (t - pulse.at) / routePulseTime;
      final r = plan.radius(pulse.house);
      if (pulse.bounce) {
        canvas.drawCircle(
          at,
          r + 1 + 5 * math.sin(k * math.pi),
          _stroke(TableInk.ink.withValues(alpha: 0.6 * (1 - k)), 2),
        );
      } else {
        canvas.drawCircle(
          at,
          r + 1 + 9 * k,
          _stroke(BucketColors.water.withValues(alpha: 0.8 * (1 - k)), 2.5 * (1 - k) + 0.5),
        );
      }
    }

    // Las gotas que viajan.
    for (final f in m.flights) {
      if (!f.flying(t)) continue;
      final p = f.progress(t);
      final a = plan.lanes[(f.from, f.to)], b = plan.lanes[(f.to, f.from)];
      if (a == null || b == null) continue;
      switch (f.kind) {
        case RouteFlightKind.cross:
          final s = a.pos(f.fromRow, f.fromIndex), d = b.pos(f.toRow, f.toIndex);
          final color = Color.lerp(_water(f.from), _water(f.to), routeSmooth(p, 0.35, 0.65))!;
          drop(canvas, _along([s, a.onRay(s), b.onRay(d), d], routeEase(p)), color);
        case RouteFlightKind.toHeld:
          final s = a.pos(f.fromRow, f.fromIndex), h = plan.heldPos(f.from, f.to, f.toIndex);
          final color = Color.lerp(_water(f.from), BucketColors.water, routeSmooth(p, 0.3, 0.6))!;
          final hollow = routeSmooth(p, 0.45, 0.9);
          drop(
            canvas,
            _along([s, a.onRay(s), h], routeEase(p)),
            color,
            size: RouteDims.drop + (RouteDims.heldDrop - RouteDims.drop) * routeSmooth(p, 0.5, 1),
            fill: 1 - hollow,
            outline: hollow > 0,
            paper: hollow > 0,
          );
        case RouteFlightKind.fromHeld:
          final h = plan.heldPos(f.from, f.to, f.fromIndex), d = b.pos(f.toRow, f.toIndex);
          final color = Color.lerp(BucketColors.water, _water(f.to), routeSmooth(p, 0.3, 0.7))!;
          drop(
            canvas,
            _along([h, b.onRay(d), d], routeEase(p)),
            color,
            size: RouteDims.heldDrop + (RouteDims.drop - RouteDims.heldDrop) * routeSmooth(p, 0, 0.5),
          );
        case RouteFlightKind.bounce:
          // Corre cada vez más deprisa hasta la casa que no puede pasar, choca y vuelve frenando.
          final s = a.pos(f.fromRow, f.fromIndex), d = a.pos(f.toRow, f.toIndex);
          final hit = plan.at[f.to]! - a.u * (plan.radius(f.to) + RouteDims.drop / 2 + 1);
          final Offset at;
          if (p < routeBounceHit) {
            final k = p / routeBounceHit;
            at = _along([s, a.onRay(s), hit], k * k);
          } else {
            final k = (p - routeBounceHit) / (1 - routeBounceHit);
            at = _along([hit, a.onRay(d), d], 1 - (1 - k) * (1 - k));
          }
          drop(canvas, at, greyNow ? Color.lerp(_water(f.from), RouteColors.grey, 0.3)! : _water(f.from));
      }
    }
  }

  @override
  bool shouldRepaint(_StreetsPainter old) =>
      old.rev != rev ||
      !identical(old.plan, plan) ||
      !identical(old.motion, motion) ||
      old.beating != beating ||
      !identical(old.figures, figures);
}

/// Con tuberías (`ROUTE_PIPE`): cada canal, un tubo con sus gotas en una fila, y sus dos cifras del
/// mismo lado, cada una junto a la casa de su dueño. La ruta trazada engorda las paredes, la buena
/// las pone en naranja y el tramo que no puede, en gris rayado (al fallar, tiembla). Las apartadas,
/// huecas y latiendo, en medio del tubo. Todo lo que se mueve sale de [motion] en `seq × total`.
class _PipePainter extends CustomPainter {
  _PipePainter({
    required this.plan,
    required this.game,
    required this.player,
    required this.motion,
    required this.seq,
    required this.blink,
    required this.beat,
    required this.beating,
    required this.figures,
    required this.rev,
  }) : super(repaint: Listenable.merge([seq, blink, beat]));

  final RoutePlan plan;
  final RouteGame game;
  final String player;
  final PipeMotion? motion;
  final Animation<double> seq;
  final Animation<double> blink;
  final ValueListenable<int> beat;
  final bool beating;
  final _Figures figures;
  final int rev;

  static final Paint _fill = Paint();
  static final Paint _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  static const _inside = Color(0xFFF6F3EC);

  static Paint _stroke(Color c, double w) => _line
    ..color = c
    ..strokeWidth = w;

  Color _water(String owner) => owner == player ? RouteColors.mine : RouteColors.others;

  /// Relleno y trazo de las apartadas (huecas: se ven sin taparse con las llenas).
  static const heldFill = 0.12;
  static const heldStroke = 1.6;

  /// Una gota: [hollow] 0 = llena de [color]; 1 = apartada (papel, un velo azul y contorno).
  void _drop(Canvas canvas, Offset c, Color color, {double hollow = 0, double scale = 1}) {
    final shape = pipeDropShape(plan.dims.drop * scale);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    if (hollow > 0) {
      canvas.drawPath(shape, _fill..color = TableInk.paper);
      final fill = heldFill + (1 - heldFill) * (1 - hollow);
      canvas.drawPath(shape, _fill..color = color.withValues(alpha: color.a * fill));
      canvas.drawPath(shape, _stroke(color, heldStroke));
    } else {
      canvas.drawPath(shape, _fill..color = color);
    }
    canvas.restore();
  }

  /// Dónde está el sitio [p] del tubo [t] con lo que hay en [c].
  static Offset _at(PipeTube t, PipeConfig c, PipePlace p) {
    switch (p.$1) {
      case PipeGroup.a:
        return t.slot(t.a, p.$2);
      case PipeGroup.b:
        return t.slot(t.b, p.$2);
      case PipeGroup.held:
        final sender = c.heldFromA ? t.a : t.b;
        final left = c.heldFromA ? c.na : c.nb, recv = c.heldFromA ? c.nb : c.na;
        return t.heldSlot(sender, left, recv, c.nh, p.$2);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final lv = game.current;
    final m = motion;
    final t = m == null ? 0.0 : seq.value * m.total;
    final mg = m?.grey;
    final greyNow = mg != null && t >= m!.greyAt;
    final grey = game.grey ?? (greyNow ? mg : null);
    var greyAlpha = blink.isAnimating ? (0.25 + 0.75 * (0.5 + 0.5 * math.cos(blink.value * math.pi * 6))) : 1.0;
    if (game.grey == null && greyNow) greyAlpha *= routeSmooth(t, m.greyAt, m.greyAt + 220);

    final litHops = <String>{
      for (final r in game.litRoutes)
        for (var k = 0; k + 1 < r.length; k++) channelKey(r[k], r[k + 1]),
    };
    final traced = <String>{for (var k = 0; k + 1 < game.path.length; k++) channelKey(game.path[k], game.path[k + 1])};

    // Latido de las apartadas: con la secuencia, al ritmo de su tiempo; en reposo, del temporizador.
    final ms = m != null ? t : (beating ? (beat.value * routeBeatTick.inMilliseconds).toDouble() : null);
    final wave = ms == null ? 0.0 : 0.5 - 0.5 * math.cos(2 * math.pi * (ms % routeBeatPeriod) / routeBeatPeriod);

    for (final c in lv.channels) {
      final tube = plan.tubes[c.key];
      if (tube == null) continue;
      final greyHere = grey != null && channelKey(grey.$1, grey.$2) == c.key;

      // Al fallar, el tubo que no puede tiembla un momento.
      var shake = Offset.zero;
      if (m != null && mg != null && channelKey(mg.$1, mg.$2) == c.key && t >= m.greyAt) {
        final k = (t - m.greyAt) / PipeMotion.trembleTime;
        if (k < 1) shake = tube.n * (2.2 * math.sin(k * math.pi * 8) * (1 - k));
      }
      canvas.save();
      if (shake != Offset.zero) canvas.translate(shake.dx, shake.dy);

      // El tubo: interior algo más claro que el papel y dos paredes de bolígrafo.
      canvas.drawPath(tube.body, _fill..color = _inside);
      if (greyHere && greyAlpha > 0) {
        canvas.save();
        canvas.clipPath(tube.body);
        canvas.drawPath(tube.body, _fill..color = RouteColors.grey.withValues(alpha: 0.18 * greyAlpha));
        final stripe = _stroke(RouteColors.grey.withValues(alpha: 0.5 * greyAlpha), 1.4);
        final half = plan.dims.inner + PipeDims.wall;
        final len = (tube.to - tube.from).distance;
        for (var d = -2 * half; d < len + 2 * half; d += 7) {
          canvas.drawLine(
            tube.from + tube.u * d - tube.n * half,
            tube.from + tube.u * (d + 2 * half) + tube.n * half,
            stripe,
          );
        }
        canvas.restore();
      }
      // Las paredes, con el trazo del aro de la casa: el normal, o el de la casa tocada si el tubo
      // está en la ruta trazada; la ruta buena, como el aro naranja.
      final Color wallColor;
      final double wallWidth;
      if (greyHere) {
        wallColor = RouteColors.grey.withValues(alpha: 0.4 * greyAlpha + 0.2);
        wallWidth = 3;
      } else if (litHops.contains(c.key)) {
        wallColor = TableInk.orange;
        wallWidth = 3;
      } else if (traced.contains(c.key)) {
        wallColor = TableInk.ink;
        wallWidth = RouteDims.traced;
      } else {
        wallColor = TableInk.ink;
        wallWidth = PipeDims.wall;
      }
      final w = tube.n * (plan.dims.inner + PipeDims.wall / 2);
      final wall = _stroke(wallColor, wallWidth);
      canvas.drawLine(tube.from + w, tube.to + w, wall);
      canvas.drawLine(tube.from - w, tube.to - w, wall);

      // Las gotas y las cifras.
      final track = m?.tracks[c.key];
      final step = track?.stepAt(t);
      Color colorOf(PipeGroup g) => greyHere
          ? RouteColors.grey
          : g == PipeGroup.held
          ? RouteColors.mine
          : _water(g == PipeGroup.a ? c.a : c.b);
      double hollowOf(PipeGroup g) => g == PipeGroup.held ? 1 : 0;
      final heldScale = PipeDims.heldScale * (1 + 0.07 * wave);
      final heldColor = RouteColors.mine.withValues(alpha: 1 - 0.2 * wave);
      if (step != null) {
        // Primero las que no se mueven; encima, las que se deslizan.
        for (final pass in [false, true]) {
          for (final k in step.tokens) {
            if (k.moves != pass) continue;
            final from = _at(tube, step.before, k.from), to = _at(tube, step.after, k.to);
            final p = k.progress(t);
            final e = routeEase(p);
            final mix = routeSmooth(p, 0.3, 0.7);
            final fg = k.from.$1, tg = k.to.$1;
            final color = Color.lerp(
              fg == PipeGroup.held ? heldColor : colorOf(fg),
              tg == PipeGroup.held ? heldColor : colorOf(tg),
              mix,
            )!;
            final hollow = hollowOf(fg) + (hollowOf(tg) - hollowOf(fg)) * mix;
            final scale =
                1 +
                ((fg == PipeGroup.held ? heldScale : 1) - 1) * (1 - mix) +
                ((tg == PipeGroup.held ? heldScale : 1) - 1) * mix;
            _drop(canvas, Offset.lerp(from, to, e)!, color, hollow: hollow, scale: scale);
          }
        }
      } else {
        final cfg = track?.configAt(t) ?? _rest(c);
        for (final place in cfg.places) {
          final held = place.$1 == PipeGroup.held;
          _drop(
            canvas,
            _at(tube, cfg, place),
            held ? (greyHere ? RouteColors.grey : heldColor) : colorOf(place.$1),
            hollow: held ? 1 : 0,
            scale: held ? heldScale : 1,
          );
        }
      }
      for (final (owner, other, g) in [(c.a, c.b, PipeGroup.a), (c.b, c.a, PipeGroup.b)]) {
        final n = track?.countAt(g, t) ?? (game.water[c.key]?[owner] ?? 0);
        final tp = figures.get('$n', n == 0 ? RouteColors.empty : (greyHere ? RouteColors.grey : _water(owner)));
        final at = plan.pipeFigure(owner, other, tp.size);
        tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
      }
      canvas.restore();
    }

    if (m == null) return;

    // Pulsos de las casas: un aro que crece (azul) o que rebota (tinta) en la que no puede pasar.
    for (final pulse in m.pulses) {
      if (t < pulse.at || t >= pulse.at + routePulseTime) continue;
      final at = plan.at[pulse.house];
      if (at == null) continue;
      final k = (t - pulse.at) / routePulseTime;
      final r = plan.radius(pulse.house);
      if (pulse.bounce) {
        canvas.drawCircle(
          at,
          r + 1 + 5 * math.sin(k * math.pi),
          _stroke(TableInk.ink.withValues(alpha: 0.6 * (1 - k)), 2),
        );
      } else {
        canvas.drawCircle(
          at,
          r + 1 + 9 * k,
          _stroke(BucketColors.water.withValues(alpha: 0.8 * (1 - k)), 2.5 * (1 - k) + 0.5),
        );
      }
    }
  }

  /// Lo que hay ahora en el tubo del canal [c] según la partida.
  PipeConfig _rest(RouteChannel c) {
    final w = game.water[c.key] ?? const {}, h = game.held[c.key] ?? const {};
    final ha = h[c.a] ?? 0, hb = h[c.b] ?? 0;
    return PipeConfig(w[c.a] ?? 0, w[c.b] ?? 0, ha + hb, heldFromA: hb == 0);
  }

  @override
  bool shouldRepaint(_PipePainter old) =>
      old.rev != rev ||
      !identical(old.plan, plan) ||
      !identical(old.motion, motion) ||
      old.beating != beating ||
      !identical(old.figures, figures);
}

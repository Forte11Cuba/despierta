// PROTOTIPO (9 dic 2026), sin usar en el juego: "La ruta" con cada canal como una TUBERÍA entre
// las dos casas, y las gotas dentro, en una sola fila, como un ábaco. Las de un extremo son de su
// dueño; las del otro, del otro; entre ambos grupos, un hueco que se mueve al pagar. El total del
// tubo nunca cambia. Si no caben en fila con un hueco claro, el tubo es una barra de dos azules
// con una muesca entre ellos. En el nivel `split`, las gotas en camino esperan huecas en medio del
// tubo, entre dos huecos: [mías] hueco [en camino] hueco [suyas].
//
// Lo renderiza test/minigames/route_pipe_prototype_test.dart a PNG. Nada del juego lo importa (el
// compilador lo deja fuera del APK). Reutiliza la geometría de las casas y los nombres de
// [RoutePlan]; solo cambia cómo se dibujan los canales.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../table/table_stage.dart' show TableInk;
import 'route_game.dart';
import 'route_view.dart' show RouteColors, RoutePlan, RouteDims;

/// Medidas del tubo para un tamaño de gota.
class PipeDims {
  const PipeDims(this.drop);

  /// Alto de la gota (punta arriba); el ancho es 0,78 × alto.
  final double drop;

  /// Medio ancho interior del tubo: la gota más ancha (en horizontal es el alto; en vertical, el
  /// ancho) con 2,5 dp de aire a cada lado.
  double get inner => drop / 2 + 2.5;

  /// Grosor de las paredes (bolígrafo, como las rayas del plano).
  static const wall = 1.6;

  /// Margen entre la boca del tubo (el borde del círculo) y la primera gota.
  static const endPad = 3.0;

  /// Lo menos entre dos gotas seguidas.
  static const minSpacing = 1.0;

  /// Hueco mínimo para que se lea como hueco, en "gotas": en reposo (un solo hueco) y con gotas en
  /// camino (dos huecos).
  static const gapRest = 1.5;
  static const gapHeld = 1.0;

  /// La muesca de la barra (paper entre los dos azules).
  static const notch = 3.0;

  /// Lo que ocupa una gota a lo largo de un tubo de dirección [u] (punta arriba siempre).
  double extent(Offset u) => u.dy.abs() * drop + u.dx.abs() * drop * 0.78;
}

/// Un tubo: de la casa [a] a la [b], con [capacity] gotas.
class PipeTube {
  PipeTube({
    required this.a,
    required this.b,
    required this.from,
    required this.to,
    required this.capacity,
    required this.dims,
    required this.gaps,
    this.heldGapFactor = PipeDims.gapHeld,
  });

  final String a;
  final String b;

  /// Bocas del tubo, sobre el borde de los círculos.
  final Offset from;
  final Offset to;
  final int capacity;
  final PipeDims dims;

  /// Huecos que tiene que caber (1 en reposo; 2 si en este nivel puede haber gotas en camino).
  final int gaps;

  /// Hueco mínimo con gotas en camino, en "gotas" (para probar variantes más apretadas).
  final double heldGapFactor;

  Offset get u {
    final d = to - from;
    return d.distance == 0 ? const Offset(0, -1) : d / d.distance;
  }

  Offset get n => Offset(-u.dy, u.dx);

  /// Largo útil (entre los márgenes de las bocas).
  double get usable => math.max(0, (to - from).distance - 2 * PipeDims.endPad);

  double get ext => dims.extent(u);

  double get minGap => (gaps > 1 ? heldGapFactor : PipeDims.gapRest) * ext;

  /// Paso entre gotas: lo justo (gota + 1 dp) si va apretado; hasta gota + 3 dp si sobra sitio
  /// (el resto, hueco).
  double get step {
    if (capacity <= 0) return ext;
    final room = (usable - gaps * minGap) / capacity;
    return room.clamp(ext + PipeDims.minSpacing, ext + 3);
  }

  /// No caben en fila con [gaps] huecos claros: barra.
  bool get bar => capacity > 0 && capacity * (ext + PipeDims.minSpacing) + gaps * minGap > usable;

  /// El hueco que queda en reposo (un solo hueco), en dp.
  double get restGap => usable - capacity * step;

  /// Centro de la gota [k] contada desde el extremo de [owner] (0 = junto a su casa; con
  /// decimales, mientras se desliza).
  Offset slot(String owner, double k) {
    final start = from + u * PipeDims.endPad, end = to - u * PipeDims.endPad;
    final d = step * (k + 0.5);
    return owner == a ? start + u * d : end - u * d;
  }

  /// Centro de la gota en camino [k] de [held] (0 = la más cercana a [sender]): centradas entre el
  /// grupo de quien manda ([senderLeft] gotas) y el de quien recibe ([receiverHas]).
  Offset heldSlot(String sender, int senderLeft, int receiverHas, int held, int k) {
    final start = from + u * PipeDims.endPad;
    final senderEnd = senderLeft * step, receiverStart = usable - receiverHas * step;
    final mid = (senderEnd + receiverStart) / 2;
    final d = mid + step * (k + 0.5 - held / 2);
    final along = sender == a ? d : usable - d;
    return start + u * along;
  }
}

/// La forma de gota, punta arriba, de alto [h], centrada en el origen.
Path pipeDropShape(double h) {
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
}

/// Un deslizamiento a medias (para un fotograma): [count] gotas de [from] hacia [to], cada una en
/// su punto 0..1 ([progress], la primera es la que va delante).
class PipeSlide {
  const PipeSlide({required this.from, required this.to, required this.progress});

  final String from;
  final String to;
  final List<double> progress;
}

/// Los canales como tuberías, con sus gotas, sus cifras y las gotas en camino.
class RoutePipePainter extends CustomPainter {
  RoutePipePainter({
    required this.plan,
    required this.level,
    required this.player,
    required this.water,
    required this.dims,
    required this.figureStyle,
    this.held = const {},
    this.slide,
    this.splitGaps = true,
    this.heldGapFactor = PipeDims.gapHeld,
  }) {
    final split = level.mode == RouteMode.split;
    for (final c in level.channels) {
      if (!plan.at.containsKey(c.a) || !plan.at.containsKey(c.b)) continue;
      final (p, q) = plan.ray(c.a, c.b);
      tubes[c.key] = PipeTube(
        a: c.a,
        b: c.b,
        from: p,
        to: q,
        capacity: c.capacity,
        dims: dims,
        heldGapFactor: heldGapFactor,
        gaps: split && splitGaps && (plan.paidHops.contains((c.a, c.b)) || plan.paidHops.contains((c.b, c.a))) ? 2 : 1,
      );
    }
  }

  final RoutePlan plan;
  final RouteLevel level;
  final String player;

  /// Gotas en reposo: canal → dueño → número.
  final Map<String, Map<String, int>> water;

  /// Gotas en camino: canal → quien manda → número.
  final Map<String, Map<String, int>> held;
  final PipeDims dims;
  final TextStyle figureStyle;
  final PipeSlide? slide;

  /// Si es false, el tubo se decide (fila o barra) como si solo tuviera que caber un hueco, aunque
  /// el nivel tenga gotas en camino (variante para comparar).
  final bool splitGaps;
  final double heldGapFactor;

  final Map<String, PipeTube> tubes = {};

  static final Paint _fill = Paint();
  static final Paint _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  static Paint _stroke(Color c, double w) => _line
    ..color = c
    ..strokeWidth = w;

  Color _water(String owner) => owner == player ? RouteColors.mine : RouteColors.others;

  void _drop(Canvas canvas, Offset c, Color color, {bool hollow = false, double scale = 1}) {
    final shape = pipeDropShape(dims.drop * scale);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    if (hollow) {
      canvas.drawPath(shape, _fill..color = TableInk.paper);
      canvas.drawPath(shape, _stroke(color, 1.3));
    } else {
      canvas.drawPath(shape, _fill..color = color);
    }
    canvas.restore();
  }

  void _figure(Canvas canvas, String owner, String other, int n) {
    final lane = plan.lanes[(owner, other)];
    if (lane == null) return;
    final color = n == 0 ? RouteColors.empty : _water(owner);
    final tp = TextPainter(
      text: TextSpan(
        text: '$n',
        style: figureStyle.copyWith(color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // Junto a la casa de su dueño, a su derecha al salir, fuera del tubo.
    final half = lane.n.dx.abs() * tp.width / 2 + lane.n.dy.abs() * tp.height / 2;
    final c = lane.base + lane.u * (RouteDims.figureRoom / 2) + lane.n * (dims.inner + PipeDims.wall + 3 + half);
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  void _tube(Canvas canvas, PipeTube t) {
    final w = t.n * (dims.inner + PipeDims.wall / 2);
    // Interior un poco más claro que el papel: se lee como hueco vacío.
    final body = Path()
      ..moveTo((t.from + w).dx, (t.from + w).dy)
      ..lineTo((t.to + w).dx, (t.to + w).dy)
      ..lineTo((t.to - w).dx, (t.to - w).dy)
      ..lineTo((t.from - w).dx, (t.from - w).dy)
      ..close();
    canvas.drawPath(body, _fill..color = const Color(0xFFF6F3EC));
    final ink = _stroke(TableInk.ink, PipeDims.wall);
    canvas.drawLine(t.from + w, t.to + w, ink);
    canvas.drawLine(t.from - w, t.to - w, ink);
  }

  /// Barra: el azul de [a] desde su boca, el de [b] desde la suya, en medio (si hay) las gotas en
  /// camino como un tramo hueco, y una muesca entre cada dos.
  void _bar(Canvas canvas, PipeTube t, int na, int nb, int nh, String? sender) {
    final start = t.from + t.u * PipeDims.endPad;
    final pieces = nh > 0 ? 3 : 2;
    final len = t.usable - (pieces - 1) * PipeDims.notch;
    final per = t.capacity <= 0 ? 0.0 : len / t.capacity;
    final hw = dims.inner - 1.5;
    void seg(double s, double e, Color color, {bool hollow = false}) {
      if (e - s <= 0) return;
      final p = start + t.u * s, q = start + t.u * e;
      final r = Rect.fromPoints(p + t.n * hw, q - t.n * hw);
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(2));
      if (hollow) {
        canvas.drawRRect(rr, _fill..color = TableInk.paper);
        canvas.drawRRect(rr.deflate(0.65), _stroke(color, 1.3));
      } else {
        canvas.drawRRect(rr, _fill..color = color);
      }
    }

    // Gotas de [a] desde su boca; luego (si hay) las en camino; luego las de [b] hasta su boca.
    final aLen = na * per, hLen = nh * per;
    seg(0, aLen, _water(t.a));
    var cursor = aLen + PipeDims.notch;
    if (nh > 0) {
      seg(cursor, cursor + hLen, RouteColors.mine, hollow: true);
      cursor += hLen + PipeDims.notch;
    }
    seg(t.usable - nb * per, t.usable, _water(t.b));
    // Muescas: un piquito de tinta en las dos paredes, donde se juntan dos colores.
    final notches = <double>[aLen + PipeDims.notch / 2, if (nh > 0) aLen + PipeDims.notch + hLen + PipeDims.notch / 2];
    final w = dims.inner + PipeDims.wall / 2;
    for (final d in notches) {
      final c = start + t.u * d;
      for (final s in [1.0, -1.0]) {
        final wall = c + t.n * (w * s);
        final tip = c + t.n * ((w - 3) * s);
        final path = Path()
          ..moveTo((wall - t.u * 2.2).dx, (wall - t.u * 2.2).dy)
          ..lineTo(tip.dx, tip.dy)
          ..lineTo((wall + t.u * 2.2).dx, (wall + t.u * 2.2).dy)
          ..close();
        canvas.drawPath(path, _fill..color = TableInk.ink);
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final c in level.channels) {
      final t = tubes[c.key];
      if (t == null) continue;
      _tube(canvas, t);
      final w = water[c.key] ?? const {};
      final h = held[c.key] ?? const {};
      final sender = h.entries.where((e) => e.value > 0).map((e) => e.key).firstOrNull;
      final nh = sender == null ? 0 : h[sender]!;
      var na = w[c.a] ?? 0, nb = w[c.b] ?? 0;
      final sl = slide != null && c.key == channelKey(slide!.from, slide!.to) ? slide : null;
      if (t.bar) {
        _bar(canvas, t, na, nb, nh, sender);
      } else {
        // En reposo, cada grupo pegado a su boca.
        final movingFrom = sl?.from;
        final moving = sl?.progress.length ?? 0;
        for (final (owner, n) in [(c.a, na), (c.b, nb)]) {
          final staying = owner == movingFrom ? n - moving : n;
          for (var k = 0; k < staying; k++) {
            _drop(canvas, t.slot(owner, k.toDouble()), _water(owner));
          }
        }
        // En camino: huecas, entre dos huecos.
        if (sender != null && nh > 0) {
          final receiver = sender == c.a ? c.b : c.a;
          for (var k = 0; k < nh; k++) {
            _drop(
              canvas,
              t.heldSlot(sender, w[sender] ?? 0, w[receiver] ?? 0, nh, k),
              RouteColors.mine,
              hollow: true,
              scale: 1.07,
            );
          }
        }
        // Deslizándose: de la delantera de quien paga a la delantera de quien cobra.
        if (sl != null) {
          final n = w[sl.from] ?? 0, m = w[sl.to] ?? 0;
          for (var i = 0; i < sl.progress.length; i++) {
            // La i-ésima que sale (0 = la de delante) llega a la posición m + i del otro lado.
            final s = t.slot(sl.from, (n - 1 - i).toDouble());
            final d = t.slot(sl.to, (m + i).toDouble());
            final p = sl.progress[i];
            final e = p < 0.5 ? 2 * p * p : 1 - math.pow(-2 * p + 2, 2) / 2;
            final color = Color.lerp(_water(sl.from), _water(sl.to), ((p - 0.35) / 0.3).clamp(0.0, 1.0))!;
            _drop(canvas, Offset.lerp(s, d, e.toDouble())!, color);
          }
        }
      }
      // Durante el deslizamiento, quien paga ya cuenta las que salieron; quien cobra, al llegar.
      if (sl != null) {
        if (sl.from == c.a) {
          na -= sl.progress.length;
        } else {
          nb -= sl.progress.length;
        }
      }
      _figure(canvas, c.a, c.b, na);
      _figure(canvas, c.b, c.a, nb);
    }
  }

  @override
  bool shouldRepaint(RoutePipePainter old) => true;
}

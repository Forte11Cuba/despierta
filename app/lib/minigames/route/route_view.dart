// Interfaz de "La ruta" (script.md §12.9): el barrio a bolígrafo sobre papel cuadriculado, todo
// dibujado por el motor (sin imágenes salvo las señas y el icono de Naranjita). Cada calle es un
// tubo con un cubo pequeño en cada punta (bucket.dart) y su agua; la ruta tocada se marca a tinta,
// la que funcionó en naranja y el tramo sin agua bastante en gris. El agua cruza tramo a tramo (y
// vuelve tramo a tramo al fallar); con animaciones reducidas, de golpe. Arriba, los globos de
// Tomás; abajo, los botones. Tocar casa a casa, sin arrastrar. 360×640 dp.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../bitcoin_apps/naranjita/lightning/bucket.dart';
import '../../engine/model.dart';
import '../../phone/app_icons.dart';
import '../../phone/ui_strings.dart';
import '../table/table_stage.dart';
import 'route_game.dart';

const routeHintDelay = Duration(seconds: 15);

/// Tiempo entre dos pasos del agua.
const routeHopTime = Duration(milliseconds: 380);

/// Dónde va cada casa en el papel (fracciones del mapa): el jugador abajo, la casa grande en el
/// centro, las del borde arriba y las demás alrededor.
Map<String, Offset> routeLayout(List<RouteNode> nodes) {
  const ring = [Offset(0.18, 0.5), Offset(0.82, 0.5), Offset(0.2, 0.2), Offset(0.8, 0.2), Offset(0.5, 0.3)];
  final out = <String, Offset>{};
  var i = 0;
  for (final n in nodes) {
    if (n.player) {
      out[n.id] = const Offset(0.5, 0.86);
    } else if (n.edge) {
      out[n.id] = const Offset(0.5, 0.07);
    } else if (n.big) {
      out[n.id] = const Offset(0.5, 0.5);
    } else {
      out[n.id] = ring[i++ % ring.length];
    }
  }
  return out;
}

class RouteView extends StatefulWidget {
  const RouteView({
    super.key,
    required this.spec,
    required this.text,
    required this.onComplete,
    this.initialLog = const [],
    this.onLog,
  });

  final RouteSpec spec;
  final String Function(GText) text;
  final VoidCallback onComplete;
  final List<String> initialLog;
  final void Function(List<String> log)? onLog;

  @override
  State<RouteView> createState() => _RouteViewState();
}

class _RouteViewState extends State<RouteView> {
  late final RouteGame game = RouteGame(widget.spec)..replay(widget.initialLog);
  late final Map<String, Offset> layout = routeLayout(widget.spec.nodes);
  Timer? _hintTimer;
  Timer? _flowTimer;
  bool _hint = false;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _flowTimer?.cancel();
    super.dispose();
  }

  String t(GText g) => widget.text(g);
  String label(String k) => widget.spec.labels[k] == null ? '' : t(widget.spec.labels[k]!);
  String name(String id) {
    final n = widget.spec.nodes.where((n) => n.id == id).firstOrNull;
    if (n == null) return '';
    return n.player || n.name == null ? label('you') : t(n.name!);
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

  void _do(void Function() f) {
    final phase = game.phase, level = game.level;
    final logged = game.log.length;
    setState(f);
    if (game.log.length != logged) widget.onLog?.call(List.of(game.log));
    if (game.phase != phase || game.level != level) _arm();
    if (game.phase == RoutePhase.flowing) _runFlow();
    if (game.phase == RoutePhase.done) widget.onComplete();
  }

  void _runFlow() {
    _flowTimer?.cancel();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      setState(game.runFlow);
      _arm();
      return;
    }
    _flowTimer = Timer.periodic(routeHopTime, (timer) {
      if (!mounted) return timer.cancel();
      late bool more;
      setState(() => more = game.step());
      if (!more) {
        timer.cancel();
        _arm();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lv = game.current;
    final say = game.phase == RoutePhase.talk ? game.talk.firstOrNull : null;
    final buttons = <Widget>[];
    switch (game.phase) {
      case RoutePhase.pay:
        buttons.add(
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TableButton(
                  '${label('pay')} ${game.payAmount} a ${name(game.payTo)}',
                  key: const ValueKey('route-pay'),
                  onPressed: game.canPay ? () => _do(() => game.pay()) : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TableButton(
                  label('clear'),
                  key: const ValueKey('route-clear'),
                  primary: false,
                  onPressed: game.path.isEmpty ? null : () => _do(game.clear),
                ),
              ),
            ],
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
      case RoutePhase.talk || RoutePhase.flowing || RoutePhase.done:
        break;
    }
    final inLevel = game.nodesInLevel;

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
                SizedBox(
                  height: 96,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: SingleChildScrollView(
                      child: say != null
                          ? TableBubble(key: const ValueKey('route-say'), name: name(say.name), text: t(say.text))
                          : _hint && lv.hint != null
                          ? TableBubble(key: const ValueKey('route-hint-text'), text: t(lv.hint!))
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: TablePaper(
                    padding: EdgeInsets.zero,
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final size = box.biggest;
                        Offset at(String id) => Offset(layout[id]!.dx * size.width, layout[id]!.dy * size.height);
                        return Stack(
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _StreetsPainter(
                                  channels: [
                                    for (final c in lv.channels) (at(c.a), at(c.b), c.a, c.b, game.water[c.key]!),
                                  ],
                                  path: [for (final n in game.path) at(n)],
                                  lit: game.lit == null ? null : [for (final n in game.lit!) at(n)],
                                  grey: game.greyHop == null || game.flow == null
                                      ? null
                                      : (at(game.flow!.path[game.greyHop! - 1]), at(game.flow!.path[game.greyHop!])),
                                ),
                              ),
                            ),
                            for (final n in widget.spec.nodes)
                              if (inLevel.contains(n.id))
                                Positioned(
                                  left: at(n.id).dx - (n.big ? 34 : 28),
                                  top: at(n.id).dy - (n.big ? 30 : 24),
                                  width: n.big ? 68 : 56,
                                  child: _House(
                                    node: n,
                                    name: name(n.id),
                                    selected: game.path.contains(n.id),
                                    onTap: () => _do(() => game.touch(n.id)),
                                  ),
                                ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ...buttons,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _House extends StatelessWidget {
  const _House({required this.node, required this.name, required this.selected, required this.onTap});

  final RouteNode node;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final side = node.big ? 40.0 : 32.0;
    return GestureDetector(
      key: ValueKey('route-node-${node.id}'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: side,
            height: side,
            decoration: BoxDecoration(
              color: TableInk.paper,
              border: Border.all(color: selected ? TableInk.orange : TableInk.ink, width: selected ? 3 : 1.6),
            ),
            alignment: Alignment.center,
            child: node.icon != null
                ? AppIcon(node.icon!, size: side - 8)
                : node.sign != null
                ? KitObject('sign-${node.sign}', width: side - 6)
                : node.player
                ? Icon(Icons.home_outlined, size: side - 10, color: TableInk.ink)
                : null,
          ),
          Text(name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: hand(13.5)),
        ],
      ),
    );
  }
}

/// Las calles: un tubo entre dos casas con un cubo pequeño en cada punta (el agua de ese lado,
/// sobre lo que tiene el canal entero), la ruta trazada a tinta, la buena en naranja y el tramo que
/// no aguanta en gris.
class _StreetsPainter extends CustomPainter {
  _StreetsPainter({required this.channels, required this.path, this.lit, this.grey});

  final List<(Offset, Offset, String, String, Map<String, int>)> channels;
  final List<Offset> path;
  final List<Offset>? lit;
  final (Offset, Offset)? grey;

  @override
  void paint(Canvas canvas, Size size) {
    // Cuadrícula del papel.
    final grid = Paint()
      ..color = TableInk.grid
      ..strokeWidth = 0.6;
    for (var x = 0.0; x < size.width; x += 18) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 18) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final tube = Paint()
      ..color = TableInk.ink
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final inside = Paint()
      ..color = TableInk.paper
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (final (a, b, ida, idb, w) in channels) {
      canvas.drawLine(a, b, tube);
      canvas.drawLine(a, b, inside);
      final total = (w[ida] ?? 0) + (w[idb] ?? 0);
      for (final (end, id, f) in [(a, ida, 0.3), (b, idb, 0.7)]) {
        final c = Offset.lerp(a, b, f)!;
        final r = Rect.fromCenter(center: c, width: 22, height: 26);
        BucketPainter(
          fraction: total == 0 ? 0 : (w[id] ?? 0) / total,
          handle: false,
          outline: TableInk.ink,
        ).paintBucket(canvas, r);
        final tp = TextPainter(
          text: TextSpan(text: '${w[id] ?? 0}', style: hand(14)),
          textDirection: TextDirection.ltr,
        )..layout();
        final away = (end - c);
        final n = away.distance == 0 ? Offset.zero : Offset(-away.dy, away.dx) / away.distance;
        tp.paint(canvas, c + n * 18 - Offset(tp.width / 2, tp.height / 2));
      }
    }
    void line(List<Offset> pts, Color color, double width) {
      final p = Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      for (var k = 0; k + 1 < pts.length; k++) {
        final a = pts[k], b = pts[k + 1];
        final d = (b - a);
        final cut = math.min(26.0, d.distance / 3);
        final u = d / d.distance;
        canvas.drawLine(a + u * cut, b - u * cut, p);
      }
    }

    if (lit != null) line(lit!, TableInk.orange.withValues(alpha: 0.85), 7);
    if (path.length > 1) line(path, TableInk.ink.withValues(alpha: 0.55), 3);
    if (grey != null) line([grey!.$1, grey!.$2], const Color(0xFF9AA0A6), 8);
  }

  @override
  bool shouldRepaint(_StreetsPainter old) => true;
}

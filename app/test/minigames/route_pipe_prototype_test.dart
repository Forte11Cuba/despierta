// PROTOTIPO (9 dic 2026): "La ruta" con tuberías (lib/minigames/route/route_pipe_prototype.dart).
// Monta una pantalla de 360×640 como la del minijuego (título, globo, papel, botones) con los
// planos y las cifras del guion del capítulo 4, y comprueba que se dibuja sin errores.
//
// Para sacar los PNG (con Roboto y Patrick Hand, no los cuadritos de los tests):
//   ROUTE_PIPE_OUT=/ruta/de/salida flutter test test/minigames/route_pipe_prototype_test.dart
// Sin ROUTE_PIPE_OUT no escribe nada.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/minigames/route/route_game.dart';
import 'package:despierta/minigames/route/route_pipe_prototype.dart';
import 'package:despierta/minigames/route/route_view.dart';
import 'package:despierta/minigames/table/table_stage.dart';
import 'package:despierta/phone/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _playerName = 'Daniela';

Chapter _chapter() => parseChapter(
  File('assets/content/chapters/04-the-lightning/script.yaml').readAsStringSync(),
  speakers: parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync()).keys.toSet(),
  folder: '04-the-lightning',
);

String _t(GText g) => g.resolve(Gender.f).replaceAll('{nombre}', _playerName);

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      final bytes = File(p).readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  final root = Platform.environment['FLUTTER_ROOT'] ?? '';
  final mf = '$root/bin/cache/artifacts/material_fonts';
  await load('Handwriting', ['assets/fonts/PatrickHand-Regular.ttf']);
  if (File('$mf/Roboto-Regular.ttf').existsSync()) {
    await load('Roboto', ['$mf/Roboto-Regular.ttf', '$mf/Roboto-Bold.ttf', '$mf/Roboto-Italic.ttf']);
    await load('MaterialIcons', ['$mf/MaterialIcons-Regular.otf']);
  }
}

/// Un estado a dibujar.
class _State {
  const _State(
    this.file,
    this.level, {
    required this.water,
    this.held = const {},
    this.say,
    this.pinned,
    this.buttons = const [],
    this.tag,
    this.slide,
    this.splitGaps = true,
    this.heldGapFactor = PipeDims.gapHeld,
  });

  final String file;
  final RouteLevel level;
  final Map<String, Map<String, int>> water;
  final Map<String, Map<String, int>> held;
  final (String, String)? say;
  final (String, String)? pinned;
  final List<(String, bool)> buttons;
  final String? tag;
  final PipeSlide? slide;
  final bool splitGaps;
  final double heldGapFactor;
}

class _Screen extends StatelessWidget {
  const _Screen({required this.spec, required this.state, required this.dims, required this.onPlan});

  final RouteSpec spec;
  final _State state;
  final PipeDims dims;
  final void Function(RoutePipePainter) onPlan;

  @override
  Widget build(BuildContext context) {
    final lv = state.level;
    final bubble = state.say ?? state.pinned;
    return ColoredBox(
      color: const Color(0xFF15181B),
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
                    child: Text(lv.title == null ? '' : _t(lv.title!), style: hand(18, color: Colors.white70)),
                  ),
                  const Icon(Icons.help_outline, color: Colors.white),
                  const SizedBox(width: 12),
                ],
              ),
            ),
            SizedBox(
              height: 132,
              child: Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  child: bubble == null
                      ? const SizedBox.shrink()
                      : TableBubble(name: bubble.$1, text: bubble.$2, more: state.say != null),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: TablePaper(
                padding: EdgeInsets.zero,
                child: LayoutBuilder(builder: (context, box) => _plan(box.biggest)),
              ),
            ),
            const SizedBox(height: 8),
            if (state.buttons.isEmpty)
              const SizedBox(height: 48)
            else
              Row(
                children: [
                  for (final (i, (label, primary)) in state.buttons.indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      flex: primary ? 3 : 2,
                      child: _Button(label, primary: primary),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _plan(Size size) {
    final lv = state.level;
    final nodes = {for (final n in spec.nodes) n.id: n};
    final nameStyle = hand(RouteDims.nameSize);
    Size measure(String s) {
      final tp = TextPainter(
        text: TextSpan(text: s, style: nameStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      return Size(tp.width + 2, tp.height);
    }

    String name(String id) {
      final n = nodes[id]!;
      return n.player || n.name == null ? _t(spec.labels['you']!) : _t(n.name!);
    }

    final figureStyle = const TextStyle(
      fontFamily: 'Roboto',
      fontSize: RouteDims.figureSize,
      fontWeight: FontWeight.w700,
      height: 1,
    );
    final fp = TextPainter(
      text: TextSpan(text: '88', style: figureStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    final plan = RoutePlan(
      size: size,
      level: lv,
      nodes: nodes,
      names: {for (final id in lv.layout.keys) id: name(id)},
      measure: measure,
      figure: fp.size,
    );
    final painter = RoutePipePainter(
      plan: plan,
      level: lv,
      player: spec.player,
      water: state.water,
      held: state.held,
      dims: dims,
      figureStyle: figureStyle,
      slide: state.slide,
      splitGaps: state.splitGaps,
      heldGapFactor: state.heldGapFactor,
    );
    onPlan(painter);
    Rect? tag;
    final tagStyle = const TextStyle(
      color: RouteColors.mine,
      fontSize: RouteDims.figureSize,
      fontWeight: FontWeight.w700,
    );
    if (state.tag != null) {
      final tp = TextPainter(
        text: TextSpan(text: state.tag, style: tagStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tag = plan.tagRect(lv.to, Size(tp.width + 12, tp.height + 6));
    }
    return Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: painter)),
        for (final id in lv.layout.keys) ...[
          _house(plan, nodes[id]!),
          Positioned.fromRect(
            rect: plan.labels[id]!.$1,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(plan.labels[id]!.$2, textAlign: TextAlign.center, style: nameStyle),
            ),
          ),
        ],
        if (tag != null)
          Positioned.fromRect(
            rect: tag,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: TableInk.paper,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: RouteColors.mine, width: 1.3),
              ),
              child: Center(child: Text(state.tag!, style: tagStyle)),
            ),
          ),
      ],
    );
  }

  Widget _house(RoutePlan plan, RouteNode node) {
    final p = plan.at[node.id]!;
    final r = plan.radius(node.id);
    final side = r * 2, inner = side - 14;
    return Positioned(
      left: p.dx - r,
      top: p.dy - r,
      width: side,
      height: side,
      child: Container(
        decoration: BoxDecoration(
          color: TableInk.paper,
          shape: BoxShape.circle,
          border: Border.all(color: TableInk.ink, width: RouteDims.ray),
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
    );
  }
}

/// Como TableButton, pero con la letra dicha (en los tests, un botón de Material sin letra sale en
/// cuadritos).
class _Button extends StatelessWidget {
  const _Button(this.label, {required this.primary});

  final String label;
  final bool primary;

  @override
  Widget build(BuildContext context) => Container(
    height: 48,
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      color: primary ? const Color(0xFFE9E4D8) : const Color(0xFF3A4046),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16.5,
        fontWeight: FontWeight.w700,
        color: primary ? TableInk.ink : Colors.white,
      ),
    ),
  );
}

void main() {
  final out = Platform.environment['ROUTE_PIPE_OUT'];
  final chapter = _chapter();
  final ruta = chapter.minigames['ruta'] as RouteSpec;
  RouteLevel level(String id) => ruta.levels.firstWhere((l) => l.id == id);
  Map<String, Map<String, int>> rest(RouteLevel lv) => {for (final c in lv.channels) c.key: Map.of(c.water)};
  String label(String k) => _t(ruta.labels[k]!);
  String sayer(String id) => _t(ruta.nodes.firstWhere((n) => n.id == id).name!);

  final n1 = level('n1'), n2 = level('n2'), d = level('d');
  final clear = (label('clear'), false);
  final states = [
    _State(
      'n1-reposo',
      n1,
      water: rest(n1),
      say: (sayer(n1.say.last.name), _t(n1.say.last.text)),
      buttons: [('${label('pay')} 3 a ${sayer('tomas')}', true), clear],
    ),
    _State(
      'n1-deslizando',
      n1,
      water: rest(n1),
      slide: const PipeSlide(from: 'tu', to: 'tomas', progress: [0.7, 0.5, 0.3]),
    ),
    _State(
      'n2-reposo',
      n2,
      water: rest(n2),
      say: (sayer(n2.say.first.name), _t(n2.say.first.text)),
      buttons: [('${label('pay')} 3 a ${sayer('mayra')}', true), clear],
    ),
    _State(
      'd-reposo',
      d,
      water: rest(d),
      say: (sayer(d.say.first.name), _t(d.say.first.text)),
      buttons: [('${label('pay')} 10 a ${sayer('yosvany')}', true), clear],
    ),
    // Primera parte (6, por Tomás) en camino: cada tramo, 6 apartadas en medio del tubo.
    _State(
      'd-en-camino',
      d,
      water: {
        channelKey('tu', 'nodo'): {'tu': 5, 'nodo': 0},
        channelKey('nodo', 'tomas'): {'nodo': 4, 'tomas': 1},
        channelKey('tomas', 'yosvany'): {'tomas': 0, 'yosvany': 2},
        channelKey('nodo', 'mayra'): {'nodo': 4, 'mayra': 3},
        channelKey('mayra', 'yosvany'): {'mayra': 7, 'yosvany': 0},
      },
      held: {
        channelKey('tu', 'nodo'): {'tu': 6},
        channelKey('nodo', 'tomas'): {'nodo': 6},
        channelKey('tomas', 'yosvany'): {'tomas': 6},
      },
      pinned: (sayer('tomas'), _t(d.splitHeld!)),
      buttons: [(label('part'), true), clear],
      tag: '6 ${label('of')} 10',
    ),
  ];
  // Variantes para comparar: D decidido con un solo hueco (las 11 en fila en reposo) y en camino con
  // los dos huecos más apretados (¾ de gota).
  final dRest = states.firstWhere((s) => s.file == 'd-reposo');
  final dHeld = states.firstWhere((s) => s.file == 'd-en-camino');
  states.addAll([
    _State('d-reposo-fila', d, water: dRest.water, say: dRest.say, buttons: dRest.buttons, splitGaps: false),
    _State(
      'd-en-camino-apretado',
      d,
      water: dHeld.water,
      held: dHeld.held,
      pinned: dHeld.pinned,
      buttons: dHeld.buttons,
      tag: dHeld.tag,
      heldGapFactor: 0.75,
    ),
  ]);

  setUpAll(_loadFonts);

  for (final drop in [8.0, 10.0]) {
    for (final ratio in [2.0, 3.0]) {
      for (final s in states) {
        testWidgets('tuberías: ${s.file}, gota ${drop.round()} dp, ×$ratio', (tester) async {
          tester.view.physicalSize = Size(360 * ratio, 640 * ratio);
          tester.view.devicePixelRatio = ratio;
          addTearDown(tester.view.reset);
          final boundary = GlobalKey();
          RoutePipePainter? painter;
          await tester.pumpWidget(
            MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(fontFamily: 'Roboto'),
              home: Material(
                child: RepaintBoundary(
                  key: boundary,
                  child: _Screen(spec: ruta, state: s, dims: PipeDims(drop), onPlan: (p) => painter = p),
                ),
              ),
            ),
          );
          // Las señas y el icono de Naranjita: decodificar de verdad antes de la captura.
          for (final img in tester.widgetList<Image>(find.byType(Image))) {
            await tester.runAsync(() => precacheImage(img.image, tester.element(find.byWidget(img))));
          }
          await tester.pump();
          expect(tester.takeException(), isNull);

          final p = painter!;
          if (ratio == 2.0) {
            for (final e in p.tubes.entries) {
              final t = e.value;
              // ignore: avoid_print
              print(
                '${s.file} ${drop.round()}dp ${e.key}: largo útil ${t.usable.toStringAsFixed(1)} dp, '
                'cap ${t.capacity}, gota a lo largo ${t.ext.toStringAsFixed(1)}, '
                '${t.bar ? 'BARRA' : 'paso ${t.step.toStringAsFixed(1)}, hueco en reposo ${t.restGap.toStringAsFixed(1)} dp'}'
                '${t.gaps > 1 ? ' (nivel con gotas en camino: 2 huecos de ≥ ${t.minGap.toStringAsFixed(1)})' : ''}',
              );
            }
          }

          if (out != null) {
            final ro = tester.renderObject<RenderRepaintBoundary>(find.byKey(boundary));
            final png = await tester.runAsync(() async {
              final image = await ro.toImage(pixelRatio: ratio);
              final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
              image.dispose();
              return bytes!;
            });
            Directory(out).createSync(recursive: true);
            File('$out/${s.file}-${drop.round()}dp-x${ratio.round()}.png').writeAsBytesSync(png!.buffer.asUint8List());
          }
        });
      }
    }
  }
}

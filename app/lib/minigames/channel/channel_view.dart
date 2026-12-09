// Interfaz de "Dos cubos" (script.md §12.8), plano "mesa" de día: el banco de Tomás (la viñeta
// `images.background`, oscurecida), sus manos arriba, las del jugador abajo, la libreta de Tomás a
// un lado ("la cadena": solo abrir y cerrar) y, en el centro, los dos cubos unidos por un tubo
// (bucket.dart, los dibuja el motor). Antes de abrir y después de cerrar, una jarra pequeña junto a
// cada mano con su agua. Sin arrastres ni cronómetro; no se puede perder. 360×640 dp.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../bitcoin_apps/naranjita/lightning/bucket.dart';
import '../../engine/model.dart';
import '../../phone/ui_strings.dart';
import '../table/table_stage.dart';
import 'channel_game.dart';

/// Tiempo ante un botón hasta mostrar su pista.
const channelHintDelay = Duration(seconds: 15);

class ChannelView extends StatefulWidget {
  const ChannelView({
    super.key,
    required this.spec,
    required this.text,
    required this.onComplete,
    this.initialLog = const [],
    this.onLog,
    this.folder = '',
    this.gender = 'n',
  });

  final ChannelSpec spec;
  final String Function(GText) text;
  final VoidCallback onComplete;
  final List<String> initialLog;
  final void Function(List<String> log)? onLog;
  final String folder;
  final String gender;

  @override
  State<ChannelView> createState() => _ChannelViewState();
}

class _ChannelViewState extends State<ChannelView> {
  late final ChannelGame game = ChannelGame(widget.spec)..replay(widget.initialLog);
  Timer? _hintTimer;
  bool _hint = false;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheKit(context, [
      'libreta-tomas',
      playerHands(widget.gender, 'apoyadas'),
      neighborHands(widget.spec.otherId, 'apoyadas'),
    ]);
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  String t(GText g) => widget.text(g);
  String label(String k) => widget.spec.labels[k] == null ? '' : t(widget.spec.labels[k]!);
  String name(String id) => id == channelYou ? label('you') : t(widget.spec.otherName);

  void _arm() {
    _hintTimer?.cancel();
    _hint = false;
    if (game.waitsButton) {
      _hintTimer = Timer(channelHintDelay, () {
        if (mounted) setState(() => _hint = true);
      });
    }
  }

  void _do(void Function() f) {
    final before = game.step;
    final logged = game.log.length;
    setState(f);
    if (game.log.length != logged) widget.onLog?.call(List.of(game.log));
    if (game.step != before) _arm();
    if (game.done) widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final s = game.current;
    final fb = game.feedback;
    final cubes = game.cubes;
    final other = widget.spec.otherId;
    final hint = _hint && game.hintKey != null ? widget.spec.hints[game.hintKey] : null;

    // Arriba: quien habla.
    Widget? top;
    if (fb != null) {
      top = TableBubble(key: const ValueKey('channel-feedback'), name: name(fb.name), text: t(fb.text));
    } else if (s?.kind == ChannelStepKind.say) {
      top = TableBubble(key: const ValueKey('channel-say'), name: name(s!.say!.name), text: t(s.say!.text));
    } else if (s?.kind == ChannelStepKind.ask) {
      top = TableBubble(key: const ValueKey('channel-ask'), name: name(s!.ask!.name), text: t(s.ask!.text));
    }

    final buttons = <Widget>[];
    if (game.waitsButton) {
      switch (s!.kind) {
        case ChannelStepKind.open:
          buttons.add(TableButton(label('open'), key: const ValueKey('channel-open'), onPressed: () => _do(game.open)));
        case ChannelStepKind.pay:
          buttons.add(
            TableButton(
              '${label('pay')} ${s.amount}',
              key: const ValueKey('channel-pay'),
              onPressed: () => _do(game.pay),
            ),
          );
        case ChannelStepKind.ask:
          buttons.add(
            Row(
              children: [
                for (var i = 0; i < s.options.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: TableButton(
                      t(s.options[i].text),
                      key: ValueKey('channel-option-$i'),
                      onPressed: () => _do(() => game.answer(i)),
                    ),
                  ),
                ],
              ],
            ),
          );
        case ChannelStepKind.close:
          buttons.add(
            TableButton(label('close'), key: const ValueKey('channel-close'), onPressed: () => _do(game.close)),
          );
        case ChannelStepKind.finish:
          buttons.add(
            TableButton(label('finish'), key: const ValueKey('channel-finish'), onPressed: () => _do(game.finish)),
          );
        case ChannelStepKind.say:
          break;
      }
    }

    final unit = label('unit');
    return GestureDetector(
      key: const ValueKey('channel-table'),
      behavior: HitTestBehavior.opaque,
      onTap: game.waitsButton ? null : () => _do(game.tap),
      child: TableStage(
        table: null,
        background: widget.spec.background,
        folder: widget.folder,
        lamp: const Alignment(0, -0.2),
        objects: [
          TableObject(neighborHands(other, 'apoyadas'), const Rect.fromLTWH(110, 96, 140, 92)),
          const TableObject('libreta-tomas', Rect.fromLTWH(232, 196, 120, 140)),
          TableObject(playerHands(widget.gender, 'apoyadas'), const Rect.fromLTWH(96, 448, 168, 112)),
        ],
        writing: [
          // La libreta: "la cadena", solo abrir y cerrar.
          Positioned(
            left: 242,
            top: 210,
            width: 100,
            height: 118,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: Column(
                key: const ValueKey('channel-chain'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label('chain'), style: hand(16, color: TableInk.faded)),
                  for (final l in game.chainLines) Text(t(l), style: hand(15)),
                ],
              ),
            ),
          ),
          // Los dos cubos y el tubo (o las jarras, fuera del canal).
          Positioned(
            left: 8,
            top: 214,
            width: 224,
            height: 200,
            child: cubes == null
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Flexible(
                        child: _Jar(
                          name: label('you'),
                          water: game.jars[channelYou] ?? 0,
                          max: _max,
                          unit: unit,
                          id: 'tu',
                        ),
                      ),
                      Flexible(
                        child: _Jar(name: name(other), water: game.jars[other] ?? 0, max: _max, unit: unit, id: other),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      BucketPair(
                        key: const ValueKey('channel-buckets'),
                        left: cubes[channelYou] ?? 0,
                        right: cubes[other] ?? 0,
                        width: 216,
                        height: 120,
                        semanticLabel:
                            '${label('you')}: ${cubes[channelYou]} $unit. ${name(other)}: ${cubes[other]} $unit.',
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${label('you')}: ${cubes[channelYou]}',
                                key: ValueKey('channel-you-${cubes[channelYou]}'),
                                style: hand(20, color: Colors.white),
                              ),
                            ),
                          ),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${name(other)}: ${cubes[other]}',
                                key: ValueKey('channel-other-${cubes[other]}'),
                                style: hand(20, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
        ui: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 40,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: game.waitsButton
                        ? IconButton(
                            key: const ValueKey('channel-hint'),
                            tooltip: UiStrings.hintButton,
                            onPressed: () => setState(() => _hint = true),
                            icon: const Icon(Icons.help_outline, color: Colors.white),
                          )
                        : null,
                  ),
                ),
                if (top != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 130),
                    child: SingleChildScrollView(child: top),
                  ),
                const Spacer(),
                if (hint != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TableBubble(key: const ValueKey('channel-hint-text'), text: t(hint)),
                  ),
                ...buttons,
              ],
            ),
          ),
        ),
      ),
    );
  }

  int get _max => [...widget.spec.start.values, 1].reduce((a, b) => a > b ? a : b);
}

/// Una jarra con su agua (fuera del canal): un cubo pequeño sin asa y su cifra.
class _Jar extends StatelessWidget {
  const _Jar({required this.name, required this.water, required this.max, required this.unit, required this.id});

  final String name;
  final int water;
  final int max;
  final String unit;
  final String id;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SatsBucket(
        capacity: max,
        fill: water,
        width: 64,
        height: 72,
        handle: false,
        semanticLabel: '$name: $water $unit',
      ),
      const SizedBox(height: 4),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$name: $water',
          key: ValueKey('channel-jar-$id-$water'),
          style: hand(19, color: Colors.white),
        ),
      ),
    ],
  );
}

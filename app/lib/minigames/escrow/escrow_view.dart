// "La lata con candado" en la mesa del portal de Mayra, de día (script.md §12.12). Cenital: tus
// manos abajo con los frijoles, la raya de tiza en medio ("Aquí" / "Santiago"), Rolando arriba con
// sus billetes y Mayra a un lado con la llave. Los frijoles solo brillan en naranja cuando la lata se
// abre hacia Rolando y le llegan. Sin animaciones pesadas: las piezas cambian de sitio con
// AnimatedPositioned. Lógica en escrow_game.dart.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../engine/model.dart';
import '../../phone/theme.dart';
import '../../phone/ui_strings.dart';
import '../../phone/apps/barter_chat_view.dart' show SignAvatar;
import '../table/table_stage.dart';
import 'escrow_game.dart';

class EscrowView extends StatefulWidget {
  const EscrowView({
    super.key,
    required this.spec,
    required this.text,
    required this.onComplete,
    this.initialLog = const [],
    this.onLog,
    this.playerName = '',
    this.gender = 'n',
    this.hintSign,
  });

  /// `hint_sign` (script.md §6.1): la seña de quien da las pistas (Mayra), junto a la pista.
  final String? hintSign;

  final EscrowSpec spec;
  final String Function(GText) text;
  final VoidCallback onComplete;
  final List<String> initialLog;
  final void Function(List<String>)? onLog;
  final String playerName;
  final String gender;

  @override
  State<EscrowView> createState() => _EscrowViewState();
}

enum _ResetPhase { none, fromThere, toCan, toPlayer, intoCan }

class _EscrowViewState extends State<EscrowView> {
  late final EscrowGame g = EscrowGame.replay(widget.spec, widget.initialLog);
  Timer? _hintTimer;
  Timer? _resetTimer;
  bool _hint = false;
  late int _seenReset = g.resetCount;
  _ResetPhase _resetPhase = _ResetPhase.none;

  @override
  void initState() {
    super.initState();
    _armHint();
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _resetTimer?.cancel();
    super.dispose();
  }

  void _armHint() {
    _hintTimer?.cancel();
    _hint = false;
    _hintTimer = Timer(const Duration(seconds: 15), () {
      if (mounted) setState(() => _hint = true);
    });
  }

  void _startResetAnimation() {
    _resetTimer?.cancel();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _resetPhase = _ResetPhase.none;
      return;
    }
    _resetPhase = _ResetPhase.fromThere;
    _resetTimer = Timer(const Duration(milliseconds: 30), () {
      if (!mounted) return;
      setState(() => _resetPhase = _ResetPhase.toCan);
      _resetTimer = Timer(const Duration(milliseconds: 380), () {
        if (!mounted) return;
        setState(() => _resetPhase = _ResetPhase.toPlayer);
        _resetTimer = Timer(const Duration(milliseconds: 380), () {
          if (!mounted) return;
          if (g.lastResetLocked) {
            setState(() => _resetPhase = _ResetPhase.intoCan);
            _resetTimer = Timer(const Duration(milliseconds: 380), () {
              if (!mounted) return;
              setState(() => _resetPhase = _ResetPhase.none);
            });
          } else {
            setState(() => _resetPhase = _ResetPhase.none);
          }
        });
      });
    });
  }

  void _do(void Function() f) {
    _resetTimer?.cancel();
    _resetPhase = _ResetPhase.none;
    setState(() {
      f();
      if (g.resetCount != _seenReset) {
        _seenReset = g.resetCount;
        _startResetAnimation();
      }
    });
    widget.onLog?.call(List.of(g.log));
    _armHint();
    if (g.finished) widget.onComplete();
  }

  String _name(String id) {
    if (id == 'tu') return widget.playerName;
    final s = widget.spec.seat(id);
    return s == null ? '' : widget.text(s.name);
  }

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    final t = g.table;
    final kit = spec.kit;
    final there = spec.there;
    final keeper = spec.keeper;
    // Billetes: delante de Rolando o, al pagar, en tu mano; `money_crosses` los pasa un momento.
    final moneyHere = t.moneyHere || g.play == 'money_crosses';
    final goodsCross = g.play == 'goods_cross';
    Rect bean(int i, double y) => Rect.fromLTWH(118 + 26.0 * i, y, 24, 24);
    final animatingReset = _resetPhase != _ResetPhase.none;
    final showClosed = animatingReset ? false : t.closed;
    final objects = <TableObject>[
      TableObject(
        showClosed ? (kit['closed'] ?? 'lata-cerrada') : (kit['open'] ?? 'lata-abierta'),
        const Rect.fromLTWH(140, 360, 80, 80),
        key: ValueKey('es-can-${showClosed ? 'closed' : 'open'}'),
      ),
      if (showClosed)
        TableObject(kit['lock'] ?? 'candado', const Rect.fromLTWH(196, 404, 28, 28), key: const ValueKey('es-padlock'))
      else
        TableObject(kit['unlocked'] ?? 'candado-abierto', const Rect.fromLTWH(232, 410, 26, 26)),
      if (there != null) TableObject('hands-${there.id}-apoyadas', const Rect.fromLTWH(100, -10, 160, 120)),
      // Mayra (mediadora solo en la mesa; en la app, la llave es del nodo), sentada a un lado: su mano, con la
      // pulsera de cuentas, entra por el borde derecho y sostiene la llave junto al candado. La
      // pieza `hands-mayra-llave` tiene la manga a la izquierda: se pone en espejo. Sin ella, la
      // llave sola en la mesa.
      if (keeper != null && tableKit.contains('hands-${keeper.id}-llave'))
        TableObject(
          'hands-${keeper.id}-llave',
          const Rect.fromLTWH(206, 318, 168, 91),
          key: const ValueKey('es-keeper-hand'),
          flipX: true,
        )
      else
        TableObject(kit['key'] ?? 'llave', const Rect.fromLTWH(292, 352, 30, 30)),
    ];
    final beans = <Widget>[
      if (animatingReset)
        for (var i = 0; i < spec.goodsCount; i++)
          AnimatedPositioned(
            key: ValueKey('es-bean-$i'),
            duration: const Duration(milliseconds: 350),
            left: switch (_resetPhase) {
              _ResetPhase.toCan || _ResetPhase.intoCan => 152 + i * 8.0,
              _ => bean(i, 0).left,
            },
            top: switch (_resetPhase) {
              _ResetPhase.fromThere => 190,
              _ResetPhase.toCan || _ResetPhase.intoCan => 388,
              _ResetPhase.toPlayer => 500,
              _ResetPhase.none => 500,
            },
            width: 24,
            height: 24,
            child: _resetPhase == _ResetPhase.fromThere
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: DColors.orange.withValues(alpha: 0.55), blurRadius: 10, spreadRadius: 1),
                      ],
                    ),
                    child: KitObject('${spec.goodsItem}-${i % 3 + 1}', width: 24),
                  )
                : KitObject('${spec.goodsItem}-${i % 3 + 1}', width: 24),
          )
      else ...[
        for (var i = 0; i < t.here; i++)
          AnimatedPositioned(
            key: ValueKey('es-bean-$i'),
            duration: const Duration(milliseconds: 350),
            left: bean(i, 0).left,
            top: goodsCross ? 190 : 500,
            width: 24,
            height: 24,
            child: KitObject('${spec.goodsItem}-${i % 3 + 1}', width: 24),
          ),
        for (var i = 0; i < t.there; i++)
          Positioned.fromRect(
            key: ValueKey('es-there-$i'),
            rect: bean(i, 190),
            child: DecoratedBox(
              // El brillo naranja tenue: sats que pasan a ser de Rolando.
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: DColors.orange.withValues(alpha: 0.55), blurRadius: 10, spreadRadius: 1)],
              ),
              child: KitObject('${spec.goodsItem}-${i % 3 + 1}', width: 24),
            ),
          ),
      ],
      AnimatedPositioned(
        key: const ValueKey('es-money'),
        duration: const Duration(milliseconds: 400),
        left: 150,
        top: moneyHere ? 456 : 128,
        width: 60,
        height: 40,
        child: KitObject(spec.moneyItem, width: 60),
      ),
    ];
    final chalk = <Widget>[
      const Positioned(left: 16, right: 16, top: 300, height: 4, child: CustomPaint(painter: _ChalkPainter())),
      Positioned(
        left: 20,
        top: 272,
        child: Text(
          widget.text(spec.labels['there'] ?? const GText.plain('')),
          style: hand(20, color: const Color(0xE6FFFFFF)),
        ),
      ),
      Positioned(
        left: 20,
        top: 310,
        child: Text(
          widget.text(spec.labels['here'] ?? const GText.plain('')),
          style: hand(20, color: const Color(0xE6FFFFFF)),
        ),
      ),
    ];
    final say = g.bubble;
    final opts = g.options;
    final btn = g.button;
    final hint = g.hint;
    return GestureDetector(
      key: const ValueKey('escrow-table'),
      behavior: HitTestBehavior.opaque,
      onTap: g.waitsTap ? () => _do(g.tap) : null,
      child: TableStage(
        table: spec.background == null ? 'mesa-noche' : null,
        background: spec.background,
        backgroundDim: const Color(0x55000000),
        lamp: const Alignment(-0.9, -0.95),
        objects: objects,
        bottom: [PlayerHandsAtEdge(playerHands(widget.gender, 'apoyadas'), left: 90, width: 180)],
        writing: [...chalk, ...beans],
        ui: Column(
          children: [
            if (say != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                child: Align(
                  alignment: say.name == 'tu' ? Alignment.centerRight : Alignment.centerLeft,
                  child: TableBubble(
                    key: const ValueKey('es-bubble'),
                    name: say.thought ? null : _name(say.name),
                    text: widget.text(say.text),
                    more: true,
                  ),
                ),
              ),
            const Spacer(),
            if (_hint && hint != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TablePaper(
                  child: Row(
                    children: [
                      if (widget.hintSign != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: SignAvatar(sign: widget.hintSign, size: 30, fallback: const SizedBox.shrink()),
                        ),
                      Expanded(
                        child: Text(widget.text(hint), key: const ValueKey('es-hint'), style: hand(17)),
                      ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Column(
                children: [
                  if (opts != null)
                    for (var i = 0; i < opts.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: TableButton(
                          widget.text(opts[i].text),
                          key: ValueKey('es-option-$i'),
                          onPressed: () => _do(() => g.choose(i)),
                        ),
                      ),
                  if (btn != null)
                    TableButton(
                      switch (btn) {
                        EscrowStepKind.lock => widget.text(spec.labels['lock'] ?? const GText.plain('')),
                        EscrowStepKind.release => widget.text(spec.labels['release'] ?? const GText.plain('')),
                        _ => UiStrings.mrFinish,
                      },
                      key: ValueKey('es-${btn.name}'),
                      onPressed: () => _do(switch (btn) {
                        EscrowStepKind.lock => g.lock,
                        EscrowStepKind.release => g.release,
                        _ => g.finish,
                      }),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// La raya de tiza: un trazo blanco irregular.
class _ChalkPainter extends CustomPainter {
  const _ChalkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xCCF4F1EA)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var x = 0.0; x < size.width; x += 18) {
      canvas.drawLine(Offset(x, (x ~/ 18).isEven ? 1 : 2.5), Offset(x + 13, (x ~/ 18).isEven ? 2.5 : 1), p);
    }
  }

  @override
  bool shouldRepaint(_ChalkPainter old) => false;
}

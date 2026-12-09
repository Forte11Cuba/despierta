// Interfaz de "Los vales" (script.md §12.11), plano "mesa" de día: los vecinos alrededor (sus
// manos y su teléfono, por su seña), tus manos abajo, los vales de la mesa delante (con su QR falso
// y su cifra) y tu teléfono con Marañón dibujado por el motor. Nada naranja: las fichas y los vales
// son grises. Sin cronómetro; no se puede perder. 360×640 dp.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../bitcoin_apps/maranon/voucher_view.dart';
import '../../engine/model.dart';
import '../../phone/app_icons.dart';
import '../../phone/comic_view.dart' show ThoughtCloud;
import '../../phone/ui_strings.dart';
import '../ledger/ledger_game.dart' show LedgerSay;
import '../table/table_stage.dart';
import 'vouchers_game.dart';

const vouchersHintDelay = Duration(seconds: 15);

/// Lo que tarda "Comprobando con la mint…" (espera de interfaz, spec del capítulo 5).
const vouchersCheckTime = Duration(milliseconds: 1000);

class VouchersView extends StatefulWidget {
  const VouchersView({
    super.key,
    required this.spec,
    required this.text,
    required this.tokens,
    required this.onComplete,
    this.paper = const {},
    this.vars = const {},
    this.voucherTokens = const {},
    this.spentByOther = const {},
    this.mintName = '',
    this.voucher,
    this.folder = '',
    this.gender = 'n',
  });

  final VouchersSpec spec;
  final String Function(GText) text;
  final List<int> tokens;
  final Set<String> paper;
  final Map<String, int> vars;
  final Map<String, List<int>> voucherTokens;
  final Set<String> spentByOther;
  final String mintName;
  final ({String id, String token, int amount, List<double>? screen})? Function(String id)? voucher;
  final String folder;
  final String gender;
  final void Function(List<int> tokens, Set<String> paper) onComplete;

  @override
  State<VouchersView> createState() => _VouchersViewState();
}

class _VouchersViewState extends State<VouchersView> {
  late final VouchersGame game = VouchersGame(
    widget.spec,
    tokens: widget.tokens,
    paper: widget.paper,
    vars: widget.vars,
    voucherTokens: widget.voucherTokens,
    spentByOther: widget.spentByOther,
  );
  Timer? _hintTimer;
  Timer? _check;
  bool _hint = false;
  bool _sent = false;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _check?.cancel();
    super.dispose();
  }

  String t(GText g) => widget.text(g);
  String name(String id) => id == 'tu' ? '' : t(widget.spec.seats.firstWhere((s) => s.id == id).name);

  void _arm() {
    _hintTimer?.cancel();
    _hint = false;
    if (game.waitsButton) {
      _hintTimer = Timer(vouchersHintDelay, () {
        if (mounted) setState(() => _hint = true);
      });
    }
  }

  void _do(void Function() f) {
    final before = game.step;
    setState(f);
    if (game.step != before) _arm();
    if (game.finished && !_sent) {
      _sent = true;
      widget.onComplete(List.of(game.tokens), Set.of(game.paper));
    }
  }

  void _touch(String id) {
    if (!game.touchVoucher(id)) return;
    setState(() {});
    _check = Timer(vouchersCheckTime, () {
      if (mounted) _do(game.scanDone);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = game.current;
    final fb = game.feedback;
    final hint = _hint && game.hintKey != null ? widget.spec.hints[game.hintKey] : null;
    Widget bubble(LedgerSay say, Key key) => say.name == 'tu'
        ? ThoughtCloud(t(say.text), key: key)
        : TableBubble(key: key, name: name(say.name), text: t(say.text));

    Widget? top;
    if (fb != null) {
      top = bubble(fb, const ValueKey('vo-feedback'));
    } else if (s != null) {
      top = switch (s.kind) {
        VouchersStepKind.think => ThoughtCloud(t(s.text!), key: const ValueKey('vo-think'), tapHint: true),
        VouchersStepKind.say => bubble(s.say!, const ValueKey('vo-say')),
        VouchersStepKind.ask || VouchersStepKind.keep => ThoughtCloud(t(s.text!), key: const ValueKey('vo-question')),
        VouchersStepKind.otherScan => TableBubble(
          key: const ValueKey('vo-other-scan'),
          name: name(s.seat!),
          text: widget.spentByOther.contains(s.voucher) ? UiStrings.mrSpent : UiStrings.mrRedeemedLoose,
        ),
        VouchersStepKind.pass => TableBubble(
          key: const ValueKey('vo-pass'),
          text: '${name(s.from!)} → ${name(s.to!)} · ${UiStrings.sats(s.amount)}',
        ),
        _ => null,
      };
    }

    final buttons = <Widget>[];
    if (game.waitsButton && s != null) {
      switch (s.kind) {
        case VouchersStepKind.choice || VouchersStepKind.ask || VouchersStepKind.keep:
          for (var i = 0; i < s.options.length; i++) {
            buttons.add(
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: TableButton(
                  t(s.options[i].text),
                  key: ValueKey('vo-option-$i'),
                  onPressed: () => _do(() => game.choose(i)),
                ),
              ),
            );
          }
        case VouchersStepKind.finish:
          buttons.add(
            TableButton(
              widget.spec.labels['finish'] == null ? UiStrings.mrFinish : t(widget.spec.labels['finish']!),
              key: const ValueKey('vo-finish'),
              onPressed: () => _do(game.finish),
            ),
          );
        default:
          break;
      }
    }

    final seats = widget.spec.seats;
    return GestureDetector(
      key: const ValueKey('vouchers-table'),
      behavior: HitTestBehavior.opaque,
      onTap: game.waitsButton || game.scan == ScanPhase.checking ? null : () => _do(game.tap),
      child: TableStage(
        table: widget.spec.background == null ? 'mesa-noche' : null,
        background: widget.spec.background,
        folder: widget.folder,
        lamp: const Alignment(0, -0.4),
        objects: [
          for (var i = 0; i < seats.length && i < 3; i++) ...[
            TableObject(neighborHands(seats[i].sign, 'apoyadas'), Rect.fromLTWH(14 + i * 116.0, 150, 100, 70)),
            TableObject('telefono-vecino', Rect.fromLTWH(40 + i * 116.0, 214, 50, 80)),
          ],
          TableObject(playerHands(widget.gender, 'apoyadas'), const Rect.fromLTWH(100, 500, 160, 100)),
        ],
        writing: [
          for (var i = 0; i < seats.length && i < 3; i++)
            Positioned(
              left: 14 + i * 116.0,
              top: 296,
              width: 100,
              child: Text(
                t(seats[i].name),
                textAlign: TextAlign.center,
                style: hand(17, color: Colors.white),
              ),
            ),
          // Los vales de la mesa.
          for (var i = 0; i < widget.spec.table.length; i++)
            if (widget.voucher?.call(widget.spec.table[i]) case final v?)
              Positioned(
                left: 40 + i * 90.0,
                top: 380,
                child: GestureDetector(
                  key: ValueKey('vo-voucher-${v.id}'),
                  onTap: () => _touch(v.id),
                  child: Opacity(
                    opacity: game.redeemed.contains(v.id) ? 0.45 : 1,
                    child: VoucherPaper(
                      voucher: v,
                      size: 80,
                      kit: game.redeemed.contains(v.id) ? 'vale-arrugado' : 'vale',
                    ),
                  ),
                ),
              ),
          // Tu teléfono, con Marañón.
          Positioned(
            left: 210,
            top: 360,
            width: 130,
            height: 140,
            child: Container(
              key: ValueKey('vo-phone-${game.balance}'),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: const Color(0xFF1B1E21), borderRadius: BorderRadius.circular(14)),
              child: Column(
                children: [
                  const AppIcon('maranon', size: 26),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${widget.spec.labels['balance'] == null ? '' : t(widget.spec.labels['balance']!)}: '
                      '${UiStrings.sats(game.balance)}',
                      style: const TextStyle(color: Colors.white, fontSize: 12.5),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Text(
                      switch (game.scan) {
                        ScanPhase.checking => UiStrings.mrChecking(widget.mintName),
                        ScanPhase.done => [
                          UiStrings.mrRedeemed(widget.voucherTokens[s?.voucher]?.fold<int>(0, (a, b) => a + b) ?? 0),
                          if (s?.check.isNotEmpty ?? false) UiStrings.mrRedeemedLoose,
                        ].join('\n'),
                        ScanPhase.idle => '',
                      },
                      key: ValueKey('vo-scan-${game.scan.name}'),
                      style: const TextStyle(color: Color(0xFFD5D8DB), fontSize: 11.5, height: 1.25),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (s?.kind == VouchersStepKind.keep)
            Positioned(
              left: 20,
              top: 300,
              child: Row(
                children: [
                  for (final o in s!.options)
                    Padding(
                      padding: const EdgeInsets.only(right: 18),
                      child: Column(
                        children: [
                          Container(
                            width: 40,
                            height: 8.0 + o.amount / 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFFB8BEC4),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          Text(UiStrings.groupThousands(o.amount), style: hand(15, color: Colors.white)),
                        ],
                      ),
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
                            key: const ValueKey('vo-hint'),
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
                    child: TableBubble(key: const ValueKey('vo-hint-text'), text: t(hint)),
                  ),
                ...buttons,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

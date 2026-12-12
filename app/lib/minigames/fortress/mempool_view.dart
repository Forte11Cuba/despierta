// Minijuego 4 (`type: mempool`): "La subasta de la mempool" (specs/08-the-fortress.md §14).
//
// En el portal de Rolando, sin corriente:
// - Ronda 1: tú escribes la página de 8 líneas eligiendo entre 10 papelitos (meta 33; importa lo
//   que paga por línea, no el importe).
// - Ronda 2: tú pagas y eliges cuánto ofrecer (1 = espera, 4 = entra, 10 = pagaste de más).
// - Ronda 3: subir la oferta de 1 a 4 (RBF: el viejo se tacha y entra el nuevo).

import 'package:flutter/material.dart';

import '../../bitcoin_apps/cajita/cajita_colors.dart';
import '../../engine/model.dart' show GText;
import '../../phone/ui_strings.dart';
import 'fortress_specs.dart';
import 'fortress_widgets.dart';
import 'mempool_game.dart';

class MempoolView extends StatefulWidget {
  const MempoolView({
    super.key,
    required this.spec,
    required this.text,
    required this.onComplete,
  });

  final MempoolSpec spec;
  final String Function(GText) text;
  final void Function(Map<String, int> vars) onComplete;

  @override
  State<MempoolView> createState() => _MempoolViewState();
}

class _MempoolViewState extends State<MempoolView> {
  late final MempoolGame _game = MempoolGame(widget.spec);
  String _speech = '';
  String? _speechSign;

  @override
  void initState() {
    super.initState();
    _speechSign = widget.spec.guideSign;
    if (widget.spec.round1Intro.isNotEmpty) {
      _speech = widget.spec.round1Intro.map(widget.text).join(' ');
    }
  }

  void _toggleSlip(MempoolSlip s) {
    setState(() {
      final changed = _game.toggleSlip(s.id);
      if (changed && _game.isYosvany(s.id) && widget.spec.yosvanyTrap != null) {
        _speech = widget.text(widget.spec.yosvanyTrap!);
        _speechSign = 'mercy';
      } else if (_game.round1Solved && widget.spec.round1Done != null) {
        _speech = widget.text(widget.spec.round1Done!);
        _speechSign = widget.spec.guideSign;
      }
    });
  }

  void _goRound2() {
    setState(() {
      _game.advanceToRound2();
      _speechSign = widget.spec.guideSign;
      if (widget.spec.round2Prompt != null) {
        _speech = widget.text(widget.spec.round2Prompt!);
      }
    });
  }

  void _pickRound2(int offer) {
    final opt = _game.chooseRound2(offer);
    if (opt == null) return;
    setState(() {
      _speechSign = widget.spec.guideSign;
      if (opt.reply != null) {
        _speech = widget.text(opt.reply!);
      } else if (opt.result == 'ok') {
        _speech = UiStrings.mempoolR2Ok;
      }
    });
  }

  void _bump() {
    setState(() {
      _game.bumpOffer();
      _speechSign = widget.spec.guideSign;
      final parts = <String>[
        if (widget.spec.round3AfterBump != null) widget.text(widget.spec.round3AfterBump!),
        if (widget.spec.round3ZeroQuestion != null) 'Yosvany: ${widget.text(widget.spec.round3ZeroQuestion!)}',
        if (widget.spec.round3ZeroAnswer != null) 'Mayra: ${widget.text(widget.spec.round3ZeroAnswer!)}',
      ];
      _speech = parts.join(' ');
    });
  }

  void _goClosing() {
    setState(() {
      _game.finishRound3();
      _speechSign = widget.spec.guideSign;
      if (widget.spec.closing.isNotEmpty) {
        _speech = widget.spec.closing.map(widget.text).join(' ');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      key: ValueKey('mempool-${widget.spec.id}'),
      color: const Color(0xFF1A1814),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_speech.isNotEmpty) FortressSpeechBanner(text: _speech, sign: _speechSign),
              const SizedBox(height: 10),
              Expanded(
                child: switch (_game.round) {
                  1 => _buildRound1(),
                  2 => _buildRound2(),
                  3 => _buildRound3(),
                  _ => _buildClosing(),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHint() {
    setState(() {
      _speechSign = widget.spec.guideSign;
      final selected = [
        for (final s in widget.spec.slips)
          if (_game.selectedIds.contains(s.id)) s,
      ];
      if (selected.isNotEmpty) {
        selected.sort((a, b) => a.perLine.compareTo(b.perLine));
        final lowest = selected.first;
        final rate = lowest.perLine == lowest.perLine.roundToDouble()
            ? '${lowest.perLine.round()}'
            : lowest.perLine.toStringAsFixed(1).replaceAll('.', ',');
        _speech = UiStrings.mempoolHintLowest(lowest.who, rate);
      } else {
        _speech = UiStrings.mempoolHintGeneral;
      }
    });
  }

  Widget _buildRound1() {
    final inspected = widget.spec.slips.where((s) => s.id == _game.inspectedId).firstOrNull;
    final fullButLow = _game.usedLines >= widget.spec.lines && !_game.round1Solved;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Marcador de la página: líneas ocupadas, premio y botón discreto de Pista.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF28241E),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: CajitaColors.contacts.withValues(alpha: 0.6)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      UiStrings.mempoolLines(_game.usedLines, widget.spec.lines),
                      key: const ValueKey('mempool-lines'),
                      style: const TextStyle(color: CajitaColors.text, fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      UiStrings.mempoolReward(_game.totalOffer, widget.spec.goal),
                      key: const ValueKey('mempool-reward'),
                      style: TextStyle(
                        color: _game.round1Solved ? CajitaColors.ok : CajitaColors.focus,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_game.round1Solved)
                      Container(
                        key: const ValueKey('mempool-block-ready'),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: CajitaColors.ok.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: CajitaColors.ok),
                        ),
                        child: const Text(
                          UiStrings.mempoolBlockReady,
                          style: TextStyle(color: CajitaColors.ok, fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                  ],
                ),
              ),
              TextButton.icon(
                key: const ValueKey('mempool-hint-btn'),
                style: TextButton.styleFrom(
                  foregroundColor: CajitaColors.secondary,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: _showHint,
                icon: const Icon(Icons.help_outline, size: 15),
                label: const Text(UiStrings.mempoolHintButton, style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
        // Barra visual del bloque (8 casillas): cada vecino ocupa su ancho en líneas.
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: SizedBox(
            key: const ValueKey('mempool-block-bar'),
            height: 24,
            child: Row(
              children: [
                for (final s in widget.spec.slips)
                  if (_game.selectedIds.contains(s.id))
                    Expanded(
                      flex: s.lines,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _rateColor(s.perLine).withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: _rateColor(s.perLine)),
                        ),
                        child: Text(
                          '${s.who.split(' ').first} (${s.lines})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: CajitaColors.text, fontSize: 10, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                for (var i = 0; i < _game.remainingLines; i++)
                  Expanded(
                    flex: 1,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F1C17),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFF453F35)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (fullButLow)
          Container(
            key: const ValueKey('mempool-full-warning'),
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF3A2A14),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: CajitaColors.focus),
            ),
            child: Text(
              UiStrings.mempoolFullLowGoal(widget.spec.lines, _game.totalOffer),
              style: const TextStyle(color: CajitaColors.text, fontSize: 12.5, height: 1.3),
            ),
          ),
        if (inspected != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              UiStrings.mempoolPerLine(inspected.who, inspected.perLine),
              style: const TextStyle(color: CajitaColors.secondary, fontSize: 12.5),
            ),
          ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView(
            children: [
              for (final s in widget.spec.slips)
                _SlipTile(
                  slip: s,
                  selected: _game.selectedIds.contains(s.id),
                  fits: _game.selectedIds.contains(s.id) || s.lines <= _game.remainingLines,
                  onTap: () => _toggleSlip(s),
                ),
            ],
          ),
        ),
        if (_game.round1Solved) ...[
          const SizedBox(height: 8),
          FilledButton(
            key: const ValueKey('mempool-r1-next'),
            style: FilledButton.styleFrom(
              backgroundColor: CajitaColors.focus,
              foregroundColor: CajitaColors.focusInk,
              minimumSize: const Size.fromHeight(46),
            ),
            onPressed: _goRound2,
            child: const Text(UiStrings.njContinue, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ],
      ],
    );
  }

  Widget _buildRound2() {
    return Column(
      key: const ValueKey('mempool-round-2'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        for (final opt in widget.spec.round2Options)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton(
              key: ValueKey('mempool-r2-opt-${opt.offer}'),
              style: OutlinedButton.styleFrom(
                foregroundColor: CajitaColors.text,
                side: const BorderSide(color: CajitaColors.focus),
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => _pickRound2(opt.offer),
              child: Text(
                UiStrings.mempoolOfferChoice(opt.offer),
                style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        const Spacer(),
      ],
    );
  }

  Widget _buildRound3() {
    return Column(
      key: const ValueKey('mempool-round-3'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF28241E),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _game.bumped ? CajitaColors.ok : CajitaColors.secondary),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                UiStrings.mempoolYourSlip(widget.spec.round3StartOffer),
                style: TextStyle(
                  color: _game.bumped ? CajitaColors.secondary : CajitaColors.text,
                  fontSize: 14,
                  decoration: _game.bumped ? TextDecoration.lineThrough : null,
                ),
              ),
              if (_game.bumped) ...[
                const SizedBox(height: 8),
                Text(
                  UiStrings.mempoolYourSlip(widget.spec.round3BumpTo),
                  key: const ValueKey('mempool-bumped-slip'),
                  style: const TextStyle(color: CajitaColors.ok, fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!_game.bumped)
          FilledButton(
            key: const ValueKey('mempool-bump-btn'),
            style: FilledButton.styleFrom(
              backgroundColor: CajitaColors.focus,
              foregroundColor: CajitaColors.focusInk,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _bump,
            child: const Text(UiStrings.mempoolBumpOffer, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          )
        else
          FilledButton(
            key: const ValueKey('mempool-r3-next'),
            style: FilledButton.styleFrom(
              backgroundColor: CajitaColors.focus,
              foregroundColor: CajitaColors.focusInk,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _goClosing,
            child: const Text(UiStrings.njContinue, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        const Spacer(),
      ],
    );
  }

  Widget _buildClosing() {
    return Column(
      key: const ValueKey('mempool-closing'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        FilledButton(
          key: const ValueKey('mempool-finish'),
          style: FilledButton.styleFrom(
            backgroundColor: CajitaColors.focus,
            foregroundColor: CajitaColors.focusInk,
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: () => widget.onComplete(const {}),
          child: const Text(UiStrings.finish, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

Color _rateColor(double perLine) {
  if (perLine >= 4.0) return CajitaColors.ok;
  if (perLine >= 2.5) return CajitaColors.focus;
  return CajitaColors.secondary;
}

class _SlipTile extends StatelessWidget {
  const _SlipTile({required this.slip, required this.selected, required this.fits, required this.onTap});

  final MempoolSlip slip;
  final bool selected;
  final bool fits;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final perLineText = slip.perLine == slip.perLine.roundToDouble()
        ? '${slip.perLine.round()}'
        : slip.perLine.toStringAsFixed(1).replaceAll('.', ',');
    return Card(
      color: selected ? const Color(0xFF3A311E) : const Color(0xFF25221C),
      margin: const EdgeInsets.only(bottom: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: selected ? CajitaColors.focus : const Color(0xFF3E3A32), width: selected ? 1.8 : 1),
      ),
      child: InkWell(
        key: ValueKey('slip-${slip.id}'),
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(
                selected ? Icons.check_circle : Icons.receipt_long_outlined,
                color: selected ? CajitaColors.focus : (fits ? CajitaColors.secondary : CajitaColors.disabled),
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${slip.who} · ${UiStrings.sats(slip.amount)}',
                      style: TextStyle(
                        color: fits ? CajitaColors.text : CajitaColors.disabled,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      UiStrings.mempoolSlipMeta(slip.lines, slip.offer, perLineText),
                      style: const TextStyle(color: CajitaColors.secondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    key: ValueKey('slip-rate-${slip.id}'),
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: _rateColor(slip.perLine).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _rateColor(slip.perLine)),
                    ),
                    child: Text(
                      UiStrings.mempoolRateBadge(perLineText),
                      style: TextStyle(
                        color: _rateColor(slip.perLine),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (selected)
                    const Padding(
                      padding: EdgeInsets.only(top: 3),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            UiStrings.mempoolTapToRemove,
                            style: TextStyle(color: CajitaColors.secondary, fontSize: 10.5),
                          ),
                          SizedBox(width: 2),
                          Icon(Icons.close, size: 13, color: CajitaColors.secondary),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

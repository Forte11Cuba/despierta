// Minijuego 1 del capítulo 9 (`type: luggage`): "La maleta" (specs/09-the-lighthouse.md §5).
//
// El jugador ordena cada objeto en su sitio (Se cambia, Se pasa, A la fortaleza, Conmigo, Se queda).
// Sin derrota ni cronómetro: cada opción equivocada muestra su pensamiento y se vuelve a elegir.
// Al terminar, muestra `done_think` y crea la lista "Antes de irme" en Mis notas.

import 'package:flutter/material.dart';

import '../../bitcoin_apps/cajita/cajita_colors.dart';
import '../../engine/model.dart' show GText;
import '../../phone/ui_strings.dart';
import '../fortress/fortress_widgets.dart';
import 'lighthouse_specs.dart';

class LuggageView extends StatefulWidget {
  const LuggageView({
    super.key,
    required this.spec,
    required this.text,
    required this.onComplete,
  });

  final LuggageSpec spec;
  final String Function(GText) text;
  final VoidCallback onComplete;

  @override
  State<LuggageView> createState() => _LuggageViewState();
}

class _LuggageViewState extends State<LuggageView> {
  late final LuggageGame _game = LuggageGame(widget.spec);
  String? _thought;

  void _pick(int optIdx) {
    final correction = _game.choose(optIdx);
    setState(() {
      if (correction != null) {
        _thought = widget.text(correction);
      } else if (_game.done && widget.spec.doneThink != null) {
        _thought = widget.text(widget.spec.doneThink!);
      } else {
        _thought = null;
      }
    });
  }

  IconData _iconFor(String id) => switch (id) {
    'tuzona' => Icons.account_balance_outlined,
    'billete' => Icons.payments_outlined,
    'cartera' => Icons.account_balance_wallet_outlined,
    'maranon' => Icons.toll_outlined,
    'naranjita' => Icons.bolt,
    'cajita' => Icons.memory_outlined,
    'chapa' => Icons.grid_on_outlined,
    'hoja' => Icons.description_outlined,
    'papel' => Icons.note_outlined,
    _ => Icons.luggage_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final cur = _game.current;
    return Material(
      key: ValueKey('luggage-${widget.spec.id}'),
      color: const Color(0xFF16181A),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Resumen de montones colocados.
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final p in widget.spec.piles)
                    _PileChip(
                      label: p.label,
                      count: _game.placed.values.where((v) => v == p.id).length,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (_thought != null) ...[
                FortressSpeechBanner(text: _thought!, thought: true),
                const SizedBox(height: 10),
              ],
              Expanded(
                child: _game.done || cur == null
                    ? _buildDone()
                    : ListView(
                        children: [
                          Container(
                            key: ValueKey('luggage-item-${cur.id}'),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF22252A),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: CajitaColors.contacts.withValues(alpha: 0.6)),
                            ),
                            child: Row(
                              children: [
                                Icon(_iconFor(cur.icon), color: CajitaColors.focus, size: 30),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${_game.index + 1} / ${widget.spec.items.length}',
                                        style: const TextStyle(color: CajitaColors.secondary, fontSize: 12),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        cur.label,
                                        style: const TextStyle(
                                          color: CajitaColors.text,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          for (var i = 0; i < cur.options.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: OutlinedButton(
                                key: ValueKey('luggage-opt-$i'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: CajitaColors.text,
                                  backgroundColor: const Color(0xFF1D2024),
                                  side: const BorderSide(color: Color(0xFF454B52)),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                onPressed: () => _pick(i),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    widget.text(cur.options[i].text),
                                    style: const TextStyle(fontSize: 15, height: 1.3),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDone() {
    return Column(
      key: const ValueKey('luggage-done'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.spec.checklistTitle != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF22252A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: CajitaColors.contacts.withValues(alpha: 0.6)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.spec.checklistTitle!,
                  style: const TextStyle(color: CajitaColors.focus, fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                for (final item in widget.spec.checklistItems)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        const Icon(Icons.check_box_outline_blank, color: CajitaColors.secondary, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(item.text, style: const TextStyle(color: CajitaColors.text, fontSize: 13.5)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        const Spacer(),
        FilledButton(
          key: const ValueKey('luggage-finish'),
          style: FilledButton.styleFrom(
            backgroundColor: CajitaColors.focus,
            foregroundColor: CajitaColors.focusInk,
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: widget.onComplete,
          child: const Text(UiStrings.njContinue, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

class _PileChip extends StatelessWidget {
  const _PileChip({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: count > 0 ? const Color(0xFF2D271B) : const Color(0xFF1F2226),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: count > 0 ? CajitaColors.focus : const Color(0xFF3A3E44)),
      ),
      child: Text(
        count > 0 ? '$label · $count' : label,
        style: TextStyle(
          color: count > 0 ? CajitaColors.focus : CajitaColors.secondary,
          fontSize: 11.5,
          fontWeight: count > 0 ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}

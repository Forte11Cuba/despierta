// Interfaz del trueque (specs/01-melting-money.md §5, script.md §12.3). Todo con toques: tarjeta →
// hoja con Preguntar / Ofrecer / Cerrar. Sin cronómetro y sin derrota. Los textos vienen del guion.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../engine/model.dart';
import '../../phone/comic_view.dart' show SceneImage;
import '../../phone/theme.dart';
import '../../phone/ui_strings.dart';
import 'barter_game.dart';

/// Iconos planos de los objetos, dibujados por el motor (no son encargos de imagen).
IconData barterIcon(String item) => switch (item) {
  'lampara' => Icons.light,
  'huevos' => Icons.egg_outlined,
  'cafe' => Icons.coffee,
  'jabon' => Icons.soap_outlined,
  'pollo' => Icons.set_meal_outlined,
  _ => Icons.shopping_bag_outlined,
};

/// Tiempo sin un cambio nuevo hasta la siguiente pista (spec §5.4).
const barterHintDelay = Duration(seconds: 15);

class BarterView extends StatefulWidget {
  const BarterView({
    super.key,
    required this.spec,
    required this.text,
    required this.onComplete,
    this.background,
    this.folder = '',
  });

  final BarterSpec spec;

  /// Resuelve un texto del guion (género y `{nombre}`).
  final String Function(GText) text;
  final VoidCallback onComplete;

  /// `image` de la escena: fondo oscurecido.
  final String? background;
  final String folder;

  @override
  State<BarterView> createState() => _BarterViewState();
}

class _BarterViewState extends State<BarterView> {
  late final BarterGame game = BarterGame(widget.spec);

  /// Globo con lo que dijo el último vecino (o el intro).
  String? _speech;
  String? _speaker;

  /// Pista a la vista e índice de la siguiente.
  String? _hint;
  int _nextHint = 0;
  Timer? _hintTimer;

  @override
  void initState() {
    super.initState();
    final intro = widget.spec.intro;
    if (intro != null) _speech = widget.text(intro);
    _armHint();
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  String t(GText g) => widget.text(g);
  String label(String key) => widget.spec.labels[key] == null ? '' : t(widget.spec.labels[key]!);
  String itemLabel(String id) => widget.spec.items[id] == null ? id : t(widget.spec.items[id]!.label);

  void _armHint() {
    _hintTimer?.cancel();
    _hintTimer = Timer(barterHintDelay, _showHint);
  }

  /// Cada vez la siguiente; al llegar a la última, se repite esa (script.md §12.3).
  void _showHint() {
    final hints = widget.spec.hints;
    if (hints.isEmpty || !mounted || game.won) return;
    setState(() {
      _hint = t(hints[_nextHint]);
      if (_nextHint < hints.length - 1) _nextHint++;
    });
    _armHint();
  }

  void _say(BarterNeighbor n, GText? g) {
    if (g == null) return;
    setState(() {
      _speaker = t(n.name);
      _speech = t(g);
      _hint = null;
    });
  }

  void _afterTrade() {
    _armHint();
    setState(() {});
  }

  Future<void> _openSheet(BarterNeighbor n) async {
    if (game.won) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E2226),
      builder: (_) => _NeighborSheet(
        neighbor: n,
        game: game,
        text: t,
        label: label,
        itemLabel: itemLabel,
        onAsk: () {
          game.ask(n);
          _say(n, n.ask);
        },
        onResult: (r) {
          switch (r) {
            case OfferResult.accepted:
              _say(n, n.accept);
              _afterTrade();
            case OfferResult.tooFew:
              _say(n, n.tooFew ?? n.refuse);
            case OfferResult.refused:
              _say(n, n.refuse);
            case OfferResult.needsConfirm || OfferResult.done:
              break;
          }
        },
        onTooMany: () => _say(n, n.tooMany),
        onDeclined: () => _say(n, n.offer?.declined),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    final won = game.won;
    final dead = game.deadEnd;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: won ? widget.onComplete : null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.background != null)
            ColorFiltered(
              colorFilter: const ColorFilter.mode(Color(0xB3000000), BlendMode.darken),
              child: SceneImage(widget.background!, folder: widget.folder),
            )
          else
            const ColoredBox(color: DColors.ink),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 6, 0),
                child: Row(
                  children: [
                    Text(
                      '${label('counter')}: ${game.trades}',
                      key: const ValueKey('barter-counter'),
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    IconButton(
                      key: const ValueKey('barter-hint'),
                      tooltip: UiStrings.hintButton,
                      onPressed: _showHint,
                      icon: const Icon(Icons.help_outline, color: Colors.white),
                    ),
                  ],
                ),
              ),
              if (_speech != null) _Balloon(speaker: _speaker, text: _speech!, key: const ValueKey('barter-speech')),
              if (_hint != null) _Balloon(text: _hint!, hint: true, key: const ValueKey('barter-hint-text')),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  padding: const EdgeInsets.all(12),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.05,
                  children: [
                    for (final n in spec.neighbors)
                      _NeighborCard(
                        neighbor: n,
                        name: t(n.name),
                        hasLabel: itemLabel(n.has.item),
                        wants: game.asked.contains(n.id) ? itemLabel(n.wants.item) : '?',
                        wantsLabel: label('wants'),
                        done: game.traded.contains(n.id),
                        onTap: () => _openSheet(n),
                      ),
                  ],
                ),
              ),
              _Bag(title: label('bag'), bag: game.bag, itemLabel: itemLabel),
            ],
          ),
          if (dead)
            Positioned.fill(
              child: ColoredBox(
                color: const Color(0xCC000000),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          t(spec.deadEndText),
                          key: const ValueKey('barter-dead-end'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontSize: 18, height: 1.35),
                        ),
                        const SizedBox(height: 22),
                        FilledButton(
                          key: const ValueKey('barter-restart'),
                          onPressed: () => setState(() {
                            game.reset();
                            _speech = null;
                            _speaker = null;
                            _armHint();
                          }),
                          child: Text(t(spec.deadEndButton)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Balloon extends StatelessWidget {
  const _Balloon({super.key, this.speaker, required this.text, this.hint = false});

  final String? speaker;
  final String text;
  final bool hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: hint ? const Color(0xFFFFF4E0) : const Color(0xF2FAFAFA),
        borderRadius: BorderRadius.circular(14),
        border: hint ? Border.all(color: DColors.orange, width: 1.5) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (speaker != null)
            Text(
              speaker!,
              style: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 15, fontWeight: FontWeight.w700),
            ),
          Text(text, style: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 15, height: 1.3)),
        ],
      ),
    );
  }
}

class _NeighborCard extends StatelessWidget {
  const _NeighborCard({
    required this.neighbor,
    required this.name,
    required this.hasLabel,
    required this.wants,
    required this.wantsLabel,
    required this.done,
    required this.onTap,
  });

  final BarterNeighbor neighbor;
  final String name;
  final String hasLabel;
  final String wants;
  final String wantsLabel;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = done ? const Color(0xFF8A9096) : const Color(0xFF1A1A1A);
    return Material(
      color: done ? const Color(0xCC3A4046) : const Color(0xF2FAFAFA),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: ValueKey('barter-neighbor-${neighbor.id}'),
        borderRadius: BorderRadius.circular(14),
        onTap: done ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                name,
                style: TextStyle(color: fg, fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(barterIcon(neighbor.has.item), size: 28, color: fg),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      neighbor.has.qty > 1 ? '${neighbor.has.qty} $hasLabel' : hasLabel,
                      style: TextStyle(color: fg, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (done)
                Icon(Icons.check_circle, color: fg, size: 20)
              else
                Text(
                  '$wantsLabel: $wants',
                  key: ValueKey('barter-wants-${neighbor.id}'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: fg, fontSize: 13, fontStyle: FontStyle.italic),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bag extends StatelessWidget {
  const _Bag({required this.title, required this.bag, required this.itemLabel});

  final String title;
  final Map<String, int> bag;
  final String Function(String) itemLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('barter-bag'),
      color: const Color(0xE61E2226),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF9AA3AB), fontSize: 13)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              for (final e in bag.entries)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Row(
                    key: ValueKey('bag-${e.key}-${e.value}'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(barterIcon(e.key), color: Colors.white, size: 22),
                      const SizedBox(width: 4),
                      Text(
                        e.value > 1 ? '${e.value} ${itemLabel(e.key)}' : itemLabel(e.key),
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Hoja de un vecino: Preguntar / Ofrecer / Cerrar, la jaba para elegir, el selector −/+ y la
/// confirmación de los tratos con `offer`.
class _NeighborSheet extends StatefulWidget {
  const _NeighborSheet({
    required this.neighbor,
    required this.game,
    required this.text,
    required this.label,
    required this.itemLabel,
    required this.onAsk,
    required this.onResult,
    required this.onTooMany,
    required this.onDeclined,
  });

  final BarterNeighbor neighbor;
  final BarterGame game;
  final String Function(GText) text;
  final String Function(String) label;
  final String Function(String) itemLabel;
  final VoidCallback onAsk;
  final void Function(OfferResult) onResult;
  final VoidCallback onTooMany;
  final VoidCallback onDeclined;

  @override
  State<_NeighborSheet> createState() => _NeighborSheetState();
}

enum _Mode { menu, pick, qty, confirm }

class _NeighborSheetState extends State<_NeighborSheet> {
  _Mode _mode = _Mode.menu;
  String? _item;
  int _qty = 1;

  void _close() => Navigator.of(context).pop();

  void _offer(String item, int qty, {bool confirmed = false}) {
    final n = widget.neighbor;
    final r = widget.game.offer(n, item, qty, confirmed: confirmed);
    if (r == OfferResult.needsConfirm) {
      setState(() {
        _item = item;
        _qty = qty;
        _mode = _Mode.confirm;
      });
      return;
    }
    _close();
    if (r == OfferResult.accepted && qty > n.wants.qty) {
      widget.onTooMany();
      return;
    }
    widget.onResult(r);
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.neighbor;
    const style = TextStyle(color: Colors.white, fontSize: 16);
    final buttons = <Widget>[];
    switch (_mode) {
      case _Mode.menu:
        buttons.addAll([
          FilledButton(
            key: const ValueKey('barter-ask'),
            onPressed: () {
              _close();
              widget.onAsk();
            },
            child: Text(widget.label('ask')),
          ),
          FilledButton(
            key: const ValueKey('barter-offer'),
            onPressed: () => setState(() => _mode = _Mode.pick),
            child: Text(widget.label('offer')),
          ),
        ]);
      case _Mode.pick:
        for (final e in widget.game.bag.entries) {
          buttons.add(
            OutlinedButton.icon(
              key: ValueKey('barter-give-${e.key}'),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () {
                final divisible = widget.game.spec.items[e.key]?.divisible ?? false;
                if (divisible && e.value > 1) {
                  setState(() {
                    _item = e.key;
                    _qty = 1;
                    _mode = _Mode.qty;
                  });
                } else {
                  _offer(e.key, divisible ? e.value : 1);
                }
              },
              icon: Icon(barterIcon(e.key)),
              label: Text(e.value > 1 ? '${e.value} ${widget.itemLabel(e.key)}' : widget.itemLabel(e.key)),
            ),
          );
        }
      case _Mode.qty:
        final max = widget.game.bag[_item] ?? 1;
        buttons.addAll([
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                key: const ValueKey('barter-minus'),
                onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                icon: const Icon(Icons.remove_circle_outline, color: Colors.white, size: 32),
              ),
              SizedBox(
                width: 140,
                child: Text(
                  '$_qty ${widget.itemLabel(_item!)}',
                  key: const ValueKey('barter-qty'),
                  textAlign: TextAlign.center,
                  style: style.copyWith(fontSize: 20),
                ),
              ),
              IconButton(
                key: const ValueKey('barter-plus'),
                onPressed: _qty < max ? () => setState(() => _qty++) : null,
                icon: const Icon(Icons.add_circle_outline, color: Colors.white, size: 32),
              ),
            ],
          ),
          FilledButton(
            key: const ValueKey('barter-offer-qty'),
            onPressed: () => _offer(_item!, _qty),
            child: Text(widget.label('offer')),
          ),
        ]);
      case _Mode.confirm:
        final o = n.offer!;
        buttons.addAll([
          Text('${widget.text(n.name)}: ${widget.text(o.text)}', style: style),
          const SizedBox(height: 8),
          // Pensamiento del jugador antes de decidir (spec §5.2).
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
            child: Text(
              widget.text(o.thought),
              key: const ValueKey('barter-offer-thought'),
              style: const TextStyle(color: Color(0xFF1A1A1A), fontStyle: FontStyle.italic, fontSize: 15),
            ),
          ),
          FilledButton(
            key: const ValueKey('barter-offer-accept'),
            onPressed: () => _offer(_item!, _qty, confirmed: true),
            child: Text(widget.text(o.accept)),
          ),
          OutlinedButton(
            key: const ValueKey('barter-offer-decline'),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
            onPressed: () {
              _close();
              widget.onDeclined();
            },
            child: Text(widget.text(o.decline)),
          ),
        ]);
    }
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.text(n.name), style: style.copyWith(fontSize: 19, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            for (final b in buttons) Padding(padding: const EdgeInsets.only(bottom: 8), child: b),
            TextButton(
              key: const ValueKey('barter-close'),
              onPressed: _close,
              child: Text(widget.label('close'), style: const TextStyle(color: Color(0xFF9AA3AB))),
            ),
          ],
        ),
      ),
    );
  }
}

// Pantallas nuevas de Naranjita 1.1 (specs/02-everyones-ledger.md §7, script.md §2.5): Novedades
// tras actualizar, Detalles del movimiento y Ver el bloque. Textos del motor (ui_strings.dart).
// Sin equivalente en dólares ni en CUP.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../phone/app_icons.dart';
import '../../phone/guide_ring.dart';
import '../../phone/theme.dart';
import '../../phone/ui_strings.dart';
import 'naranjita_app.dart' show NjBar, NjColors;
import 'naranjita_chain.dart';
import 'naranjita_state.dart';

/// "Novedades de la versión 1.1", con el texto de `whats_new` y **Seguir**.
class WhatsNewScreen extends StatelessWidget {
  const WhatsNewScreen({super.key, required this.version, required this.text, required this.onContinue});

  final String version;
  final String text;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          const Spacer(),
          const AppIcon('naranjita', size: 80),
          const SizedBox(height: 18),
          Text(
            UiStrings.njWhatsNewTitle(version),
            key: const ValueKey('naranjita-whats-new'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: NjColors.text, fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: NjColors.text, fontSize: 16, height: 1.4),
          ),
          const Spacer(),
          GuideRing(
            color: NjColors.bandText,
            active: true,
            shape: BoxShape.rectangle,
            radius: 28,
            child: FilledButton(
              key: const ValueKey('naranjita-continue'),
              style: FilledButton.styleFrom(
                backgroundColor: DColors.orange,
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: onContinue,
              child: const Text(UiStrings.njContinue, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fecha de un movimiento: "Ayer, 1:55" (o "Hoy, …"); sin día conocido, solo la hora.
String movementDate(NaranjitaMovement m, int? today) {
  final day = switch ((m.day, today)) {
    (final d?, final t?) when d == t - 1 => UiStrings.njYesterday,
    (final d?, final t?) when d == t => UiStrings.njToday,
    _ => null,
  };
  return [?day, ?m.clock].join(', ');
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value, {this.valueKey, this.trailing, this.mono = false});

  final String label;
  final String value;
  final Key? valueKey;
  final Widget? trailing;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: NjColors.muted, fontSize: 12.5)),
                const SizedBox(height: 2),
                Text(
                  value,
                  key: valueKey,
                  style: TextStyle(
                    color: NjColors.text,
                    fontSize: mono ? 13.5 : 16,
                    fontFamily: mono ? 'monospace' : null,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Detalles del movimiento: recibido, estado, fecha, bloque, confirmaciones, id de la transacción
/// (64 hexadecimales en grupos de 4, con Copiar) y la dirección. Botón **Ver el bloque**.
class TxDetailsScreen extends StatelessWidget {
  const TxDetailsScreen({
    super.key,
    required this.wallet,
    required this.movement,
    required this.onBack,
    required this.onViewBlock,
    this.today,
    this.guide = false,
  });

  final NaranjitaState wallet;
  final NaranjitaMovement movement;
  final VoidCallback onBack;
  final VoidCallback onViewBlock;
  final int? today;
  final bool guide;

  @override
  Widget build(BuildContext context) {
    final m = movement;
    final txid = wallet.txid(m);
    final date = movementDate(m, today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: UiStrings.njDetails, onBack: onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            children: [
              Text(
                '${UiStrings.njReceived} · ${UiStrings.sats(m.sats)}',
                style: const TextStyle(color: NjColors.text, fontSize: 20, fontWeight: FontWeight.w700),
              ),
              _Field(UiStrings.njStatus, UiStrings.njConfirmed),
              if (date.isNotEmpty) _Field(UiStrings.njDate, date),
              _Field(UiStrings.njBlock, UiStrings.groupThousands(m.height ?? 0), valueKey: const ValueKey('nj-block')),
              _Field(
                UiStrings.njConfirmations,
                UiStrings.groupThousands(wallet.confirmations(m)),
                valueKey: ValueKey('nj-confirmations-${wallet.confirmations(m)}'),
              ),
              _Field(
                UiStrings.njTxid,
                groupsOf4(txid),
                mono: true,
                valueKey: const ValueKey('nj-txid'),
                trailing: IconButton(
                  key: const ValueKey('nj-txid-copy'),
                  tooltip: UiStrings.njCopy,
                  icon: const Icon(Icons.copy, color: NjColors.muted, size: 20),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: txid));
                    ScaffoldMessenger.maybeOf(context)
                      ?..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(duration: Duration(milliseconds: 1200), content: Text(UiStrings.copied)),
                      );
                  },
                ),
              ),
              if (wallet.address != null) _Field(UiStrings.njAddress, groupsOf4(wallet.address!), mono: true),
              const SizedBox(height: 14),
              GuideRing(
                color: NjColors.bandText,
                active: guide,
                shape: BoxShape.rectangle,
                radius: 28,
                child: FilledButton.icon(
                  key: const ValueKey('nj-view-block'),
                  style: FilledButton.styleFrom(
                    backgroundColor: DColors.orange,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(50),
                  ),
                  onPressed: onViewBlock,
                  icon: const Icon(Icons.view_agenda_outlined),
                  label: const Text(UiStrings.njViewBlock, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Ver el bloque, a la manera de un explorador de bloques (sin copiar ninguno): los bloques son
/// cubos en fila horizontal, el más nuevo a la izquierda, cada uno con su número, cuántas
/// transacciones lleva y hace cuánto salió; el del movimiento, en naranja, y la fila se desplaza
/// sola hasta él. Al tocarlo, debajo, sus transacciones "de → a" con la del jugador resaltada.
/// Cuando llega un bloque (`block: 1`), aparece a la izquierda y el contador cambia; la fila no salta.
class BlockScreen extends StatefulWidget {
  const BlockScreen({
    super.key,
    required this.wallet,
    required this.movement,
    required this.onBack,
    this.onFindTx,
    this.guide = false,
  });

  final NaranjitaState wallet;
  final NaranjitaMovement movement;
  final VoidCallback onBack;
  final VoidCallback? onFindTx;
  final bool guide;

  @override
  State<BlockScreen> createState() => _BlockScreenState();
}

class _BlockScreenState extends State<BlockScreen> {
  static const _extent = 116.0;

  /// Bloques anteriores al del jugador (a la derecha): se puede desplazar hasta ellos, cada uno con
  /// su número y "hace N…". La lista los construye a medida que se ven.
  static const _older = 144;

  final _scroll = ScrollController();
  final _mine = GlobalKey();
  bool _open = false;
  late int _tip = widget.wallet.tip ?? 0;

  int get _height => widget.movement.height ?? 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToMine());
  }

  @override
  void didUpdateWidget(BlockScreen old) {
    super.didUpdateWidget(old);
    final tip = widget.wallet.tip ?? 0;
    if (tip != _tip) {
      // Llegan bloques por la izquierda: se compensa para que la fila no salte.
      final grown = tip - _tip;
      _tip = tip;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(_scroll.offset + grown * _extent);
      });
    }
  }

  void _scrollToMine() {
    if (!mounted || !_scroll.hasClients) return;
    final index = _tip - _height;
    final target = (index * _extent - _scroll.position.viewportDimension / 2 + _extent / 2).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(target, duration: const Duration(milliseconds: 900), curve: Curves.easeInOut);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.wallet;
    final above = w.confirmations(widget.movement) - 1;
    final count = _tip - _height + 1 + (_older < _height ? _older : _height);
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final address = w.address;
    final index = w.movements.indexOf(widget.movement);
    final txs = blockTransactions(
      _height,
      mine: BlockTx(
        widget.movement.sats,
        payerShortAddress(w.mnemonic ?? '', index),
        address == null ? 'bcrt1q…' : shortAddress(address),
        mine: true,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NjBar(title: UiStrings.njViewBlock, onBack: widget.onBack),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: AnimatedSwitcher(
            duration: still ? Duration.zero : const Duration(milliseconds: 400),
            transitionBuilder: (child, a) => SlideTransition(
              position: Tween(begin: const Offset(-0.3, 0), end: Offset.zero).animate(a),
              child: FadeTransition(opacity: a, child: child),
            ),
            child: Text(
              UiStrings.njBlocksAbove(above),
              key: ValueKey('nj-above-$above'),
              style: const TextStyle(color: NjColors.text, fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        SizedBox(
          height: 132,
          child: ListView.builder(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            itemExtent: _extent,
            itemCount: count,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemBuilder: (context, i) {
              final h = _tip - i;
              final mine = h == _height;
              final cube = _Cube(
                key: ValueKey('nj-chain-$h'),
                height: h,
                txs: blockTxCount(h, withMine: mine),
                minutes: (_tip - h) * 10,
                mine: mine,
                newest: i == 0,
                still: still,
              );
              if (!mine) return cube;
              return GuideRing(
                color: NjColors.bandText,
                active: widget.guide && !_open,
                shape: BoxShape.rectangle,
                radius: 10,
                padding: EdgeInsets.zero,
                child: InkWell(
                  key: const ValueKey('nj-my-block'),
                  onTap: () {
                    setState(() => _open = true);
                    // Que la transacción del jugador quede a la vista en la lista.
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      final ctx = _mine.currentContext;
                      if (ctx != null) Scrollable.ensureVisible(ctx, alignment: 0.5);
                    });
                  },
                  child: cube,
                ),
              );
            },
          ),
        ),
        if (_open)
          Expanded(
            child: Container(
              key: const ValueKey('nj-block-txs'),
              margin: const EdgeInsets.only(top: 8),
              color: NjColors.card,
              // Pocas filas: todas construidas, y la vista baja sola hasta la del jugador.
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                      child: Text(
                        '${UiStrings.njBlockTitle(_height)} · ${UiStrings.njTxCount(txs.length)}',
                        style: const TextStyle(color: NjColors.muted, fontSize: 13),
                      ),
                    ),
                    for (final tx in txs)
                      tx.mine
                          ? GuideRing(
                              color: NjColors.bandText,
                              active: widget.guide,
                              shape: BoxShape.rectangle,
                              radius: 8,
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              child: KeyedSubtree(
                                key: _mine,
                                child: _TxRow(tx, key: const ValueKey('nj-my-tx'), onTap: widget.onFindTx),
                              ),
                            )
                          : _TxRow(tx),
                  ],
                ),
              ),
            ),
          )
        else
          const Spacer(),
      ],
    );
  }
}

/// Un bloque como un cubo: cara de arriba y de lado en un tono más oscuro, y en el frente su
/// número, sus transacciones y hace cuánto salió.
class _Cube extends StatelessWidget {
  const _Cube({
    super.key,
    required this.height,
    required this.txs,
    required this.minutes,
    required this.mine,
    required this.newest,
    required this.still,
  });

  final int height;
  final int txs;
  final int minutes;
  final bool mine;
  final bool newest;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final face = mine ? const Color(0xFF5A3A12) : NjColors.card;
    final edge = mine ? DColors.orange : const Color(0xFF4A3D30);
    Widget cube = Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 8, 6),
      child: CustomPaint(
        painter: _CubePainter(face: face, edge: edge),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 14, 14, 6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  UiStrings.njBlock,
                  style: TextStyle(color: mine ? NjColors.bandText : NjColors.muted, fontSize: 11),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    UiStrings.groupThousands(height),
                    style: TextStyle(
                      color: mine ? DColors.orange : NjColors.text,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(UiStrings.njTxCount(txs), style: const TextStyle(color: NjColors.muted, fontSize: 11)),
                Text(UiStrings.njAgo(minutes), style: const TextStyle(color: NjColors.muted, fontSize: 11)),
              ],
            ),
          ),
        ),
      ),
    );
    if (newest && !still) {
      // El bloque más nuevo entra con una animación breve.
      cube = TweenAnimationBuilder<double>(
        key: ValueKey('new-$height'),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 500),
        builder: (_, v, child) => Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(-20 * (1 - v), 0), child: child),
        ),
        child: cube,
      );
    }
    return cube;
  }
}

class _CubePainter extends CustomPainter {
  const _CubePainter({required this.face, required this.edge});

  final Color face;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    const d = 8.0; // Profundidad
    final front = Rect.fromLTWH(0, d, size.width - d, size.height - d);
    final dark = Paint()..color = Color.lerp(face, Colors.black, 0.35)!;
    // Cara de arriba y de lado.
    canvas.drawPath(
      Path()
        ..moveTo(front.left, front.top)
        ..lineTo(front.left + d, 0)
        ..lineTo(size.width, 0)
        ..lineTo(front.right, front.top)
        ..close(),
      Paint()..color = Color.lerp(face, Colors.white, 0.12)!,
    );
    canvas.drawPath(
      Path()
        ..moveTo(front.right, front.top)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, size.height - d)
        ..lineTo(front.right, front.bottom)
        ..close(),
      dark,
    );
    canvas.drawRect(front, Paint()..color = face);
    canvas.drawRect(
      front,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = edge,
    );
  }

  @override
  bool shouldRepaint(_CubePainter old) => old.face != face || old.edge != edge;
}

class _TxRow extends StatelessWidget {
  const _TxRow(this.tx, {super.key, this.onTap});

  final BlockTx tx;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final addr = TextStyle(color: tx.mine ? NjColors.text : NjColors.muted, fontFamily: 'monospace', fontSize: 12);
    return Material(
      color: tx.mine ? DColors.orange.withValues(alpha: 0.25) : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(tx.from, style: addr),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(Icons.arrow_forward, size: 14, color: NjColors.muted),
                    ),
                    Text(tx.to, style: addr),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                UiStrings.sats(tx.sats),
                style: TextStyle(
                  color: tx.mine ? DColors.orange : NjColors.text,
                  fontWeight: tx.mine ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

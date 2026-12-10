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

/// Ver el bloque, como un explorador de bloques mínimo (sin copiar ninguno): arriba, cuántos
/// bloques tiene encima el del movimiento; debajo, la tira de bloques confirmados como cubos, el más
/// nuevo a la izquierda, cada uno con su altura, sus transacciones y hace cuánto salió. El del
/// movimiento lleva una marca naranja debajo, y la tira se desplaza sola hasta él; se puede deslizar
/// hacia los anteriores y volver al más nuevo. Tocar un cubo abre su detalle debajo (altura, cuándo
/// salió, tamaño, premio, confirmaciones y sus transacciones), con ‹ › para pasar al siguiente o al
/// anterior. Cuando llega un bloque (`block: 1`), aparece a la izquierda; la tira no salta.
///
/// [mempool] (Naranjita 1.3, desactivado hasta que el guion lo pida): a la izquierda de la tira, los
/// bloques en espera en gris, y en el detalle, la comisión mediana.
class BlockScreen extends StatefulWidget {
  const BlockScreen({
    super.key,
    required this.wallet,
    required this.movement,
    required this.onBack,
    this.onFindTx,
    this.guide = false,
    this.mempool = false,
  });

  final NaranjitaState wallet;
  final NaranjitaMovement movement;
  final VoidCallback onBack;
  final VoidCallback? onFindTx;
  final bool guide;
  final bool mempool;

  @override
  State<BlockScreen> createState() => _BlockScreenState();
}

class _BlockScreenState extends State<BlockScreen> {
  static const _extent = 116.0;

  /// Bloques anteriores al del jugador (a la derecha): se puede desplazar hasta ellos. La lista los
  /// construye a medida que se ven.
  static const _older = 144;

  final _scroll = ScrollController();
  final _mine = GlobalKey();
  late int _tip = widget.wallet.tip ?? 0;

  /// Bloque abierto en el detalle. Null: ninguno.
  int? _selected;

  int get _height => widget.movement.height ?? 0;

  /// Bloques en espera, delante de la tira (1.3).
  List<PendingBlock> get _pending => widget.mempool ? pendingBlocks(_tip) : const [];

  /// El bloque más antiguo de la tira.
  int get _lowest => _height - (_older < _height ? _older : _height);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollTo(_height));
  }

  @override
  void didUpdateWidget(BlockScreen old) {
    super.didUpdateWidget(old);
    final tip = widget.wallet.tip ?? 0;
    if (tip > _tip) {
      // Llegan bloques por la izquierda: se compensa para que la fila no salte.
      final grown = tip - _tip;
      _tip = tip;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(_scroll.offset + grown * _extent);
      });
    }
  }

  /// Desplaza la tira hasta dejar el bloque [h] en el centro.
  void _scrollTo(int h, {bool animate = true}) {
    if (!mounted || !_scroll.hasClients) return;
    final index = _pending.length + _tip - h;
    final target = (index * _extent - _scroll.position.viewportDimension / 2 + _extent / 2).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still || !animate) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(target, duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
    }
  }

  void _select(int h) {
    setState(() => _selected = h);
    _scrollTo(h);
    if (h == _height) {
      // Que la transacción del jugador quede a la vista en la lista.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _mine.currentContext;
        // Solo lo justo: si cabe, los datos del bloque siguen a la vista encima.
        if (ctx != null) {
          Scrollable.ensureVisible(ctx, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
        }
      });
    }
  }

  void _toNewest() {
    if (!_scroll.hasClients) return;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(0, duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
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
    final pending = _pending;
    final confirmed = _tip - _lowest + 1;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final selected = _selected;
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
          height: 140,
          child: ListView.builder(
            key: const ValueKey('nj-chain'),
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            itemExtent: _extent,
            itemCount: pending.length + confirmed,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemBuilder: (context, i) {
              if (i < pending.length) {
                // El más lejano a la izquierda; el que sale antes, junto al más nuevo.
                final p = pending[pending.length - 1 - i];
                return _Cube(
                  key: ValueKey('nj-pending-${pending.length - 1 - i}'),
                  // La comisión, solo la cifra ("~25"): con la unidad no cabe. La leyenda de debajo
                  // de la tira dice qué es y que sale antes quien paga más.
                  lines: [UiStrings.njWaiting, UiStrings.njPendingIn(p.minutes), UiStrings.njFeeShort(p.feeRate)],
                  waiting: true,
                  still: still,
                );
              }
              final h = _tip - (i - pending.length);
              final mine = h == _height;
              final cube = _Cube(
                key: ValueKey('nj-chain-$h'),
                height: h,
                lines: [UiStrings.njTxCount(blockTxCount(h)), UiStrings.njAgo(blockAge(_tip, h))],
                mine: mine,
                selected: h == selected,
                newest: h == _tip,
                still: still,
              );
              final tap = InkWell(
                key: mine ? const ValueKey('nj-my-block') : ValueKey('nj-open-$h'),
                onTap: () => _select(h),
                child: cube,
              );
              if (!mine) return tap;
              return GuideRing(
                color: NjColors.bandText,
                active: widget.guide && selected != h,
                shape: BoxShape.rectangle,
                radius: 10,
                padding: EdgeInsets.zero,
                child: tap,
              );
            },
          ),
        ),
        // Cerca de los bloques en espera, la leyenda de su cifra; lejos, el botón para volver.
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: ListenableBuilder(
            listenable: _scroll,
            builder: (context, _) {
              final away = _scroll.hasClients && _scroll.offset > _extent * (pending.length + 1.5);
              if (!away) {
                if (pending.isEmpty) return const SizedBox.shrink();
                return const Padding(
                  padding: EdgeInsets.fromLTRB(16, 2, 16, 2),
                  child: Text(
                    UiStrings.njPendingLegend,
                    key: ValueKey('nj-pending-legend'),
                    style: TextStyle(color: NjColors.muted, fontSize: 12.5, height: 1.25),
                  ),
                );
              }
              return Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  key: const ValueKey('nj-to-newest'),
                  onPressed: _toNewest,
                  style: TextButton.styleFrom(foregroundColor: NjColors.bandText),
                  icon: const Icon(Icons.first_page, size: 18),
                  label: const Text(UiStrings.njNewest),
                ),
              );
            },
          ),
        ),
        if (selected != null)
          Expanded(
            child: _BlockDetail(
              key: ValueKey('nj-block-detail-$selected'),
              height: selected,
              tip: _tip,
              lowest: _lowest,
              mine: selected == _height ? _myTx(w) : null,
              mineKey: _mine,
              guide: widget.guide,
              mempool: widget.mempool,
              onFindTx: widget.onFindTx,
              onGo: _select,
            ),
          )
        else
          const Spacer(),
      ],
    );
  }

  BlockTx _myTx(NaranjitaState w) {
    final address = w.address;
    return BlockTx(
      widget.movement.sats,
      payerShortAddress(w.mnemonic ?? '', w.movements.indexOf(widget.movement)),
      address == null ? 'bcrt1q…' : shortAddress(address),
      mine: true,
    );
  }
}

/// Detalle de un bloque, debajo de la tira: ‹ Bloque N ›, sus datos y sus transacciones (la del
/// jugador primero, resaltada; luego la de las monedas nuevas, unos pagos de ejemplo y "… y N más").
class _BlockDetail extends StatelessWidget {
  const _BlockDetail({
    super.key,
    required this.height,
    required this.tip,
    required this.lowest,
    required this.mine,
    required this.mineKey,
    required this.guide,
    required this.mempool,
    required this.onFindTx,
    required this.onGo,
  });

  final int height;
  final int tip;
  final int lowest;
  final BlockTx? mine;
  final GlobalKey mineKey;
  final bool guide;
  final bool mempool;
  final VoidCallback? onFindTx;
  final void Function(int height) onGo;

  @override
  Widget build(BuildContext context) {
    final count = blockTxCount(height);
    final sample = blockTransactions(height);
    final listed = sample.length + 1 + (mine == null ? 0 : 1);
    final my = mine;
    return Container(
      key: const ValueKey('nj-block-txs'),
      color: NjColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ‹ Bloque N ›, fijo arriba.
          Row(
            children: [
              IconButton(
                key: const ValueKey('nj-block-newer'),
                tooltip: UiStrings.njNewer,
                icon: const Icon(Icons.chevron_left),
                color: NjColors.text,
                disabledColor: NjColors.muted.withValues(alpha: 0.3),
                onPressed: height < tip ? () => onGo(height + 1) : null,
              ),
              Expanded(
                child: Text(
                  UiStrings.njBlockTitle(height),
                  key: const ValueKey('nj-block-title'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: NjColors.text, fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                key: const ValueKey('nj-block-older'),
                tooltip: UiStrings.njOlder,
                icon: const Icon(Icons.chevron_right),
                color: NjColors.text,
                disabledColor: NjColors.muted.withValues(alpha: 0.3),
                onPressed: height > lowest ? () => onGo(height - 1) : null,
              ),
            ],
          ),
          // Pocas filas: todas construidas, y la vista baja sola hasta la del jugador.
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Pair(UiStrings.njHeight, UiStrings.groupThousands(height)),
                        _Pair(UiStrings.njMined, UiStrings.njAgo(blockAge(tip, height))),
                        _Pair(UiStrings.njSize, UiStrings.njBlockSize(blockSizeTenths(height))),
                        _Pair(UiStrings.njReward, UiStrings.njRewardValue),
                        _Pair(
                          UiStrings.njConfirmations,
                          UiStrings.groupThousands(tip - height + 1),
                          valueKey: ValueKey('nj-block-confirmations-${tip - height + 1}'),
                        ),
                        if (mempool) _Pair(UiStrings.njMedianFee, UiStrings.njFeeRate(blockMedianFee(height))),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                    child: Text(
                      UiStrings.njTxCount(count),
                      key: ValueKey('nj-block-count-$count'),
                      style: const TextStyle(color: NjColors.muted, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (my != null)
                    GuideRing(
                      color: NjColors.bandText,
                      active: guide,
                      shape: BoxShape.rectangle,
                      radius: 8,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      child: KeyedSubtree(
                        key: mineKey,
                        child: _TxRow(
                          key: const ValueKey('nj-my-tx'),
                          title: UiStrings.njMyPayment(my.sats),
                          tx: my,
                          onTap: onFindTx,
                        ),
                      ),
                    ),
                  const _TxRow(key: ValueKey('nj-coinbase'), title: UiStrings.njCoinbase),
                  for (final tx in sample) _TxRow(tx: tx),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                    child: Text(
                      UiStrings.njAndMore(count - listed),
                      key: const ValueKey('nj-block-more'),
                      style: const TextStyle(color: NjColors.muted, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Un dato del detalle del bloque: etiqueta a la izquierda, valor a la derecha.
class _Pair extends StatelessWidget {
  const _Pair(this.label, this.value, {this.valueKey});

  final String label;
  final String value;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: NjColors.muted, fontSize: 13)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              key: valueKey,
              textAlign: TextAlign.end,
              style: const TextStyle(color: NjColors.text, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// Un bloque como un cubo: cara de arriba y de lado en un tono más oscuro, y en el frente su altura
/// y [lines] (transacciones y hace cuánto salió; en espera: cuándo y a qué comisión). El del
/// jugador, en naranja y con una marca naranja debajo; el abierto, con el borde claro.
class _Cube extends StatelessWidget {
  const _Cube({
    super.key,
    this.height,
    required this.lines,
    this.mine = false,
    this.selected = false,
    this.newest = false,
    this.waiting = false,
    required this.still,
  });

  /// Null en los bloques en espera.
  final int? height;
  final List<String> lines;
  final bool mine;
  final bool selected;
  final bool newest;
  final bool waiting;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final face = waiting ? const Color(0xFF2E2B28) : (mine ? const Color(0xFF5A3A12) : NjColors.card);
    final edge = selected
        ? NjColors.text
        : waiting
        ? const Color(0xFF55504A)
        : (mine ? DColors.orange : const Color(0xFF4A3D30));
    final h = height;
    Widget cube = Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 8, 0),
      child: Column(
        children: [
          Expanded(
            child: CustomPaint(
              painter: _CubePainter(face: face, edge: edge, wide: selected),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 14, 14, 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (h != null) ...[
                        Text(
                          UiStrings.njBlock,
                          style: TextStyle(color: mine ? NjColors.bandText : NjColors.muted, fontSize: 11),
                        ),
                        Text(
                          UiStrings.groupThousands(h),
                          style: TextStyle(
                            color: mine ? DColors.orange : NjColors.text,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      for (final (i, l) in lines.indexed)
                        Text(
                          l,
                          style: TextStyle(
                            color: waiting && i == 0 ? NjColors.text : NjColors.muted,
                            fontSize: waiting && i == 0 ? 13 : 11,
                            fontWeight: waiting && i == 0 ? FontWeight.w600 : FontWeight.w400,
                            height: waiting ? 1.5 : null,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // La marca del bloque con el pago del jugador.
          Container(
            key: mine ? const ValueKey('nj-my-mark') : null,
            margin: const EdgeInsets.only(top: 4, right: 8),
            height: 4,
            width: 48,
            decoration: BoxDecoration(
              color: mine ? DColors.orange : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 4),
        ],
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
  const _CubePainter({required this.face, required this.edge, this.wide = false});

  final Color face;
  final Color edge;
  final bool wide;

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
        ..strokeWidth = wide ? 2.5 : 1.5
        ..color = edge,
    );
  }

  @override
  bool shouldRepaint(_CubePainter old) => old.face != face || old.edge != edge || old.wide != wide;
}

/// Una fila de transacciones: [title] (tu pago, las monedas nuevas) y/o "de → a" con su importe.
class _TxRow extends StatelessWidget {
  const _TxRow({super.key, this.title, this.tx, this.onTap});

  final String? title;
  final BlockTx? tx;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = tx;
    final mine = t?.mine ?? false;
    final addr = TextStyle(color: mine ? NjColors.text : NjColors.muted, fontFamily: 'monospace', fontSize: 12);
    return Material(
      color: mine ? DColors.orange.withValues(alpha: 0.25) : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null)
                Text(
                  title!,
                  style: TextStyle(
                    color: mine ? DColors.orange : NjColors.text,
                    fontWeight: mine ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              if (t != null)
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(t.from, style: addr),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            child: Icon(Icons.arrow_forward, size: 14, color: NjColors.muted),
                          ),
                          Text(t.to, style: addr),
                        ],
                      ),
                    ),
                    if (!mine) ...[
                      const SizedBox(width: 8),
                      Text(UiStrings.sats(t.sats), style: const TextStyle(color: NjColors.text)),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

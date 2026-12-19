// Bloques web del capítulo 8 para Balsa (specs/08-the-fortress.md §9.6, §9.7 y §15.8b):
// `product`, `boards`, `limits`, `mempool`, `recent_blocks` y `your_tx`.
// Diseño propio y liviano (sin imágenes externas ni librerías pesadas), pensado para 360×640.

import 'dart:math' show max;

import 'package:flutter/material.dart';

import '../../engine/cajita_state.dart';
import '../../engine/model.dart';
import '../ui_strings.dart';

const _ink = Color(0xFF1F2A33);
const _muted = Color(0xFF6B7782);
const _cardBg = Color(0xFFF4F6F8);
const _border = Color(0xFFD5DDE3);
const _accent = Color(0xFF2F3B45);
const _orange = Color(0xFFE07A22);

/// Bloque `product`: aparato genérico dibujado, precio en USD y ≈ CUP, selector de Envío y Comprar.
class BalsaProductBlock extends StatefulWidget {
  const BalsaProductBlock({
    super.key,
    required this.product,
    required this.text,
    required this.cupRate,
  });

  final WebProduct product;
  final String Function(GText) text;
  final int cupRate;

  @override
  State<BalsaProductBlock> createState() => _BalsaProductBlockState();
}

class _BalsaProductBlockState extends State<BalsaProductBlock> {
  bool _shippingOpen = false;
  bool _cubaPicked = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final approxCup = ((p.priceUsd * widget.cupRate) / 100).round() * 100;
    return Container(
      key: const ValueKey('balsa-product'),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: SizedBox(
              width: 120,
              height: 84,
              child: CustomPaint(painter: _DevicePainter(p.device)),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            widget.text(p.name),
            textAlign: TextAlign.center,
            style: const TextStyle(color: _ink, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            widget.text(p.tagline),
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 14, height: 1.3),
          ),
          const SizedBox(height: 12),
          Text(
            UiStrings.webPriceUsd(p.priceUsd),
            textAlign: TextAlign.center,
            style: const TextStyle(color: _ink, fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            UiStrings.webApproxCup(approxCup),
            key: const ValueKey('balsa-product-cup'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 13),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const ValueKey('balsa-shipping'),
            onPressed: () => setState(() => _shippingOpen = !_shippingOpen),
            icon: const Icon(Icons.local_shipping_outlined, size: 18),
            label: const Text(UiStrings.webShipping),
          ),
          if (_shippingOpen) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(UiStrings.webShippingPick, style: TextStyle(color: _muted, fontSize: 13)),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ChoiceChip(
                      key: const ValueKey('balsa-shipping-cuba'),
                      label: const Text(UiStrings.webShippingCountryCuba),
                      selected: _cubaPicked,
                      onSelected: (_) => setState(() => _cubaPicked = true),
                    ),
                  ),
                  if (_cubaPicked && !p.shipsToCuba) ...[
                    const SizedBox(height: 8),
                    const Text(
                      UiStrings.webShippingNoCuba,
                      key: ValueKey('balsa-shipping-no-cuba'),
                      style: TextStyle(color: Color(0xFFA63A2B), fontSize: 13.5, fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          FilledButton(
            key: const ValueKey('balsa-product-buy'),
            style: FilledButton.styleFrom(backgroundColor: _accent, minimumSize: const Size.fromHeight(44)),
            onPressed: () {},
            child: const Text(UiStrings.webBuy),
          ),
        ],
      ),
    );
  }
}

/// Bloque `boards`: lista de placas compatibles en la web del programa libre.
class BalsaBoardsBlock extends StatelessWidget {
  const BalsaBoardsBlock({super.key, required this.boards, required this.text});

  final List<WebBoard> boards;
  final String Function(GText) text;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('balsa-boards'),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            UiStrings.webBoardsTitle,
            style: TextStyle(color: _ink, fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < boards.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  SizedBox(width: 56, height: 40, child: CustomPaint(painter: _BoardPainter(boards[i].device))),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(text(boards[i].label), style: const TextStyle(color: _ink, fontSize: 14)),
                        const SizedBox(height: 2),
                        Text(
                          UiStrings.webBoardPrice(boards[i].priceUsd),
                          style: const TextStyle(color: _muted, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bloque `limits`: aviso "Lo que no hace" en la web del programa libre.
class BalsaLimitsBlock extends StatelessWidget {
  const BalsaLimitsBlock({super.key, required this.body});

  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('balsa-limits'),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EE),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5C89E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: Color(0xFF8A5A1B)),
              SizedBox(width: 6),
              Text(
                UiStrings.webLimitsTitle,
                style: TextStyle(color: Color(0xFF6B4512), fontSize: 14.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(color: _ink, fontSize: 14, height: 1.35)),
        ],
      ),
    );
  }
}

/// Bloque `mempool`: estado de La Cola (cubos 3D estilo mempool.space + franjas por sat/vB).
class BalsaMempoolBlock extends StatelessWidget {
  const BalsaMempoolBlock({super.key, required this.mempoolState, this.chainTip});

  final String mempoolState;
  final int? chainTip;

  static const _bg = Color(0xFF1B222C);
  static const _line = Color(0xFF2D3744);
  static const _text = Color(0xFFE6EDF3);
  static const _sub = Color(0xFF9BA8B7);

  @override
  Widget build(BuildContext context) {
    final full = mempoolState == 'full';
    final floor = full ? 4 : 1;
    final tip = chainTip;
    final bands = full
        ? const [(8, 0.95, true), (5, 0.78, true), (4, 0.65, true), (2, 0.45, false), (1, 0.30, false)]
        : const [(4, 0.55, true), (2, 0.40, true), (1, 0.32, true)];
    return Container(
      key: const ValueKey('balsa-mempool'),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            UiStrings.webMempoolNextBlock(floor),
            key: const ValueKey('balsa-mempool-floor'),
            style: const TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            full ? UiStrings.webMempoolWaitingMany : UiStrings.webMempoolWaitingFew,
            style: const TextStyle(color: _sub, fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          // Tira visual de cubos 3D (pendientes en ámbar a la izquierda | Próximo bloque | minados en azul a la derecha).
          SingleChildScrollView(
            key: const ValueKey('balsa-mempool-cubes'),
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (full) _mempoolCube(title: '+3', fee: '1–2 sat/vB', sub: '~30 min', pending: true),
                if (full) const SizedBox(width: 8),
                if (full) _mempoolCube(title: '+2', fee: '2–4 sat/vB', sub: '~20 min', pending: true),
                if (full) const SizedBox(width: 8),
                _mempoolCube(
                  title: '+1',
                  fee: full ? '4–8 sat/vB' : '1–4 sat/vB',
                  sub: '~10 min',
                  pending: true,
                  highlight: true,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 2, height: 18, color: _orange),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 3),
                        child: Text(
                          UiStrings.webMempoolCutoff,
                          style: TextStyle(color: _orange, fontSize: 10, fontWeight: FontWeight.w700),
                        ),
                      ),
                      Container(width: 2, height: 18, color: _orange),
                    ],
                  ),
                ),
                _mempoolCube(
                  title: tip != null ? UiStrings.groupThousands(tip) : 'Minado',
                  fee: full ? '4+ sat/vB' : '1+ sat/vB',
                  sub: 'Confirmado',
                  pending: false,
                ),
                const SizedBox(width: 8),
                _mempoolCube(
                  title: tip != null && tip > 1 ? UiStrings.groupThousands(tip - 1) : 'Anterior',
                  fee: '1+ sat/vB',
                  sub: 'Confirmado',
                  pending: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < bands.length; i++) ...[
            if (full && i == 3)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(child: Divider(color: _orange, thickness: 1.5)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        UiStrings.webMempoolCutoff,
                        style: TextStyle(color: _orange, fontSize: 11.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                    Expanded(child: Divider(color: _orange, thickness: 1.5)),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  SizedBox(
                    width: 68,
                    child: Text(
                      '${bands[i].$1} sat/vB',
                      style: TextStyle(
                        color: bands[i].$3 ? _text : _sub,
                        fontSize: 12.5,
                        fontWeight: bands[i].$3 ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                  Expanded(
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: bands[i].$2,
                      child: Container(
                        height: 14,
                        decoration: BoxDecoration(
                          color: bands[i].$3 ? const Color(0xFFD97706) : const Color(0xFF3E4B5B),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (!full)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Expanded(child: Divider(color: _orange, thickness: 1.5)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      UiStrings.webMempoolCutoff,
                      style: TextStyle(color: _orange, fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Expanded(child: Divider(color: _orange, thickness: 1.5)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _mempoolCube({
    required String title,
    required String fee,
    required String sub,
    required bool pending,
    bool highlight = false,
  }) {
    final face = pending ? (highlight ? const Color(0xFF9E5A0C) : const Color(0xFF6B4212)) : const Color(0xFF2F4569);
    final edge = pending ? (highlight ? const Color(0xFFF7931A) : const Color(0xFFB3742A)) : const Color(0xFF5372A3);
    return SizedBox(
      width: 96,
      height: 88,
      child: CustomPaint(
        painter: _MempoolCubePainter(face: face, edge: edge, wide: highlight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 13, 13, 6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    color: highlight ? const Color(0xFFFFD166) : Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  fee,
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(color: Color(0xFFE6EDF3), fontSize: 11, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(color: Color(0xB8E6EDF3), fontSize: 10),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MempoolCubePainter extends CustomPainter {
  const _MempoolCubePainter({required this.face, required this.edge, this.wide = false});

  final Color face;
  final Color edge;
  final bool wide;

  @override
  void paint(Canvas canvas, Size size) {
    const d = 7.0;
    final front = Rect.fromLTWH(0, d, size.width - d, size.height - d);
    canvas.drawPath(
      Path()
        ..moveTo(front.left, front.top)
        ..lineTo(front.left + d, 0)
        ..lineTo(size.width, 0)
        ..lineTo(front.right, front.top)
        ..close(),
      Paint()..color = Color.lerp(face, Colors.white, 0.14)!,
    );
    canvas.drawPath(
      Path()
        ..moveTo(front.right, front.top)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, size.height - d)
        ..lineTo(front.right, front.bottom)
        ..close(),
      Paint()..color = Color.lerp(face, Colors.black, 0.35)!,
    );
    canvas.drawRect(front, Paint()..color = face);
    canvas.drawRect(
      front,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = wide ? 2.0 : 1.3
        ..color = edge,
    );
  }

  @override
  bool shouldRepaint(_MempoolCubePainter old) => old.face != face || old.edge != edge || old.wide != wide;
}

/// Bloque `recent_blocks`: los últimos bloques de la cadena simulada.
class BalsaRecentBlocksBlock extends StatelessWidget {
  const BalsaRecentBlocksBlock({super.key, required this.chainTip, this.lastTx});

  final int? chainTip;
  final PendingOnchainTx? lastTx;

  static const _bg = Color(0xFF1B222C);
  static const _rowBg = Color(0xFF131921);
  static const _line = Color(0xFF2D3744);
  static const _text = Color(0xFFE6EDF3);
  static const _sub = Color(0xFF9BA8B7);

  @override
  Widget build(BuildContext context) {
    final tip = chainTip ?? 100;
    final heights = [for (var i = 0; i < 3; i++) max(1, tip - i)];
    return Container(
      key: const ValueKey('balsa-recent-blocks'),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            UiStrings.webRecentBlocksTitle,
            style: TextStyle(color: _text, fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < heights.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            _blockRow(heights[i]),
          ],
        ],
      ),
    );
  }

  Widget _blockRow(int height) {
    final hasTx = lastTx != null && lastTx!.confirmed && lastTx!.blockHeight == height;
    final showStatus = lastTx != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: _rowBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: hasTx ? _orange : _line),
      ),
      child: Row(
        children: [
          Icon(Icons.view_in_ar_outlined, size: 18, color: hasTx ? _orange : _sub),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              UiStrings.webBlockNumber(height),
              style: const TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
          if (showStatus)
            Text(
              hasTx ? UiStrings.webBlockWithTx : UiStrings.webBlockWithoutTx,
              style: TextStyle(
                color: hasTx ? _orange : _sub,
                fontSize: 12.5,
                fontWeight: hasTx ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
        ],
      ),
    );
  }
}

/// Bloque `your_tx`: estado de tu pago en La Cola (pendiente o confirmado).
class BalsaYourTxBlock extends StatelessWidget {
  const BalsaYourTxBlock({super.key, required this.lastTx, required this.mempoolFloor, required this.chainTip});

  final PendingOnchainTx? lastTx;
  final int mempoolFloor;
  final int? chainTip;

  static const _bg = Color(0xFF1B222C);
  static const _text = Color(0xFFE6EDF3);

  @override
  Widget build(BuildContext context) {
    final tx = lastTx;
    if (tx == null) return const SizedBox.shrink();
    final confs = tx.confirmed ? max(1, (chainTip ?? tx.blockHeight!) - tx.blockHeight! + 1) : 0;
    final summary = tx.confirmed
        ? UiStrings.webYourTxConfirmed(tx.blockHeight!, confs)
        : UiStrings.webYourTxPending(tx.feeRate, tx.feeRate < mempoolFloor);
    return Container(
      key: const ValueKey('balsa-your-tx'),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: tx.confirmed ? const Color(0xFF4CAF7D) : _orange, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            UiStrings.webYourTxTitle,
            style: TextStyle(color: _text, fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(summary, style: const TextStyle(color: _text, fontSize: 14, height: 1.35)),
        ],
      ),
    );
  }
}

/// Dibujo sencillo y genérico de los aparatos de tienda (`small`, `touch`, `metal`).
/// Ninguno imita una marca real.
class _DevicePainter extends CustomPainter {
  const _DevicePainter(this.kind);

  final String kind;

  @override
  void paint(Canvas canvas, Size size) {
    final bodyPaint = Paint()
      ..color = kind == 'metal' ? const Color(0xFF47525C) : const Color(0xFF2B343D)
      ..style = PaintingStyle.fill;
    final screenPaint = Paint()
      ..color = const Color(0xFF9EB1BF)
      ..style = PaintingStyle.fill;
    final outline = Paint()
      ..color = const Color(0xFF1A2229)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    if (kind == 'small') {
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(20, 22, 80, 40), const Radius.circular(8));
      canvas.drawRRect(r, bodyPaint);
      canvas.drawRRect(r, outline);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(32, 30, 46, 24), const Radius.circular(4)), screenPaint);
      canvas.drawCircle(const Offset(88, 36), 4, screenPaint);
      canvas.drawCircle(const Offset(88, 48), 4, screenPaint);
    } else if (kind == 'touch') {
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(32, 8, 56, 68), const Radius.circular(10));
      canvas.drawRRect(r, bodyPaint);
      canvas.drawRRect(r, outline);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(39, 16, 42, 48), const Radius.circular(5)), screenPaint);
    } else {
      // `metal`: cuerpo sólido con tapa protectora.
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(26, 12, 68, 60), const Radius.circular(6));
      canvas.drawRRect(r, bodyPaint);
      canvas.drawRRect(r, outline);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(36, 22, 48, 28), const Radius.circular(3)), screenPaint);
      canvas.drawLine(const Offset(36, 58), const Offset(84, 58), outline);
    }
  }

  @override
  bool shouldRepaint(covariant _DevicePainter old) => old.kind != kind;
}

/// Dibujo sencillo de las placas en la web del programa libre (`small`, `large`, `camera`).
class _BoardPainter extends CustomPainter {
  const _BoardPainter(this.kind);

  final String kind;

  @override
  void paint(Canvas canvas, Size size) {
    final pcb = Paint()..color = const Color(0xFF28342F);
    final screen = Paint()..color = const Color(0xFF151917);
    final gold = Paint()..color = const Color(0xFFC9A64B);
    final r = RRect.fromRectAndRadius(Rect.fromLTWH(4, 6, size.width - 8, size.height - 12), const Radius.circular(4));
    canvas.drawRRect(r, pcb);
    // Pines dorados arriba y abajo.
    for (var x = 10.0; x < size.width - 10; x += 6) {
      canvas.drawRect(Rect.fromLTWH(x, 4, 2, 3), gold);
      canvas.drawRect(Rect.fromLTWH(x, size.height - 7, 2, 3), gold);
    }
    if (kind == 'small') {
      canvas.drawRect(Rect.fromLTWH(10, 12, 26, 16), screen);
      canvas.drawCircle(const Offset(42, 16), 2.5, gold);
      canvas.drawCircle(const Offset(42, 24), 2.5, gold);
    } else if (kind == 'large') {
      canvas.drawRect(Rect.fromLTWH(9, 10, 34, 20), screen);
    } else {
      canvas.drawRect(Rect.fromLTWH(9, 11, 24, 18), screen);
      canvas.drawCircle(const Offset(41, 20), 5.5, screen);
      canvas.drawCircle(const Offset(41, 20), 2.2, gold);
    }
  }

  @override
  bool shouldRepaint(covariant _BoardPainter old) => old.kind != kind;
}

import 'package:flutter/material.dart';

import '../../engine/card.dart';
import '../theme.dart';
import '../ui_strings.dart';

/// "Detalles de la transferencia" de TuZona, como en EnZona (script.md §2.3.1; referencia de la
/// persona, 9 dic 2026), de arriba abajo: el logo del banco (dibujo propio), la tarjeta de destino
/// completa, "Transferencia confirmada" (o "recibida") en verde, el importe, la fecha y la hora,
/// No.Operación, Móvil a confirmar (— si no se puso), la cuenta de origen (titular, banco y
/// `(últimos 4) CUP`) y un QR de decorado (no se puede leer: no lleva datos).
///
/// Sirve también para el **comprobante** que manda la otra parte en Mostrón (`receipt`, §2.9.4): es
/// la captura de **su** pantalla, con **su** nombre ([compact], sin QR).
class TzTransferDetails extends StatelessWidget {
  const TzTransferDetails({
    super.key,
    required this.amount,
    required this.date,
    required this.time,
    required this.op,
    this.incoming = false,
    this.toCard,
    this.bank,
    this.mobile,
    this.fromName,
    this.fromCard,
    this.fromBank,
    this.compact = false,
  });

  /// En CUP, positivo.
  final int amount;
  final String date;

  /// "10:26 AM".
  final String time;
  final String op;
  final bool incoming;
  final String? toCard;

  /// Banco de destino (sin tarjeta: lo que se pagó, por ejemplo un servicio).
  final String? bank;
  final String? mobile;
  final String? fromName;
  final String? fromCard;
  final String? fromBank;

  /// Miniatura (la foto del chat): todo más pequeño y sin QR.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final k = compact ? 0.72 : 1.0;
    Widget row(String label, String value, {Key? key}) => Container(
      padding: EdgeInsets.symmetric(vertical: 10 * k),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: DColors.tzLine)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: DColors.tzMuted, fontSize: 14 * k),
            ),
          ),
          Flexible(
            child: Text(
              value,
              key: key,
              textAlign: TextAlign.right,
              style: TextStyle(color: DColors.tzMuted, fontSize: 14 * k),
            ),
          ),
        ],
      ),
    );
    final last4 = fromCard == null || fromCard!.length < 4 ? '' : fromCard!.substring(fromCard!.length - 4);
    return Container(
      padding: EdgeInsets.fromLTRB(16 * k, 18 * k, 16 * k, 14 * k),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12 * k),
        border: Border.all(color: DColors.tzLine),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: TzBankLogo(size: 64 * k)),
          SizedBox(height: 12 * k),
          Text(
            toCard == null ? (bank ?? '') : formatCard(toCard!),
            key: const ValueKey('tz-details-card'),
            textAlign: TextAlign.center,
            style: TextStyle(color: DColors.tzText, fontSize: 21 * k, fontWeight: FontWeight.w600, letterSpacing: 0.8),
          ),
          SizedBox(height: 10 * k),
          Text(
            incoming ? UiStrings.tzReceived : UiStrings.tzConfirmed,
            textAlign: TextAlign.center,
            style: TextStyle(color: DColors.tzGreen, fontSize: 17 * k),
          ),
          SizedBox(height: 8 * k),
          Text(
            '${amount.abs()}.00 CUP',
            textAlign: TextAlign.center,
            style: TextStyle(color: DColors.tzText, fontSize: 19 * k),
          ),
          SizedBox(height: 8 * k),
          Text(
            '$date $time',
            textAlign: TextAlign.center,
            style: TextStyle(color: DColors.tzMuted, fontSize: 16 * k),
          ),
          SizedBox(height: 10 * k),
          row(UiStrings.tzOp, op, key: ValueKey('tz-op-$op')),
          if (!incoming)
            row(
              UiStrings.tzRecipientPhone,
              mobile == null || mobile!.trim().isEmpty ? UiStrings.tzEmpty : mobile!.trim(),
            ),
          if (fromName != null || fromCard != null)
            Container(
              key: const ValueKey('tz-details-from'),
              margin: EdgeInsets.only(top: 10 * k),
              padding: EdgeInsets.symmetric(horizontal: 8 * k, vertical: 8 * k),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6 * k),
                boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 3, offset: Offset(0, 1))],
              ),
              child: Row(
                children: [
                  TzBankLogo(size: 30 * k),
                  SizedBox(width: 10 * k),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (fromName ?? '').toUpperCase(),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: DColors.tzMuted, fontSize: 13.5 * k, letterSpacing: 0.4),
                        ),
                        if (fromBank != null)
                          Text(
                            fromBank!,
                            style: TextStyle(color: DColors.tzMuted, fontSize: 11.5 * k),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    '($last4) CUP',
                    style: TextStyle(color: DColors.tzMuted, fontSize: 13 * k),
                  ),
                ],
              ),
            ),
          if (!compact) ...[
            const SizedBox(height: 18),
            Center(
              child: SizedBox.square(
                key: const ValueKey('tz-details-qr'),
                dimension: 132,
                child: RepaintBoundary(child: CustomPaint(painter: _DecoQrPainter(op))),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// El logo de TuZona (dibujo propio, no el de ningún banco real): un círculo azul con una tarjeta
/// blanca inclinada y su banda amarilla (no naranja: el naranja es de Bitcoin).
class TzBankLogo extends StatelessWidget {
  const TzBankLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: const CustomPaint(painter: _BankLogoPainter()),
  );
}

class _BankLogoPainter extends CustomPainter {
  const _BankLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, r, Paint()..color = DColors.tzBlue);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-0.35);
    final card = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: r * 1.15, height: r * 0.78),
      Radius.circular(r * 0.1),
    );
    canvas.drawRRect(card, Paint()..color = Colors.white);
    canvas.drawRect(Rect.fromLTWH(-r * 0.575, -r * 0.2, r * 1.15, r * 0.16), Paint()..color = const Color(0xFFF2C230));
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(-r * 0.42, r * 0.08, r * 0.3, r * 0.16), Radius.circular(r * 0.04)),
      Paint()..color = DColors.tzBlue,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BankLogoPainter old) => false;
}

/// Un QR de decorado: tres esquinas como las de un QR y celdas que salen del No.Operación. No es un
/// QR de verdad (no se puede leer) y no lleva ningún dato.
class _DecoQrPainter extends CustomPainter {
  _DecoQrPainter(this.seed);

  final String seed;
  static const n = 25;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.shortestSide / n;
    final ink = Paint()..color = const Color(0xFF111111);
    bool finder(int x, int y) => (x < 8 && y < 8) || (x >= n - 8 && y < 8) || (x < 8 && y >= n - 8);
    void square(int x, int y, int w, Paint p) =>
        canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, w * cell, w * cell), p);
    final white = Paint()..color = Colors.white;
    for (final (x, y) in [(0, 0), (n - 7, 0), (0, n - 7)]) {
      square(x, y, 7, ink);
      square(x + 1, y + 1, 5, white);
      square(x + 2, y + 2, 3, ink);
    }
    var h = 2166136261;
    for (final u in seed.codeUnits) {
      h = ((h ^ u) * 16777619) & 0xFFFFFFFF;
    }
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (finder(x, y)) continue;
        h = (h * 1103515245 + 12345) & 0x7FFFFFFF;
        if ((h >> 16) & 1 == 1) square(x, y, 1, ink);
      }
    }
  }

  @override
  bool shouldRepaint(_DecoQrPainter old) => old.seed != seed;
}

/// Miniatura del Historial de TuZona (la captura que se adjunta en la disputa): título y filas con
/// `Banco(últimos 4)` o el servicio, la fecha y hora y el importe. Los ingresos, sin quien paga.
class TzHistoryPreview extends StatelessWidget {
  const TzHistoryPreview({super.key, required this.rows});

  /// (título, fecha y hora, importe "-770.00 CUP").
  final List<(String, String, String)> rows;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
    clipBehavior: Clip.antiAlias,
    child: Column(
      key: const ValueKey('tz-history-preview'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: DColors.tzBlue,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: const Text(
            UiStrings.tzHistory,
            style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ),
        for (final (title, at, amount) in rows)
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(color: DColors.tzText, fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
                      Text(at, style: const TextStyle(color: DColors.tzMuted, fontSize: 10)),
                    ],
                  ),
                ),
                Text(
                  amount,
                  style: TextStyle(
                    color: amount.startsWith('+') ? const Color(0xFF4E8A63) : DColors.tzText,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

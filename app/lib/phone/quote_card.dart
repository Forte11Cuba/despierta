// Tarjeta de una cita (`quote`, script.md §8.5): una placa sobria, de piedra clara (nunca naranja),
// con la frase tal cual y, debajo, a la derecha y más pequeña, la firma con comillas rectas. Si la
// frase es larga, la placa crece y se desplaza con el dedo. Sin animación.

import 'package:flutter/material.dart';

import '../engine/quotes.dart';

class QuoteCard extends StatelessWidget {
  const QuoteCard(this.quote, {super.key, this.maxHeightFraction = 0.72});

  final Quote quote;

  /// Lo más alta que puede ser la placa, en fracción del sitio que tiene.
  final double maxHeightFraction;

  static const _stone = Color(0xFFE6E1D6);
  static const _edge = Color(0xFF9C9488);
  static const _ink = Color(0xFF2E2B27);
  static const _sign = Color(0xFF5C564E);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => Center(
        child: Semantics(
          container: true,
          label: '${quote.text}\n${quote.signature}',
          excludeSemantics: true,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: c.maxWidth < 360 ? c.maxWidth - 24 : 336,
              maxHeight: c.maxHeight.isFinite ? c.maxHeight * maxHeightFraction : 480,
            ),
            child: Container(
              key: ValueKey('quote-${quote.id}'),
              decoration: BoxDecoration(
                color: _stone,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: _edge, width: 2),
                boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 12, offset: Offset(0, 4))],
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      quote.text,
                      key: const ValueKey('quote-text'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: _ink, fontSize: 19, height: 1.4, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      quote.signature,
                      key: const ValueKey('quote-signature'),
                      textAlign: TextAlign.right,
                      style: const TextStyle(color: _sign, fontSize: 15, height: 1.3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

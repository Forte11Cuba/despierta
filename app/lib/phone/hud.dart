import 'package:flutter/material.dart';

import '../engine/model.dart';
import 'effects.dart';
import 'game_controller.dart';
import 'ui_strings.dart';

String fmtNumber(num n, {int decimals = 2}) {
  if (n == n.roundToDouble() && decimals == 0) return n.round().toString();
  return n.toStringAsFixed(decimals).replaceAll('.', ',');
}

String fmtRate(num n) => n == n.roundToDouble() ? n.round().toString() : fmtNumber(n);

/// Indicador "Tu dinero" (script.md §4). En una esquina (`salary`) o en el centro (`salary_center`).
///
/// ```
/// Tu dinero · Marzo de 2026
/// 7074 CUP
/// 1 USD = 515 CUP          ← destacado; flecha hacia arriba un instante cuando sube
/// Alcanza para: 55 huevos · 22 lb de arroz
/// ```
/// Al tocarlo se amplía con `rate_label`, "`usd_label`: ≈ 13,73 USD" y `source_note`.
class SalaryHud extends StatefulWidget {
  const SalaryHud({super.key, required this.hud, required this.text, required this.center});

  final HudController hud;

  /// Resuelve un texto del guion (género y placeholders).
  final String Function(GText) text;
  final bool center;

  @override
  State<SalaryHud> createState() => _SalaryHudState();
}

class _SalaryHudState extends State<SalaryHud> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.hud,
      builder: (context, _) {
        final salary = widget.hud.salary!;
        final m = widget.hud.shown;
        final melt = widget.hud.melting;
        final big = widget.center;
        final scale = big ? 1.6 : 1.0;
        const muted = Color(0xFFB8BEC4);
        final title = [widget.text(salary.title), if (m?.label != null) widget.text(m!.label!)].join(' · ');
        final cup = m?.cup ?? salary.cup;
        String? buys;
        if (m != null) {
          final units = salary.products.map((p) => '${m.units[p.id]} ${widget.text(p.label)}').join(' · ');
          buys = salary.buysLabel == null ? units : '${widget.text(salary.buysLabel!)}: $units';
        }
        final showMore = expanded || big;
        final ups = widget.hud.rateUps;

        // En la esquina, plegado como una pastilla pequeña bajo la barra de estado: no tapa iconos
        // ni contenido. Se despliega al tocarlo (pedido por la persona tras jugar el capítulo 3).
        if (!big && !expanded) {
          return GestureDetector(
            key: const ValueKey('hud-pill'),
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => expanded = true),
            child: Container(
              height: 20,
              constraints: const BoxConstraints(maxWidth: 168),
              padding: const EdgeInsets.symmetric(horizontal: 7),
              decoration: BoxDecoration(
                color: const Color(0xE6202428),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0x33FFFFFF)),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MeltText(
                      '$cup CUP',
                      melt: melt,
                      style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600),
                    ),
                    if (m != null) ...[
                      const Text('  ·  ', style: TextStyle(color: muted, fontSize: 11)),
                      MeltText(
                        UiStrings.usdRate(fmtRate(m.rate)),
                        key: const ValueKey('hud-rate'),
                        melt: melt,
                        style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w800),
                      ),
                      if (ups > 0) _RateUpArrow(key: ValueKey('hud-rate-up-$ups'), size: 12),
                    ],
                    const Icon(Icons.expand_more, size: 14, color: muted),
                  ],
                ),
              ),
            ),
          );
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: big ? null : () => setState(() => expanded = !expanded),
          child: Container(
            constraints: BoxConstraints(maxWidth: big ? 320 : (expanded ? 250 : 200)),
            padding: EdgeInsets.symmetric(horizontal: 10 * scale, vertical: 8 * scale),
            decoration: BoxDecoration(
              color: const Color(0xE6202428),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0x33FFFFFF)),
            ),
            child: Column(
              crossAxisAlignment: big ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                MeltText(
                  title,
                  melt: melt,
                  style: TextStyle(color: muted, fontSize: 10.5 * scale),
                ),
                MeltText(
                  '$cup CUP',
                  melt: melt,
                  style: TextStyle(color: Colors.white, fontSize: 15 * scale, fontWeight: FontWeight.w600),
                ),
                if (m != null) ...[
                  SizedBox(height: 2 * scale),
                  // La línea del dólar, destacada (script.md §4).
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: MeltText(
                          UiStrings.usdRate(fmtRate(m.rate)),
                          key: const ValueKey('hud-rate'),
                          melt: melt,
                          style: TextStyle(color: Colors.white, fontSize: 18 * scale, fontWeight: FontWeight.w800),
                        ),
                      ),
                      if (ups > 0) _RateUpArrow(key: ValueKey('hud-rate-up-$ups'), size: 18 * scale),
                    ],
                  ),
                  SizedBox(height: 2 * scale),
                  MeltText(
                    buys!,
                    melt: melt,
                    style: TextStyle(color: muted, fontSize: 11 * scale),
                  ),
                ],
                if (showMore && m != null) ...[
                  SizedBox(height: 6 * scale),
                  Text(
                    widget.text(salary.rateLabel),
                    style: TextStyle(color: muted, fontSize: 10.5 * scale),
                  ),
                  if (salary.usdLabel != null)
                    Text(
                      '${widget.text(salary.usdLabel!)}: ≈ ${fmtNumber(m.usd)} USD',
                      style: TextStyle(color: muted, fontSize: 10.5 * scale),
                    ),
                  if (salary.sourceNote != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        widget.text(salary.sourceNote!),
                        style: TextStyle(color: const Color(0xFF8A9198), fontSize: 9.5 * scale),
                      ),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Flecha hacia arriba junto al dólar cuando sube: se ve un instante y se apaga sola (2 s).
/// Es una animación, no un temporizador: no hace avanzar nada.
class _RateUpArrow extends StatelessWidget {
  const _RateUpArrow({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 2000),
      builder: (context, v, child) {
        if (v <= 0) return const SizedBox.shrink();
        // Visible del todo la mayor parte del tiempo; se desvanece al final.
        return Opacity(opacity: (v * 3).clamp(0.0, 1.0), child: child);
      },
      child: Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Icon(Icons.arrow_upward, key: const ValueKey('hud-rate-up'), color: Colors.white, size: size),
      ),
    );
  }
}

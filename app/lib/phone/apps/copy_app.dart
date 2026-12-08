import 'package:flutter/material.dart';

import '../../bitcoin_apps/naranjita/address_view.dart';
import '../../bitcoin_apps/naranjita/wallet/scam_address.dart';
import '../../engine/model.dart';
import '../app_icons.dart';

/// Pantalla de una copia de Apklisto (script.md §2.1): chillona, con `screen.text` y un botón
/// grande `screen.button` que no hace nada. Con `screen.address: true`, debajo del texto, la
/// dirección del estafador en grupos de 4 ([scamAddress]: fija, del motor, nunca la del jugador).
/// Sin botón Copiar y sin texto seleccionable: nada de esta pantalla llega al portapapeles.
class CopyAppScreen extends StatelessWidget {
  const CopyAppScreen({super.key, required this.copy});

  final StoreCopy copy;

  @override
  Widget build(BuildContext context) {
    final c = copy;
    return DecoratedBox(
      key: ValueKey('copy-app-${c.id}'),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFE600), Color(0xFFFF3DB8), Color(0xFF7A00FF)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          children: [
            const Spacer(),
            AppIcon(c.icon ?? c.id, size: c.screenAddress ? 72 : 96),
            const SizedBox(height: 12),
            Text(
              c.name,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 14),
            Text(
              c.screenText,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700, height: 1.3),
            ),
            if (c.screenAddress) ...[
              const SizedBox(height: 14),
              Container(
                key: const ValueKey('copy-app-address'),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const AddressText(scamAddress, color: Colors.white, highlight: Color(0xFFFFE600), fontSize: 16),
              ),
            ],
            const Spacer(),
            FilledButton(
              key: const ValueKey('copy-app-button'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF00E676),
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(64),
                textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
              ),
              // No hace nada: ni envía, ni copia, ni avanza la historia.
              onPressed: () {},
              child: Text(c.screenButton, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}

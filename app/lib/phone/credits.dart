// El aviso y los créditos, FUERA del teléfono simulado (decisión de la persona, 9 dic 2026): para
// quien recibe el APK de mano en mano. Nunca dentro de las apps del teléfono (regla de inmersión).

import 'package:flutter/material.dart';

import 'theme.dart';
import 'ui_strings.dart';

/// Pantalla de arranque, la primera vez: el aviso y **Entendido**.
class NoticeScreen extends StatelessWidget {
  const NoticeScreen({super.key, required this.onAccept});

  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('notice-screen'),
      backgroundColor: DColors.ink,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Solo "Despierta.": la primera vez aún no hay nombre (decidido el 10 dic 2026).
                  Text(
                    UiStrings.outsideNotice(),
                    key: const ValueKey('notice-text'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    key: const ValueKey('notice-accept'),
                    style: FilledButton.styleFrom(
                      backgroundColor: DColors.orange,
                      foregroundColor: Colors.black,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: onAccept,
                    child: const Text(
                      UiStrings.understood,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

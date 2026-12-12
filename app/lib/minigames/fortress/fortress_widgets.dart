// Piezas visuales compartidas de los minijuegos del capítulo 8 ("Fortaleza"):
// franja de diálogo/pensamiento, chapa de acero de 12 filas (con `FLAG_SECURE`) y papelito
// de la contraseña extra (con `FLAG_SECURE`).

import 'package:flutter/material.dart';

import '../../bitcoin_apps/cajita/cajita_colors.dart';
import '../../phone/apps/barter_chat_view.dart' show SignAvatar;
import '../../phone/secure_screen.dart';
import '../../phone/ui_strings.dart';

/// Globo de diálogo de un guía (`aside`, ej. Pedrito o Mayra) o pensamiento del jugador.
class FortressSpeechBanner extends StatelessWidget {
  const FortressSpeechBanner({
    super.key,
    required this.text,
    this.sign,
    this.thought = false,
  });

  final String text;
  final String? sign;
  final bool thought;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('fortress-speech'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: thought ? const Color(0xFF1E2228) : const Color(0xFF23201B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: thought ? const Color(0xFF56616B) : CajitaColors.contacts.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (sign != null && !thought) ...[
            SignAvatar(sign: sign!, size: 30, fallback: const CircleAvatar(radius: 15)),
            const SizedBox(width: 10),
          ] else if (thought) ...[
            const Icon(Icons.cloud_outlined, color: Color(0xFFAAB4BE), size: 20),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: CajitaColors.text,
                fontSize: 13.5,
                height: 1.35,
                fontStyle: thought ? FontStyle.italic : FontStyle.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chapa de acero estampada con 12 filas numeradas (4 primeras letras de cada palabra; 3 si la
/// palabra tiene 3). Siempre protegida con `FLAG_SECURE` (spec §6 y §7.2).
class SteelPlateCard extends StatelessWidget {
  const SteelPlateCard({
    super.key,
    required this.stamped,
    this.activeRow,
    this.compact = false,
    this.targetLengths,
  });

  /// 12 cadenas (en mayúsculas, palabras enteras o prefijos).
  final List<String> stamped;

  /// Longitud objetivo de cada fila (para pintar huecos `·` exactos).
  final List<int>? targetLengths;

  /// Fila actualmente activa (0..11), resaltada en latón.
  final int? activeRow;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SecureScreen(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          key: const ValueKey('steel-plate'),
          decoration: BoxDecoration(
            color: const Color(0xFF2B2E33),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF5C626B), width: 1.5),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: 0.28,
                  child: Image.asset(
                    'assets/images/kit/chapa.webp',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(compact ? 8 : 10),
                child: Row(
                  children: [
                    Expanded(child: _col(0, 6)),
                    const SizedBox(width: 8),
                    Expanded(child: _col(6, 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _col(int from, int to) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = from; i < to && i < stamped.length; i++)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: activeRow == i ? CajitaColors.focus.withValues(alpha: 0.22) : const Color(0xFF22252A),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: activeRow == i ? CajitaColors.focus : const Color(0xFF3F444C),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  child: Text(
                    '${i + 1}.',
                    style: const TextStyle(
                      color: CajitaColors.secondary,
                      fontSize: 11.5,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      stamped[i].padRight(
                        targetLengths != null && i < targetLengths!.length
                            ? targetLengths![i]
                            : (stamped[i].isEmpty ? 4 : stamped[i].length),
                        '·',
                      ),
                      key: ValueKey('plate-row-$i'),
                      style: TextStyle(
                        color: activeRow == i ? CajitaColors.focus : CajitaColors.text,
                        fontSize: compact ? 11.5 : 12.5,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Papelito aparte con la contraseña extra escrita a mano (`FLAG_SECURE`, spec §5.1 y §7.2).
class PassphrasePaperCard extends StatelessWidget {
  const PassphrasePaperCard({super.key, required this.passphrase});

  final String passphrase;

  @override
  Widget build(BuildContext context) {
    return SecureScreen(
      child: Container(
        key: const ValueKey('passphrase-paper'),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF3ECD8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFC2B79B), width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              UiStrings.cjPassphrase,
              style: TextStyle(color: Color(0xFF5A5245), fontSize: 11.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              passphrase,
              style: const TextStyle(
                color: Color(0xFF1F2A38),
                fontSize: 18,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

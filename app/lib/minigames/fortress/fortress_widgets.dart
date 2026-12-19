// Piezas visuales compartidas de los minijuegos del capítulo 8 ("Fortaleza"):
// franja de diálogo/pensamiento, chapa de acero de 12 filas (con `FLAG_SECURE`) y papelito
// de la contraseña extra (con `FLAG_SECURE`).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../bitcoin_apps/cajita/cajita_colors.dart';
import '../../bitcoin_apps/cajita/cajita_wallet.dart';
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

/// Botón-píldora táctil para desplegar/ocultar el papelito de la contraseña extra.
class PassphrasePaperPill extends StatelessWidget {
  const PassphrasePaperPill({super.key, required this.shown, required this.onTap});

  final bool shown;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF23201B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: shown ? CajitaColors.focus : CajitaColors.contacts.withValues(alpha: 0.7)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                shown ? Icons.visibility_off_outlined : Icons.description_outlined,
                size: 16,
                color: CajitaColors.focus,
              ),
              const SizedBox(width: 6),
              const Text(
                UiStrings.signLookAtPaper,
                style: TextStyle(color: CajitaColors.focus, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Teclado táctil QWERTY integrado para escribir palabras BIP-39 sin invocar el IME del sistema.
/// Apaga las letras imposibles según el prefijo, muestra sugerencias en una franja fija de 40 dp
/// y acepta también teclado físico (a–z, Backspace e Intro) en Linux.
class Bip39WordInput extends StatefulWidget {
  const Bip39WordInput({
    super.key,
    required this.controller,
    required this.placeholder,
    required this.candidateKeyPrefix,
    required this.onPick,
    this.fieldKey,
  });

  final TextEditingController controller;
  final String placeholder;
  final String candidateKeyPrefix;
  final ValueChanged<String> onPick;
  final Key? fieldKey;

  @override
  State<Bip39WordInput> createState() => _Bip39WordInputState();
}

class _Bip39WordInputState extends State<Bip39WordInput> {
  static const _row1 = ['q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'];
  static const _row2 = ['a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l'];
  static const _row3 = ['z', 'x', 'c', 'v', 'b', 'n', 'm'];

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(Bip39WordInput old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_onChanged);
      widget.controller.addListener(_onChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  String get _prefix => widget.controller.text.trim().toLowerCase();

  void _append(String ch) {
    final next = '$_prefix$ch';
    widget.controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
  }

  void _backspace() {
    final p = _prefix;
    if (p.isEmpty) return;
    final next = p.substring(0, p.length - 1);
    widget.controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
  }

  void _submit() {
    final p = _prefix;
    if (p.isEmpty) return;
    final cands = bip39Candidates(p).take(8).toList();
    if (cands.contains(p)) {
      widget.onPick(p);
    } else if (cands.length == 1) {
      widget.onPick(cands.first);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace) {
      _backspace();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) {
      _submit();
      return KeyEventResult.handled;
    }
    final ch = event.character?.toLowerCase();
    if (ch != null && ch.length == 1 && ch.codeUnitAt(0) >= 97 && ch.codeUnitAt(0) <= 122) {
      if (bip39ValidNextLetters(_prefix).contains(ch)) _append(ch);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final prefix = _prefix;
    final validNext = bip39ValidNextLetters(prefix);
    final cands = prefix.isEmpty ? const <String>[] : bip39Candidates(prefix).take(8).toList();

    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Caja de lectura del prefijo (no abre IME del sistema).
          Container(
            key: widget.fieldKey,
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: CajitaColors.button,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: CajitaColors.focus, width: 1.4),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    prefix.isEmpty ? widget.placeholder : '$prefix|',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: prefix.isEmpty ? CajitaColors.secondary : CajitaColors.text,
                      fontFamily: 'monospace',
                      fontSize: 15,
                      fontWeight: prefix.isEmpty ? FontWeight.w400 : FontWeight.w600,
                    ),
                  ),
                ),
                if (prefix.isNotEmpty)
                  GestureDetector(
                    onTap: () => widget.controller.clear(),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.close, size: 16, color: CajitaColors.secondary),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          // Franja de sugerencias BIP-39 de altura fija (36 dp) para que el teclado no salte.
          SizedBox(
            height: 36,
            child: cands.isEmpty
                ? const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      UiStrings.cjTouchWordHint,
                      style: TextStyle(color: CajitaColors.secondary, fontSize: 12),
                    ),
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: cands.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (_, i) {
                      final w = cands[i];
                      final single = cands.length == 1;
                      return Center(
                        child: Material(
                          key: ValueKey('${widget.candidateKeyPrefix}$w'),
                          color: single ? CajitaColors.focus : CajitaColors.button,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: const BorderSide(color: CajitaColors.focus),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => widget.onPick(w),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              child: Text(
                                w,
                                style: TextStyle(
                                  color: single ? CajitaColors.focusInk : CajitaColors.text,
                                  fontFamily: 'monospace',
                                  fontSize: 13.5,
                                  fontWeight: single ? FontWeight.w700 : FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 6),
          // Teclado táctil QWERTY de 3 filas (Latón).
          _buildRow(_row1, validNext),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: _buildRow(_row2, validNext),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const SizedBox(width: 14),
              for (final ch in _row3) ...[
                Expanded(flex: 10, child: _letterKey(ch, enabled: validNext.contains(ch))),
                const SizedBox(width: 3),
              ],
              Expanded(flex: 15, child: _backspaceKey(active: prefix.isNotEmpty)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(List<String> keys, Set<String> validNext) {
    return Row(
      children: [
        for (var i = 0; i < keys.length; i++) ...[
          if (i > 0) const SizedBox(width: 3),
          Expanded(child: _letterKey(keys[i], enabled: validNext.contains(keys[i]))),
        ],
      ],
    );
  }

  Widget _letterKey(String ch, {required bool enabled}) {
    return Material(
      key: ValueKey('bip39-key-$ch'),
      color: enabled ? CajitaColors.button : const Color(0xFF15171A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: enabled ? const Color(0xFF2D3137) : const Color(0xFF22252A)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        splashColor: CajitaColors.focus.withValues(alpha: 0.28),
        onTap: enabled ? () => _append(ch) : null,
        child: SizedBox(
          height: 38,
          child: Center(
            child: Text(
              ch,
              style: TextStyle(
                color: enabled ? CajitaColors.text : CajitaColors.disabled,
                fontFamily: 'monospace',
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _backspaceKey({required bool active}) {
    return Material(
      key: const ValueKey('bip39-key-backspace'),
      color: CajitaColors.button,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: Color(0xFF2D3137)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        splashColor: CajitaColors.focus.withValues(alpha: 0.28),
        onTap: active ? _backspace : null,
        child: SizedBox(
          height: 38,
          child: Center(
            child: Icon(
              Icons.backspace_outlined,
              size: 17,
              color: active ? CajitaColors.text : CajitaColors.secondary,
            ),
          ),
        ),
      ),
    );
  }
}

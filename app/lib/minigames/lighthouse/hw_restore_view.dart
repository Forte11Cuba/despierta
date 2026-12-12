// Minijuego 3 del capítulo 9 (`type: hw_restore`): "Las palabras viajan" (specs/09-the-lighthouse.md §7).
//
// Al llegar a casa de Tía Carmen, el jugador recupera su cajita vacía **de memoria** (sin chapa ni
// papel) en dos ramas según `cajita_modo`:
// - `stored`: activar Contraseña extra (Restablecer se la quitó) → Recuperar 12 palabras de memoria
//   → contraseña extra real (detecta vacía "0 sats." y señuelo "720 sats.") → PIN nuevo → Añadir.
// - `temporary`: Opciones › Sin guardar → 12 palabras de memoria → contraseña extra real → Añadir.
// Protegido con `FLAG_SECURE`.

import 'package:flutter/material.dart';

import '../../bitcoin_apps/cajita/cajita_colors.dart';
import '../../bitcoin_apps/cajita/cajita_controller.dart';
import '../../bitcoin_apps/cajita/cajita_device.dart';
import '../../bitcoin_apps/cajita/cajita_wallet.dart';
import '../../engine/cajita_state.dart';
import '../../engine/model.dart' show GText;
import '../../phone/secure_screen.dart';
import '../../phone/ui_strings.dart';
import '../fortress/fortress_widgets.dart';
import 'lighthouse_specs.dart';

enum _RestoreStage { enablePassphrase, words, passphrase, mismatch, pin, done }

class HwRestoreView extends StatefulWidget {
  const HwRestoreView({
    super.key,
    required this.spec,
    required this.cajita,
    required this.text,
    required this.onComplete,
    this.autoTimers = true,
  });

  final HwRestoreSpec spec;
  final CajitaState cajita;
  final String Function(GText) text;
  final void Function(Map<String, int> vars) onComplete;
  final bool autoTimers;

  @override
  State<HwRestoreView> createState() => _HwRestoreViewState();
}

class _HwRestoreViewState extends State<HwRestoreView> {
  late final CajitaController _ctrl;
  final Map<String, int> _vars = {};
  late _RestoreStage _stage;
  int _wordIdx = 0;
  bool _peekWord = false;
  bool _peekPass = false;
  String _speech = '';
  String _mismatchTitle = '';
  final _wordInput = TextEditingController();

  bool get _isStored => widget.cajita.mode != 'temporary';
  List<String> get _seedWords => (widget.cajita.mnemonic ?? '').trim().split(' ');
  int get _totalRows => _seedWords.length >= 12 ? widget.spec.rows.clamp(1, 12) : 0;

  @override
  void initState() {
    super.initState();
    widget.cajita
      ..connected = true
      ..unlocked = false;
    _ctrl = CajitaController(
      state: widget.cajita,
      autoTimers: widget.autoTimers,
      onPassphraseEnabled: () {
        if (_stage == _RestoreStage.enablePassphrase) {
          setState(() {
            _stage = _RestoreStage.words;
            _speech = widget.spec.introThink != null ? widget.text(widget.spec.introThink!) : '';
          });
        }
      },
      onPinSaved: () {
        setState(() {
          _stage = _RestoreStage.done;
          _speech = widget.spec.storedServerThink != null ? widget.text(widget.spec.storedServerThink!) : '';
        });
      },
      onUnlocked: _onPassphraseChecked,
    );
    _ctrl.addListener(() {
      if (mounted) setState(() {});
    });

    if (_isStored && !widget.cajita.passphraseOn) {
      _stage = _RestoreStage.enablePassphrase;
      _speech = widget.spec.storedNeedPassphraseThink != null
          ? widget.text(widget.spec.storedNeedPassphraseThink!)
          : '';
    } else {
      _stage = _RestoreStage.words;
      _speech = widget.spec.introThink != null ? widget.text(widget.spec.introThink!) : '';
    }
  }

  @override
  void dispose() {
    _wordInput.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  void _pickCandidate(String word) {
    final expected = _seedWords[_wordIdx].toLowerCase();
    if (word.toLowerCase() != expected) {
      setState(() {
        _speech = UiStrings.restoreWordRetry(_wordIdx + 1);
      });
      return;
    }
    _wordInput.clear();
    _peekWord = false;
    if (_wordIdx + 1 < _totalRows) {
      setState(() {
        _wordIdx++;
        _speech = '';
      });
    } else {
      _ctrl.startPassphraseForUnlock();
      setState(() {
        _stage = _RestoreStage.passphrase;
        _speech = '';
      });
    }
  }

  void _onPassphraseChecked(bool matchesReal) {
    final entered = _ctrl.passphraseDraft;
    final decoy = widget.cajita.decoyPassphrase;
    if (decoy != null && decoy.isNotEmpty && entered == decoy) {
      setState(() {
        _stage = _RestoreStage.mismatch;
        _mismatchTitle = widget.spec.decoyNaranjita;
        _speech = widget.spec.decoyThink != null ? widget.text(widget.spec.decoyThink!) : widget.spec.decoyNaranjita;
      });
      return;
    }
    if (!matchesReal) {
      _vars.addAll(widget.spec.mismatchSet);
      setState(() {
        _stage = _RestoreStage.mismatch;
        _mismatchTitle = widget.spec.mismatchNaranjita;
        _speech = widget.spec.mismatchThink != null
            ? widget.text(widget.spec.mismatchThink!)
            : widget.spec.mismatchNaranjita;
      });
      return;
    }
    if (_isStored) {
      _ctrl.requestPinForConnection(isNew: true);
      setState(() {
        _stage = _RestoreStage.pin;
        _speech = widget.spec.storedPinThink != null ? widget.text(widget.spec.storedPinThink!) : '';
      });
    } else {
      widget.cajita
        ..unlocked = true
        ..temporaryOpen = true
        ..addedToNaranjita = true;
      setState(() {
        _stage = _RestoreStage.done;
        _speech = widget.spec.tempServerThink != null ? widget.text(widget.spec.tempServerThink!) : '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SecureScreen(
      child: Material(
        key: ValueKey('hw-restore-${widget.spec.id}'),
        color: const Color(0xFF141517),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_speech.isNotEmpty) FortressSpeechBanner(text: _speech, thought: true),
                const SizedBox(height: 10),
                Expanded(
                  child: SingleChildScrollView(
                    child: switch (_stage) {
                      _RestoreStage.enablePassphrase => _buildEnablePassphrase(),
                      _RestoreStage.words => _buildMemoryWords(),
                      _RestoreStage.passphrase => _buildPassphrase(),
                      _RestoreStage.mismatch => _buildMismatch(),
                      _RestoreStage.pin => Center(child: CajitaDevice(controller: _ctrl, showCableControl: false)),
                      _RestoreStage.done => _buildDone(),
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnablePassphrase() {
    return Column(
      key: const ValueKey('restore-enable-passphrase'),
      children: [
        Center(child: CajitaDevice(controller: _ctrl, showCableControl: false, compact: true)),
      ],
    );
  }

  Widget _buildMemoryWords() {
    final prefix = _wordInput.text.trim().toLowerCase();
    final cands = prefix.isEmpty ? const <String>[] : bip39Candidates(prefix).take(8).toList();
    final expected = _wordIdx < _seedWords.length ? _seedWords[_wordIdx] : '';

    return Column(
      key: ValueKey('restore-word-$_wordIdx'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          UiStrings.restoreWordProgress(_wordIdx + 1, _totalRows),
          style: const TextStyle(color: CajitaColors.focus, fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey('restore-word-field'),
          controller: _wordInput,
          autocorrect: false,
          enableSuggestions: false,
          style: const TextStyle(color: CajitaColors.text, fontFamily: 'monospace', fontSize: 16),
          decoration: InputDecoration(
            hintText: UiStrings.cjWriteWord(_wordIdx + 1),
            hintStyle: const TextStyle(color: CajitaColors.secondary),
            filled: true,
            fillColor: CajitaColors.button,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final w in cands)
              ActionChip(
                key: ValueKey('restore-cand-$w'),
                backgroundColor: CajitaColors.button,
                side: const BorderSide(color: CajitaColors.focus),
                label: Text(w, style: const TextStyle(color: CajitaColors.text, fontFamily: 'monospace')),
                onPressed: () => _pickCandidate(w),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const ValueKey('restore-peek-word'),
            onPressed: () => setState(() => _peekWord = true),
            icon: const Icon(Icons.psychology_outlined, color: CajitaColors.secondary, size: 18),
            label: Text(
              _peekWord ? '${_wordIdx + 1}. $expected' : UiStrings.restoreRecallHint,
              style: const TextStyle(color: CajitaColors.secondary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPassphrase() {
    final realPass = widget.cajita.passphrase ?? '';
    return Column(
      key: const ValueKey('restore-passphrase'),
      children: [
        Center(child: CajitaDevice(controller: _ctrl, showCableControl: false, compact: true)),
        if (realPass.isNotEmpty) ...[
          const SizedBox(height: 8),
          TextButton(
            key: const ValueKey('restore-peek-pass'),
            onPressed: () => setState(() => _peekPass = !_peekPass),
            child: Text(
              _peekPass ? realPass : UiStrings.restoreRecallHint,
              style: const TextStyle(color: CajitaColors.secondary),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMismatch() {
    return Container(
      key: const ValueKey('restore-mismatch'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF241D16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CajitaColors.error),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _mismatchTitle,
            style: const TextStyle(color: CajitaColors.error, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const ValueKey('restore-retry-passphrase'),
            style: FilledButton.styleFrom(
              backgroundColor: CajitaColors.focus,
              foregroundColor: CajitaColors.focusInk,
              minimumSize: const Size.fromHeight(46),
            ),
            onPressed: () {
              _ctrl.startPassphraseForUnlock();
              setState(() => _stage = _RestoreStage.passphrase);
            },
            child: const Text(UiStrings.tempRetryPassphrase, style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _buildDone() {
    return Column(
      key: const ValueKey('restore-done'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: CajitaDevice(controller: _ctrl, showCableControl: false, compact: true)),
        const SizedBox(height: 14),
        FilledButton(
          key: const ValueKey('restore-finish'),
          style: FilledButton.styleFrom(
            backgroundColor: CajitaColors.focus,
            foregroundColor: CajitaColors.focusInk,
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: () {
            widget.cajita.addedToNaranjita = true;
            widget.onComplete(_vars);
          },
          child: const Text(UiStrings.njContinue, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

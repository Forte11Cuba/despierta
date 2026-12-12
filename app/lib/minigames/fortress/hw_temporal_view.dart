// Minijuego 5 (`type: hw_temporal`): "Dos botones" (specs/08-the-fortress.md §7.2).
//
// Usar la cajita sin guardar nada:
// - Solo botones físicos (arriba, abajo, los dos a la vez; `touchEnabled: false` en los menús y en
//   el teclado BIP-39 de 3 filas).
// - Palabra 1 escrita a mano → "Cinco minutos después." → contraseña extra (si no coincide, otra
//   wallet vacía y opción de ver el papelito).

import 'dart:math';

import 'package:flutter/material.dart';

import '../../bitcoin_apps/cajita/cajita_colors.dart';
import '../../bitcoin_apps/cajita/cajita_controller.dart';
import '../../bitcoin_apps/cajita/cajita_device.dart';
import '../../bitcoin_apps/cajita/cajita_wallet.dart';
import '../../engine/cajita_state.dart';
import '../../engine/model.dart' show GText;
import '../../phone/secure_screen.dart';
import '../../phone/ui_strings.dart';
import 'fortress_specs.dart';
import 'fortress_widgets.dart';

enum _TempPhase { buttons, touchWords, ellipsis, passphrase, mismatch, memory, ready }

class HwTemporalView extends StatefulWidget {
  const HwTemporalView({
    super.key,
    required this.spec,
    required this.cajita,
    required this.text,
    required this.onComplete,
    this.autoTimers = true,
    this.random,
  });

  final HwTemporalSpec spec;
  final CajitaState cajita;
  final String Function(GText) text;
  final void Function(Map<String, int> vars) onComplete;
  final bool autoTimers;
  final Random? random;

  @override
  State<HwTemporalView> createState() => _HwTemporalViewState();
}

class _HwTemporalViewState extends State<HwTemporalView> {
  late final CajitaController _ctrl;
  final Map<String, int> _vars = {};
  late _TempPhase _phase;
  String _speech = '';
  bool _showPaper = false;
  int _touchWordIdx = 0;
  final _touchInput = TextEditingController();
  List<int> _memoryTargets = const [];
  int _memoryStep = 0;
  bool _memoryPeek = false;

  bool get _isTouchMode => widget.spec.input == 'touch';

  @override
  void initState() {
    super.initState();
    widget.cajita
      ..connected = true
      ..unlocked = false
      ..temporaryOpen = false;
    _ctrl = CajitaController(
      state: widget.cajita,
      touchEnabled: _isTouchMode, // En "Dos botones" no se toca la pantallita (spec 08 §7.2).
      autoTimers: widget.autoTimers,
      random: widget.random,
      onTempWordPicked: _onWordPicked,
      onUnlocked: _onUnlocked,
    );
    _ctrl.addListener(_onCajitaChanged);
    if (_isTouchMode) {
      _phase = _TempPhase.touchWords;
      final intro = widget.cajita.mode == 'temporary' ? widget.spec.introTemporary : widget.spec.introStored;
      if (intro.isNotEmpty) _speech = intro.map(widget.text).join(' ');
    } else {
      _phase = _TempPhase.buttons;
    }
  }

  @override
  void dispose() {
    _touchInput.dispose();
    _ctrl.removeListener(_onCajitaChanged);
    _ctrl.dispose();
    super.dispose();
  }

  void _onCajitaChanged() {
    if (!mounted) return;
    setState(() {});
  }

  void _onWordPicked(String picked) {
    final target = _ctrl.seedWords.isNotEmpty ? _ctrl.seedWords.first.toLowerCase() : '';
    if (picked.toLowerCase() != target) {
      setState(() {
        _speech = widget.spec.wrongWordScreen;
      });
      _ctrl.startWordKeyboard(1);
      return;
    }
    setState(() {
      _phase = _TempPhase.ellipsis;
      if (widget.spec.afterWord1Think != null) {
        _speech = widget.text(widget.spec.afterWord1Think!);
      }
    });
  }

  void _afterEllipsis() {
    _ctrl.touchEnabled = true; // Contraseña extra se escribe tocando (spec §7.2).
    _ctrl.startPassphraseForUnlock();
    setState(() {
      _phase = _TempPhase.passphrase;
      _speech = '';
    });
  }

  void _onUnlocked(bool matches) {
    if (!matches) {
      _vars.addAll(widget.spec.mismatchSet);
      widget.cajita
        ..unlocked = false
        ..temporaryOpen = false;
      setState(() {
        _phase = _TempPhase.mismatch;
        _speech = widget.spec.mismatchThink != null
            ? widget.text(widget.spec.mismatchThink!)
            : widget.spec.mismatchNaranjita;
      });
      return;
    }
    widget.cajita
      ..unlocked = true
      ..temporaryOpen = true;
    if (widget.spec.memoryRounds > 0 && _ctrl.seedWords.length >= 12) {
      final rnd = widget.random ?? Random.secure();
      final indices = List<int>.generate(12, (i) => i)..shuffle(rnd);
      _memoryTargets = indices.take(widget.spec.memoryRounds.clamp(1, 12)).toList();
      _memoryStep = 0;
      _memoryPeek = false;
      _touchInput.clear();
      setState(() {
        _phase = _TempPhase.memory;
        final parts = [
          ...widget.spec.verifiedAside.map(widget.text),
          if (widget.spec.memoryIntro != null) widget.text(widget.spec.memoryIntro!),
        ];
        _speech = parts.join(' ');
      });
      return;
    }
    setState(() {
      _phase = _TempPhase.ready;
      _speech = widget.spec.doneThink != null ? widget.text(widget.spec.doneThink!) : widget.spec.readyNaranjita;
    });
  }

  void _pickTouchWord(String word) {
    final target = _ctrl.seedWords[_touchWordIdx].toLowerCase();
    if (word.toLowerCase() != target) {
      setState(() => _speech = widget.spec.wrongWordScreen);
      return;
    }
    _touchInput.clear();
    if (_touchWordIdx + 1 < widget.spec.byHand.clamp(1, _ctrl.seedWords.length)) {
      setState(() {
        _touchWordIdx++;
        _speech = '';
      });
    } else {
      _ctrl.touchEnabled = true;
      _ctrl.startPassphraseForUnlock();
      setState(() {
        _phase = _TempPhase.passphrase;
        _speech = '';
      });
    }
  }

  void _pickMemoryWord(String word) {
    final targetIdx = _memoryTargets[_memoryStep];
    final expected = _ctrl.seedWords[targetIdx].toLowerCase();
    if (word.toLowerCase() != expected) {
      setState(() => _speech = widget.spec.wrongWordScreen);
      return;
    }
    _touchInput.clear();
    _memoryPeek = false;
    if (_memoryStep + 1 < _memoryTargets.length) {
      setState(() {
        _memoryStep++;
        _speech = '';
      });
    } else {
      setState(() {
        _phase = _TempPhase.ready;
        _speech = widget.spec.memoryDone != null
            ? widget.text(widget.spec.memoryDone!)
            : widget.spec.readyNaranjita;
      });
    }
  }

  void _retryPassphrase({bool showPaper = false}) {
    setState(() {
      _showPaper = showPaper;
      _phase = _TempPhase.passphrase;
      if (showPaper && widget.spec.paperThink != null) {
        _speech = widget.text(widget.spec.paperThink!);
      }
    });
    _ctrl.startPassphraseForUnlock();
  }

  @override
  Widget build(BuildContext context) {
    final words = _ctrl.seedWords;
    final stamped = [
      for (final w in words) w.toUpperCase(),
    ];
    final pass = widget.cajita.passphrase ?? '';

    return SecureScreen(
      child: Material(
        key: ValueKey('hw-temporal-${widget.spec.id}'),
        color: const Color(0xFF141517),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_speech.isNotEmpty) FortressSpeechBanner(text: _speech, thought: true),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    child: switch (_phase) {
                      _TempPhase.touchWords => _buildTouchWords(stamped),
                      _TempPhase.ellipsis => _buildEllipsis(),
                      _TempPhase.mismatch => _buildMismatch(),
                      _TempPhase.memory => _buildMemory(),
                      _TempPhase.ready => _buildReady(),
                      _TempPhase.buttons || _TempPhase.passphrase => Column(
                        children: [
                          if (stamped.length == 12) ...[
                            SteelPlateCard(stamped: stamped, activeRow: _phase == _TempPhase.buttons ? 0 : null, compact: true),
                            const SizedBox(height: 8),
                          ],
                          Center(child: CajitaDevice(controller: _ctrl, showCableControl: false, compact: true)),
                          if (_phase == _TempPhase.passphrase && _showPaper && pass.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            PassphrasePaperCard(passphrase: pass),
                          ],
                        ],
                      ),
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

  Widget _buildTouchWords(List<String> stamped) {
    final prefix = _touchInput.text.trim().toLowerCase();
    final cands = prefix.isEmpty ? const <String>[] : bip39Candidates(prefix).take(8).toList();
    return Column(
      key: ValueKey('temp-touch-word-$_touchWordIdx'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stamped.length == 12) ...[
          SteelPlateCard(stamped: stamped, activeRow: _touchWordIdx, compact: true),
          const SizedBox(height: 8),
        ],
        Text(
          UiStrings.restoreWordProgress(_touchWordIdx + 1, widget.spec.byHand),
          style: const TextStyle(color: CajitaColors.focus, fontSize: 13.5, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        TextField(
          key: const ValueKey('temp-touch-field'),
          controller: _touchInput,
          autocorrect: false,
          enableSuggestions: false,
          style: const TextStyle(color: CajitaColors.text, fontFamily: 'monospace', fontSize: 15),
          decoration: InputDecoration(
            hintText: UiStrings.cjWriteWord(_touchWordIdx + 1),
            hintStyle: const TextStyle(color: CajitaColors.secondary),
            filled: true,
            fillColor: CajitaColors.button,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final w in cands)
              ActionChip(
                key: ValueKey('temp-touch-cand-$w'),
                backgroundColor: CajitaColors.button,
                side: const BorderSide(color: CajitaColors.focus),
                label: Text(w, style: const TextStyle(color: CajitaColors.text, fontFamily: 'monospace')),
                onPressed: () => _pickTouchWord(w),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildMemory() {
    final targetIdx = _memoryTargets[_memoryStep];
    final expected = _ctrl.seedWords[targetIdx];
    final prefix = _touchInput.text.trim().toLowerCase();
    final cands = prefix.isEmpty ? const <String>[] : bip39Candidates(prefix).take(8).toList();
    return Column(
      key: ValueKey('temp-memory-$_memoryStep'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${widget.spec.memoryPrompt != null ? widget.text(widget.spec.memoryPrompt!) : UiStrings.cjConfirmWord(targetIdx + 1)} (${targetIdx + 1})',
          style: const TextStyle(color: CajitaColors.focus, fontSize: 14.5, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey('temp-memory-field'),
          controller: _touchInput,
          autocorrect: false,
          enableSuggestions: false,
          style: const TextStyle(color: CajitaColors.text, fontFamily: 'monospace', fontSize: 15),
          decoration: InputDecoration(
            hintText: UiStrings.cjWriteWord(targetIdx + 1),
            hintStyle: const TextStyle(color: CajitaColors.secondary),
            filled: true,
            fillColor: CajitaColors.button,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final w in cands)
              ActionChip(
                key: ValueKey('temp-memory-cand-$w'),
                backgroundColor: CajitaColors.button,
                side: const BorderSide(color: CajitaColors.focus),
                label: Text(w, style: const TextStyle(color: CajitaColors.text, fontFamily: 'monospace')),
                onPressed: () => _pickMemoryWord(w),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const ValueKey('temp-memory-peek'),
            onPressed: () => setState(() => _memoryPeek = true),
            icon: const Icon(Icons.visibility_outlined, color: CajitaColors.secondary, size: 18),
            label: Text(
              _memoryPeek ? '${targetIdx + 1}. $expected' : UiStrings.restoreRecallHint,
              style: const TextStyle(color: CajitaColors.secondary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEllipsis() {
    return Container(
      key: const ValueKey('temp-ellipsis'),
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.spec.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(color: CajitaColors.text, fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          FilledButton(
            key: const ValueKey('temp-ellipsis-next'),
            style: FilledButton.styleFrom(
              backgroundColor: CajitaColors.focus,
              foregroundColor: CajitaColors.focusInk,
              minimumSize: const Size(180, 46),
            ),
            onPressed: _afterEllipsis,
            child: const Text(UiStrings.njContinue, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _buildMismatch() {
    return Container(
      key: const ValueKey('temp-mismatch'),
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
            widget.spec.mismatchNaranjita,
            style: const TextStyle(color: CajitaColors.error, fontSize: 14.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          FilledButton(
            key: const ValueKey('temp-retry-passphrase'),
            style: FilledButton.styleFrom(
              backgroundColor: CajitaColors.focus,
              foregroundColor: CajitaColors.focusInk,
              minimumSize: const Size.fromHeight(46),
            ),
            onPressed: () => _retryPassphrase(showPaper: false),
            child: const Text(UiStrings.tempRetryPassphrase, style: TextStyle(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            key: const ValueKey('temp-show-paper'),
            style: OutlinedButton.styleFrom(
              foregroundColor: CajitaColors.text,
              side: const BorderSide(color: CajitaColors.contacts),
              minimumSize: const Size.fromHeight(46),
            ),
            onPressed: () => _retryPassphrase(showPaper: true),
            child: const Text(UiStrings.signLookAtPaper),
          ),
        ],
      ),
    );
  }

  Widget _buildReady() {
    return Column(
      key: const ValueKey('temp-ready'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: CajitaDevice(controller: _ctrl, showCableControl: false, compact: true)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF241D16),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: CajitaColors.ok),
          ),
          child: Text(
            widget.spec.readyNaranjita,
            textAlign: TextAlign.center,
            style: const TextStyle(color: CajitaColors.ok, fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          key: const ValueKey('temp-finish'),
          style: FilledButton.styleFrom(
            backgroundColor: CajitaColors.focus,
            foregroundColor: CajitaColors.focusInk,
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: () => widget.onComplete(_vars),
          child: const Text(UiStrings.njContinue, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

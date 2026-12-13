// Minijuego 1 (`type: hw_setup`): "La cajita" — fase `create` (encender, activar contraseña extra,
// crear wallet y ver las 12 palabras de cuatro en cuatro con el teléfono boca abajo) y fase
// `verify` (comprobar la chapa en 4 rondas, escribir la contraseña extra y ver el papelito).
// Specs/08-the-fortress.md §5.

import 'package:flutter/material.dart';

import '../../bitcoin_apps/cajita/cajita_colors.dart';
import '../../bitcoin_apps/cajita/cajita_controller.dart';
import '../../bitcoin_apps/cajita/cajita_device.dart';
import '../../engine/cajita_state.dart';
import '../../engine/model.dart' show GText;
import '../../phone/ui_strings.dart';
import 'fortress_specs.dart';
import 'fortress_widgets.dart';

class HwSetupView extends StatefulWidget {
  const HwSetupView({
    super.key,
    required this.spec,
    required this.cajita,
    required this.text,
    required this.onComplete,
    this.autoTimers = true,
  });

  final HwSetupSpec spec;
  final CajitaState cajita;
  final String Function(GText) text;
  final void Function(Map<String, int> vars) onComplete;
  final bool autoTimers;

  @override
  State<HwSetupView> createState() => _HwSetupViewState();
}

class _HwSetupViewState extends State<HwSetupView> {
  late final CajitaController _ctrl;
  final Map<String, int> _vars = {};
  String _speech = '';
  bool _isThought = false;
  bool _showPaper = false;
  bool _readyToFinish = false;
  int _lastVerifyRound = -1;

  bool get _isCreate => widget.spec.phase == 'create';

  @override
  void initState() {
    super.initState();
    _ctrl = CajitaController(
      state: widget.cajita,
      autoTimers: widget.autoTimers,
      onCableChanged: (connected) {
        if (connected && _isCreate) {
          _say(widget.spec.passphraseOnSay);
        }
      },
      onPassphraseEnabled: () {
        if (_isCreate) _think(widget.spec.passphraseOnThink);
      },
      onPassphraseSet: (_) {
        setState(() {
          _showPaper = true;
          _readyToFinish = true;
          if (widget.spec.afterConfirmSays.isNotEmpty) {
            _speech = widget.spec.afterConfirmSays.map(widget.text).join(' ');
            _isThought = false;
          }
        });
      },
    );
    _ctrl.addListener(_onCajitaChanged);

    if (_isCreate) {
      // En fase `create`, la cajita empieza desconectada para que el jugador enchufe el cable.
      widget.cajita.connected = false;
      _ctrl.unplugCable();
      _say(widget.spec.cableSay);
    } else {
      // En fase `verify`, la cajita ya tiene las 12 palabras y está conectada; saltamos a Comprobar.
      widget.cajita
        ..connected = true
        ..passphraseOn = true;
      _ctrl.connectCable();
      _ctrl.finishBoot();
      _jumpToVerify();
    }
  }

  void _jumpToVerify() {
    // Entramos al flujo de comprobación de 4 rondas desde la página final de palabras.
    _ctrl.tapOption(0); // Configurar
    _ctrl.tapOption(0); // Empezar
    _ctrl.tapOption(0); // Crear wallet nueva
    _ctrl.tapOption(0); // 12 palabras (reutiliza widget.cajita.mnemonic ya generado)
    _ctrl.tapOption(0); // Seguir → palabras 1..4
    _ctrl.pressBoth(); // 5..8
    _ctrl.pressBoth(); // 9..12
    _ctrl.pressBoth(); // Comprobar (ronda 0)
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onCajitaChanged);
    _ctrl.dispose();
    super.dispose();
  }

  void _say(GText? gt) {
    if (gt == null) return;
    setState(() {
      _speech = widget.text(gt);
      _isThought = false;
    });
  }

  void _think(GText? gt) {
    if (gt == null) return;
    setState(() {
      _speech = widget.text(gt);
      _isThought = true;
    });
  }

  void _onCajitaChanged() {
    if (!mounted) return;
    final scr = _ctrl.screen;
    if (_isCreate) {
      if (scr == CajitaScreen.setupAction) {
        _say(widget.spec.newPromptSay);
      } else if (scr == CajitaScreen.setupLength) {
        _say(widget.spec.wordsPromptSay);
      } else if (scr == CajitaScreen.wordsNotice) {
        _say(widget.spec.noticeBeforeSay);
      } else if (scr == CajitaScreen.wordsPages && _ctrl.wordsPage == 0) {
        _think(widget.spec.noticeThink);
      } else if (scr == CajitaScreen.verifyWord) {
        // En fase `create`, al pasar de la página 3 vamos a "La chapa" antes de comprobar.
        setState(() {
          _readyToFinish = true;
          if (widget.spec.beforePlateSay != null) {
            _speech = widget.text(widget.spec.beforePlateSay!);
            _isThought = false;
          }
        });
        return;
      }
    } else {
      if (scr == CajitaScreen.verifyWord && _ctrl.verifyRound != _lastVerifyRound) {
        _lastVerifyRound = _ctrl.verifyRound;
        if (_ctrl.verifyRound == 1) _say(widget.spec.verifyMidAside);
      }
      if (scr == CajitaScreen.passphraseEntry && _ctrl.passphraseError != null) {
        _vars.addAll(widget.spec.errorSet);
      }
    }
    setState(() {});
  }

  void _tapFaceDownPhone() {
    if (!_isCreate) return;
    _vars.addAll(widget.spec.phoneTapSet);
    _think(widget.spec.phoneTapThink);
  }

  @override
  Widget build(BuildContext context) {
    final words = _ctrl.seedWords;
    final stamped = [for (final w in words) w.toUpperCase()];
    final showFaceDown = _isCreate &&
        (_ctrl.screen == CajitaScreen.wordsNotice || _ctrl.screen == CajitaScreen.wordsPages);

    return Material(
      key: ValueKey('hw-setup-${widget.spec.id}'),
      color: const Color(0xFF141517),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_speech.isNotEmpty)
                FortressSpeechBanner(
                  text: _speech,
                  sign: _isThought ? null : widget.spec.guideSign,
                  thought: _isThought,
                ),
              const SizedBox(height: 10),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      if (!_isCreate && !_showPaper && stamped.length == 12) ...[
                        SteelPlateCard(stamped: stamped, compact: true),
                        const SizedBox(height: 10),
                      ],
                      if (_showPaper && (widget.cajita.passphrase ?? '').isNotEmpty) ...[
                        PassphrasePaperCard(passphrase: widget.cajita.passphrase!),
                        const SizedBox(height: 8),
                        if (widget.spec.paperThink != null)
                          FortressSpeechBanner(text: widget.text(widget.spec.paperThink!), thought: true),
                        if (!widget.cajita.pinSet) ...[
                          const SizedBox(height: 8),
                          Container(
                            key: const ValueKey('cajita-no-unplug-notice'),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: CajitaColors.bg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: CajitaColors.focus),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.usb, color: CajitaColors.focus, size: 18),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    UiStrings.cjNoUnplugBeforePin,
                                    style: TextStyle(color: CajitaColors.text, fontSize: 12.5, height: 1.3),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                      ],
                      if (_isCreate && !widget.cajita.connected) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            'assets/images/kit/cajita-espalda.webp',
                            height: 44,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Center(
                        child: CajitaDevice(
                          controller: _ctrl,
                          showCableControl: _isCreate,
                          guideCable: _isCreate && !widget.cajita.connected,
                          compact: true,
                        ),
                      ),
                      if (showFaceDown) ...[
                        const SizedBox(height: 10),
                        GestureDetector(
                          key: const ValueKey('hw-setup-phone-facedown'),
                          onTap: _tapFaceDownPhone,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1D1F22),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFF33363B)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.smartphone, color: CajitaColors.disabled, size: 18),
                                SizedBox(width: 8),
                                Text(
                                  UiStrings.cjPhoneFaceDown,
                                  style: TextStyle(color: CajitaColors.secondary, fontSize: 12.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (_readyToFinish) ...[
                const SizedBox(height: 10),
                FilledButton(
                  key: const ValueKey('hw-setup-finish'),
                  style: FilledButton.styleFrom(
                    backgroundColor: CajitaColors.focus,
                    foregroundColor: CajitaColors.focusInk,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => widget.onComplete(_vars),
                  child: const Text(UiStrings.njContinue, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

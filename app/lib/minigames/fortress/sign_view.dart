// Minijuego 3 (`type: sign`): "La firma" (specs/08-the-fortress.md §7).
//
// 1) La trampa en el teléfono de pruebas de Pedrito: la dirección al copiar se cambia por el final;
//    el teléfono miente, la cajita no.
// 2) El pago real de prueba: 1 000 sats de la cajita a Naranjita On-chain con comisión baja (2 sat/vB,
//    280 sats), firmando en la cajita (que se cerró sola: PIN + contraseña extra → revisar → ✓ → Enviar).

import 'package:flutter/material.dart';

import '../../bitcoin_apps/cajita/cajita_colors.dart';
import '../../bitcoin_apps/cajita/cajita_controller.dart';
import '../../bitcoin_apps/cajita/cajita_device.dart';
import '../../bitcoin_apps/cajita/cajita_wallet.dart';
import '../../bitcoin_apps/naranjita/address_view.dart';
import '../../bitcoin_apps/naranjita/naranjita_app.dart' show NjColors;
import '../../bitcoin_apps/naranjita/onchain/onchain_screens.dart';
import '../../engine/cajita_state.dart';
import '../../engine/model.dart' show GText;
import '../../phone/theme.dart';
import '../../phone/ui_strings.dart';
import 'fortress_specs.dart';
import 'fortress_widgets.dart';

enum _SignStage { trap, trapCompare, prepare, signDevice, sendReady }

/// Fabrica una dirección casi igual con los últimos 4 caracteres distintos (trampa de portapapeles).
String tamperAddressTail(String addr) {
  if (addr.length < 8) return '${addr}xxxx';
  final tail = addr.substring(addr.length - 4);
  final alt = tail == 'a8u2' ? 'z9k4' : 'a8u2';
  return '${addr.substring(0, addr.length - 4)}$alt';
}

class SignView extends StatefulWidget {
  const SignView({
    super.key,
    required this.spec,
    required this.cajita,
    required this.naranjitaAddress,
    required this.text,
    required this.onComplete,
    this.autoTimers = true,
  });

  final SignSpec spec;
  final CajitaState cajita;
  final String naranjitaAddress;
  final String Function(GText) text;
  final void Function(Map<String, int> vars) onComplete;
  final bool autoTimers;

  @override
  State<SignView> createState() => _SignViewState();
}

class _SignViewState extends State<SignView> {
  _SignStage _stage = _SignStage.trap;
  final Map<String, int> _vars = {};
  late final String _tampered = tamperAddressTail(widget.naranjitaAddress);
  CajitaController? _ctrl;
  CajitaSignRequest? _signReq;
  String _speech = '';
  bool _showPaper = false;
  bool _wrongPassphrase = false;
  bool _signed = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    final parts = [
      ...widget.spec.trapIntro.map(widget.text),
      if (widget.spec.trapAsk != null) widget.text(widget.spec.trapAsk!),
    ];
    _speech = parts.join(' ');
  }

  @override
  void dispose() {
    _ctrl?.removeListener(_onCajitaChanged);
    _ctrl?.dispose();
    super.dispose();
  }

  void _onCajitaChanged() {
    if (!mounted) return;
    final scr = _ctrl?.screen;
    if (scr == CajitaScreen.signOutput) {
      final parts = [
        if (widget.spec.checkAddressAside != null) widget.text(widget.spec.checkAddressAside!),
        if (widget.spec.changeAside != null) widget.text(widget.spec.changeAside!),
      ];
      if (parts.isNotEmpty) _speech = parts.join(' ');
    }
    setState(() {});
  }

  void _trapSignWrong() {
    _vars.addAll(widget.spec.trapSignWrongSet);
    setState(() {
      if (widget.spec.trapSignWrong != null) {
        _speech = widget.text(widget.spec.trapSignWrong!);
      }
    });
  }

  void _trapReject() {
    setState(() {
      _stage = _SignStage.trapCompare;
      if (widget.spec.trapAfterReject.isNotEmpty) {
        _speech = widget.spec.trapAfterReject.map(widget.text).join(' ');
      }
    });
  }

  void _goPrepare() {
    setState(() {
      _stage = _SignStage.prepare;
      if (widget.spec.txFeePrompt != null) {
        _speech = widget.text(widget.spec.txFeePrompt!);
      }
    });
  }

  void _chooseFee(OnchainFeeOption fee) {
    if (fee.id != widget.spec.txFee) {
      setState(() {
        if (widget.spec.txFeeTooHigh != null) {
          _speech = widget.text(widget.spec.txFeeTooHigh!);
        }
      });
      return;
    }
    // Si una partida guardada traía la huella vieja (sin contraseña extra), la sincronizamos
    // con la contraseña extra real para que el desbloqueo en "La firma" no falle en falso.
    final mnemonic = widget.cajita.mnemonic;
    final pass = widget.cajita.passphrase ?? '';
    if (mnemonic != null && pass.isNotEmpty) {
      final acct = deriveCajitaAccount(mnemonic, passphrase: pass, addressIndex: widget.cajita.addressIndex);
      widget.cajita
        ..watchFingerprint = acct.fingerprint
        ..address = acct.address;
    }
    // Se cerró sola al rato sin usarla: pide PIN y contraseña extra antes de firmar.
    widget.cajita
      ..connected = true
      ..pinSet = true
      ..unlocked = false;
    final req = CajitaSignRequest(
      amountSats: widget.spec.txAmount,
      toAddress: widget.naranjitaAddress,
      feeSats: fee.sats,
    );
    final ctrl = CajitaController(
      state: widget.cajita,
      serverUp: true,
      autoTimers: widget.autoTimers,
      onUnlocked: (matches) {
        if (!matches) {
          setState(() {
            _wrongPassphrase = true;
            _speech = UiStrings.signWrongPassphrase;
          });
        }
      },
      onSignResult: (ok) {
        if (ok) {
          setState(() {
            _signed = true;
            _stage = _SignStage.sendReady;
          });
        }
      },
    );
    ctrl.addListener(_onCajitaChanged);
    ctrl.requestSign(req);
    setState(() {
      _ctrl = ctrl;
      _signReq = req;
      _wrongPassphrase = false;
      _stage = _SignStage.signDevice;
      if (widget.spec.autoLockAside != null) {
        _speech = widget.text(widget.spec.autoLockAside!);
      }
    });
  }

  void _retryUnlock() {
    final ctrl = _ctrl;
    final req = _signReq;
    if (ctrl == null || req == null) return;
    widget.cajita.unlocked = false;
    setState(() {
      _wrongPassphrase = false;
      if (widget.spec.autoLockAside != null) {
        _speech = widget.text(widget.spec.autoLockAside!);
      }
    });
    ctrl.requestSign(req);
  }

  void _sendSigned() {
    setState(() {
      _done = true;
      if (widget.spec.doneAside != null) {
        _speech = widget.text(widget.spec.doneAside!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      key: ValueKey('sign-${widget.spec.id}'),
      color: const Color(0xFF141517),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_speech.isNotEmpty) FortressSpeechBanner(text: _speech, sign: widget.spec.guideSign),
              const SizedBox(height: 10),
              Expanded(
                child: SingleChildScrollView(
                  child: switch (_stage) {
                    _SignStage.trap => _buildTrap(),
                    _SignStage.trapCompare => _buildTrapCompare(),
                    _SignStage.prepare => _buildPrepare(),
                    _SignStage.signDevice => _buildSignDevice(),
                    _SignStage.sendReady => _buildSendReady(),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrap() {
    return Column(
      key: const ValueKey('sign-stage-trap'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AddressBox(title: UiStrings.signYourAddress, address: widget.naranjitaAddress),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: CajitaColors.bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: CajitaColors.contacts, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      UiStrings.cjSendingTo(widget.spec.trapAmount),
                      style: const TextStyle(color: CajitaColors.secondary, fontSize: 11.5),
                    ),
                  ),
                  const Text(
                    UiStrings.cjSignOutputCount,
                    style: TextStyle(color: CajitaColors.secondary, fontSize: 11, fontFamily: 'monospace'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              AddressText(
                _tampered,
                color: CajitaColors.secondary,
                highlight: CajitaColors.text,
                highlightMiddle: true,
                highlightBg: CajitaColors.button,
                fontSize: 13,
                textAlign: TextAlign.left,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('sign-trap-reject'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: CajitaColors.error,
                  side: const BorderSide(color: CajitaColors.error),
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: _trapReject,
                child: const Text(UiStrings.btRefuse, style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                key: const ValueKey('sign-trap-accept'),
                style: FilledButton.styleFrom(
                  backgroundColor: CajitaColors.focus,
                  foregroundColor: CajitaColors.focusInk,
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: _trapSignWrong,
                child: const Text(UiStrings.signVerb, style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTrapCompare() {
    return Column(
      key: const ValueKey('sign-stage-compare'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AddressBox(title: UiStrings.signYourAddress, address: widget.naranjitaAddress),
        const SizedBox(height: 8),
        _AddressBox(title: UiStrings.signTrapAddress, address: _tampered, highlightError: true),
        const SizedBox(height: 14),
        FilledButton(
          key: const ValueKey('sign-after-trap'),
          style: FilledButton.styleFrom(
            backgroundColor: CajitaColors.focus,
            foregroundColor: CajitaColors.focusInk,
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: _goPrepare,
          child: const Text(UiStrings.njContinue, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }

  Widget _buildPrepare() {
    final fees = onchainFeeOptions('full', vsize: 140);
    return Column(
      key: const ValueKey('sign-stage-prepare'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AddressBox(title: UiStrings.signYourAddress, address: widget.naranjitaAddress),
        const SizedBox(height: 10),
        Text(
          '${UiStrings.tzAmount}: ${UiStrings.sats(widget.spec.txAmount)}',
          style: const TextStyle(color: NjColors.text, fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        for (final f in fees)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: NjColors.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: Color(0xFF3A332C)),
              ),
              child: InkWell(
                key: ValueKey('sign-fee-${f.id}'),
                borderRadius: BorderRadius.circular(10),
                onTap: () => _chooseFee(f),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${f.name} · ${UiStrings.njSatVb(f.rate)}',
                              style: const TextStyle(color: NjColors.text, fontSize: 14.5, fontWeight: FontWeight.w600),
                            ),
                            Text(f.label, style: const TextStyle(color: NjColors.muted, fontSize: 12)),
                          ],
                        ),
                      ),
                      Text(
                        UiStrings.sats(f.sats),
                        style: const TextStyle(color: NjColors.bandText, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSignDevice() {
    final ctrl = _ctrl!;
    final pass = widget.cajita.passphrase ?? '';
    return Column(
      key: const ValueKey('sign-stage-device'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AddressBox(title: UiStrings.signYourAddress, address: widget.naranjitaAddress),
        const SizedBox(height: 10),
        Center(child: CajitaDevice(controller: ctrl, showCableControl: false, compact: true)),
        if (_wrongPassphrase) ...[
          const SizedBox(height: 10),
          FilledButton(
            key: const ValueKey('sign-retry-unlock'),
            style: FilledButton.styleFrom(
              backgroundColor: CajitaColors.focus,
              foregroundColor: CajitaColors.focusInk,
              minimumSize: const Size.fromHeight(44),
            ),
            onPressed: _retryUnlock,
            child: const Text(UiStrings.signRetryUnlock, style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
        if ((ctrl.screen == CajitaScreen.passphraseEntry || _wrongPassphrase) && pass.isNotEmpty) ...[
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              key: const ValueKey('sign-show-paper'),
              onPressed: () => setState(() => _showPaper = !_showPaper),
              child: Text(
                UiStrings.signLookAtPaper,
                style: const TextStyle(color: CajitaColors.focus),
              ),
            ),
          ),
          if (_showPaper) ...[
            const SizedBox(height: 4),
            Center(child: PassphrasePaperCard(passphrase: pass)),
          ],
        ],
      ],
    );
  }

  Widget _buildSendReady() {
    return Column(
      key: const ValueKey('sign-stage-send'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: NjColors.card, borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _signed ? UiStrings.njHwSigReceived : UiStrings.njHwLookAtDevice,
                style: const TextStyle(color: NjColors.ok, fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                '${UiStrings.tzAmount}: ${UiStrings.sats(widget.spec.txAmount)} · ${UiStrings.njOnchainFeeLine(280)}',
                style: const TextStyle(color: NjColors.text, fontSize: 13.5),
              ),
              const SizedBox(height: 4),
              Text(
                '${UiStrings.njOnchainChange}: ${UiStrings.sats(5720)}',
                style: const TextStyle(color: NjColors.muted, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (!_done)
          FilledButton(
            key: const ValueKey('sign-send-tx'),
            style: FilledButton.styleFrom(
              backgroundColor: DColors.orange,
              foregroundColor: Colors.black,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _sendSigned,
            child: const Text(UiStrings.send, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          )
        else
          FilledButton(
            key: const ValueKey('sign-finish'),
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

class _AddressBox extends StatelessWidget {
  const _AddressBox({required this.title, required this.address, this.highlightError = false});

  final String title;
  final String address;
  final bool highlightError;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: NjColors.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: highlightError ? CajitaColors.error : const Color(0xFF3A332C)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: highlightError ? CajitaColors.error : NjColors.muted, fontSize: 11.5)),
          const SizedBox(height: 4),
          AddressText(
            address,
            color: NjColors.muted,
            highlight: highlightError ? CajitaColors.error : NjColors.text,
            highlightMiddle: true,
            fontSize: 13,
            textAlign: TextAlign.left,
          ),
        ],
      ),
    );
  }
}

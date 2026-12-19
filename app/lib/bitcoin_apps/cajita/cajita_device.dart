// Widget visual de la cajita: placa negra mate con contactos dorados, pantallita con la paleta B
// "Latón" (240×135 apaisada, ≥ 220 dp de ancho), dos botones físicos (arriba, abajo y los dos a la
// vez) y puerto USB-C con cable (specs/08-the-fortress.md §8.1–8.2).

import 'dart:async';

import 'package:flutter/material.dart';

import '../../phone/guide_ring.dart';
import '../../phone/secure_screen.dart';
import '../../phone/ui_strings.dart';
import '../naranjita/address_view.dart';
import 'cajita_colors.dart';
import 'cajita_controller.dart';

/// La cajita completa: placa física, pantallita, botones y cable.
class CajitaDevice extends StatefulWidget {
  const CajitaDevice({
    super.key,
    required this.controller,
    this.showCableControl = true,
    this.guideCable = false,
    this.guideUnplug = false,
    this.compact = false,
  });

  final CajitaController controller;

  /// Muestra el botón de conectar/desenchufar el cable junto a la placa.
  final bool showCableControl;

  /// Aro guía cuando la historia espera enchufar o desenchufar el cable.
  final bool guideCable;
  final bool guideUnplug;

  /// Modo compacto para pantallas estrechas junto al teléfono.
  final bool compact;

  @override
  State<CajitaDevice> createState() => _CajitaDeviceState();
}

class _CajitaDeviceState extends State<CajitaDevice> {
  Timer? _repeatTimer;
  bool _showPaperRef = false;

  @override
  void dispose() {
    _repeatTimer?.cancel();
    super.dispose();
  }

  void _startRepeat(VoidCallback action) {
    _repeatTimer?.cancel();
    action();
    _repeatTimer = Timer.periodic(const Duration(milliseconds: 140), (_) => action());
  }

  void _stopRepeat() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final board = _buildBoard(context, c);
        final wrapped = c.isSensitive ? SecureScreen(child: board) : board;
        final plateWord = _plateWord(c);
        final paperPass =
            widget.showCableControl &&
                c.screen == CajitaScreen.passphraseEntry &&
                (c.state.passphrase ?? '').isNotEmpty
            ? c.state.passphrase!
            : null;
        return Material(
          type: MaterialType.transparency,
          child: DefaultTextStyle(
            style: const TextStyle(color: CajitaColors.text, decoration: TextDecoration.none),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (plateWord != null) ...[
                  _RefPill(
                    key: const ValueKey('cajita-plate-ref'),
                    icon: Icons.grid_view_outlined,
                    text: '${UiStrings.cjPlateWordRef(c.wordNumber)}: $plateWord',
                  ),
                  const SizedBox(height: 6),
                ],
                if (paperPass != null) ...[
                  _RefPill(
                    key: const ValueKey('cajita-paper-ref'),
                    icon: Icons.description_outlined,
                    text: _showPaperRef ? '${UiStrings.cjPaperRef}: $paperPass' : UiStrings.signLookAtPaper,
                    onTap: () => setState(() => _showPaperRef = !_showPaperRef),
                  ),
                  const SizedBox(height: 6),
                ],
                wrapped,
                if (widget.showCableControl) ...[
                  const SizedBox(height: 6),
                  _CableBar(
                    connected: c.state.connected,
                    guide: (!c.state.connected && widget.guideCable) || (c.state.connected && widget.guideUnplug),
                    onToggle: () => c.state.connected ? c.unplugCable() : c.connectCable(),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  String? _plateWord(CajitaController c) {
    if (!widget.showCableControl) return null;
    if (c.screen != CajitaScreen.wordKeyboard && c.screen != CajitaScreen.wordPickList) return null;
    final words = c.state.mnemonic?.trim().split(RegExp(r'\s+')) ?? const <String>[];
    final idx = c.wordNumber - 1;
    if (idx < 0 || idx >= words.length) return null;
    return words[idx];
  }

  Widget _buildBoard(BuildContext context, CajitaController c) {
    final screenH = widget.compact ? 140.0 : 158.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        key: const ValueKey('cajita-board'),
        decoration: BoxDecoration(
          color: CajitaColors.board,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2D2F33), width: 1.5),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0.14,
                child: Image.asset(
                  'assets/images/kit/cajita-frente.webp',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _GoldContactsRow(),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Puerto USB-C a la izquierda.
                      Container(
                        key: const ValueKey('cajita-usbc'),
                        width: 10,
                        height: 36,
                        decoration: BoxDecoration(
                          color: c.state.connected ? CajitaColors.contacts : CajitaColors.usbC,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Pantallita apaisada (>= 220 dp de ancho, spec §8.1).
                      Flexible(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: 220,
                            maxWidth: 300,
                            minHeight: screenH,
                            maxHeight: screenH + 24,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              key: const ValueKey('cajita-screen'),
                              color: CajitaColors.bg,
                              padding: const EdgeInsets.all(8),
                              child: _CajitaScreenView(controller: c),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Dos botones físicos (arriba = anterior, abajo = siguiente) + acceso a "los dos a la vez".
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _HwButton(
                            key: const ValueKey('cajita-btn-up'),
                            tooltip: UiStrings.cjBtnUp,
                            icon: Icons.keyboard_arrow_up,
                            onTap: c.pressUp,
                            onLongStart: () => _startRepeat(c.pressUp),
                            onLongEnd: _stopRepeat,
                          ),
                          const SizedBox(height: 6),
                          _HwButton(
                            key: const ValueKey('cajita-btn-both'),
                            tooltip: UiStrings.cjBtnBoth,
                            icon: Icons.radio_button_checked,
                            accent: true,
                            onTap: c.pressBoth,
                          ),
                          const SizedBox(height: 6),
                          _HwButton(
                            key: const ValueKey('cajita-btn-down'),
                            tooltip: UiStrings.cjBtnDown,
                            icon: Icons.keyboard_arrow_down,
                            onTap: c.pressDown,
                            onLongStart: () => _startRepeat(c.pressDown),
                            onLongEnd: _stopRepeat,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const _GoldContactsRow(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoldContactsRow extends StatelessWidget {
  const _GoldContactsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 12; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Container(
            width: 8,
            height: 4,
            decoration: BoxDecoration(color: CajitaColors.contacts, borderRadius: BorderRadius.circular(1)),
          ),
        ],
      ],
    );
  }
}

class _HwButton extends StatelessWidget {
  const _HwButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.onLongStart,
    this.onLongEnd,
    this.accent = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onLongStart;
  final VoidCallback? onLongEnd;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: GestureDetector(
          onTap: onTap,
          onLongPressStart: onLongStart == null ? null : (_) => onLongStart!(),
          onLongPressEnd: onLongEnd == null ? null : (_) => onLongEnd!(),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accent ? CajitaColors.focus : CajitaColors.hwButton,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFF3A3C40)),
            ),
            child: Icon(icon, size: 18, color: CajitaColors.focusInk),
          ),
        ),
      ),
    );
  }
}

class _CableBar extends StatelessWidget {
  const _CableBar({required this.connected, required this.guide, required this.onToggle});

  final bool connected;
  final bool guide;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return GuideRing(
      color: CajitaColors.focus,
      active: guide,
      shape: BoxShape.rectangle,
      radius: 18,
      child: OutlinedButton.icon(
        key: const ValueKey('cajita-cable-toggle'),
        style: OutlinedButton.styleFrom(
          foregroundColor: CajitaColors.text,
          backgroundColor: CajitaColors.board,
          side: BorderSide(color: connected ? CajitaColors.contacts : CajitaColors.usbC),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          visualDensity: VisualDensity.compact,
        ),
        onPressed: onToggle,
        icon: Image.asset(
          'assets/images/kit/cable-usb.webp',
          width: 20,
          height: 20,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) =>
              Icon(connected ? Icons.usb : Icons.usb_off, size: 16, color: connected ? CajitaColors.focus : CajitaColors.usbC),
        ),
        label: Text(
          connected ? UiStrings.cjCableUnplug : UiStrings.cjCableConnect,
          style: const TextStyle(fontSize: 12.5),
        ),
      ),
    );
  }
}

/// Contenido de la pantallita según [CajitaController.screen].
class _CajitaScreenView extends StatelessWidget {
  const _CajitaScreenView({required this.controller});

  final CajitaController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return switch (c.screen) {
      CajitaScreen.off => const Center(
        key: ValueKey('cajita-off'),
        child: SizedBox.shrink(),
      ),
      CajitaScreen.boot => const _BootScreen(),
      CajitaScreen.home => _HomeScreen(c: c),
      CajitaScreen.connectHint => _MessageScreen(
        title: UiStrings.cjConnect,
        body: UiStrings.cjConnectPrompt,
        c: c,
      ),
      CajitaScreen.session => _MenuScreen(title: UiStrings.cjSession, c: c),
      CajitaScreen.options => _MenuScreen(title: UiStrings.cjOptions, c: c),
      CajitaScreen.passphraseMenu => _MenuScreen(title: UiStrings.cjPassphrase, c: c),
      CajitaScreen.passphraseFreq => _MenuScreen(title: UiStrings.cjFrequency, c: c),
      CajitaScreen.deviceMenu => _MenuScreen(title: UiStrings.cjDevice, c: c),
      CajitaScreen.deviceSettings => _MessageScreen(
        title: UiStrings.cjSettings,
        body: '${UiStrings.cjBrand} ${UiStrings.cjVersion}',
        c: c,
      ),
      CajitaScreen.deviceInfo => _DeviceInfoScreen(c: c),
      CajitaScreen.setupStart => _MenuScreen(title: UiStrings.cjConfigure, c: c),
      CajitaScreen.setupAction => _MenuScreen(title: UiStrings.cjConfigure, c: c),
      CajitaScreen.setupLength => _MenuScreen(title: UiStrings.cjCreateNew, c: c),
      CajitaScreen.wordsNotice => _MessageScreen(
        title: UiStrings.cjCreateNew,
        body: UiStrings.cjWordsNotice,
        c: c,
      ),
      CajitaScreen.wordsPages => _WordsPagesScreen(c: c),
      CajitaScreen.verifyWord => _VerifyWordScreen(c: c),
      CajitaScreen.passphraseEntry => _PassphraseEntryScreen(c: c),
      CajitaScreen.passphraseConfirm => _PassphraseConfirmScreen(c: c),
      CajitaScreen.pinNew => _PinScreen(title: UiStrings.cjPinNew, c: c),
      CajitaScreen.pinRepeat => _PinScreen(title: UiStrings.cjPinRepeat, c: c),
      CajitaScreen.pinUnlock => _PinScreen(title: UiStrings.cjPinUnlock, c: c),
      CajitaScreen.pinBusy => Center(
        key: const ValueKey('cajita-busy'),
        child: Text(
          c.busyText,
          textAlign: TextAlign.center,
          style: const TextStyle(color: CajitaColors.text, fontSize: 13),
        ),
      ),
      CajitaScreen.serverError => _WarningConfirmScreen(
        key: const ValueKey('cajita-server-error'),
        body: UiStrings.cjServerErrorAsk,
        c: c,
      ),
      CajitaScreen.serverFailed => _WarningConfirmScreen(
        key: const ValueKey('cajita-server-failed'),
        body: UiStrings.cjServerFailed,
        c: c,
      ),
      CajitaScreen.tempConfirm => _MessageScreen(title: UiStrings.cjTemporary, body: UiStrings.cjTempAsk, c: c),
      CajitaScreen.tempLength => _MenuScreen(title: UiStrings.cjRecover, c: c),
      CajitaScreen.tempMethod => _MenuScreen(title: UiStrings.cjHowToWrite, c: c),
      CajitaScreen.wordKeyboard => _WordKeyboardScreen(c: c),
      CajitaScreen.wordPickList => _MenuScreen(title: UiStrings.cjPickWord(c.wordNumber), c: c, mono: true),
      CajitaScreen.verifyAddress => _VerifyAddressScreen(c: c),
      CajitaScreen.signOutput => _SignOutputScreen(c: c),
      CajitaScreen.signConfirm => _SignConfirmScreen(c: c),
      CajitaScreen.resetConfirm => _WarningConfirmScreen(
        key: const ValueKey('cajita-reset-confirm'),
        body: UiStrings.cjResetWarn,
        c: c,
      ),
      CajitaScreen.resetNumber => _ResetNumberScreen(c: c),
    };
  }
}

/// Arranque: destello naranja tenue (sin destello si animaciones reducidas) + llave latón con punto
/// naranja en el ojo, nombre "Llavecita" y versión en gris. Única pantalla con marca (spec §8.1).
class _BootScreen extends StatelessWidget {
  const _BootScreen();

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final logo = Center(
      key: const ValueKey('cajita-boot'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(size: const Size(44, 22), painter: _KeyLogoPainter()),
          const SizedBox(height: 6),
          const Text(
            UiStrings.cjBrand,
            style: TextStyle(color: CajitaColors.text, fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const Text(
            UiStrings.cjVersion,
            style: TextStyle(color: CajitaColors.secondary, fontSize: 11),
          ),
        ],
      ),
    );
    if (still) return logo;
    return Stack(
      fit: StackFit.expand,
      children: [
        logo,
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.35, end: 0),
          duration: const Duration(milliseconds: 400),
          builder: (_, v, _) => IgnorePointer(
            child: ColoredBox(color: CajitaColors.bootFlash.withValues(alpha: v)),
          ),
        ),
      ],
    );
  }
}

/// Llave antigua de perfil, en latón, con un punto naranja en el ojo (spec §8.1).
class _KeyLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final brass = Paint()
      ..color = CajitaColors.focus
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    final cy = size.height * 0.5;
    final r = size.height * 0.36;
    final cx = r + 2;
    canvas.drawCircle(Offset(cx, cy), r, brass);
    canvas.drawLine(Offset(cx + r, cy), Offset(size.width - 3, cy), brass);
    canvas.drawLine(Offset(size.width - 10, cy), Offset(size.width - 10, cy + 6), brass);
    canvas.drawLine(Offset(size.width - 4, cy), Offset(size.width - 4, cy + 5), brass);
    canvas.drawCircle(Offset(cx, cy), 2.4, Paint()..color = CajitaColors.logoDot);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HomeScreen extends StatelessWidget {
  const _HomeScreen({required this.c});

  final CajitaController c;

  @override
  Widget build(BuildContext context) {
    final opts = c.currentOptions;
    final fp = c.state.activeFingerprint;
    return Column(
      key: const ValueKey('cajita-home'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        Row(
          children: [
            for (var i = 0; i < opts.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _OptionPill(option: opts[i], focused: c.focus == i, onTap: () => c.tapOption(i))),
            ],
          ],
        ),
        const Spacer(),
        if (c.isActive)
          Row(
            key: const ValueKey('cajita-status-line'),
            children: [
              Icon(
                c.state.temporaryOpen ? Icons.hourglass_bottom : Icons.circle,
                size: 11,
                color: CajitaColors.secondary,
              ),
              const SizedBox(width: 6),
              Text(
                fp ?? '',
                style: const TextStyle(
                  color: CajitaColors.secondary,
                  fontSize: 11.5,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _MenuScreen extends StatelessWidget {
  const _MenuScreen({required this.title, required this.c, this.mono = false});

  final String title;
  final CajitaController c;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final opts = c.currentOptions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: const TextStyle(color: CajitaColors.secondary, fontSize: 11)),
        const SizedBox(height: 4),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.zero,
            itemCount: opts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 4),
            itemBuilder: (_, i) => _OptionPill(
              option: opts[i],
              focused: c.focus == i,
              mono: mono,
              onTap: () => c.tapOption(i),
            ),
          ),
        ),
        if (c.statusMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              c.statusMessage!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: CajitaColors.error, fontSize: 11),
            ),
          ),
      ],
    );
  }
}

class _MessageScreen extends StatelessWidget {
  const _MessageScreen({required this.title, required this.body, required this.c});

  final String title;
  final String body;
  final CajitaController c;

  @override
  Widget build(BuildContext context) {
    final opts = c.currentOptions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: const TextStyle(color: CajitaColors.secondary, fontSize: 11)),
        const SizedBox(height: 4),
        Expanded(
          child: SingleChildScrollView(
            child: Text(body, style: const TextStyle(color: CajitaColors.text, fontSize: 12, height: 1.3)),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 0; i < opts.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(child: _OptionPill(option: opts[i], focused: c.focus == i, onTap: () => c.tapOption(i))),
            ],
          ],
        ),
      ],
    );
  }
}

class _DeviceInfoScreen extends StatelessWidget {
  const _DeviceInfoScreen({required this.c});

  final CajitaController c;

  @override
  Widget build(BuildContext context) {
    final opts = c.currentOptions;
    return Column(
      key: const ValueKey('cajita-device-info'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Row(
          children: [
            Text(UiStrings.cjInfo, style: TextStyle(color: CajitaColors.secondary, fontSize: 11)),
            Spacer(),
            Text(UiStrings.cjVersion, style: TextStyle(color: CajitaColors.secondary, fontSize: 11)),
          ],
        ),
        const SizedBox(height: 4),
        const Expanded(
          child: SingleChildScrollView(
            child: Text(
              UiStrings.cjInfoBody,
              style: TextStyle(color: CajitaColors.text, fontSize: 11.5, height: 1.3),
            ),
          ),
        ),
        if (opts.isNotEmpty) _OptionPill(option: opts.first, focused: c.focus == 0, onTap: () => c.tapOption(0)),
      ],
    );
  }
}

class _WordsPagesScreen extends StatelessWidget {
  const _WordsPagesScreen({required this.c});

  final CajitaController c;

  @override
  Widget build(BuildContext context) {
    final start = c.wordsPage * 4;
    final words = c.seedWords;
    final opts = c.currentOptions;
    return Column(
      key: ValueKey('cajita-words-page-${c.wordsPage}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              UiStrings.cjWordsRange(start + 1, start + 4),
              style: const TextStyle(color: CajitaColors.secondary, fontSize: 11),
            ),
            const Spacer(),
            Text('${c.wordsPage + 1}/3', style: const TextStyle(color: CajitaColors.secondary, fontSize: 11)),
          ],
        ),
        const SizedBox(height: 4),
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < 4 && start + i < words.length; i++)
                      Row(
                        children: [
                          SizedBox(
                            width: 20,
                            child: Text(
                              '${start + i + 1}',
                              style: const TextStyle(color: CajitaColors.secondary, fontSize: 11, fontFamily: 'monospace'),
                            ),
                          ),
                          Text(
                            words[start + i],
                            style: const TextStyle(
                              color: CajitaColors.text,
                              fontSize: 12.5,
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < opts.length; i++) ...[
                      if (i > 0) const SizedBox(height: 6),
                      _OptionPill(option: opts[i], focused: c.focus == i, compact: true, onTap: () => c.tapOption(i)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VerifyWordScreen extends StatelessWidget {
  const _VerifyWordScreen({required this.c});

  final CajitaController c;

  @override
  Widget build(BuildContext context) {
    final opts = c.currentOptions;
    final focusedOpt = (c.focus >= 0 && c.focus < opts.length) ? opts[c.focus] : null;
    final idx = c.verifyTargetIndex;
    final words = c.seedWords;
    return Column(
      key: ValueKey('cajita-verify-${c.verifyRound}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          UiStrings.cjConfirmWord(idx + 1),
          style: const TextStyle(color: CajitaColors.secondary, fontSize: 11),
        ),
        const SizedBox(height: 4),
        if (idx > 0 && idx - 1 < words.length)
          Text(
            '$idx  ${words[idx - 1]}',
            style: const TextStyle(color: CajitaColors.secondary, fontSize: 11.5, fontFamily: 'monospace'),
          ),
        const SizedBox(height: 4),
        if (focusedOpt != null)
          _OptionPill(
            option: CajitaOption(focusedOpt.id, '${idx + 1}  ${focusedOpt.label}'),
            focused: true,
            mono: true,
            onTap: () => c.tapOption(c.focus),
          ),
        const SizedBox(height: 4),
        if (idx + 1 < words.length)
          Text(
            '${idx + 2}  ${words[idx + 1]}',
            style: const TextStyle(color: CajitaColors.secondary, fontSize: 11.5, fontFamily: 'monospace'),
          ),
      ],
    );
  }
}

class _PassphraseEntryScreen extends StatelessWidget {
  const _PassphraseEntryScreen({required this.c});

  final CajitaController c;

  static const _rows = [
    ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i'],
    ['j', 'k', 'l', 'm', 'n', 'o', 'p', 'q', 'r'],
    ['s', 't', 'u', 'v', 'w', 'x', 'y', 'z', '⌫'],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('cajita-passphrase-entry'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(UiStrings.cjPassphraseWrite, style: TextStyle(color: CajitaColors.secondary, fontSize: 10.5)),
            ),
            GestureDetector(
              key: const ValueKey('cajita-passphrase-ok'),
              onTap: c.submitPassphrase,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: CajitaColors.focus, borderRadius: BorderRadius.circular(4)),
                child: const Text('✓', style: TextStyle(color: CajitaColors.focusInk, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: CajitaColors.button, borderRadius: BorderRadius.circular(4)),
          child: Text(
            '${c.passphraseDraft}|',
            style: const TextStyle(color: CajitaColors.text, fontSize: 12, fontFamily: 'monospace'),
          ),
        ),
        if (c.passphraseError != null)
          Text(
            c.passphraseError!,
            style: const TextStyle(color: CajitaColors.error, fontSize: 10.5),
          ),
        const Spacer(),
        for (final row in _rows)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final k in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: GestureDetector(
                        key: ValueKey('cajita-pk-$k'),
                        onTap: () => k == '⌫' ? c.backspacePassphrase() : c.typePassphraseChar(k),
                        child: Container(
                          height: 20,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: CajitaColors.button, borderRadius: BorderRadius.circular(3)),
                          child: Text(
                            k,
                            style: const TextStyle(color: CajitaColors.text, fontSize: 11, fontFamily: 'monospace'),
                          ),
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

class _PassphraseConfirmScreen extends StatelessWidget {
  const _PassphraseConfirmScreen({required this.c});

  final CajitaController c;

  @override
  Widget build(BuildContext context) {
    final opts = c.currentOptions;
    return Column(
      key: const ValueKey('cajita-passphrase-confirm'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(UiStrings.cjPassphraseConfirm, style: TextStyle(color: CajitaColors.secondary, fontSize: 11)),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(color: CajitaColors.button, borderRadius: BorderRadius.circular(4)),
          child: Text(
            c.passphraseDraft,
            textAlign: TextAlign.center,
            style: const TextStyle(color: CajitaColors.text, fontSize: 13, fontFamily: 'monospace', fontWeight: FontWeight.w600),
          ),
        ),
        const Spacer(),
        Row(
          children: [
            for (var i = 0; i < opts.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _OptionPill(option: opts[i], focused: c.focus == i, onTap: () => c.tapOption(i))),
            ],
          ],
        ),
      ],
    );
  }
}

class _PinScreen extends StatelessWidget {
  const _PinScreen({required this.title, required this.c});

  final String title;
  final CajitaController c;

  static const _rows = [
    [1, 2, 3, 4, 5],
    [6, 7, 8, 9, 0],
  ];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('cajita-pin-tap'),
      behavior: HitTestBehavior.opaque,
      onTap: c.tapPinDot,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: const TextStyle(color: CajitaColors.secondary, fontSize: 10.5)),
              ),
              GestureDetector(
                key: const ValueKey('cajita-pin-back'),
                onTap: c.backspacePin,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  child: Text('⌫', style: TextStyle(color: CajitaColors.secondary, fontSize: 12)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 6; i++)
                Container(
                  width: 11,
                  height: 11,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < c.pinDots ? CajitaColors.focus : Colors.transparent,
                    border: Border.all(
                      color: i < c.pinDots ? CajitaColors.focus : CajitaColors.secondary,
                      width: 1.5,
                    ),
                  ),
                ),
            ],
          ),
          const Spacer(),
          for (final row in _rows)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Row(
                children: [
                  for (final d in row)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: GestureDetector(
                          key: ValueKey('cajita-pin-digit-$d'),
                          onTap: () => c.tapPinDigit(d),
                          child: Container(
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: CajitaColors.button,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '$d',
                              style: const TextStyle(
                                color: CajitaColors.text,
                                fontSize: 12.5,
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _WordKeyboardScreen extends StatelessWidget {
  const _WordKeyboardScreen({required this.c});

  final CajitaController c;

  static const _rowRanges = [(0, 10), (10, 19), (19, 27)];

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('cajita-word-keyboard'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(UiStrings.cjWriteWord(c.wordNumber), style: const TextStyle(color: CajitaColors.secondary, fontSize: 10.5)),
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: CajitaColors.button, borderRadius: BorderRadius.circular(4)),
          child: Text(
            '${c.wordPrefix}|',
            style: const TextStyle(color: CajitaColors.focus, fontSize: 12, fontFamily: 'monospace'),
          ),
        ),
        const Spacer(),
        for (final (from, to) in _rowRanges)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              children: [
                for (var idx = from; idx < to; idx++)
                  Expanded(
                    child: Container(
                      height: 20,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.focus == idx ? CajitaColors.focus : CajitaColors.bg,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        CajitaController.keyboardKeys[idx].toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          fontWeight: c.focus == idx ? FontWeight.w700 : FontWeight.w500,
                          color: c.focus == idx
                              ? CajitaColors.focusInk
                              : c.isKeyboardKeyEnabled(idx)
                              ? CajitaColors.text
                              : CajitaColors.disabled,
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

class _VerifyAddressScreen extends StatelessWidget {
  const _VerifyAddressScreen({required this.c});

  final CajitaController c;

  @override
  Widget build(BuildContext context) {
    final opts = c.currentOptions;
    final addr = c.pendingAddress ?? '';
    return Column(
      key: const ValueKey('cajita-verify-address'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(UiStrings.cjCheckAddress, style: TextStyle(color: CajitaColors.secondary, fontSize: 11)),
        const SizedBox(height: 4),
        Expanded(
          child: SingleChildScrollView(
            child: AddressText(
              addr,
              color: CajitaColors.secondary,
              highlight: CajitaColors.text,
              highlightMiddle: true,
              highlightBg: CajitaColors.button,
              fontSize: 11.5,
              textAlign: TextAlign.left,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 0; i < opts.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _OptionPill(option: opts[i], focused: c.focus == i, onTap: () => c.tapOption(i))),
            ],
          ],
        ),
      ],
    );
  }
}

class _SignOutputScreen extends StatelessWidget {
  const _SignOutputScreen({required this.c});

  final CajitaController c;

  @override
  Widget build(BuildContext context) {
    final req = c.pendingSign;
    final opts = c.currentOptions;
    return Column(
      key: const ValueKey('cajita-sign-output'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                req == null ? '' : UiStrings.cjSendingTo(req.amountSats),
                style: const TextStyle(color: CajitaColors.secondary, fontSize: 11),
              ),
            ),
            const Text(
              UiStrings.cjSignOutputCount,
              key: ValueKey('cajita-sign-output-count'),
              style: TextStyle(color: CajitaColors.secondary, fontSize: 10.5, fontFamily: 'monospace'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Expanded(
          child: SingleChildScrollView(
            child: AddressText(
              req?.toAddress ?? '',
              color: CajitaColors.secondary,
              highlight: CajitaColors.text,
              highlightMiddle: true,
              highlightBg: CajitaColors.button,
              fontSize: 11.5,
              textAlign: TextAlign.left,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 0; i < opts.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _OptionPill(option: opts[i], focused: c.focus == i, onTap: () => c.tapOption(i))),
            ],
          ],
        ),
      ],
    );
  }
}

class _SignConfirmScreen extends StatelessWidget {
  const _SignConfirmScreen({required this.c});

  final CajitaController c;

  @override
  Widget build(BuildContext context) {
    final req = c.pendingSign;
    final opts = c.currentOptions;
    return Column(
      key: const ValueKey('cajita-sign-confirm'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(UiStrings.cjSignPayment, style: TextStyle(color: CajitaColors.secondary, fontSize: 11)),
        const Spacer(),
        Text(
          req == null ? '' : UiStrings.cjFeeSats(req.feeSats),
          textAlign: TextAlign.center,
          style: const TextStyle(color: CajitaColors.text, fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const Spacer(),
        Row(
          children: [
            for (var i = 0; i < opts.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _OptionPill(option: opts[i], focused: c.focus == i, onTap: () => c.tapOption(i))),
            ],
          ],
        ),
      ],
    );
  }
}

class _WarningConfirmScreen extends StatelessWidget {
  const _WarningConfirmScreen({super.key, required this.body, required this.c});

  final String body;
  final CajitaController c;

  @override
  Widget build(BuildContext context) {
    final opts = c.currentOptions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded, color: CajitaColors.error, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(body, style: const TextStyle(color: CajitaColors.error, fontSize: 11.5, height: 1.25)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 0; i < opts.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _OptionPill(option: opts[i], focused: c.focus == i, onTap: () => c.tapOption(i))),
            ],
          ],
        ),
      ],
    );
  }
}

class _ResetNumberScreen extends StatelessWidget {
  const _ResetNumberScreen({required this.c});

  final CajitaController c;

  @override
  Widget build(BuildContext context) {
    final spaced = c.resetCode.split('').join(' ');
    return Column(
      key: const ValueKey('cajita-reset-number'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          UiStrings.cjResetConfirmCode(spaced),
          style: const TextStyle(color: CajitaColors.error, fontSize: 11, fontFamily: 'monospace'),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 6; i++)
              Container(
                width: 18,
                height: 20,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: CajitaColors.button, borderRadius: BorderRadius.circular(3)),
                child: Text(
                  i < c.resetEntered.length ? c.resetEntered[i] : '_',
                  style: const TextStyle(color: CajitaColors.focus, fontSize: 12, fontFamily: 'monospace'),
                ),
              ),
          ],
        ),
        const Spacer(),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 3,
          runSpacing: 3,
          children: [
            for (var d = 0; d <= 9; d++)
              GestureDetector(
                key: ValueKey('cajita-reset-digit-$d'),
                onTap: () => c.tapResetDigit('$d'),
                child: Container(
                  width: 36,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: CajitaColors.button, borderRadius: BorderRadius.circular(3)),
                  child: Text('$d', style: const TextStyle(color: CajitaColors.text, fontSize: 11.5, fontFamily: 'monospace')),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _OptionPill extends StatelessWidget {
  const _OptionPill({
    required this.option,
    required this.focused,
    required this.onTap,
    this.mono = false,
    this.compact = false,
  });

  final CajitaOption option;
  final bool focused;
  final VoidCallback onTap;
  final bool mono;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final bg = option.disabled
        ? CajitaColors.bg
        : focused
        ? CajitaColors.focus
        : CajitaColors.button;
    final fg = option.disabled
        ? CajitaColors.disabled
        : focused
        ? CajitaColors.focusInk
        : option.isOk
        ? CajitaColors.ok
        : option.isCancel
        ? CajitaColors.error
        : CajitaColors.text;
    return GestureDetector(
      key: ValueKey('cajita-opt-${option.id}'),
      onTap: option.disabled ? null : onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 8, vertical: compact ? 5 : 6),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5)),
        alignment: Alignment.center,
        child: Text(
          option.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: fg,
            fontSize: compact ? 11 : 12,
            fontFamily: mono ? 'monospace' : null,
            fontWeight: focused ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// Referencia compacta (chapa o papel) sobre la cajita en el cajón inferior para no dejar al jugador a ciegas.
class _RefPill extends StatelessWidget {
  const _RefPill({super.key, required this.icon, required this.text, this.onTap});

  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF23201B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CajitaColors.contacts.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: CajitaColors.focus),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: CajitaColors.focus,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return child;
    return GestureDetector(onTap: onTap, child: child);
  }
}

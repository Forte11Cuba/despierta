// Piezas de las mensajerías del capítulo 7 (script.md §6, §7.4 y §2.16): Contactos y la ficha de un
// contacto, la pantalla de llamada con subtítulos, el menú de bloquear, el anzuelo en el avatar, la
// marca de reenviado y la captura de pantalla de una app.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../engine/model.dart';
import '../../engine/story_engine.dart';
import '../app_icons.dart';
import '../theme.dart';
import '../ui_strings.dart';
import 'barter_chat_view.dart' show SignAvatar;

/// Avatar de un contacto por su nombre: su seña, el icono de una app o el genérico; con el anzuelo
/// si un minijuego lo marcó.
class ContactAvatar extends StatelessWidget {
  const ContactAvatar({super.key, required this.engine, required this.name, required this.size, this.dark = false});

  final StoryEngine engine;
  final String name;
  final double size;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final icon = engine.iconOf(name);
    final generic = CircleAvatar(
      radius: size / 2,
      backgroundColor: dark ? DColors.susBubble : const Color(0xFFE2E2E2),
      child: Icon(Icons.person, size: size * 0.55, color: dark ? DColors.susMuted : const Color(0xFF8A8A8A)),
    );
    final avatar = icon != null
        ? ClipOval(child: AppIcon(icon, size: size))
        : SignAvatar(sign: engine.signOf(name), size: size, fallback: generic);
    return withHook(avatar, hooked: engine.isHooked(name), size: size);
  }
}

/// El anzuelo pequeño en la esquina de un avatar (script.md §2.16).
Widget withHook(Widget avatar, {required bool hooked, required double size}) {
  if (!hooked) return avatar;
  final s = (size * 0.46).clamp(14.0, 22.0);
  return Stack(
    clipBehavior: Clip.none,
    children: [
      avatar,
      Positioned(
        right: -2,
        bottom: -2,
        child: Container(
          key: const ValueKey('hook-badge'),
          width: s,
          height: s,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF30363C), width: 1),
          ),
          child: Semantics(
            label: UiStrings.hookMark,
            child: CustomPaint(painter: HookPainter()),
          ),
        ),
      ),
    ],
  );
}

/// Un anzuelo de trazo fino (dibujo del motor).
class HookPainter extends CustomPainter {
  HookPainter({this.color = const Color(0xFF30363C)});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.09
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(w * 0.58, w * 0.18)
      ..lineTo(w * 0.58, w * 0.62)
      ..arcToPoint(Offset(w * 0.28, w * 0.62), radius: Radius.circular(w * 0.15))
      ..lineTo(w * 0.28, w * 0.5);
    canvas.drawPath(path, p);
    canvas.drawLine(Offset(w * 0.28, w * 0.5), Offset(w * 0.36, w * 0.58), p);
    canvas.drawCircle(Offset(w * 0.58, w * 0.16), w * 0.05, p);
  }

  @override
  bool shouldRepaint(HookPainter old) => old.color != color;
}

/// **Contactos** de una mensajería: los vecinos y las personas con chat. Tocar uno abre su ficha.
class ContactsView extends StatelessWidget {
  const ContactsView({super.key, required this.engine, required this.app, required this.bar, required this.barText});

  final StoryEngine engine;
  final String app;
  final Color bar, barText;

  @override
  Widget build(BuildContext context) {
    final e = engine;
    final sheet = e.contactSheet;
    if (sheet != null) return _ContactSheet(engine: e, name: sheet, bar: bar, barText: barText);
    final names = e.contactsOf(app);
    return Material(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: bar,
            padding: const EdgeInsets.fromLTRB(4, 6, 14, 6),
            child: Row(
              children: [
                IconButton(
                  key: const ValueKey('contacts-back'),
                  tooltip: UiStrings.back,
                  icon: Icon(Icons.arrow_back, color: barText),
                  onPressed: () => e.showContacts(false),
                ),
                Text(
                  UiStrings.contacts,
                  style: TextStyle(color: barText, fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final n in names)
                  ListTile(
                    key: ValueKey('contact-$n'),
                    leading: ContactAvatar(engine: e, name: n, size: 40),
                    title: Text(n, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: e.numberOf(n) == null ? null : Text(e.numberOf(n)!),
                    onTap: () => e.showContact(n),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactSheet extends StatelessWidget {
  const _ContactSheet({required this.engine, required this.name, required this.bar, required this.barText});

  final StoryEngine engine;
  final String name;
  final Color bar, barText;

  @override
  Widget build(BuildContext context) {
    final e = engine;
    final number = e.numberOf(name);
    final guideCall = e.awaits(AwaitKind.call) && e.pendingAwait!.value == name;
    return Material(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: bar,
            padding: const EdgeInsets.fromLTRB(4, 6, 14, 6),
            alignment: Alignment.centerLeft,
            child: IconButton(
              key: const ValueKey('contact-back'),
              tooltip: UiStrings.back,
              icon: Icon(Icons.arrow_back, color: barText),
              onPressed: () => e.showContact(null),
            ),
          ),
          const SizedBox(height: 28),
          Center(
            child: ContactAvatar(engine: e, name: name, size: 96),
          ),
          const SizedBox(height: 14),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          if (number != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                number,
                textAlign: TextAlign.center,
                style: const TextStyle(color: DColors.tvtMuted),
              ),
            ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _RoundAction(
                key: const ValueKey('contact-message'),
                icon: Icons.chat_bubble_outline,
                label: UiStrings.message,
                onTap: () => e.openContactChat(name),
              ),
              const SizedBox(width: 36),
              _RoundAction(
                key: const ValueKey('contact-call'),
                icon: Icons.call,
                label: UiStrings.call,
                guide: guideCall,
                onTap: () => callOrSay(context, e, name),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// **Llamar**: la llamada, si la historia la espera; si no, un aviso breve.
void callOrSay(BuildContext context, StoryEngine e, String name) {
  if (e.startCall(name)) return;
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text(UiStrings.callNow), duration: Duration(milliseconds: 2500)));
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({super.key, required this.icon, required this.label, required this.onTap, this.guide = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool guide;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(40),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: DColors.tvtRed,
                  shape: BoxShape.circle,
                  border: guide ? Border.all(color: DColors.orange, width: 3) : null,
                ),
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

/// La pantalla de llamada (script.md §7.4): avatar, nombre, número, el tiempo que corre, los
/// subtítulos y **Colgar**. Sin audio. Los subtítulos avanzan con toques (el toque llega al teléfono).
class CallScreen extends StatefulWidget {
  const CallScreen({super.key, required this.engine});

  final StoryEngine engine;

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  int _seconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.engine;
    final name = e.callWith ?? '';
    final number = e.numberOf(name);
    final sub = e.callSubtitle;
    final canHang = e.awaits(AwaitKind.hangUp);
    final mm = '${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')}';
    return ColoredBox(
      key: const ValueKey('call-screen'),
      color: const Color(0xFF1E2226),
      // En pantallas bajas o con letra grande (avatar, nombre, número y subtítulo largo), el avatar se
      // encoge y, si aun así no cabe, la pantalla se desliza en vez de desbordarse.
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final short = box.maxHeight < 600;
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: IntrinsicHeight(child: _callColumn(e, name, number, sub, canHang, mm, short)),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _callColumn(
    StoryEngine e,
    String name,
    String? number,
    ({String text, bool player})? sub,
    bool canHang,
    String mm,
    bool short,
  ) {
    return Column(
      children: [
        SizedBox(height: short ? 16 : 36),
        ContactAvatar(engine: e, name: name, size: short ? 72 : 96, dark: true),
        const SizedBox(height: 14),
        Text(
          name,
          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w600),
        ),
        if (number != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(number, style: const TextStyle(color: Color(0xFFB0B6BB))),
          ),
        const SizedBox(height: 6),
        Text(
          mm,
          key: const ValueKey('call-time'),
          style: const TextStyle(color: Color(0xFFB0B6BB)),
        ),
        const Spacer(),
        if (sub != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              key: const ValueKey('call-subtitle'),
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: sub.player ? const Color(0xFF3A4046) : const Color(0xCC000000),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                sub.text,
                textAlign: sub.player ? TextAlign.right : TextAlign.left,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.5,
                  height: 1.3,
                  fontStyle: sub.player ? FontStyle.italic : FontStyle.normal,
                ),
              ),
            ),
          ),
        const SizedBox(height: 26),
        Semantics(
          button: true,
          label: UiStrings.hangUp,
          excludeSemantics: true,
          child: GestureDetector(
            key: const ValueKey('call-hang-up'),
            onTap: canHang ? () => e.hangUp(seconds: _seconds) : null,
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: canHang ? const Color(0xFFD23C3C) : const Color(0xFF6B3A3A),
                shape: BoxShape.circle,
                border: canHang ? Border.all(color: DColors.orange, width: 3) : null,
              ),
              child: const Icon(Icons.call_end, color: Colors.white, size: 32),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(UiStrings.hangUp, style: TextStyle(color: Color(0xFFB0B6BB))),
        SizedBox(height: short ? 16 : 28),
      ],
    );
  }
}

/// Tres puntos → **Bloquear** → confirmación (script.md §6).
Future<void> confirmBlock(BuildContext context, StoryEngine e, Conversation c) async {
  final name = e.conversationTitle(c);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const ValueKey('block-dialog'),
      content: Text(UiStrings.blockAsk(name)),
      actions: [
        TextButton(
          key: const ValueKey('block-cancel'),
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text(UiStrings.cancel),
        ),
        TextButton(
          key: const ValueKey('block-confirm'),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text(UiStrings.blockMenu, style: TextStyle(color: DColors.tvtRed)),
        ),
      ],
    ),
  );
  if (ok == true) e.blockChat(c.key);
}

/// "Reenviado", con el avatar y el nombre de quien lo escribió primero.
class ForwardedHeader extends StatelessWidget {
  const ForwardedHeader({super.key, required this.engine, required this.forwarded});

  final StoryEngine engine;
  final ForwardedSpec forwarded;

  @override
  Widget build(BuildContext context) {
    final a = forwarded.avatar;
    // `avatar`: un icono de app o el nombre de un contacto.
    final Widget avatar = a == null
        ? const Icon(Icons.person, size: 18, color: Color(0xFF8A8A8A))
        : engine.state.phone.signs.containsKey(a) || engine.state.phone.icons.containsKey(a)
        ? ContactAvatar(engine: engine, name: a, size: 20)
        : ClipOval(child: AppIcon(a, size: 20));
    return Padding(
      key: const ValueKey('forwarded'),
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shortcut, size: 15, color: DColors.tvtMuted),
              SizedBox(width: 3),
              Text(
                UiStrings.forwarded,
                style: TextStyle(color: DColors.tvtMuted, fontSize: 12.5, fontStyle: FontStyle.italic),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              withHook(avatar, hooked: engine.isHooked(forwarded.from), size: 20),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  forwarded.from,
                  style: const TextStyle(color: Color(0xFF1565C0), fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// La captura de pantalla de una app (script.md §7.4): en el capítulo 7, el inicio de Naranjita con
/// el saldo a la vista. La dibuja el motor.
class AppScreenshot extends StatelessWidget {
  const AppScreenshot({super.key, required this.shot, this.width = 150});

  final ScreenshotSpec shot;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${UiStrings.screenshotOf} · ${UiStrings.appNames[shot.app] ?? ''}',
      excludeSemantics: true,
      child: Container(
        key: ValueKey('screenshot-${shot.app}'),
        width: width,
        height: width * 1.55,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF6EC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFD9D2C8)),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Row(
              children: [
                AppIcon(shot.app, size: 18),
                const SizedBox(width: 5),
                Text(
                  UiStrings.appNames[shot.app] ?? '',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF5A4A3A)),
                ),
              ],
            ),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                UiStrings.sats(shot.sats),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF2A2420)),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                for (final c in const [Color(0xFFF7931A), Color(0xFFE2D8CC)])
                  Expanded(
                    child: Container(
                      height: 14,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(7)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

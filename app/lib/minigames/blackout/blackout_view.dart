// Interfaz de "La cuadra a oscuras" (script.md §12.10), plano "escena": la viñeta de la cuadra
// casi a oscuras y una linterna (círculo de luz blanca fría, nunca naranja: un degradado radial en
// un CustomPainter, sin desenfoque ni shaders) que sigue al dedo. Tocar un sitio lo activa. Las
// luces (`lights`) brillan solas, crema o blanco frío. Arriba a la izquierda, las fichas; abajo,
// la jaba. Los pagos sin conexión suben el teléfono con Marañón; la entrega usa la mini viñeta de
// las manos. Con animaciones reducidas, la máscara se aclara y los sitios llevan contorno. La
// imagen se toma como 9:16 (las del juego son 720 × 1280). 360×640 dp.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../bitcoin_apps/maranon/maranon_app.dart' show TokenList;
import '../../bitcoin_apps/maranon/maranon_state.dart' show fakeCashuToken;
import '../../bitcoin_apps/maranon/voucher_view.dart';
import '../../bitcoin_apps/naranjita/address_view.dart' show QrView;
import '../../engine/model.dart';
import '../../phone/app_icons.dart';
import '../../phone/comic_view.dart' show SceneImage, ThoughtCloud;
import '../../phone/ui_strings.dart';
import '../ledger/ledger_game.dart' show LedgerSay;
import '../table/table_stage.dart';
import 'blackout_game.dart';

const blackoutHintDelay = Duration(seconds: 15);

class BlackoutView extends StatefulWidget {
  const BlackoutView({
    super.key,
    required this.spec,
    required this.text,
    required this.tokens,
    required this.onComplete,
    this.paper = const {},
    this.mintName = '',
    this.mintUrl = 'https://mint.invalid',
    this.battery,
    this.folder = '',
    this.gender = 'n',
    this.voucher,
  });

  final BlackoutSpec spec;
  final String Function(GText) text;

  /// Fichas del teléfono al empezar (se retoma al principio con las mismas, script.md §12.10).
  final List<int> tokens;
  final Set<String> paper;
  final String mintName;
  final String mintUrl;
  final int? battery;
  final String folder;
  final String gender;

  /// Cómo se dibuja un vale (su token falso y su cifra).
  final VoucherDrawing? Function(String id)? voucher;

  /// Fin: las fichas y los vales en papel con los que acaba.
  final void Function(List<int> tokens, Set<String> paper) onComplete;

  @override
  State<BlackoutView> createState() => _BlackoutViewState();
}

class _BlackoutViewState extends State<BlackoutView> {
  late final BlackoutGame game = BlackoutGame(widget.spec, tokens: widget.tokens, paper: widget.paper);
  Offset _torch = const Offset(0.5, 0.6);
  Timer? _hintTimer;
  int? _hint;
  bool _sent = false;

  /// El teléfono del pago: 0, el inicio de Marañón; 1, Enviar (Fichas o Lightning); 2, Enviar ›
  /// Fichas. Vuelve a 0 en cada pago ([_sendFor]: la parada y el paso).
  int _sendStep = 0;
  Object? _sendFor;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  String t(GText g) => widget.text(g);
  String label(String k) => widget.spec.labels[k] == null ? '' : t(widget.spec.labels[k]!);
  String name(String id) => id == 'tu' ? '' : widget.spec.spots.where((s) => s.id == id).firstOrNull?.name ?? '';

  void _arm() {
    _hintTimer?.cancel();
    _hintTimer = Timer(blackoutHintDelay, () {
      if (!mounted || widget.spec.hints.isEmpty) return;
      setState(() => _hint = _hint == null ? 0 : math.min(_hint! + 1, widget.spec.hints.length - 1));
      _arm();
    });
  }

  void _do(void Function() f) {
    setState(() {
      f();
      _hint = null;
    });
    _arm();
    if (game.finished && !_sent) {
      _sent = true;
      widget.onComplete(List.of(game.tokens), Set.of(game.paper));
    }
  }

  bool get _overlay => game.talk.isNotEmpty || game.spot != null;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return ColoredBox(
      color: Colors.black,
      child: LayoutBuilder(
        builder: (context, box) {
          // La imagen, 9:16, entera y centrada.
          var w = box.maxWidth, h = w * 16 / 9;
          if (h > box.maxHeight) {
            h = box.maxHeight;
            w = h * 9 / 16;
          }
          final area = Rect.fromLTWH((box.maxWidth - w) / 2, (box.maxHeight - h) / 2, w, h);
          return Stack(
            children: [
              Positioned.fromRect(
                rect: area,
                child: GestureDetector(
                  key: const ValueKey('blackout-scene'),
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: (d) => setState(
                    () => _torch = Offset(
                      (d.localPosition.dx / w).clamp(0.0, 1.0),
                      (d.localPosition.dy / h).clamp(0.0, 1.0),
                    ),
                  ),
                  onTapUp: (d) {
                    final p = Offset(d.localPosition.dx / w, d.localPosition.dy / h);
                    if (_overlay) {
                      _do(game.tap);
                    } else {
                      _do(() {
                        _torch = p;
                        game.touch(p.dx, p.dy);
                      });
                    }
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      SceneImage(widget.spec.background, folder: widget.folder),
                      RepaintBoundary(
                        child: CustomPaint(
                          painter: _NightPainter(
                            torch: _torch,
                            radius: widget.spec.torch,
                            lights: widget.spec.lights,
                            spots: widget.spec.spots,
                            reduce: reduce,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Fichas y batería, arriba a la izquierda.
              Positioned(
                left: 8,
                top: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xAA000000), borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    '${label('balance')}: ${UiStrings.sats(game.balance)}'
                    '${widget.battery == null ? '' : ' · ${UiStrings.battery(widget.battery!)}'}',
                    key: ValueKey('bo-balance-${game.balance}'),
                    style: const TextStyle(color: Color(0xFFDDE3EA), fontSize: 12.5),
                  ),
                ),
              ),
              if (widget.spec.hints.isNotEmpty)
                Positioned(
                  right: 0,
                  top: 0,
                  child: IconButton(
                    key: const ValueKey('bo-hint'),
                    tooltip: UiStrings.hintButton,
                    icon: const Icon(Icons.help_outline, color: Colors.white70),
                    onPressed: () =>
                        setState(() => _hint = _hint == null ? 0 : (_hint! + 1) % widget.spec.hints.length),
                  ),
                ),
              // La jaba.
              Positioned(left: 0, right: 0, bottom: 0, child: _bag()),
              ..._overlays(context),
              // Nada a la vista: la linterna busca (marca para los tests).
              if (!_overlay) const SizedBox.shrink(key: ValueKey('bo-idle')),
            ],
          );
        },
      ),
    );
  }

  Widget _bag() => Container(
    key: const ValueKey('bo-bag'),
    height: 52,
    color: const Color(0xCC111417),
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Row(
      children: [
        Text(label('bag'), style: const TextStyle(color: Color(0xFFB8C0C8), fontSize: 13)),
        const SizedBox(width: 10),
        for (final item in game.bag) ...[
          KitObject(item, key: ValueKey('bo-bag-$item'), width: 38),
          const SizedBox(width: 6),
        ],
        for (final v in game.paper)
          if (widget.voucher?.call(v) case final d?) ...[
            SizedBox(
              width: 36,
              child: VoucherPaper(key: ValueKey('bo-bag-$v'), voucher: d, width: 36),
            ),
            const SizedBox(width: 6),
          ],
      ],
    ),
  );

  List<Widget> _overlays(BuildContext context) {
    final out = <Widget>[];
    Widget bubble(LedgerSay s, {Key? key}) => s.name == 'tu'
        ? ThoughtCloud(t(s.text), key: key, tapHint: true)
        : TableBubble(key: key, name: name(s.name), text: t(s.text));
    Widget top(Widget child) => Positioned(left: 12, right: 12, top: 34, child: IgnorePointer(child: child));

    if (game.talk.isNotEmpty) {
      out.add(top(bubble(game.talk.first, key: const ValueKey('bo-talk'))));
      return out;
    }
    final s = game.current;
    if (s == null) {
      if (_hint != null) {
        out.add(top(TableBubble(key: const ValueKey('bo-hint-text'), text: t(widget.spec.hints[_hint!]))));
      }
      return out;
    }
    if (game.reply != null) {
      out.add(top(bubble(game.reply!, key: const ValueKey('bo-reply'))));
      return out;
    }
    switch (s.kind) {
      case BlackoutStepKind.say:
        out.add(top(bubble(s.say!, key: const ValueKey('bo-say'))));
      case BlackoutStepKind.think:
        out.add(top(ThoughtCloud(t(s.text!), tapHint: true)));
      case BlackoutStepKind.show:
        out.add(
          Positioned(
            left: 40,
            right: 40,
            top: 60,
            child: IgnorePointer(
              child: _OtherPhone(step: s, note: s.note == null ? null : t(s.note!)),
            ),
          ),
        );
      case BlackoutStepKind.choice:
        out.add(
          Positioned(
            left: 12,
            right: 12,
            bottom: 60,
            child: Column(
              children: [
                for (var i = 0; i < s.options.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: TableButton(
                      t(s.options[i].text),
                      key: ValueKey('bo-option-$i'),
                      onPressed: () => _do(() => game.choose(i)),
                    ),
                  ),
              ],
            ),
          ),
        );
      case BlackoutStepKind.pay:
        out.add(Positioned(left: 16, right: 16, bottom: 60, child: _payPanel(s)));
      case BlackoutStepKind.receive:
        out.add(Positioned(left: 16, right: 16, bottom: 60, child: _receivePanel(s)));
    }
    return out;
  }

  /// Marañón en el teléfono del jugador, sin datos: **Enviar** › **Fichas** (Lightning, en gris:
  /// "Sin conexión") › el importe, "Sin conexión. Solo puedes dar fichas que ya tienes.", tus fichas
  /// con las que sugiere Marañón marcadas, "No tienes fichas para N exactos. Puedes dar M." si no
  /// suman justo, y **Dar M** (también con el importe exacto). Debajo, siempre, el aviso.
  Widget _payPanel(BlackoutStep s) {
    // Cada pago empieza en el inicio de Marañón.
    final key = (game.spot?.id, game.step);
    if (_sendFor != key) {
      _sendFor = key;
      _sendStep = 0;
    }
    const white = TextStyle(color: Colors.white, height: 1.35);
    final give = s.give ?? s.amount;
    final panel = switch (game.payPhase) {
      PayPhase.phone when _sendStep == 0 => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppIcon('maranon', size: 26),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${UiStrings.sats(game.balance)} · ${UiStrings.mrInTokens}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(child: TableButton(UiStrings.mrReceive, primary: false, onPressed: null)),
              const SizedBox(width: 8),
              Expanded(
                child: TableButton(
                  UiStrings.mrSend,
                  key: const ValueKey('bo-send'),
                  onPressed: () => setState(() => _sendStep = 1),
                ),
              ),
            ],
          ),
        ],
      ),
      PayPhase.phone when _sendStep == 1 => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            UiStrings.mrSend,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TableButton(
            UiStrings.mrViaTokens,
            key: const ValueKey('bo-send-tokens'),
            onPressed: () => setState(() => _sendStep = 2),
          ),
          const SizedBox(height: 8),
          const TableButton(
            '${UiStrings.mrViaLightning} · ${UiStrings.mrNoConnection}',
            key: ValueKey('bo-send-ln'),
            primary: false,
            onPressed: null,
          ),
        ],
      ),
      PayPhase.phone => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppIcon('maranon', size: 26),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  UiStrings.mrSendTokensTitle(s.amount),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(UiStrings.mrOfflineOnlyOwn, key: ValueKey('bo-offline-only-own'), style: white),
          const SizedBox(height: 4),
          TokenList(key: const ValueKey('bo-tokens'), tokens: game.tokens, marked: s.tokens, color: Colors.white70),
          if (s.give != null) ...[
            const SizedBox(height: 6),
            Text(UiStrings.mrNoExact(s.amount, s.give!), key: const ValueKey('bo-no-exact'), style: white),
          ],
          if (s.text != null) ...[const SizedBox(height: 6), ThoughtCloud(t(s.text!))],
          const SizedBox(height: 8),
          TableButton(
            '${label('give')} ${UiStrings.groupThousands(give)}',
            key: const ValueKey('bo-give'),
            onPressed: () => _do(game.pass),
          ),
          const SizedBox(height: 6),
          const Text(
            UiStrings.mrOfflineWarning,
            key: ValueKey('bo-offline-warning'),
            style: TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.35),
          ),
        ],
      ),
      PayPhase.qr => Center(
        child: ColoredBox(
          key: const ValueKey('bo-qr'),
          color: Colors.white,
          child: QrView(fakeCashuToken('pay-${game.spot?.id}', widget.mintUrl, s.amount, tokens: s.tokens), size: 200),
        ),
      ),
      PayPhase.handover => _handover(give: true, gets: s.gets),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xF01B1E21), borderRadius: BorderRadius.circular(16)),
      child: panel,
    );
  }

  Widget _receivePanel(BlackoutStep s) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: const Color(0xF01B1E21), borderRadius: BorderRadius.circular(16)),
    child: game.payPhase == PayPhase.phone
        ? _handover(give: false, gets: s.gets, voucher: s.voucher)
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppIcon('maranon', size: 26),
              const SizedBox(height: 6),
              Text(
                s.tokens.isEmpty ? '' : '+ ${UiStrings.sats(s.tokens.fold(0, (a, b) => a + b))}',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const Text(
                UiStrings.mrStored,
                key: ValueKey('bo-stored'),
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, height: 1.35),
              ),
            ],
          ),
  );

  /// La entrega: la mini viñeta del umbral, oscurecida, con las manos (las del jugador según su
  /// género y las de quien cobra o paga, por su seña) y lo que pasa a la jaba.
  Widget _handover({required bool give, String? gets, String? voucher}) {
    final sign = game.spot?.sign ?? '';
    final v = voucher == null ? null : widget.voucher?.call(voucher);
    return SizedBox(
      key: const ValueKey('bo-handover'),
      height: 200,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (widget.spec.handover != null)
              ColorFiltered(
                colorFilter: const ColorFilter.mode(Color(0xB3000000), BlendMode.darken),
                child: SceneImage(widget.spec.handover!, folder: widget.folder),
              ),
            // Las del jugador entran por el borde de abajo: la pieza tiene la manga arriba, así que
            // se gira media vuelta y baja un poco más allá del borde (no se ve el corte de la manga).
            Positioned(
              left: 10,
              bottom: -8,
              width: 130,
              height: 98,
              child: Transform.rotate(
                angle: math.pi,
                child: KitObject(playerHands(widget.gender, give ? 'ofrece' : 'sujeta'), width: 130),
              ),
            ),
            Positioned(
              right: 10,
              top: 0,
              width: 130,
              height: 90,
              child: KitObject(
                neighborHands(sign, give ? 'recibe' : 'entrega', fallback: const ['apoyadas']),
                width: 130,
              ),
            ),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (v != null) VoucherPaper(voucher: v, width: 84),
                  if (gets != null) ...[const SizedBox(width: 8), KitObject(gets, width: 56)],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// El teléfono de otra persona con una pantalla del motor (`show`): con `name`, la de su app (en
/// el capítulo 5, Happy Pay, con su logo "HP": letras grandes y chillonas con destellos, sin
/// naranja, sin azul y sin círculo); con `mint`, su Marañón. Solo para mirar.
class _OtherPhone extends StatelessWidget {
  const _OtherPhone({required this.step, this.note});

  final BlackoutStep step;
  final String? note;

  String get _amount {
    final a = step.amount;
    return '${UiStrings.groupThousands(a)},00';
  }

  @override
  Widget build(BuildContext context) {
    final name = step.showName;
    return AspectRatio(
      aspectRatio: 9 / 15,
      child: Container(
        key: const ValueKey('bo-other-phone'),
        padding: const EdgeInsets.fromLTRB(10, 18, 10, 18),
        decoration: BoxDecoration(color: const Color(0xFF0E0F10), borderRadius: BorderRadius.circular(22)),
        child: Container(
          decoration: BoxDecoration(
            color: name != null ? const Color(0xFF2B0B3A) : const Color(0xFF1B1E21),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (name != null) const SizedBox(height: 70, width: 140, child: CustomPaint(painter: HappyLogoPainter())),
              if (name == null) const AppIcon('maranon', size: 48),
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$_amount ${step.unit ?? ''}',
                  key: const ValueKey('bo-other-amount'),
                  style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
                ),
              ),
              Text(name ?? step.showMint ?? '', style: const TextStyle(color: Color(0xFFE0D7E8), fontSize: 14)),
              if (note != null) ...[
                const SizedBox(height: 10),
                Text(
                  note!,
                  key: const ValueKey('bo-other-note'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFB9F27C), fontSize: 12.5),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// El logo de Happy Pay (spec del capítulo 5, §3): "HP" en letras grandes de colores chillones
/// (fucsia y verde lima) con destellos. Sin naranja, sin azul, sin círculo.
class HappyLogoPainter extends CustomPainter {
  const HappyLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: 'H',
            style: TextStyle(
              fontSize: size.height * 0.9,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              color: const Color(0xFFFF2BD6),
            ),
          ),
          TextSpan(
            text: 'P',
            style: TextStyle(
              fontSize: size.height * 0.9,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              color: const Color(0xFFB6FF2E),
            ),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset((size.width - tp.width) / 2, (size.height - tp.height) / 2));
    // Destellos: estrellitas de cuatro puntas.
    final p = Paint()..color = const Color(0xFFFFF59D);
    for (final (x, y, r) in [(0.12, 0.2, 7.0), (0.9, 0.15, 9.0), (0.85, 0.85, 6.0), (0.05, 0.8, 5.0)]) {
      final c = Offset(size.width * x, size.height * y);
      final path = Path()
        ..moveTo(c.dx, c.dy - r)
        ..lineTo(c.dx + r * 0.25, c.dy - r * 0.25)
        ..lineTo(c.dx + r, c.dy)
        ..lineTo(c.dx + r * 0.25, c.dy + r * 0.25)
        ..lineTo(c.dx, c.dy + r)
        ..lineTo(c.dx - r * 0.25, c.dy + r * 0.25)
        ..lineTo(c.dx - r, c.dy)
        ..lineTo(c.dx - r * 0.25, c.dy - r * 0.25)
        ..close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(HappyLogoPainter old) => false;
}

/// La noche: todo casi negro salvo la linterna (blanca fría) y las luces que brillan solas. Con
/// animaciones reducidas, más clara y con el contorno de cada sitio.
class _NightPainter extends CustomPainter {
  _NightPainter({
    required this.torch,
    required this.radius,
    required this.lights,
    required this.spots,
    required this.reduce,
  });

  final Offset torch;
  final double radius;
  final List<BlackoutLight> lights;
  final List<BlackoutSpot> spots;
  final bool reduce;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.saveLayer(rect, Paint());
    canvas.drawRect(rect, Paint()..color = Color(reduce ? 0xB0000000 : 0xF0000000));
    void hole(Offset c, double r, double strength) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..blendMode = BlendMode.dstOut
          ..shader = RadialGradient(
            colors: [
              Color.fromRGBO(0, 0, 0, strength),
              Color.fromRGBO(0, 0, 0, strength * 0.6),
              const Color(0x00000000),
            ],
            stops: const [0, 0.6, 1],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    hole(Offset(torch.dx * size.width, torch.dy * size.height), radius, 1);
    for (final l in lights) {
      final c = Offset((l.rect[0] + l.rect[2] / 2) * size.width, (l.rect[1] + l.rect[3] / 2) * size.height);
      hole(c, math.max(l.rect[2] * size.width, l.rect[3] * size.height), 0.8);
    }
    canvas.restore();
    // Un velo frío (o crema) sobre la luz, nunca ámbar ni naranja.
    canvas.drawCircle(
      Offset(torch.dx * size.width, torch.dy * size.height),
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: const [Color(0x26E8F1FF), Color(0x00E8F1FF)],
        ).createShader(Rect.fromCircle(center: Offset(torch.dx * size.width, torch.dy * size.height), radius: radius)),
    );
    for (final l in lights) {
      final r = Rect.fromLTWH(
        l.rect[0] * size.width,
        l.rect[1] * size.height,
        l.rect[2] * size.width,
        l.rect[3] * size.height,
      );
      canvas.drawOval(r.inflate(4), Paint()..color = l.cold ? const Color(0x33E8F1FF) : const Color(0x33FFF3D6));
    }
    if (reduce) {
      final line = Paint()
        ..color = const Color(0x99FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      for (final s in spots) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              s.rect[0] * size.width,
              s.rect[1] * size.height,
              s.rect[2] * size.width,
              s.rect[3] * size.height,
            ),
            const Radius.circular(8),
          ),
          line,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_NightPainter old) => old.torch != torch || old.reduce != reduce;
}

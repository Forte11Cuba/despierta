// Interfaz de la imprenta y la subasta (specs/01-melting-money.md §6, script.md §12.4).
//
// Arriba, la placita: los pollos que hay (iconos) y la tarjeta del precio, que cambia como en la
// placita del Prólogo (precio viejo tachado, el nuevo con flecha y goteo). En medio, la imprenta
// dibujada y el globo de Faro. Abajo, las tarjetas de bolsillo con sus pujas y "Se lleva uno" /
// "Sin pollo". Botones grandes según el paso, sin arrastres ni cronómetro. No se puede perder.
//
// Pensado para 360 dp de ancho y teléfonos de gama baja: una sola animación (los rodillos, 0,9 s
// al imprimir) y el goteo del precio; con animaciones reducidas, ninguna de las dos. Las pujas
// aparecen a la vez, sin subasta animada.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../engine/model.dart';
import '../../phone/theme.dart';
import '../../phone/ui_strings.dart';
import 'auction_game.dart';

/// Lo que dura el goteo del precio (el de la placita del Prólogo).
const auctionDrip = Duration(milliseconds: 1400);

/// Tiempo de espera ante un botón hasta mostrar su pista.
const auctionHintDelay = Duration(seconds: 15);

const _muted = Color(0xFF9AA3AB);
const _won = Color(0xFF7BC67E);
const _up = Color(0xFFB3261E);

class AuctionView extends StatefulWidget {
  const AuctionView({super.key, required this.spec, required this.text, required this.onComplete});

  final AuctionSpec spec;
  final String Function(GText) text;
  final VoidCallback onComplete;

  @override
  State<AuctionView> createState() => _AuctionViewState();
}

class _AuctionViewState extends State<AuctionView> with SingleTickerProviderStateMixin {
  late final AuctionGame game = AuctionGame(widget.spec);
  late final AnimationController _rollers = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _hint = false;
  Timer? _hintTimer;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void dispose() {
    _rollers.dispose();
    _hintTimer?.cancel();
    super.dispose();
  }

  String t(GText g) => widget.text(g);
  String label(String k) => widget.spec.labels[k] == null ? '' : t(widget.spec.labels[k]!);
  String _items(int n) => '$n ${t(n == 1 ? widget.spec.one : widget.spec.many)}';

  void _arm() {
    _hintTimer?.cancel();
    _hint = false;
    if (game.waitingButton != null) {
      _hintTimer = Timer(auctionHintDelay, () {
        if (mounted) setState(() => _hint = true);
      });
    }
  }

  void _do(void Function() f) {
    setState(f);
    _arm();
    if (game.finished) widget.onComplete();
  }

  /// Texto del globo en el paso en curso. `auction` enseña su texto antes y después de pujar;
  /// `buy`, solo después (es lo que pasa al llegar a la placita).
  String? get _speech {
    final s = game.current;
    if (s == null) return null;
    final GText? g = switch (s.kind) {
      AuctionStepKind.say || AuctionStepKind.predict || AuctionStepKind.news || AuctionStepKind.auction => s.text,
      AuctionStepKind.buy => game.showingResult ? s.text : null,
      AuctionStepKind.verdict => game.verdict(s),
      _ => null,
    };
    return g == null ? null : t(g);
  }

  /// Clave de `hints` del botón que se espera.
  String? get _hintKey => switch (game.waitingButton) {
    AuctionStepKind.predict => 'predict',
    AuctionStepKind.print => 'print',
    AuctionStepKind.auction => game.playerBids ? 'bid' : 'watch',
    AuctionStepKind.buy => 'buy',
    AuctionStepKind.finish => 'finish',
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final s = game.current;
    final waiting = game.waitingButton;
    final speech = _speech;
    final news = s?.kind == AuctionStepKind.news;
    final hintKey = _hintKey;
    final hint = hintKey == null ? null : widget.spec.hints[hintKey];
    final title = game.currentPhase.title;

    Widget big(String key, String text, VoidCallback onPressed) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: FilledButton(
        key: ValueKey(key),
        style: FilledButton.styleFrom(
          backgroundColor: DColors.orange,
          foregroundColor: Colors.black,
          minimumSize: const Size.fromHeight(52),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        onPressed: onPressed,
        child: Text(text),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: game.waitsTap ? () => _do(game.tap) : null,
      child: ColoredBox(
        color: DColors.ink,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 40,
                child: Row(
                  children: [
                    if (title != null)
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 16),
                          child: Text(
                            t(title),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: _muted, fontSize: 13),
                          ),
                        ),
                      ),
                    const Spacer(),
                    if (hint != null)
                      IconButton(
                        key: const ValueKey('auction-hint'),
                        tooltip: UiStrings.hintButton,
                        onPressed: () => setState(() => _hint = true),
                        icon: const Icon(Icons.help_outline, color: Colors.white),
                      ),
                  ],
                ),
              ),
              // La placita: pollos y precio.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${label('goods')}: ${game.goods}',
                            key: const ValueKey('auction-goods'),
                            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 2,
                            children: [
                              for (var i = 0; i < game.goods; i++)
                                const Icon(Icons.set_meal_outlined, color: DColors.orange, size: 26),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _PriceCard(
                      label: label('price'),
                      unit: label('money'),
                      price: game.price,
                      previous: game.previousPrice,
                      still: still,
                    ),
                  ],
                ),
              ),
              // La imprenta y el globo de Faro. El globo toma su altura (hasta el 85 %, con scroll si
              // no cabe) y la imprenta, lo que sobra: en pantallas bajas se encoge o desaparece.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: LayoutBuilder(
                    builder: (context, box) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: RepaintBoundary(
                            child: AnimatedBuilder(
                              animation: _rollers,
                              builder: (_, _) => CustomPaint(
                                size: Size.infinite,
                                painter: _PressPainter(turn: _rollers.value, bills: game.prints),
                              ),
                            ),
                          ),
                        ),
                        if (speech != null || (_hint && hint != null))
                          ConstrainedBox(
                            constraints: BoxConstraints(maxHeight: box.maxHeight * 0.85),
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (speech != null)
                                    Container(
                                      key: ValueKey(news ? 'auction-news' : 'auction-speech'),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: news ? DColors.fiatBg : DColors.susBubble,
                                        borderRadius: BorderRadius.circular(news ? 6 : 14),
                                        border: news ? null : Border.all(color: DColors.orange.withValues(alpha: 0.6)),
                                      ),
                                      child: Text(
                                        speech,
                                        style: TextStyle(
                                          color: news ? DColors.fiatText : DColors.susText,
                                          fontSize: 15.5,
                                          height: 1.3,
                                          fontStyle: news ? FontStyle.italic : FontStyle.normal,
                                        ),
                                      ),
                                    ),
                                  if (_hint && hint != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        t(hint),
                                        key: const ValueKey('auction-hint-text'),
                                        style: const TextStyle(color: DColors.orange, fontSize: 14),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              // Tarjetas de bolsillo, de dos en dos.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Wrap(
                  children: [
                    for (final b in widget.spec.bidders)
                      FractionallySizedBox(
                        widthFactor: 0.5,
                        child: _BidderCard(
                          key: ValueKey('auction-card-${b.id}'),
                          name: b.player ? label('you') : (b.name == null ? b.id : t(b.name!)),
                          player: b.player,
                          pocketLabel: label('pocket'),
                          unit: label('money'),
                          pocket: game.pocket[b.id] ?? 0,
                          previous: game.previousPocket[b.id],
                          bids: game.result?.bidders.contains(b.id),
                          won: game.result?.winners.contains(b.id) ?? false,
                          wonLabel: label('won'),
                          lostLabel: label('lost'),
                          bag: b.player && game.bag > 0 ? '${label('bag')}: ${_items(game.bag)}' : null,
                        ),
                      ),
                  ],
                ),
              ),
              if (waiting == AuctionStepKind.predict)
                for (var i = 0; i < s!.options.length; i++)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 2),
                    child: OutlinedButton(
                      key: ValueKey('auction-predict-$i'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF4A5056)),
                        minimumSize: const Size.fromHeight(44),
                      ),
                      onPressed: () => _do(() => game.choose(i)),
                      child: Text(t(s.options[i].text)),
                    ),
                  ),
              if (waiting == AuctionStepKind.print)
                big('auction-print', label('print'), () {
                  if (!still) _rollers.forward(from: 0);
                  _do(game.print);
                }),
              if (waiting == AuctionStepKind.auction)
                game.playerBids
                    ? big('auction-bid', label('bid'), () => _do(game.auction))
                    : big('auction-watch', label('watch'), () => _do(game.auction)),
              if (waiting == AuctionStepKind.buy) big('auction-buy', label('buy'), () => _do(game.buy)),
              if (waiting == AuctionStepKind.finish) big('auction-finish', label('finish'), () => _do(game.finish)),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tarjeta del precio, como la placita del Prólogo: el nuevo destacado con flecha; el viejo,
/// tachado. El número gotea del viejo al nuevo (sin goteo si se piden menos animaciones).
class _PriceCard extends StatelessWidget {
  const _PriceCard({
    required this.label,
    required this.unit,
    required this.price,
    required this.previous,
    required this.still,
  });

  final String label;
  final String unit;
  final int price;
  final int? previous;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final up = previous != null && price > previous!;
    return Container(
      key: const ValueKey('auction-price'),
      constraints: const BoxConstraints(minWidth: 130, maxWidth: 160),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(color: DColors.fiatBg, borderRadius: BorderRadius.circular(10)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: DColors.fiatText, fontSize: 13),
          ),
          if (up)
            Text(
              '$previous',
              key: const ValueKey('auction-price-old'),
              style: const TextStyle(color: Color(0xFF8A9096), decoration: TextDecoration.lineThrough, fontSize: 13),
            ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                if (up) const Icon(Icons.arrow_upward, size: 18, color: _up),
                TweenAnimationBuilder<double>(
                  // La clave cambia con el precio: cada cambio gotea desde el anterior.
                  key: ValueKey('auction-price-$previous-$price'),
                  tween: Tween(begin: (previous ?? price).toDouble(), end: price.toDouble()),
                  duration: still || !up ? Duration.zero : auctionDrip,
                  builder: (_, v, _) => Text(
                    '${v.round()}',
                    style: TextStyle(color: up ? _up : DColors.fiatText, fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                ),
                Text(' $unit', style: const TextStyle(color: DColors.fiatText, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta de bolsillo: nombre, "Para el pollo" y los pesos (el número viejo tachado si acaba de
/// cambiar). En una subasta: la puja de quien puja y "Se lleva uno" / "Sin pollo"; quien no puja,
/// atenuado. La del jugador, destacada, con su jaba si tiene pollos.
class _BidderCard extends StatelessWidget {
  const _BidderCard({
    super.key,
    required this.name,
    required this.player,
    required this.pocketLabel,
    required this.unit,
    required this.pocket,
    required this.previous,
    required this.bids,
    required this.won,
    required this.wonLabel,
    required this.lostLabel,
    this.bag,
  });

  final String name;
  final bool player;
  final String pocketLabel;
  final String unit;
  final int pocket;
  final int? previous;

  /// Null: no hay subasta a la vista. False: no puja en esta.
  final bool? bids;
  final bool won;
  final String wonLabel;
  final String lostLabel;
  final String? bag;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2226),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: player ? DColors.orange : const Color(0xFF2E3338), width: player ? 2 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: player ? DColors.orange : Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
          ),
          Text(pocketLabel, style: const TextStyle(color: _muted, fontSize: 12)),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            children: [
              if (previous != null)
                Text(
                  '$previous',
                  style: const TextStyle(
                    color: Color(0xFF8A9096),
                    decoration: TextDecoration.lineThrough,
                    fontSize: 13,
                  ),
                ),
              Text(
                '$pocket $unit',
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          if (bids == true)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  // La puja: todo lo que tiene para el pollo (igual al bolsillo).
                  const Icon(Icons.pan_tool_outlined, size: 14, color: _muted),
                  const SizedBox(width: 4),
                  Text('$pocket', style: const TextStyle(color: _muted, fontSize: 13)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      won ? wonLabel : lostLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: won ? _won : const Color(0xFFE08A80),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (bag != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                bag!,
                key: const ValueKey('auction-bag'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: DColors.orange, fontSize: 13),
              ),
            ),
        ],
      ),
    );
    return bids == false ? Opacity(opacity: 0.45, child: card) : card;
  }
}

/// La imprenta, en la línea de IMG-010: un cuerpo con dos rodillos que giran al imprimir y una tira
/// de billetes que crece con cada impresión. Formas planas, sin texto.
class _PressPainter extends CustomPainter {
  _PressPainter({required this.turn, required this.bills});

  final double turn;
  final int bills;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height < 24) return;
    final w = math.min(size.width, 240.0);
    final h = math.min(size.height, 130.0);
    final left = (size.width - w) / 2;
    final top = (size.height - h) / 2;
    final body = RRect.fromRectAndRadius(Rect.fromLTWH(left, top, w, h * 0.7), const Radius.circular(10));
    canvas.drawRRect(body, Paint()..color = const Color(0xFF3A4046));
    final roller = Paint()..color = const Color(0xFF6B7178);
    final mark = Paint()
      ..color = const Color(0xFF15171A)
      ..strokeWidth = 3;
    for (final cx in [left + w * 0.32, left + w * 0.68]) {
      final c = Offset(cx, top + h * 0.35);
      final r = h * 0.2;
      canvas.drawCircle(c, r, roller);
      final a = turn * 2 * math.pi;
      canvas.drawLine(c, c + Offset(math.cos(a), math.sin(a)) * r, mark);
    }
    // Tira de billetes: verdes desaturados (lo fiat), uno más por impresión, hasta 6.
    final bill = Paint()..color = const Color(0xFF7F9A86);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF4F6656);
    final n = math.min(bills, 6);
    for (var i = 0; i < n; i++) {
      final rect = Rect.fromLTWH(left + w * 0.25 + i * 6, top + h * 0.72 + i * 4, w * 0.5, h * 0.12);
      canvas.drawRect(rect, bill);
      canvas.drawRect(rect, edge);
    }
  }

  @override
  bool shouldRepaint(_PressPainter old) => old.turn != turn || old.bills != bills;
}

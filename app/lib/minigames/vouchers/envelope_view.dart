// Interfaz de "El sobre" (script.md §12.11.1, specs/05-the-blackout.md §17.5), plano "mesa" cenital:
// arriba, la ventanilla de la caseta con la mano del banquero y su sello, y su cuaderno; a la
// derecha, las manos de Yunior (`seats`); abajo, tus manos con el papelito y el sobre. Sin naranja.
// El papel carbón, negro azulado. El secreto, las líneas del cuaderno y los sellos los dibuja el
// motor (garabatos, sin letras); la cifra del sello, también.
//
// Cada arrastre también se hace con dos toques (pieza y destino). Sin animaciones: los cambios son
// cortes (versión mínima de la spec, y barata en un teléfono de 2–3 GB). 360×640 dp.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../engine/model.dart';
import '../../engine/quotes.dart';
import '../../phone/quote_card.dart';
import '../../phone/comic_view.dart' show QuoteSpotView, ThoughtCloud;
import '../../phone/ui_strings.dart';
import '../ledger/ledger_game.dart' show LedgerSay;
import '../table/table_stage.dart';
import 'envelope_game.dart';
import 'vouchers_game.dart';
import 'vouchers_view.dart' show vouchersHintDelay;

/// Las piezas definitivas del kit (encargadas). Mientras no estén en el APK, la del guion
/// (`images.kit`): en cuanto llegue el WebP, se usa sola.
abstract final class EnvelopeKit {
  static const slip = 'papelito';
  static const envelopeOpen = 'sobre-carbon';
  static const envelopeClosed = 'sobre-cerrado';
  static const booth = 'ventanilla-abierta';
  static const banker = 'hands-banquero-sello';
  static const otherPhone = 'hands-anonimo-telefono';
  static const otherGive = 'hands-anonimo-entrega';

  /// La mano anónima del sello falso, hasta que llegue la suya: una del kit, pasada a gris.
  static const otherGiveFallback = 'hands-rolando-entrega';
}

/// Tinta del banquero y del papel carbón (sin naranja).
abstract final class EnvelopeInk {
  static const carbon = Color(0xFF1E2633);
  static const stamp = Color(0xFF2F3E5C);
  static const carbonMark = Color(0xFF4A505A);
  static const forged = Color(0xFF6B4E3A);
  static const check = Color(0xCCECEFF3);
}

/// Dónde va cada cosa, en unidades del lienzo (360 × 640).
abstract final class EnvelopeLayout {
  static const booth = Rect.fromLTWH(96, 44, 168, 160);
  static const banker = Rect.fromLTWH(262, 36, 84, 82);
  static const book = Rect.fromLTWH(4, 92, 112, 84);
  static const counter = Offset(150, 214);
  static const seatRight = 280.0;
  static const seatName = Offset(250, 252);
  static const given = Rect.fromLTWH(252, 330, 76, 64);
  static const other = Rect.fromLTWH(4, 214, 120, 100);

  // Lienzo de abajo (tus manos).
  static const hands = Rect.fromLTWH(70, 0, 220, 0);
  static const slip = Rect.fromLTWH(44, 420, 100, 84);
  static const envelope = Rect.fromLTWH(196, 404, 120, 116);
  static const crumpled = Rect.fromLTWH(292, 520, 60, 58);
}

class EnvelopeView extends StatefulWidget {
  const EnvelopeView({
    super.key,
    required this.spec,
    required this.text,
    required this.onComplete,
    this.quotes = const {},
    this.onQuoteRead,
    this.vars = const {},
    this.folder = '',
    this.gender = 'n',
  });

  final VouchersSpec spec;
  final String Function(GText) text;

  /// Citas del canon para el paso `quote` y el guiño (`quote_spot`).
  final Map<String, Quote> quotes;

  /// Se abrió el guiño: el motor lo apunta.
  final void Function(String id)? onQuoteRead;
  final Map<String, int> vars;
  final String folder;
  final String gender;

  /// Al tocar Terminar. No mueve fichas.
  final VoidCallback onComplete;

  @override
  State<EnvelopeView> createState() => _EnvelopeViewState();
}

class _EnvelopeViewState extends State<EnvelopeView> {
  late final EnvelopeGame game = EnvelopeGame(widget.spec, vars: widget.vars);
  Timer? _hintTimer;
  bool _hint = false;
  bool _sent = false;

  /// El guiño abierto (script.md §8.5): no cambia el minijuego.
  Quote? _openQuote;
  QuoteSpot? _openSpot;
  final _thoughtShown = <String>{};

  /// Cierra la placa del guiño y, la primera vez, saca su pensamiento.
  void _closeQuote() {
    final t = _openSpot?.thought;
    if (t != null && _thoughtShown.add(_openSpot!.quote)) _thought = widget.text(t);
    setState(() => _openQuote = _openSpot = null);
  }

  /// El pensamiento de un guiño, encima del paso en curso hasta el siguiente toque.
  String? _thought;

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
  String kit(String key) => widget.spec.kit[key] ?? '';
  String name(String id) => id == 'tu' ? '' : t(widget.spec.seats.firstWhere((s) => s.id == id).name);
  int get amount => widget.spec.amount;

  void _arm() {
    _hintTimer?.cancel();
    _hint = false;
    if (game.waitsAction) {
      _hintTimer = Timer(vouchersHintDelay, () {
        if (mounted) setState(() => _hint = true);
      });
    }
  }

  void _do(bool Function() f) {
    final before = (game.step, game.acted, game.redeem);
    setState(() => f());
    if ((game.step, game.acted, game.redeem) != before) _arm();
    if (game.finished && !_sent) {
      _sent = true;
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = game.current;
    final fb = game.feedback;
    final hint = _hint && game.hintKey != null ? widget.spec.hints[game.hintKey] : null;
    Widget bubble(LedgerSay say, Key key) => say.name == 'tu'
        ? ThoughtCloud(t(say.text), key: key)
        : TableBubble(key: key, name: name(say.name), text: t(say.text));

    Widget? top;
    final ti = game.thoughtIndex;
    if (_thought != null) {
      top = ThoughtCloud(_thought!, key: const ValueKey('en-hotspot-thought'), tapHint: true);
    } else if (fb != null) {
      top = bubble(fb, const ValueKey('en-feedback'));
    } else if (s != null && ti != null) {
      top = ThoughtCloud(t(s.texts[ti]), key: ValueKey('en-think-$ti'), tapHint: true);
    } else if (s != null) {
      top = switch (s.kind) {
        VouchersStepKind.think => ThoughtCloud(t(s.text!), key: const ValueKey('en-think'), tapHint: true),
        VouchersStepKind.say => bubble(s.say!, const ValueKey('en-say')),
        VouchersStepKind.ask => ThoughtCloud(t(s.text!), key: const ValueKey('en-question')),
        VouchersStepKind.redeem when game.redeem == RedeemStage.result => TableBubble(
          key: ValueKey('en-notice-${s.result!.name}'),
          text: t(widget.spec.labels[s.result!.name]!),
        ),
        _ => null,
      };
    }

    final buttons = <Widget>[];
    if (game.waitsAction && s != null) {
      if (s.kind == VouchersStepKind.ask) {
        for (var i = 0; i < s.options.length; i++) {
          buttons.add(
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: TableButton(
                t(s.options[i].text),
                key: ValueKey('en-option-$i'),
                onPressed: () => _do(() => game.choose(i)),
              ),
            ),
          );
        }
      } else if (s.kind == VouchersStepKind.finish) {
        final label = widget.spec.labels['finish'];
        buttons.add(
          TableButton(
            label == null ? UiStrings.mrFinish : t(label),
            key: const ValueKey('en-finish'),
            onPressed: () => _do(() {
              game.finish();
              return true;
            }),
          ),
        );
      }
    }

    // Un toque en la mesa solo cuando no se espera una acción concreta.
    final tableTap = game.waitsAction
        ? null
        : () => _do(() {
            game.tap();
            return true;
          });

    final quote = _openQuote ?? (s?.kind == VouchersStepKind.quote ? widget.quotes[s!.quote] : null);
    if (_openQuote != null) {
      _hintTimer?.cancel();
    }
    return GestureDetector(
      key: const ValueKey('envelope-table'),
      behavior: HitTestBehavior.opaque,
      onTap: _openQuote != null
          ? _closeQuote
          : _thought != null
          ? () => setState(() => _thought = null)
          : tableTap,
      child: TableStage(
        table: widget.spec.background == null ? 'mesa-noche' : null,
        background: widget.spec.background,
        folder: widget.folder,
        lamp: const Alignment(0, -0.55),
        // Aclarada: "de día" en la imaginación, como en "Los vales".
        backgroundDim: const Color(0x66000000),
        bottom: _bottom(s),
        writing: _writing(s),
        ui: quote != null
            // La cita, sobre la mesa oscurecida (script.md §8.5); un toque sigue.
            ? Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: Color(0xB3000000)),
                  SafeArea(
                    child: Padding(padding: const EdgeInsets.all(16), child: QuoteCard(quote)),
                  ),
                ],
              )
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 40,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: game.waitsAction
                              ? IconButton(
                                  key: const ValueKey('en-hint'),
                                  tooltip: UiStrings.hintButton,
                                  onPressed: () => setState(() => _hint = true),
                                  icon: const Icon(Icons.help_outline, color: Colors.white),
                                )
                              : null,
                        ),
                      ),
                      // Arriba, sobre la ventanilla: lo que se piensa y se dice. Abajo, la pista y los
                      // botones, para no tapar el papelito ni el sobre.
                      if (top != null)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 130),
                          child: SingleChildScrollView(child: top),
                        ),
                      const Spacer(),
                      if (hint != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: TableBubble(key: const ValueKey('en-hint-text'), text: t(hint)),
                        ),
                      ...buttons,
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  // --- Lo de arriba: la ventanilla, el banquero, el cuaderno, Yunior y lo que se cobra ---------

  List<Widget> _writing(VouchersStep? s) {
    final seat = widget.spec.seats.firstOrNull;
    final spots = widget.spec.hotspots;
    final redeeming = s?.kind == VouchersStepKind.redeem;
    final stampStep = s?.kind == VouchersStepKind.stamp;
    final envelopeAtBooth = game.stamped && !game.opened;
    return [
      // Los guiños (`hotspots`): cuadritos que se pueden tocar si uno se fija, en cualquier paso
      // (script.md §8.5). No cuentan, no son destino de ningún arrastre y no piden pista.
      for (final (i, spot) in spots.indexed)
        if (widget.quotes[spot.quote] != null)
          Positioned(
            left: spot.rect[0] * tableSize.width,
            top: spot.rect[1] * tableSize.height,
            width: spot.rect[2] * tableSize.width,
            height: spot.rect[3] * tableSize.height,
            child: QuoteSpotView(
              key: ValueKey('en-hotspot-$i'),
              spot: spot,
              onTap: () {
                final q = widget.quotes[spot.quote]!;
                widget.onQuoteRead?.call(q.id);
                setState(() {
                  _openQuote = q;
                  _openSpot = spot;
                });
              },
            ),
          ),
      // La ventanilla: destino del sobre.
      Positioned.fromRect(
        rect: EnvelopeLayout.booth,
        child: DragTarget<EnvelopePiece>(
          onWillAcceptWithDetails: (d) => d.data == EnvelopePiece.envelope && stampStep && !game.acted,
          onAcceptWithDetails: (_) => _do(game.dropEnvelopeOnBooth),
          builder: (context, cand, _) => Semantics(
            label: UiStrings.enBooth,
            button: stampStep,
            child: GestureDetector(
              key: const ValueKey('en-booth'),
              onTap: () => _do(game.touchBooth),
              child: _Ring(
                on: cand.isNotEmpty || (stampStep && game.selected == EnvelopePiece.envelope),
                child: _Kit(EnvelopeKit.booth, kit('booth'), width: EnvelopeLayout.booth.width),
              ),
            ),
          ),
        ),
      ),
      // La mano del banquero con el sello (gris, sin seña; nunca su cara).
      Positioned.fromRect(
        rect: EnvelopeLayout.banker,
        child: IgnorePointer(
          child: _Kit(EnvelopeKit.banker, kit('stamp'), width: EnvelopeLayout.banker.width, grey: true),
        ),
      ),
      // El cuaderno del banquero: garabatos con el mismo sello; la línea del papelito, al cobrarlo.
      Positioned.fromRect(
        rect: EnvelopeLayout.book,
        child: Semantics(
          label: UiStrings.enBook,
          child: IgnorePointer(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _Kit(kit('book'), kit('book'), width: EnvelopeLayout.book.width),
                CustomPaint(
                  key: ValueKey('en-book-${game.bookLines}-${game.bookMarked}'),
                  painter: _BookPainter(lines: 5 + game.bookLines, marked: game.bookMarked),
                ),
              ],
            ),
          ),
        ),
      ),
      // El sobre en la ventanilla, sellado por fuera con la cifra.
      if (envelopeAtBooth)
        Positioned(
          left: EnvelopeLayout.counter.dx - 10,
          top: EnvelopeLayout.counter.dy - 8,
          width: 100,
          height: 96,
          child: Semantics(
            label: UiStrings.enEnvelopeStamped(amount),
            button: s?.kind == VouchersStepKind.open,
            child: GestureDetector(
              key: const ValueKey('en-envelope-stamped'),
              onTap: () => _do(game.touchEnvelope),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _Kit(EnvelopeKit.envelopeClosed, kit('envelope'), width: 100),
                  Center(
                    child: _StampMark(amount: amount, size: 46, color: EnvelopeInk.stamp),
                  ),
                ],
              ),
            ),
          ),
        ),
      if (stampStep && game.acted)
        Positioned(
          left: EnvelopeLayout.counter.dx - 6,
          top: EnvelopeLayout.counter.dy + 90,
          child: Text(
            UiStrings.sats(amount),
            key: const ValueKey('en-amount'),
            style: hand(18, color: Colors.white).copyWith(shadows: _shadow),
          ),
        ),
      // Yunior, entrando por la derecha.
      if (seat != null) ...[
        Positioned(
          right: -26,
          top: EnvelopeLayout.seatRight,
          child: DragTarget<EnvelopePiece>(
            onWillAcceptWithDetails: (d) =>
                d.data == EnvelopePiece.slip && s?.kind == VouchersStepKind.give && s?.to == seat.id,
            onAcceptWithDetails: (_) => _do(() => game.dropSlipOnSeat(seat.id)),
            builder: (context, cand, _) => Semantics(
              label: t(seat.name),
              button: s?.kind == VouchersStepKind.give,
              child: GestureDetector(
                key: ValueKey('en-seat-${seat.id}'),
                onTap: () => _do(() => game.touchSeat(seat.id)),
                child: _Ring(
                  on: cand.isNotEmpty || (s?.kind == VouchersStepKind.give && game.selected == EnvelopePiece.slip),
                  child: RotatedBox(
                    quarterTurns: 1,
                    // Tamaño fijo: la pieza (280 × 225) no se mide antes de cargarse.
                    child: SizedBox(
                      width: 124,
                      height: 100,
                      child: _Kit(
                        neighborHands(seat.sign, 'recibe', fallback: const ['sujeta', 'apoyadas']),
                        neighborHands(seat.sign, 'apoyadas'),
                        width: 124,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: EnvelopeLayout.seatName.dx,
          top: EnvelopeLayout.seatName.dy,
          width: 110,
          child: Text(
            t(seat.name),
            textAlign: TextAlign.center,
            style: hand(17, color: Colors.white).copyWith(shadows: _shadow),
          ),
        ),
      ],
      // El papelito, en manos de Yunior, hasta que lo cobra.
      if (game.givenTo != null && !(redeeming && s!.by == game.givenTo) && !_yuniorRedeemed)
        Positioned.fromRect(
          rect: EnvelopeLayout.given,
          child: IgnorePointer(child: _Slip(amount: amount, written: true, stamped: true)),
        ),
      if (redeeming) ..._redeemPieces(s!),
    ];
  }

  /// Yunior ya cobró el papelito (pasó un `redeem` suyo).
  bool get _yuniorRedeemed {
    for (var i = 0; i < game.step && i < widget.spec.steps.length; i++) {
      final st = widget.spec.steps[i];
      if (st.kind == VouchersStepKind.redeem && st.by == game.givenTo) return true;
    }
    return false;
  }

  List<Widget> _redeemPieces(VouchersStep s) {
    final other = s.by == 'other';
    final stage = game.redeem;
    final String label;
    final Widget item;
    if (s.photo) {
      label = UiStrings.enPhoto;
      item = _PhotoOfSlip(amount: amount);
    } else if (s.forged) {
      label = UiStrings.enForged;
      item = _Slip(amount: amount, written: true, stamped: false, forged: true);
    } else {
      label = UiStrings.enSlip;
      item = _Slip(amount: amount, written: true, stamped: true);
    }
    final w = s.photo ? 78.0 : 100.0;
    final h = s.photo ? 112.0 : 84.0;
    return [
      if (other)
        Positioned.fromRect(
          rect: EnvelopeLayout.other,
          child: IgnorePointer(
            child: s.photo
                ? _Kit(EnvelopeKit.otherPhone, kit('photo'), width: EnvelopeLayout.other.width, grey: true)
                : _Kit(
                    EnvelopeKit.otherGive,
                    EnvelopeKit.otherGiveFallback,
                    width: EnvelopeLayout.other.width,
                    grey: true,
                  ),
          ),
        ),
      Positioned(
        left: EnvelopeLayout.counter.dx,
        top: EnvelopeLayout.counter.dy,
        width: w,
        height: h,
        child: Semantics(
          label: label,
          button: stage == RedeemStage.waiting,
          child: GestureDetector(
            key: ValueKey('en-redeem-item-${game.step}'),
            onTap: stage == RedeemStage.waiting ? () => _do(game.touchSlip) : null,
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                item,
                // El sello del banquero, superpuesto al del papelito: coincide o no.
                if (stage != RedeemStage.waiting)
                  Align(
                    alignment: s.photo ? const Alignment(0.2, 0.55) : _Slip.stampAt,
                    child: Transform.translate(
                      offset: s.forged ? const Offset(14, -10) : Offset.zero,
                      child: CustomPaint(
                        key: ValueKey('en-seal-check-${s.forged ? 'no' : 'yes'}'),
                        size: const Size(46, 46),
                        painter: const _RingPainter(EnvelopeInk.check, dashed: true),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ];
  }

  // --- Lo de abajo: tus manos, el papelito y el sobre --------------------------------------------

  List<Widget> _bottom(VouchersStep? s) {
    final kind = s?.kind;
    final pose = switch (kind) {
      VouchersStepKind.write when game.written => 'escribe',
      VouchersStepKind.open when game.opened => 'tira',
      VouchersStepKind.give => 'ofrece',
      _ => 'apoyadas',
    };
    final slipHere = !game.sealed || (game.opened && game.givenTo == null);
    final envelopeHere = !game.stamped;
    final slipSelectable = kind == VouchersStepKind.seal || kind == VouchersStepKind.give;
    Widget slip = _Slip(amount: amount, written: game.written, stamped: game.opened);
    if (!game.written) slip = _Kit(EnvelopeKit.slip, kit('slip'), width: EnvelopeLayout.slip.width);
    return [
      PlayerHandsAtEdge(
        playerHands(widget.gender, pose),
        left: EnvelopeLayout.hands.left,
        width: EnvelopeLayout.hands.width,
        sink: 8,
      ),
      if (slipHere)
        Positioned.fromRect(
          rect: EnvelopeLayout.slip,
          child: Semantics(
            label: UiStrings.enSlip,
            button: kind == VouchersStepKind.write || slipSelectable,
            child: _draggable(
              EnvelopePiece.slip,
              enabled: slipSelectable && !game.acted,
              key: const ValueKey('en-slip'),
              onTap: () => _do(game.touchSlip),
              selected: game.selected == EnvelopePiece.slip,
              child: slip,
            ),
          ),
        ),
      if (envelopeHere)
        Positioned.fromRect(
          rect: EnvelopeLayout.envelope,
          child: DragTarget<EnvelopePiece>(
            onWillAcceptWithDetails: (d) => d.data == EnvelopePiece.slip && kind == VouchersStepKind.seal,
            onAcceptWithDetails: (_) => _do(game.dropSlipOnEnvelope),
            builder: (context, cand, _) => Semantics(
              label: game.sealed ? UiStrings.enEnvelope : UiStrings.enEnvelopeOpen,
              button: kind == VouchersStepKind.seal || kind == VouchersStepKind.stamp,
              child: _draggable(
                EnvelopePiece.envelope,
                enabled: kind == VouchersStepKind.stamp && !game.acted,
                key: const ValueKey('en-envelope'),
                onTap: () => _do(game.touchEnvelope),
                selected:
                    game.selected == EnvelopePiece.envelope ||
                    cand.isNotEmpty ||
                    (kind == VouchersStepKind.seal && game.selected == EnvelopePiece.slip),
                child: game.sealed
                    ? _Kit(EnvelopeKit.envelopeClosed, kit('envelope'), width: EnvelopeLayout.envelope.width)
                    : _Kit(
                        EnvelopeKit.envelopeOpen,
                        kit('envelope'),
                        width: EnvelopeLayout.envelope.width,
                        // Con la pieza provisional, el forro de papel carbón lo pinta el motor.
                        overFallback: const _CarbonLining(),
                      ),
              ),
            ),
          ),
        ),
      // Abierto, el sobre se arruga y se aparta.
      if (game.opened)
        Positioned.fromRect(
          rect: EnvelopeLayout.crumpled,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.7,
              child: Transform.rotate(
                angle: 0.5,
                child: _Kit(EnvelopeKit.envelopeClosed, kit('envelope'), width: EnvelopeLayout.crumpled.width),
              ),
            ),
          ),
        ),
    ];
  }

  Widget _draggable(
    EnvelopePiece piece, {
    required bool enabled,
    required Key key,
    required VoidCallback onTap,
    required bool selected,
    required Widget child,
  }) {
    final shown = GestureDetector(
      key: key,
      onTap: onTap,
      child: _Ring(on: selected, child: child),
    );
    if (!enabled) return shown;
    return LayoutBuilder(
      builder: (context, c) => Draggable<EnvelopePiece>(
        data: piece,
        feedback: Opacity(
          opacity: 0.85,
          child: SizedBox(width: c.maxWidth, height: c.maxHeight, child: child),
        ),
        childWhenDragging: Opacity(opacity: 0.3, child: child),
        child: shown,
      ),
    );
  }
}

const _shadow = [Shadow(color: Color(0xCC000000), blurRadius: 4, offset: Offset(0, 1))];

/// Matriz de gris (sin coste por cuadro: se aplica al pintar la imagen).
const _greyMatrix = ColorFilter.matrix([
  0.30, 0.59, 0.11, 0, 0, //
  0.30, 0.59, 0.11, 0, 0, //
  0.30, 0.59, 0.11, 0, 0, //
  0, 0, 0, 1, 0,
]);

/// Una pieza del kit: [preferred] si ya está en el APK; si no, [fallback] (la del guion); si
/// tampoco, un marcador gris. [overFallback] se pinta encima solo con la pieza provisional.
class _Kit extends StatelessWidget {
  const _Kit(this.preferred, this.fallback, {required this.width, this.grey = false, this.overFallback});

  final String preferred;
  final String fallback;
  final double width;
  final bool grey;
  final Widget? overFallback;

  @override
  Widget build(BuildContext context) {
    final cache = (width * MediaQuery.devicePixelRatioOf(context) * 1.25).round();
    Widget img(String id, Widget Function() onError) =>
        Image.asset(kitAsset(id), fit: BoxFit.contain, cacheWidth: cache, errorBuilder: (_, _, _) => onError());
    final marker = KitObject('$preferred/$fallback', width: width);
    Widget out = img(
      preferred,
      () => overFallback == null
          ? img(fallback, () => marker)
          : Stack(fit: StackFit.passthrough, children: [img(fallback, () => marker), overFallback!]),
    );
    if (grey) out = ColorFiltered(colorFilter: _greyMatrix, child: out);
    return out;
  }
}

/// El aro que marca la pieza elegida con el primer toque o el destino al arrastrar (blanco, no
/// naranja).
class _Ring extends StatelessWidget {
  const _Ring({required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      border: on ? Border.all(color: Colors.white, width: 2.5) : null,
    ),
    child: child,
  );
}

/// El forro de papel carbón del sobre abierto (solo con la pieza provisional).
class _CarbonLining extends StatelessWidget {
  const _CarbonLining();

  @override
  Widget build(BuildContext context) => const FractionallySizedBox(
    widthFactor: 0.8,
    heightFactor: 0.3,
    alignment: Alignment(0, -0.55),
    child: DecoratedBox(
      decoration: BoxDecoration(color: EnvelopeInk.carbon, borderRadius: BorderRadius.all(Radius.circular(3))),
    ),
  );
}

/// El papelito: papel claro con el garabato del secreto (si ya está escrito) y el sello (gris
/// carbón, el que pasó por el papel carbón) o uno falso.
class _Slip extends StatelessWidget {
  const _Slip({required this.amount, required this.written, required this.stamped, this.forged = false});

  final int amount;
  final bool written;
  final bool stamped;
  final bool forged;

  /// Dónde queda el sello en el papelito (el del banquero se superpone ahí al cobrar).
  static const stampAt = Alignment(0.55, 0.45);

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: TableInk.paper,
      borderRadius: BorderRadius.circular(3),
      boxShadow: const [BoxShadow(color: Color(0x55000000), offset: Offset(3, 4))],
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (written) const CustomPaint(painter: _ScribblePainter(seed: 7, lines: 2)),
        if (stamped)
          Align(
            alignment: stampAt,
            child: _StampMark(amount: amount, size: 40, color: EnvelopeInk.carbonMark),
          ),
        if (forged)
          Align(
            alignment: const Alignment(0.5, 0.4),
            child: CustomPaint(
              key: const ValueKey('en-forged-stamp'),
              size: const Size(44, 44),
              painter: _ForgedStampPainter(UiStrings.groupThousands(amount * 2)),
            ),
          ),
      ],
    ),
  );
}

/// La foto del papelito en un teléfono: marco oscuro con esquinas redondeadas y el papelito cortado
/// por el borde (se distingue por la forma, no solo por el color).
class _PhotoOfSlip extends StatelessWidget {
  const _PhotoOfSlip({required this.amount});

  final int amount;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('en-photo'),
    padding: const EdgeInsets.fromLTRB(5, 12, 5, 14),
    decoration: BoxDecoration(
      color: const Color(0xFF16191C),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFF8A9199), width: 1.5),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: ColoredBox(
        color: const Color(0xFF3A3F44),
        child: OverflowBox(
          alignment: const Alignment(-0.2, 0),
          maxWidth: 100,
          maxHeight: 84,
          minWidth: 100,
          minHeight: 84,
          child: _Slip(amount: amount, written: true, stamped: true),
        ),
      ),
    ),
  );
}

/// El sello de [amount]: un aro con la cifra (la pinta el motor).
class _StampMark extends StatelessWidget {
  const _StampMark({required this.amount, required this.size, required this.color});

  final int amount;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(
      painter: _RingPainter(color),
      child: Center(
        child: Text(
          UiStrings.groupThousands(amount),
          style: TextStyle(color: color, fontSize: size * 0.3, fontWeight: FontWeight.w800),
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.color, {this.dashed = false});

  final Color color;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.06;
    final c = size.center(Offset.zero);
    final r = size.width / 2 - p.strokeWidth;
    if (!dashed) {
      canvas.drawCircle(c, r, p);
      canvas.drawCircle(c, r * 0.78, p..strokeWidth = size.width * 0.025);
      return;
    }
    const n = 16;
    for (var i = 0; i < n; i += 1) {
      final a = 2 * math.pi * i / n;
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), a, math.pi / n, false, p);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.color != color || old.dashed != dashed;
}

/// Un sello dibujado a mano: torcido, con el borde irregular y la cifra mal hecha.
class _ForgedStampPainter extends CustomPainter {
  const _ForgedStampPainter(this.figure);

  final String figure;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-0.28);
    final p = Paint()
      ..color = EnvelopeInk.forged
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round;
    // Borde irregular: un polígono de radio variable.
    final path = Path();
    const n = 11;
    final r = size.width / 2 - 3;
    for (var i = 0; i <= n; i++) {
      final a = 2 * math.pi * i / n;
      final rr = r * (i.isEven ? 1.0 : 0.82) * (1 + 0.06 * math.sin(i * 2.3));
      final o = Offset(math.cos(a) * rr, math.sin(a) * rr * 0.86);
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(path, p);
    final tp = TextPainter(
      text: TextSpan(
        text: figure,
        style: hand(size.width * 0.3, color: EnvelopeInk.forged),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.skew(0.25, 0);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ForgedStampPainter old) => old.figure != figure;
}

/// Garabatos ilegibles (sin letras ni números): el secreto del papelito.
class _ScribblePainter extends CustomPainter {
  const _ScribblePainter({required this.seed, required this.lines});

  final int seed;
  final int lines;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    final p = Paint()
      ..color = TableInk.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var l = 0; l < lines; l++) {
      final y = size.height * (0.22 + 0.2 * l);
      final path = Path()..moveTo(size.width * 0.1, y);
      for (var x = size.width * 0.1; x < size.width * (0.75 - 0.15 * l); x += 5) {
        path.lineTo(x + 2.5, y - 2 - rnd.nextDouble() * 4);
        path.lineTo(x + 5, y + rnd.nextDouble() * 2);
      }
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(_ScribblePainter old) => old.seed != seed || old.lines != lines;
}

/// Las líneas del cuaderno del banquero: garabatos, cada una con el mismo sello pequeño. La
/// última, la del papelito, marcada al cobrarla otra vez.
class _BookPainter extends CustomPainter {
  const _BookPainter({required this.lines, required this.marked});

  final int lines;
  final bool marked;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(3);
    final ink = Paint()
      ..color = TableInk.ink.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    final top = size.height * 0.16;
    final step = (size.height * 0.7) / math.max(lines, 6);
    // La página derecha del cuaderno abierto.
    final left = size.width * 0.54;
    final right = size.width * 0.88;
    for (var i = 0; i < lines; i++) {
      final y = top + step * i;
      final path = Path()..moveTo(left, y);
      for (var x = left; x < right - 10; x += 4) {
        path.lineTo(x + 2, y - 1 - rnd.nextDouble() * 2);
        path.lineTo(x + 4, y);
      }
      canvas.drawPath(path, ink);
      canvas.drawCircle(Offset(right - 4, y - 1), 2.6, ink);
    }
    if (marked && lines > 0) {
      final y = top + step * (lines - 1);
      canvas.drawLine(
        Offset(left - 2, y - 1),
        Offset(right, y - 1),
        Paint()
          ..color = TableInk.ink
          ..strokeWidth = 1.8,
      );
    }
  }

  @override
  bool shouldRepaint(_BookPainter old) => old.lines != lines || old.marked != marked;
}

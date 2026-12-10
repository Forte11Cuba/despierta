// "La raya del precio" (`view: rope`, script.md §12.4.1, specs/01-melting-money.md §6): la misma
// imprenta y subasta de AuctionGame, vista desde arriba. Cada fajo de billetes es una columna que
// crece con sus pesos; una cuerda tensada cruza las columnas a la altura del precio. Con N pollos,
// la cuerda se queda a la altura del N-ésimo fajo más alto: los que llegan, se llevan pollo.
//
// Capas de la mesa (table_stage.dart) sobre un lienzo de 360 de ancho que llena el alto de la
// pantalla (640 o más). La placita (`images.stall`) es
// el fondo; pollo, billete, imprenta, manos del vendedor y pizarrita son piezas del kit, con
// marcador gris si aún no existen. Con animaciones reducidas, columnas y cuerda saltan a su sitio.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../engine/model.dart';
import '../../phone/ui_strings.dart';
import '../table/table_stage.dart';
import 'auction_game.dart';

const ropeHintDelay = Duration(seconds: 15);

// Distribución (prueba de la persona, 10 dic 2026): arriba, la pizarrita con el precio y la
// imprenta; debajo, los pollos de la placita, grandes y en el centro; abajo, los fajos y la cuerda,
// pegados encima del globo y los botones. El sitio del globo se reserva para el texto más largo del
// minijuego, así los fajos no saltan de un paso a otro.

/// Alto de los nombres y cifras bajo los fajos, en el lienzo.
const _labels = 80.0;

/// Dónde empiezan los pollos (su rótulo va justo encima).
const _goodsTop = 180.0;

/// Alto del globo como mucho (con scroll si no cabe), en la pantalla.
const _bubbleMax = 110.0;
const _ropeLeft = 14.0;
const _ropeRight = 346.0;

/// Columnas: ancho y separación.
const _colWidth = 48.0;
const _colStep = 82.0;

class AuctionRopeView extends StatefulWidget {
  const AuctionRopeView({
    super.key,
    required this.spec,
    required this.text,
    required this.onComplete,
    this.initialLog = const [],
    this.onLog,
    this.folder = '',
  });

  final AuctionSpec spec;
  final String Function(GText) text;
  final VoidCallback onComplete;

  /// Acciones ya hechas (se repiten al abrir: el minijuego se retoma a mitad).
  final List<String> initialLog;

  /// Cada acción del jugador, con todas las de antes (para guardarlas).
  final void Function(List<String> log)? onLog;
  final String folder;

  @override
  State<AuctionRopeView> createState() => _AuctionRopeViewState();
}

class _AuctionRopeViewState extends State<AuctionRopeView> {
  late final AuctionGame game = AuctionGame(widget.spec)..replay(widget.initialLog);

  /// Base de las columnas, su altura máxima y el alto de los pollos, en el lienzo: salen del alto
  /// de la pantalla en cada `build` (ver [_layout]).
  double _base = 440;
  double _tallest = 236;
  double _goods = 72;
  Timer? _hintTimer;
  bool _hint = false;

  /// Subastas vistas: la primera va más lenta, para que se entienda la cuerda.
  int _auctions = 0;

  /// La cifra más alta de todo el minijuego (pesos o precio): fija la escala de las columnas.
  late final int _max = () {
    var m = 1;
    void see(AuctionNumbers n) {
      for (final v in [n.price, ...n.pocket.values]) {
        if (v != null && v > m) m = v;
      }
    }

    for (final ph in widget.spec.phases) {
      see(ph.start);
      for (final s in ph.steps) {
        see(s.numbers);
      }
    }
    return m;
  }();

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheKit(context, ['pollo', 'billete', 'imprenta', 'imprenta-palanca', 'manos-vendedor', 'pizarrita']);
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  String t(GText g) => widget.text(g);
  String label(String k) => widget.spec.labels[k] == null ? '' : t(widget.spec.labels[k]!);
  String _items(int n) => '$n ${t(n == 1 ? widget.spec.one : widget.spec.many)}';

  double _h(num v) => (v / _max).clamp(0.0, 1.0) * _tallest;
  double _ropeY(num price) => _base - _h(price);

  void _arm() {
    _hintTimer?.cancel();
    _hint = false;
    if (game.waitingButton != null) {
      _hintTimer = Timer(ropeHintDelay, () {
        if (mounted) setState(() => _hint = true);
      });
    }
  }

  void _do(void Function() f) {
    final logged = game.log.length;
    setState(f);
    if (game.log.length != logged) widget.onLog?.call(List.of(game.log));
    _arm();
    if (game.finished) widget.onComplete();
  }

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

  String? get _hintKey => switch (game.waitingButton) {
    AuctionStepKind.predict => 'predict',
    AuctionStepKind.print => 'print',
    AuctionStepKind.auction => game.playerBids ? 'bid' : 'watch',
    AuctionStepKind.buy => 'buy',
    AuctionStepKind.finish => 'finish',
    _ => null,
  };

  /// Altura de cada cuerda fantasma de la predicción.
  double _ghost(String rope) => switch (rope) {
    'down' => _ropeY(game.price * 0.55),
    'up' => _ropeY(math.min(_max.toDouble(), game.price * 1.9)),
    _ => _ropeY(game.price),
  };

  /// Textos que puede llevar el globo: el más largo fija el sitio que se reserva.
  late final List<GText> _texts = [
    for (final ph in widget.spec.phases)
      for (final s in ph.steps) ...[?s.text, ?s.right, ?s.wrong],
  ];

  /// Reparte el alto: el globo y los botones abajo (en la pantalla), los fajos justo encima y los
  /// pollos con lo que sobre entre la imprenta y los fajos. Devuelve el alto del sitio del globo.
  double _layout(BuildContext context, Size size, double canvasHeight) {
    final scale = TableStage.scaleFor(size, canvasHeight);
    final width = size.width - 24;
    var bubble = 0.0;
    for (final g in _texts) {
      bubble = math.max(bubble, TableBubble.heightFor(context, text: t(g), width: width));
    }
    final zone = math.min(bubble, _bubbleMax) + 6 + 48; // 48: alto de [TableButton].
    final bottom = 10 + MediaQuery.paddingOf(context).bottom;
    _base = (size.height - bottom - zone) / scale - _labels - 4;
    // Los pollos, un 30 % de lo que queda (entre 60 y 100); los fajos, el resto.
    final free = _base - _goodsTop - 14;
    _goods = (free * 0.3).clamp(60.0, 100.0);
    _tallest = math.max(80.0, free - _goods);
    return zone;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = box.biggest;
      final canvas = TableStage.canvasHeightFor(size);
      final zone = _layout(context, size, canvas);
      return _build(context, canvas, zone);
    },
  );

  Widget _build(BuildContext context, double canvasHeight, double zone) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final s = game.current;
    final waiting = game.waitingButton;
    final speech = _speech;
    final hintKey = _hintKey;
    final hint = hintKey == null ? null : widget.spec.hints[hintKey];
    final title = game.currentPhase.title;
    final bidders = widget.spec.bidders;
    final result = game.result;
    final slow = _auctions <= 1 && result != null;
    final dur = still ? Duration.zero : Duration(milliseconds: slow ? 1600 : 700);
    final remember = s?.kind == AuctionStepKind.auction && game.showingResult ? s!.remember : null;

    final buttons = <Widget>[
      // Las opciones de la predicción, en una sola fila: son cortas, y así el sitio de abajo es el
      // mismo en todos los pasos.
      if (waiting == AuctionStepKind.predict)
        Row(
          children: [
            for (var i = 0; i < s!.options.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: TableButton(
                  t(s.options[i].text),
                  key: ValueKey('rope-predict-$i'),
                  onPressed: () => _do(() => game.choose(i)),
                ),
              ),
            ],
          ],
        ),
      if (waiting == AuctionStepKind.print)
        TableButton(label('print'), key: const ValueKey('rope-print'), onPressed: () => _do(game.print)),
      if (waiting == AuctionStepKind.auction)
        TableButton(
          game.playerBids ? label('bid') : label('watch'),
          key: ValueKey(game.playerBids ? 'rope-bid' : 'rope-watch'),
          onPressed: () => _do(() {
            _auctions++;
            game.auction();
          }),
        ),
      if (waiting == AuctionStepKind.buy)
        TableButton(label('buy'), key: const ValueKey('rope-buy'), onPressed: () => _do(game.buy)),
      if (waiting == AuctionStepKind.finish)
        TableButton(label('finish'), key: const ValueKey('rope-finish'), onPressed: () => _do(game.finish)),
    ];

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: game.waitsTap ? () => _do(game.tap) : null,
      child: TableStage(
        table: null,
        canvasHeight: canvasHeight,
        background: widget.spec.stall,
        folder: widget.folder,
        lamp: const Alignment(0, -1.4),
        objects: const [
          TableObject('manos-vendedor', Rect.fromLTWH(8, 52, 120, 70)),
          // La imprenta, grande y arriba, junto al precio: la que hace los pesos.
          TableObject('imprenta', Rect.fromLTWH(226, 44, 120, 116)),
        ],
        writing: [
          // La pizarrita del vendedor: el precio (el viejo, tachado).
          Positioned(
            left: 18,
            top: 58,
            width: 150,
            height: 78,
            child: TablePaper(
              key: const ValueKey('rope-slate'),
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label('price'), style: hand(14)),
                    if (game.previousPrice != null && game.previousPrice != game.price)
                      Text(
                        '${game.previousPrice}',
                        style: hand(15, color: TableInk.faded, decoration: TextDecoration.lineThrough),
                      ),
                    Text('${game.price} ${label('money')}', key: ValueKey('rope-price-${game.price}'), style: hand(22)),
                  ],
                ),
              ),
            ),
          ),
          // Los pollos de la placita, grandes y en el centro: lo que se disputan los fajos.
          Positioned(
            left: 10,
            top: _goodsTop - 24,
            width: 340,
            child: Text(
              '${label('goods')}: ${game.goods}',
              key: ValueKey('rope-goods-${game.goods}'),
              textAlign: TextAlign.center,
              style: hand(18, color: const Color(0xFFF4F1EA)),
            ),
          ),
          Positioned(
            left: 10,
            top: _goodsTop,
            width: 340,
            height: _goods,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < game.goods; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    // La pieza mide 237 × 320.
                    child: SizedBox(
                      width: _goods * 237 / 320,
                      height: _goods,
                      child: KitObject('pollo', width: _goods * 237 / 320),
                    ),
                  ),
              ],
            ),
          ),
          // Los fajos: una columna por vecino.
          for (var i = 0; i < bidders.length && i < 4; i++) ..._column(i, bidders[i], result, dur),
          // La cuerda del precio.
          AnimatedPositioned(
            key: const ValueKey('rope'),
            duration: dur,
            curve: Curves.easeInOut,
            left: _ropeLeft,
            top: _ropeY(game.price) - 2,
            width: _ropeRight - _ropeLeft,
            height: 4,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFD9C9A3),
                borderRadius: BorderRadius.circular(2),
                boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 2, offset: Offset(0, 2))],
              ),
            ),
          ),
          // Predicción: tres cuerdas fantasma que se tocan.
          if (waiting == AuctionStepKind.predict)
            for (var i = 0; i < s!.options.length; i++)
              if (s.options[i].rope != null)
                Positioned(
                  left: _ropeLeft,
                  top: _ghost(s.options[i].rope!) - 24,
                  width: _ropeRight - _ropeLeft,
                  height: 48,
                  child: GestureDetector(
                    key: ValueKey('rope-ghost-${s.options[i].rope}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _do(() => game.choose(i)),
                    child: Center(
                      child: CustomPaint(size: const Size.fromHeight(3), painter: const _DashPainter()),
                    ),
                  ),
                ),
          // `remember`: la cifra de antes, tachada junto al fajo.
          if (remember != null) ..._remember(remember),
        ],
        ui: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      // Expanded (no Flexible + Spacer): con el botón de pista, el título se
                      // quedaba con media fila y salía cortado ("La imprenta tiene due…").
                      Expanded(
                        child: title == null
                            ? const SizedBox.shrink()
                            : Text(
                                t(title),
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Color(0xFFE9E4D8), fontSize: 13),
                              ),
                      ),
                      if (hint != null)
                        IconButton(
                          key: const ValueKey('rope-hint'),
                          tooltip: UiStrings.hintButton,
                          onPressed: () => setState(() => _hint = true),
                          icon: const Icon(Icons.help_outline, color: Colors.white),
                        ),
                    ],
                  ),
                ),
                const Spacer(),
                // El sitio de abajo, de alto fijo: el globo arriba (pegado a los fajos), los
                // botones abajo. Si la pista no cabe con el globo, el globo hace scroll.
                SizedBox(
                  height: zone,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (speech != null) TableBubble(key: const ValueKey('rope-speech'), text: speech),
                              if (_hint && hint != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    t(hint),
                                    key: const ValueKey('rope-hint-text'),
                                    style: const TextStyle(color: Color(0xFFFFF3D6), fontSize: 14),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      ...buttons,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  double _x(int i) => 30 + i * _colStep;

  List<Widget> _column(int i, AuctionBidder b, AuctionResult? result, Duration dur) {
    final pocket = game.pocket[b.id] ?? 0;
    final bids = result?.bidders.contains(b.id);
    final won = result?.winners.contains(b.id) ?? false;
    final dim = bids == false;
    final h = _h(pocket);
    final name = b.player ? label('you') : (b.name == null ? b.id : t(b.name!));
    return [
      AnimatedPositioned(
        key: ValueKey('rope-column-${b.id}'),
        duration: dur,
        curve: Curves.easeOut,
        left: _x(i),
        top: _base - h,
        width: _colWidth,
        height: h,
        child: Opacity(
          opacity: dim ? 0.4 : 1,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF8FA394),
              border: Border.all(
                color: b.player ? const Color(0xFFFFF3D6) : const Color(0xFF4F6656),
                width: b.player ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(3),
            ),
            child: CustomPaint(painter: const _BillsPainter()),
          ),
        ),
      ),
      Positioned(
        left: _x(i) - 14,
        top: _base + 4,
        width: _colWidth + 28,
        child: Column(
          children: [
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: hand(15, color: const Color(0xFFF4F1EA)),
            ),
            if (game.previousPocket[b.id] != null)
              Text(
                '${game.previousPocket[b.id]}',
                style: hand(12, color: const Color(0xFFB8BDC2), decoration: TextDecoration.lineThrough),
              ),
            Text(
              '$pocket',
              key: ValueKey('rope-pocket-${b.id}-$pocket'),
              style: hand(17, color: const Color(0xFFF4F1EA)),
            ),
            if (bids == true)
              Text(
                won ? label('won') : label('lost'),
                key: ValueKey('rope-${won ? 'won' : 'lost'}-${b.id}'),
                maxLines: 2,
                textAlign: TextAlign.center,
                style: hand(12.5, color: won ? const Color(0xFF9FD3A5) : const Color(0xFFE6A39B)),
              ),
            if (b.player && game.bag > 0)
              Text(
                '${label('bag')}: ${_items(game.bag)}',
                key: const ValueKey('rope-bag'),
                maxLines: 2,
                textAlign: TextAlign.center,
                style: hand(12.5, color: const Color(0xFFFFF3D6)),
              ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _remember(AuctionRemember r) {
    final i = widget.spec.bidders.indexWhere((b) => b.id == r.bidder);
    if (i < 0) return const [];
    final y = _base - _h(r.amount);
    return [
      Positioned(
        key: const ValueKey('rope-remember'),
        left: _x(i) - 4,
        top: y - 1,
        width: _colWidth + 8,
        height: 2,
        child: const ColoredBox(color: Color(0xFFE6A39B)),
      ),
      Positioned(
        // Junto al fajo; sin salirse por la derecha.
        left: math.min(_x(i) + _colWidth + 6, tableSize.width - 174),
        top: y - 12,
        width: 170,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          color: const Color(0xCC15181B),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${r.amount} ',
                  style: hand(14, color: const Color(0xFFE6A39B), decoration: TextDecoration.lineThrough),
                ),
                TextSpan(
                  text: t(r.text),
                  style: hand(14, color: const Color(0xFFF4F1EA)),
                ),
              ],
            ),
          ),
        ),
      ),
    ];
  }
}

/// Rayas de billetes en la columna (sin cifras ni texto).
class _BillsPainter extends CustomPainter {
  const _BillsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0x664F6656)
      ..strokeWidth = 1;
    for (var y = size.height - 5; y > 0; y -= 6) {
      canvas.drawLine(Offset(2, y), Offset(size.width - 2, y), p);
    }
  }

  @override
  bool shouldRepaint(_BillsPainter old) => false;
}

/// Cuerda fantasma: discontinua y pálida.
class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xBBF4F1EA)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var x = 0.0; x < size.width; x += 16) {
      canvas.drawLine(Offset(x, 0), Offset(math.min(x + 9, size.width), 0), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}

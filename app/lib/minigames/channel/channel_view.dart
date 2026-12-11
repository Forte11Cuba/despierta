// Interfaz de "Dos cubos" (script.md §12.8, specs/04-the-lightning.md §5), plano "mesa" de día: el
// banco de Tomás (la viñeta `images.background`, oscurecida como mucho un 40 %), sus manos entrando
// por el borde de arriba y las del jugador por el de abajo, y "La cadena" arriba a la izquierda: una
// página de cuaderno (papel cuadriculado y letra a mano, como las páginas del capítulo 2) con la
// línea de abrir arriba, la de cerrar abajo y los renglones de en medio vacíos. En el centro, tres
// momentos:
//
//   1. La caja fuerte (`kit/caja-abierta`, `kit/caja-cerrada`) con una llave junto a cada mano
//      (`kit/llave-1` la tuya, `kit/llave-2` la del otro) y las monedas de cada uno (círculos
//      naranjas: son sats). Al abrir: las monedas entran, sale la hoja del reparto
//      (`kit/hoja-doblada`), firman los dos, la caja se cierra, giran las llaves, la cadena escribe
//      y la hoja se vuelve dos copias, una junto a cada mano.
//   2. Los cubos de tamaños (`water`): `kit/cubo-1…N` en fila, con su escala, y "N litros" debajo.
//   3. Dos cubos iguales (la capacidad elegida), dibujados por el motor en corte (decidido el 9 dic
//      2026 tras jugarlo): metal gris con contorno negro, el frente abierto y el agua azul dentro, a
//      su nivel exacto. Unidos por un tubo por el que se ve correr el agua en cada pago. Al elegir,
//      la pieza `kit/cubo-N-lleno` se funde con ellos. En cada pago, las dos libretas tachan el
//      reparto anterior y apuntan el nuevo debajo. Al cerrar, la caja vuelve y se abre con las dos
//      llaves; cada uno se lleva sus monedas.
//
// Los globos van abajo, con una flecha y un botón redondo para seguir (como en "La ruta"). Las
// secuencias (abrir, elegir, cerrar) avanzan a golpes cortos; con animaciones reducidas, se saltan.
// Sin arrastres ni cronómetro; no se puede perder. Lienzo de 360×640 dp.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../bitcoin_apps/naranjita/lightning/bucket.dart' show BucketColors;
import '../../engine/model.dart';
import '../../phone/ui_strings.dart';
import '../table/table_stage.dart';
import 'channel_game.dart';

/// Tiempo ante un botón hasta mostrar su pista.
const channelHintDelay = Duration(seconds: 15);

/// Un golpe de las secuencias de abrir, elegir y cerrar.
const channelBeat = Duration(milliseconds: 650);

/// Movimiento de las piezas entre dos golpes.
const _move = Duration(milliseconds: 450);

// Dónde va cada cosa en el lienzo de 360×640.
const _otherHands = Rect.fromLTWH(126, 0, 200, 151);
// Las manos del jugador van en el lienzo de abajo (TableStage.bottom): x y ancho (en proporción
// con las de Tomás y como en "La lata con candado", para no invadir los globos en 16:9).
const _youHandsLeft = 90.0, _youHandsWidth = 180.0;
const _chain = Rect.fromLTWH(4, 6, 120, 142);
const _otherKey = Rect.fromLTWH(318, 100, 28, 51);
const _youKey = Rect.fromLTWH(30, 432, 34, 63);
const _otherCoins = Rect.fromLTWH(196, 150, 130, 64);
// A la derecha de la caja: al subir a la boca (o bajar de ella) no pasan por encima del frente.
const _youCoins = Rect.fromLTWH(230, 388, 150, 64);
// Dentro de la caja abierta, más pequeñas (lejos): primero, sobre la boca, sin tocar el frente
// (`_boxCoinsOver`); después, un poco más abajo, con la fila de delante tapada por el frente.
const _boxCoinsOver = Rect.fromLTWH(149, 284, 67, 24);
const _boxCoinsIn = Rect.fromLTWH(149, 297, 67, 24);
// Las libretas (los nombres arriba y tres renglones): algo más grandes que la hoja firmada.
const _otherCopy = Rect.fromLTWH(266, 148, 90, 84);
const _youCopy = Rect.fromLTWH(264, 392, 90, 84);
const _signing = Rect.fromLTWH(126, 206, 108, 104);
const _boxOpen = Rect.fromLTWH(95, 222, 170, 150);
const _boxShut = Rect.fromLTWH(95, 262, 170, 110);

/// Las dos cerraduras de `kit/caja-cerrada` (fracciones de la pieza).
const _locks = [Offset(0.43, 0.65), Offset(0.72, 0.65)];

/// Tamaño en píxeles de `kit/cubo-1…4`: guardan la escala relativa (1, 10, 20 y 500 litros).
const _bucketPx = [Size(142, 247), Size(216, 254), Size(277, 319), Size(492, 386)];

/// Pieza del kit del cubo [i] (0 = el más pequeño). Más allá de la cuarta, un marcador gris.
String _bucketKit(int i, {bool full = false}) => 'cubo-${i + 1}${full ? '-lleno' : ''}';
Size _bucketSize(int i) => i < _bucketPx.length ? _bucketPx[i] : const Size(400, 400);

class ChannelView extends StatefulWidget {
  const ChannelView({
    super.key,
    required this.spec,
    required this.text,
    required this.onComplete,
    this.initialLog = const [],
    this.onLog,
    this.folder = '',
    this.gender = 'n',
  });

  final ChannelSpec spec;
  final String Function(GText) text;
  final VoidCallback onComplete;
  final List<String> initialLog;
  final void Function(List<String> log)? onLog;
  final String folder;
  final String gender;

  @override
  State<ChannelView> createState() => _ChannelViewState();
}

class _ChannelViewState extends State<ChannelView> {
  late final ChannelGame game = ChannelGame(widget.spec)..replay(widget.initialLog);
  Timer? _hintTimer;
  Timer? _seqTimer;
  bool _hint = false;

  /// Secuencia en marcha (`open`, `pick`, `close`), su golpe y cuántos tiene.
  String? _seq;
  int _beat = 0;
  int _beats = 0;

  /// Veces que se tocó **Pasar** sin agua bastante (el botón tiembla).
  int _shake = 0;

  bool get _busy => _seq != null;
  bool get _reduce => MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  Duration get _moveTime => _reduce ? Duration.zero : _move;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheKit(context, [
      'caja-abierta',
      'caja-cerrada',
      'llave-1',
      'llave-2',
      'hoja-doblada',
      for (var i = 0; i < 4; i++) ...[_bucketKit(i), _bucketKit(i, full: true)],
      playerHands(widget.gender, 'apoyadas'),
      neighborHands(widget.spec.otherId, 'apoyadas'),
    ]);
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _seqTimer?.cancel();
    super.dispose();
  }

  String t(GText g) => widget.text(g);
  String label(String k) => widget.spec.labels[k] == null ? '' : t(widget.spec.labels[k]!);
  String name(String id) => id == channelYou ? label('you') : t(widget.spec.otherName);

  /// "10 monedas", "1 moneda". REVISAR: el singular quita la "s" final de la etiqueta del guion
  /// (`coins`, `unit`), que solo trae el plural.
  String count(int n, String k) {
    final l = label(k);
    return '$n ${n == 1 && l.endsWith('s') ? l.substring(0, l.length - 1) : l}';
  }

  void _arm() {
    _hintTimer?.cancel();
    _hint = false;
    if (game.waitsButton && !_busy) {
      _hintTimer = Timer(channelHintDelay, () {
        if (mounted) setState(() => _hint = true);
      });
    }
  }

  void _do(void Function() f, {String? seq, int beats = 0}) {
    if (_busy) return;
    final before = game.step;
    final logged = game.log.length;
    setState(f);
    if (game.log.length != logged) widget.onLog?.call(List.of(game.log));
    if (seq != null && game.step != before && !_reduce) _start(seq, beats);
    if (game.step != before) _arm();
    if (game.done) widget.onComplete();
  }

  void _start(String seq, int beats) {
    _seqTimer?.cancel();
    _hintTimer?.cancel();
    setState(() {
      _seq = seq;
      _beat = 0;
      _beats = beats;
    });
    _seqTimer = Timer.periodic(channelBeat, (timer) {
      if (!mounted) return timer.cancel();
      setState(() {
        _beat++;
        if (_beat >= _beats) {
          timer.cancel();
          _seq = null;
        }
      });
      if (_seq == null) _arm();
    });
  }

  void _pay() {
    final s = game.current;
    if (s != null && s.kind == ChannelStepKind.pay && !game.canPay(s)) _shake++;
    _do(game.pay);
  }

  @override
  Widget build(BuildContext context) {
    final s = game.current;
    final fb = game.feedback;
    final other = widget.spec.otherId;
    final hint = !_busy && _hint && game.hintKey != null ? widget.spec.hints[game.hintKey] : null;

    // Golpe de las secuencias (9: ya pasó; -1: aún no).
    final ob = _seq == 'open' ? _beat : (game.sheets > 0 ? 9 : -1);
    final cb = _seq == 'close' ? _beat : (game.closed ? 9 : -1);
    final row = s?.kind == ChannelStepKind.water || _seq == 'pick';
    final buckets = !row && game.picked != null && !game.closed;

    // Abajo: quien habla.
    Widget? bubble;
    var talk = false;
    if (!_busy) {
      if (fb != null) {
        bubble = TableBubble(
          key: const ValueKey('channel-feedback'),
          name: name(fb.name),
          text: t(fb.text),
          more: true,
        );
        talk = true;
      } else if (s?.kind == ChannelStepKind.say) {
        bubble = TableBubble(
          key: const ValueKey('channel-say'),
          name: name(s!.say!.name),
          text: t(s.say!.text),
          more: true,
        );
        talk = true;
      } else if (s?.kind == ChannelStepKind.ask) {
        bubble = TableBubble(key: const ValueKey('channel-ask'), name: name(s!.ask!.name), text: t(s.ask!.text));
      } else if (s?.kind == ChannelStepKind.pay && s!.from != channelYou) {
        talk = true; // Paga el otro: un toque.
      }
    }

    final buttons = <Widget>[];
    if (!_busy && game.waitsButton) {
      switch (s!.kind) {
        case ChannelStepKind.open:
          buttons.add(
            TableButton(
              label('open'),
              key: const ValueKey('channel-open'),
              onPressed: () => _do(game.open, seq: 'open', beats: 7),
            ),
          );
        case ChannelStepKind.pay:
          buttons.add(_payButton(s, enabled: true));
        case ChannelStepKind.ask:
          buttons.add(
            Row(
              children: [
                for (var i = 0; i < s.options.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: TableButton(
                      t(s.options[i].text),
                      key: ValueKey('channel-option-$i'),
                      onPressed: () => _do(() => game.answer(i)),
                    ),
                  ),
                ],
              ],
            ),
          );
        case ChannelStepKind.close:
          buttons.add(
            TableButton(
              label('close'),
              key: const ValueKey('channel-close'),
              onPressed: () => _do(game.close, seq: 'close', beats: 4),
            ),
          );
        case ChannelStepKind.finish:
          buttons.add(
            TableButton(label('finish'), key: const ValueKey('channel-finish'), onPressed: () => _do(game.finish)),
          );
        case ChannelStepKind.water || ChannelStepKind.say:
          break;
      }
    } else if (!_busy && fb != null && s?.kind == ChannelStepKind.pay && s!.from == channelYou) {
      // El pago que no cabe: el botón se queda, apagado y temblando, bajo el "no" del otro.
      buttons.add(_payButton(s, enabled: false));
    }

    final youSheet = game.sheet;
    return GestureDetector(
      key: const ValueKey('channel-table'),
      behavior: HitTestBehavior.opaque,
      onTap: _busy || game.waitsButton ? null : () => _do(game.tap),
      child: TableStage(
        table: null,
        background: widget.spec.background,
        backgroundDim: const Color(0x59000000),
        folder: widget.folder,
        lamp: const Alignment(0, -0.2),
        objects: [TableObject(neighborHands(other, 'apoyadas'), _otherHands)],
        // Las manos del jugador entran por el borde de abajo de la pantalla, como las del otro por
        // el de arriba (en todas las vistas: caja, fila de cubos y cubos dibujados).
        bottom: [PlayerHandsAtEdge(playerHands(widget.gender, 'apoyadas'), left: _youHandsLeft, width: _youHandsWidth)],
        writing: [
          // La cadena.
          Positioned.fromRect(
            rect: _chain,
            child: _ChainPage(title: label('chain'), lines: _chainLines(ob, cb)),
          ),
          // Al elegir, la pieza `kit/cubo-N-lleno` se funde con los dos cubos dibujados.
          if (row || buckets)
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: _moveTime,
                child: row
                    ? Stack(key: const ValueKey('channel-row'), children: _waterRow(s))
                    : Stack(key: const ValueKey('channel-drawn'), children: _buckets()),
              ),
            )
          else
            ..._safe(ob, cb),
          // Las libretas, una junto a cada mano (tras abrir y hasta cerrar): en cada pago, las dos
          // tachan el reparto anterior y apuntan el nuevo debajo (decidido el 10 dic 2026).
          if (youSheet != null && ob >= 6 && cb < 0) ...[
            for (final (id, rect) in [(channelYou, _youCopy), (other, _otherCopy)])
              Positioned.fromRect(
                rect: rect,
                child: _Notebook(
                  key: ValueKey('channel-copy-$id'),
                  id: id,
                  names: (label('you'), name(other)),
                  history: [for (final h in game.sheetHistory) (h[channelYou] ?? 0, h[other] ?? 0)],
                  animate: !_reduce,
                ),
              ),
          ],
        ],
        ui: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 40,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: game.waitsButton && !_busy
                        ? IconButton(
                            key: const ValueKey('channel-hint'),
                            tooltip: UiStrings.hintButton,
                            onPressed: () => setState(() => _hint = true),
                            icon: const Icon(Icons.help_outline, color: Colors.white),
                          )
                        : null,
                  ),
                ),
                const Spacer(),
                if (hint != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TableBubble(key: const ValueKey('channel-hint-text'), text: t(hint)),
                  ),
                if (bubble != null || talk)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: bubble == null
                              ? const SizedBox.shrink()
                              : ConstrainedBox(
                                  constraints: const BoxConstraints(maxHeight: 120),
                                  child: SingleChildScrollView(child: bubble),
                                ),
                        ),
                        if (talk) ...[
                          const SizedBox(width: 8),
                          TableNextButton(
                            key: const ValueKey('channel-next'),
                            tooltip: UiStrings.tableNext,
                            onPressed: () => _do(game.tap),
                          ),
                        ],
                      ],
                    ),
                  ),
                ...buttons,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _payButton(ChannelStep s, {required bool enabled}) => TweenAnimationBuilder<double>(
    key: ValueKey('channel-pay-shake-$_shake'),
    tween: Tween(begin: _shake == 0 || _reduce ? 1 : 0, end: 1),
    duration: const Duration(milliseconds: 420),
    builder: (context, v, child) =>
        Transform.translate(offset: Offset(math.sin(v * math.pi * 6) * 8 * (1 - v), 0), child: child),
    child: TableButton(
      '${label('pay')} ${s.amount}',
      key: const ValueKey('channel-pay'),
      onPressed: enabled ? _pay : null,
    ),
  );

  /// Las líneas de la cadena que ya se ven: la de abrir y la de cerrar.
  (String?, String?) _chainLines(int ob, int cb) {
    final l = game.chainLines;
    return (ob >= 6 && l.isNotEmpty ? t(l.first) : null, cb >= 3 && l.length > 1 ? t(l[1]) : null);
  }

  /// Momento 1: la caja fuerte, las llaves, las monedas y la hoja que se firma.
  List<Widget> _safe(int ob, int cb) {
    final other = widget.spec.otherId;
    final shut = (ob >= 4 && cb < 0) || (cb >= 0 && cb < 2);
    final atLock = (ob == 4 || ob == 5) || (cb == 0 || cb == 1);
    final turned = ob == 5 || cb == 1;
    final box = shut ? _boxShut : _boxOpen;
    Rect lockRect(int i, Size size) {
      final c = Offset(_boxShut.left + _locks[i].dx * _boxShut.width, _boxShut.top + _locks[i].dy * _boxShut.height);
      return Rect.fromLTWH(c.dx - size.width / 2, c.dy - size.height * 0.78, size.width, size.height);
    }

    // Las monedas: junto a cada mano, dentro de la caja abierta o, cerrada, sin verse. Dentro, el
    // frente de la caja se pinta por delante (`_BoxFront`): asoman por la boca. Al guardarlas, el
    // primer golpe las deja sobre la boca, por encima de todo (así no cruzan el frente al subir), y
    // el siguiente las baja dentro. Fuera, siempre por encima de la caja.
    final total = game.total;
    final youIn = ob >= 0 && ob <= 3;
    final bothIn = cb == 2;
    final out = ob < 0 || cb >= 3;
    final inside = (youIn && ob >= 1) || bothIn;
    final youCoins = out ? game.jars[channelYou] ?? 0 : total;
    final otherCoins = out ? game.jars[other] ?? 0 : 0;
    // Con clave: al pasar de encima a debajo del frente (otro sitio de la lista), no se reinician.
    final youPile = (out || youIn || bothIn)
        ? _CoinsAt(
            key: const ValueKey('channel-coins-at-tu'),
            duration: _moveTime,
            rect: out ? _youCoins : (inside ? _boxCoinsIn : _boxCoinsOver),
            child: _Coins(
              key: ValueKey('channel-coins-tu-$youCoins'),
              n: youCoins,
              label: out ? count(youCoins, 'coins') : null,
              fadeIn: _moveTime,
            ),
          )
        : null;
    // Las del otro: fuera, aunque sean 0 (se ve que no tiene nada en juego).
    final otherPile = (out || bothIn || youIn)
        ? _CoinsAt(
            key: ValueKey('channel-coins-at-$other'),
            duration: _moveTime,
            rect: bothIn ? _boxCoinsIn : _otherCoins,
            child: _Coins(
              key: ValueKey('channel-coins-$other-$otherCoins'),
              n: bothIn ? 0 : otherCoins,
              label: bothIn ? null : count(otherCoins, 'coins'),
              fadeIn: _moveTime,
            ),
          )
        : null;
    return [
      Positioned.fromRect(
        rect: box,
        child: KitObject(
          shut ? 'caja-cerrada' : 'caja-abierta',
          key: ValueKey('channel-box-${shut ? 'shut' : 'open'}'),
          width: box.width,
        ),
      ),
      if (inside) ...[?youPile, ?otherPile],
      // El frente de la caja abierta, otra vez, recortado: tapa lo que está dentro.
      if (!shut)
        Positioned.fromRect(
          key: const ValueKey('channel-box-front'),
          rect: box,
          child: IgnorePointer(
            child: ClipPath(
              clipper: const _BoxFront(),
              child: KitObject('caja-abierta', width: box.width),
            ),
          ),
        ),
      if (!inside) ...[?youPile, ?otherPile],
      // Las llaves: junto a cada mano; al cerrar o abrir, en su cerradura, y giran.
      for (final (i, kit, home) in [(0, 'llave-1', _youKey), (1, 'llave-2', _otherKey)])
        AnimatedPositioned.fromRect(
          duration: _moveTime,
          rect: atLock ? lockRect(i, home.size * 0.8) : home,
          child: AnimatedRotation(
            turns: turned ? 0.25 : 0,
            duration: _moveTime,
            child: KitObject(kit, key: ValueKey('channel-key-$i'), width: home.width),
          ),
        ),
      // La hoja del reparto: sale, la firman los dos y se cierra la caja; luego, dos copias.
      if (ob >= 1 && ob <= 5 && game.sheet != null)
        Positioned.fromRect(
          rect: _signing,
          child: _Sheet(
            key: const ValueKey('channel-signing'),
            lines: ['${label('you')} ${game.total}', '${name(other)} 0'],
            signed: ob >= 3 ? 2 : (ob >= 2 ? 1 : 0),
          ),
        ),
    ];
  }

  /// Momento 2: los cubos de tamaños, en fila y con su escala; debajo, "N litros".
  List<Widget> _waterRow(ChannelStep? s) {
    final sizes = s?.kind == ChannelStepKind.water ? s!.sizes : _lastWater?.sizes ?? const <int>[];
    if (sizes.isEmpty) return const [];
    const gap = 6.0, width = 344.0, bottom = 350.0, minSlot = 66.0;
    final px = [for (var i = 0; i < sizes.length; i++) _bucketSize(i)];
    // Cada cubo, con su escala; los pequeños ocupan al menos [minSlot] para que su cifra se lea.
    double slot(int i, double sc) => math.max(px[i].width * sc, minSlot);
    double row(double sc) => [for (var i = 0; i < px.length; i++) slot(i, sc)].reduce((a, b) => a + b);
    var scale = 150 / px.map((p) => p.height).reduce(math.max);
    while (scale > 0.05 && row(scale) + gap * (sizes.length - 1) > width) {
      scale *= 0.97;
    }
    final used = row(scale) + gap * (sizes.length - 1);
    var x = 8 + (width - used) / 2;
    final picking = _seq == 'pick';
    final out = <Widget>[];
    for (var i = 0; i < sizes.length; i++) {
      final w = px[i].width * scale, h = px[i].height * scale, sw = slot(i, scale);
      final chosen = game.picked == sizes[i];
      out.add(
        Positioned(
          left: x,
          top: bottom - h,
          width: sw,
          height: h + 30,
          child: AnimatedOpacity(
            opacity: picking && !chosen ? 0 : 1,
            duration: _moveTime,
            child: GestureDetector(
              key: ValueKey('channel-bucket-${sizes[i]}'),
              behavior: HitTestBehavior.opaque,
              onTap: picking ? null : () => _do(() => game.pickBucket(sizes[i]), seq: 'pick', beats: 2),
              child: Column(
                children: [
                  SizedBox(
                    width: w,
                    height: h,
                    child: KitObject(_bucketKit(i, full: chosen), width: w),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topCenter,
                      child: Text(
                        count(sizes[i], 'unit'),
                        style: hand(17, color: Colors.white).copyWith(shadows: _shadow),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      x += sw + gap;
    }
    return out;
  }

  ChannelStep? get _lastWater => widget.spec.steps.where((s) => s.kind == ChannelStepKind.water).firstOrNull;

  /// Momento 3: dos cubos iguales (la capacidad elegida), dibujados en corte por el motor y unidos
  /// por un tubo, con el agua de cada uno.
  List<Widget> _buckets() {
    final other = widget.spec.otherId;
    final cubes = game.cubes ?? const {};
    final cap = game.picked ?? game.total;
    final total = game.total;
    final you = cubes[channelYou] ?? 0;
    const w = 124.0, h = 150.0, bottom = 364.0;
    final left = Rect.fromLTWH(30, bottom - h, w, h), right = Rect.fromLTWH(330 - w, bottom - h, w, h);
    return [
      Positioned.fill(
        child: TweenAnimationBuilder<double>(
          key: const ValueKey('channel-buckets'),
          tween: Tween(end: you.toDouble()),
          duration: _reduce ? Duration.zero : const Duration(milliseconds: 900),
          curve: Curves.easeInOut,
          builder: (context, f, _) => CustomPaint(
            painter: _BucketsPainter(
              left: left,
              right: right,
              you: cap == 0 ? 0 : f / cap,
              other: cap == 0 ? 0 : (total - f) / cap,
              flow: f,
              flowing: (f - you).abs() > 0.01,
            ),
          ),
        ),
      ),
      for (final (id, rect) in [(channelYou, left), (other, right)])
        Positioned(
          left: rect.left - 20,
          top: bottom + 4,
          width: rect.width + 40,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${name(id)}: ${cubes[id] ?? 0}',
              key: ValueKey('channel-${id == channelYou ? 'you' : 'other'}-${cubes[id] ?? 0}'),
              style: hand(21, color: Colors.white).copyWith(shadows: _shadow),
              semanticsLabel: '${name(id)}: ${count(cubes[id] ?? 0, 'unit')}',
            ),
          ),
        ),
    ];
  }
}

const _shadow = [Shadow(color: Color(0xCC000000), blurRadius: 4, offset: Offset(0, 1))];

/// "La cadena": una página de cuaderno con el título, la línea de abrir arriba, renglones vacíos
/// en medio y la de cerrar abajo.
class _ChainPage extends StatelessWidget {
  const _ChainPage({required this.title, required this.lines});

  final String title;
  final (String?, String?) lines;

  @override
  Widget build(BuildContext context) {
    final (open, close) = lines;
    return TablePaper(
      key: const ValueKey('channel-chain'),
      padding: const EdgeInsets.fromLTRB(8, 5, 6, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: hand(17, color: TableInk.faded), maxLines: 1),
          const SizedBox(height: 2),
          SizedBox(
            height: 20,
            child: open == null
                ? null
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(open, key: const ValueKey('channel-chain-open'), style: hand(15)),
                  ),
          ),
          const Spacer(),
          SizedBox(
            height: 38,
            child: close == null
                ? null
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomLeft,
                    child: SizedBox(
                      width: 104,
                      child: Text(close, key: const ValueKey('channel-chain-close'), style: hand(14.5)),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// La hoja del reparto (`kit/hoja-doblada`) con lo de cada uno y las firmas, escritas por el motor.
class _Sheet extends StatelessWidget {
  const _Sheet({super.key, required this.lines, required this.signed});

  final List<String> lines;

  /// Firmas ya puestas (0, 1 o 2).
  final int signed;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      return Stack(
        fit: StackFit.expand,
        children: [
          KitObject('hoja-doblada', width: w, fit: BoxFit.fill),
          Padding(
            padding: EdgeInsets.fromLTRB(w * 0.1, w * 0.08, w * 0.1, w * 0.08),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final l in lines)
                  Expanded(
                    flex: 3,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(l, style: hand(16)),
                    ),
                  ),
                Expanded(
                  flex: 4,
                  child: Row(
                    children: [
                      for (var i = 0; i < 2; i++)
                        Expanded(
                          child: AnimatedOpacity(
                            opacity: signed > i ? 1 : 0,
                            duration: const Duration(milliseconds: 250),
                            child: CustomPaint(painter: _SignaturePainter(i)),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

/// Una libreta junto a cada mano: los nombres arriba, en dos columnas, y debajo los repartos
/// firmados, uno por renglón. Se ven como mucho los [_notebookRows] últimos; los anteriores al
/// último, tachados con una línea de bolígrafo. Un reparto nuevo tacha el anterior y se escribe
/// debajo (con animaciones reducidas, sin animación). El renglón del último lleva la clave
/// `channel-copy-<id>-<tú>-<otro>`.
class _Notebook extends StatefulWidget {
  const _Notebook({super.key, required this.id, required this.names, required this.history, required this.animate});

  final String id;
  final (String, String) names;

  /// Todos los repartos (tú, el otro), en orden.
  final List<(int, int)> history;
  final bool animate;

  @override
  State<_Notebook> createState() => _NotebookState();
}

/// Renglones de reparto que caben en la libreta.
const _notebookRows = 3;

/// Lo que tarda en tacharse un renglón y en escribirse el siguiente.
const _strikeTime = Duration(milliseconds: 350);
const _writeTime = Duration(milliseconds: 900);

class _NotebookState extends State<_Notebook> {
  /// Repartos que ya estaban apuntados al aparecer la libreta (al retomar): sin animación.
  late final int _seen = widget.history.length;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      final h = widget.history;
      final first = math.max(0, h.length - _notebookRows);
      Widget cell(String text, TextStyle style) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(text, style: style),
          ),
        ),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          KitObject('hoja-doblada', width: w, fit: BoxFit.fill),
          Padding(
            padding: EdgeInsets.fromLTRB(w * 0.1, w * 0.07, w * 0.1, w * 0.07),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 3,
                  child: Row(children: [cell(widget.names.$1, hand(14)), cell(widget.names.$2, hand(14))]),
                ),
                for (var slot = 0; slot < _notebookRows; slot++)
                  Expanded(
                    flex: 3,
                    child: first + slot < h.length
                        ? _NotebookRow(
                            key: ValueKey('channel-copy-${widget.id}-row-${first + slot}'),
                            tag: first + slot == h.length - 1
                                ? ValueKey('channel-copy-${widget.id}-${h.last.$1}-${h.last.$2}')
                                : null,
                            cells: [cell('${h[first + slot].$1}', hand(16)), cell('${h[first + slot].$2}', hand(16))],
                            struck: first + slot < h.length - 1,
                            write: widget.animate && first + slot >= _seen,
                            animate: widget.animate,
                          )
                        : const SizedBox.shrink(),
                  ),
                Expanded(
                  flex: 2,
                  child: Row(
                    children: [for (var i = 0; i < 2; i++) Expanded(child: CustomPaint(painter: _SignaturePainter(i)))],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

/// Un renglón de la libreta: se escribe de izquierda a derecha si [write] y se tacha cuando
/// [struck] pasa a verdadero (con [animate], la línea cruza de un lado a otro).
class _NotebookRow extends StatelessWidget {
  const _NotebookRow({
    super.key,
    this.tag,
    required this.cells,
    required this.struck,
    required this.write,
    required this.animate,
  });

  /// Clave del renglón del último reparto (para los tests).
  final Key? tag;
  final List<Widget> cells;
  final bool struck;
  final bool write;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final row = Row(key: tag, children: cells);
    final written = write
        ? TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: _writeTime,
            // Primero se tacha el anterior; luego se escribe este.
            curve: const Interval(0.35, 1),
            builder: (context, f, child) => ClipRect(
              child: Align(alignment: Alignment.centerLeft, widthFactor: f, child: child),
            ),
            child: row,
          )
        : row;
    final s = struck ? 1.0 : 0.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: s, end: s),
      duration: animate ? _strikeTime : Duration.zero,
      builder: (context, f, child) => CustomPaint(foregroundPainter: f > 0 ? _StrikePainter(f) : null, child: child),
      child: written,
    );
  }
}

/// La línea de bolígrafo que tacha un renglón, dibujada hasta la fracción [f].
class _StrikePainter extends CustomPainter {
  const _StrikePainter(this.f);

  final double f;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Paint()
      ..color = TableInk.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, h / 9)
      ..strokeCap = StrokeCap.round;
    // Un trazo algo torcido, como a mano: sube un poco de izquierda a derecha.
    final a = Offset(w * 0.02, h * 0.6), b = Offset(w * 0.98, h * 0.45);
    canvas.drawLine(a, Offset.lerp(a, b, f)!, p);
  }

  @override
  bool shouldRepaint(_StrikePainter old) => old.f != f;
}

/// Una firma a mano: un garabato distinto para cada uno (0 el jugador, 1 el otro).
class _SignaturePainter extends CustomPainter {
  const _SignaturePainter(this.who);

  final int who;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Paint()
      ..color = who == 0 ? const Color(0xFF2A4A8A) : TableInk.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, h / 8)
      ..strokeCap = StrokeCap.round;
    final path = Path()..moveTo(w * 0.08, h * 0.7);
    if (who == 0) {
      path
        ..cubicTo(w * 0.2, h * 0.1, w * 0.3, h * 0.1, w * 0.32, h * 0.6)
        ..cubicTo(w * 0.36, h * 0.95, w * 0.5, h * 0.2, w * 0.6, h * 0.5)
        ..cubicTo(w * 0.7, h * 0.8, w * 0.8, h * 0.3, w * 0.92, h * 0.45);
    } else {
      path
        ..lineTo(w * 0.22, h * 0.25)
        ..lineTo(w * 0.3, h * 0.72)
        ..cubicTo(w * 0.45, h * 0.15, w * 0.55, h * 0.9, w * 0.68, h * 0.4)
        ..quadraticBezierTo(w * 0.8, h * 0.2, w * 0.92, h * 0.65);
    }
    canvas.drawPath(path, p);
    canvas.drawLine(Offset(w * 0.04, h * 0.88), Offset(w * 0.96, h * 0.88), p..strokeWidth = math.max(0.6, h / 30));
  }

  @override
  bool shouldRepaint(_SignaturePainter old) => old.who != who;
}

/// Un montón de monedas que va de un sitio a otro de la mesa sin cruzar por encima del frente de la
/// caja: al subir (a la caja), primero sube y luego se mueve de lado; al bajar, al revés.
class _CoinsAt extends StatelessWidget {
  const _CoinsAt({super.key, required this.rect, required this.duration, required this.child});

  final Rect rect;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Rect?>(
    tween: _CoinsPath(end: rect),
    duration: duration,
    builder: (context, r, child) => Positioned.fromRect(rect: r ?? rect, child: child!),
    child: child,
  );
}

class _CoinsPath extends Tween<Rect?> {
  _CoinsPath({super.end});

  @override
  Rect? lerp(double t) {
    final b = begin, e = end;
    if (b == null || e == null) return e;
    final up = e.top < b.top;
    const first = Interval(0, 0.6, curve: Curves.easeOut), last = Interval(0.4, 1, curve: Curves.easeInOut);
    final tx = (up ? last : first).transform(t);
    final ty = (up ? first : last).transform(t);
    double at(double a, double z, double k) => a + (z - a) * k;
    return Rect.fromLTRB(
      at(b.left, e.left, tx),
      at(b.top, e.top, ty),
      at(b.right, e.right, tx),
      at(b.bottom, e.bottom, ty),
    );
  }
}

/// El frente y el lado izquierdo de `kit/caja-abierta` (lo que queda por delante de la boca), en
/// fracciones de la pieza de 408×359: el borde es la línea de dentro del canto claro del frente.
class _BoxFront extends CustomClipper<Path> {
  const _BoxFront();

  static const _w = 408.0, _h = 359.0;
  static const _points = [
    Offset(0, 170),
    Offset(24, 170),
    Offset(78, 240),
    Offset(398, 204),
    Offset(408, 204),
    Offset(408, 359),
    Offset(0, 359),
  ];

  @override
  Path getClip(Size size) =>
      Path()..addPolygon([for (final p in _points) Offset(p.dx / _w * size.width, p.dy / _h * size.height)], true);

  @override
  bool shouldReclip(_BoxFront old) => false;
}

/// Un montón de monedas naranjas (son sats), en filas de 5, y debajo "N monedas".
class _Coins extends StatelessWidget {
  const _Coins({super.key, required this.n, this.label, this.fadeIn = Duration.zero});

  final int n;
  final String? label;

  /// La etiqueta aparece al final de este tiempo (el del movimiento): así no se ve sobre la caja
  /// mientras las monedas salen de ella.
  final Duration fadeIn;

  @override
  // Escalado si no cabe (texto grande del sistema): nunca desborda su sitio en la mesa.
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.topCenter,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(size: const Size(96, 34), painter: _CoinsPainter(n)),
        if (label != null)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: fadeIn == Duration.zero ? 1 : 0, end: 1),
            duration: fadeIn,
            curve: const Interval(0.75, 1),
            builder: (context, v, child) => Opacity(opacity: v, child: child),
            child: Text(
              label!,
              style: hand(16, color: Colors.white).copyWith(shadows: _shadow),
            ),
          ),
      ],
    ),
  );
}

class _CoinsPainter extends CustomPainter {
  const _CoinsPainter(this.n);

  final int n;

  @override
  void paint(Canvas canvas, Size size) {
    const d = 15.0, step = 17.0;
    final rows = (n / 5).ceil();
    final fill = Paint()..color = TableInk.orange;
    final rim = Paint()
      ..color = const Color(0xFF9A5A0C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final inner = Paint()
      ..color = const Color(0xFFFFC069)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var k = 0; k < n; k++) {
      final r = k ~/ 5, c = k % 5;
      final inRow = r == rows - 1 && n % 5 != 0 ? n % 5 : 5;
      final x0 = (size.width - (inRow - 1) * step) / 2;
      final center = Offset(x0 + c * step, size.height - d / 2 - r * (d + 1));
      canvas.drawCircle(center, d / 2, fill);
      canvas.drawCircle(center, d / 2, rim);
      canvas.drawCircle(center, d / 2 - 3.5, inner);
    }
  }

  @override
  bool shouldRepaint(_CoinsPainter old) => old.n != n;
}

/// Los dos cubos de metal, dibujados en corte (el frente abierto: se ve el interior y el agua), con
/// el estilo de las ilustraciones (contorno negro grueso, metal gris apagado como `kit/cubo-3`), y
/// el tubo que los une por abajo. [you] y [other] son el nivel de cada uno (0 a 1, por la
/// capacidad); [flow] es el agua del jugador en el momento de la animación: mueve las rayas del
/// agua por el tubo y la ondulación de la superficie.
class _BucketsPainter extends CustomPainter {
  const _BucketsPainter({
    required this.left,
    required this.right,
    required this.you,
    required this.other,
    required this.flow,
    required this.flowing,
  });

  final Rect left;
  final Rect right;
  final double you;
  final double other;
  final double flow;
  final bool flowing;

  static const _ink = Color(0xFF111111);
  static const _cut = Color(0xFF8C8C8C); // el canto del metal cortado
  static const _back = Color(0xFF5C5C5C); // la pared de atrás, por dentro
  static const _shine = Color(0xFF6E6E6E);
  static const _shade = Color(0xFF4C4C4C);
  static const _rim = Color(0xFFADADAD);

  @override
  void paint(Canvas canvas, Size size) {
    final a = _Shape(left), b = _Shape(right);
    for (final s in [a, b]) {
      _body(canvas, s);
    }
    _tube(canvas, a, b);
    _water(canvas, a, you);
    _water(canvas, b, other);
    for (final s in [a, b]) {
      _outline(canvas, s);
    }
  }

  void _body(Canvas canvas, _Shape s) {
    // El asa, por detrás: de una oreja a la otra, por encima del borde.
    final handle = Path()
      ..moveTo(s.ears[0].dx, s.ears[0].dy)
      ..cubicTo(
        s.ears[0].dx - s.w * 0.04,
        s.r.top - s.h * 0.02,
        s.ears[1].dx + s.w * 0.04,
        s.r.top - s.h * 0.02,
        s.ears[1].dx,
        s.ears[1].dy,
      );
    canvas.drawPath(handle, _stroke(_ink, s.w * 0.07));
    canvas.drawPath(handle, _stroke(_rim, s.w * 0.03));
    // El metal cortado (las paredes y el fondo) y, dentro, la pared de atrás.
    canvas.drawPath(s.outer, Paint()..color = _cut);
    canvas.drawPath(s.inner, Paint()..color = _back);
    canvas.save();
    canvas.clipPath(s.inner);
    final ib = s.inner.getBounds();
    // Brillos y sombras del metal: bandas un poco inclinadas.
    for (final (x, wd, c) in [(0.18, 0.10, _shine), (0.30, 0.04, _shine), (0.62, 0.12, _shade), (0.80, 0.06, _shine)]) {
      final x0 = ib.left + ib.width * x;
      canvas.drawPath(
        Path()
          ..moveTo(x0, ib.top)
          ..lineTo(x0 + ib.width * wd, ib.top)
          ..lineTo(x0 + ib.width * (wd - 0.04), ib.bottom)
          ..lineTo(x0 - ib.width * 0.04, ib.bottom)
          ..close(),
        Paint()..color = c,
      );
    }
    // Una raya y una abolladura.
    final thin = _stroke(_shade, math.max(1, s.w * 0.012));
    canvas.drawLine(
      Offset(ib.left + ib.width * 0.55, ib.top + ib.height * 0.22),
      Offset(ib.left + ib.width * 0.78, ib.top + ib.height * 0.38),
      thin,
    );
    final dent = Rect.fromCenter(
      center: Offset(ib.left + ib.width * 0.32, ib.top + ib.height * 0.62),
      width: ib.width * 0.2,
      height: ib.height * 0.12,
    );
    canvas.drawArc(dent, math.pi * 1.1, math.pi * 0.8, false, thin);
    canvas.drawArc(
      dent.shift(Offset(0, s.h * 0.012)),
      math.pi * 1.15,
      math.pi * 0.7,
      false,
      _stroke(_shine, thin.strokeWidth),
    );
    canvas.restore();
  }

  void _water(Canvas canvas, _Shape s, double fraction) {
    final f = fraction.clamp(0.0, 1.0);
    if (f <= 0) return;
    final level = s.floor - (s.floor - s.brim) * f;
    // La superficie: una línea clara con un poco de ondulación.
    final amp = math.max(1.2, s.h * 0.01), wave = s.w * 0.22;
    final phase = flow * 1.7;
    final ib = s.inner.getBounds();
    final surface = Path()..moveTo(ib.left, level);
    for (var x = ib.left; x <= ib.right + 2; x += 2) {
      surface.lineTo(x, level + math.sin((x - ib.left) / wave * 2 * math.pi + phase) * amp);
    }
    final body = Path.from(surface)
      ..lineTo(ib.right + 2, ib.bottom)
      ..lineTo(ib.left, ib.bottom)
      ..close();
    canvas.save();
    canvas.clipPath(s.inner);
    canvas.drawPath(body, Paint()..color = BucketColors.water);
    canvas.drawPath(surface, _stroke(BucketColors.surface, math.max(2, s.h * 0.018)));
    canvas.restore();
  }

  /// El tubo, por abajo, del interior de un cubo al del otro (atraviesa las paredes). Azul con
  /// rayas claras que corren mientras pasa el agua; gris si no.
  void _tube(Canvas canvas, _Shape a, _Shape b) {
    final y = a.floor - a.h * 0.06;
    final x0 = a.innerBottomRight.dx - a.w * 0.06, x1 = b.innerBottomLeft.dx + b.w * 0.06;
    final th = a.h * 0.075;
    final outer = RRect.fromLTRBR(x0, y - th / 2, x1, y + th / 2, Radius.circular(th / 2));
    canvas.drawRRect(outer, Paint()..color = _ink);
    final inner = outer.deflate(th * 0.22);
    canvas.drawRRect(inner, Paint()..color = flowing ? BucketColors.water : _cut);
    if (!flowing) return;
    canvas.save();
    canvas.clipRRect(inner);
    final dash = th * 1.2;
    final shift = (-flow * dash * 1.6) % (dash * 2);
    final p = _stroke(BucketColors.surface, math.max(1.5, inner.height * 0.35));
    for (var x = x0 - dash * 2 + shift; x < x1; x += dash * 2) {
      canvas.drawLine(Offset(x, y), Offset(x + dash, y), p);
    }
    canvas.restore();
  }

  void _outline(Canvas canvas, _Shape s) {
    final w = s.w;
    // El borde de atrás (se ve por el corte), el canto del corte y el contorno.
    final back = Rect.fromLTRB(
      s.inner.getBounds().left,
      s.top - w * 0.025,
      s.inner.getBounds().right,
      s.top + w * 0.035,
    );
    canvas.drawRect(back, Paint()..color = _rim);
    canvas.drawRect(back, _stroke(_ink, math.max(1.2, w * 0.014)));
    canvas.drawPath(s.inner, _stroke(_ink, math.max(1.4, w * 0.018)));
    canvas.drawPath(s.outer, _stroke(_ink, math.max(2.4, w * 0.035)));
    // Los labios enrollados del borde superior y las orejas del asa.
    for (final c in [s.lips[0], s.lips[1]]) {
      canvas.drawCircle(c, w * 0.045, Paint()..color = _rim);
      canvas.drawCircle(c, w * 0.045, _stroke(_ink, math.max(1.4, w * 0.02)));
    }
    for (final c in s.ears) {
      canvas.drawCircle(c, w * 0.04, Paint()..color = _cut);
      canvas.drawCircle(c, w * 0.04, _stroke(_ink, math.max(1.4, w * 0.02)));
    }
    // El aro de abajo, en el canto del fondo.
    canvas.drawLine(
      Offset(s.innerBottomLeft.dx, s.floor + (s.bottom - s.floor) * 0.5),
      Offset(s.innerBottomRight.dx, s.floor + (s.bottom - s.floor) * 0.5),
      _stroke(_shade, math.max(1, w * 0.012)),
    );
  }

  static Paint _stroke(Color c, double width) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  bool shouldRepaint(_BucketsPainter old) =>
      old.you != you || old.other != other || old.flow != flow || old.flowing != flowing || old.left != left;
}

/// Las medidas de un cubo en corte dentro de [r]: el asa arriba, el cuerpo (más ancho arriba que
/// abajo), las paredes y el fondo con su grosor, y el hueco de dentro.
class _Shape {
  _Shape(this.r) : w = r.width, h = r.height, top = r.top + r.height * 0.24, bottom = r.bottom - r.height * 0.02 {
    final t = w * 0.075;
    final tl = Offset(r.left + w * 0.05, top), tr = Offset(r.right - w * 0.05, top);
    final br = Offset(r.right - w * 0.15, bottom), bl = Offset(r.left + w * 0.15, bottom);
    floor = bottom - t;
    brim = top + t * 0.9;
    innerBottomLeft = Offset(bl.dx + t, floor);
    innerBottomRight = Offset(br.dx - t, floor);
    final round = w * 0.05;
    outer = Path()
      ..moveTo(tl.dx, tl.dy)
      ..lineTo(tr.dx, tr.dy)
      ..lineTo(br.dx + round * 0.2, br.dy - round)
      ..quadraticBezierTo(br.dx, br.dy, br.dx - round, br.dy)
      ..lineTo(bl.dx + round, bl.dy)
      ..quadraticBezierTo(bl.dx, bl.dy, bl.dx - round * 0.2, bl.dy - round)
      ..close();
    inner = Path()
      ..moveTo(tl.dx + t, top)
      ..lineTo(tr.dx - t, top)
      ..lineTo(innerBottomRight.dx, floor)
      ..lineTo(innerBottomLeft.dx, floor)
      ..close();
    lips = [Offset(tl.dx + t * 0.5, top), Offset(tr.dx - t * 0.5, top)];
    ears = [Offset(tl.dx + w * 0.02, top + h * 0.09), Offset(tr.dx - w * 0.02, top + h * 0.09)];
  }

  final Rect r;
  final double w, h, top, bottom;
  late final double floor, brim;
  late final Offset innerBottomLeft, innerBottomRight;
  late final Path outer, inner;
  late final List<Offset> lips, ears;
}

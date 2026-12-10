// Interfaz de minar con dados (script.md §12.6, specs/02-everyones-ledger.md §6), plano "mesa"
// (informe de estilo de los minijuegos, §3.4): arriba, la regla en una hoja suelta; en medio, los
// cubiletes de los mineros y la lupa de quien solo comprueba; abajo, la cadena de páginas con sus
// sellos. La página ganadora se abre en grande con Comprobar, Copiar la página y Rechazar. Los
// dados, los sellos, la tabla del premio y la barra los dibuja el motor. Animaciones cortas
// (los dados giran 0,3 s, la barra se llena en 1,2 s); con animaciones reducidas, ninguna.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../engine/model.dart';
import '../../phone/phone_navigator.dart';
import '../../phone/ui_strings.dart';
import '../table/table_stage.dart';
import 'dice_game.dart';

const diceHintDelay = Duration(seconds: 15);

const _kit = ['cubilete-pie', 'cubilete-volcado', 'lupa', 'pagina', 'lampara-mesa'];

/// Sitio de cada minero (a los lados), alto de la cadena y sitio de quien comprueba (en el centro).
const _seatW = 92.0, _seatH = 112.0, _chainH = 96.0, _checkerW = 120.0, _checkerH = 124.0;

/// Dónde empieza cada cosa en el lienzo (y).
typedef _DiceLayout = ({double seat1, double seat2, double chain, double checker});

/// Colores de los símbolos del sello (sin naranja: el naranja marca la página aceptada).
const _sealColors = [Color(0xFF4F7CAC), Color(0xFF5E9C6A), Color(0xFFB0584F), Color(0xFF8A6BB0)];

class DiceView extends StatefulWidget {
  const DiceView({
    super.key,
    required this.spec,
    required this.text,
    required this.onComplete,
    this.initialLog = const [],
    this.onLog,
    this.background,
    this.folder = '',
    this.gender = 'n',
  });

  /// Género del jugador (`m`, `f`, `n`): sus manos.
  final String gender;

  final DiceSpec spec;
  final String Function(GText) text;
  final VoidCallback onComplete;

  /// Acciones ya hechas (se repiten al abrir: el minijuego se retoma a mitad).
  final List<String> initialLog;

  /// Cada acción del jugador, con todas las de antes (para guardarlas).
  final void Function(List<String> log)? onLog;
  final String? background;
  final String folder;

  @override
  State<DiceView> createState() => _DiceViewState();
}

class _DiceViewState extends State<DiceView> {
  late final DiceGame game = DiceGame(widget.spec)..replay(widget.initialLog);
  Timer? _hintTimer;
  bool _hint = false;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheKit(context, [
      'mesa-noche',
      ..._kit,
      for (final c in widget.spec.checkers) neighborHands(c.id, 'lupa'),
      for (final m in widget.spec.miners)
        for (final pose in ['apoyadas', 'tira'])
          m.player ? playerHands(widget.gender, pose) : neighborHands(m.id, pose, fallback: const ['apoyadas']),
    ]);
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  String t(GText g) => widget.text(g);
  String label(String k) => widget.spec.labels[k] == null ? '' : t(widget.spec.labels[k]!);

  /// Nombre en las tarjetas y en las páginas: el jugador, con el nombre que eligió (`{nombre}`, no
  /// la etiqueta `you`).
  String name(String? id) {
    final p = id == null ? null : widget.spec.person(id);
    if (p == null) return '';
    return p.player ? t(const GText.plain('{nombre}')) : (p.name == null ? '' : t(p.name!));
  }

  String pageName(String? id) => name(id);

  String? get _hintKey => switch (game.waiting) {
    'decide' => game.check?.valid == true ? 'copy' : 'reject',
    final w => w,
  };

  void _arm() {
    _hintTimer?.cancel();
    _hint = false;
    if (game.waiting != null) {
      _hintTimer = Timer(diceHintDelay, () {
        if (mounted) setState(() => _hint = true);
      });
    }
  }

  void _do(void Function() f) {
    final before = (game.step, game.waiting);
    final logged = game.log.length;
    setState(f);
    if (game.log.length != logged) widget.onLog?.call(List.of(game.log));
    if ((game.step, game.waiting) != before) _arm();
    if (game.finished) widget.onComplete();
  }

  /// Lo tachado de la mesa (pagos que ya no valen), en un papelito.
  Widget _struck(DiceGame game) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    color: TableInk.paper,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final l in game.struck)
          Text(
            l.text == null ? '' : widget.text(l.text!),
            key: const ValueKey('dice-struck'),
            style: hand(14, decoration: TextDecoration.lineThrough),
          ),
      ],
    ),
  );

  /// Manos de un minero: apoyadas hasta que hay dados; luego, tirando (las de los vecinos ya
  /// llevan el cubilete en la mano).
  String _minerHands(DicePerson m) {
    final pose = game.dice.isEmpty ? 'apoyadas' : 'tira';
    return m.player ? playerHands(widget.gender, pose) : neighborHands(m.id, pose, fallback: const ['apoyadas']);
  }

  /// El cubilete suelto delante del minero, o null si ya lo tiene en la mano.
  String? _cup(DicePerson m) {
    if (game.dice.isEmpty) return 'cubilete-pie';
    return !m.player && tableKit.contains(neighborHands(m.id, 'tira')) ? null : 'cubilete-volcado';
  }

  /// Textos que puede llevar el globo de abajo: el más largo (hasta un tope) fija el sitio que se
  /// deja libre abajo.
  late final List<(String?, GText)> _speeches = [
    for (final s in widget.spec.steps)
      if (s.say != null) (s.say!.name, s.say!.text),
  ];

  /// Reparte el alto del lienzo entre la regla (arriba) y el globo con el botón (abajo): los
  /// mineros a los lados, separados; la cadena y quien comprueba, centrados entre ellos.
  _DiceLayout _layout(BuildContext context, Size size, double canvasHeight) {
    final scale = TableStage.scaleFor(size, canvasHeight);
    var bubble = 0.0;
    for (final (n, g) in _speeches) {
      bubble = math.max(bubble, TableBubble.heightFor(context, name: name(n), text: t(g), width: size.width - 24));
    }
    final zone = 10 + MediaQuery.paddingOf(context).bottom + 48 + 8 + math.min(bubble, 100.0);
    const top = 166.0;
    final bottom = math.max(top + 2 * _seatH + 40, (size.height - zone) / scale - 6);
    final h = bottom - top;
    final spread = (h - 2 * _seatH) * 0.15;
    const group = _chainH + 34 + _checkerH;
    final chain = top + math.max(0.0, (h - group) / 2);
    return (
      seat1: top + spread,
      seat2: bottom - _seatH - spread,
      chain: chain,
      checker: math.min(chain + _chainH + 34, bottom - _checkerH),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) => _build(context, box.biggest));

  Widget _build(BuildContext context, Size size) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final s = game.current;
    final waiting = game.waiting;
    final hintKey = _hintKey;
    final hint = hintKey == null ? null : widget.spec.hints[hintKey];

    // Lo que se dice: un vecino (say, predict), el veredicto o la respuesta a un botón equivocado.
    String? speaker;
    String? speech;
    if (game.feedback != null) {
      speech = t(game.feedback!);
    } else if (s?.kind == DiceStepKind.say || s?.kind == DiceStepKind.predict) {
      speaker = s!.say!.name == null ? null : name(s.say!.name);
      speech = t(s.say!.text);
    } else if (s?.kind == DiceStepKind.verdict) {
      speech = game.verdictText == null ? null : t(game.verdictText!);
    }

    final buttons = <Widget>[
      if (waiting == 'roll')
        TableButton(label('roll'), key: const ValueKey('dice-roll'), onPressed: () => _do(game.roll)),
      if (waiting == 'check')
        TableButton(label('check'), key: const ValueKey('dice-check'), onPressed: () => _do(game.doCheck)),
      if (waiting == 'decide')
        Row(
          children: [
            Expanded(
              child: TableButton(label('copy'), key: const ValueKey('dice-copy'), onPressed: () => _do(game.copy)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TableButton(
                label('reject'),
                key: const ValueKey('dice-reject'),
                onPressed: () => _do(game.reject),
              ),
            ),
          ],
        ),
      if (waiting == 'tamper')
        TableButton(label('tamper'), key: const ValueKey('dice-tamper'), onPressed: () => _do(game.tamper)),
      if (waiting == 'predict')
        for (var i = 0; i < s!.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: TableButton(
              t(s.options[i].text),
              key: ValueKey('dice-predict-$i'),
              onPressed: () => _do(() => game.choose(i)),
            ),
          ),
      if (waiting == 'schedule')
        TableButton(label('schedule'), key: const ValueKey('dice-schedule'), onPressed: () => _do(game.schedule)),
      if (waiting == 'finish')
        TableButton(label('finish'), key: const ValueKey('dice-finish'), onPressed: () => _do(game.finish)),
    ];

    final open = game.open;
    final canvasHeight = TableStage.canvasHeightFor(size);
    final l = _layout(context, size, canvasHeight);
    final miners = widget.spec.miners.take(4).toList();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: game.waitsTap ? () => _do(game.tap) : null,
      child: TableStage(
        background: widget.background,
        folder: widget.folder,
        canvasHeight: canvasHeight,
        lamp: const Alignment(0.9, -0.95),
        writing: [
          // Los mineros, dos a cada lado de la mesa, con las manos desde su borde y el cubilete
          // delante; en el centro, la cadena de páginas y, debajo, quien solo comprueba con su lupa.
          for (var i = 0; i < miners.length; i++)
            Positioned(
              left: i < 2 ? 0 : tableSize.width - _seatW,
              top: i.isEven ? l.seat1 : l.seat2,
              width: _seatW,
              height: _seatH,
              child: _Seat(
                key: ValueKey('dice-miner-${miners[i].id}'),
                left: i < 2,
                name: name(miners[i].id),
                hands: _minerHands(miners[i]),
                cup: _cup(miners[i]),
                dice: game.dice[miners[i].id],
                won: game.dice.isNotEmpty && game.round?.winner == miners[i].id && open != null,
                roll: game.rollsDone,
                still: still,
                checked: game.round?.auto == true && game.check != null && !miners[i].player,
              ),
            ),
          Positioned(
            left: _seatW + 2,
            top: l.chain,
            width: tableSize.width - 2 * _seatW - 4,
            height: _chainH,
            child: _Chain(game: game, label: label),
          ),
          // Con la página cambiada a la vista, lo tachado va con ella en la columna de abajo.
          if (game.struck.isNotEmpty && game.tampered == null)
            Positioned(
              left: _seatW + 2,
              top: l.chain + _chainH + 4,
              width: tableSize.width - 2 * _seatW - 4,
              // En una línea por pago; si no cabe (letra grande), más pequeña.
              child: Align(
                alignment: Alignment.topCenter,
                child: FittedBox(fit: BoxFit.scaleDown, child: _struck(game)),
              ),
            ),
          if (widget.spec.checkers.isNotEmpty)
            Positioned(
              left: (tableSize.width - _checkerW) / 2,
              top: l.checker,
              width: _checkerW,
              height: _checkerH,
              child: _CheckerCard(
                name: name(widget.spec.checkers.first.id),
                note: label('checker'),
                hands: tableKit.contains(neighborHands(widget.spec.checkers.first.id, 'lupa'))
                    ? neighborHands(widget.spec.checkers.first.id, 'lupa')
                    : 'lupa',
                checked: game.round?.auto == true && game.check != null,
              ),
            ),
          Positioned(
            left: 8,
            top: 6,
            width: 300,
            height: 152,
            child: _RuleCard(game: game, label: label, t: t),
          ),
          if (open != null)
            Positioned(
              left: 18,
              top: 158,
              width: 324,
              height: 300,
              child: _OpenPage(
                page: open,
                round: game.round!,
                check: game.check,
                rule: widget.spec.rule,
                label: label,
                t: t,
                pageName: pageName,
                onExplain: () => _do(game.explain),
              ),
            ),
          if (game.scheduleShown && open == null && s?.kind != DiceStepKind.finish)
            Positioned(
              left: 18,
              top: 158,
              width: 324,
              height: 236,
              child: _Schedule(game: game, label: label, still: still),
            ),
        ],
        ui: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: hint != null
                      ? IconButton(
                          key: const ValueKey('dice-hint'),
                          tooltip: UiStrings.hintButton,
                          onPressed: () => setState(() => _hint = true),
                          icon: const Icon(Icons.help_outline, color: Colors.white),
                        )
                      : const SizedBox(height: 48),
                ),
                // La página cambiada va en la columna, justo encima del globo: así el globo nunca
                // tapa su última línea (recorrido de pantallas, 10 dic 2026). Si falta sitio, se
                // encoge.
                if (game.tampered != null)
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (game.struck.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: SizedBox(width: 220, child: _struck(game)),
                              ),
                            // 100: con un globo de tres renglones, lo tachado no tapa la cadena (la página se encoge un poco).
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxHeight: 100),
                              child: _TamperedPage(game: game, label: label, t: t, pageName: pageName),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  const Spacer(),
                if (speech != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 130),
                    child: SingleChildScrollView(
                      child: TableBubble(key: const ValueKey('dice-speech'), name: speaker, text: speech),
                    ),
                  ),
                if (_hint && hint != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      t(hint),
                      key: const ValueKey('dice-hint-text'),
                      style: const TextStyle(color: Color(0xFFFFF3D6), fontSize: 14),
                    ),
                  ),
                if (buttons.isNotEmpty) const SizedBox(height: 8),
                ...buttons,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard({required this.game, required this.label, required this.t});

  final DiceGame game;
  final String Function(String) label;
  final String Function(GText) t;

  Widget _text(double title, double body) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label('rule'), style: hand(title)),
      for (final line in game.spec.rule.text) Text('· ${t(line)}', style: hand(body)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    // Se lee en 360 dp; si no cabe, se toca y se ve en grande.
    return GestureDetector(
      key: const ValueKey('dice-rule'),
      onTap: () => showPhoneDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          child: GestureDetector(
            key: const ValueKey('dice-rule-big'),
            onTap: () => Navigator.pop(ctx),
            child: TablePaper(padding: const EdgeInsets.all(16), child: _text(24, 20)),
          ),
        ),
      ),
      child: TablePaper(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topLeft,
          child: SizedBox(width: 284, child: _text(18, 15.5)),
        ),
      ),
    );
  }
}

/// Dado plano con puntos.
class Die extends StatelessWidget {
  const Die(this.value, {super.key, this.size = 22});

  final int value;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _DiePainter(value));
}

class _DiePainter extends CustomPainter {
  const _DiePainter(this.value);

  final int value;

  static const _pips = {
    1: [(0.5, 0.5)],
    2: [(0.27, 0.27), (0.73, 0.73)],
    3: [(0.25, 0.25), (0.5, 0.5), (0.75, 0.75)],
    4: [(0.27, 0.27), (0.73, 0.27), (0.27, 0.73), (0.73, 0.73)],
    5: [(0.25, 0.25), (0.75, 0.25), (0.5, 0.5), (0.25, 0.75), (0.75, 0.75)],
    6: [(0.27, 0.22), (0.73, 0.22), (0.27, 0.5), (0.73, 0.5), (0.27, 0.78), (0.73, 0.78)],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.width * 0.18));
    canvas.drawRRect(r, Paint()..color = const Color(0xFFF7F5F0));
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFF15171A),
    );
    final dot = Paint()..color = const Color(0xFF15171A);
    for (final (x, y) in _pips[value] ?? const <(double, double)>[]) {
      canvas.drawCircle(Offset(x * size.width, y * size.height), size.width * 0.09, dot);
    }
  }

  @override
  bool shouldRepaint(_DiePainter old) => old.value != value;
}

/// Manos de una pieza del kit (con la manga arriba) giradas para que lleguen desde [turns] y con la
/// manga desvanecida hacia ese borde, sin corte.
class _FadedHands extends StatelessWidget {
  const _FadedHands(this.kit, {required this.turns, required this.width, required this.height});

  final String kit;

  /// Cuartos de vuelta: 1, la manga a la derecha; 2, abajo; 3, a la izquierda.
  final int turns;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final (begin, end) = switch (turns) {
      1 => (Alignment.centerLeft, Alignment.centerRight),
      3 => (Alignment.centerRight, Alignment.centerLeft),
      _ => (Alignment.topCenter, Alignment.bottomCenter),
    };
    final side = turns.isOdd ? height : width;
    return IgnorePointer(
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => LinearGradient(
          begin: begin,
          end: end,
          stops: const [0.6, 1],
          colors: const [Colors.white, Colors.transparent],
        ).createShader(r),
        child: SizedBox(
          width: width,
          height: height,
          child: RotatedBox(
            quarterTurns: turns,
            child: KitObject(kit, width: side),
          ),
        ),
      ),
    );
  }
}

/// El sitio de un minero a un lado de la mesa: su nombre arriba, sus manos desde el borde, el
/// cubilete delante y, debajo, sus dados. Con [left], el lado izquierdo; si no, el derecho (en
/// espejo).
class _Seat extends StatelessWidget {
  const _Seat({
    super.key,
    required this.left,
    required this.name,
    required this.hands,
    required this.cup,
    required this.dice,
    required this.won,
    required this.roll,
    required this.still,
    required this.checked,
  });

  final bool left;
  final String name;
  final String hands;
  final String? cup;
  final (int, int)? dice;
  final bool won;
  final int roll;
  final bool still;
  final bool checked;

  /// Un hijo a [inner] del borde de la mesa (izquierdo o derecho, según el lado).
  Widget _at({required double inner, required double top, double? width, double? height, required Widget child}) =>
      Positioned(
        left: left ? inner : null,
        right: left ? null : inner,
        top: top,
        width: width,
        height: height,
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final d = dice;
    Widget pair = d == null
        ? const SizedBox(height: 24)
        : Row(mainAxisSize: MainAxisSize.min, children: [Die(d.$1), const SizedBox(width: 4), Die(d.$2)]);
    if (d != null && !still) {
      // Los dados ruedan un instante (rotación corta) en cada tirada.
      pair = TweenAnimationBuilder<double>(
        key: ValueKey('roll-$roll'),
        tween: Tween(begin: 1, end: 0),
        duration: const Duration(milliseconds: 300),
        builder: (_, v, child) => Transform.rotate(angle: v * math.pi, child: child),
        child: pair,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: won ? const Color(0xFFFFF3D6) : Colors.transparent, width: 2),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _at(inner: -6, top: 22, child: _FadedHands(hands, turns: left ? 3 : 1, width: 64, height: 76)),
          if (cup != null)
            _at(inner: 44, top: 28, width: 44, height: 48, child: IgnorePointer(child: KitObject(cup!, width: 44))),
          _at(
            inner: 4,
            top: 2,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 84),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                color: TableInk.paper,
                child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: hand(14)),
              ),
            ),
          ),
          _at(inner: 34, top: 80, width: 56, child: Center(child: pair)),
          if (checked) _at(inner: 70, top: 24, child: const HandMark(MarkKind.ok)),
        ],
      ),
    );
  }
}

/// Quien solo comprueba, en el centro: su nombre, la nota y sus manos con la lupa desde abajo.
class _CheckerCard extends StatelessWidget {
  const _CheckerCard({required this.name, required this.note, required this.hands, required this.checked});

  final String name;
  final String note;
  final String hands;
  final bool checked;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: -6,
          child: Center(child: _FadedHands(hands, turns: 2, width: 76, height: 72)),
        ),
        Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              color: TableInk.paper,
              child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: hand(14)),
            ),
            const SizedBox(height: 2),
            // Entera, sin cortar: en dos líneas y, si no cabe, más pequeña.
            SizedBox(
              height: 34,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  note.replaceFirst(' ', '\n'),
                  key: const ValueKey('dice-checker-note'),
                  textAlign: TextAlign.center,
                  style: hand(
                    12.5,
                    color: const Color(0xFFE9E4D8),
                  ).copyWith(shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 3)]),
                ),
              ),
            ),
          ],
        ),
        if (checked) const Positioned(right: 14, top: 2, child: HandMark(MarkKind.ok)),
      ],
    );
  }
}

/// Sello: cuatro símbolos de colores (forma y color salen del contenido de la página).
class SealView extends StatelessWidget {
  const SealView(this.seal, {super.key, this.size = 9});

  final Seal seal;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size * 4 + 6, size), painter: _SealPainter(seal));
}

class _SealPainter extends CustomPainter {
  const _SealPainter(this.seal);

  final Seal seal;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.height;
    for (var i = 0; i < seal.length; i++) {
      final v = seal[i];
      final paint = Paint()..color = _sealColors[(v ~/ 4) % 4];
      final r = Rect.fromLTWH(i * (s + 2), 0, s, s);
      switch (v % 4) {
        case 0:
          canvas.drawOval(r, paint);
        case 1:
          canvas.drawRect(r.deflate(s * 0.05), paint);
        case 2:
          canvas.drawPath(
            Path()
              ..moveTo(r.center.dx, r.top)
              ..lineTo(r.right, r.bottom)
              ..lineTo(r.left, r.bottom)
              ..close(),
            paint,
          );
        default:
          canvas.drawPath(
            Path()
              ..moveTo(r.center.dx, r.top)
              ..lineTo(r.right, r.center.dy)
              ..lineTo(r.center.dx, r.bottom)
              ..lineTo(r.left, r.center.dy)
              ..close(),
            paint,
          );
      }
    }
  }

  @override
  bool shouldRepaint(_SealPainter old) => old.seal.join() != seal.join();
}

/// La cadena: las páginas en fila, cada una con su número, su sello y, en pequeño, el de la
/// anterior. Las copiadas en esta noche llevan un borde naranja; la rechazada, aparte y gris; la que
/// guarda un sello que ya no coincide, una raya roja apagada.
class _Chain extends StatelessWidget {
  const _Chain({required this.game, required this.label});

  final DiceGame game;
  final String Function(String) label;

  @override
  Widget build(BuildContext context) {
    final first = game.spec.rule.firstPage;
    Widget sheet(DicePage p, {bool gray = false}) {
      final broken = game.broken(p);
      final tonight = p.number >= first && !gray;
      return Container(
        key: ValueKey('dice-page-${p.number}${gray ? '-rejected' : ''}'),
        width: 54,
        margin: const EdgeInsets.only(right: 4),
        padding: const EdgeInsets.fromLTRB(4, 3, 4, 3),
        decoration: BoxDecoration(
          color: gray ? const Color(0xFF8E9399) : TableInk.paper,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(
            color: broken ? TableInk.bad : (tonight ? TableInk.orange : const Color(0xFF9AA0A6)),
            width: broken || tonight ? 2.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${p.number}', style: hand(18)),
            const Spacer(),
            SealView(game.sealOf(p), key: ValueKey('seal-${p.number}-${game.sealOf(p).join('.')}')),
            const SizedBox(height: 4),
            Opacity(opacity: 0.6, child: SealView(p.prevSeal, size: 6)),
          ],
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            children: [for (final p in game.chain.reversed) sheet(p)],
          ),
        ),
        if (game.rejected != null) ...[const SizedBox(width: 12), sheet(game.rejected!, gray: true)],
      ],
    );
  }
}

class _OpenPage extends StatelessWidget {
  const _OpenPage({
    required this.page,
    required this.round,
    required this.check,
    required this.rule,
    required this.label,
    required this.t,
    required this.pageName,
    required this.onExplain,
  });

  final DicePage page;
  final DiceRound round;
  final DiceCheck? check;
  final DiceRule rule;
  final String Function(String) label;
  final String Function(GText) t;
  final String Function(String?) pageName;
  final VoidCallback onExplain;

  @override
  Widget build(BuildContext context) {
    final c = check;
    Widget row(String key, String title, String? detail, bool ok, {VoidCallback? onTap}) => InkWell(
      key: ValueKey('dice-check-$key-${ok ? 'ok' : 'bad'}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: Row(
          children: [
            SizedBox(width: 26, child: HandMark(ok ? MarkKind.ok : MarkKind.bad)),
            Text(title, style: hand(16)),
            if (detail != null) ...[
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: hand(15, color: TableInk.faded),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    final (a, b) = round.dice;
    return TablePaper(
      key: const ValueKey('dice-open-page'),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 304,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text('${label('page')} ${page.number}', style: hand(21)),
                  const Spacer(),
                  SealView(page.prevSeal, size: 8),
                ],
              ),
              const SizedBox(height: 4),
              for (final l in page.lines) Text(l.text == null ? '' : t(l.text!), style: hand(17)),
              Text('${label('reward')} ${pageName(page.winner)}: ${fmtPoints(page.reward)}', style: hand(17)),
              if (c != null) ...[
                const Divider(color: TableInk.grid),
                row('dice', label('check_dice'), '$a + $b = ${a + b}', c.dice),
                row(
                  'payments',
                  label('check_payments'),
                  label(c.payments ? 'payments_ok' : 'payments_bad'),
                  c.payments,
                ),
                row('reward', label('check_reward'), null, c.reward, onTap: c.reward ? null : onExplain),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Cifra de puntos en formato español: entera si lo es; si no, con coma y sin ceros de más
/// (12,5 · 6,25 · 3,125).
String fmtPoints(num v, {int decimals = 3}) {
  if (v == v.roundToDouble()) return '${v.round()}';
  var t = v.toStringAsFixed(decimals);
  while (t.endsWith('0')) {
    t = t.substring(0, t.length - 1);
  }
  if (t.endsWith('.')) t = t.substring(0, t.length - 1);
  return t.replaceAll('.', ',');
}

/// La tabla del premio por tramos ("Y así, cada vez la mitad.") y la barra del total, que se
/// acerca al tope (`limit`) y no lo alcanza nunca: cada tramo sube la mitad que el anterior.
class _Schedule extends StatelessWidget {
  const _Schedule({required this.game, required this.label, required this.still});

  final DiceGame game;
  final String Function(String) label;
  final bool still;

  /// Tramos que recorre la barra: después, la diferencia con el tope ya no se ve.
  static const _periods = 12.0;

  @override
  Widget build(BuildContext context) {
    final limit = (game.scheduleLimit ?? game.spec.rule.limit).toDouble();
    return TablePaper(
      key: const ValueKey('dice-schedule-table'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final r in game.scheduleRows)
                    Text('${label('pages')} ${r.from}–${r.to ?? '…'}: ${fmtPoints(r.reward)}', style: hand(16)),
                  Text(
                    label('more'),
                    key: const ValueKey('dice-schedule-more'),
                    style: hand(16, color: TableInk.faded),
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              Expanded(child: Text(label('total'), style: hand(15))),
              Text(
                '${label('limit')} ${fmtPoints(limit)}',
                key: ValueKey('dice-limit-${fmtPoints(limit)}'),
                style: hand(14, color: TableInk.faded),
              ),
            ],
          ),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: _periods),
            duration: still ? Duration.zero : const Duration(milliseconds: 2400),
            curve: Curves.easeOut,
            builder: (_, k, _) {
              // Tras k tramos: tope × (1 − ½^k). Nunca llega.
              final v = limit * (1 - math.pow(0.5, k));
              return Row(
                children: [
                  Expanded(
                    child: Stack(
                      alignment: Alignment.centerRight,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: limit == 0 ? 0 : v / limit,
                            minHeight: 14,
                            color: TableInk.ink,
                            backgroundColor: TableInk.grid,
                          ),
                        ),
                        // La marca del tope, al final de la barra.
                        Container(width: 3, height: 22, color: TableInk.bad),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    fmtPoints(v, decimals: 1),
                    key: ValueKey('dice-total-${k == _periods ? 'final' : 'running'}'),
                    style: hand(20),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// La página vieja mientras se "cambia" (tamper): la línea borrada, tachada en rojo, y su sello nuevo
/// al lado del que tenía.
class _TamperedPage extends StatelessWidget {
  const _TamperedPage({required this.game, required this.label, required this.t, required this.pageName});

  final DiceGame game;
  final String Function(String) label;
  final String Function(GText) t;
  final String Function(String?) pageName;

  @override
  Widget build(BuildContext context) {
    final page = game.chain.firstWhere((p) => p.number == game.tampered!.page);
    return TablePaper(
      key: const ValueKey('dice-tampered-page'),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 304,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text('${label('page')} ${page.number}', style: hand(19)),
                  const Spacer(),
                  Opacity(opacity: 0.45, child: SealView(page.seal, size: 9)),
                  const SizedBox(width: 6),
                  const Icon(Icons.arrow_forward, size: 14, color: TableInk.faded),
                  const SizedBox(width: 6),
                  SealView(game.sealOf(page), size: 12),
                ],
              ),
              for (final l in page.lines)
                Text(
                  l.text == null ? '' : t(l.text!),
                  key: game.removed(page, l) ? const ValueKey('dice-removed-line') : null,
                  style: game.removed(page, l)
                      ? hand(16, color: TableInk.bad, decoration: TextDecoration.lineThrough)
                      : hand(16),
                ),
              Text('${label('reward')} ${pageName(page.winner)}: ${fmtPoints(page.reward)}', style: hand(16)),
            ],
          ),
        ),
      ),
    );
  }
}

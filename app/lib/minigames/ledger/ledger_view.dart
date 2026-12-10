// Interfaz del libro de todos (script.md §12.5, specs/02-everyones-ledger.md §5), plano "mesa"
// (informe de estilo de los minijuegos, §3.3): la mesa del portal vista desde arriba, tu cuaderno
// abierto en el centro y los cuadernos de los vecinos abajo. Todo lo escrito lo pinta el motor con
// letra a mano; los objetos son piezas del kit (table_stage.dart). Arriba, el anuncio en el globo
// de quien paga (dos globos, uno a cada lado, en el doble gasto); abajo, los botones grandes.
// Sin arrastres ni cronómetro; no se puede perder. Pensado para 360×640 dp.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../engine/model.dart';
import '../../phone/ui_strings.dart';
import '../table/table_stage.dart';
import 'ledger_game.dart';

/// Tiempo ante un botón hasta mostrar su pista.
const ledgerHintDelay = Duration(seconds: 15);

const _kit = ['cuaderno-abierto', 'pagina', 'lampara-mesa', 'taza', 'lapiz'];

/// Alto de los cuadernos de los vecinos con sus manos debajo (la manga se desvanece al final).
const _neighborsH = 152.0;

class LedgerView extends StatefulWidget {
  const LedgerView({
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

  final LedgerSpec spec;
  final String Function(GText) text;
  final VoidCallback onComplete;

  /// Acciones ya hechas (se repiten al abrir: el minijuego se retoma a mitad).
  final List<String> initialLog;

  /// Cada acción del jugador, con todas las de antes (para guardarlas).
  final void Function(List<String> log)? onLog;
  final String? background;
  final String folder;

  @override
  State<LedgerView> createState() => _LedgerViewState();
}

class _LedgerViewState extends State<LedgerView> {
  late final LedgerGame game = LedgerGame(widget.spec)..replay(widget.initialLog);
  Timer? _hintTimer;

  /// Nivel de pista a la vista en el paso (null: ninguna).
  int? _hintLevel;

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
      playerHands(widget.gender, 'escribe'),
      for (final p in widget.spec.others) ...[neighborHands(p.id, 'apoyadas'), neighborHands(p.id, 'senala')],
    ]);
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  String t(GText g) => widget.text(g);
  String label(String k) => widget.spec.labels[k] == null ? '' : t(widget.spec.labels[k]!);

  /// El jugador, con el nombre que eligió (`{nombre}`, no la etiqueta `you`).
  String name(String id) {
    final p = widget.spec.people.where((p) => p.id == id).firstOrNull;
    if (p == null) return '';
    return p.player ? t(const GText.plain('{nombre}')) : (p.name == null ? '' : t(p.name!));
  }

  /// Lo de abajo de la pantalla (pregunta, aviso o pista y botones), para dejarle sitio a los
  /// cuadernos de los vecinos justo encima.
  final _bottomKey = GlobalKey();
  double _bottomH = 0;

  void _measureBottom() {
    final h = _bottomKey.currentContext?.size?.height ?? 0;
    if ((h - _bottomH).abs() > 0.5 && mounted) setState(() => _bottomH = h);
  }

  /// Quién habla ahora (su globo): sus manos señalan.
  String? get _speaking {
    final s = game.current;
    if (game.feedback?.name != null) return game.feedback!.name;
    return switch (s?.kind) {
      LedgerStepKind.say => s!.say!.name,
      LedgerStepKind.payment => s!.payment!.from,
      LedgerStepKind.doubleSpend => s!.payments.first.from,
      _ => null,
    };
  }

  void _arm() {
    _hintTimer?.cancel();
    _hintLevel = null;
    if (game.waitsButton) _hintTimer = Timer(ledgerHintDelay, _showHint);
  }

  void _showHint() {
    if (!mounted) return;
    final levels = widget.spec.hints[game.hintKey] ?? const [];
    if (levels.isEmpty) return;
    setState(() => _hintLevel = _hintLevel == null ? 0 : (_hintLevel! + 1).clamp(0, levels.length - 1));
  }

  void _do(void Function() f) {
    final before = game.step;
    final logged = game.log.length;
    setState(f);
    if (game.log.length != logged) widget.onLog?.call(List.of(game.log));
    if (game.step != before || game.splitShown) _arm();
    if (game.finished) widget.onComplete();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) => _build(context, box.biggest));

  Widget _build(BuildContext context, Size size) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureBottom());
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final canvasHeight = TableStage.canvasHeightFor(size);
    final scale = TableStage.scaleFor(size, canvasHeight);
    // Los cuadernos de los vecinos van abajo, pegados a lo de abajo (un botón como poco, para que no
    // salten entre un globo y otro); el tuyo baja un poco si sobra sitio, para repartirlo. Si no
    // cabe todo (pantallas bajas), los de abajo nunca suben encima del tuyo.
    double neighborsTop(double bottom) =>
        (size.height - MediaQuery.paddingOf(context).bottom - 10 - math.max(bottom, 48) - 8) / scale + 10 - _neighborsH;
    final shift = ((neighborsTop(0) - 420) * 0.4).clamp(0.0, 100.0);
    final neighbors = math.max(420 + shift, neighborsTop(_bottomH));
    final s = game.current;
    final levels = widget.spec.hints[game.hintKey] ?? const <GText>[];
    final hint = _hintLevel == null || levels.isEmpty ? null : t(levels[_hintLevel!]);
    final fb = game.feedback;

    // Arriba: el anuncio (o lo que dice un vecino).
    final Widget top;
    if (s?.kind == LedgerStepKind.doubleSpend) {
      final a = s!.payments.first, b = s.payments.last;
      top = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TableBubble(key: const ValueKey('ledger-bubble-a'), name: name(a.from), text: t(a.text)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TableBubble(
                  key: const ValueKey('ledger-bubble-b'),
                  name: name(b.from),
                  text: t(b.text),
                  align: CrossAxisAlignment.end,
                ),
              ),
            ],
          ),
        ],
      );
    } else if (s?.kind == LedgerStepKind.payment) {
      final p = s!.payment!;
      top = TableBubble(key: const ValueKey('ledger-bubble'), name: name(p.from), text: t(p.text));
    } else if (s?.kind == LedgerStepKind.say) {
      top = TableBubble(key: const ValueKey('ledger-say'), name: name(s!.say!.name), text: t(s.say!.text));
    } else {
      top = const SizedBox.shrink();
    }

    final buttons = <Widget>[];
    if (game.waitsButton) {
      switch (s!.kind) {
        case LedgerStepKind.payment:
          buttons.add(
            Row(
              children: [
                Expanded(
                  child: TableButton(
                    label('record'),
                    key: const ValueKey('ledger-record'),
                    onPressed: () => _do(game.record),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TableButton(
                    label('reject'),
                    key: const ValueKey('ledger-reject'),
                    onPressed: () => _do(game.reject),
                  ),
                ),
              ],
            ),
          );
        case LedgerStepKind.doubleSpend:
          buttons.add(
            Row(
              children: [
                for (var i = 0; i < s.payments.length; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: TableButton(
                      s.payments[i].option == null ? '' : t(s.payments[i].option!),
                      key: ValueKey('ledger-option-$i'),
                      onPressed: () => _do(() => game.choose(i)),
                    ),
                  ),
                ],
              ],
            ),
          );
          buttons.add(const SizedBox(height: 8));
          buttons.add(
            TableButton(
              s.both == null ? '' : t(s.both!),
              key: const ValueKey('ledger-both'),
              onPressed: () => _do(() => game.choose(2)),
            ),
          );
        case LedgerStepKind.finish:
          buttons.add(
            TableButton(label('finish'), key: const ValueKey('ledger-finish'), onPressed: () => _do(game.finish)),
          );
        case LedgerStepKind.say:
          break;
      }
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: game.waitsTap ? () => _do(game.tap) : null,
      child: TableStage(
        background: widget.background,
        folder: widget.folder,
        canvasHeight: canvasHeight,
        objects: [
          TableObject('lampara-mesa', Rect.fromLTWH(-26, 96 + shift, 84, 100)),
          TableObject('taza', Rect.fromLTWH(296, 120 + shift, 60, 58)),
          TableObject('cuaderno-abierto', Rect.fromLTWH(6, 156 + shift, 348, 262)),
        ],
        writing: [
          // Tu cuaderno: las cuentas en la hoja izquierda, los pagos en la derecha.
          Positioned(
            left: 34,
            top: 178 + shift,
            width: 136,
            height: 212,
            child: _Accounts(game: game, label: label, name: name),
          ),
          Positioned(
            left: 192,
            top: 178 + shift,
            width: 140,
            height: 144,
            child: _Payments(title: label('payments'), lines: [for (final e in game.lines) t(e.line)]),
          ),
          // Tu mano con el lápiz, apoyada en la hoja de los pagos, abajo a la derecha: llega desde tu
          // lado de la mesa (la pieza tiene la manga arriba: media vuelta) y la manga se desvanece
          // hacia la esquina, dentro de la hoja.
          Positioned(
            left: 244,
            top: 324 + shift,
            width: 92,
            height: 80,
            child: IgnorePointer(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (r) => const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: [0.6, 1],
                  colors: [Colors.white, Colors.transparent],
                ).createShader(r),
                child: RotatedBox(quarterTurns: 2, child: KitObject(playerHands(widget.gender, 'escribe'), width: 92)),
              ),
            ),
          ),
          // Los cuadernos de los vecinos.
          for (var i = 0; i < widget.spec.others.length && i < 4; i++)
            AnimatedPositioned(
              duration: still ? Duration.zero : const Duration(milliseconds: 250),
              left: 8 + i * 88.0,
              top: neighbors,
              width: 80,
              height: 104,
              child: _SmallNotebook(
                key: ValueKey('ledger-notebook-${widget.spec.others[i].id}'),
                name: name(widget.spec.others[i].id),
                line: game.notebooks[widget.spec.others[i].id]!.lastOrNull,
                text: t,
                matches: game.matches(widget.spec.others[i].id),
              ),
            ),
          // Las manos de cada vecino, apoyadas en la mesa delante de su cuaderno, con los dedos hacia
          // él (la pieza tiene la manga arriba: media vuelta). La manga se desvanece hacia abajo, sin
          // corte. Quien habla, señala.
          for (var i = 0; i < widget.spec.others.length && i < 4; i++)
            AnimatedPositioned(
              duration: still ? Duration.zero : const Duration(milliseconds: 250),
              left: 10 + i * 88.0,
              top: neighbors + 86,
              width: 76,
              height: 66,
              child: IgnorePointer(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (r) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.62, 1],
                    colors: [Colors.white, Colors.transparent],
                  ).createShader(r),
                  child: RotatedBox(
                    quarterTurns: 2,
                    child: KitObject(
                      neighborHands(
                        widget.spec.others[i].id,
                        _speaking == widget.spec.others[i].id ? 'senala' : 'apoyadas',
                        fallback: const ['apoyadas'],
                      ),
                      width: 76,
                    ),
                  ),
                ),
              ),
            ),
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
                    child: game.waitsButton
                        ? IconButton(
                            key: const ValueKey('ledger-hint'),
                            tooltip: UiStrings.hintButton,
                            onPressed: _showHint,
                            icon: const Icon(Icons.help_outline, color: Colors.white),
                          )
                        : null,
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 150),
                  child: SingleChildScrollView(child: top),
                ),
                const Spacer(),
                Column(
                  key: _bottomKey,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (s?.kind == LedgerStepKind.doubleSpend && !game.splitShown && fb == null && s!.question != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TableBubble(key: const ValueKey('ledger-question'), text: t(s.question!)),
                      ),
                    if (fb != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TableBubble(
                          key: const ValueKey('ledger-feedback'),
                          name: fb.name == null ? null : name(fb.name!),
                          text: t(fb.text),
                        ),
                      )
                    else if (hint != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TableBubble(key: const ValueKey('ledger-hint-text'), text: hint),
                      ),
                    ...buttons,
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Accounts extends StatelessWidget {
  const _Accounts({required this.game, required this.label, required this.name});

  final LedgerGame game;
  final String Function(String) label;
  final String Function(String) name;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label('accounts'), style: hand(19)),
        Text(
          label('points'),
          textAlign: TextAlign.right,
          style: hand(12, color: TableInk.faded),
        ),
        for (final p in game.spec.people)
          Row(
            key: ValueKey('ledger-account-${p.id}'),
            children: [
              Expanded(
                child: Text(
                  name(p.id),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: hand(17, color: p.player ? TableInk.ink : TableInk.ink),
                ),
              ),
              Text('${game.accounts[p.id]}', style: hand(18)),
            ],
          ),
      ],
    );
  }
}

class _Payments extends StatelessWidget {
  const _Payments({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, maxLines: 2, style: hand(16)),
        const SizedBox(height: 4),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 140,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < lines.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(lines[i], key: ValueKey('ledger-line-$i'), style: hand(15)),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Cuaderno de un vecino: su nombre y la última línea que anotó, con ✓. Tras el doble gasto, la
/// marca dice si coincide con el tuyo (= / ≠); ninguno es "incorrecto": cada uno oyó uno primero.
class _SmallNotebook extends StatelessWidget {
  const _SmallNotebook({super.key, required this.name, required this.line, required this.text, this.matches});

  final String name;
  final LedgerEntry? line;
  final String Function(GText) text;
  final bool? matches;

  @override
  Widget build(BuildContext context) {
    final mark = switch (matches) {
      true => MarkKind.same,
      false => MarkKind.differ,
      null => MarkKind.ok,
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        const KitObject('pagina', width: 80, fit: BoxFit.fill),
        Padding(
          padding: const EdgeInsets.fromLTRB(9, 8, 7, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: hand(14)),
              if (line != null) ...[
                Expanded(
                  child: Text(
                    text(line!.line),
                    overflow: TextOverflow.fade,
                    style: hand(11.5, color: TableInk.faded),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: HandMark(mark, key: ValueKey('mark-${mark.name}')),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

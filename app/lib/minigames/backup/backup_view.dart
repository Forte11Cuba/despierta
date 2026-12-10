// Interfaz de "La hoja" (script.md §12.7, specs/03-twelve-words.md §5), plano "mesa": la mesita
// del cuarto de día, el teléfono viejo arriba (una palabra cada vez, grande) y la hoja de Mayra
// abajo, junto a los botones, donde la mano, que entra desde el borde de abajo, copia las palabras
// numeradas. Lo escrito lo pinta el motor
// con letra a mano. Pantalla protegida contra capturas (FLAG_SECURE en Android). Los objetos que
// aún no existen en el kit (teléfono viejo, funda, libro…) salen como marcadores grises.

import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';

import '../../engine/model.dart';
import '../../phone/comic_view.dart' show ThoughtCloud;
import '../../phone/secure_screen.dart';
import '../../phone/ui_strings.dart';
import '../table/table_stage.dart';
import 'backup_game.dart';

const backupHintDelay = Duration(seconds: 15);

/// El teléfono viejo en el lienzo de 360 de ancho (la imagen es 188×320) y la hoja debajo.
const _phoneSize = Size(159, 270);
const _row = 15.5;
const _sheetHeight = 12 * _row + 22;

/// La hoja nunca sube más que esto por debajo del teléfono (pantallas bajas).
const _sheetGap = 6.0;

/// Alto de un botón de la mesa y separación entre botones (los de la interfaz).
const _buttonHeight = 48.0;
const _buttonGap = 8.0;

/// Dónde acaba, más o menos, lo escrito en el renglón [i] con la palabra [word] (letra a mano de
/// 13,5: unos 6,6 de ancho por letra), sin pasar del borde de la hoja.
double _penX(String word, int i) => math.min(30 + 14 + ('${i + 1}. $word'.length) * 6.6, 230);

/// La mano que escribe (`hands-jugador-<g>-escribe-abajo`, la mano derecha entrando desde abajo):
/// ancho en el lienzo y, por variante, la proporción de la pieza y dónde cae la punta del lápiz
/// (fracción de la pieza, medida sobre el WebP: la punta arriba a la izquierda, la manga abajo a la
/// derecha). Sin girar.
const _handWidth = 240.0;
const _handTips = <String, (double aspect, Offset tip)>{
  'm': (320 / 287, Offset(0.010, 0.050)),
  'f': (320 / 297, Offset(0.013, 0.034)),
  'n': (320 / 290, Offset(0.014, 0.044)),
};

class BackupView extends StatefulWidget {
  const BackupView({
    super.key,
    required this.spec,
    required this.words,
    required this.text,
    required this.onComplete,
    this.verifyWords = 3,
    this.gender = 'n',
    this.folder = '',
  });

  final BackupSpec spec;

  /// Las 12 palabras de la semilla (del motor).
  final List<String> words;
  final String Function(GText) text;

  /// Fin: la copia está comprobada (y guardada).
  final VoidCallback onComplete;
  final int verifyWords;
  final String gender;
  final String folder;

  @override
  State<BackupView> createState() => _BackupViewState();
}

class _BackupViewState extends State<BackupView> {
  late final BackupGame game = BackupGame(widget.spec, widget.words, verifyWords: widget.verifyWords);
  Timer? _hintTimer;
  bool _hint = false;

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
  String label(String k, {int? n}) {
    final g = widget.spec.labels[k];
    if (g == null) return '';
    final s = t(g);
    return n == null ? s : s.replaceAll('{n}', '$n');
  }

  void _arm() {
    _hintTimer?.cancel();
    _hint = false;
    if (game.hintKey != null) {
      _hintTimer = Timer(backupHintDelay, () {
        if (mounted) setState(() => _hint = true);
      });
    }
  }

  void _do(void Function() f) {
    final before = (game.stage, game.written, game.question, game.thoughts.length);
    setState(f);
    if ((game.stage, game.written, game.question, game.thoughts.length) != before) _arm();
    if (game.finished) widget.onComplete();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) => _build(context, box.biggest));

  Widget _build(BuildContext context, Size size) {
    final thought = game.thought;
    final hintKey = game.hintKey;
    final hint = hintKey == null ? null : widget.spec.hints[hintKey];
    final q = game.currentQuestion;

    final buttons = <Widget>[];
    if (thought == null) {
      switch (game.stage) {
        case BackupStage.lookAway:
          buttons.add(TableButton(label('show'), key: const ValueKey('backup-show'), onPressed: () => _do(game.show)));
        case BackupStage.writing:
          buttons.add(
            TableButton(label('write'), key: const ValueKey('backup-write'), onPressed: () => _do(game.write)),
          );
        case BackupStage.screenshot:
          for (var i = 0; i < widget.spec.screenshotChoices.length; i++) {
            buttons.add(
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: TableButton(
                  t(widget.spec.screenshotChoices[i]),
                  key: ValueKey('backup-screenshot-$i'),
                  onPressed: () => _do(() => game.chooseScreenshot(i)),
                ),
              ),
            );
          }
        case BackupStage.allShown:
          buttons.add(
            TableButton(
              label('done_writing'),
              key: const ValueKey('backup-done'),
              onPressed: () => _do(game.doneWriting),
            ),
          );
        case BackupStage.verify:
          if (q != null) {
            buttons.add(
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final w in q.options)
                    SizedBox(
                      width: 160,
                      child: TableButton(
                        w,
                        key: ValueKey('backup-option-$w'),
                        onPressed: () => _do(() => game.answer(w)),
                      ),
                    ),
                ],
              ),
            );
          }
        case BackupStage.store:
          for (var i = 0; i < widget.spec.storeOptions.length; i++) {
            buttons.add(
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: TableButton(
                  t(widget.spec.storeOptions[i].text),
                  key: ValueKey('backup-store-${widget.spec.storeOptions[i].item}'),
                  onPressed: () => _do(() => game.store(i)),
                ),
              ),
            );
          }
        case BackupStage.done:
          break;
      }
    }

    // Composición (revisada tras jugar el capítulo 3): el teléfono arriba, la hoja abajo, justo
    // encima de lo de abajo (botones y el recuadro de la pista, aunque aún no haya salido, para que
    // la hoja no salte ni quede tapada), y la mano entrando desde el borde de abajo de la pantalla.
    final canvasHeight = TableStage.canvasHeightFor(size);
    final scale = TableStage.scaleFor(size, canvasHeight);
    final buttonH = math.max(_buttonHeight, MediaQuery.textScalerOf(context).scale(16.5) * 1.3 + 20);
    double hintH(String key) {
      final g = widget.spec.hints[key];
      if (g == null) return 0;
      return TableBubble.heightFor(context, text: t(g), width: size.width - 24) + 6;
    }

    // Alto de lo de abajo (en la pantalla) → dónde puede acabar la hoja (en el lienzo).
    final bottomEdge = size.height - MediaQuery.paddingOf(context).bottom - 10;
    double sheetTopAbove(double reserve) => (bottomEdge - reserve - 10) / scale - _sheetHeight;
    // Al escribir: un botón y la pista, o las dos respuestas a la captura (sin moverse entre una
    // palabra y otra). Al comprobar: dos filas de opciones y la pista.
    final writeTop = sheetTopAbove(math.max(buttonH + hintH('write'), 2 * (buttonH + 6)));
    final verifyTop = sheetTopAbove(2 * buttonH + _buttonGap + hintH('verify'));
    // Lo que sobra entre el teléfono y la hoja se reparte un poco: el teléfono baja algo.
    final phoneTop = 6 + ((writeTop - (6 + _phoneSize.height + _sheetGap)) * 0.3).clamp(0.0, 80.0);
    final phone = Offset((tableSize.width - _phoneSize.width) / 2 + 0.5, phoneTop) & _phoneSize;
    final minTop = phone.bottom + _sheetGap;
    // Al comprobar, en pantallas bajas, la hoja puede tapar el marco de abajo del teléfono (sus
    // botones), nunca su pantalla: así la pista no tapa los últimos renglones.
    final sheetTop = game.stage == BackupStage.verify
        ? math.max(phone.top + phone.height * 0.8, verifyTop)
        : math.max(minTop, writeTop);
    // ¿Dónde la guardo? La hoja doblada y los sitios, encima de las tres opciones.
    final storeTop = math.max(minTop + 18, sheetTopAbove(3 * (buttonH + 6) + hintH('store')) + _sheetHeight - 92 - 8);

    final folded = game.storedIn != null || game.stage == BackupStage.store;
    final writingHand =
        game.stage == BackupStage.writing && game.thought == null && !game.blockedShown && game.written < 12;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final move = still ? Duration.zero : const Duration(milliseconds: 250);
    return SecureScreen(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: thought != null ? () => _do(game.tap) : null,
        child: TableStage(
          table: null,
          background: widget.spec.background,
          folder: widget.folder,
          lamp: const Alignment(-1, -1.2),
          canvasHeight: canvasHeight,
          objects: [
            TableObject('telefono-viejo', phone),
            if (!writingHand && !folded) TableObject('lapiz', Rect.fromLTWH(296, sheetTop + 18, 52, 48)),
            if (game.torn) ...[
              TableObject('pagina', Rect.fromLTWH(292, sheetTop + 118, 30, 36)),
              TableObject('pagina', Rect.fromLTWH(318, sheetTop + 148, 26, 32)),
              TableObject('pagina', Rect.fromLTWH(296, sheetTop + 180, 28, 34)),
            ],
            if (folded)
              for (var i = 0; i < widget.spec.storeOptions.length; i++)
                TableObject(widget.spec.storeOptions[i].item, Rect.fromLTWH(116 + i * 80.0, storeTop, 72, 92)),
          ],
          writing: [
            // La pantalla del teléfono viejo, encajada en el hueco de la pantalla de la pieza
            // (fracciones medidas sobre el PNG, como en "Los vales"), con las esquinas redondeadas,
            // una sombra interior y un brillo suave de cristal para que no parezca pegada encima.
            Positioned(
              left: phone.left + phone.width * 0.125,
              top: phone.top + phone.height * 0.162,
              width: phone.width * 0.713,
              height: phone.height * 0.588,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _PhoneScreen(game: game, label: label),
                    const IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            stops: [0, 0.35, 1],
                            colors: [Color(0x14FFFFFF), Color(0x00FFFFFF), Color(0x26000000)],
                          ),
                          border: Border.fromBorderSide(BorderSide(color: Color(0x80000000), width: 2)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // La hoja de Mayra: doce renglones fijos, uno debajo del otro (doblada al guardarla). Al
            // pasar a comprobar sube lo justo para que las opciones no tapen el renglón 12.
            AnimatedPositioned(
              duration: move,
              left: folded ? 18 : 30,
              top: folded ? storeTop : sheetTop,
              width: folded ? 88 : 260,
              height: folded ? 88 : _sheetHeight,
              child: _Sheet(words: widget.words, written: game.written, verified: game.verified, folded: folded),
            ),
            // La mano, solo mientras escribe, con la punta del lápiz al final del renglón que toca.
            if (writingHand)
              _WritingHand(
                kit: playerHands(widget.gender, 'escribe-abajo'),
                tip: Offset(
                  _penX(game.words[game.written], game.written) + 4,
                  sheetTop + 8 + game.written * _row + _row * 0.55,
                ),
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
                            key: const ValueKey('backup-hint'),
                            tooltip: UiStrings.hintButton,
                            onPressed: () => setState(() => _hint = true),
                            icon: const Icon(Icons.help_outline, color: Colors.white),
                          )
                        : const SizedBox(height: 48),
                  ),
                  const Spacer(),
                  if (thought != null) ThoughtCloud(t(thought), key: const ValueKey('backup-thought'), tapHint: true),
                  if (_hint && hint != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: TableBubble(key: const ValueKey('backup-hint-text'), text: t(hint)),
                    ),
                  ...buttons,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// La mano del jugador escribiendo: la punta del lápiz en [tip] (lienzo) y el antebrazo bajando
/// hacia el borde de abajo de la pantalla, sin girar la pieza. La manga se desvanece, así que, si no
/// llega al borde (renglones de arriba), no se ve el corte, y en los de abajo sale de la pantalla por
/// detrás de los botones.
class _WritingHand extends StatelessWidget {
  const _WritingHand({required this.kit, required this.tip});

  final String kit;
  final Offset tip;

  @override
  Widget build(BuildContext context) {
    final (aspect, at) = _handTips[kit.split('-')[2]] ?? _handTips['n']!;
    final h = _handWidth * aspect;
    return Positioned(
      left: tip.dx - at.dx * _handWidth,
      top: tip.dy - at.dy * h,
      width: _handWidth,
      height: h,
      child: IgnorePointer(
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          // Opaca en la mano, transparente hacia la manga (abajo a la derecha).
          shaderCallback: (r) => const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: [0.55, 0.9],
            colors: [Colors.white, Colors.transparent],
          ).createShader(r),
          child: KitObject(kit, width: _handWidth, key: ValueKey('backup-hand-$kit')),
        ),
      ),
    );
  }
}

/// Lo que enseña el teléfono viejo en cada paso.
class _PhoneScreen extends StatelessWidget {
  const _PhoneScreen({required this.game, required this.label});

  final BackupGame game;
  final String Function(String, {int? n}) label;

  @override
  Widget build(BuildContext context) {
    const fg = Color(0xFFF2ECE6);
    const muted = Color(0xFFA89C90);
    final q = game.currentQuestion;
    final Widget body = switch (game.stage) {
      BackupStage.lookAway => Text(
        label('look_away'),
        key: const ValueKey('backup-look-away'),
        textAlign: TextAlign.center,
        style: const TextStyle(color: fg, fontSize: 15),
      ),
      BackupStage.writing || BackupStage.screenshot =>
        game.blockedShown
            ? Text(
                label('no_capture'),
                key: const ValueKey('backup-blocked'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFFFD9A8), fontSize: 15, fontWeight: FontWeight.w600),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${game.written + 1} · ${game.words[game.written]}',
                      key: ValueKey('backup-word-${game.written + 1}'),
                      style: const TextStyle(color: fg, fontSize: 24, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    label('no_capture'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
                ],
              ),
      BackupStage.allShown => FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          key: const ValueKey('backup-all'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < game.words.length; i++)
              Text('${i + 1}. ${game.words[i]}', style: const TextStyle(color: fg, fontSize: 13)),
          ],
        ),
      ),
      BackupStage.verify => FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 108,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label('verify_title'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted, fontSize: 12),
              ),
              const SizedBox(height: 10),
              if (q != null)
                Text(
                  label('verify_ask', n: q.position),
                  key: ValueKey('backup-ask-${q.position}'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              if (game.wrongAt != null) ...[
                const SizedBox(height: 8),
                Text(
                  label('verify_wrong', n: game.wrongAt),
                  key: const ValueKey('backup-wrong'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFE6A39B), fontSize: 13),
                ),
              ],
            ],
          ),
        ),
      ),
      // Una línea que se encoge si no cabe: nunca parte una palabra ("Copia comp robada").
      BackupStage.store || BackupStage.done => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label('verified'),
          key: const ValueKey('backup-verified'),
          maxLines: 1,
          softWrap: false,
          style: const TextStyle(color: fg, fontSize: 15),
        ),
      ),
    };
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: const Color(0xFF17130F), borderRadius: BorderRadius.circular(8)),
      alignment: Alignment.center,
      child: body,
    );
  }
}

/// La hoja: doce renglones numerados en dos columnas, con lo ya escrito a mano. Al comprobarla, un
/// brillo naranja tenue en el borde (el único naranja del minijuego).
class _Sheet extends StatelessWidget {
  const _Sheet({required this.words, required this.written, required this.verified, required this.folded});

  final List<String> words;
  final int written;
  final bool verified;
  final bool folded;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('backup-sheet-$written'),
      decoration: verified
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              boxShadow: const [BoxShadow(color: Color(0x66F7931A), blurRadius: 14, spreadRadius: 2)],
            )
          : null,
      child: folded
          ? const KitObject('hoja-doblada', width: 88)
          : TablePaper(
              padding: const EdgeInsets.fromLTRB(14, 8, 10, 6),
              child: HandSheet(words: words, written: written, columns: 1, size: 13.5, rowHeight: _row),
            ),
    );
  }
}

/// Las palabras escritas a mano, numeradas. Con [columns] 1, doce renglones fijos, uno debajo del
/// otro (la hoja del minijuego): nada se mueve al escribir. Con 2, dos columnas de seis ("Tu hoja").
class HandSheet extends StatelessWidget {
  const HandSheet({
    super.key,
    required this.words,
    this.written = 12,
    this.size = 15,
    this.columns = 2,
    this.rowHeight,
  });

  final List<String> words;
  final int written;
  final double size;
  final int columns;

  /// Alto fijo de cada renglón (una columna).
  final double? rowHeight;

  Widget _line(int i) => SizedBox(
    height: rowHeight,
    child: Text(
      '${i + 1}. ${i < written ? words[i] : ''}',
      key: i < written ? ValueKey('sheet-word-${i + 1}') : null,
      maxLines: 1,
      softWrap: false,
      // Sin recortar: los rabos de p, g, q, y, j bajan un poco más que el renglón de la letra a mano.
      overflow: TextOverflow.visible,
      style: hand(size),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (columns == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [for (var i = 0; i < words.length; i++) _line(i)],
      );
    }
    Widget col(int from) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = from; i < from + 6 && i < words.length; i++)
          Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: _line(i)),
      ],
    );
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topLeft,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [col(0), const SizedBox(width: 18), col(6)]),
    );
  }
}

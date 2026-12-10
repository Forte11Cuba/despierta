// Interfaz de "La hoja" (script.md §12.7, specs/03-twelve-words.md §5), plano "mesa": la mesita
// del cuarto de día, el teléfono viejo arriba a la derecha (una palabra cada vez, grande) y la hoja
// de Mayra en el centro, donde la mano copia las palabras numeradas. Lo escrito lo pinta el motor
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

/// El teléfono viejo en el lienzo de 360×640 (la imagen es 188×320) y la hoja debajo.
const _phone = Rect.fromLTWH(100, 6, 159, 270);
const _sheetTop = 282.0;
const _row = 15.5;

/// Dónde acaba, más o menos, lo escrito en el renglón [i] con la palabra [word] (letra a mano de
/// 13,5: unos 6,6 de ancho por letra), sin pasar del borde de la hoja.
double _penX(String word, int i) => math.min(30 + 14 + ('${i + 1}. $word'.length) * 6.6, 230);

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
  Widget build(BuildContext context) {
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

    final folded = game.storedIn != null || game.stage == BackupStage.store;
    final writingHand =
        game.stage == BackupStage.writing && game.thought == null && !game.blockedShown && game.written < 12;
    return SecureScreen(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: thought != null ? () => _do(game.tap) : null,
        child: TableStage(
          table: null,
          background: widget.spec.background,
          folder: widget.folder,
          lamp: const Alignment(-1, -1.2),
          // Composición (revisada tras jugar el capítulo 3): el teléfono grande arriba y la hoja
          // debajo; la mano solo mientras escribe, junto al renglón que toca.
          objects: [
            const TableObject('telefono-viejo', _phone),
            if (!writingHand && !folded) const TableObject('lapiz', Rect.fromLTWH(296, 300, 52, 48)),
            if (game.torn) ...[
              const TableObject('pagina', Rect.fromLTWH(292, 400, 30, 36)),
              const TableObject('pagina', Rect.fromLTWH(318, 430, 26, 32)),
              const TableObject('pagina', Rect.fromLTWH(296, 462, 28, 34)),
            ],
            if (folded)
              for (var i = 0; i < widget.spec.storeOptions.length; i++)
                TableObject(widget.spec.storeOptions[i].item, Rect.fromLTWH(116 + i * 80.0, 300, 72, 92)),
          ],
          writing: [
            // La pantalla del teléfono viejo, encajada en el hueco de la pantalla de la pieza
            // (fracciones medidas sobre el PNG, como en "Los vales"), con las esquinas redondeadas,
            // una sombra interior y un brillo suave de cristal para que no parezca pegada encima.
            Positioned(
              left: _phone.left + _phone.width * 0.125,
              top: _phone.top + _phone.height * 0.162,
              width: _phone.width * 0.713,
              height: _phone.height * 0.588,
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
            // La hoja de Mayra: doce renglones fijos, uno debajo del otro (doblada al guardarla).
            Positioned(
              left: folded ? 18 : 30,
              top: folded ? 300 : _sheetTop,
              width: folded ? 88 : 260,
              height: folded ? 88 : 12 * _row + 22,
              child: _Sheet(words: widget.words, written: game.written, verified: game.verified, folded: folded),
            ),
            // La mano, solo mientras escribe, desde tu lado de la mesa (abajo a la derecha): la pieza
            // (punta del lápiz abajo a la derecha, manga arriba a la izquierda) se gira media vuelta y
            // la punta queda justo donde acaba la palabra del renglón que toca; la manga se desvanece.
            // Así escribe sobre la hoja y no tapa el teléfono.
            if (writingHand)
              Positioned(
                left: _penX(game.words[game.written], game.written) - 4,
                top: _sheetTop + 8 + game.written * _row + _row * 0.6,
                width: 118,
                height: 100,
                child: IgnorePointer(
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (r) => const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      stops: [0.62, 1],
                      colors: [Colors.white, Colors.transparent],
                    ).createShader(r),
                    child: RotatedBox(
                      quarterTurns: 2,
                      child: KitObject(playerHands(widget.gender, 'escribe'), width: 118),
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

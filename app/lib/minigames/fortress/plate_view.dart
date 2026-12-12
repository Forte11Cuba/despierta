// Minijuego 2 (`type: plate`): "La chapa" (specs/08-the-fortress.md §6).
//
// Estampar las 4 primeras letras de cada palabra (las de 3 letras, enteras) en acero, en orden y
// numeradas, con la pantallita de la cajita al lado (4 palabras por página) y Pedrito de espaldas.
// Protegido con `FLAG_SECURE`.

import 'package:flutter/material.dart';

import '../../bitcoin_apps/cajita/cajita_colors.dart';
import '../../engine/model.dart' show GText;
import '../../phone/secure_screen.dart';
import '../../phone/ui_strings.dart';
import 'fortress_specs.dart';
import 'fortress_widgets.dart';
import 'plate_game.dart';

class PlateView extends StatefulWidget {
  const PlateView({
    super.key,
    required this.spec,
    required this.words,
    required this.text,
    required this.onComplete,
  });

  final PlateSpec spec;
  final List<String> words;
  final String Function(GText) text;
  final void Function(Map<String, int> vars) onComplete;

  @override
  State<PlateView> createState() => _PlateViewState();
}

class _PlateViewState extends State<PlateView> {
  late final PlateGame _game = PlateGame(widget.words, maxLetters: widget.spec.fullWords ? 0 : widget.spec.letters);
  final Map<String, int> _vars = {};
  String _speech = '';
  bool _isThought = false;
  bool _showedThreeLetter = false;

  static const _alphabet = [
    ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I'],
    ['J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R'],
    ['S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'],
  ];

  @override
  void initState() {
    super.initState();
    if (widget.spec.intro.isNotEmpty) {
      _speech = widget.spec.intro.map(widget.text).join(' ');
    }
    _checkRowHooks();
  }

  void _checkRowHooks() {
    if (_game.done) return;
    if (!_showedThreeLetter && _game.currentIsThreeLetter && widget.spec.threeLetterThink != null) {
      _showedThreeLetter = true;
      _speech = widget.text(widget.spec.threeLetterThink!);
      _isThought = true;
    } else if (widget.spec.onRow[_game.row + 1] case final gt?) {
      _speech = widget.text(gt);
      _isThought = false;
    }
  }

  void _tapLetter(String letter) {
    final res = _game.stamp(letter);
    setState(() {
      if (res == StampResult.wrongLetter) {
        _vars.addAll(widget.spec.wrongLetterSet);
        if (widget.spec.wrongLetterThink != null) {
          _speech = widget.text(widget.spec.wrongLetterThink!);
          _isThought = true;
        }
      } else if (res == StampResult.allDone) {
        if (widget.spec.done.isNotEmpty) {
          _speech = widget.spec.done.map(widget.text).join(' ');
          _isThought = false;
        }
      } else if (res == StampResult.wordDone) {
        _checkRowHooks();
      }
    });
  }

  void _nextPage() {
    if (!_game.advancePage()) return;
    setState(_checkRowHooks);
  }

  @override
  Widget build(BuildContext context) {
    final start = _game.page * 4;
    return SecureScreen(
      child: Material(
        key: ValueKey('plate-${widget.spec.id}'),
        color: const Color(0xFF151618),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_speech.isNotEmpty)
                  FortressSpeechBanner(
                    text: _speech,
                    sign: _isThought ? null : widget.spec.guideSign,
                    thought: _isThought,
                  ),
                const SizedBox(height: 8),
                // Mini pantalla de la cajita con las 4 palabras de la página actual.
                Container(
                  key: ValueKey('plate-cajita-page-${_game.page}'),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: CajitaColors.bg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: CajitaColors.contacts, width: 1.2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text(
                            UiStrings.cjWordsRange(start + 1, start + 4),
                            style: const TextStyle(color: CajitaColors.secondary, fontSize: 11),
                          ),
                          const Spacer(),
                          if (_game.awaitingNextPage)
                            GestureDetector(
                              key: const ValueKey('plate-next-page'),
                              onTap: _nextPage,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: CajitaColors.focus,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  UiStrings.cjNext,
                                  style: TextStyle(
                                    color: CajitaColors.focusInk,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            )
                          else
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/images/kit/martillo.webp',
                                  width: 22,
                                  height: 22,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${_game.page + 1}/3',
                                  style: const TextStyle(color: CajitaColors.secondary, fontSize: 11),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          for (var i = 0; i < 4 && start + i < _game.words.length; i++)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: !_game.done && !_game.awaitingNextPage && _game.row == start + i
                                    ? CajitaColors.focus
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '${start + i + 1} ${_game.words[start + i]}',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: !_game.done && !_game.awaitingNextPage && _game.row == start + i
                                      ? CajitaColors.focusInk
                                      : CajitaColors.text,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    child: SteelPlateCard(
                      stamped: _game.stamped,
                      targetLengths: [for (var i = 0; i < _game.words.length; i++) _game.targetFor(i).length],
                      activeRow: _game.done || _game.awaitingNextPage ? null : _game.row,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (_game.done)
                  FilledButton(
                    key: const ValueKey('plate-finish'),
                    style: FilledButton.styleFrom(
                      backgroundColor: CajitaColors.focus,
                      foregroundColor: CajitaColors.focusInk,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => widget.onComplete(_vars),
                    child: const Text(UiStrings.njContinue, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  )
                else
                  // Caja de punzones A–Z (sin Ñ: lista inglesa).
                  Column(
                    key: const ValueKey('plate-punches'),
                    children: [
                      for (final row in _alphabet)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (final letter in row)
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 2),
                                    child: GestureDetector(
                                      key: ValueKey('punch-$letter'),
                                      onTap: _game.awaitingNextPage ? null : () => _tapLetter(letter),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(5),
                                        child: Container(
                                          height: 38,
                                          decoration: BoxDecoration(
                                            color: _game.awaitingNextPage
                                                ? const Color(0xFF1F2124)
                                                : const Color(0xFF2D3137),
                                            borderRadius: BorderRadius.circular(5),
                                            border: Border.all(color: const Color(0xFF5A606A)),
                                          ),
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              Image.asset(
                                                'assets/images/kit/punzon.webp',
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, _, _) => const SizedBox.shrink(),
                                              ),
                                              ColoredBox(
                                                color: _game.awaitingNextPage
                                                    ? const Color(0xBB181A1D)
                                                    : const Color(0x6616181C),
                                              ),
                                              Center(
                                                child: Text(
                                                  letter,
                                                  style: TextStyle(
                                                    color: _game.awaitingNextPage
                                                        ? CajitaColors.disabled
                                                        : Colors.white,
                                                    fontSize: 15,
                                                    fontFamily: 'monospace',
                                                    fontWeight: FontWeight.w800,
                                                    shadows: const [
                                                      Shadow(
                                                        color: Color(0xCC000000),
                                                        offset: Offset(0, 1),
                                                        blurRadius: 2,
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
                                  ),
                                ),
                            ],
                          ),
                        ),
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

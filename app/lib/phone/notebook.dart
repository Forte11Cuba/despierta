// La libreta de objetivos (pedida por el director, 8 dic 2026): al tocar el panel de objetivos se
// abre una hoja de cuaderno cuadriculado, con letra a mano. Una página por capítulo; los
// objetivos cumplidos van tachados con marcador azul y una palomita; el actual, resaltado. El
// último objetivo nuevo se escribe con una animación breve (sin ella si se piden menos animaciones).

import 'package:flutter/material.dart';

import 'apps/settings.dart' show openLaterQuiz;
import 'game_controller.dart';
import 'ui_strings.dart';

const _paper = Color(0xFFFBF8EF);
const _grid = Color(0xFFCFDCE8);
const _ink = Color(0xFF26323F);
const _marker = Color(0x993B7DD8); // Marcador azul translúcido
const _highlight = Color(0x66FFE066); // Resaltador del objetivo actual

/// Fuente manuscrita empaquetada (pubspec.yaml).
const handwriting = 'Handwriting';

/// Abre la libreta en la página del capítulo actual. Si hay una página nueva desde la última vez,
/// pasa la hoja desde la anterior.
Future<void> openNotebook(BuildContext context, GameController c) {
  // Dentro del marco del teléfono (PhoneNavigator), como sus avisos.
  return showGeneralDialog<void>(
    context: context,
    useRootNavigator: false,
    barrierDismissible: true,
    barrierLabel: UiStrings.notebook,
    barrierColor: const Color(0x99000000),
    pageBuilder: (context, _, _) => NotebookView(c: c),
  );
}

class NotebookView extends StatefulWidget {
  const NotebookView({super.key, required this.c});

  final GameController c;

  /// Objetivos ya escritos en la libreta (por página), para animar solo los nuevos. No se guarda:
  /// al volver a abrir el juego se ven ya escritos.
  static final Map<String, int> written = {};

  /// Páginas que había la última vez que se abrió.
  static int seenPages = 0;

  @override
  State<NotebookView> createState() => _NotebookViewState();
}

class _NotebookViewState extends State<NotebookView> {
  late final List<NotebookSheet> pages = widget.c.notebookPages;
  late final PageController _pc;

  @override
  void initState() {
    super.initState();
    final last = pages.length - 1;
    final turn = NotebookView.seenPages > 0 && NotebookView.seenPages <= last;
    _pc = PageController(initialPage: turn ? last - 1 : last);
    NotebookView.seenPages = pages.length;
    if (turn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        still
            ? _pc.jumpToPage(last)
            : _pc.animateToPage(last, duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
      });
    }
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final quiz = c.pendingDiagnostic;
    final quizLink = quiz == null
        ? null
        : InkWell(
            key: const ValueKey('notebook-diagnostic'),
            onTap: () async {
              await openLaterQuiz(context, c, quiz);
              if (mounted) setState(() {});
            },
            child: Row(
              children: [
                const Icon(Icons.arrow_forward, color: _ink, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    c.engine.text(quiz.title),
                    style: const TextStyle(
                      fontFamily: handwriting,
                      color: _ink,
                      fontSize: 22,
                      height: 1.25,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 40, 14, 24),
        child: Material(
          key: const ValueKey('notebook'),
          color: _paper,
          elevation: 8,
          borderRadius: BorderRadius.circular(6),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _GridPaper())),
              PageView(
                controller: _pc,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    _Page(
                      sheet: pages[i],
                      animateNew: i == pages.length - 1,
                      // El diagnóstico aplazado, apuntado al final de la página actual (T-024).
                      diagnostic: i == pages.length - 1 ? quizLink : null,
                    ),
                ],
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  key: const ValueKey('notebook-close'),
                  tooltip: UiStrings.close,
                  icon: const Icon(Icons.close, color: _ink),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.sheet, required this.animateNew, this.diagnostic});

  final NotebookSheet sheet;
  final bool animateNew;
  final Widget? diagnostic;

  @override
  Widget build(BuildContext context) {
    final before = NotebookView.written[sheet.title] ?? sheet.items.length;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    NotebookView.written[sheet.title] = sheet.items.length;
    const style = TextStyle(fontFamily: handwriting, color: _ink, fontSize: 22, height: 1.25);
    return ListView(
      padding: const EdgeInsets.fromLTRB(26, 22, 26, 26),
      children: [
        Text(sheet.title, style: style.copyWith(fontSize: 27), key: const ValueKey('notebook-title')),
        const SizedBox(height: 16),
        for (var i = 0; i < sheet.items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _WriteIn(
              animate: animateNew && !still && i >= before,
              child: _Item(text: sheet.items[i].text, done: sheet.items[i].done, style: style),
            ),
          ),
        if (diagnostic != null) ...[const SizedBox(height: 8), diagnostic!],
      ],
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.text, required this.done, required this.style});

  final String text;
  final bool done;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final line = Text(text, style: style, key: ValueKey('note-${done ? 'done' : 'now'}-$text'));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 30,
          child: done ? CustomPaint(size: const Size(24, 24), painter: _Tick()) : null,
        ),
        Expanded(
          child: done
              ? CustomPaint(foregroundPainter: _MarkerStrike(), child: line)
              : DecoratedBox(
                  decoration: BoxDecoration(color: _highlight, borderRadius: BorderRadius.circular(4)),
                  child: line,
                ),
        ),
      ],
    );
  }
}

/// El texto nuevo aparece de izquierda a derecha, como si se escribiera.
class _WriteIn extends StatelessWidget {
  const _WriteIn({required this.animate, required this.child});

  final bool animate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!animate) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOut,
      builder: (_, v, c) => ClipRect(
        child: Align(alignment: Alignment.centerLeft, widthFactor: v, child: c),
      ),
      child: child,
    );
  }
}

/// Cuadrícula de cuaderno y margen rojo.
class _GridPaper extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = _grid
      ..strokeWidth = 0.7;
    const step = 18.0;
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
    canvas.drawLine(
      const Offset(20, 0),
      Offset(20, size.height),
      Paint()
        ..color = const Color(0x66D9534F)
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_GridPaper old) => false;
}

/// Raya de marcador azul, gruesa y algo torcida, sobre el texto cumplido.
class _MarkerStrike extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * 0.55;
    final path = Path()
      ..moveTo(0, y + 1)
      ..quadraticBezierTo(size.width * 0.5, y - 3, size.width, y);
    canvas.drawPath(
      path,
      Paint()
        ..color = _marker
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 6,
    );
  }

  @override
  bool shouldRepaint(_MarkerStrike old) => false;
}

/// Palomita azul, a mano alzada.
class _Tick extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.12, size.height * 0.55)
      ..lineTo(size.width * 0.4, size.height * 0.82)
      ..quadraticBezierTo(size.width * 0.6, size.height * 0.35, size.width * 0.92, size.height * 0.15);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF2F6FCC)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_Tick old) => false;
}

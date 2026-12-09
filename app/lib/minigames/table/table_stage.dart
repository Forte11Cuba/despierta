// La mesa del portal: el escenario común de los minijuegos de "mesa" (informe de estilo de los
// minijuegos, 9 dic 2026, §2 y §5.6). Un `Stack` por capas:
//
//   1. Fondo: la viñeta del guion (`image`), oscurecida con un `ColorFilter` (nunca BackdropFilter).
//   2. Halo de la lámpara: un degradado radial estático, pintado una vez (`RepaintBoundary`).
//   3. Objetos: lo que será imagen del kit (cuadernos, cubiletes, taza, lámpara), colocados en un
//      lienzo lógico de 360×640 que se escala a la pantalla. Mientras no llegan, marcadores grises.
//   4. Lo escrito: lo que pinta el motor (letra a mano, cuadrícula, cifras, dados, sellos, marcas).
//   5. Interfaz: globos, pistas y botones grandes, en coordenadas reales de la pantalla.
//
// Las capas 3 y 4 comparten el lienzo de 360×640, alineado arriba: en un teléfono de 360×640 dp la
// escala es 1, y en pantallas más altas la interfaz de abajo gana sitio. Sin dependencias nuevas.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../phone/comic_view.dart' show SceneImage;
import '../../phone/notebook.dart' show handwriting;

/// Tamaño del lienzo lógico.
const tableSize = Size(360, 640);

/// Kit de objetos de la mesa (`assets/images/kit/<id>.webp`, sin texto; script.md §2.1.1). Un id
/// que no esté aquí se dibuja como marcador gris del mismo tamaño: para añadir una pieza nueva basta
/// con dejar el WebP en la carpeta y poner aquí su id.
final tableKit = <String>{
  'mesa-noche', // Fondo: la mesa del portal, cenital, de noche (720×1280)
  'cuaderno-abierto', // Tu cuaderno
  'cuaderno-cerrado', // Los de los vecinos
  'pagina', // Página arrancada en blanco
  'taza', // Taza de peltre
  'cubilete-pie',
  'cubilete-volcado',
  'lupa', // Mercy: "yo miro"
  'lapiz',
  'lampara-mesa', // La lámpara recargable vista desde arriba, en la mesa
  'mano-mayor',
  // La hoja (capítulo 3): el teléfono viejo y los sitios donde guardarla.
  for (final o in ['telefono-viejo', 'funda', 'libro', 'bolsita', 'hoja-doblada']) o,
  // Objetos del trueque (también las fotos de los chats, script.md §7.1).
  for (final o in ['lampara', 'huevos', 'cafe', 'jabon', 'pollo', 'jaba']) o,
  // La subasta (script.md §12.4.1).
  for (final o in ['billete', 'imprenta', 'imprenta-palanca', 'manos-vendedor', 'pizarrita']) o,
  // Avatares-seña de los vecinos (script.md §2.1.1).
  for (final who in ['yunior', 'mayra', 'rolando', 'mercy', 'yosvany']) 'sign-$who',
  for (final pose in ['apoyadas', 'senala', 'escribe', 'tira', 'sujeta', 'entrega', 'recibe']) 'hands-yunior-$pose',
  // Manos del jugador según el género elegido (m, f, n); si falta la variante, la n.
  for (final g in ['m', 'f', 'n'])
    for (final pose in ['apoyadas', 'senala', 'escribe', 'tira', 'sujeta']) 'hands-jugador-$g-$pose',
  'hands-jugador-f-ofrece',
  'hands-jugador-n-ofrece', // `ofrece` aún no existe en `m`: usa la `n`.
  // Manos de los vecinos, con su tono de gris.
  for (final who in ['rolando', 'mayra', 'yosvany'])
    for (final pose in ['apoyadas', 'senala', 'escribe', 'tira']) 'hands-$who-$pose',
  for (final pose in ['apoyadas', 'senala', 'escribe', 'lupa']) 'hands-mercy-$pose',
  // Capítulo 4: Tomás, su libreta (la cadena de "Dos cubos") y su seña.
  'libreta-tomas',
  'sign-tomas',
  for (final pose in ['apoyadas', 'senala', 'sujeta', 'entrega', 'recibe']) 'hands-tomas-$pose',
  // Capítulo 5: los vales, el carbón, la cafetera, el teléfono de los vecinos y la seña de Kiko.
  for (final o in ['vale', 'vale-doblado', 'vale-arrugado', 'carbon', 'cafetera', 'telefono-vecino', 'sign-kiko']) o,
  for (final pose in ['entrega', 'recibe', 'sujeta']) 'hands-mercy-$pose',
  for (final pose in ['entrega', 'recibe', 'sujeta']) 'hands-rolando-$pose',
};

/// Manos del jugador en una postura (`apoyadas`, `senala`, `escribe`, `tira`, `sujeta`, `ofrece`),
/// con la variante de su género (`m`, `f`, `n`) o, si aún no existe, la neutra.
String playerHands(String gender, String pose) {
  final own = 'hands-jugador-$gender-$pose';
  return tableKit.contains(own) ? own : 'hands-jugador-n-$pose';
}

/// Manos de un vecino (`hands-<id>-<postura>`). Si esa postura aún no existe, la primera de
/// [fallback] que sí; si ninguna, el id pedido (marcador gris).
String neighborHands(String id, String pose, {List<String> fallback = const []}) {
  for (final p in [pose, ...fallback]) {
    if (tableKit.contains('hands-$id-$p')) return 'hands-$id-$p';
  }
  return 'hands-$id-$pose';
}

String kitAsset(String id) => 'assets/images/kit/$id.webp';

/// Precarga las piezas del kit de un minijuego (en `didChangeDependencies`), para que no parpadeen.
void precacheKit(BuildContext context, Iterable<String> ids) {
  for (final id in ids) {
    if (tableKit.contains(id)) precacheImage(AssetImage(kitAsset(id)), context).ignore();
  }
}

/// Papel y tinta de lo escrito por el motor.
abstract final class TableInk {
  static const paper = Color(0xFFECE8DE);
  static const grid = Color(0xFFCBD3DB);
  static const ink = Color(0xFF2B3036);
  static const faded = Color(0xFF7A828A);
  static const ok = Color(0xFF3F7D45);
  static const bad = Color(0xFF9C3B33);

  /// El naranja solo marca lo que es Bitcoin o lo bueno de la lección (la página aceptada).
  static const orange = Color(0xFFF7931A);
}

/// Texto a mano (Patrick Hand), para todo lo que se escribe en la mesa.
TextStyle hand(double size, {Color color = TableInk.ink, TextDecoration? decoration}) => TextStyle(
  fontFamily: handwriting,
  fontSize: size,
  height: 1.15,
  color: color,
  decoration: decoration,
  decorationColor: TableInk.bad,
);

/// Un objeto del kit en el lienzo: [rect] en coordenadas lógicas (0–360, 0–640).
class TableObject {
  const TableObject(this.kit, this.rect, {this.key});

  final String kit;
  final Rect rect;
  final Key? key;
}

class TableStage extends StatelessWidget {
  const TableStage({
    super.key,
    this.table = 'mesa-noche',
    this.background,
    this.folder = '',
    this.lamp = const Alignment(-0.85, -0.75),
    this.objects = const [],
    required this.writing,
    required this.ui,
  });

  /// Fondo del kit (la mesa). Si no existe, se usa [background].
  final String? table;

  /// `image` de la escena (IMG-NNN), o null.
  final String? background;
  final String folder;

  /// Dónde está la lámpara: centro del halo.
  final Alignment lamp;
  final List<TableObject> objects;

  /// Lo escrito por el motor, con `Positioned` en coordenadas del lienzo.
  final List<Widget> writing;
  final Widget ui;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF15181B),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (table != null && tableKit.contains(table))
            ColorFiltered(
              colorFilter: const ColorFilter.mode(Color(0x40000000), BlendMode.darken),
              child: Image.asset(
                kitAsset(table!),
                fit: BoxFit.cover,
                cacheWidth: (MediaQuery.sizeOf(context).width * MediaQuery.devicePixelRatioOf(context)).round(),
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            )
          else if (background != null)
            ColorFiltered(
              colorFilter: const ColorFilter.mode(Color(0xB3000000), BlendMode.darken),
              child: SceneImage(background!, folder: folder),
            ),
          RepaintBoundary(child: CustomPaint(painter: _HaloPainter(lamp))),
          Align(
            alignment: Alignment.topCenter,
            child: FittedBox(
              fit: BoxFit.contain,
              alignment: Alignment.topCenter,
              child: SizedBox.fromSize(
                size: tableSize,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final o in objects)
                      Positioned.fromRect(
                        rect: o.rect,
                        child: KitObject(o.kit, key: o.key, width: o.rect.width),
                      ),
                    ...writing,
                  ],
                ),
              ),
            ),
          ),
          ui,
        ],
      ),
    );
  }
}

/// Un objeto del kit: su imagen si ya existe; si no, un marcador gris (con su id solo en
/// depuración: no es texto del juego).
class KitObject extends StatelessWidget {
  const KitObject(this.kit, {super.key, this.width = 120, this.fit = BoxFit.contain});

  final String kit;

  /// Ancho lógico, para decodificar la imagen al tamaño en que se ve (`cacheWidth`).
  final double width;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (tableKit.contains(kit)) {
      return Image.asset(
        kitAsset(kit),
        fit: fit,
        cacheWidth: (width * MediaQuery.devicePixelRatioOf(context) * 1.25).round(),
        errorBuilder: (_, _, _) => _marker(),
      );
    }
    return _marker();
  }

  Widget _marker() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0x33A0A8B0),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0x55A0A8B0)),
      ),
      alignment: Alignment.bottomRight,
      padding: const EdgeInsets.all(2),
      child: kDebugMode
          ? Text(kit, style: const TextStyle(color: Color(0x88C0C8D0), fontSize: 8))
          : const SizedBox.shrink(),
    );
  }
}

/// Halo cálido pálido de la lámpara (amarillo crema, no ámbar).
class _HaloPainter extends CustomPainter {
  const _HaloPainter(this.at);

  final Alignment at;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = at.alongSize(size);
    final r = size.longestSide * 0.75;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: const [Color(0x33FFF3D6), Color(0x10FFF3D6), Color(0x00FFF3D6)],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );
  }

  @override
  bool shouldRepaint(_HaloPainter old) => old.at != at;
}

/// Papel cuadriculado, como la libreta de objetivos.
class TablePaper extends StatelessWidget {
  const TablePaper({super.key, required this.child, this.border, this.padding = const EdgeInsets.all(10)});

  final Widget child;
  final Color? border;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: TableInk.paper,
        borderRadius: BorderRadius.circular(4),
        border: border == null ? null : Border.all(color: border!, width: 2.5),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 4, offset: Offset(0, 2))],
      ),
      child: CustomPaint(
        painter: const _GridPainter(),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = TableInk.grid
      ..strokeWidth = 0.6;
    for (var x = 12.0; x < size.width; x += 12) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (var y = 12.0; y < size.height; y += 12) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}

/// Globo de un vecino (o recuadro sin nombre), con aspecto de papel.
class TableBubble extends StatelessWidget {
  const TableBubble({super.key, this.name, required this.text, this.align = CrossAxisAlignment.start});

  final String? name;
  final String text;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F1EA),
        borderRadius: BorderRadius.circular(name == null ? 4 : 14),
        border: Border.all(color: const Color(0xFF8B939B)),
      ),
      child: Column(
        crossAxisAlignment: align,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (name != null)
            Text(
              name!,
              style: const TextStyle(color: TableInk.faded, fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
          Text(
            text,
            style: TextStyle(
              color: TableInk.ink,
              fontSize: 15,
              height: 1.3,
              fontStyle: name == null ? FontStyle.italic : FontStyle.normal,
            ),
          ),
        ],
      ),
    );
  }
}

/// Botón grande de la mesa, con aspecto de papel (no naranja: el naranja es para Bitcoin).
class TableButton extends StatelessWidget {
  const TableButton(this.label, {super.key, required this.onPressed, this.primary = true});

  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: primary ? const Color(0xFFE9E4D8) : const Color(0xFF3A4046),
        foregroundColor: primary ? TableInk.ink : Colors.white,
        minimumSize: const Size.fromHeight(48),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
      ),
      onPressed: onPressed,
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

enum MarkKind { ok, bad, same, differ }

/// Marca a mano (✓, ✗, =, ≠) dibujada con trazos: la letra a mano solo trae latín, y así la marca
/// se ve igual en todos los teléfonos.
class HandMark extends StatelessWidget {
  const HandMark(this.kind, {super.key, this.size = 18});

  final MarkKind kind;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _MarkPainter(kind));
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.kind);

  final MarkKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final ok = kind == MarkKind.ok || kind == MarkKind.same;
    final p = Paint()
      ..color = ok ? TableInk.ok : TableInk.bad
      ..strokeWidth = w * 0.13
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    switch (kind) {
      case MarkKind.ok:
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.12, h * 0.55)
            ..lineTo(w * 0.4, h * 0.82)
            ..lineTo(w * 0.9, h * 0.15),
          p,
        );
      case MarkKind.bad:
        canvas.drawLine(Offset(w * 0.18, h * 0.18), Offset(w * 0.82, h * 0.82), p);
        canvas.drawLine(Offset(w * 0.82, h * 0.18), Offset(w * 0.18, h * 0.82), p);
      case MarkKind.same || MarkKind.differ:
        canvas.drawLine(Offset(w * 0.15, h * 0.38), Offset(w * 0.85, h * 0.38), p);
        canvas.drawLine(Offset(w * 0.15, h * 0.66), Offset(w * 0.85, h * 0.66), p);
        if (kind == MarkKind.differ) canvas.drawLine(Offset(w * 0.65, h * 0.12), Offset(w * 0.35, h * 0.9), p);
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.kind != kind;
}

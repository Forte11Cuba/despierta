import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../bitcoin_apps/maranon/voucher_view.dart';
import '../bitcoin_apps/naranjita/address_view.dart' show QrView;
import '../bitcoin_apps/naranjita/lightning/ln_screens.dart' show InvoiceFace;
import 'screen_quad.dart';
import '../engine/model.dart';
import 'effects.dart';
import 'quote_card.dart';
import 'ui_strings.dart';
import '../engine/quotes.dart';
import 'game_controller.dart';

/// Imagen de una viñeta. Si el archivo aún no existe, un marcador gris con su id.
/// Ruta del WebP de una imagen del guion. Cada capítulo numera sus imágenes desde IMG-001; con
/// carpeta delante se reutiliza la de otro capítulo sin duplicar el archivo en el APK.
String imageAssetPath(String folder, String id) {
  if (id.contains('/')) return 'assets/images/$id.webp';
  return folder.isEmpty ? 'assets/images/$id.webp' : 'assets/images/$folder/$id.webp';
}

/// ¿Es una variante por género de una imagen del guion (`…/IMG-NNN-m.webp`, `-f`, `-n`)?
final _variantRe = RegExp(r'^assets/images/(?:.+/)?IMG-\d{3}-[mfn]\.webp$');

/// De todos los assets empaquetados, las variantes por género de las imágenes del guion.
Set<String> imageVariantsOf(Iterable<String> assets) => {
  for (final a in assets)
    if (_variantRe.hasMatch(a)) a,
};

/// Ruta del WebP que se muestra para una imagen del guion, según el género del jugador (script.md
/// §8.0): si existe `IMG-NNN-<género>.webp`, esa; si no, `IMG-NNN-n.webp`; si no hay variantes,
/// `IMG-NNN.webp`. Las tres variantes comparten encuadre (`screen`/`screen_corners` valen igual).
/// [variants] son las variantes empaquetadas ([imageVariantsOf]); sin ellas, la imagen base.
String sceneImageAsset(String folder, String id, {Gender gender = Gender.n, Set<String> variants = const {}}) {
  final base = imageAssetPath(folder, id);
  if (variants.isEmpty) return base;
  final stem = base.substring(0, base.length - '.webp'.length);
  for (final g in {gender, Gender.n}) {
    final v = '$stem-${g.name}.webp';
    if (variants.contains(v)) return v;
  }
  return base;
}

/// Género del jugador y variantes de imagen empaquetadas, para que [SceneImage] (y lo que lee el
/// tamaño de la viñeta) elija la variante. Va encima del navegador, así llega a todas las rutas.
/// Sin este ámbito (tests sueltos), se usa la imagen base.
class SceneImageScope extends InheritedWidget {
  const SceneImageScope({super.key, required this.gender, required this.variants, required super.child});

  final Gender gender;
  final Set<String> variants;

  static SceneImageScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SceneImageScope>();

  /// Ruta de la imagen [id] de [folder] para el jugador de este contexto.
  static String assetOf(BuildContext context, String folder, String id) {
    final s = maybeOf(context);
    return s == null ? imageAssetPath(folder, id) : sceneImageAsset(folder, id, gender: s.gender, variants: s.variants);
  }

  @override
  bool updateShouldNotify(SceneImageScope old) => gender != old.gender || !identical(variants, old.variants);
}

class SceneImage extends StatelessWidget {
  const SceneImage(this.id, {super.key, required this.folder});

  /// `IMG-NNN` (del capítulo) o `<carpeta>/IMG-NNN` (de otro capítulo, script.md §8.0).
  final String id;

  /// Carpeta del capítulo en curso en `assets/images/` (por ejemplo `01-melting-money`).
  final String folder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final px = (c.maxWidth * MediaQuery.devicePixelRatioOf(context)).round();
        return Image.asset(
          SceneImageScope.assetOf(context, folder, id),
          fit: BoxFit.cover,
          width: c.maxWidth,
          height: c.maxHeight,
          // Decodifica al tamaño de la pantalla, no al del archivo: ahorra memoria en teléfonos de 2–3 GB.
          cacheWidth: px.clamp(1, 1080),
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => ColoredBox(
            color: const Color(0xFF8E8E8E),
            child: Center(
              child: Text(
                id,
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Escena `comic`: viñeta a pantalla completa y, si las hay, tarjetas de precio en una zona fija
/// fuera de la imagen (script.md §8).
///
/// Como en un cómic: primero se ve la imagen sola y limpia. El primer toque la oscurece (degradado,
/// más fuerte abajo) y muestra el texto encima, abajo; los toques siguientes avanzan el texto.
/// Decisión de la persona (8 de diciembre de 2026). El estado se reinicia en cada escena (la
/// interfaz le da a este widget la clave de la escena).
class ComicView extends StatefulWidget {
  const ComicView({super.key, required this.c});

  final GameController c;

  @override
  State<ComicView> createState() => _ComicViewState();
}

class _ComicViewState extends State<ComicView> {
  bool _revealed = false;

  /// La cita de un guiño abierta (script.md §8.5): se cierra con un toque y no mueve la historia.
  Quote? _openQuote;
  QuoteSpot? _openSpot;
  final _thoughtShown = <String>{};

  @override
  Widget build(BuildContext context) {
    final e = widget.c.engine;
    final scene = e.scene;
    if (scene.titleCard) return TitleCard(e.caption ?? '', tapHint: e.waitsForTap);
    Widget image = SceneImage(scene.image ?? '', folder: e.chapter.folder);
    if (scene.effect == 'grayscale') {
      image = ColorFiltered(colorFilter: saturation(grayscaleSaturation(e.salto)), child: image);
    }
    // Línea `invoice` (script.md §2.5): la factura de Naranjita (cabecera, importe, nota y QR) en
    // la pantalla del teléfono del dibujo, en perspectiva si hay `screen_corners`.
    // Línea `voucher` (script.md §8.4): el vale de papel con su QR falso sobre la viñeta.
    final asset = SceneImageScope.assetOf(context, e.chapter.folder, scene.image ?? '');
    final voucher = e.comicVoucher;
    if (voucher != null) {
      image = InvoiceOnImage(
        image: image,
        asset: asset,
        code: voucher.token,
        screen: voucher.screen,
        corners: voucher.corners,
        builder: (s) => Center(
          child: VoucherPaper(
            key: const ValueKey('comic-voucher'),
            voucher: voucher,
            width: VoucherPaper.widthToFit(s),
          ),
        ),
        card: (box) => VoucherCard(voucher: voucher, box: box),
      );
    }
    final invoice = e.comicInvoice;
    final invoiceLine = e.currentLine?.invoice;
    if (invoice != null) {
      Widget face(Size s) => SizedBox.fromSize(
        size: s,
        child: InvoiceFace(code: invoice.code, sats: invoice.sats, note: invoice.note),
      );
      image = InvoiceOnImage(
        image: image,
        asset: asset,
        code: invoice.code,
        screen: invoiceLine?.screen,
        corners: invoiceLine?.corners,
        builder: face,
        card: (box) => InvoiceCard(box: box, child: face),
      );
    }
    final caption = e.caption;
    // Solo se retiene el texto si el toque es lo que lo hace avanzar: con decisiones o
    // tarjetas que tocar, se muestra ya.
    final hold = !_revealed && caption != null && e.waitsForTap;
    final shown = caption != null && !hold;
    // Piezas del kit sobre la imagen (`props`, script.md §8.6): se oscurecen con ella.
    // Y los guiños: tocarlos abre la cita sin parar la historia (script.md §8.5).
    if (scene.props.isNotEmpty || scene.quoteSpots.isNotEmpty) {
      image = PropsOnImage(
        image: image,
        asset: asset,
        props: scene.props,
        spots: scene.quoteSpots,
        onSpot: (q) {
          final quote = widget.c.quotes[q.quote];
          if (quote == null) return;
          e.quoteRead(quote.id);
          setState(() {
            _openQuote = quote;
            _openSpot = q;
          });
        },
      );
    }
    final quoteId = e.currentLine?.quote;
    final opened = _openQuote;
    if (opened != null) {
      // La tarjeta del guiño encima de todo; un toque la cierra (y no llega al motor).
      return GestureDetector(
        key: const ValueKey('quote-spot-open'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          // Al cerrarla, su pensamiento (`thought`), solo la primera vez en esta visita.
          final t = _openSpot?.thought;
          if (t != null && _thoughtShown.add(_openSpot!.quote)) e.flashText(t);
          setState(() => _openQuote = _openSpot = null);
        },
        child: ComicPanel(image: image, quote: opened),
      );
    }
    Widget stack = ComicPanel(
      quote: quoteId == null ? null : widget.c.quotes[quoteId],
      image: image,
      caption: shown ? caption : null,
      thought: e.currentLine?.thought ?? false,
      tapHint: e.waitsForTap,
    );
    if (hold) {
      // Este toque solo descubre el texto; no llega al motor.
      stack = GestureDetector(
        key: const ValueKey('comic-reveal'),
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _revealed = true),
        child: stack,
      );
    }
    final ov = scene.overlays;
    if (ov == null) return stack;
    final cards = PriceCards(c: widget.c, overlays: ov);
    return Column(
      children: [
        if (ov.zone == 'top') cards,
        Expanded(child: stack),
        if (ov.zone != 'top') cards,
      ],
    );
  }
}

/// Imagen de una viñeta con su texto: al mostrarse el texto, la imagen se oscurece y el texto va
/// abajo, sobre una banda oscura semitransparente para que se lea siempre, también sobre zonas
/// claras o cargadas de la imagen (portada del capítulo 1, IMG-011). Un pensamiento va en nube.
class ComicPanel extends StatelessWidget {
  const ComicPanel({
    super.key,
    required this.image,
    this.caption,
    this.thought = false,
    this.tapHint = false,
    this.quote,
  });

  final Widget image;
  final String? caption;

  /// La tarjeta de una cita (`quote`, script.md §8.5), sobre la viñeta oscurecida.
  final Quote? quote;
  final bool thought;
  final bool tapHint;

  @override
  Widget build(BuildContext context) {
    final shown = caption != null;
    final q = quote;
    return Stack(
      fit: StackFit.expand,
      children: [
        image,
        if (q != null) ...[
          const IgnorePointer(child: ColoredBox(color: Color(0xB3000000))),
          Padding(padding: const EdgeInsets.fromLTRB(12, 24, 12, 24), child: QuoteCard(q)),
        ],
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: shown ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, 0.45, 1],
                  colors: [Color(0x33000000), Color(0x66000000), Color(0xEB000000)],
                ),
              ),
            ),
          ),
        ),
        if (shown && thought)
          Positioned(left: 16, right: 16, bottom: 22, child: ThoughtCloud(caption!, tapHint: tapHint)),
        if (shown && !thought)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              key: const ValueKey('comic-band'),
              color: const Color(0xA6000000),
              padding: const EdgeInsets.fromLTRB(20, 14, 14, 22),
              child: ComicText(caption!, tapHint: tapHint),
            ),
          ),
      ],
    );
  }
}

/// Pantalla de título (`title_card`, script.md §8.3): fondo oscuro liso y el texto centrado y grande.
class TitleCard extends StatelessWidget {
  const TitleCard(this.text, {super.key, this.tapHint = false});

  final String text;
  final bool tapHint;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      key: const ValueKey('title-card'),
      color: const Color(0xFF0B0C0D),
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w300, height: 1.3),
              ),
            ),
          ),
          if (tapHint)
            const Positioned(
              left: 0,
              right: 0,
              bottom: 24,
              child: Icon(Icons.keyboard_arrow_down, color: Color(0x66FFFFFF), size: 24),
            ),
        ],
      ),
    );
  }
}

/// Nube de pensamiento del protagonista (`thought: true`, script.md §11): un globo muy redondeado
/// con dos burbujas pequeñas debajo. No es un mensaje: no va a ningún chat.
class ThoughtCloud extends StatelessWidget {
  const ThoughtCloud(this.text, {super.key, this.tapHint = false});

  final String text;
  final bool tapHint;

  static const _fill = Color(0xF2F4F5F6);

  @override
  Widget build(BuildContext context) {
    Widget dot(double d) => Container(
      width: d,
      height: d,
      decoration: const BoxDecoration(color: _fill, shape: BoxShape.circle),
    );
    return Column(
      key: const ValueKey('thought-cloud'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(22, 16, 16, 16),
          decoration: BoxDecoration(
            color: _fill,
            borderRadius: BorderRadius.circular(32),
            boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 2))],
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    color: Color(0xFF30363C),
                    fontSize: 17,
                    height: 1.35,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              if (tapHint) const Icon(Icons.keyboard_arrow_down, color: Color(0x8830363C), size: 20),
            ],
          ),
        ),
        Padding(padding: const EdgeInsets.only(left: 34, top: 4), child: dot(14)),
        Padding(padding: const EdgeInsets.only(left: 24, top: 3), child: dot(8)),
      ],
    );
  }
}

/// Texto de una viñeta, directamente sobre la imagen oscurecida.
class ComicText extends StatelessWidget {
  const ComicText(this.text, {super.key, this.tapHint = false});

  final String text;
  final bool tapHint;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 19, height: 1.35, fontWeight: FontWeight.w500),
          ),
        ),
        if (tapHint) const Icon(Icons.keyboard_arrow_down, color: Color(0x99FFFFFF), size: 22),
      ],
    );
  }
}

class CaptionBox extends StatelessWidget {
  const CaptionBox(this.text, {super.key, this.tapHint = false});

  final String text;
  final bool tapHint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      decoration: BoxDecoration(color: const Color(0xE0101214), borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.3)),
          ),
          if (tapHint) const Icon(Icons.keyboard_arrow_down, color: Color(0x99FFFFFF), size: 20),
        ],
      ),
    );
  }
}

class PriceCards extends StatelessWidget {
  const PriceCards({super.key, required this.c, required this.overlays});

  final GameController c;
  final Overlays overlays;

  @override
  Widget build(BuildContext context) {
    final e = c.engine;
    final active = e.awaits(AwaitKind.card);
    return ColoredBox(
      color: const Color(0xFF1C1F22),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: ListenableBuilder(
            listenable: c.hud,
            builder: (context, _) {
              final m = c.hud.shown;
              final prev = c.hud.previous;
              return Row(
                children: [
                  for (final card in overlays.cards)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Material(
                          color: const Color(0xFFF1F2F3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(color: active ? const Color(0xFF8A949D) : Colors.transparent, width: 2),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: active ? () => e.tapCard(card.product) : null,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          e.text(card.text),
                                          style: const TextStyle(fontSize: 12.5, color: Color(0xFF555B61)),
                                        ),
                                      ),
                                      // Señal de que la tarjeta se puede tocar (`await: card`).
                                      if (active) const Icon(Icons.touch_app, size: 18, color: Color(0xFF56616B)),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  ClipRect(
                                    child: _Price(
                                      now: m?.prices[card.product],
                                      before: prev?.prices[card.product],
                                      melt: c.hud.melting,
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
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Precio de una tarjeta (script.md §8.2). Si subió con el último cambio de momento, el viejo se
/// queda tachado y pequeño, y el nuevo sale destacado con una flecha hacia arriba, hasta el
/// siguiente cambio.
class _Price extends StatelessWidget {
  const _Price({required this.now, required this.before, required this.melt});

  final int? now;
  final int? before;
  final bool melt;

  static const _color = Color(0xFF30363C);

  @override
  Widget build(BuildContext context) {
    final up = now != null && before != null && now! > before!;
    final current = MeltText(
      now == null ? '—' : '$now CUP',
      melt: melt,
      style: TextStyle(fontSize: up ? 21 : 20, fontWeight: up ? FontWeight.w800 : FontWeight.w700, color: _color),
    );
    if (!up) return current;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            '$before',
            key: const ValueKey('price-old'),
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF8A949D),
              decoration: TextDecoration.lineThrough,
              decorationThickness: 2,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.arrow_upward, key: ValueKey('price-up'), size: 18, color: _color),
          current,
        ],
      ),
    );
  }
}

/// Lo que queda en pantalla al terminar el capítulo (`next: end`). El motor no pone pantalla de
/// cierre propia (script.md §1): se queda la última pantalla del guion, con su último texto.
class EndView extends StatelessWidget {
  const EndView({super.key, required this.scene, required this.text, required this.folder, this.tapHint = false});

  final Scene scene;
  final String text;
  final String folder;

  /// Hay otro capítulo detrás: un toque lo empieza (script.md §13).
  final bool tapHint;

  @override
  Widget build(BuildContext context) {
    if (scene.kind == 'comic' && scene.titleCard) return TitleCard(text, tapHint: tapHint);
    if (scene.kind == 'comic' && scene.image != null) {
      return ComicPanel(
        image: SceneImage(scene.image!, folder: folder),
        caption: text.isEmpty ? null : text,
        tapHint: tapHint,
      );
    }
    return TitleCard(text, tapHint: tapHint);
  }
}

/// Lo que el motor dibuja sobre la pantalla (o el papel) de una viñeta: con [corners]
/// (`screen_corners`, 8 fracciones de la imagen), deformado en perspectiva hasta esas 4 esquinas y
/// recortado con esquinas redondeadas; con [screen] (`[x, y, ancho, alto]`), en ese rectángulo; sin
/// ninguno, [card] (por defecto, una tarjeta centrada). La imagen va con `BoxFit.cover`, así que el
/// motor lee su tamaño para colocarlo donde está la pantalla del dibujo.
class InvoiceOnImage extends StatefulWidget {
  const InvoiceOnImage({
    super.key,
    required this.image,
    required this.asset,
    required this.code,
    this.screen,
    this.corners,
    this.builder,
    this.card,
  });

  /// Lo que se dibuja en la pantalla, al tamaño que recibe (por defecto, el QR de [code], cuadrado y
  /// centrado).
  final Widget Function(Size size)? builder;

  /// Sin [screen] ni [corners]: lo que va sobre la viñeta, que recibe su tamaño.
  final Widget Function(Size box)? card;

  final Widget image;
  final String asset;
  final String code;
  final List<double>? screen;
  final List<double>? corners;

  @override
  State<InvoiceOnImage> createState() => _InvoiceOnImageState();
}

class _InvoiceOnImageState extends State<InvoiceOnImage> {
  Size? _size;
  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener((info, _) {
    if (mounted) setState(() => _size = Size(info.image.width.toDouble(), info.image.height.toDouble()));
  }, onError: (_, _) {});

  bool get _placed => widget.screen?.length == 4 || cornersFrom(widget.corners) != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_stream == null && _placed) {
      _stream = AssetImage(widget.asset).resolve(createLocalImageConfiguration(context))..addListener(_listener);
    }
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  Widget _content(Size s) {
    final b = widget.builder;
    if (b != null) return b(s);
    final side = s.shortestSide;
    return Center(
      child: ColoredBox(
        key: const ValueKey('comic-invoice-qr'),
        color: Colors.white,
        child: QrView(widget.code.toUpperCase(), size: side),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final img = _size;
        final fit = img != null && img.width > 0 && img.height > 0 ? coverFit(box.biggest, img) : null;
        final corners = cornersFrom(widget.corners);
        final sc = widget.screen;
        final Widget over;
        if (fit != null && corners != null) {
          over = QuadScreen(
            key: const ValueKey('comic-screen-quad'),
            corners: [for (final c in corners) fit(c)],
            builder: _content,
          );
        } else if (fit != null && sc != null && sc.length == 4) {
          final rect = Rect.fromPoints(fit(Offset(sc[0], sc[1])), fit(Offset(sc[0] + sc[2], sc[1] + sc[3])));
          over = Positioned.fromRect(rect: rect, child: _content(rect.size));
        } else if (widget.card != null) {
          over = Positioned.fill(child: widget.card!(box.biggest));
        } else {
          final side = box.maxWidth * 0.5;
          final rect = Rect.fromCenter(center: box.biggest.center(Offset.zero), width: side, height: side);
          over = Positioned.fromRect(rect: rect, child: _content(rect.size));
        }
        return Stack(fit: StackFit.expand, children: [widget.image, over]);
      },
    );
  }
}

/// Con `BoxFit.cover`, dónde cae en una caja de tamaño [box] un punto de la imagen de tamaño [img]
/// dado en fracciones (la imagen se escala hasta cubrir y se centra).
Offset Function(Offset fraction) coverFit(Size box, Size img) {
  final k = math.max(box.width / img.width, box.height / img.height);
  final dx = (box.width - img.width * k) / 2, dy = (box.height - img.height * k) / 2;
  return (f) => Offset(dx + f.dx * img.width * k, dy + f.dy * img.height * k);
}

/// La factura en una viñeta sin `screen`: el teléfono de quien cobra, en vertical y centrado, con su
/// pantalla de Naranjita.
class InvoiceCard extends StatelessWidget {
  const InvoiceCard({super.key, required this.box, required this.child});

  final Size box;
  final Widget Function(Size size) child;

  @override
  Widget build(BuildContext context) {
    // Proporción de una pantalla de teléfono (9 × 16), sin pasar del 60 % del ancho ni del 62 % del alto.
    final w = math.min(box.width * 0.6, box.height * 0.62 * 9 / 16);
    final s = Size(w, w * 16 / 9);
    return Align(
      alignment: const Alignment(0, -0.35),
      child: Container(
        key: const ValueKey('comic-invoice-card'),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFF1B1E21),
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: ClipRRect(borderRadius: BorderRadius.circular(12), child: child(s)),
      ),
    );
  }
}

/// Piezas del kit pintadas sobre una viñeta (`props`, script.md §8.6), en fracciones de la imagen.
/// No se tocan. Si falta el archivo de una pieza, no se pinta nada de ella.
class PropsOnImage extends StatefulWidget {
  const PropsOnImage({
    super.key,
    required this.image,
    required this.asset,
    required this.props,
    this.spots = const [],
    this.onSpot,
  });

  final Widget image;
  final String asset;
  final List<ComicProp> props;

  /// Guiños (script.md §8.5): sitios que se pueden tocar para abrir una cita. No paran la historia.
  final List<QuoteSpot> spots;
  final void Function(QuoteSpot spot)? onSpot;

  /// Si la imagen aún no se ha medido (o falta), su proporción habitual: 941 × 1672.
  static const fallbackSize = Size(941, 1672);

  @override
  State<PropsOnImage> createState() => _PropsOnImageState();
}

class _PropsOnImageState extends State<PropsOnImage> {
  Size? _size;
  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener((info, _) {
    if (mounted) setState(() => _size = Size(info.image.width.toDouble(), info.image.height.toDouble()));
  }, onError: (_, _) {});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stream ??= AssetImage(widget.asset).resolve(createLocalImageConfiguration(context))..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final fit = coverFit(box.biggest, _size ?? PropsOnImage.fallbackSize);
        final dpr = MediaQuery.devicePixelRatioOf(context);
        return Stack(
          fit: StackFit.expand,
          children: [
            widget.image,
            for (final (i, p) in widget.props.indexed)
              Positioned.fromRect(
                rect: () {
                  final base = Rect.fromPoints(
                    fit(Offset(p.rect[0], p.rect[1])),
                    fit(Offset(p.rect[0] + p.rect[2], p.rect[1] + p.rect[3])),
                  );
                  if (p.calendar == null) return base;
                  // Agranda la hoja de calendario un 35 % para que se lean bien mes y días.
                  final w = base.width * 1.35;
                  final h = base.height * 1.35;
                  return Rect.fromCenter(center: base.center, width: w, height: h);
                }(),
                child: IgnorePointer(
                  child: LayoutBuilder(
                    builder: (context, c) => Image.asset(
                      'assets/images/kit/${p.kit}.webp',
                      key: ValueKey('comic-prop-$i'),
                      fit: BoxFit.contain,
                      cacheWidth: (c.maxWidth * dpr).round().clamp(1, 1080),
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      // La hoja de calendario: el mes y los días, solo con la pieza ya pintada.
                      frameBuilder: (context, child, frame, sync) => p.calendar == null || (frame == null && !sync)
                          ? child
                          : Stack(
                              fit: StackFit.expand,
                              children: [
                                child,
                                CustomPaint(key: ValueKey('comic-calendar-$i'), painter: CalendarPainter(p.calendar!)),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            for (final (i, q) in widget.spots.indexed)
              Positioned.fromRect(
                rect: Rect.fromPoints(
                  fit(Offset(q.rect[0], q.rect[1])),
                  fit(Offset(q.rect[0] + q.rect[2], q.rect[1] + q.rect[3])),
                ),
                child: QuoteSpotView(
                  key: ValueKey('quote-spot-$i'),
                  spot: q,
                  onTap: widget.onSpot == null ? null : () => widget.onSpot!(q),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Un guiño en la imagen (`hotspots`): la pieza del cuadrito, si la hay. Se toca si uno se fija; el
/// lector de pantalla lo anuncia con su `label` o "Un cuadrito en la pared".
class QuoteSpotView extends StatelessWidget {
  const QuoteSpotView({super.key, required this.spot, this.onTap});

  final QuoteSpot spot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final kit = spot.kit;
    // Sin resaltar (ni brillo ni pulso): un objeto más del dibujo. La zona que se toca es algo
    // mayor (al menos 48 dp) para acertar con el dedo; el dibujo no crece.
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        if (kit != null)
          IgnorePointer(
            child: Image.asset(
              'assets/images/kit/$kit.webp',
              fit: BoxFit.contain,
              // Mientras no llega la pieza, no se pinta nada (el lint avisa).
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        LayoutBuilder(
          builder: (context, c) {
            final dx = math.max(0.0, (48 - c.maxWidth) / 2), dy = math.max(0.0, (48 - c.maxHeight) / 2);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: -dx,
                  top: -dy,
                  width: c.maxWidth + 2 * dx,
                  height: c.maxHeight + 2 * dy,
                  child: Semantics(
                    container: true,
                    button: true,
                    label: spot.label ?? UiStrings.quoteSpot,
                    excludeSemantics: true,
                    child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// El mes arriba y los números del 1 a `days` en 7 columnas, con el 1 en `first_column`. Letra de
/// imprenta pequeña, gris oscura, sin año.
class CalendarPainter extends CustomPainter {
  const CalendarPainter(this.cal);

  final PropCalendar cal;

  static const ink = Color(0xFF3A3A3A);

  /// Filas que ocupan los días.
  static int rowsFor(PropCalendar c) => ((c.firstColumn - 1 + c.days) / 7).ceil();

  @override
  void paint(Canvas canvas, Size size) {
    // Margen interior para que mes y todas las filas (hasta 6 semanas) entren dentro de la hoja.
    final padX = size.width * 0.13;
    final topPad = size.height * 0.15;
    final bottomPad = size.height * 0.16;
    final innerH = math.max(1.0, size.height - topPad - bottomPad);
    final head = innerH * 0.24;
    final rows = rowsFor(cal);
    final cw = (size.width - 2 * padX) / 7;
    final rh = (innerH - head) / rows;
    void write(String s, Offset center, double fontSize, {FontWeight w = FontWeight.w500}) {
      final tp = TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(color: ink, fontSize: fontSize, fontWeight: w),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
    }

    write(cal.month, Offset(size.width / 2, topPad + head * 0.5), head * 0.56, w: FontWeight.w700);
    final fs = math.min(cw * 0.56, rh * 0.62);
    for (var d = 1; d <= cal.days; d++) {
      final i = cal.firstColumn - 1 + d - 1;
      final col = i % 7, row = i ~/ 7;
      write('$d', Offset(padX + cw * (col + 0.5), topPad + head + rh * (row + 0.5)), fs);
    }
  }

  @override
  bool shouldRepaint(CalendarPainter old) =>
      old.cal.month != cal.month || old.cal.firstColumn != cal.firstColumn || old.cal.days != cal.days;
}

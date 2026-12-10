// Piezas del trueque en el teléfono (script.md §12.3.1) y de los mensajes con foto (§7.1):
// avatar-seña de los vecinos, foto compuesta por el motor, la barra del privado (Tu jaba,
// Preguntar, Ofrecer…), la hoja de adjuntos, el callejón sin salida y la mini viñeta de entrega.
//
// Las piezas del kit que falten (por ejemplo, las manos de entrega de un vecino) salen como
// marcadores grises del mismo tamaño o con la postura más parecida que exista.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../engine/story_engine.dart';
import '../../minigames/barter/barter_game.dart';
import '../../minigames/table/table_stage.dart' show neighborHands, playerHands;
import '../comic_view.dart' show SceneImage;
import '../guide_ring.dart';
import '../theme.dart';

/// Una pieza del kit (`assets/images/kit/<id>.webp`), con marcador gris si aún no existe.
class KitImage extends StatelessWidget {
  const KitImage(
    this.id, {
    super.key,
    required this.size,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
  });

  final String id;
  final double size;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/kit/$id.webp',
      key: ValueKey('kit-$id'),
      width: size,
      height: size,
      fit: fit,
      alignment: alignment,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round().clamp(1, 720),
      errorBuilder: (_, _, _) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: const Color(0x66A0A8B0), borderRadius: BorderRadius.circular(6)),
      ),
    );
  }
}

/// Avatar de un vecino: su seña (`kit/sign-<seña>.webp`), redonda, o el avatar genérico.
class SignAvatar extends StatelessWidget {
  const SignAvatar({super.key, required this.sign, required this.size, required this.fallback});

  final String? sign;
  final double size;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final s = sign;
    if (s == null) return fallback;
    // La seña viene con alfa: el motor pone el círculo de un color apagado, siempre el mismo.
    const colors = [Color(0xFF9DB0A3), Color(0xFFB3A6C2), Color(0xFFC2AE9A), Color(0xFF9FB2C4), Color(0xFFC4A3A3)];
    final bg = colors[s.codeUnits.fold(0, (a, b) => a + b) % colors.length];
    return Container(
      key: ValueKey('sign-$s'),
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      padding: EdgeInsets.all(size * 0.1),
      child: Image.asset(
        'assets/images/kit/sign-$s.webp',
        fit: BoxFit.contain,
        cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round().clamp(1, 192),
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}

/// Foto de un objeto como la haría un móvil: el objeto sobre una superficie de casa (hule, mesa o
/// losa, siempre la misma para el mismo vecino) y un leve viñeteado. Sin caras, sin texto.
class KitPhoto extends StatelessWidget {
  const KitPhoto({super.key, required this.item, this.surface, this.owner = '', this.width = 220});

  final String item;
  final String? surface;

  /// Quién la publica: elige la superficie si el guion no la fuerza.
  final String owner;
  final double width;

  static const surfaces = ['hule', 'mesa', 'losa'];

  String get _surface => surface ?? surfaces[owner.codeUnits.fold(0, (a, b) => a + b) % surfaces.length];

  @override
  Widget build(BuildContext context) {
    final h = width * 0.72;
    return ClipRRect(
      key: ValueKey('photo-$item'),
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: width,
        height: h,
        child: CustomPaint(
          painter: _SurfacePainter(_surface),
          foregroundPainter: const _VignettePainter(),
          child: Center(child: KitImage(item, size: h * 0.78)),
        ),
      ),
    );
  }
}

class _SurfacePainter extends CustomPainter {
  const _SurfacePainter(this.kind);

  final String kind;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    switch (kind) {
      case 'hule':
        canvas.drawRect(rect, Paint()..color = const Color(0xFFD9D2C6));
        final p = Paint()..color = const Color(0x339C4A44);
        const step = 18.0;
        for (var x = 0.0; x < size.width; x += step * 2) {
          canvas.drawRect(Rect.fromLTWH(x, 0, step, size.height), p);
        }
        for (var y = 0.0; y < size.height; y += step * 2) {
          canvas.drawRect(Rect.fromLTWH(0, y, size.width, step), p);
        }
      case 'losa':
        canvas.drawRect(rect, Paint()..color = const Color(0xFFB9BCBE));
        final p = Paint()
          ..color = const Color(0xFF8F9396)
          ..strokeWidth = 1.5;
        for (var x = 0.0; x < size.width; x += 46) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
        }
        for (var y = 0.0; y < size.height; y += 46) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
        }
      default: // mesa
        canvas.drawRect(rect, Paint()..color = const Color(0xFF8A847B));
        final p = Paint()
          ..color = const Color(0x33000000)
          ..strokeWidth = 1;
        for (var y = 6.0; y < size.height; y += 23) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y + 3), p);
        }
    }
  }

  @override
  bool shouldRepaint(_SurfacePainter old) => old.kind != kind;
}

class _VignettePainter extends CustomPainter {
  const _VignettePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          radius: 0.85,
          colors: [Color(0x00000000), Color(0x55000000)],
          stops: [0.6, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_VignettePainter old) => false;
}

/// Barra del privado de un vecino del trueque: la tira "Tu jaba" con el contador y los botones
/// Preguntar y Ofrecer…; con un trato pendiente, el pensamiento y las respuestas rápidas; tras el
/// callejón sin salida, su aviso y el botón de empezar otra vez.
class BarterBar extends StatelessWidget {
  const BarterBar({super.key, required this.engine, required this.neighbor});

  final StoryEngine engine;
  final BarterNeighbor neighbor;

  @override
  Widget build(BuildContext context) {
    final e = engine;
    final b = e.barter!;
    final s = b.spec;
    String label(String k) => s.labels[k] == null ? '' : e.text(s.labels[k]!);
    final done = b.traded(neighbor.id);
    final confirming = b.confirming?.neighbor == neighbor.id ? b.confirming : null;
    final busy = b.handover != null || b.confirming != null || b.deadEnd;

    return Container(
      key: const ValueKey('barter-bar'),
      color: DColors.tvtBg,
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (b.deadEnd)
            Container(
              key: const ValueKey('barter-dead-end'),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F1F1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: DColors.tvtMuted),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(e.text(s.deadEndText), style: const TextStyle(color: DColors.tvtText, fontSize: 14.5)),
                  const SizedBox(height: 8),
                  FilledButton(
                    key: const ValueKey('barter-restart'),
                    style: FilledButton.styleFrom(backgroundColor: DColors.tvtRed),
                    onPressed: e.barterRestart,
                    child: Text(e.text(s.deadEndButton)),
                  ),
                ],
              ),
            ),
          if (confirming != null) ...[
            Container(
              key: const ValueKey('barter-offer-thought'),
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFCFCFCF)),
              ),
              child: Text(
                e.text(neighbor.offer!.thought),
                style: const TextStyle(color: DColors.tvtText, fontStyle: FontStyle.italic, fontSize: 14.5),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const ValueKey('barter-offer-accept'),
                    onPressed: () => e.barterConfirm(true),
                    child: Text(e.text(neighbor.offer!.accept), textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    key: const ValueKey('barter-offer-decline'),
                    onPressed: () => e.barterConfirm(false),
                    child: Text(e.text(neighbor.offer!.decline), textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
          // Tu jaba: iconos con cantidad y el contador.
          Row(
            children: [
              Text('${label('bag')}:', style: const TextStyle(color: DColors.tvtMuted, fontSize: 13)),
              const SizedBox(width: 6),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    key: const ValueKey('barter-bag'),
                    children: [
                      for (final entry in b.game.bag.entries)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Row(
                            children: [
                              KitImage(entry.key, size: 26),
                              if ((s.items[entry.key]?.divisible ?? false) || entry.value > 1)
                                Text(
                                  ' ${entry.value}',
                                  key: ValueKey('barter-bag-${entry.key}-${entry.value}'),
                                  style: const TextStyle(color: DColors.tvtText, fontWeight: FontWeight.w600),
                                )
                              else
                                SizedBox(key: ValueKey('barter-bag-${entry.key}-${entry.value}')),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Text(
                '${label('counter')}: ${b.game.trades}',
                key: ValueKey('barter-counter-${b.game.trades}'),
                style: const TextStyle(color: DColors.tvtMuted, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('barter-ask'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                  onPressed: done || busy ? null : () => e.barterAsk(neighbor.id),
                  child: Text(label('ask')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  key: const ValueKey('barter-offer'),
                  style: FilledButton.styleFrom(
                    backgroundColor: DColors.tvtRed,
                    minimumSize: const Size.fromHeight(44),
                  ),
                  onPressed: done || busy || b.game.bag.isEmpty ? null : () => showOfferSheet(context, e, neighbor),
                  icon: const Icon(Icons.attach_file, size: 18),
                  label: Text(label('offer')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Hoja de adjuntos "¿Qué le ofreces?": los objetos de la jaba, el selector −/+ si es divisible y
/// **Enviar**.
Future<void> showOfferSheet(BuildContext context, StoryEngine e, BarterNeighbor n) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    builder: (_) => _OfferSheet(engine: e, neighbor: n),
  );
}

class _OfferSheet extends StatefulWidget {
  const _OfferSheet({required this.engine, required this.neighbor});

  final StoryEngine engine;
  final BarterNeighbor neighbor;

  @override
  State<_OfferSheet> createState() => _OfferSheetState();
}

class _OfferSheetState extends State<_OfferSheet> {
  String? _item;
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final e = widget.engine;
    final b = e.barter;
    if (b == null) return const SizedBox.shrink();
    final s = b.spec;
    String label(String k) => s.labels[k] == null ? '' : e.text(s.labels[k]!);
    final item = _item;
    final it = item == null ? null : s.items[item];
    final have = item == null ? 0 : (b.game.bag[item] ?? 0);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label('offer_title'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final entry in b.game.bag.entries)
                  InkWell(
                    key: ValueKey('barter-give-${entry.key}'),
                    onTap: () => setState(() {
                      _item = entry.key;
                      _qty = 1;
                    }),
                    child: Container(
                      width: 96,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: entry.key == item ? DColors.tvtRed : const Color(0xFFDDDDDD),
                          width: entry.key == item ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          KitImage(entry.key, size: 56),
                          Text(
                            s.items[entry.key] == null ? '' : e.text(s.items[entry.key]!.label),
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            if (it != null && it.divisible) ...[
              const SizedBox(height: 10),
              Row(
                key: const ValueKey('barter-qty'),
                children: [
                  Expanded(child: Text(label('how_many'))),
                  IconButton(
                    key: const ValueKey('barter-minus'),
                    onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$_qty', key: ValueKey('barter-qty-$_qty'), style: const TextStyle(fontSize: 18)),
                  IconButton(
                    key: const ValueKey('barter-plus'),
                    onPressed: _qty < have ? () => setState(() => _qty++) : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    key: const ValueKey('barter-close'),
                    onPressed: () => Navigator.pop(context),
                    child: Text(label('close')),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    key: const ValueKey('barter-send'),
                    style: FilledButton.styleFrom(backgroundColor: DColors.tvtRed),
                    onPressed: item == null
                        ? null
                        : () {
                            Navigator.pop(context);
                            e.barterOffer(widget.neighbor.id, item, _qty);
                          },
                    child: Text(label('send')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Mini viñeta de entrega (`handover`): el umbral del portal visto desde arriba; las manos del
/// jugador (según su género) dan su objeto y las del vecino, con su seña, le dan el suyo. Sin
/// texto. Se cierra con un toque. Con animaciones reducidas, los objetos aparecen ya cambiados.
class HandoverView extends StatefulWidget {
  const HandoverView({super.key, required this.engine});

  final StoryEngine engine;

  @override
  State<HandoverView> createState() => _HandoverViewState();
}

class _HandoverViewState extends State<HandoverView> with SingleTickerProviderStateMixin {
  late final _t = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _t.value = 1;
    } else if (!_t.isAnimating && _t.value == 0) {
      _t.forward();
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.engine;
    final b = e.barter;
    final h = b?.handover;
    if (b == null || h == null) return const SizedBox.shrink();
    final n = b.neighbor(h.neighbor);
    final sign = e.signOf(e.barterName(n)) ?? n.id;
    final image = b.spec.handoverImage;
    return GestureDetector(
      key: const ValueKey('barter-handover'),
      behavior: HitTestBehavior.opaque,
      onTap: e.barterHandoverDone,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, hgt = box.maxHeight;
          final l = HandoverLayout(Size(w, hgt));
          final turns = handoverNeighborTurns(sign);
          return Stack(
            fit: StackFit.expand,
            children: [
              if (image != null)
                SceneImage(image, folder: e.chapter.folder)
              else
                const ColoredBox(color: Color(0xFF6E6A64)),
              // Manos del vecino arriba (con su seña), abiertas y vacías para recibir; las del jugador
              // abajo, ofreciendo. Las piezas tienen la manga en un borde: se giran para que la manga
              // salga por el borde de la pantalla y el corte no se vea. Van debajo de los objetos.
              Positioned.fromRect(
                rect: l.neighbor,
                child: RotatedBox(
                  quarterTurns: turns,
                  child: KitImage(
                    handoverNeighborHands(sign),
                    size: l.neighbor.longestSide,
                    alignment: turns == 0 ? Alignment.topCenter : Alignment.centerLeft,
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: l.player,
                child: RotatedBox(
                  quarterTurns: 1,
                  // Antes de girar, la manga está arriba a la derecha: queda abajo, fuera del borde.
                  child: KitImage(playerHands(e.gender.name, 'ofrece'), size: l.player.height),
                ),
              ),
              // Los objetos, grandes, por dos carriles que no se cruzan: el tuyo sube por la derecha
              // hasta su lado; el suyo baja por la izquierda hasta tus dedos.
              AnimatedBuilder(
                animation: _t,
                builder: (_, _) {
                  final v = Curves.easeInOut.transform(_t.value);
                  final half = l.item / 2;
                  final give = Offset.lerp(l.giveFrom, l.giveTo, v)!;
                  final get = Offset.lerp(l.getFrom, l.getTo, v)!;
                  return Stack(
                    children: [
                      Positioned(
                        left: give.dx - half,
                        top: give.dy - half,
                        child: KitImage(h.give, key: const ValueKey('handover-give'), size: l.item),
                      ),
                      Positioned(
                        left: get.dx - half,
                        top: get.dy - half,
                        child: KitImage(h.get, key: const ValueKey('handover-get'), size: l.item),
                      ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Dónde va cada cosa en la mini viñeta de entrega, para un área de [size]. Los objetos son lo
/// importante: un tercio del ancho (sin pasar de un cuarto del alto en pantallas bajas). Las manos,
/// más pequeñas que los objetos en proporción: la del vecino entra desde arriba a la izquierda y la
/// del jugador desde abajo, con la manga fuera del borde.
class HandoverLayout {
  HandoverLayout(Size size) : w = size.width, h = size.height;

  final double w, h;

  /// Lado de la caja de cada objeto.
  double get item => math.min(w * 0.34, h * 0.24);

  /// Las manos del vecino: arriba, pegadas al borde.
  Rect get neighbor => Rect.fromLTWH(w * 0.12, 0, w * 0.42, h * 0.22);

  /// La pieza del jugador mide 280 × 201 antes de girarla un cuarto de vuelta.
  Rect get player {
    final pw = math.min(w * 0.38, h * 0.21);
    final ph = pw * 280 / 201;
    return Rect.fromLTWH(w * 0.18, h - ph * 0.88, pw, ph);
  }

  /// Carril izquierdo (lo que te dan) y derecho (lo que das).
  double get _getX => neighbor.center.dx;
  double get _giveX => math.min(w - item * 0.5, w * 0.68);

  Offset get giveFrom => Offset(_giveX, player.top + item * 0.25);
  Offset get giveTo => Offset(_giveX, neighbor.bottom + item * 0.1);
  Offset get getFrom => Offset(_getX, neighbor.bottom - item * 0.1);
  Offset get getTo => Offset(player.center.dx, player.top - item * 0.3);
}

/// Manos del vecino en la entrega: la mano abierta y vacía (`recibe`). Las `entrega` de otros
/// capítulos llevan algo en la mano; la de Yunior va vacía y se usa tal cual.
String handoverNeighborHands(String sign) => sign == 'yunior'
    ? neighborHands(sign, 'entrega', fallback: const ['recibe', 'apoyadas'])
    : neighborHands(sign, 'recibe', fallback: const ['sujeta', 'apoyadas']);

/// Cuartos de vuelta (en el sentido del reloj) para que la manga salga por arriba: la `recibe` de
/// Mayra tiene la manga a la izquierda.
int handoverNeighborTurns(String sign) => sign == 'mayra' ? 1 : 0;

/// Aro que late sobre una publicación del grupo que se puede tocar (mientras no se ha abierto
/// ningún privado).
Widget tappablePost({required bool active, required Widget child}) =>
    GuideRing(active: active, shape: BoxShape.rectangle, radius: 14, padding: const EdgeInsets.all(3), child: child);

// Un vale de papel (script.md §2.8): el papel del kit (`vale`), apaisado, con su QR, su importe y
// el nombre de su mint. El QR es el token FALSO `cashuB…` que genera el motor (maranon_state.dart):
// nunca uno real. Las fichas y los vales nunca son naranjas.
//
// El mismo componente sirve en la viñeta, en los minijuegos y en la foto del chat. El papel se
// dibuja con la proporción real de su PNG (sin estirar) y lo impreso va en zonas definidas como
// fracciones del papel ([VoucherLayout]), que se deforman hasta las esquinas del papel del dibujo.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../minigames/table/table_stage.dart';
import '../../phone/screen_quad.dart';
import '../../phone/ui_strings.dart';
import '../naranjita/address_view.dart' show QrView;
import 'maranon_state.dart';

export 'maranon_state.dart' show VoucherDrawing;

/// Dónde va cada cosa en un papel del kit.
class VoucherLayout {
  const VoucherLayout({
    required this.aspect,
    this.paper = const [0, 0, 1, 0, 1, 1, 0, 1],
    this.qr,
    this.amount,
    this.mint,
  });

  /// Ancho / alto del PNG (el test `voucher_view_test` comprueba que coincide con el archivo).
  final double aspect;

  /// Las 4 esquinas del papel dentro de la imagen (8 fracciones: arriba a la izquierda y en el
  /// sentido de las agujas del reloj). Si el papel está dibujado algo girado, lo impreso se
  /// deforma hasta ellas.
  final List<double> paper;

  /// Zonas del papel (fracciones de su ancho y su alto, ya "enderezado"). `null`: no se imprime.
  final Rect? qr, amount, mint;

  bool get printed => qr != null || amount != null || mint != null;

  /// Las esquinas del papel en una imagen de tamaño [size].
  List<Offset> paperCorners(Size size) => [
    for (final c in cornersFrom(paper)!) Offset(c.dx * size.width, c.dy * size.height),
  ];

  /// Las zonas impresas, por nombre.
  Map<String, Rect> get zones => {'qr': ?qr, 'amount': ?amount, 'mint': ?mint};
}

/// Las piezas del vale. Si cambia la imagen de un papel, solo se tocan estas constantes.
abstract final class VoucherLayouts {
  /// El papel provisional de IMG-007 (320 × 217), dibujado algo girado. Ya no se usa: queda como
  /// ejemplo de papel girado. Sin mascota: la del vale va impresa en el papel.
  static const placeholder = VoucherLayout(
    aspect: 320 / 217,
    paper: [0.03, 0.26, 0.89, 0.04, 0.975, 0.735, 0.09, 0.95],
    mint: Rect.fromLTWH(0.05, 0.08, 0.52, 0.15),
    amount: Rect.fromLTWH(0.30, 0.64, 0.27, 0.24),
    qr: Rect.fromLTWH(0.60, 0.08, 0.36, 0.84),
  );

  /// IMG-009 (`kit/vale`, 320 × 150): papel plano y recto que ocupa toda la imagen, con la
  /// mascota impresa. Zonas = huecos blancos de la imagen menos un pequeño margen:
  /// - mint: franja de arriba (hueco 45–272 × 12–22 px), 8 px a los lados y 1,5 px arriba y abajo;
  /// - importe: recuadro de abajo (hueco 106–215 × 121–137 px), 6 px a los lados y 2 px;
  /// - QR: cuadrado de la derecha (hueco 209–281 × 40–112 px), 3 px por lado: 66 × 66 px,
  ///   cuadrado en píxeles (0,20625 × 320 = 0,44 × 150). El QR trae su zona blanca.
  static const img009 = VoucherLayout(
    aspect: 320 / 150,
    mint: Rect.fromLTWH(0.166, 0.090, 0.661, 0.047),
    amount: Rect.fromLTWH(0.350, 0.822, 0.304, 0.078),
    qr: Rect.fromLTWH(0.6625, 0.285, 0.20625, 0.44),
  );

  /// El vale abierto.
  static const vale = img009;

  /// Doblado: no se ve lo impreso.
  static const folded = VoucherLayout(aspect: 320 / 265);

  /// Arrugado (canjeado): sin QR ni nada impreso.
  static const crumpled = VoucherLayout(aspect: 320 / 304);

  static const byKit = {'vale': vale, 'vale-doblado': folded, 'vale-arrugado': crumpled};

  static VoucherLayout of(String kit) => byKit[kit] ?? vale;
}

class VoucherPaper extends StatelessWidget {
  const VoucherPaper({super.key, required this.voucher, this.width = 140, this.kit = 'vale', this.shadow = false});

  final VoucherDrawing voucher;

  /// Ancho del papel; el alto sale de la proporción de su PNG.
  final double width;

  /// `vale`, `vale-doblado` o `vale-arrugado`.
  final String kit;

  /// Sombra del papel (para la tarjeta en primer plano de la viñeta y la foto del chat).
  final bool shadow;

  /// El ancho más grande con el que el papel [kit] cabe en [box].
  static double widthToFit(Size box, {String kit = 'vale'}) =>
      math.max(0, math.min(box.width, box.height * VoucherLayouts.of(kit).aspect));

  @override
  Widget build(BuildContext context) {
    final l = VoucherLayouts.of(kit);
    final size = Size(width, width / l.aspect);
    final cache = (width * MediaQuery.devicePixelRatioOf(context)).round().clamp(1, 1080);
    Widget paper({Color? tint}) => Image.asset(
      kitAsset(kit),
      width: size.width,
      height: size.height,
      fit: BoxFit.fill, // Mismo tamaño que el PNG en proporción: no estira.
      cacheWidth: cache,
      color: tint,
      colorBlendMode: tint == null ? null : BlendMode.srcIn,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => tint != null
          ? const SizedBox.shrink()
          : DecoratedBox(
              decoration: BoxDecoration(color: TableInk.paper, borderRadius: BorderRadius.circular(4)),
            ),
    );
    return Semantics(
      label: UiStrings.voucherLabel(voucher.mint, voucher.amount),
      child: SizedBox.fromSize(
        size: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Sombra barata: la silueta del papel, oscura y desplazada (sin desenfoque).
            if (shadow)
              Positioned(
                left: size.width * 0.012,
                top: size.width * 0.02,
                width: size.width,
                height: size.height,
                child: paper(tint: const Color(0x4D000000)),
              ),
            Positioned.fill(child: paper()),
            if (l.printed)
              QuadScreen(
                corners: l.paperCorners(size),
                radius: 0,
                builder: (s) => _Print(voucher: voucher, layout: l, size: s),
              ),
          ],
        ),
      ),
    );
  }
}

/// Lo impreso en el papel "enderezado" de tamaño [size].
class _Print extends StatelessWidget {
  const _Print({required this.voucher, required this.layout, required this.size});

  final VoucherDrawing voucher;
  final VoucherLayout layout;
  final Size size;

  // Sin subrayado aunque no haya un `Material` encima (la viñeta, la mesa de los minijuegos).
  static const _ink = TextStyle(
    color: TableInk.ink,
    fontWeight: FontWeight.w800,
    fontSize: 40,
    height: 1,
    decoration: TextDecoration.none,
  );

  Rect _abs(Rect r) =>
      Rect.fromLTWH(r.left * size.width, r.top * size.height, r.width * size.width, r.height * size.height);

  @override
  Widget build(BuildContext context) {
    Widget text(String s, Key key) => FittedBox(
      child: Text(s, key: key, maxLines: 1, style: _ink),
    );
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        children: [
          if (layout.mint case final r?)
            Positioned.fromRect(rect: _abs(r), child: text(voucher.mint, ValueKey('voucher-mint-${voucher.id}'))),
          if (layout.amount case final r?)
            Positioned.fromRect(
              rect: _abs(r),
              child: text(UiStrings.voucherAmount(voucher.amount), ValueKey('voucher-amount-${voucher.id}')),
            ),
          if (layout.qr case final r?)
            Positioned.fromRect(
              rect: _abs(r),
              child: Center(
                child: QrView(voucher.token, key: ValueKey('voucher-qr-${voucher.id}'), size: _abs(r).shortestSide),
              ),
            ),
        ],
      ),
    );
  }
}

/// El vale en una viñeta sin `screen` (script.md §8.4): una tarjeta en primer plano, ~80 % del
/// ancho, algo girada y con sombra, un poco por encima del centro (abajo va el texto). Entra
/// doblado (`vale-doblado`) y se abre con un fundido breve; con animaciones reducidas, sale abierto.
class VoucherCard extends StatefulWidget {
  const VoucherCard({super.key, required this.voucher, required this.box});

  final VoucherDrawing voucher;

  /// El tamaño de la viñeta.
  final Size box;

  /// Giro de la tarjeta (radianes; negativo: en contra de las agujas del reloj).
  static const tilt = -0.05;

  /// Ancho de la tarjeta, como fracción del de la viñeta.
  static const widthFraction = 0.8;

  /// Tiempo que pasa doblado antes de abrirse (con animaciones activas).
  static const unfoldDelay = Duration(milliseconds: 350);

  @override
  State<VoucherCard> createState() => _VoucherCardState();
}

class _VoucherCardState extends State<VoucherCard> {
  Timer? _timer;
  bool _open = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _timer?.cancel();
      _open = true;
    } else if (!_open && _timer == null) {
      _timer = Timer(VoucherCard.unfoldDelay, () {
        if (mounted) setState(() => _open = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final w = VoucherPaper.widthToFit(
      Size(widget.box.width * VoucherCard.widthFraction, widget.box.height * 0.5),
    );
    final wFolded = VoucherPaper.widthToFit(
      Size(widget.box.width * VoucherCard.widthFraction * 0.65, widget.box.height * 0.45),
      kit: 'vale-doblado',
    );
    return Align(
      alignment: const Alignment(0, -0.3),
      child: Transform.rotate(
        angle: VoucherCard.tilt,
        child: AnimatedSwitcher(
          duration: reduce ? Duration.zero : const Duration(milliseconds: 280),
          child: _open
              ? VoucherPaper(
                  key: const ValueKey('comic-voucher'),
                  voucher: widget.voucher,
                  width: w,
                  shadow: true,
                )
              : VoucherPaper(
                  key: const ValueKey('comic-voucher-folded'),
                  voucher: widget.voucher,
                  width: wFolded,
                  kit: 'vale-doblado',
                  shadow: true,
                ),
        ),
      ),
    );
  }
}

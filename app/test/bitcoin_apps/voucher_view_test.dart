import 'dart:io';
import 'dart:ui' as ui;

import 'package:despierta/bitcoin_apps/maranon/maranon_state.dart';
import 'package:despierta/bitcoin_apps/maranon/voucher_view.dart';
import 'package:despierta/bitcoin_apps/naranjita/address_view.dart' show QrView;
import 'package:despierta/phone/screen_quad.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final VoucherDrawing voucher = (
  id: 'vale-test',
  token: fakeCashuToken('vale-test', 'https://mint.laesquina.kvola', 500),
  amount: 500,
  mint: 'La Esquina',
  screen: null,
  corners: null,
);

/// ¿Está [p] dentro del cuadrilátero convexo [q] (en el sentido de las agujas del reloj)?
bool inside(List<Offset> q, Offset p) {
  for (var i = 0; i < 4; i++) {
    final a = q[i], b = q[(i + 1) % 4];
    final cross = (b.dx - a.dx) * (p.dy - a.dy) - (b.dy - a.dy) * (p.dx - a.dx);
    if (cross < -1e-9) return false;
  }
  return true;
}

Widget host(Widget child) => MaterialApp(
  home: Scaffold(
    backgroundColor: Colors.green,
    body: Center(child: child),
  ),
);

void main() {
  test('la proporción de cada papel es la de su PNG (si cambia la imagen, ajusta VoucherLayouts)', () async {
    for (final e in VoucherLayouts.byKit.entries) {
      final bytes = File('assets/images/kit/${e.key}.webp').readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes);
      final img = (await codec.getNextFrame()).image;
      expect(e.value.aspect, closeTo(img.width / img.height, 0.01), reason: e.key);
    }
  });

  test('las zonas impresas caen dentro del papel, sin pisarse', () {
    for (final l in [VoucherLayouts.placeholder, VoucherLayouts.img009]) {
      const size = Size(1000, 1000);
      final img = Size(size.width, size.width / l.aspect);
      final paper = l.paperCorners(img);
      final flat = quadSize(paper);
      final m = quadTransform(flat, paper);
      final zones = l.zones.values.toList();
      for (final z in zones) {
        expect(z.left >= 0 && z.top >= 0 && z.right <= 1 && z.bottom <= 1, isTrue, reason: '$z');
        for (final c in [z.topLeft, z.topRight, z.bottomRight, z.bottomLeft]) {
          final p = projectPoint(m, Offset(c.dx * flat.width, c.dy * flat.height));
          expect(inside(paper, p), isTrue, reason: '$z se sale del papel');
          expect(p.dx >= 0 && p.dy >= 0 && p.dx <= img.width && p.dy <= img.height, isTrue);
        }
      }
      for (var i = 0; i < zones.length; i++) {
        for (var j = i + 1; j < zones.length; j++) {
          expect(zones[i].overlaps(zones[j]), isFalse, reason: '${zones[i]} pisa ${zones[j]}');
        }
      }
      expect(l.qr, isNotNull);
      expect(l.amount, isNotNull);
      expect(l.mint, isNotNull);
    }
    expect(VoucherLayouts.vale, same(VoucherLayouts.img009));
    // El QR es cuadrado en píxeles (no se deforma): el papel de IMG-009 es plano y recto.
    final qr = VoucherLayouts.img009.qr!;
    expect(qr.width * VoucherLayouts.img009.aspect, closeTo(qr.height, 1e-3));
    expect(VoucherLayouts.folded.printed, isFalse);
    expect(VoucherLayouts.crumpled.printed, isFalse);
  });

  testWidgets('el vale: apaisado sin estirar, con el QR del token, el importe y la mint', (tester) async {
    await tester.pumpWidget(host(VoucherPaper(key: const ValueKey('v'), voucher: voucher, width: 300)));
    final size = tester.getSize(find.byKey(const ValueKey('v')));
    expect(size.width, 300);
    expect(size.width / size.height, closeTo(VoucherLayouts.vale.aspect, 1e-6));
    expect(size.width, greaterThan(size.height));

    final qr = tester.widget<QrView>(find.byKey(const ValueKey('voucher-qr-vale-test')));
    expect(qr.data, voucher.token);
    expect(qr.data, startsWith('cashuB'));
    expect(find.text(UiStrings.voucherAmount(500)), findsOneWidget);
    expect(find.text('La Esquina'), findsOneWidget);

    // El QR (ya deformado hasta el papel) queda dentro del vale y es grande: legible.
    final paperBox = tester.getRect(find.byKey(const ValueKey('v')));
    final box = tester.renderObject<RenderBox>(find.byKey(const ValueKey('voucher-qr-vale-test')));
    final corners = [
      for (final c in [
        Offset.zero,
        box.size.topRight(Offset.zero),
        box.size.bottomRight(Offset.zero),
        box.size.bottomLeft(Offset.zero),
      ])
        box.localToGlobal(c),
    ];
    for (final c in corners) {
      expect(paperBox.inflate(0.5).contains(c), isTrue, reason: '$c fuera de $paperBox');
    }
    expect((corners[1] - corners[0]).distance, greaterThan(300 * 0.18));
  });

  testWidgets('el vale arrugado no lleva QR ni nada impreso', (tester) async {
    await tester.pumpWidget(host(VoucherPaper(voucher: voucher, width: 200, kit: 'vale-arrugado')));
    expect(find.byType(QrView), findsNothing);
    expect(find.text(UiStrings.voucherAmount(500)), findsNothing);
  });

  testWidgets('en la viñeta, sin screen: entra doblado y se abre a tarjeta al 80 % del ancho', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox.expand(
          child: VoucherCard(voucher: voucher, box: const Size(400, 800)),
        ),
      ),
    );
    // Entra doblado (`vale-doblado`) y se abre tras una pausa breve.
    final folded = tester.widget<VoucherPaper>(find.byKey(const ValueKey('comic-voucher-folded')));
    expect(folded.kit, 'vale-doblado');
    await tester.pump(VoucherCard.unfoldDelay + const Duration(milliseconds: 300));
    final paper = tester.widget<VoucherPaper>(find.byKey(const ValueKey('comic-voucher')));
    expect(paper.width, closeTo(320, 1e-6));
    expect(paper.shadow, isTrue);
    final rot = tester.widget<Transform>(
      find.ancestor(of: find.byKey(const ValueKey('comic-voucher')), matching: find.byType(Transform)).first,
    );
    expect(rot.transform.getRotation().entry(1, 0), isNot(0));
    expect(VoucherCard.tilt.abs(), inInclusiveRange(0.02, 0.12));
    // Una viñeta apaisada y baja: cabe en alto, sin salirse.
    expect(VoucherPaper.widthToFit(const Size(320, 100)), closeTo(100 * VoucherLayouts.vale.aspect, 1e-6));
  });

  testWidgets('en la viñeta, con animaciones reducidas: sale ya abierto', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(400, 800), disableAnimations: true),
          child: SizedBox.expand(
            child: VoucherCard(voucher: voucher, box: const Size(400, 800)),
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('comic-voucher')), findsOneWidget);
    expect(find.byKey(const ValueKey('comic-voucher-folded')), findsNothing);
  });
}

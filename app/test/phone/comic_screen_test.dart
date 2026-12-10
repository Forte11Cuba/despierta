// La pantalla del dibujo en perspectiva (`screen_corners`), la factura de Naranjita en el teléfono de
// quien cobra y su modo "recibido".

import 'dart:io';
import 'dart:ui' as ui;

import 'package:despierta/bitcoin_apps/naranjita/address_view.dart' show QrView;
import 'package:despierta/bitcoin_apps/naranjita/lightning/ln_screens.dart' show InvoiceFace;
import 'package:despierta/phone/comic_view.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _asset = 'assets/images/kit/vale.webp'; // Cualquier imagen del APK sirve: se lee su tamaño real.

/// El tamaño real de [_asset] (si se cambia la imagen, el test sigue valiendo).
Future<Size> assetSize(WidgetTester tester) async => (await tester.runAsync(() async {
  final codec = await ui.instantiateImageCodec(File(_asset).readAsBytesSync());
  final img = (await codec.getNextFrame()).image;
  return Size(img.width.toDouble(), img.height.toDouble());
}))!;
const _code = 'lnbcrt80u1pjtestfacturadetomas';

Widget face(Size s) => SizedBox.fromSize(
  size: s,
  child: const InvoiceFace(code: _code, sats: 8000, note: 'Rebobinar turbina'),
);

Future<void> pumpOnImage(WidgetTester tester, {List<double>? screen, List<double>? corners}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: InvoiceOnImage(
        image: Image.asset(_asset, fit: BoxFit.cover),
        asset: _asset,
        code: _code,
        screen: screen,
        corners: corners,
        builder: face,
        card: (box) => InvoiceCard(box: box, child: face),
      ),
    ),
  );
  // El motor lee el tamaño real de la imagen para colocar la pantalla.
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await tester.pump();
}

void main() {
  testWidgets('screen_corners: la factura se deforma hasta las 4 esquinas de la pantalla del dibujo', (tester) async {
    const f = [0.30, 0.20, 0.62, 0.24, 0.60, 0.80, 0.28, 0.76];
    await pumpOnImage(tester, corners: f);
    expect(find.byKey(const ValueKey('comic-screen-quad')), findsOneWidget);
    // Dónde caen las fracciones con BoxFit.cover en 400 × 800.
    final fit = coverFit(const Size(400, 800), await assetSize(tester));
    final want = [for (var i = 0; i < 8; i += 2) fit(Offset(f[i], f[i + 1]))];
    final box = tester.renderObject<RenderBox>(find.byType(InvoiceFace));
    final s = box.size;
    final got = [
      box.localToGlobal(Offset.zero),
      box.localToGlobal(Offset(s.width, 0)),
      box.localToGlobal(Offset(s.width, s.height)),
      box.localToGlobal(Offset(0, s.height)),
    ];
    for (var i = 0; i < 4; i++) {
      expect((got[i] - want[i]).distance, lessThan(0.01), reason: 'esquina $i: ${got[i]} ≠ ${want[i]}');
    }
    // Recortada con esquinas redondeadas, y con el QR de verdad de la factura.
    expect(find.ancestor(of: find.byType(InvoiceFace), matching: find.byType(ClipRRect)), findsWidgets);
    final qr = tester.widget<QrView>(find.descendant(of: find.byType(InvoiceFace), matching: find.byType(QrView)));
    expect(qr.data, _code.toUpperCase());
    expect(find.text(UiStrings.sats(8000)), findsOneWidget);
    expect(find.text('Rebobinar turbina'), findsOneWidget);
    expect(find.text(UiStrings.njInvoice), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('screen (rectángulo) sigue funcionando: la factura llena el rectángulo', (tester) async {
    const sc = [0.44, 0.55, 0.21, 0.21];
    await pumpOnImage(tester, screen: sc);
    expect(find.byKey(const ValueKey('comic-screen-quad')), findsNothing);
    final fit = coverFit(const Size(400, 800), await assetSize(tester));
    final want = Rect.fromPoints(fit(const Offset(0.44, 0.55)), fit(const Offset(0.65, 0.76)));
    final got = tester.getRect(find.byType(InvoiceFace));
    expect((got.topLeft - want.topLeft).distance, lessThan(0.01));
    expect((got.bottomRight - want.bottomRight).distance, lessThan(0.01));
  });

  testWidgets('sin screen: el teléfono de quien cobra, centrado, con la factura', (tester) async {
    await pumpOnImage(tester);
    expect(find.byKey(const ValueKey('comic-invoice-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('comic-invoice-qr')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('modo recibido: la marca y "Recibidos 8 000 sats", sin QR', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(width: 150, height: 300, child: InvoiceFace(code: _code, sats: 8000, received: true)),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('nj-face-received')), findsOneWidget);
    expect(find.text(UiStrings.njInvoiceReceived(8000)), findsOneWidget);
    expect(find.byType(QrView), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

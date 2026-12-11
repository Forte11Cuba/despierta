// "Los vales" (capítulo 5): la colocación de la mesa (vecinos por sus bordes, tu teléfono como
// pieza del kit con Marañón en su pantalla, el vale grande) y el escaneo.

import 'dart:io';

import 'package:despierta/bitcoin_apps/maranon/maranon_state.dart';
import 'package:despierta/bitcoin_apps/maranon/voucher_view.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/minigames/table/table_stage.dart';
import 'package:despierta/minigames/vouchers/vouchers_game.dart';
import 'package:despierta/minigames/vouchers/vouchers_view.dart';
import 'package:despierta/phone/screen_quad.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/sites.dart';

Widget vouchersApp() {
  final characters = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
  final ch = parseChapter(
    File('assets/content/chapters/05-the-blackout/script.yaml').readAsStringSync(),
    speakers: characters.keys.toSet(),
    folder: '05-the-blackout',
    sites: contentSites,
  );
  final spec = ch.minigames.values.whereType<VouchersSpec>().first;
  final mr = ch.maranon!;
  VoucherDrawing? drawing(String id) {
    final v = mr.voucher(id)!;
    final mint = mr.mint(v.mint)!;
    return (
      id: id,
      token: fakeCashuToken(id, mint.url, v.amount, tokens: v.tokens),
      amount: v.amount,
      mint: mint.name,
      screen: null,
      corners: null,
    );
  }

  return MaterialApp(
    home: Scaffold(
      body: VouchersView(
        spec: spec,
        text: (g) => g.resolve(Gender.n),
        tokens: const [256, 128, 64, 4, 32, 4, 8, 4],
        paper: const {'vale-vuelto'},
        voucherTokens: {for (final v in mr.vouchers) v.id: v.tokens},
        spentByOther: {
          for (final v in mr.vouchers)
            if (v.spentByOther) v.id,
        },
        mintName: 'La Esquina',
        voucher: drawing,
        folder: '05-the-blackout',
        onComplete: (_, _) {},
      ),
    ),
  );
}

void main() {
  testWidgets('la mesa: vecinos por sus bordes con su teléfono, fondo poco oscurecido', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(vouchersApp());

    final stage = tester.widget<TableStage>(find.byType(TableStage));
    expect(stage.backgroundDim.a, lessThanOrEqualTo(0.4 + 1e-6));

    // Postura `sujeta` (la mano con el teléfono) para los tres.
    for (final who in ['mercy', 'yunior', 'rolando']) {
      final p = tester.widget<KitPiece>(find.byKey(ValueKey('vo-hands-$who')));
      expect(p.kit, 'hands-$who-sujeta');
    }
    // La manga sale de la pantalla: Mercy por la izquierda, Yunior por arriba, Rolando por la derecha.
    Rect r(String who) => tester.getRect(find.byKey(ValueKey('vo-hands-$who')));
    expect(r('mercy').left, lessThan(0));
    expect(r('yunior').top, lessThan(0));
    expect(r('rolando').right, greaterThan(360));
    for (final who in ['mercy', 'rolando']) {
      expect(r(who).width, inInclusiveRange(110, 160));
    }
    // Yunior sujeta el puño, sin teléfono: el suyo está en la mesa.
    expect(find.byWidgetPredicate((w) => w is KitPiece && w.kit == 'telefono-vecino'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Las piezas nuevas de Mercy y Rolando (mangas arriba) se giran hacia su borde.
    expect(tester.widget<KitPiece>(find.byKey(const ValueKey('vo-hands-mercy'))).turns, 3);
    expect(tester.widget<KitPiece>(find.byKey(const ValueKey('vo-hands-rolando'))).turns, 1);
    final out = Platform.environment['VO_OUT'];
    if (out != null) {
      await tester.runAsync(() async {
        await precacheImage(
          const AssetImage('assets/images/kit/hands-mercy-sujeta.webp'),
          tester.element(find.byType(VouchersView)),
        );
        await precacheImage(
          const AssetImage('assets/images/kit/hands-rolando-sujeta.webp'),
          tester.element(find.byType(VouchersView)),
        );
      });
      await tester.pump();
      await expectLater(find.byType(VouchersView), matchesGoldenFile('$out/vales-mesa.png'));
    }
  });

  testWidgets('el vale a 170 de ancho; tu teléfono del kit con Marañón en la pantalla; el escaneo', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(vouchersApp());

    final paper = tester.widget<VoucherPaper>(
      find.descendant(of: find.byKey(const ValueKey('vo-voucher-vale-vuelto')), matching: find.byType(VoucherPaper)),
    );
    expect(paper.width, 170);
    expect(paper.kit, 'vale');

    // El teléfono es la pieza `telefono-viejo` y el saldo va dentro de su pantalla (QuadScreen).
    final phone = find.byType(PhoneWithScreen);
    expect(phone, findsOneWidget);
    expect(find.descendant(of: phone, matching: find.byType(QuadScreen)), findsOneWidget);
    final balance = find.textContaining(UiStrings.sats(500));
    expect(find.descendant(of: phone, matching: balance), findsOneWidget);
    // Las esquinas de la pantalla, dentro de la pieza.
    for (final c in cornersFrom(PhoneWithScreen.screen)!) {
      expect(c.dx > 0 && c.dx < 1 && c.dy > 0 && c.dy < 1, isTrue);
    }

    // Las manos del jugador (pieza de 280 × 217) asoman por encima de un botón (~56 de alto) en el
    // borde de abajo: al menos 60 por encima.
    final handsHeight = VouchersLayout.hands.width * 217 / 280 - VouchersLayout.handsSink;
    expect(handsHeight, greaterThan(56 + 60));
    expect(find.byWidgetPredicate((w) => w is PlayerHandsAtEdge && w.kit.startsWith('hands-jugador')), findsOneWidget);

    // Escanear: "Comprobando…" y luego canjeado, en la pantalla del teléfono; el vale se arruga.
    await tester.tap(find.byKey(const ValueKey('vouchers-table')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('vo-voucher-vale-vuelto')));
    await tester.pump();
    expect(find.descendant(of: phone, matching: find.byKey(const ValueKey('vo-scan-checking'))), findsOneWidget);
    await tester.pump(vouchersCheckTime + const Duration(milliseconds: 50));
    expect(find.byKey(const ValueKey('vo-scan-done')), findsOneWidget);
    // Una sola línea, sin el "Canjeadas." repetido debajo.
    expect(tester.widget<Text>(find.byKey(const ValueKey('vo-scan-done'))).data, UiStrings.mrRedeemed(500));
    expect(find.byKey(const ValueKey('vo-phone-1000')), findsOneWidget);
    final crumpled = tester.widget<VoucherPaper>(
      find.descendant(of: find.byKey(const ValueKey('vo-voucher-vale-vuelto')), matching: find.byType(VoucherPaper)),
    );
    expect(crumpled.kit, 'vale-arrugado');
    expect(tester.takeException(), isNull);
  });
}

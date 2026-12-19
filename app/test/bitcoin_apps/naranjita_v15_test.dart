// Tests unitarios, de widgets y de integración con el motor para Naranjita 1.5
// (specs/08-the-fortress.md §9 y §11.1).

import 'dart:io';

import 'package:despierta/bitcoin_apps/naranjita/lightning/ln_screens.dart' show NjLnActions;
import 'package:despierta/bitcoin_apps/naranjita/naranjita_app.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_state.dart';
import 'package:despierta/bitcoin_apps/naranjita/onchain/onchain_screens.dart';
import 'package:despierta/engine/cajita_state.dart';
import 'package:despierta/engine/debug_start.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/phone/game_controller.dart' show knownChapterFolders;
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/sites.dart';

NjLnActions _stubLn() => NjLnActions(
  openChannel: (_, _) => null,
  createInvoice: (_, _) => null,
  copyInvoice: (_) {},
  scan: () => null,
  paste: () => null,
  checkPay: (_) => null,
  payInvoice: (_) => null,
  peer: 'Nodo de Naranjita',
);

NaranjitaState _wallet15() {
  final w = NaranjitaState(
    version: '1.5',
    welcomed: true,
    verified: true,
    movements: [NaranjitaMovement(7140, confirmed: true)],
  );
  w.addConfirmedChannel(9800);
  w.channel!.local = 2153;
  return w;
}

Map<String, String> _characters() =>
    parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());

Chapter _loadChapter(String folder) => parseChapter(
  File('assets/content/chapters/$folder/script.yaml').readAsStringSync(),
  speakers: _characters().keys.toSet(),
  folder: folder,
  sites: contentSites,
);

void main() {
  test('onchainFeeOptions devuelve tasas y etiquetas exactas para calm y full', () {
    final calm = onchainFeeOptions('calm', vsize: 140);
    expect(calm.map((e) => (e.id, e.rate, e.sats)).toList(), [
      ('low', 1, 140),
      ('normal', 2, 280),
      ('high', 4, 560),
    ]);
    expect(calm.first.label, UiStrings.njFeeLabelCalm['low']);

    final full = onchainFeeOptions('full', vsize: 140);
    expect(full.map((e) => (e.id, e.rate, e.sats)).toList(), [
      ('low', 2, 280),
      ('normal', 4, 560),
      ('high', 8, 1120),
    ]);
    expect(full.first.label, UiStrings.njFeeLabelFull['low']);
  });

  testWidgets('Naranjita 1.5 activa Enviar › On-chain, comisiones calm, Resumen y Ver en la cajita', (tester) async {
    const cajitaAddr = 'bcrt1q7m3kx9fd2wq80hjslte4nv6yp5rcw2kd9qfea8u2';
    final cajita = CajitaState(addedToNaranjita: true, address: cajitaAddr, balanceSats: 0);
    String? verifiedAddr;
    String? sentFee;
    var openedMempool = false;

    final v15 = NjV15Actions(
      cajita: cajita,
      mempoolState: 'calm',
      swapNote: 'Hoy, el nodo de Naranjita no cobra por el cambio.',
      suggestAmount: 7000,
      paste: () => cajitaAddr,
      onCopyCajitaAddress: (_) {},
      onOpenMempool: () => openedMempool = true,
      onVerifyAddressOnDevice: (a) => verifiedAddr = a,
      onSendOnchain: ({required to, required amount, required source, required fee}) {
        sentFee = fee;
        return true;
      },
      onAccelerate: (_) => true,
      onRequestSign: ({required amount, required toAddress, required int feeSats}) {},
      onConfirmSignedSend: () {},
      onHwAddStart: () {},
      onHwAddSave: (_) {},
      onHwRemove: () {},
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NaranjitaApp(
            wallet: _wallet15(),
            version: '1.5',
            onStart: () {},
            onCopy: (_) {},
            ln: _stubLn(),
            v15: v15,
          ),
        ),
      ),
    );

    // La tarjeta Cajita · firma externa sale en el inicio.
    expect(find.byKey(const ValueKey('nj-hw-card')), findsOneWidget);
    expect(find.text('Cajita · firma externa'), findsOneWidget);

    // Enviar › On-chain ya está activo con "Por la cadena, a una dirección.".
    await tester.tap(find.byKey(const ValueKey('nj-send')));
    await tester.pumpAndSettle();
    expect(find.text(UiStrings.njSendChainSub), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nj-send-chain')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nj-send-onchain')), findsOneWidget);

    // Ver la cola.
    await tester.tap(find.byKey(const ValueKey('nj-view-queue')));
    expect(openedMempool, isTrue);

    // Pegar dirección, elegir 7 000 y seguir al Resumen.
    await tester.tap(find.byKey(const ValueKey('nj-onchain-paste')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('nj-onchain-amount-suggest')));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('nj-onchain-next')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('nj-onchain-next')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('nj-onchain-summary')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nj-verify-on-cajita')));
    expect(verifiedAddr, cajitaAddr);

    await tester.tap(find.byKey(const ValueKey('nj-onchain-send-confirm')));
    await tester.pumpAndSettle();
    expect(sentFee, 'low');
  });

  testWidgets('Acelerar solo sale en pagos salientes de la cajita y oculta comisiones menores o iguales', (tester) async {
    final cajita = CajitaState(
      addedToNaranjita: true,
      balanceSats: 5720,
      movements: [
        const CajitaMovement(amount: 7000, incoming: true, feeRate: 1, feeSats: 140, blockHeight: 101, fromLightning: true),
        const CajitaMovement(amount: 1000, incoming: false, feeRate: 2, feeSats: 280),
      ],
      lastTx: const PendingOnchainTx(
        amount: 1000,
        feeRate: 2,
        feeSats: 280,
        to: 'naranjita',
        source: 'cajita',
        toAddress: 'bcrt1qdest',
      ),
    );
    String? accelFee;

    final v15 = NjV15Actions(
      cajita: cajita,
      mempoolState: 'full',
      paste: () => null,
      onCopyCajitaAddress: (_) {},
      onOpenMempool: () {},
      onVerifyAddressOnDevice: (_) {},
      onSendOnchain: ({required to, required amount, required source, required fee}) => true,
      onAccelerate: (f) {
        accelFee = f;
        return true;
      },
      onRequestSign: ({required amount, required toAddress, required int feeSats}) {},
      onConfirmSignedSend: () {},
      onHwAddStart: () {},
      onHwAddSave: (_) {},
      onHwRemove: () {},
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NaranjitaApp(
            wallet: _wallet15(),
            version: '1.5',
            onStart: () {},
            onCopy: (_) {},
            ln: _stubLn(),
            v15: v15,
          ),
        ),
      ),
    );

    // En el inicio, el pago entrante pendiente sale como "Recibiendo · 1 000 sats" sin Acelerar.
    expect(find.byKey(const ValueKey('nj-onchain-receiving-pending')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-accelerate-btn')), findsNothing);

    // Abrir tarjeta Cajita y tocar el pago saliente pendiente (índice 0 porque se muestran invertidos).
    await tester.tap(find.byKey(const ValueKey('nj-hw-card')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nj-hw-move-0')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('nj-accelerate-btn')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nj-accelerate-btn')));
    await tester.pumpAndSettle();

    // Con cola full y pago actual en 2 sat/vB, Baja (2) no sale; solo Normal (4) y Alta (8).
    expect(find.byKey(const ValueKey('nj-accel-fee-low')), findsNothing);
    expect(find.byKey(const ValueKey('nj-accel-fee-normal')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-accel-fee-high')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nj-accel-sign')));
    await tester.pump();
    expect(accelFee, 'normal');
  });

  test('motor del capítulo 8 cuadra las cifras de §11.1 al enviar a la cajita, confirmar y acelerar', () {
    final chapters = [for (final f in knownChapterFolders) _loadChapter(f)];
    final ch8 = chapters.firstWhere((c) => c.number == 8);
    final st = debugStateAt(chapters, ch8, 's3-guardar')!;
    final e = StoryEngine(chapter: ch8, state: st, characterNames: _characters())..start();

    // Avanzar líneas de Pedrito en s3-guardar (copy_address, browser, hw_receive_check, swap, send_onchain).
    while (!e.awaits(AwaitKind.sendOnchain)) {
      if (e.waitsForTap) {
        e.advance();
      } else if (e.awaits(AwaitKind.copyAddress)) {
        e.copyCajitaAddress();
        expect(e.clipboard, e.cajita.address);
      } else if (e.awaits(AwaitKind.browser)) {
        e.openUrl('lacola.kvola');
      } else if (e.awaits(AwaitKind.hwReceiveCheck)) {
        e.hwConfirmReceiveAddress();
      } else if (e.awaits(AwaitKind.swap)) {
        final sw = e.pendingAwait!.data as SwapAwait;
        expect(e.swapSats(direction: sw.direction, amount: sw.amount), isTrue);
      } else {
        fail('Await inesperado en s3-guardar: ${e.pendingAwait?.kind}');
      }
    }
    expect(e.awaits(AwaitKind.sendOnchain), isTrue);
    final src = (e.pendingAwait!.data as SendOnchainAwait).source;

    // Intentar Alta dispara alta_tentado y el pensamiento sin enviar.
    expect(e.sendOnchain(to: 'cajita', amount: 7000, source: src, fee: 'high'), isFalse);
    expect(e.state.vars['alta_tentado'], 1);
    while (e.waitsForTap) {
      e.advance();
    }

    // Enviar con Baja (1 sat/vB = 140 sats): Lightning 9 293 → 2 153, Cajita pendiente 7 000.
    expect(e.sendOnchain(to: 'cajita', amount: 7000, source: src, fee: 'low'), isTrue);
    expect(e.naranjita!.channel!.local, 2153);
    expect(e.naranjita!.channel!.remote, 7647);
    expect(e.cajita.pendingInSats, 7000);

    // Al avanzar el bloque (`block: 1`), entran los 7 000 sats confirmados en la cajita.
    while (e.waitsForTap && e.scene.id == 's3-guardar') {
      e.advance();
    }
    expect(e.cajita.balanceSats, 7000);
    expect(e.cajita.pendingInSats, 0);
  });
}

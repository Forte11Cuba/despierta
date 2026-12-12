// Balsa del capítulo 8 en pantalla pequeña (360×640): Buscar con búsquedas declaradas y los
// bloques nuevos (`product`, `boards`, `limits`, `mempool`, `recent_blocks`, `your_tx`).

import 'dart:io';

import 'package:despierta/engine/cajita_state.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/phone/apps/balsa.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/sites.dart';

Chapter _loadChapter(String folder) {
  final chars = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
  return parseChapter(
    File('assets/content/chapters/$folder/script.yaml').readAsStringSync(),
    speakers: chars.keys.toSet(),
    folder: folder,
    sites: contentSites,
  );
}

void main() {
  testWidgets('Balsa Buscar ofrece solo búsquedas declaradas y muestra resultados y tienda a 360×640', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final ch8 = _loadChapter('08-the-fortress');
    String? activeSearchId;
    String? openUrl;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => BalsaFrame(
            url: openUrl,
            page: ch8.phone.page(openUrl),
            text: (g) => g.resolve(Gender.n),
            searches: ch8.phone.webSearches,
            activeSearch: ch8.phone.search(activeSearchId),
            pageOf: ch8.phone.page,
            guideSearch: 'hardware-wallet',
            cupRate: 515,
            onSearch: (id) => setState(() {
              activeSearchId = id;
              openUrl = null;
            }),
            onLink: (u) => setState(() => openUrl = u),
          ),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('balsa-search-home')), findsOneWidget);
    expect(find.text('hardware wallet'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('balsa-search-go')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('balsa-results-hardware-wallet')), findsOneWidget);
    expect(find.text('Llavero Frío'), findsOneWidget);
    expect(find.text('Bóveda Plus'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Titanio Max'), 120, scrollable: find.byType(Scrollable));
    expect(find.text('Titanio Max'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('balsa-result-llaverofrio.kvola')),
      -120,
      scrollable: find.byType(Scrollable),
    );

    await tester.tap(find.byKey(const ValueKey('balsa-result-llaverofrio.kvola')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('balsa-product')), findsOneWidget);
    expect(find.text('40 USD'), findsOneWidget);
    expect(find.text(UiStrings.webApproxCup(20600)), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('balsa-shipping')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('balsa-shipping-cuba')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('balsa-shipping-cuba')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(UiStrings.webShippingNoCuba));
    expect(find.text(UiStrings.webShippingNoCuba), findsOneWidget);
  });

  testWidgets('Balsa renderiza Llavecita (boards, seal, limits) y La Cola (mempool, recent_blocks, your_tx)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final ch8 = _loadChapter('08-the-fortress');

    // Llavecita: boards + seal + limits.
    await tester.pumpWidget(
      MaterialApp(
        home: BalsaFrame(
          url: 'llavecita.kvola',
          page: ch8.phone.page('llavecita.kvola'),
          text: (g) => g.resolve(Gender.n),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('balsa-boards')), findsOneWidget);
    expect(find.text(UiStrings.webBoardsTitle), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('balsa-limits')),
      120,
      scrollable: find.byType(Scrollable),
    );
    expect(find.byKey(const ValueKey('balsa-seal')), findsOneWidget);
    expect(find.byKey(const ValueKey('balsa-limits')), findsOneWidget);
    expect(find.text(UiStrings.webLimitsTitle), findsOneWidget);

    // La Cola en estado `full` con pago pendiente a 2 sat/vB.
    const pendingTx = PendingOnchainTx(amount: 1000, feeRate: 2, feeSats: 280, to: 'naranjita', source: 'cajita');
    await tester.pumpWidget(
      MaterialApp(
        home: BalsaFrame(
          url: 'lacola.kvola',
          page: ch8.phone.page('lacola.kvola'),
          text: (g) => g.resolve(Gender.n),
          mempoolState: 'full',
          chainTip: 104,
          lastTx: pendingTx,
        ),
      ),
    );
    expect(find.byKey(const ValueKey('balsa-mempool')), findsOneWidget);
    expect(find.byKey(const ValueKey('balsa-mempool-cubes')), findsOneWidget);
    expect(find.text(UiStrings.webMempoolNextBlock(4)), findsOneWidget);
    expect(find.text(UiStrings.webMempoolWaitingMany), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('balsa-your-tx')),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const ValueKey('balsa-recent-blocks')), findsOneWidget);
    expect(find.byKey(const ValueKey('balsa-your-tx')), findsOneWidget);
    expect(find.text(UiStrings.webYourTxPending(2, true)), findsOneWidget);
  });

  testWidgets('Balsa sin searches declaradas sigue mostrando la página en blanco', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BalsaFrame(url: null, page: null, text: (g) => g.resolve(Gender.n)),
      ),
    );
    expect(find.byKey(const ValueKey('balsa-blank')), findsOneWidget);
    expect(find.byKey(const ValueKey('balsa-search-home')), findsNothing);
  });
}

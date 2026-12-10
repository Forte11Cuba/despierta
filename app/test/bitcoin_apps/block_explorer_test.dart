// Ver el bloque como un explorador mínimo (Naranjita 1.1; bloques en espera de la 1.3, desactivados
// hasta que el guion los pida) a 360×640 dp: la tira, el detalle con ‹ ›, el pago del jugador
// resaltado en su bloque y los números deterministas.

import 'package:despierta/bitcoin_apps/naranjita/naranjita_blocks.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_chain.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_state.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _seed = 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';

NaranjitaState _wallet() => NaranjitaState(
  mnemonic: _seed,
  address: 'bcrt1qcr8te4kr609gcawutmrza0j4xv80jy8zmfp6l0',
  welcomed: true,
  version: '1.1',
  movements: [NaranjitaMovement(21000, confirmed: true, day: 1, clock: '1:55')],
)..ensureChain(197);

Widget _phone(Widget child) => MaterialApp(
  home: MediaQuery(
    data: const MediaQueryData(size: Size(360, 640), disableAnimations: true),
    child: Scaffold(body: SizedBox(width: 360, height: 640, child: child)),
  ),
);

Widget _screen(NaranjitaState w, {VoidCallback? onFindTx, bool mempool = false}) =>
    _phone(BlockScreen(wallet: w, movement: w.movements.single, onBack: () {}, onFindTx: onFindTx, mempool: mempool));

void _small(WidgetTester tester) {
  tester.view.physicalSize = const Size(720, 1280);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

Future<void> _tap(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  expect(f, findsOneWidget, reason: key);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

String _textOf(WidgetTester tester, String key) => (tester.widget(find.byKey(ValueKey(key))) as Text).data!;

void main() {
  group('datos de la cadena', () {
    test('transacciones, tamaño y comisión: deterministas y en rango', () {
      for (var h = 2000; h < 2400; h++) {
        expect(blockTxCount(h), inInclusiveRange(1500, 4000));
        expect(blockSizeTenths(h), inInclusiveRange(16, 23));
        expect(blockMedianFee(h), inInclusiveRange(2, 25));
        expect(blockTxCount(h), blockTxCount(h));
      }
      expect({for (var h = 2000; h < 2100; h++) blockTxCount(h)}.length, greaterThan(50));
      expect(UiStrings.njTxCount(2345), '2 345 transacciones');
      expect(UiStrings.njBlockSize(19), '1,9 MB · lleno');
      expect(UiStrings.njMyPayment(21000), 'Tu pago +21 000 sats');
    });

    test('las edades se quedan a ±7 min de 10 por bloque: las cuentas del guion cuadran', () {
      for (var k = 1; k < 400; k++) {
        expect(blockAge(5000, 5000 - k), inInclusiveRange(10 * k - 7, 10 * k + 7));
        expect(blockInterval(5000 - k), inInclusiveRange(3, 17));
      }
      // 197 confirmaciones: el bloque del pago salió hace 32 h y pico, como dice el guion.
      expect(UiStrings.njAgo(blockAge(5000, 5000 - 196)), 'hace 32 h');
    });

    test('bloques en espera: ~10, ~20, ~30 minutos, de la comisión más alta a la más baja', () {
      final p = pendingBlocks(4321);
      expect(p.map((b) => b.minutes), [10, 20, 30]);
      expect(p[0].feeRate, greaterThan(p[1].feeRate));
      expect(p[1].feeRate, greaterThanOrEqualTo(p[2].feeRate));
      expect(p.last.feeRate, greaterThanOrEqualTo(1));
      expect(pendingBlocks(4321).map((b) => b.feeRate), p.map((b) => b.feeRate));
    });
  });

  testWidgets('la tira: el más nuevo "ahora", el del pago con su marca, deslizar atrás y volver', (tester) async {
    _small(tester);
    final w = _wallet();
    final tip = w.tip!, h = w.movements.single.height!;
    await tester.pumpWidget(_screen(w));
    await tester.pumpAndSettle();
    expect(find.text('196 bloques encima'), findsOneWidget);
    // La tira bajó hasta el bloque del pago: tiene la marca naranja y sus miles de transacciones.
    expect(find.byKey(const ValueKey('nj-my-block')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-my-mark')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(ValueKey('nj-chain-$h')),
        matching: find.text(UiStrings.njTxCount(blockTxCount(h))),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('nj-to-newest')), findsOneWidget);

    // Más atrás: bloques anteriores al del pago.
    final strip = find.byKey(const ValueKey('nj-chain'));
    await tester.dragUntilVisible(find.byKey(ValueKey('nj-chain-${h - 20}')), strip, const Offset(-200, 0));
    expect(find.byKey(ValueKey('nj-chain-${h - 20}')), findsOneWidget);

    // Y de vuelta al más nuevo, que salió "ahora".
    await _tap(tester, 'nj-to-newest');
    expect(find.descendant(of: find.byKey(ValueKey('nj-chain-$tip')), matching: find.text('ahora')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-to-newest')), findsNothing);
    expect(find.byKey(const ValueKey('nj-pending-0')), findsNothing, reason: '1.3 desactivada');
    expect(tester.takeException(), isNull);
  });

  testWidgets('el detalle: tu pago primero y resaltado, luego las monedas nuevas, ejemplos y "y N más"', (
    tester,
  ) async {
    _small(tester);
    final w = _wallet();
    final h = w.movements.single.height!;
    var found = 0;
    await tester.pumpWidget(_screen(w, onFindTx: () => found++));
    await tester.pumpAndSettle();
    await _tap(tester, 'nj-my-block');
    expect(_textOf(tester, 'nj-block-title'), UiStrings.njBlockTitle(h));
    expect(find.byKey(const ValueKey('nj-block-confirmations-197')), findsOneWidget);
    expect(find.text(UiStrings.njRewardValue), findsOneWidget);
    expect(find.text(UiStrings.njBlockSize(blockSizeTenths(h))), findsOneWidget);
    expect(find.text(UiStrings.njTxCount(blockTxCount(h))), findsWidgets);
    expect(find.text(UiStrings.njMedianFee), findsNothing, reason: '1.3 desactivada');

    final mine = find.byKey(const ValueKey('nj-my-tx'));
    final coinbase = find.byKey(const ValueKey('nj-coinbase'));
    await tester.ensureVisible(mine);
    await tester.pumpAndSettle();
    expect(find.descendant(of: mine, matching: find.text('Tu pago +21 000 sats')), findsOneWidget);
    expect(tester.getTopLeft(mine).dy, lessThan(tester.getTopLeft(coinbase).dy));
    final listed = blockTransactions(h).length + 2;
    expect(_textOf(tester, 'nj-block-more'), UiStrings.njAndMore(blockTxCount(h) - listed));

    await tester.tap(mine);
    await tester.pumpAndSettle();
    expect(found, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('‹ › pasan al bloque siguiente o anterior; en el más nuevo, ‹ no hace nada', (tester) async {
    _small(tester);
    final w = _wallet();
    final tip = w.tip!, h = w.movements.single.height!;
    await tester.pumpWidget(_screen(w));
    await tester.pumpAndSettle();
    await _tap(tester, 'nj-my-block');
    await _tap(tester, 'nj-block-older');
    expect(_textOf(tester, 'nj-block-title'), UiStrings.njBlockTitle(h - 1));
    expect(find.byKey(const ValueKey('nj-block-confirmations-198')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-my-tx')), findsNothing, reason: 'tu pago no va en ese bloque');
    await _tap(tester, 'nj-block-newer');
    await _tap(tester, 'nj-block-newer');
    expect(_textOf(tester, 'nj-block-title'), UiStrings.njBlockTitle(h + 1));

    // El más nuevo, tocándolo en la tira.
    await _tap(tester, 'nj-to-newest');
    await _tap(tester, 'nj-open-$tip');
    expect(_textOf(tester, 'nj-block-title'), UiStrings.njBlockTitle(tip));
    expect(find.byKey(const ValueKey('nj-block-confirmations-1')), findsOneWidget);
    final newer = tester.widget<IconButton>(find.byKey(const ValueKey('nj-block-newer')));
    expect(newer.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('llega un bloque: aparece a la izquierda, la altura solo crece y el detalle sigue', (tester) async {
    _small(tester);
    final w = _wallet();
    final tip = w.tip!;
    Widget app() => _screen(w);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await _tap(tester, 'nj-my-block');
    w.addBlocks(1);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(w.tip, tip + 1);
    expect(find.text('197 bloques encima'), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-block-confirmations-198')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-my-tx')), findsOneWidget);
    await _tap(tester, 'nj-to-newest');
    expect(find.byKey(ValueKey('nj-chain-${tip + 1}')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('1.3 (mempool): bloques en espera en gris a la izquierda y comisión típica', (tester) async {
    _small(tester);
    final w = _wallet();
    final h = w.movements.single.height!;
    await tester.pumpWidget(_screen(w, mempool: true));
    await tester.pumpAndSettle();
    // Con los bloques en espera delante, la tira sigue bajando hasta el del pago.
    await _tap(tester, 'nj-my-block');
    expect(find.text(UiStrings.njMedianFee), findsOneWidget);
    expect(find.text(UiStrings.njFeeRate(blockMedianFee(h))), findsOneWidget);
    await _tap(tester, 'nj-to-newest');
    final p = pendingBlocks(w.tip!);
    for (var i = 0; i < p.length; i++) {
      final cube = find.byKey(ValueKey('nj-pending-$i'));
      expect(cube, findsOneWidget);
      expect(find.descendant(of: cube, matching: find.text(UiStrings.njPendingIn(p[i].minutes))), findsOneWidget);
      // En el cubo, la comisión solo con la cifra; la unidad y el porqué, en la leyenda.
      expect(find.descendant(of: cube, matching: find.text(UiStrings.njFeeShort(p[i].feeRate))), findsOneWidget);
      expect(find.descendant(of: cube, matching: find.textContaining('por unidad de espacio')), findsNothing);
    }
    expect(find.text(UiStrings.njPendingLegend), findsOneWidget);
    // Salen antes los que pagan más: de izquierda a derecha, la comisión sube.
    final fees = [for (var i = p.length - 1; i >= 0; i--) p[i].feeRate];
    expect(fees, [...fees]..sort());
    // El que sale antes, junto al más nuevo (más a la derecha que los otros en espera).
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('nj-pending-0'))).dx,
      greaterThan(tester.getTopLeft(find.byKey(const ValueKey('nj-pending-1'))).dx),
    );
    expect(
      tester.getTopLeft(find.byKey(ValueKey('nj-chain-${w.tip}'))).dx,
      greaterThan(tester.getTopLeft(find.byKey(const ValueKey('nj-pending-0'))).dx),
    );
    expect(tester.takeException(), isNull);
  });
}

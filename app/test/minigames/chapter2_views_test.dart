// Vistas del capítulo 2 a 360×640 dp: los dos minijuegos se juegan enteros tocando botones, sin
// desbordes, con y sin animaciones; y las pantallas nuevas de Naranjita 1.1.

import 'package:despierta/bitcoin_apps/naranjita/naranjita_app.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_state.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/minigames/dice/dice_game.dart';
import 'package:despierta/minigames/dice/dice_view.dart';
import 'package:despierta/minigames/ledger/ledger_game.dart';
import 'package:despierta/minigames/ledger/ledger_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/chapter2_fixture.dart';

String _text(GText g) => g.resolve(Gender.n).replaceAll('{nombre}', 'Alex');

Widget _phone(Widget child, {bool still = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(size: const Size(360, 640), disableAnimations: still),
    child: Scaffold(body: SizedBox(width: 360, height: 640, child: child)),
  ),
);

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
  _pageClear(tester);
}

Future<void> _tapScreen(WidgetTester tester) async {
  await tester.tapAt(const Offset(180, 300));
  await tester.pumpAndSettle();
  _pageClear(tester);
}

/// Dados: la página cambiada y el globo nunca se tapan (recorrido de pantallas, 10 dic 2026).
var _sawPageAndSpeech = false;
void _pageClear(WidgetTester tester) {
  final page = find.byKey(const ValueKey('dice-tampered-page'));
  final speech = find.byKey(const ValueKey('dice-speech'));
  if (page.evaluate().isEmpty || speech.evaluate().isEmpty) return;
  _sawPageAndSpeech = true;
  expect(tester.getRect(page).bottom, lessThanOrEqualTo(tester.getRect(speech).top + 0.5));
}

void main() {
  final ch = loadCh2Fixture();

  for (final still in [false, true]) {
    testWidgets('el libro de todos se juega entero a 360×640 (animaciones reducidas: $still)', (tester) async {
      _small(tester);
      var done = false;
      await tester.pumpWidget(
        _phone(
          LedgerView(spec: ch.minigames['ledger']! as LedgerSpec, text: _text, onComplete: () => done = true),
          still: still,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('—Mira si le alcanza.'), findsOneWidget);
      await _tapScreen(tester);
      await _tap(tester, 'ledger-reject'); // Equivocado: se vuelve a elegir.
      expect(find.byKey(const ValueKey('ledger-feedback')), findsOneWidget);
      await _tap(tester, 'ledger-record');
      expect(find.text('Rolando paga 10 a Mayra'), findsWidgets);
      await _tap(tester, 'ledger-record'); // Mercy no tiene 50.
      expect(find.byKey(const ValueKey('ledger-feedback')), findsOneWidget);
      await _tap(tester, 'ledger-reject');
      await _tapScreen(tester);
      await _tap(tester, 'ledger-record');
      expect(find.text('Mayra paga 20 a Alex'), findsWidgets);
      // Doble gasto: dos globos y tres opciones.
      expect(find.byKey(const ValueKey('ledger-bubble-a')), findsOneWidget);
      expect(find.byKey(const ValueKey('ledger-bubble-b')), findsOneWidget);
      await _tap(tester, 'ledger-both');
      expect(find.textContaining('para los dos'), findsOneWidget);
      await _tap(tester, 'ledger-option-1');
      expect(find.byKey(const ValueKey('mark-same')), findsNWidgets(2));
      expect(find.byKey(const ValueKey('mark-differ')), findsNWidgets(2));
      await _tapScreen(tester);
      await _tapScreen(tester);
      await _tap(tester, 'ledger-hint');
      expect(find.byKey(const ValueKey('ledger-hint-text')), findsOneWidget);
      await _tap(tester, 'ledger-finish');
      expect(done, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('minar con dados se juega entero a 360×640 (animaciones reducidas: $still)', (tester) async {
      _small(tester);
      var done = false;
      await tester.pumpWidget(
        _phone(
          DiceView(spec: ch.minigames['dice']! as DiceSpec, text: _text, onComplete: () => done = true),
          still: still,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('dice-rule')), findsOneWidget);
      await _tapScreen(tester);
      for (var i = 0; i < 3; i++) {
        await _tap(tester, 'dice-roll');
      }
      await _tap(tester, 'dice-check');
      expect(find.byKey(const ValueKey('dice-check-reward-ok')), findsOneWidget);
      await _tap(tester, 'dice-copy');
      expect(find.byKey(const ValueKey('dice-page-4')), findsOneWidget);
      expect(find.byKey(const ValueKey('dice-struck')), findsOneWidget);
      await _tapScreen(tester);
      for (var i = 0; i < 2; i++) {
        await _tap(tester, 'dice-roll');
      }
      await _tap(tester, 'dice-check');
      await _tap(tester, 'dice-check-reward-bad');
      expect(find.text('Desde la página 5, el premio es 25.'), findsOneWidget);
      await _tap(tester, 'dice-copy');
      expect(find.text('Mira el premio. ¿Qué dice la regla?'), findsOneWidget);
      await _tap(tester, 'dice-reject');
      expect(find.byKey(const ValueKey('dice-page-5-rejected')), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await _tap(tester, 'dice-roll');
      }
      expect(find.byKey(const ValueKey('dice-open-page')), findsOneWidget);
      await _tapScreen(tester); // la copian sin botón
      expect(find.byKey(const ValueKey('dice-page-5')), findsOneWidget);
      await _tapScreen(tester);
      final before = find.byWidgetPredicate((w) => w.key.toString().contains('seal-4-')).evaluate().single.widget.key;
      await _tap(tester, 'dice-tamper');
      final after = find.byWidgetPredicate((w) => w.key.toString().contains('seal-4-')).evaluate().single.widget.key;
      expect(after, isNot(before)); // El sello de la página 4 cambia.
      await _tapScreen(tester);
      await _tapScreen(tester);
      await _tap(tester, 'dice-predict-1');
      await _tap(tester, 'dice-schedule');
      expect(find.byKey(const ValueKey('dice-total-final')), findsOneWidget);
      expect(find.text('Páginas 9–12: 12,5'), findsOneWidget);
      expect(find.text('Páginas 13–16: 6,25'), findsOneWidget);
      expect(find.text('Nunca llega a 400'), findsOneWidget);
      expect(find.text('400'), findsNothing, reason: 'La barra no llega nunca');
      expect(find.text('Eso: nunca habrá más de 400.'), findsOneWidget);
      await _tapScreen(tester);
      await _tap(tester, 'dice-finish');
      expect(done, isTrue);
      expect(_sawPageAndSpeech, isTrue, reason: 'La página cambiada y un globo, a la vez');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Naranjita 1.1 a 360×640: Novedades, detalle, bloque y un bloque nuevo', (tester) async {
    _small(tester);
    final w = NaranjitaState(
      mnemonic: 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about',
      address: 'bcrt1qcr8te4kr609gcawutmrza0j4xv80jy8zmfp6l0',
      welcomed: true,
      version: '1.1',
      whatsNewPending: true,
      movements: [NaranjitaMovement(21000, confirmed: true, day: 1, clock: '1:55')],
    )..ensureChain(197);
    var calls = <String>[];
    Widget app() => NaranjitaApp(
      wallet: w,
      version: w.version,
      onStart: () {},
      onCopy: (_) {},
      whatsNew: 'Ver en qué bloque está cada movimiento.',
      onContinue: () => w.whatsNewPending = false,
      onTxDetails: () => calls.add('tx'),
      onViewBlock: () => calls.add('view'),
      onFindTx: () => calls.add('find'),
      guideFindTx: true,
      today: 2,
    );
    await tester.pumpWidget(_phone(StatefulBuilder(builder: (_, _) => app()), still: true));
    expect(find.text('Novedades de la versión 1.1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('naranjita-continue')));
    await tester.pumpWidget(_phone(app(), still: true));
    await tester.pumpAndSettle();
    final m = w.movements.single;
    expect(find.textContaining('En el bloque'), findsOneWidget);
    await _tap(tester, 'naranjita-movement-${m.height}');
    expect(find.byKey(const ValueKey('nj-confirmations-197')), findsOneWidget);
    expect(find.text('Ayer, 1:55'), findsOneWidget);
    final txid = (tester.widget(find.byKey(const ValueKey('nj-txid'))) as Text).data!;
    expect(txid.replaceAll(' ', ''), matches(RegExp(r'^[0-9a-f]{64}$')));
    await _tap(tester, 'nj-view-block');
    expect(find.text('196 bloques encima'), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-my-block')), findsOneWidget); // La vista bajó hasta él.
    await _tap(tester, 'nj-my-block');
    await _tap(tester, 'nj-my-tx');
    expect(calls, ['tx', 'view', 'find']);
    w.addBlocks(1);
    await tester.pumpWidget(_phone(app(), still: true));
    await tester.pumpAndSettle();
    expect(find.text('197 bloques encima'), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-my-block')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

// Abrir el canal del capítulo 4 (s4-abrir) como una persona (bug del 9 dic 2026: en Linux, la
// persona se quedó en "Abrir canal" con el importe vacío, "El canal tendrá 0 sats" y Abrir
// desactivado). La sugerencia del importe solo salía al empezar a escribir una cifra que encajara,
// y nada decía qué poner. Ahora "Todo: 10 000" se ve desde el principio y basta tocarlo; sin
// importe, "El canal tendrá —".

import 'package:despierta/engine/model.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'person_driver.dart';

void main() {
  testWidgets('s4-abrir: sin escribir nada, tocando Todo y Abrir', (tester) async {
    final c = await bootAt(tester, '04-the-lightning/s4-abrir');
    final e = c.engine;
    await until(tester, c, () => e.awaits(AwaitKind.openChannel));
    final w = e.naranjita!;
    expect(w.balance, 10000);
    await tapKey(tester, 'nj-open-channel');

    bool visible(String key) => find.byKey(ValueKey(key)).hitTestable().evaluate().isNotEmpty;
    ButtonStyleButton open() => tester.widget<ButtonStyleButton>(find.byKey(const ValueKey('nj-open-confirm')));

    // Recién abierta: sin importe, el canal "—" (no "0 sats"), y a la vista qué poner.
    expect(find.byKey(const ValueKey('nj-open-cap-none')), findsOneWidget);
    expect(find.text(UiStrings.sats(0)), findsNothing);
    expect(find.text(UiStrings.njOpenAmountHelp), findsOneWidget);
    expect(visible('nj-open-amount-suggest'), isTrue);
    expect(find.text(UiStrings.njOpenAll(UiStrings.groupThousands(10000))), findsOneWidget);
    expect(open().onPressed, isNull);

    // Toca "Todo: 10 000": el importe se escribe solo y el canal tendrá 9 800 (comisión normal).
    await tapKey(tester, 'nj-open-amount-suggest');
    expect(find.byKey(const ValueKey('nj-open-cap-9800')), findsOneWidget);
    expect(visible('nj-open-amount-suggest'), isFalse, reason: 'Ya está puesto');
    expect(open().onPressed, isNotNull);
    await tapKey(tester, 'nj-open-confirm');
    expect(w.channel, isNotNull);
    expect(w.channel!.capacity, 9800);
    expect(w.channel!.openFee, 200);
    expect(w.balance, 0);
    expect(e.awaits(AwaitKind.openChannel), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('s4-abrir: escribe otra cifra, la sugerencia sigue ahí y la corrige', (tester) async {
    final c = await bootAt(tester, '04-the-lightning/s4-abrir');
    final e = c.engine;
    await until(tester, c, () => e.awaits(AwaitKind.openChannel));
    await tapKey(tester, 'nj-open-channel');
    await tester.enterText(find.byKey(const ValueKey('nj-open-amount')), '9800');
    await wait(tester);
    expect(find.byKey(const ValueKey('nj-open-cap-9600')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-open-amount-suggest')).hitTestable(), findsOneWidget);
    await tapKey(tester, 'nj-open-amount-suggest');
    expect(find.byKey(const ValueKey('nj-open-cap-9800')), findsOneWidget);
    await tapKey(tester, 'nj-open-confirm');
    expect(e.naranjita!.channel?.capacity, 9800);
  });
  testWidgets('s4-abrir: escribe 9000, toca Abrir, ve por qué no, toca Todo y abre', (tester) async {
    final c = await bootAt(tester, '04-the-lightning/s4-abrir');
    final e = c.engine;
    await until(tester, c, () => e.awaits(AwaitKind.openChannel));
    await tapKey(tester, 'nj-open-channel');
    await tester.enterText(find.byKey(const ValueKey('nj-open-amount')), '9000');
    await wait(tester);
    final open = tester.widget<ButtonStyleButton>(find.byKey(const ValueKey('nj-open-confirm')));
    expect(open.onPressed, isNotNull, reason: 'Abrir sigue activo con otra cifra');
    await tapKey(tester, 'nj-open-confirm');
    expect(e.naranjita!.channel, isNull);
    // La explicación se ve: el `other_amount` del guion, como pensamiento.
    final why = e.text((e.pendingAwait!.data! as OpenChannelAwait).otherAmount!);
    debugPrint('WHY=$why thought=${has('thought-overlay')} flash=${e.flashThought}');
    expect(find.text(why).hitTestable(), findsOneWidget);
    await tapKey(tester, 'thought-overlay');
    await tapKey(tester, 'nj-open-amount-suggest');
    await tapKey(tester, 'nj-open-confirm');
    expect(e.naranjita!.channel?.capacity, 9800);
  });
}

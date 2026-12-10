// Bug (Linux, 2026-12-10): tocar en Mostrón un botón antes de que el guion lo pida no puede dejar
// la historia parada. Fiat enviado antes de pagar en TuZona y Confirmar y liberar antes de comprobar
// el banco: Mostrón no lo hace, avisa (`mo-not-yet`) y la historia sigue esperando lo suyo.

import 'package:despierta/bitcoin_apps/mostron/mostron_state.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'person_driver.dart';

void main() {
  setUpAll(loadTestFonts);

  testWidgets('Fiat enviado antes de pagar en TuZona: aviso y la compra sigue', (tester) async {
    final c = await bootAt(tester, '06-the-plaza/s3-pagar');
    final e = c.engine;
    await until(tester, c, () => e.awaits(AwaitKind.pay));
    expect(e.trade('tocororo')!.status, TradeStatus.active);
    await goHome(tester, c);
    await tapKey(tester, 'home-mostron');
    e.mostronGo('trade', 'tocororo');
    await wait(tester);
    await tapKey(tester, 'mo-fiat-sent');
    expect(has('mo-not-yet'), isTrue);
    expect(find.text(UiStrings.moFiatSentNotYet), findsOneWidget);
    expect(e.trade('tocororo')!.status, TradeStatus.active);
    expect(e.awaits(AwaitKind.pay), isTrue);
    expect(has('mo-fiat-sent'), isTrue, reason: 'El botón sigue ahí para cuando toque');
    await wait(tester, 3500);
  });

  testWidgets('Confirmar y liberar antes de comprobar el banco: aviso, no libera y la historia sigue', (tester) async {
    final c = await bootAt(tester, '06-the-plaza/s6-venta');
    final e = c.engine;
    await until(tester, c, () => e.awaits(AwaitKind.createOrder));
    if (!has('mo-fab')) await tapKey(tester, 'mo-tab-book');
    await tapKey(tester, 'mo-fab');
    await tapKey(tester, 'mo-publish');
    await until(tester, c, () => e.awaits(AwaitKind.lock));
    await tapKey(tester, 'mo-copy-invoice');
    await goHome(tester, c);
    await tapKey(tester, 'home-naranjita');
    await tapKey(tester, 'nj-send');
    await tapKey(tester, 'nj-send-ln');
    await tapKey(tester, 'nj-paste-continue');
    await tapKey(tester, 'nj-pay-confirm');
    final held = e.naranjita!.lightning.held;
    // Hasta que el guion pide abrir TuZona: el jugador, en la operación, libera sin mirar el banco.
    await until(tester, c, () => e.awaitedApp == 'tuzona');
    await goHome(tester, c);
    await tapKey(tester, 'home-mostron');
    e.mostronGo('trade', 'venta2');
    await wait(tester);
    expect(e.trade('venta2')!.status, TradeStatus.fiatSent);
    await tapKey(tester, 'mo-release');
    await tapKey(tester, 'mo-release-yes');
    expect(find.text(UiStrings.moReleaseNotYet), findsOneWidget);
    expect(e.trade('venta2')!.status, TradeStatus.fiatSent);
    expect(e.naranjita!.lightning.held, held);
    // "Volver" en la hoja no avisa.
    await wait(tester, 3500);
    await tapKey(tester, 'mo-release');
    await tapKey(tester, 'mo-release-back');
    expect(has('mo-not-yet'), isFalse);
    // La historia sigue: TuZona, el Historial y, ahora sí, liberar.
    await until(tester, c, () => e.awaits(AwaitKind.tuzonaMovements));
    await tapKey(tester, 'tuzona-service-0');
    await tapKey(tester, 'tuzona-history');
    await until(tester, c, () => e.awaits(AwaitKind.release));
    await tapKey(tester, 'mo-release');
    await tapKey(tester, 'mo-release-yes');
    expect(has('mo-not-yet'), isFalse);
    expect(e.trade('venta2')!.status, TradeStatus.success);
    await wait(tester, 2000);
  });
}

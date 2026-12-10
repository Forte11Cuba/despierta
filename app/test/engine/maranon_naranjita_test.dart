// Ida y vuelta por Lightning entre Naranjita y Marañón en juego libre (fallo del 10 dic 2026: de
// Marañón a Naranjita las fichas salían y los sats no llegaban).

import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Naranjita → Marañón y Marañón → Naranjita, fuera del guion', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final c = await GameController.load(store: MemorySaveStore(), start: '06-the-plaza/s1-manana');
    final e = c.engine;
    final w = e.naranjita!, m = e.maranon!;
    final mint = e.maranonMint!;
    expect(e.offline, isFalse);
    final ln0 = w.lightning.sendable, mr0 = m.balance(mint);
    final out0 = w.lightning.payments.length;

    // Naranjita → Marañón: Recibir › Lightning en Marañón, pagar la factura con Naranjita.
    e.openApp('maranon');
    final bill = e.maranonCreateBill(100)!;
    e.goBack();
    e.openApp('naranjita');
    expect(e.screenApp, 'naranjita');
    expect(e.naranjitaPayInvoice(bill), isNull);
    expect(m.balance(mint), mr0 + 100);
    expect(w.lightning.sendable, ln0 - 100);

    // Marañón → Naranjita: factura de Naranjita, pagada con fichas (melt), con la comisión.
    final inv = e.naranjitaCreateInvoice(60, 'Pasar a Naranjita')!;
    e.goBack();
    e.openApp('maranon');
    final p = e.maranonMeltPreview(inv.code)!;
    expect(p.$1, 60);
    final before = m.balance(mint);
    expect(e.maranonMelt(inv.code), isTrue);
    expect(m.balance(mint), before - 60 - p.$2, reason: 'Salen 60 más la comisión; el cambio vuelve en fichas');
    expect(w.lightning.sendable, ln0 - 100 + 60, reason: 'Los sats llegan a Naranjita');
    expect(w.lightning.find(inv.code)!.paid, isTrue);
    final last = w.lightning.payments.last;
    expect((last.sats, last.incoming), (60, true));
    expect(w.lightning.payments.length, out0 + 2, reason: 'Un pago enviado y uno recibido en el historial');
    // La misma factura no se cobra dos veces.
    expect(e.maranonMelt(inv.code), isFalse);
  });
}

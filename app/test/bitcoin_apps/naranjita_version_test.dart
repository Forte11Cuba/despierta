// Naranjita compara versiones como números, no como texto: "1.10" va después de "1.3" (auditoría
// de la librería, 9 dic 2026).

import 'package:despierta/bitcoin_apps/naranjita/naranjita_state.dart';
import 'package:despierta/engine/model.dart' show compareVersions;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('compareVersions: 1.10 es mayor que 1.3 y que 1.2', () {
    expect(compareVersions('1.10', '1.3'), 1);
    expect(compareVersions('1.10', '1.2'), 1);
    expect(compareVersions('1.0', '1.1'), -1);
    expect('1.10'.compareTo('1.3'), lessThan(0), reason: 'Como texto, el error que se corrige');
  });

  test('con la 1.10, recibir lleva número de orden (Lightning) y deriva otra dirección (1.2)', () {
    final w = NaranjitaState(version: '1.10');
    expect(w.receive(1000), isTrue, reason: 'Desde la 1.2, la dirección siguiente');
    expect(w.movements.last.seq, isNotNull, reason: 'Desde la 1.3, los movimientos llevan su orden');
    final old = NaranjitaState(version: '1.0');
    expect(old.receive(1000), isFalse);
    expect(old.movements.last.seq, isNull);
  });
}

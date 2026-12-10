// "La ruta": los tiempos comunes de la secuencia (route_motion.dart), que usa la tubería. La
// secuencia de la tubería se prueba en route_pipe_test.dart.

import 'package:despierta/minigames/route/route_motion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tiempos: 50 ms entre gota y gota y 0,7–0,9 s por tramo', () {
    for (final n in [3, 5, 6, 10, 11]) {
      final (:stagger, :travel) = routeHopTiming(n);
      final hop = (n - 1) * stagger + travel;
      expect(stagger, 50, reason: '$n gotas');
      expect(hop, inInclusiveRange(700, 900), reason: '$n gotas: ${hop}ms');
    }
    // Con muchas gotas, el chorrito se aprieta: el tramo no pasa de 0,9 s.
    final (:stagger, :travel) = routeHopTiming(40);
    expect(39 * stagger + travel, lessThanOrEqualTo(900));
  });
}

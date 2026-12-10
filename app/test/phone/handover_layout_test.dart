// Mini viñeta de entrega del trueque (prueba de la persona en Linux, 420×876): los objetos se veían
// muy pequeños y las manos muy grandes. Ahora los objetos mandan y las manos son algo menores; la
// del vecino entra por arriba y la del jugador por abajo, y los objetos no se salen ni se cruzan.

import 'package:despierta/phone/apps/barter_chat_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // El área del chat en un teléfono de 360×640 y en la ventana de Linux de 420×876.
  for (final size in [const Size(360, 530), const Size(420, 770)]) {
    test('entrega a ${size.width.toInt()}×${size.height.toInt()}', () {
      final l = HandoverLayout(size);
      final area = Offset.zero & size;
      // Objetos grandes: un tercio del ancho, más de lo que ocupa cualquier mano a lo ancho / 1,3.
      expect(l.item, greaterThanOrEqualTo(size.width * 0.3));
      expect(l.neighbor.width, lessThan(l.item * 1.3));
      expect(l.player.width, lessThan(l.item * 1.3));
      // La mano del vecino, pegada arriba; la del jugador sale por abajo.
      expect(l.neighbor.top, 0);
      expect(l.player.bottom, greaterThan(size.height));
      expect(l.player.top, greaterThan(size.height * 0.5));
      // Los objetos, siempre dentro de la viñeta y sin cruzarse (carriles separados).
      Rect box(Offset c) => Rect.fromCenter(center: c, width: l.item, height: l.item);
      for (var v = 0.0; v <= 1.0; v += 0.1) {
        final give = box(Offset.lerp(l.giveFrom, l.giveTo, v)!);
        final get = box(Offset.lerp(l.getFrom, l.getTo, v)!);
        for (final r in [give, get]) {
          expect(area.contains(r.topLeft) && area.contains(r.bottomRight - const Offset(1, 1)), isTrue, reason: '$r');
        }
        expect(give.left, greaterThanOrEqualTo(get.right - l.item * 0.1), reason: 'Los carriles no se cruzan');
      }
      // Al final, lo tuyo junto a su mano y lo suyo sobre tus dedos.
      expect(box(l.giveTo).top, lessThan(l.neighbor.bottom));
      expect(box(l.getTo).bottom, greaterThan(l.player.top));
    });
  }
}

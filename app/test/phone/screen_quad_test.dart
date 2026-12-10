import 'package:despierta/phone/screen_quad.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void expectNear(Offset a, Offset b) {
    expect((a - b).distance, lessThan(1e-6), reason: '$a ≠ $b');
  }

  void expectCorners(Size size, List<Offset> quad) {
    final m = quadTransform(size, quad);
    expectNear(projectPoint(m, Offset.zero), quad[0]);
    expectNear(projectPoint(m, Offset(size.width, 0)), quad[1]);
    expectNear(projectPoint(m, Offset(size.width, size.height)), quad[2]);
    expectNear(projectPoint(m, Offset(0, size.height)), quad[3]);
  }

  test('la homografía lleva las 4 esquinas del rectángulo a las del cuadrilátero', () {
    // Perspectiva de verdad (trapecio irregular).
    expectCorners(const Size(200, 360), const [Offset(40, 30), Offset(210, 52), Offset(200, 380), Offset(30, 350)]);
    // Paralelogramo (afín) y rectángulo (solo escala y traslación).
    expectCorners(const Size(100, 50), const [Offset(10, 10), Offset(110, 20), Offset(120, 70), Offset(20, 60)]);
    expectCorners(const Size(100, 50), const [Offset(5, 5), Offset(205, 5), Offset(205, 105), Offset(5, 105)]);
  });

  test('con perspectiva, el centro no cae en el centro del cuadrilátero sino en el cruce de diagonales', () {
    const q = [Offset(0, 0), Offset(100, 20), Offset(100, 80), Offset(0, 100)];
    final m = quadTransform(const Size(10, 10), q);
    final c = projectPoint(m, const Offset(5, 5));
    // Las diagonales (0,0)-(100,80) y (100,20)-(0,100) se cruzan en y = 0.8x y y = 100 - 0.8x.
    expectNear(c, const Offset(62.5, 50));
  });

  test('cornersFrom y quadSize', () {
    expect(cornersFrom([0, 0, 1, 0]), isNull);
    expect(cornersFrom(null), isNull);
    final q = cornersFrom([0, 0, 1, 0, 1, 1, 0, 1])!;
    expect(q, const [Offset(0, 0), Offset(1, 0), Offset(1, 1), Offset(0, 1)]);
    expect(quadSize(const [Offset(0, 0), Offset(4, 0), Offset(4, 2), Offset(0, 2)]), const Size(4, 2));
  });

  testWidgets('QuadScreen pinta el contenido deformado hasta las esquinas', (tester) async {
    const q = [Offset(40, 30), Offset(210, 52), Offset(200, 380), Offset(30, 350)];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            QuadScreen(
              corners: q,
              builder: (s) => SizedBox.fromSize(key: const ValueKey('content'), size: s),
            ),
          ],
        ),
      ),
    );
    final box = tester.renderObject<RenderBox>(find.byKey(const ValueKey('content')));
    final s = box.size;
    expect(s, quadSize(q));
    expectNear(box.localToGlobal(Offset.zero), q[0]);
    expect((box.localToGlobal(Offset(s.width, 0)) - q[1]).distance, lessThan(1e-3));
    expect((box.localToGlobal(Offset(s.width, s.height)) - q[2]).distance, lessThan(1e-3));
    expect((box.localToGlobal(Offset(0, s.height)) - q[3]).distance, lessThan(1e-3));
  });
}

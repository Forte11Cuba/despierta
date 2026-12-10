// Tiempos y curvas comunes de la secuencia de las gotas de "La ruta" (script.md §12.9, "Al pagar"):
// entre gota y gota, lo que tarda cada tramo, los pulsos de las casas. La secuencia de la tubería
// está en route_pipe.dart ([PipeMotion]). Dart puro.

import 'dart:math' as math;

/// Entre gota y gota que sale (como un chorrito).
const routeDropStagger = 50.0;

/// Lo más que tarda una gota en hacer su recorrido (deslizarse a la raya, correr y salir).
const routeCrossTime = Duration(milliseconds: 600);

/// Lo menos que tarda una gota (con muchas gotas, el chorrito es más largo y cada una, más rápida).
const routeCrossMin = 350.0;

/// Lo que dura un tramo entero, de la primera gota que sale a la última que llega (0,7–0,9 s).
const routeHopTime = Duration(milliseconds: 800);

/// Lo más que se alarga el chorrito de un tramo (con muchas gotas, se aprietan).
const routeStaggerSpan = 500.0;

/// Entre la llegada al intermediario (su pulso) y la salida de sus gotas por el siguiente tramo.
const routeHopGap = 120.0;

/// El pulso de una casa.
const routePulseTime = 260.0;

/// Lo que se alarga el viaje de una gota que choca y vuelve.
const routeBounceExtra = 220.0;

/// En qué parte del viaje choca la gota que rebota.
const routeBounceHit = 0.55;

/// Nivel `split`: espera antes de rellenarse, lo que tardan en rellenarse y en entrar a la vez.
const routeFillWait = 150.0;
const routeFillTime = 320.0;
const routeLandTime = 600.0;

/// Lo que tarda una fila en correrse un sitio cuando entran varias gotas a la vez.
const routeLandShift = 200.0;

/// Tiempos de un tramo con [n] gotas: entre gota y gota y lo que tarda cada una.
({double stagger, double travel}) routeHopTiming(int n) {
  final stagger = n <= 1 ? 0.0 : math.min(routeDropStagger, routeStaggerSpan / (n - 1));
  final travel = (routeHopTime.inMilliseconds - (n - 1) * stagger).clamp(
    routeCrossMin,
    routeCrossTime.inMilliseconds.toDouble(),
  );
  return (stagger: stagger, travel: travel);
}

/// Suave al empezar y al acabar (0..1 → 0..1).
double routeEase(double x) {
  final t = x.clamp(0.0, 1.0);
  return t < 0.5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;
}

/// 0 antes de [a], 1 después de [b], suave entre los dos.
double routeSmooth(double x, double a, double b) {
  if (b <= a) return x >= b ? 1 : 0;
  final t = ((x - a) / (b - a)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

/// El pulso de una casa: al llegarle gotas que va a pagar (`bounce: false`) o al no poder pasar.
class RoutePulse {
  const RoutePulse(this.house, this.at, {this.bounce = false});

  final String house;
  final double at;
  final bool bounce;

  @override
  String toString() => 'RoutePulse($house ${at.round()}${bounce ? ' rebote' : ''})';
}

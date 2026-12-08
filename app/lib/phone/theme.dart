import 'package:flutter/material.dart';

/// Colores del teléfono. Canon: lo fiat desaturado; el naranja, solo donde anuncia el cambio
/// (Faro, la luz, los glitches, los detalles del diagnóstico y las guías: el aro del icono que
/// espera el guion y el botón Atrás resaltado).
abstract final class DColors {
  static const orange = Color(0xFFF7931A);
  static const ink = Color(0xFF15171A);
  static const fiatBg = Color(0xFFE9EAEC);
  static const fiatSlate = Color(0xFF56616B);
  static const fiatText = Color(0xFF30363C);

  // TeVeoTodus: a juego con su logo (pájaro rojo, pico negro, fondo negro). Rojo, blanco y negro.
  static const tvtRed = Color(0xFFD0101B);
  static const tvtRedDark = Color(0xFF9E0B14);
  static const tvtBg = Color(0xFFFFF7F7); // Blanco rosado muy claro
  static const tvtPattern = Color(0xFFF7DCDD); // Dibujitos del fondo, rosa pálido
  static const tvtMine = Color(0xFFFFD9DB); // Burbuja propia, rosa claro
  static const tvtTheirs = Color(0xFFEDEDED); // Burbuja recibida, gris claro
  static const tvtText = Color(0xFF1A1A1A);
  static const tvtMuted = Color(0xFF7A7A7A);

  // TuZona: azules a juego con su logo (círculo azul con "TZ"). Parodia de la app bancaria.
  static const tzBlueDark = Color(0xFF0B4F9C);
  static const tzBlue = Color(0xFF1C74CF);
  static const tzBlueLight = Color(0xFF3A93E3);
  static const tzBg = Color(0xFFF3F5F8);
  static const tzText = Color(0xFF1E2A36);
  static const tzMuted = Color(0xFF6E7A86);
  static const tzLine = Color(0xFFDDE2E8);
  static const tzGreen = Color(0xFF2E9D5B);

  // Susurro: sobria y oscura.
  static const susBg = Color(0xFF101214);
  static const susBar = Color(0xFF181B1E);
  static const susBubble = Color(0xFF24282C);
  static const susText = Color(0xFFD6D9DC);
  static const susMuted = Color(0xFF7D848B);
}

/// Icono de batería según el nivel (0–100), como en Android.
IconData batteryIcon(int percent) => switch (percent) {
  <= 5 => Icons.battery_alert,
  <= 15 => Icons.battery_1_bar,
  <= 30 => Icons.battery_2_bar,
  <= 45 => Icons.battery_3_bar,
  <= 60 => Icons.battery_4_bar,
  <= 75 => Icons.battery_5_bar,
  <= 95 => Icons.battery_6_bar,
  _ => Icons.battery_full,
};

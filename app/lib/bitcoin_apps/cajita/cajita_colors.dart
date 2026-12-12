// Paleta B "Latón" de la pantallita y la placa de la cajita (specs/08-the-fortress.md §8.1).
//
// Fondo negro carbón frío, texto crema y acento dorado pálido (latón), como los contactos de la
// placa. El naranja de Bitcoin solo sale en el destello de arranque y en el punto del logo: así la
// cajita se distingue a la primera de Naranjita cuando salen juntas en pantalla.

import 'package:flutter/material.dart';

abstract final class CajitaColors {
  /// Fondo de la pantallita (negro frío, distinto del marrón de Naranjita).
  static const bg = Color(0xFF101214);

  /// Botón sin foco, caja de texto, tecla borrar y cajas de dirección resaltada.
  static const button = Color(0xFF1C1F22);

  /// Texto principal (crema).
  static const text = Color(0xFFEEE7D7);

  /// Texto secundario: títulos, números de palabra, huella y dirección no destacada.
  static const secondary = Color(0xFF9C978B);

  /// Apagado: letras imposibles del teclado y opciones desactivadas ("Avanzado").
  static const disabled = Color(0xFF45484C);

  /// Foco (relleno de la opción elegida): latón.
  static const focus = Color(0xFFE0C070);

  /// Tinta oscura sobre el relleno latón.
  static const focusInk = Color(0xFF15130D);

  /// Aceptar (✓) sin foco.
  static const ok = Color(0xFF8CCB7A);

  /// Rechazar (✗) y avisos irreversibles (con triángulo delante).
  static const error = Color(0xFFF07A6B);

  /// Punto naranja en el ojo de la llave del logo (solo al arrancar).
  static const logoDot = Color(0xFFF7931A);

  /// Destello de arranque (al 35 %, se funde en 0,4 s; sin destello con animaciones reducidas).
  static const bootFlash = Color(0xFFF37112);

  /// Placa física: negra mate, contactos dorados, botones metálicos y puerto USB-C.
  static const board = Color(0xFF17181A);
  static const contacts = Color(0xFFC9A24A);
  static const hwButton = Color(0xFFB8B2A6);
  static const usbC = Color(0xFF8E8A82);
}

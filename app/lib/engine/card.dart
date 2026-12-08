// Números de tarjeta de TuZona (script.md §2.3). Dart puro.
//
// Todas las tarjetas del juego son ficticias y **no pasan la verificación de Luhn**: así no
// pueden coincidir con una tarjeta real. Lo comprueba tools/lint-content en los guiones y un
// test en las del motor (lib/phone/ui_strings.dart).

/// Solo las cifras de [s] (sin espacios ni otros signos).
String cardDigits(String s) => s.replaceAll(RegExp(r'\D'), '');

/// True si la cadena de cifras pasa la verificación de Luhn.
bool luhnValid(String digits) {
  var total = 0;
  for (var k = 0; k < digits.length; k++) {
    var d = digits.codeUnitAt(digits.length - 1 - k) - 0x30;
    if (k.isOdd) {
      d *= 2;
      if (d > 9) d -= 9;
    }
    total += d;
  }
  return digits.isNotEmpty && total % 10 == 0;
}

/// Cifras agrupadas de 4 en 4: "1234 5678 9012 3456".
String formatCard(String digits) {
  final b = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && i % 4 == 0) b.write(' ');
    b.write(digits[i]);
  }
  return b.toString();
}

/// Solo los cuatro últimos dígitos, en corto: "•••• 3456".
String maskCardShort(String digits) => '•••• ${digits.length >= 4 ? digits.substring(digits.length - 4) : digits}';

// Lógica pura del minijuego 2: "La chapa" (specs/08-the-fortress.md §6).
//
// Se estampan las cuatro primeras letras de cada una de las 12 palabras (las de 3 letras, enteras)
// en orden y numeradas. El motor no deja golpear una letra equivocada (en acero no se borra).

/// Resultado de intentar estampar una letra con el punzón.
enum StampResult {
  /// Letra correcta, faltan más letras en esta palabra.
  letterOk,

  /// Palabra completada; pasa a la siguiente palabra de la misma página.
  wordDone,

  /// Se completó la última palabra de la página (4 o 8): hay que pasar de página en la cajita.
  needNextPage,

  /// Se completaron las 12 filas de la chapa.
  allDone,

  /// Letra equivocada: el punzón no golpea.
  wrongLetter,
}

class PlateGame {
  /// [maxLetters] == 0 significa palabras enteras (decisión actual de "La chapa").
  PlateGame(this.words, {this.maxLetters = 0})
    : assert(words.length == 12),
      stamped = List.filled(12, '');

  final List<String> words;
  final int maxLetters;

  /// Letras ya estampadas en cada fila (0..11), en mayúsculas.
  final List<String> stamped;

  /// Fila actual (0..11).
  int row = 0;

  /// Página actual de la cajita (0, 1 o 2 → filas 1-4, 5-8, 9-12).
  int page = 0;

  /// Esperando a que el jugador pase de página en la cajita tras las filas 4 u 8.
  bool awaitingNextPage = false;

  /// ¿Se estampó al menos un intento fallido (`golpe_tentado`)?
  bool hadWrongTap = false;

  bool get done => row >= words.length;

  /// Palabra objetivo de la fila [index] (entera si [maxLetters] <= 0, o truncada a [maxLetters]).
  String targetFor(int index) {
    final w = words[index].toUpperCase();
    return maxLetters <= 0 || w.length <= maxLetters ? w : w.substring(0, maxLetters);
  }

  /// ¿La palabra de la fila actual tiene solo 3 letras?
  bool get currentIsThreeLetter => !done && words[row].length == 3;

  /// Siguiente letra esperada en la fila actual (mayúscula), o null si terminó o espera página.
  String? get expectedLetter {
    if (done || awaitingNextPage) return null;
    final target = targetFor(row);
    final cur = stamped[row];
    if (cur.length >= target.length) return null;
    return target[cur.length];
  }

  /// Intenta golpear el punzón con [letter] (`A`..`Z`).
  StampResult stamp(String letter) {
    final expected = expectedLetter;
    if (expected == null) return StampResult.wrongLetter;
    if (letter.toUpperCase() != expected) {
      hadWrongTap = true;
      return StampResult.wrongLetter;
    }
    stamped[row] += expected;
    if (stamped[row].length < targetFor(row).length) {
      return StampResult.letterOk;
    }
    row++;
    if (row >= words.length) {
      return StampResult.allDone;
    }
    if (row == 4 || row == 8) {
      awaitingNextPage = true;
      return StampResult.needNextPage;
    }
    return StampResult.wordDone;
  }

  /// El jugador pasa de página en la cajita (tras la fila 4 o la 8).
  bool advancePage() {
    if (!awaitingNextPage) return false;
    page++;
    awaitingNextPage = false;
    return true;
  }
}

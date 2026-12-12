// Lógica pura del minijuego 4: "La subasta de la mempool" (specs/08-the-fortress.md §14).
//
// Ronda 1: el jugador escribe la página (8 líneas, 10 papelitos, meta 33).
// Ronda 2: el jugador elige cuánto ofrecer (1 = reintentar, 4 = ok, 10 = entra pero pagó de más).
// Ronda 3: subir la oferta de 1 a 4 (RBF: tacha el viejo y mete el nuevo).

import 'fortress_specs.dart';

class MempoolGame {
  MempoolGame(this.spec);

  final MempoolSpec spec;

  /// Ronda actual: 1 (escribir página), 2 (ofrecer), 3 (subir oferta), 4 (cierre).
  int round = 1;

  /// Ids de los papelitos elegidos en la página (Ronda 1).
  final Set<String> selectedIds = {};

  /// Papelito seleccionado para inspeccionar (muestra oferta por línea).
  String? inspectedId;

  /// Si ya se subió la oferta en la Ronda 3.
  bool bumped = false;

  int get usedLines => spec.slips.where((s) => selectedIds.contains(s.id)).fold(0, (a, s) => a + s.lines);
  int get totalOffer => spec.slips.where((s) => selectedIds.contains(s.id)).fold(0, (a, s) => a + s.offer);
  int get remainingLines => spec.lines - usedLines;

  bool get round1Solved => usedLines <= spec.lines && totalOffer >= spec.goal;

  /// Alterna el papelito [slipId] en la página. Devuelve `true` si se añadió o quitó; `false` si no cabe.
  bool toggleSlip(String slipId) {
    inspectedId = slipId;
    if (selectedIds.contains(slipId)) {
      selectedIds.remove(slipId);
      return true;
    }
    final slip = spec.slips.where((s) => s.id == slipId).firstOrNull;
    if (slip == null || slip.lines > remainingLines) return false;
    selectedIds.add(slipId);
    return true;
  }

  /// ¿Acaba de meter el papelito trampa de Yosvany (importe enorme, 1 por línea)?
  bool isYosvany(String slipId) => slipId == 'yosvany' && selectedIds.contains('yosvany');

  void advanceToRound2() {
    if (round == 1 && round1Solved) round = 2;
  }

  /// Elige una opción de la Ronda 2. Devuelve la opción elegida y avanza a Ronda 3 si no es `retry`.
  MempoolOfferOption? chooseRound2(int offer) {
    if (round != 2) return null;
    final opt = spec.round2Options.where((o) => o.offer == offer).firstOrNull;
    if (opt == null) return null;
    if (opt.result != 'retry') round = 3;
    return opt;
  }

  /// Sube la oferta del papelito de la Ronda 3 (RBF).
  void bumpOffer() {
    if (round != 3 || bumped) return;
    bumped = true;
  }

  void finishRound3() {
    if (round == 3 && bumped) round = 4;
  }
}

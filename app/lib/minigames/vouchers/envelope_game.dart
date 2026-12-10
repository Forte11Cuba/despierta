// "El sobre" (script.md §12.11.1, specs/05-the-blackout.md §17): la vista `envelope` de
// `type: vouchers`. La firma a ciegas con un sobre forrado de papel carbón y el cuaderno del
// banquero. No toca Marañón ni las fichas del jugador. Dart puro; la interfaz, en envelope_view.dart.
// Si se cierra la app a mitad, se retoma al principio.

import '../ledger/ledger_game.dart' show LedgerSay;
import 'vouchers_game.dart';

/// Las piezas que se pueden arrastrar (o tocar, y después tocar el destino).
enum EnvelopePiece { slip, envelope }

/// Un cobro en la ventanilla: lo que se lleva, el sello comparado y el cuaderno.
enum RedeemStage {
  /// Lo que se lleva está en el mostrador; espera un toque.
  waiting,

  /// El sello del banquero, superpuesto al del papelito.
  seal,

  /// El aviso del banquero (`labels.paid`, `spent` o `forged`), con el cuaderno ya mirado.
  result,
}

class EnvelopeGame {
  EnvelopeGame(this.spec, {this.vars = const {}}) {
    _skip();
  }

  final VouchersSpec spec;
  final Map<String, int> vars;

  int step = 0;

  /// El paso ya se hizo y salen sus `think`, de uno en uno.
  bool acted = false;
  int thought = 0;

  /// Lo que dice alguien (fallo de `ask`, `say` de `give`): un toque lo cierra.
  LedgerSay? feedback;
  bool _advanceAfterFeedback = false;

  /// La pieza elegida con el primer toque (alternativa a arrastrar).
  EnvelopePiece? selected;

  bool written = false;
  bool sealed = false;
  bool stamped = false;
  bool opened = false;

  /// El papelito ya está con [givenTo].
  String? givenTo;

  RedeemStage redeem = RedeemStage.waiting;

  /// Líneas apuntadas por el banquero en este juego (la del papelito, al cobrarlo).
  int bookLines = 0;

  /// La línea del papelito ya se marcó (al segundo intento).
  bool bookMarked = false;
  bool finished = false;

  VouchersStep? get current => step < spec.steps.length ? spec.steps[step] : null;

  void _skip() {
    while (current != null && current!.condition != null && !current!.condition!.eval(vars)) {
      step++;
    }
  }

  void _next() {
    step++;
    acted = false;
    thought = 0;
    selected = null;
    redeem = RedeemStage.waiting;
    _skip();
  }

  /// Tras la acción: sus `think`, o el paso siguiente.
  void _afterAction() {
    acted = true;
    thought = 0;
    if (current!.texts.isEmpty) _next();
  }

  /// El `think` que se ve ahora (tras la acción del paso), o null.
  int? get thoughtIndex {
    final s = current;
    if (s == null || !acted || s.texts.isEmpty) return null;
    return thought;
  }

  /// El paso espera que el jugador haga algo (no un toque cualquiera en la mesa).
  bool get waitsAction {
    final s = current;
    if (s == null || feedback != null || acted) return false;
    return switch (s.kind) {
      VouchersStepKind.write ||
      VouchersStepKind.seal ||
      VouchersStepKind.stamp ||
      VouchersStepKind.open ||
      VouchersStepKind.give ||
      VouchersStepKind.ask ||
      VouchersStepKind.finish => true,
      VouchersStepKind.redeem => redeem == RedeemStage.waiting,
      _ => false,
    };
  }

  /// La clave de `hints` del paso que espera.
  String? get hintKey => waitsAction ? current!.kind.name : null;

  /// Un toque en la mesa: cierra un globo, pasa un `think` o el cobro.
  void tap() {
    if (feedback != null) {
      feedback = null;
      if (_advanceAfterFeedback) {
        _advanceAfterFeedback = false;
        _next();
      }
      return;
    }
    final s = current;
    if (s == null) return;
    if (acted) {
      if (thought + 1 < s.texts.length) {
        thought++;
      } else {
        _next();
      }
      return;
    }
    switch (s.kind) {
      case VouchersStepKind.think || VouchersStepKind.say || VouchersStepKind.quote:
        _next();
      case VouchersStepKind.redeem when redeem == RedeemStage.seal:
        _redeemResult();
      case VouchersStepKind.redeem when redeem == RedeemStage.result:
        _afterAction();
      default:
        break;
    }
  }

  /// Tocar el papelito: escribir el secreto (`write`), elegirlo para el sobre o para dárselo a
  /// alguien, o el que llevan a la ventanilla (`redeem`).
  bool touchSlip() {
    final s = current;
    if (s == null || feedback != null || acted) return false;
    switch (s.kind) {
      case VouchersStepKind.write:
        written = true;
        _afterAction();
        return true;
      case VouchersStepKind.seal || VouchersStepKind.give:
        selected = selected == EnvelopePiece.slip ? null : EnvelopePiece.slip;
        return true;
      case VouchersStepKind.redeem when redeem == RedeemStage.waiting:
        redeem = RedeemStage.seal;
        return true;
      default:
        return false;
    }
  }

  /// Tocar el sobre: el destino del papelito (`seal`), elegirlo para la ventanilla (`stamp`) o
  /// abrirlo (`open`).
  bool touchEnvelope() {
    final s = current;
    if (s == null || feedback != null || acted) return false;
    switch (s.kind) {
      case VouchersStepKind.seal when selected == EnvelopePiece.slip:
        return dropSlipOnEnvelope();
      case VouchersStepKind.stamp:
        selected = selected == EnvelopePiece.envelope ? null : EnvelopePiece.envelope;
        return true;
      case VouchersStepKind.open:
        opened = true;
        _afterAction();
        return true;
      default:
        return false;
    }
  }

  /// Tocar la ventanilla: el destino del sobre (`stamp`).
  bool touchBooth() {
    if (current?.kind == VouchersStepKind.stamp && selected == EnvelopePiece.envelope && !acted) {
      return dropEnvelopeOnBooth();
    }
    return false;
  }

  /// Tocar las manos de [seat]: el destino del papelito (`give`).
  bool touchSeat(String seat) {
    if (current?.kind == VouchersStepKind.give && selected == EnvelopePiece.slip && !acted) {
      return dropSlipOnSeat(seat);
    }
    return false;
  }

  bool dropSlipOnEnvelope() {
    if (current?.kind != VouchersStepKind.seal || acted || feedback != null) return false;
    sealed = true;
    selected = null;
    _afterAction();
    return true;
  }

  bool dropEnvelopeOnBooth() {
    if (current?.kind != VouchersStepKind.stamp || acted || feedback != null) return false;
    stamped = true;
    selected = null;
    _afterAction();
    return true;
  }

  bool dropSlipOnSeat(String seat) {
    final s = current;
    if (s?.kind != VouchersStepKind.give || s!.to != seat || acted || feedback != null) return false;
    givenTo = seat;
    selected = null;
    if (s.say != null) {
      feedback = s.say;
      _advanceAfterFeedback = true;
    } else {
      _next();
    }
    return true;
  }

  /// Después de comparar el sello: el cuaderno (si el sello es suyo) y el aviso.
  void _redeemResult() {
    final s = current!;
    if (s.result == RedeemResult.paid) bookLines++;
    if (s.result == RedeemResult.spent) bookMarked = true;
    redeem = RedeemStage.result;
  }

  /// Elegir una opción de `ask`. Devuelve si era la buena.
  bool choose(int i) {
    final s = current;
    if (s?.kind != VouchersStepKind.ask || feedback != null) return false;
    if (s!.options[i].correct) {
      _next();
      return true;
    }
    feedback = s.wrong;
    return false;
  }

  void finish() {
    if (current?.kind == VouchersStepKind.finish) finished = true;
  }
}

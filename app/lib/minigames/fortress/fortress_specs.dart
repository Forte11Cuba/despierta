// Especificaciones tipadas de los 5 minijuegos del capítulo 8 ("Fortaleza", specs/08-the-fortress.md):
// - `HwSetupSpec` (`hw_setup`: "La cajita" fases `create` y `verify`)
// - `PlateSpec` (`plate`: "La chapa")
// - `SignSpec` (`sign`: "La firma")
// - `MempoolSpec` (`mempool`: "La subasta de la mempool")
// - `HwTemporalSpec` (`hw_temporal`: "Dos botones")
// Dart puro.

import '../../engine/model.dart' show GText, gtextOf;

GText _gt(Object? raw, [String fallback = '']) => gtextOf(raw) ?? GText.plain(fallback);

GText _sayText(Object? raw, [String fallback = '']) {
  if (raw is Map && raw.containsKey('text')) return _gt(raw['text'], fallback);
  return _gt(raw, fallback);
}

List<GText> _sayList(Object? raw) {
  if (raw is! List) return const [];
  return [for (final item in raw) _sayText(item)];
}

Map<String, String> _hints(Object? raw) {
  if (raw is! Map) return const {};
  return {for (final e in raw.entries) '${e.key}': '${e.value}'};
}

Map<String, int> _intMap(Object? raw) {
  if (raw is! Map) return const {};
  return {for (final e in raw.entries) '${e.key}': (e.value as num).toInt()};
}

/// Minijuego 1 (`type: hw_setup`): "La cajita" (fase `create` y fase `verify`).
class HwSetupSpec {
  const HwSetupSpec({
    required this.id,
    required this.phase,
    required this.guideSign,
    required this.guideName,
    this.wordsPerScreen = 4,
    this.verifyRounds = 4,
    this.verifyOptions = 6,
    this.passphraseMin = 8,
    this.passphraseMax = 16,
    this.shortError = 'Mínimo 8 letras.',
    this.inSeedError = 'Esa ya está en tu chapa. Inventa otra.',
    this.errorSet = const {},
    this.cableSay,
    this.passphraseOnSay,
    this.passphraseOnThink,
    this.advancedDisabledSay,
    this.newPromptSay,
    this.recoverWrongSay,
    this.wordsPromptSay,
    this.words24WrongSay,
    this.noticeScreenText,
    this.noticeBeforeSay,
    this.noticeTurnAwaySay,
    this.noticeThink,
    this.wordsExitWrongSay,
    this.phoneTapThink,
    this.phoneTapSet = const {},
    this.beforePlateSay,
    this.verifyMidAside,
    this.verifyWrongScreen,
    this.afterConfirmSays = const [],
    this.paperThink,
    this.readyScreenText,
    this.hints = const {},
  });

  final String id;
  final String phase; // 'create' | 'verify'
  final String guideSign;
  final String guideName;
  final int wordsPerScreen;
  final int verifyRounds;
  final int verifyOptions;
  final int passphraseMin;
  final int passphraseMax;
  final String shortError;
  final String inSeedError;
  final Map<String, int> errorSet;

  // Fase `create`.
  final GText? cableSay;
  final GText? passphraseOnSay;
  final GText? passphraseOnThink;
  final GText? advancedDisabledSay;
  final GText? newPromptSay;
  final GText? recoverWrongSay;
  final GText? wordsPromptSay;
  final GText? words24WrongSay;
  final String? noticeScreenText;
  final GText? noticeBeforeSay;
  final GText? noticeTurnAwaySay;
  final GText? noticeThink;
  final GText? wordsExitWrongSay;
  final GText? phoneTapThink;
  final Map<String, int> phoneTapSet;
  final GText? beforePlateSay;

  // Fase `verify`.
  final GText? verifyMidAside;
  final String? verifyWrongScreen;
  final List<GText> afterConfirmSays;
  final GText? paperThink;
  final String? readyScreenText;

  final Map<String, String> hints;

  factory HwSetupSpec.parse(String id, Map raw) {
    final guide = raw['guide'] as Map? ?? const {};
    final pp = raw['passphrase'] as Map? ?? const {};
    final steps = raw['steps'] as List? ?? const [];

    GText? cableSay, passphraseOnSay, passphraseOnThink;
    GText? advSay, newSay, recSay, wPromptSay, w24Say;
    String? noticeScreen;
    GText? noticeBefore, noticeTurn, noticeThink;
    GText? exitWrong, phoneTapThink;
    Map<String, int> phoneTapSet = const {};
    GText? beforePlateSay;
    GText? verifyMid;
    String? verifyWrong;
    List<GText> afterConfirm = const [];
    GText? paperThink;
    String? readyScreen;

    var sayIndex = 0;
    for (final s in steps) {
      if (s is! Map) continue;
      if (s.containsKey('say')) {
        final t = _sayText(s['say']);
        if (sayIndex == 0) {
          cableSay = t;
        } else if (sayIndex == 1) {
          passphraseOnSay = t;
        } else {
          beforePlateSay = t;
        }
        sayIndex++;
      } else if (s.containsKey('think')) {
        passphraseOnThink = _gt(s['think']);
      } else if (s['configure'] is Map) {
        final c = s['configure'] as Map;
        advSay = _sayText(c['advanced_disabled']);
        newSay = _sayText(c['new_prompt']);
        recSay = _sayText(c['recover_wrong']);
        wPromptSay = _sayText(c['words_prompt']);
        w24Say = _sayText(c['words_24_wrong']);
      } else if (s['notice'] is Map) {
        final n = s['notice'] as Map;
        noticeScreen = n['screen_text']?.toString();
        noticeBefore = _sayText(n['before']);
        noticeTurn = _sayText(n['turn_away']);
        noticeThink = _gt(n['think']);
      } else if (s['words'] is Map) {
        final w = s['words'] as Map;
        exitWrong = _sayText(w['exit_wrong']);
        phoneTapThink = _gt(w['phone_tap_think']);
        phoneTapSet = _intMap(w['phone_tap_set']);
      } else if (s['verify'] is Map) {
        final v = s['verify'] as Map;
        verifyMid = _sayText(v['mid_aside']);
        verifyWrong = v['wrong_screen']?.toString();
      } else if (s['passphrase_entry'] is Map) {
        final pe = s['passphrase_entry'] as Map;
        afterConfirm = _sayList(pe['after_confirm']);
        paperThink = _gt(pe['paper_think']);
      } else if (s['ready'] is Map) {
        final r = s['ready'] as Map;
        readyScreen = r['screen_text']?.toString();
      }
    }

    return HwSetupSpec(
      id: id,
      phase: '${raw['phase'] ?? 'create'}',
      guideSign: '${guide['sign'] ?? 'kiko'}',
      guideName: '${guide['name'] ?? 'Pedrito'}',
      wordsPerScreen: (raw['words_per_screen'] as num?)?.toInt() ?? 4,
      verifyRounds: (raw['verify_rounds'] as num?)?.toInt() ?? 4,
      verifyOptions: (raw['verify_options'] as num?)?.toInt() ?? 6,
      passphraseMin: (pp['min'] as num?)?.toInt() ?? 8,
      passphraseMax: (pp['max'] as num?)?.toInt() ?? 16,
      shortError: '${pp['short_error'] ?? 'Mínimo 8 letras.'}',
      inSeedError: '${pp['in_seed_error'] ?? 'Esa ya está en tu chapa. Inventa otra.'}',
      errorSet: _intMap(pp['error_set']),
      cableSay: cableSay,
      passphraseOnSay: passphraseOnSay,
      passphraseOnThink: passphraseOnThink,
      advancedDisabledSay: advSay,
      newPromptSay: newSay,
      recoverWrongSay: recSay,
      wordsPromptSay: wPromptSay,
      words24WrongSay: w24Say,
      noticeScreenText: noticeScreen,
      noticeBeforeSay: noticeBefore,
      noticeTurnAwaySay: noticeTurn,
      noticeThink: noticeThink,
      wordsExitWrongSay: exitWrong,
      phoneTapThink: phoneTapThink,
      phoneTapSet: phoneTapSet,
      beforePlateSay: beforePlateSay,
      verifyMidAside: verifyMid,
      verifyWrongScreen: verifyWrong,
      afterConfirmSays: afterConfirm,
      paperThink: paperThink,
      readyScreenText: readyScreen,
      hints: _hints(raw['hints']),
    );
  }
}

/// Minijuego 2 (`type: plate`): "La chapa".
class PlateSpec {
  const PlateSpec({
    required this.id,
    required this.guideSign,
    required this.guideName,
    this.background,
    this.letters = 0,
    this.fullWords = true,
    this.rows = 12,
    this.minimalRows = 3,
    this.intro = const [],
    this.wrongLetterThink,
    this.wrongLetterSet = const {},
    this.threeLetterThink,
    this.onRow = const {},
    this.done = const [],
    this.hints = const {},
  });

  final String id;
  final String guideSign;
  final String guideName;
  final String? background;
  final int letters;
  final bool fullWords;
  final int rows;
  final int minimalRows;
  final List<GText> intro;
  final GText? wrongLetterThink;
  final Map<String, int> wrongLetterSet;
  final GText? threeLetterThink;
  final Map<int, GText> onRow;
  final List<GText> done;
  final Map<String, String> hints;

  factory PlateSpec.parse(String id, Map raw) {
    final guide = raw['guide'] as Map? ?? const {};
    final wrong = raw['wrong_letter'] as Map? ?? const {};
    final three = raw['three_letter_word'] as Map? ?? const {};
    final onRowRaw = raw['on_row'] as Map? ?? const {};
    return PlateSpec(
      id: id,
      guideSign: '${guide['sign'] ?? 'kiko'}',
      guideName: '${guide['name'] ?? 'Pedrito'}',
      background: raw['background']?.toString(),
      letters: (raw['letters'] as num?)?.toInt() ?? 0,
      fullWords: (raw['full_words'] as bool?) ?? true,
      rows: (raw['rows'] as num?)?.toInt() ?? 12,
      minimalRows: (raw['minimal_rows'] as num?)?.toInt() ?? 3,
      intro: _sayList(raw['intro']),
      wrongLetterThink: wrong.containsKey('think') ? _gt(wrong['think']) : null,
      wrongLetterSet: _intMap(wrong['set']),
      threeLetterThink: three.containsKey('think') ? _gt(three['think']) : null,
      onRow: {
        for (final e in onRowRaw.entries) ?int.tryParse('${e.key}'): _sayText(e.value),
      },
      done: _sayList(raw['done']),
      hints: _hints(raw['hints']),
    );
  }
}

/// Minijuego 3 (`type: sign`): "La firma" (trampa del teléfono de pruebas + pago real de 1 000 sats).
class SignSpec {
  const SignSpec({
    required this.id,
    required this.guideSign,
    required this.guideName,
    this.trapFrom = 'Pedrito',
    this.trapAmount = 500,
    this.trapIntro = const [],
    this.trapAsk,
    this.trapSignWrong,
    this.trapSignWrongSet = const {},
    this.trapAfterReject = const [],
    this.txAmount = 1000,
    this.txFee = 'low',
    this.txFeePrompt,
    this.txFeeTooHigh,
    this.autoLockAside,
    this.checkAddressAside,
    this.changeAside,
    this.doneAside,
    this.hints = const {},
  });

  final String id;
  final String guideSign;
  final String guideName;
  final String trapFrom;
  final int trapAmount;
  final List<GText> trapIntro;
  final GText? trapAsk;
  final GText? trapSignWrong;
  final Map<String, int> trapSignWrongSet;
  final List<GText> trapAfterReject;
  final int txAmount;
  final String txFee;
  final GText? txFeePrompt;
  final GText? txFeeTooHigh;
  final GText? autoLockAside;
  final GText? checkAddressAside;
  final GText? changeAside;
  final GText? doneAside;
  final Map<String, String> hints;

  factory SignSpec.parse(String id, Map raw) {
    final guide = raw['guide'] as Map? ?? const {};
    final trap = raw['trap'] as Map? ?? const {};
    final tx = raw['tx'] as Map? ?? const {};
    return SignSpec(
      id: id,
      guideSign: '${guide['sign'] ?? 'kiko'}',
      guideName: '${guide['name'] ?? 'Pedrito'}',
      trapFrom: '${trap['from'] ?? 'Pedrito'}',
      trapAmount: (trap['amount'] as num?)?.toInt() ?? 500,
      trapIntro: _sayList(trap['intro']),
      trapAsk: trap.containsKey('ask') ? _sayText(trap['ask']) : null,
      trapSignWrong: trap.containsKey('sign_wrong') ? _sayText(trap['sign_wrong']) : null,
      trapSignWrongSet: _intMap(trap['sign_wrong_set']),
      trapAfterReject: _sayList(trap['after_reject']),
      txAmount: (tx['amount'] as num?)?.toInt() ?? 1000,
      txFee: '${tx['fee'] ?? 'low'}',
      txFeePrompt: tx.containsKey('fee_prompt') ? _sayText(tx['fee_prompt']) : null,
      txFeeTooHigh: tx.containsKey('fee_too_high') ? _sayText(tx['fee_too_high']) : null,
      autoLockAside: tx.containsKey('auto_lock_aside') ? _sayText(tx['auto_lock_aside']) : null,
      checkAddressAside: tx.containsKey('check_address_aside') ? _sayText(tx['check_address_aside']) : null,
      changeAside: tx.containsKey('change_aside') ? _sayText(tx['change_aside']) : null,
      doneAside: tx.containsKey('done_aside') ? _sayText(tx['done_aside']) : null,
      hints: _hints(raw['hints']),
    );
  }
}

/// Un papelito de la cola en "La subasta de la mempool".
class MempoolSlip {
  const MempoolSlip({
    required this.id,
    required this.who,
    required this.amount,
    required this.lines,
    required this.offer,
  });

  final String id;
  final String who;
  final int amount;
  final int lines;
  final int offer;

  /// Oferta por línea (redondeada para mostrar).
  double get perLine => offer / lines;
}

/// Una opción de oferta en la ronda 2 de "La subasta de la mempool".
class MempoolOfferOption {
  const MempoolOfferOption({required this.offer, required this.result, this.reply});

  final int offer;
  final String result; // 'retry' | 'ok' | 'overpay'
  final GText? reply;
}

/// Minijuego 4 (`type: mempool`): "La subasta de la mempool".
class MempoolSpec {
  const MempoolSpec({
    required this.id,
    required this.guideSign,
    required this.guideName,
    this.background,
    this.lines = 8,
    this.goal = 33,
    this.leftOut = 'Rolando',
    this.round1Intro = const [],
    this.slips = const [],
    this.yosvanyTrap,
    this.round1Done,
    this.round2Prompt,
    this.round2Options = const [],
    this.round3StartOffer = 1,
    this.round3BumpTo = 4,
    this.round3AfterBump,
    this.round3ZeroQuestion,
    this.round3ZeroAnswer,
    this.closing = const [],
    this.hints = const {},
  });

  final String id;
  final String guideSign;
  final String guideName;
  final String? background;
  final int lines;
  final int goal;
  final String leftOut;
  final List<GText> round1Intro;
  final List<MempoolSlip> slips;
  final GText? yosvanyTrap;
  final GText? round1Done;
  final GText? round2Prompt;
  final List<MempoolOfferOption> round2Options;
  final int round3StartOffer;
  final int round3BumpTo;
  final GText? round3AfterBump;
  final GText? round3ZeroQuestion;
  final GText? round3ZeroAnswer;
  final List<GText> closing;
  final Map<String, String> hints;

  factory MempoolSpec.parse(String id, Map raw) {
    final guide = raw['guide'] as Map? ?? const {};
    final r2 = raw['round2'] as Map? ?? const {};
    final r3 = raw['round3'] as Map? ?? const {};
    return MempoolSpec(
      id: id,
      guideSign: '${guide['sign'] ?? 'mayra'}',
      guideName: '${guide['name'] ?? 'Mayra'}',
      background: raw['background']?.toString(),
      lines: (raw['lines'] as num?)?.toInt() ?? 8,
      goal: (raw['goal'] as num?)?.toInt() ?? 33,
      leftOut: '${raw['left_out'] ?? 'Rolando'}',
      round1Intro: _sayList(raw['round1_intro']),
      slips: [
        for (final s in (raw['slips'] as List? ?? const []))
          if (s is Map)
            MempoolSlip(
              id: '${s['id']}',
              who: '${s['who']}',
              amount: (s['amount'] as num).toInt(),
              lines: (s['lines'] as num).toInt(),
              offer: (s['offer'] as num).toInt(),
            ),
      ],
      yosvanyTrap: raw.containsKey('yosvany_trap') ? _sayText(raw['yosvany_trap']) : null,
      round1Done: raw.containsKey('round1_done') ? _sayText(raw['round1_done']) : null,
      round2Prompt: r2.containsKey('prompt') ? _sayText(r2['prompt']) : null,
      round2Options: [
        for (final o in (r2['your_offer_options'] as List? ?? const []))
          if (o is Map)
            MempoolOfferOption(
              offer: (o['offer'] as num).toInt(),
              result: '${o['result']}',
              reply: o.containsKey('reply') ? _sayText(o['reply']) : null,
            ),
      ],
      round3StartOffer: (r3['start_offer'] as num?)?.toInt() ?? 1,
      round3BumpTo: (r3['bump_to'] as num?)?.toInt() ?? 4,
      round3AfterBump: r3.containsKey('after_bump') ? _sayText(r3['after_bump']) : null,
      round3ZeroQuestion: r3.containsKey('zero_question') ? _sayText(r3['zero_question']) : null,
      round3ZeroAnswer: r3.containsKey('zero_answer') ? _sayText(r3['zero_answer']) : null,
      closing: _sayList(raw['closing']),
      hints: _hints(raw['hints']),
    );
  }
}

/// Minijuego 5 del cap. 8 y Minijuego 2 del cap. 9 (`type: hw_temporal`): "Dos botones" y "La chapa entera".
class HwTemporalSpec {
  const HwTemporalSpec({
    required this.id,
    this.byHand = 1,
    this.ellipsis = 'Cinco minutos después.',
    this.numberOptionThink,
    this.wrongWordScreen = 'Esa no es la de la fila 1. Mira la chapa.',
    this.afterWord1Think,
    this.mismatchNaranjita = 'Esta no es tu Cajita. 0 sats. ¿Escribiste bien la contraseña extra?',
    this.mismatchThink,
    this.mismatchSet = const {},
    this.paperThink,
    this.readyNaranjita = 'Es tu Cajita.',
    this.doneThink,
    this.guideSign,
    this.guideName,
    this.input = 'buttons',
    this.introStored = const [],
    this.introTemporary = const [],
    this.verifiedAside = const [],
    this.memoryRounds = 0,
    this.minimalMemoryRounds = 0,
    this.memoryIntro,
    this.memoryPrompt,
    this.memoryDone,
    this.hints = const {},
  });

  final String id;
  final int byHand;
  final String ellipsis;
  final GText? numberOptionThink;
  final String wrongWordScreen;
  final GText? afterWord1Think;
  final String mismatchNaranjita;
  final GText? mismatchThink;
  final Map<String, int> mismatchSet;
  final GText? paperThink;
  final String readyNaranjita;
  final GText? doneThink;

  // Ampliación capítulo 9 ("La chapa entera", spec 09 §6).
  final String? guideSign;
  final String? guideName;
  final String input; // 'buttons' | 'touch'
  final List<GText> introStored;
  final List<GText> introTemporary;
  final List<GText> verifiedAside;
  final int memoryRounds;
  final int minimalMemoryRounds;
  final GText? memoryIntro;
  final GText? memoryPrompt;
  final GText? memoryDone;

  final Map<String, String> hints;

  factory HwTemporalSpec.parse(String id, Map raw) {
    final pp = raw['passphrase'] as Map? ?? const {};
    final guide = raw['guide'] as Map?;
    return HwTemporalSpec(
      id: id,
      byHand: (raw['by_hand'] as num?)?.toInt() ?? 1,
      ellipsis: '${raw['ellipsis'] ?? 'Cinco minutos después.'}',
      numberOptionThink: raw.containsKey('number_option_think') ? _gt(raw['number_option_think']) : null,
      wrongWordScreen: '${raw['wrong_word_screen'] ?? 'Esa no es la de la fila 1. Mira la chapa.'}',
      afterWord1Think: raw.containsKey('after_word_1_think') ? _gt(raw['after_word_1_think']) : null,
      mismatchNaranjita: '${pp['mismatch_naranjita'] ?? 'Esta no es tu Cajita. 0 sats. ¿Escribiste bien la contraseña extra?'}',
      mismatchThink: pp.containsKey('mismatch_think') ? _gt(pp['mismatch_think']) : null,
      mismatchSet: _intMap(pp['mismatch_set']),
      paperThink: pp.containsKey('paper_think') ? _gt(pp['paper_think']) : null,
      readyNaranjita: '${raw['ready_naranjita'] ?? 'Es tu Cajita.'}',
      doneThink: raw.containsKey('done_think') ? _gt(raw['done_think']) : null,
      guideSign: guide?['sign']?.toString(),
      guideName: guide?['name']?.toString(),
      input: '${raw['input'] ?? 'buttons'}',
      introStored: _sayList(raw['intro_stored']),
      introTemporary: _sayList(raw['intro_temporary']),
      verifiedAside: _sayList(raw['verified_aside']),
      memoryRounds: (raw['memory_rounds'] as num?)?.toInt() ?? 0,
      minimalMemoryRounds: (raw['minimal_memory_rounds'] as num?)?.toInt() ?? 0,
      memoryIntro: raw.containsKey('memory_intro') ? _sayText(raw['memory_intro']) : null,
      memoryPrompt: raw.containsKey('memory_prompt') ? _gt(raw['memory_prompt']) : null,
      memoryDone: raw.containsKey('memory_done') ? _sayText(raw['memory_done']) : null,
      hints: _hints(raw['hints']),
    );
  }
}

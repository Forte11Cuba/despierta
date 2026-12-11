// Capítulo 5 en el motor ("Apagón"): continuidad desde el capítulo 4 (Naranjita 1.3 con 9 800
// en el canal), sin datos (mensajes "sin enviar" que salen solos al volver), Marañón (añadir la
// mint, cargar 2 500 pagando con Naranjita, pasar 500 a Naranjita: 498 + 2) y las cifras finales:
// 7 798 en Naranjita y 500 en fichas. También el capítulo suelto (fallback 1.3 con canal), el token
// falso de los vales y guardar a mitad.

import 'dart:convert';
import 'dart:io';

import 'package:despierta/bitcoin_apps/maranon/maranon_state.dart';
import 'package:despierta/engine/debug_start.dart';
import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/minigames/blackout/blackout_game.dart';
import 'package:despierta/minigames/vouchers/envelope_game.dart';
import 'package:despierta/minigames/vouchers/vouchers_game.dart';
import 'package:flutter_test/flutter_test.dart';

import 'chapter1_test.dart' show loadChapter1;
import 'chapter2_test.dart' show loadChapter2;
import 'chapter3_test.dart' show chapter2End, loadChapter3, playChapter3;
import 'chapter4_test.dart' show chapter4Step, loadChapter4;
import '../fixtures/sites.dart';

Chapter loadChapter5() {
  final characters = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
  return parseChapter(
    File('assets/content/chapters/05-the-blackout/script.yaml').readAsStringSync(),
    speakers: characters.keys.toSet(),
    folder: '05-the-blackout',
    sites: contentSites,
  );
}

/// Juega un minijuego del capítulo 5 por su lógica, como lo haría el jugador, y lo cierra.
void _playMaranonMinigame(StoryEngine e) {
  final mg = e.minigame;
  final m = e.maranon!;
  if (mg is BlackoutSpec) {
    final g = BlackoutGame(mg, tokens: e.blackoutTokens(mg), paper: m.paper);
    var guard = 0;
    while (!g.finished && guard++ < 500) {
      if (g.talk.isNotEmpty || g.reply != null) {
        g.tap();
        continue;
      }
      final s = g.current;
      if (s == null) {
        // Toca la siguiente parada obligatoria (Yunior primero) en el centro de su zona.
        final next = mg.required.firstWhere((id) => !g.done.contains(id));
        final spot = mg.spots.firstWhere((x) => x.id == next);
        g.touch(spot.rect[0] + spot.rect[2] / 2, spot.rect[1] + spot.rect[3] / 2);
        continue;
      }
      switch (s.kind) {
        case BlackoutStepKind.pay:
          if (g.payPhase == PayPhase.phone) {
            g.pass();
          } else {
            g.tap();
          }
        case BlackoutStepKind.choice:
          g.choose(0);
        default:
          g.tap();
      }
    }
    expect(g.finished, isTrue);
    e.completeMaranonMinigame(g.tokens, g.paper);
  } else if (mg is VouchersSpec && mg.view == 'envelope') {
    final before = (List.of(m.of(mg.mint)), Set.of(m.paper));
    final g = playEnvelope(mg, vars: e.state.vars);
    expect(g.bookLines, 1);
    expect(g.bookMarked, isTrue);
    e.completeMinigame();
    expect(m.of(mg.mint), before.$1, reason: 'El sobre no toca las fichas');
    expect(m.paper, before.$2);
  } else if (mg is VouchersSpec) {
    final mr = e.chapter.maranon!;
    final g = VouchersGame(
      mg,
      tokens: m.of(mg.mint),
      paper: m.paper,
      vars: e.state.vars,
      voucherTokens: {for (final v in mr.vouchers) v.id: v.tokens},
    );
    var guard = 0;
    while (!g.finished && guard++ < 500) {
      final s = g.current!;
      if (g.feedback != null) {
        g.tap();
      } else if (s.kind == VouchersStepKind.scan) {
        g.touchVoucher(s.voucher!);
        g.scanDone();
        g.tap();
      } else if (s.kind == VouchersStepKind.ask || s.kind == VouchersStepKind.keep) {
        g.choose(s.options.indexWhere((o) => o.correct));
      } else if (s.kind == VouchersStepKind.choice) {
        g.choose(0);
      } else if (s.kind == VouchersStepKind.finish) {
        g.finish();
      } else {
        g.tap();
      }
    }
    expect(g.finished, isTrue);
    e.completeMaranonMinigame(g.tokens, g.paper);
  }
}

/// "El sobre" jugado por su lógica: cada acción con dos toques (pieza y destino), y en cada `ask`
/// primero la mala.
EnvelopeGame playEnvelope(VouchersSpec spec, {Map<String, int> vars = const {}}) {
  final g = EnvelopeGame(spec, vars: vars);
  final wrong = <int>{};
  var guard = 0;
  while (!g.finished && guard++ < 500) {
    final s = g.current!;
    if (g.feedback != null || g.acted) {
      g.tap();
      continue;
    }
    switch (s.kind) {
      case VouchersStepKind.write:
        expect(g.touchSlip(), isTrue);
      case VouchersStepKind.seal:
        g.touchSlip();
        expect(g.touchEnvelope(), isTrue);
      case VouchersStepKind.stamp:
        g.touchEnvelope();
        expect(g.touchBooth(), isTrue);
      case VouchersStepKind.open:
        expect(g.touchEnvelope(), isTrue);
      case VouchersStepKind.give:
        g.touchSlip();
        expect(g.touchSeat(s.to!), isTrue);
      case VouchersStepKind.redeem:
        if (g.redeem == RedeemStage.waiting) {
          g.touchSlip();
        } else {
          g.tap();
        }
      case VouchersStepKind.ask:
        final good = s.options.indexWhere((o) => o.correct);
        if (wrong.add(g.step)) {
          expect(g.choose(good == 0 ? 1 : 0), isFalse);
          expect(g.feedback, isNotNull);
        } else {
          expect(g.choose(good), isTrue);
        }
      case VouchersStepKind.finish:
        g.finish();
      default:
        g.tap();
    }
  }
  expect(g.finished, isTrue);
  expect((g.written, g.sealed, g.stamped, g.opened), (true, true, true, true));
  return g;
}

/// Un toque del capítulo 5 por el motor (sin interfaz).
void chapter5Step(StoryEngine e) {
  final mg = e.minigame;
  if (mg is BlackoutSpec || mg is VouchersSpec) {
    _playMaranonMinigame(e);
    return;
  }
  final a = e.pendingAwait;
  final w = e.naranjita;
  switch (a?.kind) {
    case AwaitKind.install:
      while (e.screenApp != 'home') {
        e.goBack();
      }
      e.openApp('apklisto');
      e.install(a!.value!);
      e.installDone();
    case AwaitKind.app when a!.value == 'maranon':
      while (e.screenApp != 'home') {
        e.goBack();
      }
      e.openApp('maranon');
      if (e.maranon!.mints.isEmpty) e.maranonAddMintTap();
    case AwaitKind.addMint:
      expect(e.openMintLink(a!.value!), isTrue);
      e.maranonAddMint(a.value!);
    case AwaitKind.mintTokens:
      final spec = a!.data as MintTokensAwait;
      final code = e.maranonCreateBill(spec.amount);
      e.maranonCopyBill(code!);
    case AwaitKind.tryPay:
      e.naranjitaTryPay();
    case AwaitKind.pasteInvoice:
      e.naranjitaPasteInvoice(e.clipboard!);
    case AwaitKind.meltQuote:
      e.maranonMeltQuote((a!.data as MeltAwait).amount);
    case AwaitKind.melt:
      expect(e.maranonMelt(e.clipboard!), isTrue);
    default:
      chapter4Step(e);
  }
  expect(w, same(e.naranjita));
}

void main() {
  test('continúa del capítulo 4 y se juega entero: 7 798 en Naranjita y 500 en fichas', () {
    final ch3 = loadChapter3(), ch4 = loadChapter4(), ch5 = loadChapter5();
    final e3 = StoryEngine(chapter: ch3, state: GameState.continueFrom(chapter2End(), ch3, ch3))..start();
    playChapter3(e3);
    final e4 = StoryEngine(chapter: ch4, state: GameState.continueFrom(e3.state, ch3, ch4))..start();
    for (var i = 0; i < 3000 && e4.phase == Phase.story; i++) {
      chapter4Step(e4);
    }
    final e = StoryEngine(chapter: ch5, state: GameState.continueFrom(e4.state, ch4, ch5))..start();
    final w = e.naranjita!;
    expect(w.lightning.sendable, 9800);
    expect(e.offline, isFalse);

    var sawOffline = false, sawPending = false, sawSent = false;
    for (var i = 0; i < 3000 && e.phase == Phase.story; i++) {
      chapter5Step(e);
      if (e.offline) sawOffline = true;
      final mine = e.state.phone.chats.expand((c) => c.messages).where((m) => m.speaker == 'player').toList();
      if (mine.any((m) => m.pending)) sawPending = true;
      if (sawPending && !mine.any((m) => m.pending) && !e.offline) sawSent = true;
      if (e.scene.id == 's2-maranon' && e.maranon?.balance('la-esquina') == 2500) {
        expect(w.lightning.sendable, 7300);
      }
    }
    expect(e.phase, isNot(Phase.story));
    expect(sawOffline, isTrue);
    expect(sawPending, isTrue, reason: 'Aviso a Mercy sin datos (rama c1 → w1)');
    expect(sawSent, isTrue, reason: 'Al volver los datos, sale solo');
    expect(w.lightning.sendable, 7798);
    expect(w.lightning.receivable, 2002);
    expect(w.balance, 0);
    final m = e.maranon!;
    expect(m.balance('la-esquina'), 500);
    expect(m.paper, isEmpty, reason: 'El vale de Mercy se canjeó');
    expect(e.state.vars['aviso_mercy'], 1);
  });

  test('suelto: Naranjita 1.3 con un canal de 9 800 confirmado y 0 en la cadena', () {
    final ch5 = loadChapter5();
    final e = StoryEngine(chapter: ch5, state: GameState.start(ch5))..start();
    final w = e.naranjita!;
    expect(w.version, '1.3');
    expect(w.channel!.capacity, 9800);
    expect(w.channel!.pending, isFalse);
    expect(w.lightning.sendable, 9800);
    expect(w.balance, 0);
    expect(w.verified, isTrue);
  });

  test('el QR de los vales: un token cashuB falso, siempre el mismo, con la mint .kvola', () {
    final a = fakeCashuToken('vale-yunior', 'https://mint.laesquina.kvola', 500);
    expect(a, startsWith('cashuB'));
    expect(a, fakeCashuToken('vale-yunior', 'https://mint.laesquina.kvola', 500));
    expect(a, isNot(fakeCashuToken('vale-vuelto', 'https://mint.laesquina.kvola', 500)));
    final bytes = base64Url.decode(base64Url.normalize(a.substring(6)));
    expect(utf8.decode(bytes, allowMalformed: true), contains('mint.laesquina.kvola'));
    expect(bytes.first, 0xa3, reason: 'Un mapa CBOR de tres claves (m, u, t), como un token V4');
  });

  test('fichas: exactas, o la suma más pequeña que pasa (sin datos no se parten)', () {
    // Las de la carga de 2 500 (las que daría ElCaju): el carbón (1 000) no sale exacto.
    final m = MaranonState()..add('x', [2048, 256, 128, 64, 4]);
    expect(powersOfTwo(2500), [2048, 256, 128, 64, 4]);
    expect(m.exact('x', 1000), isNull);
    expect(m.smallestOver('x', 1000), 2048);
    expect(m.suggest('x', 1000), [2048]);
    // Se da la de 2 048 y Yunior devuelve 512 + 32 + 4 (y el vale): el café (500) tampoco sale.
    m
      ..take('x', [2048])
      ..add('x', [512, 32, 4]);
    expect(m.exact('x', 500), isNull);
    expect(m.smallestOver('x', 500), 512);
    expect(m.suggest('x', 500), [512]);
    // Con fichas que suman justo, las exactas.
    expect(m.suggest('x', 36), [32, 4]);
    expect(m.suggest('x', 5000), isNull);
    m
      ..take('x', [512])
      ..add('x', [8, 4]);
    expect(m.balance('x'), 500);
    final back = MaranonState.fromJson(jsonDecode(jsonEncode(m.toJson())) as Map);
    expect(back.balance('x'), 500);
  });

  test('sin datos: try_pay; Apklisto no instala; guardar y cargar conserva el estado', () {
    final ch5 = loadChapter5();
    final e = StoryEngine(chapter: ch5, state: GameState.start(ch5))..start();
    for (var i = 0; i < 300 && !e.awaits(AwaitKind.tryPay); i++) {
      chapter5Step(e);
    }
    expect(e.offline, isTrue);
    final saved = GameState.fromJson(jsonDecode(jsonEncode(e.state.toJson())) as Map<String, Object?>, ch5)!;
    expect(saved.offline, isTrue);
    e.naranjitaTryPay();
    expect(e.awaits(AwaitKind.tryPay), isFalse);
  });

  test('"La cuadra" con fichas de antes (partida guardada): empieza con las de la carga, no se atasca', () {
    final chapters = [loadChapter1(), loadChapter2(), loadChapter3(), loadChapter4(), loadChapter5()];
    final ch5 = chapters.last;
    final st = debugStateAt(chapters, ch5, 's3-cuadra')!;
    final e = StoryEngine(chapter: ch5, state: st)..start();
    final mg = e.minigame! as BlackoutSpec;
    expect(e.blackoutTokens(mg), [2048, 256, 128, 64, 4]);
    expect(BlackoutGame.fits(mg, [2048, 256, 128, 64, 4]), isTrue);
    // Las de antes del cambio (2 500 en otras fichas): sin la de 2 048 no sale el carbón.
    st.maranon!.tokens['la-esquina'] = [1024, 1024, 256, 128, 64, 4];
    expect(BlackoutGame.fits(mg, st.maranon!.of('la-esquina')), isFalse);
    final fixed = e.blackoutTokens(mg);
    expect(fixed, [2048, 256, 128, 64, 4]);
    _playMaranonMinigame(e);
    expect(e.maranon!.of('la-esquina'), [256, 128, 64, 4, 32, 4, 8, 4]);
    expect(e.maranon!.paper, {'vale-vuelto'});
  });

  test('START en mitad del capítulo 5: fichas, vales, datos y canal como los habría dejado el jugador', () {
    final chapters = [loadChapter1(), loadChapter2(), loadChapter3(), loadChapter4(), loadChapter5()];
    final ch5 = chapters.last;
    final cuadra = debugStateAt(chapters, ch5, 's3-cuadra')!;
    expect(cuadra.maranon!.balance('la-esquina'), 2500);
    expect(cuadra.offline, isTrue);
    expect(cuadra.naranjita!.lightning.sendable, 7300);
    final pasar = debugStateAt(chapters, ch5, 's4-pasar')!;
    expect(pasar.maranon!.balance('la-esquina'), 1000);
    expect(pasar.maranon!.paper, isEmpty);
    expect(pasar.offline, isFalse);
  });

  test('El sobre: la vista envelope del guion y su recorrido', () {
    final ch = loadChapter5();
    final spec = ch.minigames['sobre'] as VouchersSpec;
    expect(spec.view, 'envelope');
    expect(spec.amount, 512);
    expect(spec.kit.keys.toSet(), {'slip', 'envelope', 'stamp', 'book', 'booth', 'photo'});
    expect(spec.labels.keys, containsAll(['paid', 'spent', 'forged', 'finish']));
    final redeems = spec.steps.where((s) => s.kind == VouchersStepKind.redeem).toList();
    expect(redeems.map((r) => r.result), [RedeemResult.paid, RedeemResult.spent, RedeemResult.forged]);
    expect(redeems[1].photo && redeems[2].forged, isTrue);
    final seal = spec.steps.firstWhere((s) => s.kind == VouchersStepKind.seal);
    expect(seal.texts, hasLength(1), reason: 'Un solo pensamiento, entero');
    expect(spec.steps.firstWhere((s) => s.kind == VouchersStepKind.open).texts, hasLength(2));
    // Arrastrar o tocar fuera de turno no hace nada.
    final g = EnvelopeGame(spec);
    expect(g.touchBooth(), isFalse);
    expect(g.touchSeat('yunior'), isFalse);
    playEnvelope(spec);
  });
}

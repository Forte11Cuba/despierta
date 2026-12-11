// Naranjita 1.1 en el motor (specs/02-everyones-ledger.md §7, script.md §2.1, §2.5 y §6): capítulo
// jugado suelto (fallback), cadena y confirmaciones, actualizar desde Apklisto, Novedades,
// tx_details / view_block / find_tx y la línea `block`.

import 'dart:io';

import 'package:despierta/bitcoin_apps/naranjita/naranjita_chain.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_state.dart';
import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/minigames/dice/dice_game.dart';
import 'package:despierta/minigames/ledger/ledger_game.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/chapter2_fixture.dart';
import '../fixtures/sites.dart';

const _mnemonic = 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';

/// Motor en la escena de Naranjita (s6), saltando los dos minijuegos.
StoryEngine atNaranjita({NaranjitaState? wallet}) {
  final ch = loadCh2Fixture();
  final st = GameState.start(ch)..naranjita = wallet;
  final e = StoryEngine(chapter: ch, state: st)..start();
  e.completeMinigame();
  e.completeMinigame();
  expect(e.scene.id, 's6');
  return e;
}

/// Wallet como la deja el capítulo 1: 1.0, un pago confirmado, sin cadena.
NaranjitaState fromChapter1() => NaranjitaState(
  mnemonic: _mnemonic,
  welcomed: true,
  movements: [NaranjitaMovement(21000, confirmed: true, day: 1, clock: '1:55')],
);

void main() {
  test('capítulo suelto: fallback instala la 1.0 con 21 000 sats confirmados del día anterior', () {
    final e = atNaranjita();
    final w = e.naranjita!;
    expect(w.version, '1.0');
    expect(w.welcomed, isTrue);
    expect(w.balance, 21000);
    expect(w.movements.single.day, 1);
    expect(e.isInstalled('naranjita'), isTrue);
    expect(w.address, startsWith('bcrt1q'));
    expect(w.confirmations(w.lastConfirmed!), 197);
  });

  test('heredada: no se toca la wallet; la cadena se pone para que haya 197 confirmaciones', () {
    final w = fromChapter1();
    final e = atNaranjita(wallet: w);
    expect(identical(e.naranjita, w), isTrue);
    final m = w.lastConfirmed!;
    expect(m.height, baseHeight(_mnemonic));
    expect(m.height, inInclusiveRange(2000, 7999));
    expect(w.tip, m.height! + 196);
    expect(w.confirmations(m), 197);
    // Id de 64 hexadecimales, siempre el mismo.
    expect(w.txid(m), matches(RegExp(r'^[0-9a-f]{64}$')));
    final other = fromChapter1();
    expect(w.txid(m), other.txid(other.movements.single));
  });

  test('actualizar desde Apklisto, Novedades, detalle, bloque y un bloque nuevo', () {
    final e = atNaranjita(wallet: fromChapter1());
    expect(e.banner?.app, 'apklisto');
    e.tapBanner();
    expect(e.screenApp, 'apklisto');
    expect(e.apklistoSelected, 'naranjita'); // El aviso abre la ficha.
    // El aviso de Apklisto se cumple al tocarlo: no espera otro toque.
    final item = e.storeItems.single;
    expect(e.updateAvailable(item), isTrue);
    expect(e.awaits(AwaitKind.update), isTrue);

    expect(e.update('naranjita'), isTrue);
    expect(e.installing, 'naranjita');
    e.installDone();
    final w = e.naranjita!;
    expect(w.version, '1.1');
    expect(w.whatsNewPending, isTrue);
    expect(w.balance, 21000); // Actualizar no borra nada.
    expect(e.updateAvailable(item), isFalse);
    expect(e.awaitedApp, 'naranjita');

    // Abrir lleva a las Novedades: el await se cumple con Seguir.
    e.openApp('naranjita');
    expect(e.awaitedApp, 'naranjita');
    e.naranjitaContinue();
    expect(w.whatsNewPending, isFalse);
    expect(e.awaits(AwaitKind.txDetails), isTrue);

    // En orden (ir por delante también vale: lo prueba block_paths_test).
    e.naranjitaTxDetails();
    expect(e.awaits(AwaitKind.viewBlock), isTrue);
    e.naranjitaViewBlock();
    expect(e.awaits(AwaitKind.findTx), isTrue);
    final m = w.lastConfirmed!;
    expect(w.confirmations(m), 197);
    e.naranjitaFindTx();
    // `block: 1` se aplica al llegar a la línea: 197 → 198.
    expect(w.confirmations(m), 198);
    expect(e.thought, 'Uno más encima.');
    e.advance();
    expect(e.awaitedApp, 'susurro');
  });

  test('await update ya cumplido pasa solo', () {
    final w = fromChapter1()..version = '1.1';
    final e = atNaranjita(wallet: w);
    e
      ..tapBanner()
      ..advance();
    // a3 pasa sola: ya está en la versión de la tienda.
    expect(e.awaits(AwaitKind.update), isFalse);
    expect(e.awaitedApp, 'naranjita');
  });

  test('confirm con cadena: el pago entra en el bloque siguiente con 1 confirmación', () {
    final w = fromChapter1()..ensureChain(10);
    final tip = w.tip!;
    w.movements.add(NaranjitaMovement(500));
    w.confirmLast();
    expect(w.movements.last.height, tip + 1);
    expect(w.confirmations(w.movements.last), 1);
    expect(w.confirmations(w.movements.first), 11);
    w.addBlocks(2);
    expect(w.confirmations(w.movements.last), 3);
  });

  test('la versión, las Novedades y la cadena se guardan; un guardado viejo es la 1.0', () {
    final w = fromChapter1()
      ..version = '1.1'
      ..whatsNewPending = true
      ..ensureChain(197);
    final back = NaranjitaState.fromJson(w.toJson());
    expect(back.version, '1.1');
    expect(back.whatsNewPending, isTrue);
    // La altura no va con la wallet: es de la partida (ver chain_test).
    expect(back.tip, isNull);
    expect(back.movements.single.height, w.movements.single.height);
    expect(back.movements.single.clock, '1:55');
    final old = NaranjitaState.fromJson({
      'mnemonic': _mnemonic,
      'movements': [
        {'sats': 21000, 'ok': true},
      ],
    });
    expect(old.version, '1.0');
    expect(old.tip, isNull);
  });

  test('los pagos de ejemplo de un bloque son de regtest; el bloque cuenta miles', () {
    final txs = blockTransactions(4321);
    expect(txs.where((t) => t.mine), isEmpty);
    expect(txs.length, inInclusiveRange(3, 5));
    expect(blockTxCount(4321), inInclusiveRange(1500, 4000));
    for (final t in txs) {
      expect(t.from, startsWith('bcrt1q'));
      expect(t.to, startsWith('bcrt1q'));
      expect(t.sats, greaterThan(0));
    }
    expect(blockTransactions(4321).map((t) => t.to), blockTransactions(4321).map((t) => t.to));
  });

  test('minijuego a mitad: se guarda con sus acciones y se retoma ahí', () {
    final ch = loadCh2Fixture();
    final saves = <GameState>[];
    final e = StoryEngine(chapter: ch, state: GameState.start(ch), onSave: saves.add)..start();
    expect(e.minigameLog, isEmpty);
    e.saveMinigame(['tap', 'record']);
    final saved = GameState.fromJson(saves.last.toJson(), ch)!;
    expect(saved.minigameLog, ['tap', 'record']);
    final back = StoryEngine(chapter: ch, state: saved)..start();
    expect(back.minigameLog, ['tap', 'record']);
    back.completeMinigame();
    expect(back.state.minigameLog, isNull);
    expect(back.minigameLog, isEmpty);
  });

  test('versiones: 1.0 < 1.1 < 1.10', () {
    expect(compareVersions('1.0', '1.1'), -1);
    expect(compareVersions('1.1', '1.1'), 0);
    expect(compareVersions('1.10', '1.9'), 1);
  });

  // El guion real, si ya existe: se lee y sus minijuegos se juegan hasta el final con las cifras
  // de la spec (Tú 45 · Rolando 120 · Mayra 20 · Mercy 40 · Yosvany 0).
  final real = File('assets/content/chapters/02-everyones-ledger/script.yaml');
  test('el guion del capítulo 2 se lee y sus minijuegos cuadran', () {
    final characters = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
    final ch = parseChapter(
      real.readAsStringSync(),
      speakers: characters.keys.toSet(),
      folder: '02-everyones-ledger',
      sites: contentSites,
    );
    final ledger = LedgerGame(ch.minigames['ledger']! as LedgerSpec);
    for (var guard = 0; !ledger.finished && guard < 200; guard++) {
      final s = ledger.current!;
      if (ledger.waitsTap) {
        ledger.tap();
      } else if (s.kind == LedgerStepKind.payment) {
        ledger.affords(s.payment!) ? ledger.record() : ledger.reject();
      } else if (s.kind == LedgerStepKind.doubleSpend) {
        ledger.choose(0);
      } else {
        ledger.finish();
      }
    }
    expect(ledger.finished, isTrue);
    expect(ledger.total, 150);

    final dice = DiceGame(ch.minigames['dice']! as DiceSpec);
    for (var guard = 0; !dice.finished && guard < 400; guard++) {
      switch (dice.waiting) {
        case 'roll':
          dice.roll();
        case 'check':
          dice.doCheck();
        case 'decide':
          dice.check!.valid ? dice.copy() : dice.reject();
        case 'tamper':
          dice.tamper();
        case 'predict':
          dice.choose(dice.current!.options.indexWhere((o) => o.correct));
        case 'schedule':
          dice.schedule();
        case 'finish':
          dice.finish();
        default:
          dice.tap();
      }
    }
    expect(dice.finished, isTrue);
    expect(dice.accounts, {'tu': 45, 'rolando': 120, 'mayra': 20, 'mercy': 40, 'yosvany': 0});
    expect(dice.spec.rule.limit, 400);
    expect(ch.naranjita?.confirmations, isNotNull);
  }, skip: real.existsSync() ? false : 'aún no hay guion del capítulo 2');
}

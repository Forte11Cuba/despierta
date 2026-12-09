// La cadena simulada es de la partida, no de la semilla (revisión del 9 dic, punto 2): una sola
// altura para todas las wallets y teléfonos, que solo crece y se guarda con el progreso. Y los
// intervalos entre bloques (punto 4): deterministas, de 3 a 20 minutos, media de 10.

import 'dart:convert';

import 'package:despierta/bitcoin_apps/naranjita/naranjita_chain.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_state.dart';
import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/chapter2_fixture.dart';
import 'chapter2_test.dart' show loadChapter2;
import 'chapter3_test.dart' show chapter2End, chapter3Step, loadChapter3;

const _seedA = 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';
const _seedB = 'legal winner thank year wave sausage worth useful legal winner thank yellow';

NaranjitaState _ch1Wallet(String seed) => NaranjitaState(
  mnemonic: seed,
  welcomed: true,
  version: '1.1',
  movements: [NaranjitaMovement(21000, confirmed: true, day: 1)],
);

/// Guarda y vuelve a cargar la partida, como al cerrar y abrir la app.
GameState _reload(GameState s, Chapter chapter) =>
    GameState.fromJson(jsonDecode(jsonEncode(s.toJson())) as Map<String, Object?>, chapter)!;

void main() {
  final ch = loadCh2Fixture();

  test('la cadena empieza donde la ponía la semilla: lo ya visto no cambia (197 confirmaciones)', () {
    final st = GameState.start(ch)..naranjita = _ch1Wallet(_seedA);
    final w = st.naranjita!..ensureChain(197);
    expect(identical(w.chain, st.chain), isTrue);
    expect(w.lastConfirmed!.height, baseHeight(_seedA));
    expect(st.chain.tip, baseHeight(_seedA) + 196);
    expect(w.confirmations(w.lastConfirmed!), 197);
  });

  test('cambiar de semilla o de teléfono no hace retroceder la cadena', () {
    // Dos semillas cuyas alturas de partida van al revés: con la altura derivada de la semilla,
    // la cadena bajaría al cambiar a la segunda.
    final a = baseHeight(_seedA), b = baseHeight(_seedB);
    final (first, second) = a > b ? (_seedA, _seedB) : (_seedB, _seedA);
    expect(baseHeight(second) + 300, lessThan(baseHeight(first) + 196), reason: 'el caso que fallaba');

    final st = GameState.start(ch)..naranjita = _ch1Wallet(first);
    st.naranjita!.ensureChain(197);
    final before = st.chain.tip!;

    // Teléfono nuevo (cap. 3): la wallet desaparece; luego se crea otra con otra semilla.
    st.naranjita = null;
    final w = NaranjitaState(version: '1.2');
    st.naranjita = w;
    w
      ..create(second)
      ..receive(1000)
      ..confirmLast();
    expect(w.movements.single.height, before + 1);
    expect(st.chain.tip, before + 1);

    // Borrar y crear otra: la cadena sigue donde iba.
    final tip = st.chain.tip!;
    w
      ..wipe()
      ..create(first)
      ..receive(500)
      ..confirmLast();
    expect(w.movements.single.height, tip + 1);
    expect(st.chain.tip, tip + 1);
  });

  test('al recuperar, los pagos siguen en su bloque y la cadena no se mueve', () {
    final st = GameState.start(ch)..naranjita = NaranjitaState(version: '1.2');
    final w = st.naranjita!
      ..create(_seedA)
      ..receive(1000)
      ..confirmLast();
    final h = w.movements.single.height!;
    w.addBlocks(3);
    final tip = st.chain.tip!;
    w.wipe();
    expect(st.chain.tip, tip);
    expect(w.restore(_seedA.split(' '), (_) => true), RestoreResult.ok);
    expect(w.movements.single.height, h);
    expect(w.confirmations(w.movements.single), 4);
    expect(st.chain.tip, tip);
  });

  test('la altura se guarda con la partida, fuera de la wallet, y pasa al capítulo siguiente', () {
    final st = GameState.start(ch)..naranjita = _ch1Wallet(_seedA);
    st.naranjita!
      ..ensureChain(197)
      ..addBlocks(5);
    final tip = st.chain.tip!;
    final json = st.toJson();
    expect(json['chain_tip'], tip);
    expect((json['naranjita'] as Map).containsKey('tip'), isFalse);

    final back = _reload(st, ch);
    expect(back.chain.tip, tip);
    expect(identical(back.naranjita!.chain, back.chain), isTrue);
    expect(back.naranjita!.confirmations(back.naranjita!.lastConfirmed!), 202);

    // Sin wallet (tras el teléfono nuevo), la altura sigue guardada.
    back.naranjita = null;
    expect(_reload(back, ch).chain.tip, tip);

    // Una copia (al continuar o al deshacer) no comparte la cadena con la original.
    final copy = st.copy();
    st.naranjita!.addBlocks(1);
    expect(copy.chain.tip, tip);
    expect(identical(copy.naranjita!.chain, copy.chain), isTrue);
  });

  test('partida guardada antes de la cadena global: la altura sale de la wallet guardada', () {
    final st = GameState.start(ch);
    final old = st.toJson()
      ..remove('chain_tip')
      ..['naranjita'] = {
        'mnemonic': _seedA,
        'version': '1.1',
        'tip': 5123,
        'movements': [
          {'sats': 21000, 'ok': true, 'height': 4927},
        ],
      };
    final back = GameState.fromJson(old, ch)!;
    expect(back.chain.tip, 5123);
    expect(back.naranjita!.tip, 5123);
    expect(back.naranjita!.confirmations(back.naranjita!.movements.single), 197);
    // Y a partir de ahí, solo crece.
    back.naranjita!.addBlocks(1);
    expect(_reload(back, ch).chain.tip, 5124);

    // Sin altura en ningún sitio: la cadena se pone como antes, con la semilla actual.
    final none = GameState.fromJson(
      st.toJson()
        ..['naranjita'] = {
          'mnemonic': _seedA,
          'version': '1.0',
          'movements': [
            {'sats': 21000, 'ok': true},
          ],
        },
      ch,
    )!;
    expect(none.chain.tip, isNull);
    none.naranjita!.ensureChain(197);
    expect(none.chain.tip, baseHeight(_seedA) + 196);
  });

  test('del capítulo 2 al 3 por el motor: la cadena nunca baja y el primer pago va encima', () {
    final prev = chapter2End();
    final tip2 = prev.chain.tip!;
    final oldHeight = prev.naranjita!.lastConfirmed!.height!;
    final ch3 = loadChapter3();
    GameState? saved;
    var e = StoryEngine(
      chapter: ch3,
      state: GameState.continueFrom(prev, loadChapter2(), ch3),
      onSave: (s) => saved = s,
    )..start();
    expect(e.state.chain.tip, tip2);
    var last = tip2;
    String? confirmedIn;
    var reloaded = false;
    for (var i = 0; i < 4000 && e.phase != Phase.ended; i++) {
      final t = e.state.chain.tip;
      expect(t, isNotNull);
      expect(t, greaterThanOrEqualTo(last), reason: 'la cadena bajó en ${e.scene.id}');
      last = t!;
      final w = e.naranjita;
      // El primer pago de la wallet nueva (otra semilla, otro teléfono) va encima del último bloque.
      if (confirmedIn == null && w != null && w.version == '1.2' && w.lastConfirmed != null) {
        confirmedIn = e.scene.id;
        expect(w.lastConfirmed!.height, tip2 + 1);
      }
      // Al entrar en la escena siguiente (se acaba de guardar): cerrar y abrir la app.
      if (!reloaded && confirmedIn != null && e.scene.id != confirmedIn) {
        reloaded = true;
        final back = _reload(saved!, ch3);
        expect(back.chain.tip, e.state.chain.tip);
        e = StoryEngine(chapter: ch3, state: back, onSave: (s) => saved = s)..start();
        continue;
      }
      chapter3Step(e);
    }
    expect(e.phase, Phase.ended);
    expect(reloaded, isTrue);
    final w = e.naranjita!;
    expect(w.movements.map((m) => m.height), everyElement(greaterThan(oldHeight)));
    expect(e.state.chain.tip, tip2 + 2);
  });

  group('intervalos entre bloques', () {
    test('de 3 a 20 minutos, media de unos 10, siempre los mismos', () {
      final xs = [for (var h = 2000; h < 12000; h++) blockInterval(h)];
      expect(xs.every((x) => x >= 3 && x <= 20), isTrue);
      final mean = xs.reduce((a, b) => a + b) / xs.length;
      expect(mean, closeTo(10, 0.5));
      expect(xs.toSet().length, greaterThan(5), reason: 'no todos iguales');
      expect(blockInterval(4321), blockInterval(4321));
    });

    test('el más nuevo es "ahora"; los demás, la suma de los intervalos', () {
      final ages = blockAges(5000, 4);
      expect(ages[0], 0);
      expect(ages[1], blockInterval(5000));
      expect(ages[3], blockInterval(5000) + blockInterval(4999) + blockInterval(4998));
      expect(UiStrings.njAgo(ages[0]), 'ahora');
      expect(UiStrings.njAgo(7), 'hace 7 min');
      expect(blockAges(5000, 0), isEmpty);
    });
  });

  test('la pista para volver a la app no habla de "la historia"', () {
    expect(UiStrings.hintGoTo('Susurro'), 'Vuelve a Susurro para seguir.');
  });
}

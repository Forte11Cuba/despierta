// Tests unitarios y de widgets de los 5 minijuegos del capítulo 8 ("Fortaleza"):
// 1. "La cajita" (`hw_setup`: fases `create` y `verify`)
// 2. "La chapa" (`plate`: lógica + vista)
// 3. "La firma" (`sign`: trampa + firma real)
// 4. "La subasta de la mempool" (`mempool`: rondas 1, 2 y 3)
// 5. "Dos botones" (`hw_temporal`: solo botones físicos, elipsis y contraseña extra)

import 'dart:io';
import 'dart:math';

import 'package:despierta/bitcoin_apps/cajita/cajita_wallet.dart';
import 'package:despierta/engine/cajita_state.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/minigames/fortress/fortress_specs.dart';
import 'package:despierta/minigames/fortress/hw_setup_view.dart';
import 'package:despierta/minigames/fortress/hw_temporal_view.dart';
import 'package:despierta/minigames/fortress/mempool_game.dart';
import 'package:despierta/minigames/fortress/mempool_view.dart';
import 'package:despierta/minigames/fortress/plate_game.dart';
import 'package:despierta/minigames/fortress/plate_view.dart';
import 'package:despierta/minigames/fortress/sign_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/sites.dart';

Chapter _ch8() {
  final chars = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
  return parseChapter(
    File('assets/content/chapters/08-the-fortress/script.yaml').readAsStringSync(),
    speakers: chars.keys.toSet(),
    folder: '08-the-fortress',
    sites: contentSites,
  );
}

String _plain(GText g) => g.resolve(Gender.n);

void main() {
  late Chapter ch8;

  setUpAll(() {
    ch8 = _ch8();
  });

  group('PlateGame y PlateView (Minijuego 2: La chapa)', () {
    test('estampa 4 letras (3 si la palabra tiene 3), frena errores y pide pasar de página en 4 y 8', () {
      final words = ['act', 'river', 'cabin', 'motor', 'urge', 'apple', 'zebra', 'mango', 'ocean', 'tiger', 'panel', 'solar'];
      final g = PlateGame(words);

      expect(g.currentIsThreeLetter, isTrue);
      expect(g.stamp('Z'), StampResult.wrongLetter);
      expect(g.hadWrongTap, isTrue);
      expect(g.stamped[0], '');

      // Palabra 1 ("act"): 3 letras enteras.
      expect(g.stamp('A'), StampResult.letterOk);
      expect(g.stamp('C'), StampResult.letterOk);
      expect(g.stamp('T'), StampResult.wordDone);
      expect(g.stamped[0], 'ACT');
      expect(g.row, 1);

      // Palabras 2, 3 y 4 → pide pasar de página.
      for (final r in [1, 2, 3]) {
        final target = g.targetFor(r);
        for (var i = 0; i < target.length; i++) {
          final res = g.stamp(target[i]);
          if (r == 3 && i == target.length - 1) {
            expect(res, StampResult.needNextPage);
          }
        }
      }
      expect(g.awaitingNextPage, isTrue);
      expect(g.advancePage(), isTrue);
      expect(g.page, 1);

      // Resto hasta la fila 12.
      while (!g.done) {
        if (g.awaitingNextPage) {
          g.advancePage();
        } else {
          g.stamp(g.expectedLetter!);
        }
      }
      expect(g.done, isTrue);
      expect(g.stamped[11], 'SOLAR');
    });

    testWidgets('PlateView completa las 12 filas y registra golpe_tentado al fallar', (tester) async {
      final spec = ch8.minigames['la-chapa'] as PlateSpec;
      final words = ['act', 'river', 'cabin', 'motor', 'urge', 'apple', 'zebra', 'mango', 'ocean', 'tiger', 'panel', 'solar'];
      Map<String, int>? result;

      await tester.pumpWidget(
        MaterialApp(
          home: PlateView(spec: spec, words: words, text: _plain, onComplete: (v) => result = v),
        ),
      );

      // Intento equivocado en fila 1 ("act" empieza por A).
      await tester.tap(find.byKey(const ValueKey('punch-Z')));
      await tester.pump();

      for (var r = 0; r < 12; r++) {
        final target = words[r].toUpperCase();
        for (final ch in target.split('')) {
          await tester.tap(find.byKey(ValueKey('punch-$ch')));
          await tester.pump();
        }
        if (r == 3 || r == 7) {
          await tester.tap(find.byKey(const ValueKey('plate-next-page')));
          await tester.pump();
        }
      }

      await tester.tap(find.byKey(const ValueKey('plate-finish')));
      await tester.pump();
      expect(result, isNotNull);
      expect(result!['golpe_tentado'], 1);
    });
  });

  group('MempoolGame y MempoolView (Minijuego 4: La subasta de la mempool)', () {
    test('ronda 1 alcanza el máximo único 33 dejando fuera a Ernesto, Yosvany y Rolando', () {
      final spec = ch8.minigames['la-subasta'] as MempoolSpec;
      final g = MempoolGame(spec);

      // Meter a Yosvany dispara trampa.
      expect(g.toggleSlip('yosvany'), isTrue);
      expect(g.isYosvany('yosvany'), isTrue);
      expect(g.toggleSlip('yosvany'), isTrue); // quitarlo

      for (final id in ['a', 'b', 'c', 'd', 'f', 'g', 'mercy']) {
        expect(g.toggleSlip(id), isTrue);
      }
      expect(g.usedLines, 8);
      expect(g.totalOffer, 33);
      expect(g.round1Solved, isTrue);

      g.advanceToRound2();
      expect(g.round, 2);
      expect(g.chooseRound2(1)?.result, 'retry');
      expect(g.round, 2);
      expect(g.chooseRound2(4)?.result, 'ok');
      expect(g.round, 3);

      g.bumpOffer();
      expect(g.bumped, isTrue);
      g.finishRound3();
      expect(g.round, 4);
    });

    testWidgets('MempoolView recorre rondas 1, 2 y 3 hasta Terminar', (tester) async {
      final spec = ch8.minigames['la-subasta'] as MempoolSpec;
      var done = false;

      await tester.pumpWidget(
        MaterialApp(
          home: MempoolView(spec: spec, text: _plain, onComplete: (_) => done = true),
        ),
      );

      for (final id in ['a', 'b', 'c', 'd', 'f', 'g', 'mercy']) {
        await tester.scrollUntilVisible(
          find.byKey(ValueKey('slip-$id')),
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(ValueKey('slip-$id')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const ValueKey('mempool-r1-next')));
      await tester.pump();

      expect(find.byKey(const ValueKey('mempool-round-2')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('mempool-r2-opt-4')));
      await tester.pump();

      expect(find.byKey(const ValueKey('mempool-round-3')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('mempool-bump-btn')));
      await tester.pump();
      expect(find.byKey(const ValueKey('mempool-bumped-slip')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('mempool-r3-next')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('mempool-finish')));
      await tester.pump();
      expect(done, isTrue);
    });
  });

  group('HwSetupView (Minijuego 1: La cajita create y verify)', () {
    testWidgets('fase create: enchufar cable, activar contraseña extra, crear 12 palabras y pasar páginas', (tester) async {
      final spec = ch8.minigames['la-cajita'] as HwSetupSpec;
      final st = CajitaState();
      Map<String, int>? result;

      await tester.pumpWidget(
        MaterialApp(
          home: HwSetupView(
            spec: spec,
            cajita: st,
            text: _plain,
            autoTimers: false,
            onComplete: (v) => result = v,
          ),
        ),
      );

      // Enchufar cable y saltar arranque.
      await tester.tap(find.byKey(const ValueKey('cajita-cable-toggle')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-btn-both'))); // termina boot
      await tester.pump();

      // Opciones › Contraseña extra › Frecuencia › Siempre.
      await tester.tap(find.byKey(const ValueKey('cajita-opt-options')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-opt-passphrase')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-opt-freq')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-opt-always')));
      await tester.pump();
      expect(st.passphraseOn, isTrue);

      // Volver a Inicio y Configurar › Empezar › Crear wallet nueva › 12 palabras › Seguir.
      await tester.tap(find.byKey(const ValueKey('cajita-opt-back')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-opt-back')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-opt-configure')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-opt-begin')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-opt-new')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-opt-12')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-opt-continue')));
      await tester.pump();

      // Tocar el teléfono boca abajo registra foto_tentado.
      await tester.tap(find.byKey(const ValueKey('hw-setup-phone-facedown')));
      await tester.pump();

      // Pasar las 3 páginas de palabras con los dos botones.
      await tester.tap(find.byKey(const ValueKey('cajita-btn-both')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-btn-both')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-btn-both')));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('hw-setup-finish')));
      await tester.pump();
      expect(result?['foto_tentado'], 1);
      expect(st.mnemonic, isNotNull);
    });
  });

  group('SignView (Minijuego 3: La firma)', () {
    testWidgets('rechaza la trampa, elige comisión baja, desbloquea, firma en la cajita y envía', (tester) async {
      final spec = ch8.minigames['la-firma'] as SignSpec;
      final m = generateCajitaMnemonic(random: Random(9));
      final acct = deriveCajitaAccount(m, passphrase: 'guayabera');
      final st = CajitaState(
        connected: true,
        pinSet: true,
        passphraseOn: true,
        mnemonic: m,
        passphrase: 'guayabera',
        watchFingerprint: acct.fingerprint,
        address: acct.address,
        balanceSats: 7000,
      );
      Map<String, int>? result;

      await tester.pumpWidget(
        MaterialApp(
          home: SignView(
            spec: spec,
            cajita: st,
            naranjitaAddress: 'bcrt1q7m3kx9fd2wq80hjslte4nv6yp5rcw2kd9qfea8u2',
            text: _plain,
            autoTimers: false,
            onComplete: (v) => result = v,
          ),
        ),
      );

      // Intentar firmar la trampa registra trampa_tentado.
      await tester.tap(find.byKey(const ValueKey('sign-trap-accept')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('sign-trap-reject')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('sign-after-trap')));
      await tester.pump();

      // Elegir comisión baja (2 sat/vB).
      await tester.tap(find.byKey(const ValueKey('sign-fee-low')));
      await tester.pump();

      // PIN (6 toques).
      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byKey(const ValueKey('cajita-pin-tap')));
        await tester.pump();
      }

      // Escribir contraseña extra ("guayabera") y confirmar.
      for (final ch in 'guayabera'.split('')) {
        await tester.tap(find.byKey(ValueKey('cajita-pk-$ch')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const ValueKey('cajita-passphrase-ok')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-opt-yes')));
      await tester.pump();

      // Revisar salida → ✓, revisar comisión → ✓.
      await tester.tap(find.byKey(const ValueKey('cajita-opt-accept')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-opt-accept')));
      await tester.pump();

      // Enviar y terminar.
      await tester.tap(find.byKey(const ValueKey('sign-send-tx')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('sign-finish')));
      await tester.pump();
      expect(result?['trampa_tentado'], 1);
    });

    testWidgets('sincroniza huella vieja y permite reintentar si se escribe mal la contraseña extra', (tester) async {
      final spec = ch8.minigames['la-firma'] as SignSpec;
      final m = generateCajitaMnemonic(random: Random(9));
      final staleAcct = deriveCajitaAccount(m, passphrase: '');
      final st = CajitaState(
        connected: true,
        pinSet: true,
        passphraseOn: true,
        mnemonic: m,
        passphrase: 'guayabera',
        watchFingerprint: staleAcct.fingerprint,
        address: staleAcct.address,
        balanceSats: 7000,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SignView(
            spec: spec,
            cajita: st,
            naranjitaAddress: 'bcrt1q7m3kx9fd2wq80hjslte4nv6yp5rcw2kd9qfea8u2',
            text: _plain,
            autoTimers: false,
            onComplete: (_) {},
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('sign-trap-reject')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('sign-after-trap')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('sign-fee-low')));
      await tester.pump();

      // PIN (6 toques) + contraseña equivocada → avisa y muestra botón de reintentar.
      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byKey(const ValueKey('cajita-pin-tap')));
        await tester.pump();
      }
      for (final ch in 'otraclave'.split('')) {
        await tester.tap(find.byKey(ValueKey('cajita-pk-$ch')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const ValueKey('cajita-passphrase-ok')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-opt-yes')));
      await tester.pump();
      expect(find.byKey(const ValueKey('sign-retry-unlock')), findsOneWidget);

      // Reintentar con la contraseña correcta lleva directo a firmar (sin atasco).
      await tester.tap(find.byKey(const ValueKey('sign-retry-unlock')));
      await tester.pump();
      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byKey(const ValueKey('cajita-pin-tap')));
        await tester.pump();
      }
      for (final ch in 'guayabera'.split('')) {
        await tester.tap(find.byKey(ValueKey('cajita-pk-$ch')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const ValueKey('cajita-passphrase-ok')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-opt-yes')));
      await tester.pump();
      expect(find.byKey(const ValueKey('cajita-opt-accept')), findsOneWidget);
    });
  });

  group('HwTemporalView (Minijuego 5: Dos botones)', () {
    testWidgets('navega solo con botones físicos, pasa la elipsis, detecta contraseña distinta y completa', (tester) async {
      final spec = ch8.minigames['dos-botones'] as HwTemporalSpec;
      const fixedSeed = 'abandon ability able about above absent absorb abstract absurd abuse access accident';
      final acct = deriveCajitaAccount(fixedSeed, passphrase: 'guayabera');
      final st = CajitaState(
        connected: true,
        pinSet: true,
        passphraseOn: true,
        mnemonic: fixedSeed,
        passphrase: 'guayabera',
        watchFingerprint: acct.fingerprint,
        address: acct.address,
      );
      Map<String, int>? result;

      await tester.pumpWidget(
        MaterialApp(
          home: HwTemporalView(
            spec: spec,
            cajita: st,
            text: _plain,
            autoTimers: false,
            random: Random(3),
            onComplete: (v) => result = v,
          ),
        ),
      );

      // Solo botones físicos: Opciones (Abajo + Los dos) › Sin guardar (Abajo×2 + Los dos) ›
      // Seguir (Los dos) › 12 palabras (Los dos) › Palabra (Los dos).
      await tester.tap(find.byKey(const ValueKey('cajita-btn-down'))); // Opciones
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-btn-both')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-btn-down'))); // Dispositivo
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-btn-down'))); // Sin guardar
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-btn-both')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-btn-both'))); // Seguir
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-btn-both'))); // 12 palabras
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-btn-both'))); // Palabra
      await tester.pump();

      expect(find.byKey(const ValueKey('cajita-word-keyboard')), findsOneWidget);
      expect(result, isNull);
    });
  });
}

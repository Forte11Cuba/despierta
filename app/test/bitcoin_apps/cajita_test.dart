// Tests unitarios y de widgets para la cajita (paleta B "Latón", derivación BIP-84 regtest,
// contraseña extra, botones físicos, PIN con servidor caído, verificación de dirección, firma,
// Restablecer e Información; specs/08-the-fortress.md §8).

import 'dart:math';

import 'package:despierta/bitcoin_apps/cajita/cajita_colors.dart';
import 'package:despierta/bitcoin_apps/cajita/cajita_controller.dart';
import 'package:despierta/bitcoin_apps/cajita/cajita_device.dart';
import 'package:despierta/bitcoin_apps/cajita/cajita_wallet.dart';
import 'package:despierta/bitcoin_apps/naranjita/wallet/naranjita_wallet.dart' show isGameAddress;
import 'package:despierta/engine/cajita_state.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('cajita_wallet (derivación regtest y contraseña extra)', () {
    test('genera semilla BIP-39 válida y deriva direcciones bcrt1q distintas según contraseña extra', () {
      final m = generateCajitaMnemonic(random: Random(42));
      expect(isValidCajitaMnemonic(m), isTrue);
      expect(m.split(' ').length, 12);

      final aEmpty = deriveCajitaAccount(m);
      final aPass1 = deriveCajitaAccount(m, passphrase: 'guayabera');
      final aPass2 = deriveCajitaAccount(m, passphrase: 'guayabero');

      expect(isGameAddress(aEmpty.address), isTrue);
      expect(isGameAddress(aPass1.address), isTrue);
      expect(aEmpty.fingerprint.length, 8);
      expect(aPass1.fingerprint.length, 8);
      // Sin contraseña o con una letra cambiada, abre otra wallet con otra huella y dirección.
      expect(aEmpty.fingerprint, isNot(aPass1.fingerprint));
      expect(aPass1.fingerprint, isNot(aPass2.fingerprint));
      expect(aPass1.address, isNot(aPass2.address));
      expect(aEmpty.address, isNot(aPass1.address));
    });

    test('valida contraseña extra: 8-16 minúsculas a-z y ninguna de las 12 palabras', () {
      final words = 'abandon ability able about above absent absorb abstract absurd abuse access accident'.split(' ');
      expect(validateCajitaPassphrase('corta', words), CajitaPassphraseError.tooShort);
      expect(validateCajitaPassphrase('demasiadolargaparaeljuego', words), CajitaPassphraseError.tooLong);
      expect(validateCajitaPassphrase('ConMayus1', words), CajitaPassphraseError.invalidChars);
      expect(validateCajitaPassphrase('abstract', words), CajitaPassphraseError.inSeed);
      expect(validateCajitaPassphrase('malecontarde', words), CajitaPassphraseError.ok);
    });

    test('teclado BIP-39 filtra candidatas y letras válidas siguientes', () {
      final validAfterAb = bip39ValidNextLetters('ab');
      expect(validAfterAb, containsAll(['a', 'i', 'l', 'o', 's', 'u']));
      expect(validAfterAb, isNot(contains('z')));

      final cands = bip39Candidates('aband');
      expect(cands, ['abandon']);
    });
  });

  group('CajitaController (máquina de estados y dos botones)', () {
    test('flujo completo: encender, activar contraseña extra, configurar 12 palabras, comprobar y PIN', () {
      var passEnabled = false;
      var pinSaved = false;
      final st = CajitaState();
      final c = CajitaController(
        state: st,
        autoTimers: false,
        random: Random(7),
        onPassphraseEnabled: () => passEnabled = true,
        onPinSaved: () => pinSaved = true,
      );

      expect(c.screen, CajitaScreen.off);
      c.connectCable();
      expect(c.screen, CajitaScreen.boot);
      c.finishBoot();
      expect(c.screen, CajitaScreen.home);
      expect(c.isUnconfigured, isTrue);

      // Opciones › Contraseña extra › Frecuencia › Siempre.
      c.pressDown(); // foco en Opciones
      c.pressBoth();
      expect(c.screen, CajitaScreen.options);
      c.pressDown(); // foco en Contraseña extra
      c.pressBoth();
      expect(c.screen, CajitaScreen.passphraseMenu);
      c.pressBoth(); // Frecuencia
      expect(c.screen, CajitaScreen.passphraseFreq);
      c.pressDown(); // Siempre
      c.pressBoth();
      expect(st.passphraseOn, isTrue);
      expect(passEnabled, isTrue);

      // Volver a Inicio y Configurar › Empezar › Crear wallet nueva › 12 palabras.
      c.tapOption(2); // Volver a Opciones
      c.tapOption(3); // Volver a Inicio
      expect(c.screen, CajitaScreen.home);
      c.tapOption(0); // Configurar
      expect(c.screen, CajitaScreen.setupStart);
      c.pressBoth(); // Empezar (Avanzado está deshabilitado)
      expect(c.screen, CajitaScreen.setupAction);
      c.pressBoth(); // Crear wallet nueva
      expect(c.screen, CajitaScreen.setupLength);
      c.pressBoth(); // 12 palabras
      expect(c.screen, CajitaScreen.wordsNotice);
      expect(st.mnemonic, isNotNull);

      c.pressBoth(); // Seguir → Palabras 1 a 4 (foco inicial en Siguiente = 1)
      expect(c.screen, CajitaScreen.wordsPages);
      expect(c.wordsPage, 0);
      expect(c.focus, 1);

      // Los dos botones a la vez pasan de página.
      c.pressBoth();
      expect(c.wordsPage, 1);
      c.pressBoth();
      expect(c.wordsPage, 2);
      c.pressBoth(); // Comprobar
      expect(c.screen, CajitaScreen.verifyWord);

      // 4 rondas de comprobación.
      for (var r = 0; r < 4; r++) {
        expect(c.screen, CajitaScreen.verifyWord);
        final target = c.seedWords[c.verifyTargetIndex];
        final idx = c.verifyChoices.indexOf(target);
        c.tapOption(idx);
      }

      // Contraseña extra obligatoria: rechaza corta y semilla, acepta válida.
      expect(c.screen, CajitaScreen.passphraseEntry);
      for (final ch in 'corta'.split('')) {
        c.typePassphraseChar(ch);
      }
      c.submitPassphrase();
      expect(c.passphraseError, UiStrings.cjPassphraseMin);

      for (var i = 0; i < 5; i++) {
        c.backspacePassphrase();
      }
      for (final ch in 'brisaazul'.split('')) {
        c.typePassphraseChar(ch);
      }
      c.submitPassphrase();
      expect(c.screen, CajitaScreen.passphraseConfirm);
      c.pressBoth(); // Sí
      expect(st.passphrase, 'brisaazul');
      expect(st.address, isNotNull);
      expect(isGameAddress(st.address!), isTrue);
      expect(c.screen, CajitaScreen.connectHint);

      // Poner PIN al conectar con Naranjita.
      c.requestPinForConnection(isNew: true);
      expect(c.screen, CajitaScreen.pinNew);
      for (var i = 0; i < 6; i++) {
        c.tapPinDot();
      }
      expect(c.screen, CajitaScreen.pinRepeat);
      for (var i = 0; i < 6; i++) {
        c.tapPinDot();
      }
      expect(pinSaved, isTrue);
      expect(st.pinSet, isTrue);
      expect(st.unlocked, isTrue);
      expect(c.screen, CajitaScreen.home);
    });

    test('servidor caído: ofrece reintentar sin gastar intento y falla limpiamente al elegir No', () {
      var failedCalled = false;
      final st = CajitaState(connected: true, pinSet: true, passphraseOn: true);
      final c = CajitaController(
        state: st,
        serverUp: false,
        autoTimers: false,
        onServerFailed: () => failedCalled = true,
      );

      c.requestPinForConnection(isNew: false);
      expect(c.screen, CajitaScreen.pinUnlock);
      for (var i = 0; i < 6; i++) {
        c.tapPinDot();
      }
      expect(c.screen, CajitaScreen.serverError);
      // Reintentar (Sí) vuelve a serverError sin borrar ni gastar intento.
      c.tapOption(1);
      expect(c.screen, CajitaScreen.serverError);
      expect(st.pinSet, isTrue);
      // Elegir No → serverFailed + callback.
      c.tapOption(0);
      expect(c.screen, CajitaScreen.serverFailed);
      expect(failedCalled, isTrue);
    });

    test('verificación de dirección empieza en ✗, firma no enseña cambio y Restablecer desactiva contraseña extra', () {
      bool? verified;
      bool? signed;
      var resetCalled = false;
      final m = generateCajitaMnemonic(random: Random(11));
      final acct = deriveCajitaAccount(m, passphrase: 'guayabera');
      final st = CajitaState(
        connected: true,
        pinSet: true,
        passphraseOn: true,
        unlocked: true,
        mnemonic: m,
        passphrase: 'guayabera',
        watchFingerprint: acct.fingerprint,
        activeFingerprint: acct.fingerprint,
        address: acct.address,
      );
      final c = CajitaController(
        state: st,
        autoTimers: false,
        random: Random(11),
        onAddressVerified: (ok) => verified = ok,
        onSignResult: (ok) => signed = ok,
        onReset: () => resetCalled = true,
      );

      // Comprobar dirección: foco empieza en 0 (✗).
      c.requestVerifyAddress(acct.address);
      expect(c.screen, CajitaScreen.verifyAddress);
      expect(c.focus, 0);
      c.pressDown(); // mueve a ✓
      expect(c.focus, 1);
      c.pressBoth();
      expect(verified, isTrue);
      expect(c.screen, CajitaScreen.home);

      // Firmar pago: salida → confirmar con comisión (sin cambio).
      c.requestSign(CajitaSignRequest(amountSats: 1000, toAddress: acct.address, feeSats: 280));
      expect(c.screen, CajitaScreen.signOutput);
      expect(c.focus, 0);
      c.pressDown();
      c.pressBoth();
      expect(c.screen, CajitaScreen.signConfirm);
      expect(c.focus, 0);
      c.pressDown();
      c.pressBoth();
      expect(signed, isTrue);
      expect(c.screen, CajitaScreen.home);

      // Restablecer desde Activa (Opciones › Dispositivo › Restablecer › Sí › 6 cifras).
      c.tapOption(1); // Opciones
      c.tapOption(1); // Dispositivo
      c.tapOption(1); // Restablecer
      expect(c.screen, CajitaScreen.resetConfirm);
      expect(c.focus, 0); // No
      c.tapOption(1); // Sí
      expect(c.screen, CajitaScreen.resetNumber);
      expect(c.resetCode.length, 6);
      for (final d in c.resetCode.split('')) {
        c.tapResetDigit(d);
      }
      expect(resetCalled, isTrue);
      expect(st.pinSet, isFalse);
      expect(st.passphraseOn, isFalse);
      expect(st.mode, 'temporary');
      expect(c.screen, CajitaScreen.boot);
    });
  });

  group('CajitaDevice widget (paleta Latón, logo solo en arranque e Información)', () {
    testWidgets('usa paleta Latón, enseña Llavecita solo en arranque y navega a Información', (tester) async {
      final st = CajitaState(connected: false);
      final c = CajitaController(state: st, autoTimers: false);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(child: CajitaDevice(controller: c)),
          ),
        ),
      );

      // Enchufar el cable desde el botón de cable.
      await tester.tap(find.byKey(const ValueKey('cajita-cable-toggle')));
      await tester.pump();
      expect(find.byKey(const ValueKey('cajita-boot')), findsOneWidget);
      expect(find.text(UiStrings.cjBrand), findsOneWidget);

      // Al terminar el arranque, "Llavecita" no vuelve a salir en el inicio.
      c.finishBoot();
      await tester.pump();
      expect(find.byKey(const ValueKey('cajita-home')), findsOneWidget);
      expect(find.text(UiStrings.cjBrand), findsNothing);

      // Verificar color de fondo de la pantallita (paleta B Latón).
      final screenBox = tester.widget<Container>(find.byKey(const ValueKey('cajita-screen')));
      expect(screenBox.color, CajitaColors.bg);

      // Navegar con los botones físicos a Opciones › Dispositivo › Información.
      await tester.tap(find.byKey(const ValueKey('cajita-btn-down'))); // Opciones
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-btn-both')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-opt-device')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-opt-info')));
      await tester.pump();

      expect(find.byKey(const ValueKey('cajita-device-info')), findsOneWidget);
      expect(find.text(UiStrings.cjInfoBody), findsOneWidget);
    });
  });
}

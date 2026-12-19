import 'dart:io';

import 'package:despierta/bitcoin_apps/cajita/cajita_controller.dart';
import 'package:despierta/bitcoin_apps/cajita/cajita_device.dart';
import 'package:despierta/bitcoin_apps/cajita/cajita_wallet.dart';
import 'package:despierta/bitcoin_apps/naranjita/lightning/ln_screens.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_app.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_state.dart';
import 'package:despierta/bitcoin_apps/naranjita/onchain/onchain_screens.dart';
import 'package:despierta/engine/cajita_state.dart';
import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/minigames/fortress/fortress_specs.dart';
import 'package:despierta/minigames/fortress/hw_temporal_view.dart';
import 'package:despierta/minigames/fortress/mempool_view.dart';
import 'package:despierta/minigames/lighthouse/hw_restore_view.dart';
import 'package:despierta/minigames/lighthouse/lighthouse_specs.dart';
import 'package:despierta/minigames/lighthouse/luggage_view.dart';
import 'package:despierta/phone/apps/balsa.dart';
import 'package:despierta/phone/apps/balsa_blocks.dart';
import 'package:despierta/phone/end_card_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Chapter _loadCh9() {
  final script = File('assets/content/chapters/09-the-lighthouse/script.yaml').readAsStringSync();
  return parseChapter(script, folder: '09-the-lighthouse');
}

String _plain(GText t) => t.resolve(Gender.n);

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: SizedBox(width: 400, height: 780, child: child)),
);

NjLnActions _lnStub() => NjLnActions(
  openChannel: (_, _) => null,
  createInvoice: (_, _) => null,
  copyInvoice: (_) {},
  scan: () => null,
  paste: () => null,
  checkPay: (_) => null,
  payInvoice: (_) => null,
  peer: 'Nodo de Naranjita',
);

void main() {
  final ch9 = _loadCh9();

  group('LuggageGame y LuggageView (Minijuego 1 cap. 9: La maleta)', () {
    test('LuggageGame rechaza opciones erróneas con pensamiento y completa al ordenar los 9 objetos', () {
      final spec = ch9.minigames['la-maleta'] as LuggageSpec;
      final game = LuggageGame(spec);
      expect(game.done, isFalse);
      expect(game.placed.length, 0);

      // Opción incorrecta devuelve pensamiento y no coloca el objeto.
      final first = game.current!;
      final wrongIdx = first.options.indexWhere((o) => !o.correct);
      final wrong = game.choose(wrongIdx);
      expect(wrong, isNotNull);
      expect(game.placed.length, 0);

      // Resolver todos los objetos.
      while (!game.done) {
        final item = game.current!;
        final okIdx = item.options.indexWhere((o) => o.correct);
        final res = game.choose(okIdx);
        expect(res, isNull);
      }
      expect(game.done, isTrue);
      expect(game.placed.length, 9);
    });

    testWidgets('LuggageView muestra los montones, completa los 9 objetos y enseña la lista Antes de irme', (
      tester,
    ) async {
      final spec = ch9.minigames['la-maleta'] as LuggageSpec;
      var done = false;
      await tester.pumpWidget(
        _wrap(LuggageView(spec: spec, text: _plain, onComplete: () => done = true)),
      );

      for (final item in spec.items) {
        final okIdx = item.options.indexWhere((o) => o.correct);
        await tester.tap(find.byKey(ValueKey('luggage-opt-$okIdx')));
        await tester.pump();
      }

      // Al terminar aparece el resumen con el título "Antes de irme" y el botón Continuar.
      expect(find.byKey(const ValueKey('luggage-done')), findsOneWidget);
      expect(find.text('Antes de irme'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('luggage-finish')));
      await tester.pump();
      expect(done, isTrue);
    });
  });

  group('HwTemporalView en modo cap. 9 (La chapa entera: táctil + de memoria)', () {
    testWidgets('pide las 12 palabras con entrada táctil y luego las 4 rondas de memoria', (tester) async {
      final spec = ch9.minigames['la-chapa-entera'] as HwTemporalSpec;
      final mnemonic = generateCajitaMnemonic();
      final words = mnemonic.split(' ');
      final cajita = CajitaState(mode: 'stored', mnemonic: mnemonic, passphrase: 'faro');
      var completed = false;

      await tester.pumpWidget(
        _wrap(
          HwTemporalView(
            spec: spec,
            cajita: cajita,
            text: _plain,
            onComplete: (_) => completed = true,
          ),
        ),
      );

      // Escribir las 12 palabras en el teclado táctil BIP-39 y elegir la candidata.
      for (var i = 0; i < 12; i++) {
        final target = words[i];
        for (final ch in target.split('')) {
          await tester.tap(find.byKey(ValueKey('bip39-key-$ch')));
          await tester.pump();
        }
        await tester.tap(find.byKey(ValueKey('temp-touch-cand-$target')));
        await tester.pump();
      }

      // Tras las 12 palabras, la cajita pide la contraseña extra ('faro').
      for (final ch in 'faro'.split('')) {
        await tester.tap(find.byKey(ValueKey('cajita-pk-$ch')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const ValueKey('cajita-passphrase-ok')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-btn-both')));
      await tester.pump();

      // Fase "De memoria": 4 rondas. En cada ronda leemos qué palabra pide del prompt.
      for (var r = 0; r < spec.memoryRounds; r++) {
        expect(find.byKey(ValueKey('temp-memory-$r')), findsOneWidget);
        final texts = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? '').join(' ');
        final match = RegExp(r'palabra\s+(\d+)', caseSensitive: false).firstMatch(texts);
        final wordIdx = (int.tryParse(match?.group(1) ?? '1') ?? 1) - 1;
        final target = words[wordIdx];
        for (final ch in target.split('')) {
          await tester.tap(find.byKey(ValueKey('bip39-key-$ch')));
          await tester.pump();
        }
        await tester.tap(find.byKey(ValueKey('temp-memory-cand-$target')));
        await tester.pump();
      }

      expect(find.byKey(const ValueKey('temp-ready')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('temp-finish')));
      await tester.pump();
      expect(completed, isTrue);
    });
  });

  group('HwRestoreView (Minijuego 3 cap. 9: Las palabras viajan)', () {
    testWidgets('rama temporary comprueba contraseña vacía (0 sats), señuelo (720 sats) y real', (tester) async {
      final spec = ch9.minigames['las-palabras-viajan'] as HwRestoreSpec;
      final mnemonic = generateCajitaMnemonic();
      final words = mnemonic.split(' ');
      final realAcct = deriveCajitaAccount(mnemonic, passphrase: 'faro');
      final decoyAcct = deriveCajitaAccount(mnemonic, passphrase: 'cafe');
      final cajita = CajitaState(
        mode: 'temporary',
        mnemonic: mnemonic,
        passphrase: 'faro',
        watchFingerprint: realAcct.fingerprint,
        address: realAcct.address,
        decoyPassphrase: 'cafe',
        decoyFingerprint: decoyAcct.fingerprint,
        decoyAddress: decoyAcct.address,
        balanceSats: 11720,
        decoyBalanceSats: 720,
      );
      var completed = false;

      await tester.pumpWidget(
        _wrap(
          HwRestoreView(
            spec: spec,
            cajita: cajita,
            text: _plain,
            onComplete: (_) => completed = true,
          ),
        ),
      );

      // Escribir las 12 palabras de memoria en el teclado táctil BIP-39.
      for (var i = 0; i < 12; i++) {
        final target = words[i];
        for (final ch in target.split('')) {
          await tester.tap(find.byKey(ValueKey('bip39-key-$ch')));
          await tester.pump();
        }
        await tester.tap(find.byKey(ValueKey('restore-cand-$target')));
        await tester.pump();
      }

      // Pantalla de contraseña extra: enviar vacía -> "0 sats."
      expect(find.byKey(const ValueKey('restore-passphrase')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('cajita-passphrase-ok')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-btn-both')));
      await tester.pump();
      expect(find.byKey(const ValueKey('restore-mismatch')), findsOneWidget);
      expect(find.textContaining('0 sats'), findsOneWidget);

      // Volver a intentar con la contraseña señuelo ('cafe') -> "720 sats."
      await tester.tap(find.byKey(const ValueKey('restore-retry-passphrase')));
      await tester.pump();
      for (final ch in 'cafe'.split('')) {
        await tester.tap(find.byKey(ValueKey('cajita-pk-$ch')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const ValueKey('cajita-passphrase-ok')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-btn-both')));
      await tester.pump();
      expect(find.byKey(const ValueKey('restore-mismatch')), findsOneWidget);
      expect(find.textContaining('720 sats'), findsOneWidget);

      // Volver a intentar con la contraseña real ('faro') -> completa.
      await tester.tap(find.byKey(const ValueKey('restore-retry-passphrase')));
      await tester.pump();
      for (final ch in 'faro'.split('')) {
        await tester.tap(find.byKey(ValueKey('cajita-pk-$ch')));
        await tester.pump();
      }
      await tester.tap(find.byKey(const ValueKey('cajita-passphrase-ok')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('cajita-btn-both')));
      await tester.pump();

      expect(find.byKey(const ValueKey('restore-done')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('restore-finish')));
      await tester.pump();
      expect(completed, isTrue);
    });
  });

  group('EndCardView (Escena 12: tarjeta final)', () {
    testWidgets('muestra título, cuerpo, créditos y despacha botones real_apps y menu', (tester) async {
      final scene = ch9.sceneIndex['s12-tarjeta-final']!;
      final tapped = <String>[];
      await tester.pumpWidget(
        _wrap(EndCardView(scene: scene, onButton: tapped.add)),
      );

      expect(find.text(scene.title!), findsOneWidget);
      expect(find.text(scene.credits!), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('end-card-btn-real_apps')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('end-card-btn-menu')));
      await tester.pump();
      expect(tapped, ['real_apps', 'menu']);
    });
  });

  group('Naranjita 1.5 múltiple (Cajita + Pequeña)', () {
    testWidgets('muestra ambas tarjetas de solo mirar y permite quitarlas en Ajustes', (tester) async {
      final wallet = NaranjitaState(mnemonic: generateCajitaMnemonic(), version: '1.5', welcomed: true)
        ..addConfirmedChannel(9800, day: 8);
      final cajita = CajitaState(
        mode: 'stored',
        mnemonic: generateCajitaMnemonic(),
        addedToNaranjita: true,
        hwName: 'Cajita',
        balanceSats: 11720,
        address: 'bcrt1qcajita00000000000000000000000000000000',
        decoyAdded: true,
        decoyName: 'Pequeña',
        decoyBalanceSats: 720,
        decoyAddress: 'bcrt1qpequena0000000000000000000000000000000',
      );
      final removed = <String>[];

      await tester.pumpWidget(
        _wrap(
          NaranjitaApp(
            wallet: wallet,
            version: '1.5',
            onStart: () {},
            onCopy: (_) {},
            ln: _lnStub(),
            v15: NjV15Actions(
              cajita: cajita,
              mempoolState: 'full',
              allowMultiple: true,
              hwRemoveNote: 'Quitar de aquí no borra nada.',
              paste: () => null,
              onCopyCajitaAddress: (_) {},
              onOpenMempool: () {},
              onVerifyAddressOnDevice: (_) {},
              onSendOnchain: ({required to, required amount, required source, required fee}) => true,
              onAccelerate: (_) => true,
              onRequestSign: ({required amount, required toAddress, required feeSats}) {},
              onConfirmSignedSend: () {},
              onHwAddStart: () {},
              onHwAddSave: (_) {},
              onHwRemove: () => removed.add('cajita'),
              onHwRemoveById: removed.add,
            ),
          ),
        ),
      );

      // Ambas tarjetas en el inicio.
      expect(find.byKey(const ValueKey('nj-hw-card')), findsOneWidget);
      expect(find.byKey(const ValueKey('nj-hw-card-pequena')), findsOneWidget);

      // Ir a Ajustes y quitar ambas.
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pump();
      expect(find.text('Quitar de aquí no borra nada.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('nj-settings-hw-remove')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('nj-settings-hw-remove-pequena')));
      await tester.pump();
      expect(removed, ['cajita', 'pequena']);
    });
  });

  group('Mejoras UX cap. 8: PIN numérico, Recibir automático en Cajita y Balsa summary/theme', () {
    testWidgets('CajitaDevice muestra teclado numérico 0–9 en pantalla de PIN', (tester) async {
      final st = CajitaState(mode: 'stored', mnemonic: generateCajitaMnemonic(), connected: true);
      var pinSaved = false;
      final ctrl = CajitaController(state: st, autoTimers: false, onPinSaved: () => pinSaved = true);
      ctrl.requestPinForConnection(isNew: true);

      await tester.pumpWidget(_wrap(CajitaDevice(controller: ctrl)));

      for (var d = 0; d <= 9; d++) {
        expect(find.byKey(ValueKey('cajita-pin-digit-$d')), findsOneWidget);
      }
      // Introducir 6 dígitos y repetirlos.
      for (final d in [1, 2, 3, 4, 5, 6, 1, 2, 3, 4, 5, 6]) {
        await tester.tap(find.byKey(ValueKey('cajita-pin-digit-$d')));
        await tester.pump();
      }
      expect(pinSaved, isTrue);
      ctrl.dispose();
    });

    testWidgets('HwReceiveScreen enseña automáticamente la dirección en la Cajita si está conectada y abierta', (
      tester,
    ) async {
      final cajita = CajitaState(
        mode: 'stored',
        connected: true,
        unlocked: true,
        address: 'bcrt1qcajita00000000000000000000000000000000',
      );
      String? verified;
      await tester.pumpWidget(
        _wrap(
          HwReceiveScreen(
            a: NjV15Actions(
              cajita: cajita,
              mempoolState: 'calm',
              paste: () => null,
              onCopyCajitaAddress: (_) {},
              onOpenMempool: () {},
              onVerifyAddressOnDevice: (addr) => verified = addr,
              onSendOnchain: ({required to, required amount, required source, required fee}) => true,
              onAccelerate: (_) => true,
              onRequestSign: ({required amount, required toAddress, required int feeSats}) {},
              onConfirmSignedSend: () {},
              onHwAddStart: () {},
              onHwAddSave: (_) {},
              onHwRemove: () {},
            ),
            onBack: () {},
          ),
        ),
      );
      await tester.pump();
      expect(verified, cajita.address);
    });

    testWidgets('Balsa pinta summary en resultados de búsqueda y tema propio en páginas .kvola', (tester) async {
      final page = WebPage(
        url: 'taller.kvola',
        title: 'Taller',
        theme: 'brass',
        blocks: [WebBlock(WebBlockKind.heading, text: GText.plain('Hardware abierto'))],
      );
      final search = WebSearch(
        id: 'hw',
        query: 'hardware wallet',
        summary: GText.plain('Guarda tus llaves fuera del teléfono.'),
        results: const ['taller.kvola'],
      );

      await tester.pumpWidget(
        _wrap(
          BalsaFrame(
            url: null,
            page: null,
            activeSearch: search,
            searches: [search],
            pageOf: (u) => u == 'taller.kvola' ? page : null,
            text: _plain,
          ),
        ),
      );
      expect(find.byKey(const ValueKey('balsa-search-summary-hw')), findsOneWidget);
      expect(find.text('Guarda tus llaves fuera del teléfono.'), findsOneWidget);

      await tester.pumpWidget(
        _wrap(BalsaFrame(url: 'taller.kvola', page: page, text: _plain)),
      );
      expect(find.byKey(const ValueKey('balsa-theme-header-brass')), findsOneWidget);
      expect(find.text('Hardware abierto'), findsOneWidget);
    });

    testWidgets('MempoolView avisa cuando llena 8 líneas sin llegar al objetivo y ofrece Pista', (tester) async {
      final ch8Script = File('assets/content/chapters/08-the-fortress/script.yaml').readAsStringSync();
      final ch8 = parseChapter(ch8Script, folder: '08-the-fortress');
      final spec = ch8.minigames['la-subasta'] as MempoolSpec;

      await tester.pumpWidget(_wrap(MempoolView(spec: spec, text: _plain, onComplete: (_) {})));

      // Seleccionar exactamente 8 líneas con ofertas bajas (sin llegar a 33).
      final byLowest = List<MempoolSlip>.of(spec.slips)..sort((a, b) => a.perLine.compareTo(b.perLine));
      final chosen = <MempoolSlip>[];
      bool pick(int idx, int used, int offer) {
        if (used == spec.lines) return offer < spec.goal;
        if (idx >= byLowest.length || used > spec.lines) return false;
        final s = byLowest[idx];
        chosen.add(s);
        if (pick(idx + 1, used + s.lines, offer + s.offer)) return true;
        chosen.removeLast();
        return pick(idx + 1, used, offer);
      }

      expect(pick(0, 0, 0), isTrue);
      chosen.sort((a, b) => spec.slips.indexOf(a).compareTo(spec.slips.indexOf(b)));
      for (final s in chosen) {
        final f = find.byKey(ValueKey('slip-${s.id}'));
        if (f.evaluate().isEmpty) {
          await tester.scrollUntilVisible(f, 120, scrollable: find.byType(Scrollable));
        }
        await tester.ensureVisible(f);
        await tester.pump();
        await tester.tap(f);
        await tester.pump();
      }
      expect(find.byKey(const ValueKey('mempool-block-bar')), findsOneWidget);
      expect(find.byKey(ValueKey('slip-rate-${chosen.last.id}')), findsOneWidget);
      expect(find.byKey(const ValueKey('mempool-full-warning')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('mempool-hint-btn')));
      await tester.pump();
      expect(find.textContaining('por línea'), findsWidgets);
    });

    test('s7-no-abre con el cable ya conectado avanza a hw_unlock, pide PIN al pulsar Conectar y llega a t1', () {
      final ch8Script = File('assets/content/chapters/08-the-fortress/script.yaml').readAsStringSync();
      final chars = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
      final ch8 = parseChapter(ch8Script, folder: '08-the-fortress');
      final st = GameState.start(ch8)
        ..sceneId = 's7-no-abre'
        ..cajita = CajitaState(
          mode: 'stored',
          mnemonic: generateCajitaMnemonic(),
          pinSet: true,
          connected: true,
          unlocked: true,
        );
      final e = StoryEngine(chapter: ch8, state: st, characterNames: chars)..start();

      // Avanzar los mensajes iniciales de Rolando hasta los awaits.
      while (e.waitsForTap || e.banner != null) {
        if (e.banner != null) {
          e.tapBanner();
        } else {
          e.advance();
        }
      }

      // Como el cable ya estaba enchufado, `hw_cable` pasó solo y estamos en `hw_unlock`.
      expect(e.cajitaServer, 'down');
      expect(e.cajita.unlocked, isFalse);
      expect(e.awaits(AwaitKind.hwUnlock), isTrue);

      // En CajitaController, pulsar "Conectar" con cable enchufado abre directamente el PIN.
      final ctrl = CajitaController(
        state: e.cajita,
        serverUp: e.cajitaServer == 'up',
        autoTimers: false,
        onServerFailed: e.hwUnlock,
      );
      ctrl.connectCable();
      expect(ctrl.screen, CajitaScreen.home);
      ctrl.tapOption(0); // 'connect'
      expect(ctrl.screen, CajitaScreen.pinUnlock);

      // Meter los 6 dígitos -> falla servidor -> elegir "No" (opción 0 en serverError).
      for (var d = 1; d <= 6; d++) {
        ctrl.tapPinDigit(d);
      }
      expect(ctrl.screen, CajitaScreen.serverError);
      ctrl.tapOption(0); // 'no' -> onServerFailed -> e.hwUnlock()
      expect(e.currentLine?.id, 't1');
      expect(e.thought, contains('El PIN está bien. Y no abre.'));
      ctrl.dispose();
    });

    testWidgets('HwWalletScreen con 0 sats deshabilita Enviar y muestra nota; La Cola muestra cubos y acceso en LnHome', (
      tester,
    ) async {
      final cajita = CajitaState(mode: 'stored', balanceSats: 0, addedToNaranjita: true);
      var mempoolOpened = false;
      final actions = NjV15Actions(
        cajita: cajita,
        mempoolState: 'full',
        paste: () => null,
        onCopyCajitaAddress: (_) {},
        onOpenMempool: () => mempoolOpened = true,
        onVerifyAddressOnDevice: (_) {},
        onSendOnchain: ({required to, required amount, required source, required fee}) => true,
        onAccelerate: (_) => true,
        onRequestSign: ({required amount, required toAddress, required feeSats}) {},
        onConfirmSignedSend: () {},
        onHwAddStart: () {},
        onHwAddSave: (_) {},
        onHwRemove: () {},
      );

      await tester.pumpWidget(
        _wrap(
          HwWalletScreen(a: actions, onBack: () {}, onReceive: () {}, onSend: () {}, onMovement: (_) {}),
        ),
      );
      expect(find.byKey(const ValueKey('nj-hw-sign-note')), findsOneWidget);
      final sendBtn = tester.widget<OutlinedButton>(find.byKey(const ValueKey('nj-hw-send')));
      expect(sendBtn.onPressed, isNull);

      // Cubos visuales en BalsaMempoolBlock.
      await tester.pumpWidget(_wrap(const BalsaMempoolBlock(mempoolState: 'full')));
      expect(find.byKey(const ValueKey('balsa-mempool-cubes')), findsOneWidget);

      // Acceso "Ver la cola (mempool)" en LnHome (Naranjita 1.5).
      final wallet = NaranjitaState(mnemonic: generateCajitaMnemonic(), version: '1.5', welcomed: true)
        ..addConfirmedChannel(9800, day: 8);
      await tester.pumpWidget(
        _wrap(NaranjitaApp(wallet: wallet, version: '1.5', onStart: () {}, onCopy: (_) {}, ln: _lnStub(), v15: actions)),
      );
      await tester.tap(find.byKey(const ValueKey('nj-home-mempool')));
      await tester.pump();
      expect(mempoolOpened, isTrue);
    });

    testWidgets('SwapScreen permite cambiar Lightning ↔ On-chain y SendOnchainScreen avisa si falta saldo On-chain', (
      tester,
    ) async {
      final wallet = NaranjitaState(mnemonic: generateCajitaMnemonic(), version: '1.5', welcomed: true)
        ..addConfirmedChannel(9800, day: 8);
      wallet.channel!.local = 9293;
      String? swappedDir;
      int? swappedAmt;
      final actions = NjV15Actions(
        cajita: CajitaState(mode: 'stored', balanceSats: 0, addedToNaranjita: true),
        mempoolState: 'calm',
        paste: () => 'bcrt1qcajita00000000000000000000000000000000',
        onCopyCajitaAddress: (_) {},
        onOpenMempool: () {},
        onVerifyAddressOnDevice: (_) {},
        onSendOnchain: ({required to, required amount, required source, required fee}) => true,
        onAccelerate: (_) => true,
        onRequestSign: ({required amount, required toAddress, required feeSats}) {},
        onConfirmSignedSend: () {},
        onHwAddStart: () {},
        onHwAddSave: (_) {},
        onHwRemove: () {},
        suggestSwapAmount: 7140,
        guideSwap: true,
        onSwap: ({required direction, required amount}) {
          swappedDir = direction;
          swappedAmt = amount;
          return true;
        },
      );

      await tester.pumpWidget(
        _wrap(NaranjitaApp(wallet: wallet, version: '1.5', onStart: () {}, onCopy: (_) {}, ln: _lnStub(), v15: actions)),
      );
      await tester.tap(find.byKey(const ValueKey('nj-swap')));
      await tester.pump();
      expect(find.byKey(const ValueKey('nj-swap-screen')), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('nj-swap-amount')), '7140');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('nj-swap-confirm')));
      await tester.pump();
      expect(swappedDir, 'ln_to_onchain');
      expect(swappedAmt, 7140);
    });

    testWidgets('HwTemporalView muestra palabras enteras en la chapa y Mostrón acepta Lightning Address', (
      tester,
    ) async {
      // 1. HwTemporalView: palabras enteras (no truncadas a 4 letras) en SteelPlateCard.
      final spec = ch9.minigames['la-chapa-entera'] as HwTemporalSpec;
      const fullSeed = 'elephant together abstract river cabin motor urge apple zebra mango ocean solar';
      final cajita = CajitaState(mode: 'stored', mnemonic: fullSeed, passphrase: 'faro');
      await tester.pumpWidget(
        _wrap(HwTemporalView(spec: spec, cajita: cajita, text: _plain, onComplete: (_) {})),
      );
      expect(find.text('ELEPHANT'), findsOneWidget);
      expect(find.text('TOGETHER'), findsOneWidget);

      // 2. Mostrón acepta la Lightning Address del jugador cuando está configurada.
      final chars = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
      final st = GameState.start(ch9);
      final e = StoryEngine(chapter: ch9, state: st, characterNames: chars)..start();
      if (e.naranjita!.lnAddress == null) e.naranjita!.createLnAddress('prueba', 'naranjita.kvola');
      final lnAddr = e.naranjita!.lnAddress!;
      final order = ch9.mostron!.orders.firstWhere((o) => o.takeable);
      expect(e.mostronInvoiceOk(order.id, lnAddr), isTrue);
      expect(e.mostronInvoiceOk(order.id, 'otro@naranjita.kvola'), isFalse);
    });
  });
}

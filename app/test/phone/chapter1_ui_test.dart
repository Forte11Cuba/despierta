// Capítulo 1 en la interfaz: minijuegos, Naranjita, Apklisto con la copia, desinstalar, pegar y
// enviar, la libreta, "Mis notas" y el paso del Prólogo al capítulo 1.

import 'dart:convert';

import 'package:despierta/bitcoin_apps/naranjita/address_view.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_app.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_state.dart';
import 'package:despierta/bitcoin_apps/naranjita/wallet/naranjita_wallet.dart';
import 'package:despierta/bitcoin_apps/naranjita/wallet/scam_address.dart';
import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/main.dart';
import 'package:despierta/minigames/barter/barter_game.dart';
import 'package:despierta/minigames/barter/barter_view.dart';
import 'package:despierta/minigames/auction/auction_game.dart';
import 'package:despierta/minigames/auction/auction_view.dart';
import 'package:despierta/phone/apps/copy_app.dart';
import 'package:despierta/phone/apps/settings.dart' show LaterQuiz;
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engine/chapter1_test.dart' show Ch1Driver, CopyPlan, loadChapter1, prologueEnd;
import '../engine/prologue_test.dart' show loadPrologue;

const _abandon = 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';

String _t(GText g) => g.resolve(Gender.f);

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: SizedBox(width: 360, height: 760, child: child)),
);

void main() {
  final ch1 = loadChapter1();
  final barter = ch1.minigames['barter']! as BarterSpec;
  final press = ch1.minigames['press']! as AuctionSpec;

  Future<void> setPhone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(720, 1520);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  group('El trueque', () {
    String neighborText(String id, GText Function(BarterNeighbor) f) =>
        _t(f(barter.neighbors.firstWhere((n) => n.id == id)));

    // La vista de tarjetas (`view: cards`) sigue siendo la de por defecto: se prueba con los datos
    // del capítulo 1 como si no llevaran `view: chat`.
    final cards = BarterSpec(
      labels: {...barter.labels, 'wants': const GText.plain('Quiere')},
      items: barter.items,
      start: barter.start,
      goal: barter.goal,
      neighbors: barter.neighbors,
      deadEndText: barter.deadEndText,
      deadEndButton: barter.deadEndButton,
      hints: barter.chatHints.last.levels,
    );

    Future<void> offer(WidgetTester tester, String who, String item, {int qty = 1}) async {
      await tapKey(tester, 'barter-neighbor-$who');
      await tapKey(tester, 'barter-offer');
      await tapKey(tester, 'barter-give-$item');
      if (find.byKey(const ValueKey('barter-qty')).evaluate().isNotEmpty) {
        for (var i = 1; i < qty; i++) {
          await tester.tap(find.byKey(const ValueKey('barter-plus')));
          await tester.pump();
        }
        await tapKey(tester, 'barter-offer-qty');
      }
    }

    testWidgets('tarjetas: el camino bueno, preguntar, tres cambios y el pollo', (tester) async {
      await setPhone(tester);
      var done = 0;
      await tester.pumpWidget(_host(BarterView(spec: cards, text: _t, onComplete: () => done++)));
      expect(find.text('Cambios: 0'), findsOneWidget);
      expect(find.text('Quiere: ?'), findsNWidgets(barter.neighbors.length));
      await tapKey(tester, 'barter-neighbor-yunior');
      await tapKey(tester, 'barter-ask');
      expect(find.text(neighborText('yunior', (n) => n.ask)), findsOneWidget);
      await offer(tester, 'yunior', 'lampara');
      expect(find.text(neighborText('yunior', (n) => n.refuse)), findsOneWidget);
      await offer(tester, 'rolando', 'lampara');
      expect(find.text('Cambios: 1'), findsOneWidget);
      await offer(tester, 'mayra', 'huevos', qty: 3);
      expect(find.text(neighborText('mayra', (n) => n.tooFew!)), findsOneWidget);
      await offer(tester, 'mayra', 'huevos', qty: 6);
      expect(find.text('Cambios: 2'), findsOneWidget);
      await offer(tester, 'yunior', 'cafe');
      expect(find.text('Cambios: 3'), findsOneWidget);
      await tester.tapAt(const Offset(180, 300));
      expect(done, 1);
      await tester.pump(const Duration(seconds: 20));
    });

    // El aro que late sobre las publicaciones no deja que pumpAndSettle termine: se avanza a mano.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    Future<void> tp(WidgetTester tester, String key) async {
      await tester.tap(find.byKey(ValueKey(key)));
      await settle(tester);
    }

    // --- El trueque en el teléfono (`view: chat`, script.md §12.3.1) ---

    Future<GameController> atBarter(WidgetTester tester) async {
      final st = GameState.continueFrom(prologueEnd(loadPrologue(), 0), loadPrologue(), ch1);
      final store = MemorySaveStore()..files['save'] = jsonEncode(st.toJson());
      final c = (await tester.runAsync(() => GameController.load(store: store)))!;
      await setPhone(tester);
      await tester.pumpWidget(DespiertaApp(controller: c));
      final d = Ch1Driver(c.engine);
      for (var i = 0; i < 400 && !c.engine.awaits(AwaitKind.barter); i++) {
        d.step();
      }
      expect(c.engine.awaits(AwaitKind.barter), isTrue);
      // A la lista de chats y al grupo de compraventa.
      final e = c.engine;
      while (e.screenApp != 'home') {
        e.goBack();
      }
      e.openApp('teveotodus');
      e.openChat('n:${barter.group}');
      await settle(tester);
      return c;
    }

    Future<void> chatOffer(WidgetTester tester, String item, {int qty = 1}) async {
      await tp(tester, 'barter-offer');
      await tp(tester, 'barter-give-$item');
      for (var i = 1; i < qty; i++) {
        await tester.tap(find.byKey(const ValueKey('barter-plus')));
        await tester.pump();
      }
      await tp(tester, 'barter-send');
    }

    Future<void> openPrivate(WidgetTester tester, GameController c, String name) async {
      final e = c.engine;
      if (e.openChatKey != 'n:${barter.group}') {
        e.goBack();
        e.openChat('n:${barter.group}');
        await settle(tester);
      }
      // Tocar una publicación del vecino abre su privado.
      final post = e.conversation('n:${barter.group}')!.messages.lastWhere((m) => m.sender == name);
      final bubble = find.byKey(ValueKey('bubble-${post.serial}'));
      if (bubble.evaluate().isEmpty) {
        await tester.scrollUntilVisible(bubble, 300, scrollable: find.byType(Scrollable).last);
      }
      await tp(tester, 'bubble-${post.serial}');
      expect(e.conversation(e.openChatKey)!.name, name);
    }

    testWidgets('en el teléfono: publicaciones con foto, privados, preguntar, ofrecer, entregas y el pollo', (
      tester,
    ) async {
      final c = await atBarter(tester);
      final e = c.engine;
      expect(find.byKey(const ValueKey('photo-huevos')), findsOneWidget);
      expect(find.byKey(const ValueKey('photo-cafe')), findsOneWidget);
      await openPrivate(tester, c, 'Rolando');
      expect(find.byKey(const ValueKey('barter-bar')), findsOneWidget);
      expect(find.byKey(const ValueKey('barter-counter-0')), findsOneWidget);
      await tp(tester, 'barter-ask');
      expect(find.text(_t(barter.labels['ask_message']!)), findsOneWidget);
      expect(find.text(neighborText('rolando', (n) => n.ask)), findsOneWidget);
      await chatOffer(tester, 'lampara');
      expect(find.byKey(const ValueKey('handover')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('barter-handover')));
      await settle(tester);
      // Indivisible: el pie es solo su nombre, sin cantidad.
      expect(find.text(_t(barter.items['lampara']!.label)), findsOneWidget);
      expect(find.byKey(const ValueKey('barter-counter-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('barter-bag-huevos-10')), findsOneWidget);
      // Volver a escribirle: dice `done` y los botones se apagan.
      e.goBack();
      e.openChat('n:Rolando');
      await settle(tester);
      expect(find.text(neighborText('rolando', (n) => n.done!)), findsOneWidget);
      expect(tester.widget<OutlinedButton>(find.byKey(const ValueKey('barter-ask'))).onPressed, isNull);

      await openPrivate(tester, c, 'Mayra');
      await chatOffer(tester, 'huevos', qty: 3);
      expect(find.text('3 ${_t(barter.items['huevos']!.label)}'), findsOneWidget);
      expect(find.text(neighborText('mayra', (n) => n.tooFew!)), findsOneWidget);
      await chatOffer(tester, 'huevos', qty: 8);
      await tester.tap(find.byKey(const ValueKey('barter-handover')));
      await settle(tester);
      expect(find.text(neighborText('mayra', (n) => n.tooMany!)), findsOneWidget);
      expect(find.byKey(const ValueKey('barter-bag-huevos-4')), findsOneWidget);
      expect(e.state.barter, isNotNull, reason: 'El trueque a mitad se guarda');

      e.goBack();
      e.openChat('n:Yunior');
      await settle(tester);
      await chatOffer(tester, 'cafe');
      await tester.tap(find.byKey(const ValueKey('barter-handover')));
      await settle(tester);
      expect(e.awaits(AwaitKind.barter), isFalse);
      expect(e.state.barter, isNull);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 30));
    });

    testWidgets('en el teléfono: la trampa de Mercy, callejón sin salida y empezar otra vez', (tester) async {
      final c = await atBarter(tester);
      final e = c.engine;
      await openPrivate(tester, c, 'Mercy');
      await chatOffer(tester, 'lampara');
      expect(find.byKey(const ValueKey('barter-offer-thought')), findsOneWidget);
      await tp(tester, 'barter-offer-accept');
      await tester.tap(find.byKey(const ValueKey('barter-handover')));
      await settle(tester);
      expect(find.text(_t(barter.deadEndText)), findsOneWidget);
      await tp(tester, 'barter-restart');
      expect(find.byKey(const ValueKey('barter-dead-end')), findsNothing);
      expect(e.barter!.game.bag, barter.start);
      expect(find.byKey(const ValueKey('barter-counter-0')), findsOneWidget);
      expect(e.conversation('n:Mercy')!.messages.last.isSeparator, isTrue);
      await tester.pump(const Duration(seconds: 30));
    });

    testWidgets('en el teléfono: pistas según la jaba, a los 27 s, y la siguiente al cerrar', (tester) async {
      final c = await atBarter(tester);
      final e = c.engine;
      final lamp = barter.chatHints.firstWhere((h) => h.item == 'lampara');
      expect(e.hint, _t(lamp.levels[0]));
      await tester.pump(const Duration(seconds: 20));
      expect(c.hintPulse.value, isFalse);
      await tester.pump(const Duration(seconds: 8));
      await tester.pump();
      // A los 25–30 s el "?" late; la pista sale al tocarlo.
      expect(c.hintPulse.value, isTrue);
      expect(find.byKey(const ValueKey('hint-bubble')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('hint-button')));
      await tester.pump();
      expect(find.text(_t(lamp.levels[0])), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('hint-bubble')));
      await settle(tester);
      expect(e.hint, _t(lamp.levels[1]));
      await tester.pump(const Duration(seconds: 30));
    });

    test('el objetivo se puede alcanzar y no hay cifras fijas en el código', () {
      expect(barterGoalReachable(barter), isTrue);
      final g = BarterGame(barter);
      final rolando = barter.neighbors.firstWhere((n) => n.id == 'rolando');
      expect(g.offer(rolando, 'lampara', 1), OfferResult.accepted);
      expect(g.bag['huevos'], rolando.has.qty, reason: 'La cantidad viene del guion');
    });
  });

  group('La imprenta y la subasta', () {
    String label(String k) => _t(press.labels[k]!);
    String name(AuctionBidder b) => b.player ? label('you') : _t(b.name!);

    test('el motor no calcula: precio, ganadores y bolsillos salen tal cual del guion', () {
      final g = AuctionGame(press);
      final auctions = <AuctionStep>[];
      for (var i = 0; i < 300 && !g.finished; i++) {
        switch (g.waitingButton) {
          case AuctionStepKind.predict:
            g.choose(0);
          case AuctionStepKind.print:
            final s = g.current!;
            g.print();
            for (final e in s.numbers.pocket.entries) {
              expect(g.pocket[e.key], e.value);
            }
          case AuctionStepKind.auction:
            final s = g.current!;
            auctions.add(s);
            g.auction();
            expect(g.price, s.numbers.price);
            expect(g.result!.winners, s.winners.toSet());
            g.tap();
          case AuctionStepKind.buy:
            final s = g.current!;
            g.buy();
            expect(g.goods, s.numbers.goods);
            expect(g.bag, s.numbers.bag);
            expect(g.pocket[press.player.id], s.numbers.pocket[press.player.id]);
            g.tap();
          case AuctionStepKind.finish:
            g.finish();
          default:
            g.tap();
        }
      }
      expect(g.finished, isTrue);
      final all = [for (final ph in press.phases) ...ph.steps.where((s) => s.kind == AuctionStepKind.auction)];
      expect(auctions, all, reason: 'Todas las subastas del guion, en orden');
    });

    Future<int> playThrough(WidgetTester tester, {bool still = false, int Function()? done}) async {
      var prints = 0;
      final auctions = [for (final ph in press.phases) ...ph.steps.where((s) => s.kind == AuctionStepKind.auction)];
      var a = 0;
      for (var i = 0; i < 300 && done!() == 0; i++) {
        if (find.byKey(const ValueKey('auction-predict-0')).evaluate().isNotEmpty) {
          final predict = press.phases.expand((p) => p.steps).firstWhere((s) => s.kind == AuctionStepKind.predict);
          await tapKey(tester, 'auction-predict-${predict.options.indexWhere((o) => o.correct)}');
        } else if (find.byKey(const ValueKey('auction-print')).evaluate().isNotEmpty) {
          prints++;
          await tapKey(tester, 'auction-print');
        } else if (find.byKey(const ValueKey('auction-bid')).evaluate().isNotEmpty ||
            find.byKey(const ValueKey('auction-watch')).evaluate().isNotEmpty) {
          final step = auctions[a++];
          final bids = step.bidders == null || step.bidders!.contains(press.player.id);
          expect(find.byKey(ValueKey(bids ? 'auction-bid' : 'auction-watch')), findsOneWidget);
          await tapKey(tester, bids ? 'auction-bid' : 'auction-watch');
          // Tras la subasta: el precio del guion y "Se lleva uno" / "Sin pollo" en cada tarjeta que puja.
          expect(
            find.descendant(
              of: find.byKey(const ValueKey('auction-price')),
              matching: find.text('${step.numbers.price}'),
            ),
            findsOneWidget,
          );
          for (final b in press.bidders) {
            final card = find.byKey(ValueKey('auction-card-${b.id}'));
            expect(find.descendant(of: card, matching: find.text(name(b))), findsOneWidget);
            final pujando = step.bidders == null || step.bidders!.contains(b.id);
            final mark = step.winners.contains(b.id) ? label('won') : label('lost');
            expect(find.descendant(of: card, matching: find.text(mark)), pujando ? findsOneWidget : findsNothing);
          }
          if (step.text != null) expect(find.text(_t(step.text!)), findsOneWidget);
        } else if (find.byKey(const ValueKey('auction-buy')).evaluate().isNotEmpty) {
          await tapKey(tester, 'auction-buy');
          expect(find.byKey(const ValueKey('auction-bag')), findsOneWidget);
        } else if (find.byKey(const ValueKey('auction-finish')).evaluate().isNotEmpty) {
          await tapKey(tester, 'auction-finish');
        } else {
          await tester.tapAt(const Offset(180, 200));
          if (still) {
            await tester.pump();
          } else {
            await tester.pumpAndSettle();
          }
        }
        expect(find.textContaining('CUP'), findsNothing, reason: 'Pesos del barrio, nunca CUP');
      }
      expect(a, auctions.length);
      return prints;
    }

    testWidgets('las dos fases caben en 360 dp: pujar, predecir, imprimir, mirar, ir a la placita y terminar', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      var done = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AuctionView(spec: press, text: _t, onComplete: () => done++),
          ),
        ),
      );
      final start = press.phases.first.start;
      expect(find.text('${label('goods')}: ${start.goods}'), findsOneWidget);
      expect(find.byIcon(Icons.set_meal_outlined), findsNWidgets(start.goods!));
      expect(find.text('${start.pocket[press.player.id]} ${label('money')}'), findsWidgets);
      final prints = await playThrough(tester, done: () => done);
      expect(done, 1);
      expect(prints, press.phases.expand((p) => p.steps).where((s) => s.kind == AuctionStepKind.print).length);
      await tester.pump(const Duration(seconds: 20));
    });

    testWidgets('con animaciones reducidas, el precio cambia sin goteo y con la flecha', (tester) async {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      var done = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(360, 640), disableAnimations: true),
            child: Scaffold(
              body: AuctionView(spec: press, text: _t, onComplete: () => done++),
            ),
          ),
        ),
      );
      await playThrough(tester, still: true, done: () => done);
      expect(done, 1);
      await tester.pump(const Duration(seconds: 20));
    });

    testWidgets('la pista del botón sale a los 15 s', (tester) async {
      await setPhone(tester);
      await tester.pumpWidget(_host(AuctionView(spec: press, text: _t, onComplete: () {})));
      for (var i = 0; i < 20 && find.byKey(const ValueKey('auction-bid')).evaluate().isEmpty; i++) {
        await tester.tapAt(const Offset(180, 200));
        await tester.pumpAndSettle();
      }
      expect(find.byKey(const ValueKey('auction-hint-text')), findsNothing);
      await tester.pump(auctionHintDelay);
      expect(find.text(_t(press.hints['bid']!)), findsOneWidget);
    });
  });

  group('Naranjita Max', () {
    final copy = ch1.phone.store.expand((s) => s.copies).firstWhere((c) => c.id == 'naranjita-max');

    testWidgets('screen.address: dirección del estafador en grupos de 4, sin Copiar; el botón no hace nada', (
      tester,
    ) async {
      await setPhone(tester);
      expect(copy.screenAddress, isTrue, reason: 'El guion pide la dirección');
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied.add('${call.arguments}');
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await tester.pumpWidget(_host(CopyAppScreen(copy: copy)));
      expect(find.text(copy.screenText), findsOneWidget);
      final shown = tester.widget<Text>(find.byKey(const ValueKey('address-text'))).textSpan!.toPlainText();
      expect(shown, addressGroups(scamAddress).join(' '));
      expect(isGameAddress(scamAddress), isTrue);
      expect(scamAddress, isNot(deriveRegtestAddress(_abandon)));
      expect(find.textContaining('Copiar'), findsNothing);
      expect(find.byType(SelectableText), findsNothing);
      await tester.longPress(find.byKey(const ValueKey('address-text')));
      await tapKey(tester, 'copy-app-button');
      await tester.pump(const Duration(seconds: 3));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text(copy.screenButton), findsOneWidget);
      expect(copied, isEmpty, reason: 'Nada llega al portapapeles');
    });
  });

  group('Naranjita', () {
    test('sats: singular y plural', () {
      expect(UiStrings.sats(1), '1 sat');
      expect(UiStrings.sats(0), '0 sats');
      expect(UiStrings.sats(21000), '21\u00A0000 sats');
    });

    testWidgets('bienvenida, inicio, Recibir y Ajustes, todas con la banda del Simulador', (tester) async {
      await setPhone(tester);
      final w = NaranjitaState(mnemonic: _abandon, address: deriveRegtestAddress(_abandon));
      var started = 0;
      String? copied;
      Widget app() =>
          _host(NaranjitaApp(wallet: w, version: '1.0', onStart: () => started++, onCopy: (a) => copied = a));
      await tester.pumpWidget(app());
      expect(find.text('Naranjita 1.0'), findsOneWidget);
      // Sin banda del Simulador (9 dic 2026): el aviso va en Ajustes › Acerca de.
      expect(find.byKey(const ValueKey('naranjita-band')), findsNothing);
      await tapKey(tester, 'naranjita-start');
      expect(started, 1);
      w.welcomed = true;
      await tester.pumpWidget(app());
      expect(find.text('0 sats'.replaceAll('0 ', '0 ')), findsOneWidget);
      expect(find.textContaining('USD'), findsNothing);
      expect(find.textContaining('CUP'), findsNothing);
      await tapKey(tester, 'naranjita-receive');
      // La dirección en grupos de 4.
      final shown = tester.widget<Text>(find.byKey(const ValueKey('address-text'))).textSpan!.toPlainText();
      expect(shown, 'bcrt 1q6r z28m cfax tmd6 v789 l9rr lrus dprr 9pz3 cppk');
      await tapKey(tester, 'naranjita-copy');
      expect(copied, w.address);
      expect(find.text('Dirección copiada'), findsOneWidget);
      await tester.tap(find.byTooltip('Atrás'));
      await tester.pumpAndSettle();
      await tapKey(tester, 'naranjita-settings');
      expect(find.textContaining('Versión 1.0 · Recibir.'), findsOneWidget);
      // Movimientos: Pendiente y después Confirmado.
      w.movements.add(NaranjitaMovement(21000));
      await tester.tap(find.byTooltip('Atrás'));
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('Pendiente'), findsOneWidget);
      expect(find.text('0 sats'), findsOneWidget);
      w.movements.single.confirmed = true;
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('Confirmado'), findsOneWidget);
      expect(find.text('21 000 sats'), findsOneWidget);
    });
  });

  group('El teléfono en el capítulo 1', () {
    Future<GameController> bootAt(WidgetTester tester, GameState state) async {
      final store = MemorySaveStore()..files['save'] = jsonEncode(state.toJson());
      final c = (await tester.runAsync(() => GameController.load(store: store)))!;
      await setPhone(tester);
      await tester.pumpWidget(DespiertaApp(controller: c));
      return c;
    }

    GameState start(int salto) => GameState.continueFrom(prologueEnd(loadPrologue(), salto), loadPrologue(), ch1);

    for (final plan in [CopyPlan.ignore, CopyPlan.open, CopyPlan.installOnly]) {
      testWidgets('el capítulo 1 entero se pinta sin errores, copia: ${plan.name}', (tester) async {
        final c = await bootAt(tester, start(plan.index % 3));
        expect(c.engine.chapter.id, ch1.id);
        final d = Ch1Driver(c.engine, plan: plan);
        for (var i = 0; i < 1500 && c.engine.phase != Phase.ended; i++) {
          // La dirección se deriva en otro isolate: se espera en tiempo real.
          if (c.engine.naranjita != null && c.engine.naranjita!.address == null) {
            await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
            continue;
          }
          d.step();
          await tester.pump(const Duration(milliseconds: 60));
          expect(tester.takeException(), isNull, reason: '${c.engine.scene.id}/${c.engine.currentLine?.id}');
        }
        expect(c.engine.phase, Phase.ended);
        expect(c.engine.naranjita!.balance, 21000);
        await tester.pump(const Duration(seconds: 4));
      });
    }

    testWidgets('Apklisto: la copia arriba como anuncio, versión, Descargando… e Instalando…', (tester) async {
      final c = await bootAt(tester, start(0));
      final e = c.engine;
      final d = Ch1Driver(e);
      for (var i = 0; i < 1500 && !e.awaits(AwaitKind.install); i++) {
        d.step();
      }
      e.goBack();
      e.openApp('apklisto');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('apklisto-search')));
      await tester.enterText(find.byKey(const ValueKey('apklisto-search')), 'Naranjita');
      await tester.pump();
      final copyTop = tester.getTopLeft(find.byKey(const ValueKey('apklisto-suggest-naranjita-max'))).dy;
      final goodTop = tester.getTopLeft(find.byKey(const ValueKey('apklisto-suggest-naranjita'))).dy;
      expect(copyTop, lessThan(goodTop), reason: 'La copia sale arriba, como anuncio');
      expect(find.text('Anuncio'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('apklisto-suggest-naranjita-max')));
      await tester.pump();
      expect(find.byKey(const ValueKey('apklisto-detail-ad')), findsOneWidget);
      // Atrás cierra primero la ficha (vuelve a la búsqueda) y después sale de Apklisto. La
      // búsqueda se recuerda al volver (T-024).
      await tester.tap(find.byKey(const ValueKey('apklisto-detail-back')));
      await tester.pump();
      expect(find.byKey(const ValueKey('apklisto-detail-ad')), findsNothing);
      expect(e.screenApp, 'apklisto');
      e.goBack();
      await tester.pump();
      expect(find.byKey(const ValueKey('apklisto-search')), findsNothing);
      e.openApp('apklisto');
      await tester.pump();
      expect(find.widgetWithText(TextField, 'Naranjita'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('apklisto-search')), 'Naranjit');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('apklisto-suggest-naranjita')));
      await tester.pump();
      expect(find.text('Versión 1.0'), findsOneWidget);
      expect(find.text('Equipo Naranjita'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('apklisto-install')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Descargando…'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2000));
      expect(find.text('Instalando…'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pump();
      expect(e.isInstalled('naranjita'), isTrue);
      // Instalada la buena, la copia ya no se ofrece.
      expect(find.byKey(const ValueKey('apklisto-open')), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('desinstalar la copia: mantener pulsado el icono → Desinstalar → confirmar', (tester) async {
      final c = await bootAt(tester, start(0));
      final e = c.engine;
      final d = Ch1Driver(e, plan: CopyPlan.installOnly);
      for (var i = 0; i < 2000 && !e.awaits(AwaitKind.uninstall); i++) {
        d.step();
      }
      expect(e.isInstalled('naranjita-max'), isTrue);
      e.goBack();
      e.goBack();
      await tester.pump();
      expect(e.screenApp, 'home');
      // En una app normal, Desinstalar sale deshabilitado y mantener pulsado no la abre.
      await tester.longPress(find.byKey(const ValueKey('home-tuzona')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.widget<PopupMenuItem<String>>(find.byKey(const ValueKey('home-menu-uninstall'))).enabled, isFalse);
      await tester.tapAt(const Offset(5, 5));
      await tester.pump(const Duration(milliseconds: 400));
      expect(e.screenApp, 'home');
      await tester.longPress(find.byKey(const ValueKey('home-naranjita-max')));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Desinstalar'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('¿Desinstalar Naranjita Max?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('uninstall-confirm')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(e.isInstalled('naranjita-max'), isFalse);
      expect(find.byKey(const ValueKey('home-naranjita-max')), findsNothing);
      expect(e.awaits(AwaitKind.uninstall), isFalse);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('Pegar no envía: la caja muestra la dirección y Enviar la manda a Faro', (tester) async {
      final c = await bootAt(tester, start(0));
      final e = c.engine;
      final d = Ch1Driver(e);
      for (var i = 0; i < 2000 && !e.awaits(AwaitKind.paste); i++) {
        if (e.naranjita != null && e.naranjita!.address == null) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
          continue;
        }
        d.step();
      }
      e.openApp('susurro');
      await tester.pump();
      await tester.tap(find.byKey(ValueKey('chat-${e.pasteChat}')));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(const ValueKey('chat-paste')));
      await tester.pump(const Duration(milliseconds: 400));
      final w = e.naranjita!;
      expect(find.byKey(const ValueKey('address-text')), findsOneWidget);
      final faro = e.conversation(e.storyChat)!;
      expect(faro.messages.any((m) => m.text == w.address), isFalse, reason: 'Pegar no envía');
      while (!e.awaits(AwaitKind.send)) {
        e.advance();
        await tester.pump();
      }
      await tester.tap(find.byKey(const ValueKey('chat-send')));
      await tester.pump(const Duration(milliseconds: 400));
      final sent = faro.messages.where((m) => m.text == w.address).single;
      expect(sent.speaker, 'player');
      expect(find.byKey(const ValueKey('chat-composer')), findsNothing, reason: 'La caja se vacía al enviar');
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('la libreta y "Mis notas": cumplidos tachados (✅) y el actual sin marcar', (tester) async {
      final c = await bootAt(tester, start(0));
      final e = c.engine;
      final d = Ch1Driver(e);
      for (var i = 0; i < 2000 && e.scene.id != 's3-faro'; i++) {
        d.step();
      }
      await tester.pump();
      expect(e.notebookPage.length, greaterThanOrEqualTo(2));
      final current = e.notebookPage.last;
      expect(current.done, isFalse);
      expect(e.notebookPage.first.done, isTrue);
      await tester.tap(find.byKey(const ValueKey('objective-panel')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Capítulo 1: El dinero que se derrite'), findsOneWidget);
      expect(find.byKey(ValueKey('note-now-${current.text}')), findsOneWidget);
      expect(find.byKey(ValueKey('note-done-${e.notebookPage.first.text}')), findsOneWidget);
      // El diagnóstico del Prólogo, sin hacer: apuntado al final de la página actual (T-024).
      final quiz = c.pendingDiagnostic!;
      expect(find.byKey(const ValueKey('notebook-diagnostic')), findsOneWidget);
      expect(find.text(e.text(quiz.title)), findsOneWidget);
      // La página del Prólogo se hojea hacia atrás.
      await tester.drag(find.byKey(const ValueKey('notebook')), const Offset(600, 0));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Prólogo: Despierta'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('notebook-close')));
      await tester.pump(const Duration(milliseconds: 400));
      // Mis notas: abrirla no avanza la historia; Atrás vuelve.
      final line = e.currentLine?.id;
      e.goBack();
      e.goBack();
      e.openApp('notes');
      await tester.pump();
      expect(find.byKey(const ValueKey('notes-app')), findsOneWidget);
      final notes = find.byKey(const ValueKey('notes-app'));
      expect(find.descendant(of: notes, matching: find.text('✅ ${e.notebookPage.first.text}')), findsOneWidget);
      expect(find.descendant(of: notes, matching: find.text(current.text)), findsOneWidget);
      expect(e.currentLine?.id, line);
      // Y también desde "Mis notas" se retoma el diagnóstico aplazado.
      await tester.tap(find.byKey(const ValueKey('notes-diagnostic')));
      await tester.pumpAndSettle();
      expect(find.byType(LaterQuiz), findsOneWidget);
      Navigator.of(tester.element(find.byType(LaterQuiz))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(LaterQuiz), findsNothing);
      e.goBack();
      await tester.pump();
      expect(e.screenApp, 'home');
      await tester.pump(const Duration(seconds: 4));
    });
  });

  testWidgets('al terminar el Prólogo, un toque pasa al capítulo 1 con lo heredado', (tester) async {
    final prologue = loadPrologue();
    final end = prologueEnd(prologue, 1)..sceneId = prologue.scenes.last.id;
    final store = MemorySaveStore()..files['save'] = jsonEncode(end.toJson());
    final c = (await tester.runAsync(() => GameController.load(store: store)))!;
    tester.view.physicalSize = const Size(720, 1520);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(DespiertaApp(controller: c));
    expect(c.engine.phase, Phase.ended);
    expect(c.canContinue, isTrue);
    await tester.tapAt(const Offset(180, 500));
    await tester.pump();
    expect(c.engine.chapter.id, ch1.id);
    expect(c.engine.salto, 1);
    expect(c.engine.state.name, 'Ana');
    expect(c.engine.isInstalled('susurro'), isTrue);
    expect(jsonDecode(store.files['save']!)['chapter'], ch1.id);
    await tester.pump(const Duration(seconds: 4));
  });
}

// "El rayo" (capítulo 4) jugado entero como una persona, con toques en la pantalla: el grupo del
// barrio, Faro, el taller, "Dos cubos", "La ruta", actualizar Naranjita a la 1.3, abrir el canal
// (primero con la comisión baja: pensamiento), la factura a la tía que no cabe, pagar a Tomás
// escaneando su factura, la tía que lo vuelve a intentar y el detalle sin bloque. Las cifras del
// guion: 10 000 → 200 + 9 800 → no cabe → 1 800 / 8 000 → 9 800 / 0. Teléfono de 360 dp.

import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:despierta/minigames/channel/channel_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<GameController> boot(WidgetTester tester, String start) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final c = (await tester.runAsync(() => GameController.load(store: MemorySaveStore(), start: start)))!;
    await tester.pumpWidget(DespiertaApp(controller: c));
    return c;
  }

  Future<void> wait(WidgetTester tester, [int ms = 400]) async {
    for (var i = 0; i < ms ~/ 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  bool has(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;

  Future<void> dismissHint(WidgetTester tester) async {
    if (has('hint-bubble')) {
      await tester.tap(find.byKey(const ValueKey('hint-bubble')));
      await tester.pump();
    }
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await dismissHint(tester);
    final f = find.byKey(ValueKey(key));
    if (f.evaluate().isEmpty && find.byType(Scrollable).evaluate().isNotEmpty) {
      // Más abajo en una lista (la factura es larga): se desplaza como una persona.
      await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).last);
    }
    expect(f, findsWidgets, reason: key);
    await tester.ensureVisible(f.first);
    await tester.pump();
    await tester.tap(f.first);
    await wait(tester);
  }

  Future<void> tapCenter(WidgetTester tester) async {
    await dismissHint(tester);
    await tester.tapAt(const Offset(180, 330));
    await wait(tester, 200);
  }

  /// Lo que haría una persona con lo que ve, para las líneas de siempre (avisos, abrir apps,
  /// pensamientos, viñetas, decisiones, pegar y enviar). Devuelve false si toca algo de Lightning o
  /// un minijuego (lo hace el test a mano).
  Future<bool> act(WidgetTester tester, GameController c) async {
    final e = c.engine;
    await dismissHint(tester);
    if (has('thought-overlay')) {
      await tap(tester, 'thought-overlay');
      return true;
    }
    if (e.scene.kind == 'minigame') return false;
    if (e.scene.kind == 'comic') {
      if (has('comic-reveal')) {
        await tap(tester, 'comic-reveal');
      } else {
        await tapCenter(tester);
      }
      return true;
    }
    final a = e.pendingAwait;
    if (e.banner != null && a?.kind == AwaitKind.notification) {
      final b = find.text(e.banner!.text);
      if (b.evaluate().isNotEmpty) await tester.tap(b.last);
      await wait(tester);
      return true;
    }
    switch (a?.kind) {
      case AwaitKind.app:
        while (e.screenApp != 'home') {
          await tap(tester, 'nav-back');
        }
        await tap(tester, 'home-${a!.value}');
        if (has('naranjita-continue')) await tap(tester, 'naranjita-continue');
        return true;
      case AwaitKind.update:
        await tap(tester, 'apklisto-update');
        await wait(tester, 3500);
        return true;
      case AwaitKind.paste:
        if (e.openChatKey != e.pasteChat) {
          if (e.openChatKey != null) await tap(tester, 'chat-back');
          await tap(tester, 'chat-${e.pasteChat}');
        }
        await tap(tester, 'chat-paste');
        return true;
      case AwaitKind.send:
        await tap(tester, 'chat-send');
        return true;
      case null || AwaitKind.tap:
        if (has('choice-0')) {
          await tap(tester, 'choice-0');
          return true;
        }
        if (e.waitsForTap) {
          await tapCenter(tester);
          return true;
        }
        return false;
      default:
        return false;
    }
  }

  /// Toques de siempre hasta que la historia espere [k] (o llegue a un minijuego).
  Future<void> until(WidgetTester tester, GameController c, bool Function() done) async {
    for (var i = 0; i < 400 && !done(); i++) {
      if (!await act(tester, c)) {
        await wait(tester);
        if (!done()) {
          fail('Atascado en ${c.engine.scene.id}/${c.engine.currentLine?.id} (${c.engine.pendingAwait?.kind})');
        }
      }
    }
    expect(done(), isTrue, reason: '${c.engine.scene.id}/${c.engine.currentLine?.id}');
  }

  Future<void> playChannel(WidgetTester tester, GameController c) async {
    var wrongTried = false;
    final spec = c.engine.minigame! as ChannelSpec;
    final pick = spec.steps.firstWhere((s) => s.kind == ChannelStepKind.water).pick;
    while (c.engine.scene.id == 's3-cubos') {
      expect(tester.takeException(), isNull);
      if (has('channel-open')) {
        expect(find.byKey(const ValueKey('channel-coins-tu-10')), findsOneWidget);
        await tap(tester, 'channel-open');
      } else if (has('channel-bucket-$pick') && !has('channel-buckets') && !has('channel-feedback')) {
        await tap(tester, 'channel-bucket-$pick');
      } else if (has('channel-next')) {
        await tap(tester, 'channel-next');
      } else if (has('channel-pay')) {
        await tap(tester, 'channel-pay');
      } else if (has('channel-option-0')) {
        final ask = spec.steps.firstWhere((s) => s.kind == ChannelStepKind.ask);
        if (!wrongTried) {
          await tap(tester, 'channel-option-${ask.options.indexWhere((o) => !o.correct)}');
          expect(find.byKey(const ValueKey('channel-feedback')), findsOneWidget);
          wrongTried = true;
        } else {
          await tap(tester, 'channel-option-${ask.options.indexWhere((o) => o.correct)}');
        }
      } else if (has('channel-close')) {
        expect(find.byKey(const ValueKey('channel-you-9')), findsOneWidget);
        expect(find.byKey(const ValueKey('channel-other-1')), findsOneWidget);
        await tap(tester, 'channel-close');
        await wait(tester, 3200);
        expect(find.byKey(const ValueKey('channel-coins-tu-9')), findsOneWidget);
      } else if (has('channel-finish')) {
        await tap(tester, 'channel-finish');
      } else {
        await wait(tester, 300);
      }
    }
  }

  Future<void> playRoute(WidgetTester tester, GameController c) async {
    // d (partir el pago): entero por Tomás (falla), Mandar 3 por Tomás y Mandar 2 por Mayra.
    final dTries = [
      ['tu', 'nodo', 'tomas', 'yosvany'],
      ['tu', 'nodo', 'tomas', 'yosvany'],
      ['tu', 'nodo', 'mayra', 'yosvany'],
    ];
    const paths = {
      'n1': ['tu', 'tomas'],
      'n2': ['tu', 'tomas', 'mayra'],
      'r': ['tu', 'nodo', 'tomas'],
      'd': <String>[],
    };
    var sawGrey = false;
    while (c.engine.scene.id == 's3-ruta') {
      expect(tester.takeException(), isNull);
      if (has('route-pay')) {
        final level = paths.keys.firstWhere((id) => has('route-level-$id'));
        for (final n in level == 'd' ? dTries.removeAt(0) : paths[level]!) {
          await tap(tester, 'route-node-$n');
        }
        await tap(tester, 'route-pay');
        await wait(tester, 1600);
      } else if (has('route-receive')) {
        await tap(tester, 'route-receive');
        await wait(tester, 600);
        sawGrey = true;
        await wait(tester, 1600);
      } else if (has('route-next')) {
        await tap(tester, 'route-next');
      } else if (has('route-finish')) {
        await tap(tester, 'route-finish');
      } else {
        await tapCenter(tester);
      }
    }
    expect(sawGrey, isTrue);
    expect(dTries, isEmpty, reason: 'El nivel d, en tres toques de Pagar/Mandar');
  }

  testWidgets('el capítulo 4 entero, con toques', (tester) async {
    final c = await boot(tester, '04-the-lightning/s1-tormenta');
    final e = c.engine;
    final w0 = e.naranjita!;
    expect(w0.version, '1.2');
    expect(w0.balance, 10000, reason: 'Llega del capítulo 3 con los 10 000 de Faro en la cadena');

    // E1–E3 hasta los minijuegos.
    await until(tester, c, () => e.scene.id == 's3-cubos');
    await playChannel(tester, c);
    expect(e.scene.id, 's3-ruta');
    await playRoute(tester, c);

    // E4: actualizar a la 1.3 y abrir el canal.
    await until(tester, c, () => e.awaits(AwaitKind.openChannel));
    final w = e.naranjita!;
    expect(w.version, '1.3');
    expect(e.screenApp, 'naranjita');
    expect(find.byKey(const ValueKey('nj-bucket-empty')), findsOneWidget);
    await tap(tester, 'nj-open-channel');
    expect(find.text(UiStrings.njWith('Nodo de Naranjita')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('nj-open-amount')), '1');
    await wait(tester);
    expect(
      find.text(UiStrings.njOpenAll(UiStrings.groupThousands(10000))),
      findsOneWidget,
      reason: 'Autocompletado: todo lo de la cadena',
    );
    await tap(tester, 'nj-open-amount-suggest');
    // Comisión baja: pensamiento ("Como Rolando…") y no abre.
    await tap(tester, 'nj-fee-low');
    await tap(tester, 'nj-open-confirm');
    expect(e.flashThought, isNotNull);
    expect(w.channel, isNull);
    await tap(tester, 'thought-overlay');
    await tap(tester, 'nj-fee-normal');
    expect(find.byKey(const ValueKey('nj-open-cap-9800')), findsOneWidget);
    await tap(tester, 'nj-open-confirm');
    expect(w.channel!.capacity, 9800);
    expect(w.channel!.openFee, 200);
    expect(w.balance, 0);
    expect(w.channel!.pending, isTrue);
    expect(find.byKey(const ValueKey('nj-channel-pending')), findsOneWidget);
    expect(find.byKey(const ValueKey('naranjita-balance-0')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // La tía, el bloque que abre el canal y la factura.
    await until(tester, c, () => e.awaits(AwaitKind.createInvoice));
    expect(w.channel!.pending, isFalse, reason: 'El canal entró en el bloque de "Un rato después"');
    await tap(tester, 'naranjita-receive');
    await tap(tester, 'nj-receive-ln');
    expect(find.byKey(const ValueKey('nj-invoice-room-0')), findsOneWidget, reason: 'El cubo lleno: recibir 0');
    await tester.enterText(find.byKey(const ValueKey('nj-invoice-amount')), '9');
    await tap(tester, 'nj-create-invoice'); // 9: otro importe, pensamiento y no crea nada
    expect(e.flashThought, isNotNull);
    expect(w.lightning.invoices, isEmpty);
    await tap(tester, 'thought-overlay');
    await tester.enterText(find.byKey(const ValueKey('nj-invoice-amount')), '8');
    await wait(tester);
    await tap(tester, 'nj-invoice-amount-suggest');
    await tester.enterText(find.byKey(const ValueKey('nj-invoice-note')), 'De');
    await wait(tester);
    await tap(tester, 'nj-invoice-note-suggest');
    await tap(tester, 'nj-create-invoice');
    final invoice = w.lightning.invoices.single;
    expect((invoice.sats, invoice.note), (8000, 'De tu tía'));
    await tap(tester, 'nj-copy-invoice');
    expect(e.clipboard, invoice.code);

    // Pegar en el chat de Tía Carmen: se destaca el final.
    await until(tester, c, () => e.awaits(AwaitKind.send));
    expect(e.composer, invoice.code);
    expect(find.byKey(const ValueKey('address-text')), findsOneWidget);
    // No cabe.
    await until(tester, c, () => e.scene.id == 's4-tomas');
    expect(w.lightning.failed?.sats, 8000);
    expect(invoice.paid, isFalse);
    expect(w.lightning.sendable, 9800);

    // La factura de Tomás en la viñeta, y pagarla escaneando.
    await until(tester, c, () => e.comicInvoice != null);
    expect(find.byKey(const ValueKey('comic-invoice-qr')), findsOneWidget);
    await until(tester, c, () => e.awaits(AwaitKind.scan));
    await tap(tester, 'nj-send');
    await tap(tester, 'nj-send-ln');
    await tap(tester, 'nj-scan');
    await tap(tester, 'nj-scan-read');
    expect(find.byKey(const ValueKey('nj-summary-fee-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('nj-fee-note')), findsOneWidget);
    await until(tester, c, () => e.awaits(AwaitKind.payInvoice));
    await tap(tester, 'nj-pay-confirm');
    expect(find.byKey(const ValueKey('nj-paid')), findsOneWidget);
    expect(w.lightning.sendable, 1800);
    expect(w.lightning.receivable, 8000);

    // La tía vuelve a intentar la misma factura: cabe justo.
    await until(tester, c, () => e.scene.id == 's5-faro');
    expect(invoice.paid, isTrue);
    expect(w.lightning.failed, isNull);
    expect(w.lightning.sendable, 9800);
    expect(w.lightning.receivable, 0);

    // E5: el pago a Tomás no está en ningún bloque.
    await until(tester, c, () => e.awaits(AwaitKind.lnDetails));
    final toTomas = w.lightning.payments.firstWhere((p) => !p.incoming);
    await tap(tester, 'nj-ln-${toTomas.seq}');
    expect(find.text(UiStrings.njNoBlock), findsOneWidget);
    await until(tester, c, () => e.scene.id == 's6-agua');
    expect(w.balance, 0);
    expect(w.lightning.sendable, 9800);
    expect(tester.takeException(), isNull);
    await until(tester, c, () => e.phase != e.phase || e.scene.id == 's6-capitulo5');
    await wait(tester, 4000);
  });
}

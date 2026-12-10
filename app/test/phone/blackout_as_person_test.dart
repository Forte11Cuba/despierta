// "El apagón" (capítulo 5) jugado entero como una persona, con toques, a 360×640: Naranjita "Sin
// conexión", el vale de Yunior en la viñeta, instalar Marañón, añadir la mint con el enlace del
// grupo, cargar 2 500 pagando con Naranjita, el aviso a Mercy "sin enviar", la cuadra a oscuras
// (primero Mercy: "trae carbón primero"; después Yunior, Mercy con el vuelto, Rolando y su Happy
// Pay), los datos que vuelven (el mensaje sale solo), los vales y pasar 500 a Naranjita (498 + 2).
// Al final: 7 798 en Naranjita y 500 en fichas.

import 'package:despierta/engine/model.dart';
import 'package:despierta/phone/comic_view.dart' show ThoughtCloud;
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/minigames/table/table_stage.dart' show TableButton;
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'person_driver.dart';

/// Toca el centro de la zona `rect` (fracciones de la imagen) de la cuadra.
Future<void> touchSpot(WidgetTester tester, List<double> rect) async {
  final r = tester.getRect(find.byKey(const ValueKey('blackout-scene')));
  await tester.tapAt(Offset(r.left + (rect[0] + rect[2] / 2) * r.width, r.top + (rect[1] + rect[3] / 2) * r.height));
  await wait(tester, 200);
}

Future<void> tapScene(WidgetTester tester) async {
  final r = tester.getRect(find.byKey(const ValueKey('blackout-scene')));
  await tester.tapAt(r.center);
  await wait(tester, 200);
}

Future<void> playCuadra(WidgetTester tester, GameController c) async {
  final spec = c.engine.minigame as dynamic;
  List<double> rect(String id) => (spec.spots as List).firstWhere((s) => s.id == id).rect as List<double>;
  // Mercy antes que Yunior ("trae carbón primero"), Rolando (opcional) y después las de verdad.
  final plan = ['mercy', 'rolando', 'yunior', 'mercy'];
  var sawNotYet = false, sawHappy = false, sawGive = false;
  for (var i = 0; i < 120 && c.engine.scene.id == 's3-cuadra'; i++) {
    expect(tester.takeException(), isNull);
    if (find.text('—Trae carbón primero, que el fogón se me apaga.').evaluate().isNotEmpty) sawNotYet = true;
    if (has('bo-other-phone')) sawHappy = true;
    if (has('bo-send')) {
      // Marañón › Enviar › Fichas (Lightning, en gris: sin conexión).
      await tapKey(tester, 'bo-send');
      expect(tester.widget<TableButton>(find.byKey(const ValueKey('bo-send-ln'))).onPressed, isNull);
      await tapKey(tester, 'bo-send-tokens');
    } else if (has('bo-give')) {
      expect(find.text(UiStrings.mrOfflineOnlyOwn), findsOneWidget);
      expect(find.text(UiStrings.mrOfflineWarning), findsOneWidget);
      final yunior = find.text(UiStrings.mrNoExact(1000, 2048)).evaluate().isNotEmpty;
      final mercy = find.text(UiStrings.mrNoExact(500, 512)).evaluate().isNotEmpty;
      expect(yunior || mercy, isTrue);
      expect(has(yunior ? 'mr-token-marked-2048' : 'mr-token-marked-512'), isTrue);
      expect(find.text('Dar ${UiStrings.groupThousands(yunior ? 2048 : 512)}'), findsOneWidget);
      sawGive = true;
      await tapKey(tester, 'bo-give');
    } else if (has('bo-option-0')) {
      await tapKey(tester, 'bo-option-0');
    } else if (has('bo-idle') && plan.isNotEmpty) {
      await touchSpot(tester, rect(plan.removeAt(0)));
    } else {
      await tapScene(tester);
    }
  }
  expect((sawNotYet, sawHappy, sawGive), (true, true, true));
}

Future<void> playVales(WidgetTester tester, GameController c) async {
  var wrongTried = false, scanned = false;
  for (var i = 0; i < 80 && c.engine.scene.id == 's4-vales'; i++) {
    expect(tester.takeException(), isNull);
    if (!scanned && has('vo-hint') && !has('vo-question') && !has('vo-option-0')) {
      scanned = true;
      await tapKey(tester, 'vo-voucher-vale-vuelto');
      expect(find.text(UiStrings.mrChecking('La Esquina')), findsOneWidget);
      await wait(tester, 1200);
      expect(find.textContaining(UiStrings.mrRedeemed(500)), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('vouchers-table')));
      await wait(tester, 200);
    } else if (has('vo-question') && has('vo-option-0')) {
      // ask (la buena es la 0) o keep (la buena es la 1).
      final keep = find.text('Lo del pan, 500.').evaluate().isNotEmpty;
      if (!keep && !wrongTried) {
        await tapKey(tester, 'vo-option-1');
        expect(has('vo-feedback'), isTrue);
        await tester.tap(find.byKey(const ValueKey('vouchers-table')));
        await wait(tester, 200);
        wrongTried = true;
      } else {
        await tapKey(tester, keep ? 'vo-option-1' : 'vo-option-0');
        if (has('vo-feedback')) {
          await tester.tap(find.byKey(const ValueKey('vouchers-table')));
          await wait(tester, 200);
        }
      }
    } else if (has('vo-option-0')) {
      await tapKey(tester, 'vo-option-0');
    } else if (has('vo-finish')) {
      await tapKey(tester, 'vo-finish');
    } else {
      if (has('vo-other-scan')) expect(find.text(UiStrings.mrSpent), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('vouchers-table')));
      await wait(tester, 200);
    }
  }
  expect(wrongTried, isTrue);
}

Finder _redeemItem() =>
    find.byWidgetPredicate((w) => w.key is ValueKey && '${(w.key as ValueKey).value}'.startsWith('en-redeem-item'));

/// "El sobre", con toques y un arrastre: escribir, meter el papelito en el sobre (arrastrando),
/// llevar el sobre a la ventanilla (dos toques), abrirlo, dárselo a Yunior (dos toques) y los tres
/// cobros (pagado, ya cobrado, sello falso). En cada pregunta, primero la mala.
Future<void> playSobre(WidgetTester tester, GameController c) async {
  // Lo que se hace cuando la mesa espera una acción, en orden.
  final plan = <Future<void> Function()>[
    () => tapKey(tester, 'en-slip'),
    () async {
      final from = tester.getCenter(find.byKey(const ValueKey('en-slip')));
      final to = tester.getCenter(find.byKey(const ValueKey('en-envelope')));
      final g = await tester.startGesture(from);
      await tester.pump(const Duration(milliseconds: 50));
      await g.moveTo(from + const Offset(10, -10));
      await tester.pump(const Duration(milliseconds: 50));
      await g.moveTo(to);
      await tester.pump(const Duration(milliseconds: 50));
      await g.up();
      await wait(tester, 200);
    },
    () async {
      await tapKey(tester, 'en-envelope');
      await tapKey(tester, 'en-booth');
      expect(has('en-amount'), isTrue);
    },
    () => tapKey(tester, 'en-envelope-stamped'),
    () async {
      await tapKey(tester, 'en-slip');
      await tapKey(tester, 'en-seat-yunior');
    },
    for (var i = 0; i < 3; i++)
      () async {
        await tester.tap(_redeemItem());
        await wait(tester, 200);
        expect(find.byKey(const ValueKey('en-seal-check-yes')).evaluate().length +
            find.byKey(const ValueKey('en-seal-check-no')).evaluate().length, 1);
      },
  ];
  final notices = <String>{};
  final asked = <String>{};
  var photo = false, forged = false, quote = false;
  for (var i = 0; i < 120 && c.engine.scene.id == 's4-sobre'; i++) {
    expect(tester.takeException(), isNull);
    for (final r in ['paid', 'spent', 'forged']) {
      if (has('en-notice-$r')) notices.add(r);
    }
    if (has('en-photo')) photo = true;
    if (has('en-forged-stamp')) forged = true;
    // El cuadrito: se toca una vez, se lee la cita y se cierra; el minijuego sigue igual.
    if (!quote && has('en-hotspot-0') && !has('en-option-0')) {
      await tester.tap(find.byKey(const ValueKey('en-hotspot-0')), warnIfMissed: false);
      await wait(tester, 200);
      quote = has('quote-marti-conocer');
      await tester.tap(find.byKey(const ValueKey('envelope-table')));
      await wait(tester, 200);
      continue;
    }
    if (has('en-question') && has('en-option-0')) {
      final q = (tester.widget(find.byKey(const ValueKey('en-question'))) as ThoughtCloud).text;
      if (asked.add(q)) {
        await tapKey(tester, 'en-option-1');
        expect(has('en-feedback'), isTrue);
      } else {
        await tapKey(tester, 'en-option-0');
      }
    } else if (has('en-finish')) {
      await tapKey(tester, 'en-finish');
    } else if (has('en-hint')) {
      await plan.removeAt(0)();
    } else {
      await tester.tap(find.byKey(const ValueKey('envelope-table')));
      await wait(tester, 200);
    }
  }
  expect(plan, isEmpty);
  expect(asked, hasLength(2));
  expect(notices, {'paid', 'spent', 'forged'});
  expect((photo, forged, quote), (true, true, true));
}

void main() {
  testWidgets('el capítulo 5 entero, con toques', (tester) async {
    final c = await bootAt(tester, '05-the-blackout/s1-apagon');
    final e = c.engine;
    final w = e.naranjita!;
    expect(w.version, '1.3');
    expect(w.lightning.sendable, 9800, reason: 'Llega del capítulo 4 con 9 800 en el canal');

    // E1: sin datos, Naranjita no paga.
    await until(tester, c, () => e.awaits(AwaitKind.tryPay));
    expect(e.offline, isTrue);
    expect(has('status-offline'), isTrue);
    await tapKey(tester, 'nj-send');
    await tapKey(tester, 'nj-send-ln');
    expect(find.text(UiStrings.offlineLightning), findsOneWidget);
    await tapKey(tester, 'nj-offline-close');
    expect(e.awaits(AwaitKind.tryPay), isFalse);
    // El vale de Yunior sobre la viñeta.
    await until(tester, c, () => e.comicVoucher != null);
    await wait(tester);
    expect(has('comic-voucher'), isTrue);

    // E2: vuelven los datos; instalar Marañón y añadir la mint por el enlace.
    await until(tester, c, () => e.awaits(AwaitKind.addMint));
    expect(has('status-online'), isTrue);
    expect(e.maranon, isNotNull);
    await goHome(tester, c);
    await tapKey(tester, 'home-teveotodus');
    final group = e.state.phone.chats.firstWhere((x) => x.name == 'Grupo del barrio');
    await tapKey(tester, 'chat-${group.key}');
    await tapKey(tester, 'mint-link-la-esquina');
    expect(find.text(UiStrings.mrMintWarning), findsOneWidget);
    await tapKey(tester, 'mr-add');
    expect(e.maranon!.mints, {'la-esquina'});

    // Cargar 2 500.
    await until(tester, c, () => e.awaits(AwaitKind.mintTokens));
    await tapKey(tester, 'mr-receive');
    await tapKey(tester, 'mr-receive-ln');
    await tester.enterText(find.byKey(const ValueKey('mr-load-amount')), '2');
    await wait(tester);
    await tapKey(tester, 'mr-load-amount-suggest');
    await tapKey(tester, 'mr-create');
    await tapKey(tester, 'mr-copy');
    await until(tester, c, () => e.awaits(AwaitKind.pasteInvoice));
    await tapKey(tester, 'nj-send');
    await tapKey(tester, 'nj-send-ln');
    await tapKey(tester, 'nj-paste');
    await tapKey(tester, 'nj-paste-continue');
    expect(find.byKey(const ValueKey('nj-summary-fee-0')), findsOneWidget);
    await until(tester, c, () => e.awaits(AwaitKind.payInvoice));
    await tapKey(tester, 'nj-pay-confirm');
    expect(w.lightning.sendable, 7300);
    expect(e.maranon!.balance('la-esquina'), 2500);
    await until(tester, c, () => e.scene.id == 's2-maranon' && e.currentLine?.id == 'c8');
    expect(has('mr-received'), isTrue);
    expect(has('mr-balance-2500'), isTrue);

    // La foto del vale en el grupo; se van los datos; el aviso a Mercy, "sin enviar".
    await until(tester, c, () => e.currentLine?.id == 'g9');
    expect(e.offline, isTrue);
    await tapKey(tester, 'choice-0');
    final pending = e.state.phone.chats.expand((x) => x.messages).where((m) => m.pending).toList();
    expect(pending, hasLength(1));
    expect(has('msg-pending-${pending.single.serial}'), isTrue);

    // E3: la cuadra a oscuras.
    await until(tester, c, () => e.scene.id == 's3-cuadra');
    await playCuadra(tester, c);
    expect(e.scene.id, 's4-datos');
    expect(e.maranon!.balance('la-esquina'), 500);
    expect(e.maranon!.paper, {'vale-vuelto'});

    // E4: vuelven los datos; el mensaje a Mercy sale solo.
    await until(tester, c, () => !e.offline);
    expect(pending.single.pending, isFalse);
    await until(tester, c, () => e.scene.id == 's4-vales');
    await playVales(tester, c);
    expect(e.maranon!.balance('la-esquina'), 1000);

    // Pasar 500 a Naranjita: 498 + 2.
    await until(tester, c, () => e.awaits(AwaitKind.meltQuote));
    await tapKey(tester, 'mr-send');
    await tapKey(tester, 'mr-send-ln');
    // Pegar factura y Escanear, siempre a la vista; el importe, opcional, encima.
    expect(has('mr-paste') && has('mr-ln-scan'), isTrue);
    await tester.enterText(find.byKey(const ValueKey('mr-melt-amount')), '5');
    await wait(tester);
    await tapKey(tester, 'mr-melt-amount-suggest');
    expect(find.text(UiStrings.mrQuote(500, 2)), findsOneWidget);
    await until(tester, c, () => e.awaits(AwaitKind.createInvoice));
    await tapKey(tester, 'naranjita-receive');
    await tapKey(tester, 'nj-receive-ln');
    await tester.enterText(find.byKey(const ValueKey('nj-invoice-amount')), '4');
    await wait(tester);
    await tapKey(tester, 'nj-invoice-amount-suggest');
    await tapKey(tester, 'nj-create-invoice');
    await tapKey(tester, 'nj-copy-invoice');
    await until(tester, c, () => e.awaits(AwaitKind.melt));
    await tapKey(tester, 'mr-send');
    await tapKey(tester, 'mr-send-ln');
    await tapKey(tester, 'mr-paste');
    expect(find.text(UiStrings.mrMeltSummary(498, 2, 500)), findsOneWidget);
    await tapKey(tester, 'mr-pay-ln');
    expect(has('mr-paying'), isTrue);
    await wait(tester, 1200);
    expect(e.maranon!.balance('la-esquina'), 500);

    await until(tester, c, () => e.scene.id == 's4-sobre');
    await wait(tester);
    await playSobre(tester, c);
    expect(e.maranon!.balance('la-esquina'), 500, reason: 'El sobre no toca las fichas');
    // Vuelve a Susurro, sin pantalla de bloqueo.
    expect(e.scene.id, 's4-faro2');
    expect(e.screenApp, 'susurro');
    expect(has('lock-clock'), isFalse);

    await until(tester, c, () => e.scene.id == 's5-happypay');
    expect(w.lightning.sendable, 7798);
    await until(tester, c, () => e.scene.id == 's7-capitulo6');
    expect(w.lightning.sendable, 7798);
    expect(w.balance, 0);
    expect(e.maranon!.balance('la-esquina'), 500);
    expect(tester.takeException(), isNull);
    await wait(tester, 4000);
  });
}

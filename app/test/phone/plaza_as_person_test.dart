// "La plaza" (capítulo 6) jugado entero como una persona, con toques, a 360×640: la lata con
// candado, instalar Mostrón, la tarjeta barata que no se toma (Mayra al lado), comprar 1 500
// (factura de Naranjita, la tarjeta copiada del chat y pegada en TuZona, Fiat enviado,
// calificar), vender al primer comprador (sijú-amable) (intentar cancelar, bloquear con Naranjita, QueHay, el
// comprobante falso, el Historial sin ingresos, intentar liberar), la disputa (el comprobante y las
// palabras no; el Historial sí) y vender al segundo (el ingreso en el Historial y liberar).
// Al final: 4 278 en Naranjita y 500 en fichas.
//
// Con CAP6_OUT=<carpeta> guarda capturas de las pantallas clave.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:despierta/bitcoin_apps/mostron/mostron_state.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart' show Phase, TzPage;
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/comic_view.dart' show ThoughtCloud;
import 'package:despierta/phone/guide_ring.dart';
import 'package:despierta/phone/phone_shell.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'person_driver.dart';

final _out = Platform.environment['CAP6_OUT'];

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File(f).readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  final root = Platform.environment['FLUTTER_ROOT'] ?? '';
  final mf = '$root/bin/cache/artifacts/material_fonts';
  await load('Handwriting', ['assets/fonts/PatrickHand-Regular.ttf']);
  if (File('$mf/Roboto-Regular.ttf').existsSync()) {
    await load('Roboto', ['$mf/Roboto-Regular.ttf', '$mf/Roboto-Bold.ttf', '$mf/Roboto-Italic.ttf']);
    await load('MaterialIcons', ['$mf/MaterialIcons-Regular.otf']);
  }
}

/// Captura de la pantalla entera (solo con CAP6_OUT).
Future<void> shot(WidgetTester tester, String name) async {
  await wait(tester, 300);
  expect(tester.takeException(), isNull);
  final out = _out;
  if (out == null) return;
  RenderObject? r = tester.renderObject(find.byType(PhoneShell));
  while (r != null && r is! RenderRepaintBoundary) {
    r = r.parent;
  }
  final ro = r! as RenderRepaintBoundary;
  final png = await tester.runAsync(() async {
    final image = await ro.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return bytes!;
  });
  Directory(out).createSync(recursive: true);
  File('$out/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
}

/// Portapapeles falso (en los tests no hay sistema).
void mockClipboard(WidgetTester tester) {
  String? clip;
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') clip = (call.arguments as Map)['text'] as String?;
    if (call.method == 'Clipboard.getData') return {'text': clip};
    return null;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
}

/// El aro de guía de la pieza [key] está activo.
bool ringOn(WidgetTester tester, String key) => tester
    .widget<GuideRing>(find.ancestor(of: find.byKey(ValueKey(key)), matching: find.byType(GuideRing)).first)
    .active;

Future<void> playLata(WidgetTester tester, GameController c) async {
  var shots = 0;
  for (var i = 0; i < 120 && c.engine.scene.id == 's2-lata'; i++) {
    expect(tester.takeException(), isNull);
    if (has('es-lock')) {
      await shot(tester, '02-lata-bloquear');
      await tapKey(tester, 'es-lock');
    } else if (has('es-release')) {
      await tapKey(tester, 'es-release');
      await shot(tester, '03-lata-liberada');
    } else if (has('es-finish')) {
      await tapKey(tester, 'es-finish');
    } else if (has('es-option-0')) {
      if (shots++ == 0) await shot(tester, '01-lata-quien-paga');
      // La segunda opción es la mala en las preguntas: primero se prueba, después la primera.
      await tapKey(tester, has('es-option-2') && shots == 1 ? 'es-option-2' : 'es-option-0');
    } else {
      await tester.tap(find.byKey(const ValueKey('escrow-table')));
      await wait(tester, 200);
    }
  }
}

Future<void> playPruebas(WidgetTester tester, GameController c) async {
  final plan = ['comprobante', 'palabras', 'historial'];
  for (var i = 0; i < 120 && c.engine.scene.id == 's5-pruebas'; i++) {
    expect(tester.takeException(), isNull);
    await wait(tester, 300);
    if (has('dp-thought')) {
      await tapKey(tester, 'dp-thought');
    } else if (has('dp-finish')) {
      await shot(tester, '15-disputa-fallo');
      await tapKey(tester, 'dp-finish');
    } else if (tester.widget<IconButton>(find.byKey(const ValueKey('dp-attach'))).onPressed != null) {
      await tapKey(tester, 'dp-attach');
      if (plan.length == 3) await shot(tester, '14-disputa-adjuntar');
      await tapKey(tester, 'dp-option-${plan.removeAt(0)}');
    } else if (tester.widget<IconButton>(find.byKey(const ValueKey('dp-send'))).onPressed != null) {
      await tapKey(tester, 'dp-send');
    } else {
      await tester.tap(find.byKey(const ValueKey('dispute-chat')));
      await wait(tester, 200);
    }
  }
  expect(plan, isEmpty);
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('el capítulo 6 entero, con toques', (tester) async {
    mockClipboard(tester);
    final c = await bootAt(tester, '06-the-plaza/s1-manana');
    final e = c.engine;
    final w = e.naranjita!;
    expect((w.lightning.sendable, w.lightning.receivable), (7798, 2002), reason: 'Llega del capítulo 5');
    expect(e.maranon!.balance('la-esquina'), 500);

    // E2: la lata con candado.
    await until(tester, c, () => e.scene.id == 's2-lata');
    await wait(tester);
    await playLata(tester, c);

    // E3: instalar Mostrón y la primera vez.
    await until(tester, c, () => e.awaitedApp == 'mostron');
    await goHome(tester, c);
    await tapKey(tester, 'home-mostron');
    await shot(tester, '04-mostron-primera-vez');
    await tapKey(tester, 'mo-start');

    // El libro: la barata no se toma (Mayra al lado), la de grunch-tocororo sí.
    await until(tester, c, () => e.awaits(AwaitKind.openOrder));
    await shot(tester, '05-libro');
    await tapKey(tester, 'mo-order-barata');
    expect(has('aside-mayra'), isTrue);
    await shot(tester, '06-libro-mayra-al-lado');
    await tapCenter(tester);
    await tapCenter(tester);
    expect(has('aside-mayra'), isFalse);
    await tester.drag(find.byType(Scrollable).last, const Offset(0, 800));
    await wait(tester);
    await tapKey(tester, 'mo-order-tocororo');
    await wait(tester);
    expect(has('aside-mayra'), isTrue, reason: 'Mayra comenta sobre la barra de acciones');
    await shot(tester, '07-tomar-orden');
    await until(tester, c, () => e.awaits(AwaitKind.takeOrder));
    await tapKey(tester, 'mo-take');
    // La orden tomada ya no está en el libro.
    expect(e.trade('tocororo'), isNotNull);
    // El libro, sin la orden tomada; el "+" fuera de `create_order` avisa y no publica.
    await tapKey(tester, 'mo-tab-book');
    expect(has('mo-order-tocororo'), isFalse);
    await shot(tester, '07b-libro-sin-la-tomada');
    {
      await tapKey(tester, 'mo-fab');
      await tapKey(tester, 'mo-side-sell');
      await tester.enterText(find.byKey(const ValueKey('mo-sats')), '2000');
      await wait(tester);
      await tapKey(tester, 'mo-publish');
      expect(find.text(UiStrings.moPublishNotNow), findsOneWidget);
      expect(e.mostronPage, 'book');
      expect(e.mostron!.trades.length, 1);
      await shot(tester, '07c-publicar-fuera');
      await wait(tester, 2500);
    }

    // La factura en Naranjita y pegarla en Mostrón.
    await until(tester, c, () => e.awaits(AwaitKind.createInvoice));
    await tapKey(tester, 'naranjita-receive');
    await tapKey(tester, 'nj-receive-ln');
    await tester.enterText(find.byKey(const ValueKey('nj-invoice-amount')), '1495');
    await wait(tester);
    await tapKey(tester, 'nj-create-invoice');
    await tapKey(tester, 'nj-copy-invoice');
    await until(tester, c, () => e.awaits(AwaitKind.submitInvoice));
    await tapKey(tester, 'mo-paste');
    await shot(tester, '08-recibir-tus-sats');
    await tapKey(tester, 'mo-send-invoice');
    await until(tester, c, () => e.currentLine?.id == 't5');
    await wait(tester);
    await act(tester, c); // El aviso de Mostrón abre el chat.
    await until(tester, c, () => e.awaitedApp == 'tuzona');
    await wait(tester);
    expect(e.mostronPage, 'chat');
    expect(has('mo-alias-line'), isTrue);
    await shot(tester, '09-chat-tarjeta');
    // La hoja "Sobre este nombre".
    await tapKey(tester, 'mo-chat-alias');
    expect(has('mo-alias-sheet'), isTrue);
    await tapKey(tester, 'mo-alias-close');
    // Mantener pulsada la tarjeta para copiarla.
    final card = e.tradeMessages('tocororo').firstWhere((m) => m.text.contains('0000'));
    await tester.longPress(find.byKey(ValueKey('mo-msg-${card.serial}')));
    expect(find.text('Copiado'), findsOneWidget);
    await wait(tester, 1600); // El aviso "Copiado" tapa un momento la barra de abajo.

    // TuZona: "A un amigo" está vacío (es para contactos); "A una tarjeta", con el formulario vacío
    // que rellena el jugador: pegar la tarjeta, escribir el importe, el móvil vacío y ACEPTAR.
    await until(tester, c, () => e.awaits(AwaitKind.pay));
    await tapKey(tester, 'tuzona-service-0');
    expect(ringOn(tester, 'tuzona-to-card'), isTrue, reason: 'La guía lleva a A una tarjeta');
    await shot(tester, '10a-tuzona-transferir');
    await tapKey(tester, 'tuzona-to-friend');
    expect(has('tuzona-no-friends'), isTrue);
    expect(e.tuzonaPage, TzPage.friends);
    await shot(tester, '10b-tuzona-sin-amigos');
    await tapKey(tester, 'tuzona-back');
    await tapKey(tester, 'tuzona-to-card');
    expect(tester.widget<TextField>(find.byKey(const ValueKey('tuzona-card-field'))).controller!.text, isEmpty);
    expect(tester.widget<TextField>(find.byKey(const ValueKey('tuzona-amount'))).controller!.text, isEmpty);
    await tapKey(tester, 'tuzona-card-paste');
    await wait(tester);
    expect(e.tuzonaPage, TzPage.form);
    // Un importe que no es el de la orden: aviso en el campo y no se envía.
    await tester.enterText(find.byKey(const ValueKey('tuzona-amount')), '700');
    await wait(tester);
    await tapKey(tester, 'tuzona-accept');
    expect(find.text(UiStrings.tzAmountMismatch), findsOneWidget);
    expect(e.loading, isFalse);
    expect(e.awaits(AwaitKind.pay), isTrue);
    await shot(tester, '10c-tuzona-importe-equivocado');
    await tester.enterText(find.byKey(const ValueKey('tuzona-amount')), '770');
    await wait(tester);
    await shot(tester, '10-tuzona-formulario');
    await tapKey(tester, 'tuzona-accept');
    await wait(tester, 1300);
    expect(find.text('Transferencia realizada.'), findsWidgets);
    await shot(tester, '10d-tuzona-realizada');
    // Al seguir, los Detalles de la transferencia, como EnZona.
    await until(tester, c, () => e.currentLine?.speaker != 'tuzona');
    await wait(tester);
    expect(e.tuzonaPage, TzPage.details);
    expect(has('tz-details-qr'), isTrue);
    expect(find.text('Transferencia confirmada'), findsOneWidget);
    expect(find.text('0000 0000 0000 2093'), findsOneWidget);
    await shot(tester, '10e-tuzona-detalles');
    // El pensamiento ("Hoy sí.") sale abajo: no tapa la tarjeta, el aviso verde ni el importe.
    if (has('thought-overlay')) {
      final cloud = tester.getRect(find.byType(ThoughtCloud));
      for (final t in ['Transferencia confirmada', '770.00 CUP']) {
        expect(cloud.overlaps(tester.getRect(find.text(t))), isFalse, reason: 'El pensamiento tapa "$t"');
      }
    }

    // Fiat enviado, recibido y calificar.
    await until(tester, c, () => e.awaits(AwaitKind.fiatSent));
    await tapKey(tester, 'mo-fiat-sent');
    await until(tester, c, () => e.awaits(AwaitKind.rate));
    expect(w.lightning.sendable, 9293);
    // La app pide calificar: la pantalla de la operación, con su pista.
    expect(e.mostronPage, 'trade');
    expect(e.hint, isNotNull);
    await shot(tester, '11a-calificar-pide');
    await tapKey(tester, 'mo-star-4');
    await shot(tester, '11-calificar');
    await tapKey(tester, 'mo-rate');
    await until(tester, c, () => !e.awaits(AwaitKind.rate));
    expect(e.trade('tocororo')!.stars, 4);

    // E4: vender al primer comprador (sijú-amable).
    await until(tester, c, () => e.awaits(AwaitKind.createOrder));
    if (!has('mo-fab')) await tapKey(tester, 'mo-tab-book');
    await tapKey(tester, 'mo-fab');
    await tapKey(tester, 'mo-side-sell');
    await tester.enterText(find.byKey(const ValueKey('mo-sats')), '5');
    await wait(tester);
    await tapKey(tester, 'mo-sats-suggest');
    await tapKey(tester, 'mo-publish');
    await until(tester, c, () => e.awaits(AwaitKind.lock));
    expect(find.byKey(const ValueKey('mo-lock-5015')), findsOneWidget);
    await shot(tester, '12-bloquear-tus-sats');
    // Cancelar antes del bloqueo: el diálogo real y el pensamiento; no se cancela.
    await tapKey(tester, 'mo-cancel-trade');
    await tapKey(tester, 'mo-confirm-yes');
    expect(has('thought-overlay'), isTrue);
    await tapKey(tester, 'thought-overlay');
    expect(e.state.vars['quiso_cancelar'], 1);
    await tapKey(tester, 'mo-open-wallet');
    expect(has('nj-summary-sats'), isTrue);
    await tapKey(tester, 'nj-pay-confirm');
    expect((w.lightning.sendable, w.lightning.held), (4278, 5015));
    expect(has('nj-held-5015'), isTrue);
    await shot(tester, '13-naranjita-retenido');

    // QueHay: primero "Dale, te escribo" (el pensamiento lo frena) y después por aquí.
    await until(tester, c, () => e.currentLine?.id == 'c1' && e.scene.id == 's4-tarde');
    await wait(tester);
    await shot(tester, '13b-chat-quehay');
    await tapKey(tester, 'choice-0');
    await tapKey(tester, 'thought-overlay');
    await tapKey(tester, 'choice-1');
    expect(e.state.vars['quehay_tentado'], 1);
    // El comprobante falso en el chat.
    await until(tester, c, () => e.currentLine?.id == 's6' && e.scene.id == 's4-tarde');
    expect(find.byKey(const ValueKey('mo-receipt')), findsOneWidget);
    await shot(tester, '13c-comprobante');
    // El Historial: el pago de esta mañana, nada de él.
    await until(tester, c, () => e.awaits(AwaitKind.tuzonaMovements));
    await tapKey(tester, 'tuzona-service-0');
    await tapKey(tester, 'tuzona-history');
    expect(has('tz-row-TZ8790A5512'), isTrue);
    await until(tester, c, () => e.currentLine?.id == 'c2');
    await tapKey(tester, 'choice-0');
    await until(tester, c, () => e.awaits(AwaitKind.releaseAttempt));
    await tapKey(tester, 'mo-release');
    await tapKey(tester, 'mo-release-yes');
    expect(e.trade('venta1')!.status, TradeStatus.fiatSent, reason: 'Con este comprador no se libera');
    await until(tester, c, () => e.currentLine?.id == 'c2');
    await tapKey(tester, 'choice-1');
    await until(tester, c, () => e.scene.id == 's5-pruebas');
    expect(e.trade('venta1')!.status, TradeStatus.dispute);
    expect(w.lightning.held, 5015);

    // E5: la disputa.
    await wait(tester, 1400);
    await playPruebas(tester, c);
    expect(w.lightning.held, 0);
    expect(w.lightning.sendable, 9293);

    // E6: la venta buena.
    await until(tester, c, () => e.awaits(AwaitKind.createOrder));
    if (!has('mo-fab')) await tapKey(tester, 'mo-tab-book');
    await tapKey(tester, 'mo-fab');
    await tapKey(tester, 'mo-publish');
    await until(tester, c, () => e.awaits(AwaitKind.lock));
    await tapKey(tester, 'mo-open-wallet');
    await tapKey(tester, 'nj-pay-confirm');
    await until(tester, c, () => e.awaits(AwaitKind.tuzonaMovements));
    await tapKey(tester, 'tuzona-service-0');
    await tapKey(tester, 'tuzona-history');
    expect(has('tz-row-TZ8823F0951'), isTrue);
    await shot(tester, '16-historial-ingreso');
    await until(tester, c, () => e.awaits(AwaitKind.release));
    await tapKey(tester, 'mo-release');
    await shot(tester, '17-liberar');
    await tapKey(tester, 'mo-release-yes');
    await until(tester, c, () => e.scene.id == 's7-noche');
    expect((w.lightning.sendable, w.lightning.receivable), (4278, 5522));

    await until(tester, c, () => e.phase == Phase.ended);
    expect(e.maranon!.balance('la-esquina'), 500);
    expect(tester.takeException(), isNull);
    await wait(tester, 4000);
  });
}

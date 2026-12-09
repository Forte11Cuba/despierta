import 'package:despierta/engine/card.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/guide_ring.dart';
import 'package:despierta/phone/hint_layer.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engine/prologue_test.dart' show Bot, follow, loadPrologue;

void main() {
  Future<GameController> boot(WidgetTester tester) async {
    final c = (await tester.runAsync(() => GameController.load(store: MemorySaveStore())))!;
    tester.view.physicalSize = const Size(720, 1520);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(DespiertaApp(controller: c));
    return c;
  }

  /// Portapapeles falso (en los tests no hay sistema): guarda lo que se copia.
  void mockClipboard(WidgetTester tester, [String? initial]) {
    String? clip = initial;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') clip = (call.arguments as Map)['text'] as String?;
      if (call.method == 'Clipboard.getData') return {'text': clip};
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
  }

  Future<String?> readClipboard() async => (await Clipboard.getData(Clipboard.kTextPlain))?.text;

  /// Lleva la partida a TuZona → Transferir → A una tarjeta.
  Future<void> toCardEntry(WidgetTester tester, GameController c) async {
    Bot(c.engine, pick: follow).run(until: (e) => e.awaits(AwaitKind.pay));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('tuzona-service-0')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('tuzona-to-card')));
    await tester.pump();
    expect(c.engine.tuzonaPage, TzPage.card);
  }

  GuideRingState ringOf(WidgetTester tester, Key key) =>
      tester.state<GuideRingState>(find.ancestor(of: find.byKey(key), matching: find.byType(GuideRing)).first);

  testWidgets('A una tarjeta: un número equivocado muestra `card_error`; el correcto, el formulario', (tester) async {
    final c = await boot(tester);
    await toCardEntry(tester, c);
    final t = c.engine.transfer!;
    final field = find.byKey(const ValueKey('tuzona-card-field'));
    // Se agrupa de 4 en 4 y no pasa de 16 cifras.
    await tester.enterText(field, '11112222333344445');
    await tester.pump();
    expect(tester.widget<TextField>(field).controller!.text, '1111 2222 3333 4444');
    expect(find.text(t.cardError!), findsOneWidget);
    expect(c.engine.tuzonaPage, TzPage.card);
    await tester.pump(const Duration(seconds: 2));
    // Se reintenta en el mismo campo, tecleando.
    await tester.enterText(field, t.card!);
    await tester.pump();
    expect(c.engine.tuzonaPage, TzPage.form);
    expect(find.text('Transferir a una tarjeta'), findsOneWidget);
    expect(find.text(formatCard(t.card!)), findsOneWidget);
    expect(find.text(t.to!), findsOneWidget);
    expect(find.text(t.amount!), findsOneWidget);
    expect(find.text(t.note!), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tuzona-accept')));
    await tester.pump();
    expect(c.engine.loading, isTrue);
    // La ruedita se para sola a los 5 s.
    await tester.pump(const Duration(seconds: 6));
    expect(c.engine.loading, isFalse);
  });

  testWidgets('pulsación larga copia la tarjeta en el chat de Yunior y Pegar la escribe', (tester) async {
    mockClipboard(tester);
    final c = await boot(tester);
    final card = loadPrologue().sceneIndex['s3-tuzona']!.transfer!.card!;
    // La línea del chat de Yunior con el número (elegir "¿Me pasas tu tarjeta?").
    Bot(
      c.engine,
      pick: follow,
    ).run(until: (e) => e.currentLine?.text != null && cardDigits(e.text(e.currentLine!.text!)) == card);
    await tester.pump();
    final msg = find.text(c.engine.text(c.engine.currentLine!.text!));
    expect(msg, findsOneWidget);
    final line = c.engine.currentLine!.id;
    await tester.longPress(msg);
    await tester.pump();
    expect(find.text(UiStrings.copied), findsOneWidget);
    expect(cardDigits((await readClipboard())!), card);
    expect(c.engine.currentLine!.id, line, reason: 'Copiar no hace avanzar la historia');
    await tester.pump(const Duration(seconds: 2));

    await toCardEntry(tester, c);
    await tester.tap(find.byKey(const ValueKey('tuzona-card-paste')));
    await tester.pump();
    await tester.pump();
    expect(c.engine.tuzonaPage, TzPage.form);
    expect(find.text(formatCard(card)), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Pegar extrae solo las cifras', (tester) async {
    final c = await boot(tester);
    await toCardEntry(tester, c);
    mockClipboard(tester, 'Tarjeta: 1234-56');
    await tester.tap(find.byKey(const ValueKey('tuzona-card-paste')));
    await tester.pump();
    await tester.pump();
    final field = find.byKey(const ValueKey('tuzona-card-field'));
    expect(tester.widget<TextField>(field).controller!.text, '1234 56');
    expect(c.engine.tuzonaPage, TzPage.card);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('tras 15 s sin progreso el "?" late; el globo sale solo al tocarlo y se cierra al tocar fuera', (
    tester,
  ) async {
    final c = await boot(tester);
    final e = c.engine;
    // Línea sin `await`: ni globo ni "?".
    Bot(e, pick: follow).run(until: (e) => e.phase == Phase.story && e.currentLine?.awaitSpec == null);
    await tester.pump();
    expect(find.byKey(const ValueKey('hint-button')), findsNothing);
    await tester.pump(const Duration(seconds: 20));
    expect(find.byKey(const ValueKey('hint-bubble')), findsNothing);

    Bot(e, pick: follow).run(until: (e) => e.awaits(AwaitKind.pay));
    await tester.pump();
    final screens = e.currentLine!.hintScreens!;
    final line = e.currentLine!.id;
    expect(find.byKey(const ValueKey('hint-button')), findsOneWidget);
    await tester.pump(const Duration(seconds: 14));
    expect(c.hintPulse.value, isFalse);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    // El globo ya no sale solo: el "?" late.
    expect(find.byKey(const ValueKey('hint-bubble')), findsNothing);
    expect(c.hintPulse.value, isTrue);
    await tester.tap(find.byKey(const ValueKey('hint-button')));
    await tester.pump();
    expect(find.text(e.text(screens['home']!)), findsOneWidget);
    expect(c.hintPulse.value, isFalse);
    // Tocar fuera lo cierra (ese toque no hace nada más); la historia no avanza.
    await tester.tapAt(const Offset(180, 700));
    await tester.pump();
    expect(find.byKey(const ValueKey('hint-bubble')), findsNothing);
    expect(e.tuzonaPage, TzPage.home);
    expect(e.currentLine!.id, line);
    // Con el globo cerrado, la pantalla responde; otra pantalla, otra pista.
    await tester.tap(find.byKey(const ValueKey('tuzona-service-0')));
    await tester.pump();
    expect(e.tuzonaPage, TzPage.transfer);
    await tester.tap(find.byKey(const ValueKey('hint-button')));
    await tester.pump();
    expect(find.text(e.text(screens['transfer']!)), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('hint-bubble')));
    await tester.pump();
    expect(find.byKey(const ValueKey('hint-bubble')), findsNothing);
    expect(e.awaits(AwaitKind.pay), isTrue);
    await tester.pump(const Duration(seconds: 16));
    expect(find.byKey(const ValueKey('hint-bubble')), findsNothing, reason: 'Nunca sale solo');
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('"?" muestra la pista de la tarjeta y la flecha que vuelve a Transferir late', (tester) async {
    final c = await boot(tester);
    await toCardEntry(tester, c);
    final hint = c.engine.text(c.engine.currentLine!.hintScreens!['card']!);
    const back = ValueKey('tuzona-back');
    expect(ringOf(tester, back).pulsing, isFalse);
    await tester.tap(find.byKey(const ValueKey('hint-button')));
    await tester.pump();
    await tester.pump();
    expect(find.text(hint), findsOneWidget);
    expect(c.hintShown.value, isTrue);
    expect(ringOf(tester, back).pulsing, isTrue);
    // Al cerrar el globo, la flecha deja de latir.
    await tester.tap(find.byKey(const ValueKey('hint-bubble')));
    await tester.pump();
    await tester.pump();
    expect(ringOf(tester, back).pulsing, isFalse);
    await tester.pump(const Duration(seconds: 2));
  });

  for (final reduce in [false, true]) {
    testWidgets('el aro de Atrás ${reduce ? 'queda fijo con animaciones reducidas' : 'late'}', (tester) async {
      if (reduce) {
        tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
          disableAnimations: true,
        );
        addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      }
      final c = await boot(tester);
      Bot(c.engine, pick: follow).run(until: (e) => e.suggestsBack);
      await tester.pump();
      final ring = ringOf(tester, const ValueKey('nav-back'));
      expect(ring.pulsing, !reduce);
      if (!reduce) {
        // Medio ciclo de 600 ms: el aro sigue latiendo sin reconstruir la pantalla.
        await tester.pump(GuideRing.half);
        expect(ring.pulsing, isTrue);
      }
      await tester.pump(const Duration(seconds: 2));
    });
  }

  test('ninguna tarjeta ficticia del juego pasa Luhn', () {
    final cards = [
      ...UiStrings.tzFakeCards,
      for (final s in loadPrologue().scenes)
        if (s.transfer?.card != null) s.transfer!.card!,
    ];
    expect(cards.length, greaterThan(UiStrings.tzFakeCards.length));
    for (final n in cards) {
      expect(n, matches(RegExp(r'^\d{16}$')));
      expect(luhnValid(n), isFalse, reason: n);
    }
    // El comprobador sí reconoce un número que pasa Luhn.
    expect(luhnValid('4111111111111111'), isTrue);
  });

  test(
    'la capa de pistas espera 15 s',
    () => expect(HintLayer(hint: null, hintKey: '', shown: ValueNotifier(false)).delay, const Duration(seconds: 15)),
  );
}

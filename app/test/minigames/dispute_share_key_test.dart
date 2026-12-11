// El paso `share_key` de "Las pruebas" (script.md §12.13): compartir la clave del chat con el
// árbitro. Lógica (confirmar, cancelar, repetir el guardado) y la vista (botón, hoja, tarjeta).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:despierta/bitcoin_apps/mostron/mostron_app.dart' show MoColors;
import 'package:despierta/minigames/dispute/dispute_game.dart';
import 'package:despierta/minigames/dispute/dispute_view.dart';
import 'package:despierta/phone/guide_ring.dart';
import 'package:despierta/phone/theme.dart' show DColors;
import 'package:despierta/phone/ui_strings.dart';

DisputeSpec spec({bool withKey = true}) => DisputeSpec.parse({
  'trade': 'venta1',
  'labels': {'header': 'Disputa', 'waiting': 'Esperando', 'taken': 'Tomada', 'attach': 'Adjuntar'},
  'steps': [
    {'wait_arbiter': true},
    {
      'say': {'name': 'arbitro', 'text': 'Comparta la clave.'},
    },
    if (withKey)
      {
        'share_key': {
          'title': 'Compartir la clave?',
          'body': 'Solo ese chat.',
          'confirm': 'Compartir',
          'shared': 'Clave compartida.',
          'refuse': {'name': 'tu', 'thought': true, 'text': 'Sin la clave no lee nada.'},
        },
      },
    {
      'attach': {
        'options': [
          {'id': 'historial', 'text': 'Historial', 'correct': true},
          {
            'id': 'comprobante',
            'text': 'Comprobante',
            'wrong': {'name': 'arbitro', 'text': 'No vale.'},
          },
        ],
      },
    },
    {'result': 'cancel'},
    {'finish': true},
  ],
  'hints': {'share_key': 'Toca la llave.', 'attach': 'Adjunta.', 'write': 'Escribe.', 'finish': 'Termina.'},
});

/// Hasta que el paso `share_key` espera el botón.
DisputeGame toKey() {
  final g = DisputeGame(spec())..start();
  expect(g.showKey, isFalse, reason: 'Antes del árbitro no hay llave');
  expect(g.canShareKey, isFalse);
  g.arrive();
  expect(g.showKey, isTrue);
  expect(g.canShareKey, isFalse, reason: 'Primero el globo del árbitro');
  g.shareKey(); // Antes del paso, no hace nada.
  expect(g.log, ['arrived']);
  g.tap();
  expect(g.step!.kind, DisputeStepKind.shareKey);
  expect(g.canShareKey, isTrue);
  expect(g.waitsTap, isFalse, reason: 'Espera el botón, no un toque en el chat');
  expect(g.canAttach, isFalse);
  return g;
}

void main() {
  test('confirmar: tarjeta con `shared`, el paso termina y la llave se queda verde', () {
    final g = toKey();
    expect(g.hint?.plain, 'Toca la llave.');
    g.shareKey();
    expect(g.keyShared?.plain, 'Clave compartida.');
    expect(g.entries.last, isA<DisputeKeyShared>());
    expect(g.step!.kind, DisputeStepKind.attach);
    expect(g.canAttach, isTrue);
    // Otra vez: no pasa nada.
    final n = g.entries.length;
    g.shareKey();
    g.refuseKey();
    expect(g.entries.length, n);
    expect(g.thought, isNull);
    expect(g.log, ['arrived', 'tap', 'key']);
  });

  test('cancelar: el pensamiento `refuse` y se vuelve a esperar el botón', () {
    final g = toKey();
    g.refuseKey();
    expect(g.thought?.plain, 'Sin la clave no lee nada.');
    expect(g.canShareKey, isFalse, reason: 'Con la nube a la vista, no');
    g.tap();
    expect(g.thought, isNull);
    expect(g.step!.kind, DisputeStepKind.shareKey);
    expect(g.canShareKey, isTrue);
    expect(g.keyShared, isNull);
    expect(g.entries.whereType<DisputeKeyShared>(), isEmpty);
    g.shareKey();
    expect(g.step!.kind, DisputeStepKind.attach);
  });

  test('repetir el guardado: el mismo punto, con la llave compartida o la nube', () {
    final g = toKey()
      ..refuseKey()
      ..tap()
      ..shareKey()
      ..attach(1)
      ..attach(0);
    final back = DisputeGame.replay(spec(), g.log);
    expect(back.log, g.log);
    expect(back.index, g.index);
    expect(back.keyShared?.plain, 'Clave compartida.');
    expect(back.entries.length, g.entries.length);
    expect(back.result, 'cancel');

    final mid = DisputeGame.replay(spec(), ['arrived', 'tap', 'nokey']);
    expect(mid.thought?.plain, 'Sin la clave no lee nada.');
    expect(mid.step!.kind, DisputeStepKind.shareKey);
  });

  test('sin `share_key`, no hay llave', () {
    final g = DisputeGame(spec(withKey: false))..start();
    g.arrive();
    expect(g.showKey, isFalse);
  });

  testWidgets('la vista: llave en la cabecera, hoja con Cancelar y `confirm`, tarjeta y botón verde', (tester) async {
    var log = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DisputeView(
            spec: spec(),
            text: (t) => t.toString(),
            onResult: (_) {},
            onComplete: () {},
            onLog: (l) => log = l,
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('dp-key')), findsNothing, reason: 'Sin árbitro, sin llave');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byKey(const ValueKey('dp-key')), findsOneWidget);
    // Antes del paso no abre nada y el aro naranja está apagado.
    expect(tester.widget<GuideRing>(find.byKey(const ValueKey('dp-key-ring'))).active, isFalse);
    await tester.tap(find.byKey(const ValueKey('dp-key')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('dp-key-title')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('dispute-chat')));
    await tester.pump();

    // En el paso `share_key`: aro naranja circular activo y sin borde lima interior pegado.
    final activeRing = tester.widget<GuideRing>(find.byKey(const ValueKey('dp-key-ring')));
    expect(activeRing.active, isTrue);
    expect(activeRing.color, DColors.orange);
    expect(activeRing.strokeWidth, 3.0);
    expect(activeRing.shape, BoxShape.circle);
    final innerBox = tester.widget<Container>(
      find.descendant(of: find.byKey(const ValueKey('dp-key')), matching: find.byType(Container)),
    );
    expect((innerBox.decoration as BoxDecoration).border, isNull);

    // Cancelar: el pensamiento apaga el aro hasta que se cierra.
    await tester.tap(find.byKey(const ValueKey('dp-key')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Compartir la clave?'), findsOneWidget);
    expect(find.text(UiStrings.moCancel), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('dp-key-cancel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('dp-thought')), findsOneWidget);
    expect(find.text('Sin la clave no lee nada.'), findsOneWidget);
    expect(tester.widget<GuideRing>(find.byKey(const ValueKey('dp-key-ring'))).active, isFalse);
    await tester.tap(find.byKey(const ValueKey('dp-thought')));
    await tester.pump();
    expect(tester.widget<GuideRing>(find.byKey(const ValueKey('dp-key-ring'))).active, isTrue);

    // Compartir: la tarjeta, la llave verde, el aro apagado y su texto accesible.
    await tester.tap(find.byKey(const ValueKey('dp-key')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('dp-key-confirm')));
    await tester.pumpAndSettle();
    expect(tester.widget<GuideRing>(find.byKey(const ValueKey('dp-key-ring'))).active, isFalse);
    expect(find.byKey(const ValueKey('dp-key-shared')), findsOneWidget);
    expect(find.bySemanticsLabel('Clave compartida.'), findsWidgets);
    final icon = tester.widget<Icon>(
      find.descendant(of: find.byKey(const ValueKey('dp-key')), matching: find.byIcon(Icons.key_rounded)),
    );
    expect(icon.color, MoColors.lime);
    expect(log, ['arrived', 'tap', 'nokey', 'tap', 'key']);

    // Otra vez: no pasa nada.
    await tester.tap(find.byKey(const ValueKey('dp-key')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('dp-key-title')), findsNothing);
    expect(log.last, 'key');
    await tester.pump(const Duration(seconds: 20));
  });
}

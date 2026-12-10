// "Dos cubos" (capítulo 4, s3-cubos) jugado como una persona, desde la escena, con el tiempo
// corriendo y las animaciones puestas, solo con lo que se ve: la caja fuerte (Guardar en la caja,
// la hoja firmada y sus dos copias, la línea de abrir en "La cadena"), los cubos de tamaños (primero
// uno que no es, luego el bueno), los pagos (con el rechazo de 8), la pregunta (primero mal) y el
// cierre (la caja vuelve, se abre y cada uno se lleva sus monedas; la línea de cerrar). Los textos
// se leen del guion, no se fijan aquí.

import 'package:despierta/engine/model.dart';
import 'package:despierta/minigames/channel/channel_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'person_driver.dart';

void main() {
  testWidgets('s3-cubos: la caja, el cubo, los pagos, la pregunta y el cierre, con toques', (tester) async {
    final c = await bootAt(tester, '04-the-lightning/s3-cubos');
    final e = c.engine;
    await wait(tester, 600);
    expect(e.scene.id, 's3-cubos');
    final spec = e.minigame! as ChannelSpec;
    String text(GText g) => e.text(g);
    ChannelStep first(ChannelStepKind k) => spec.steps.firstWhere((s) => s.kind == k);

    bool visible(String key) => find.byKey(ValueKey(key)).hitTestable().evaluate().isNotEmpty;
    bool shown(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;

    String bubble() {
      for (final k in ['channel-say', 'channel-feedback', 'channel-ask', 'channel-hint-text']) {
        final f = find.byKey(ValueKey(k));
        if (f.evaluate().isNotEmpty) {
          return find
              .descendant(of: f, matching: find.byType(Text))
              .evaluate()
              .map((el) => (el.widget as Text).data)
              .join(' ');
        }
      }
      return '';
    }

    Future<void> tap(String key, {int ms = 300}) async {
      expect(visible(key), isTrue, reason: '$key no se ve o no se puede tocar');
      await tester.tap(find.byKey(ValueKey(key)).hitTestable().first);
      await wait(tester, ms);
    }

    bool enabled(String key) =>
        (tester.widget(
          find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(FilledButton)),
        ) as FilledButton).onPressed !=
        null;

    final open = first(ChannelStepKind.open);
    final water = first(ChannelStepKind.water);
    final close = first(ChannelStepKind.close);
    final ask = first(ChannelStepKind.ask);
    final pays = spec.steps.where((s) => s.kind == ChannelStepKind.pay).toList();
    final refused = pays.firstWhere((p) => p.refuse != null);

    // Los globos se pasan unos con la flecha y otros tocando la mesa: siempre hay flecha y botón.
    var talks = 0;
    Future<void> talk() async {
      expect(visible('channel-next'), isTrue, reason: 'Con un globo, siempre hay un botón');
      if (shown('channel-say') || shown('channel-feedback')) {
        expect(find.byKey(const ValueKey('table-bubble-more')), findsOneWidget);
      }
      if (talks++ % 2 == 0) {
        await tap('channel-next');
      } else {
        await tester.tapAt(const Offset(180, 300));
        await wait(tester, 300);
      }
    }

    var opened = false, picked = false, asked = false, wasRefused = false, closed = false;
    var paid = 0;
    for (var i = 0; i < 80 && e.scene.id == 's3-cubos'; i++) {
      expect(tester.takeException(), isNull);
      if (visible('channel-open')) {
        // 1. La caja fuerte: tus monedas junto a tus manos; Tomás, sin nada.
        expect(shown('channel-box-open'), isTrue);
        expect(shown('channel-coins-tu-${spec.start['tu']}'), isTrue);
        expect(shown('channel-coins-tomas-${spec.start['tomas']}'), isTrue);
        expect(shown('channel-key-0') && shown('channel-key-1'), isTrue, reason: 'Una llave junto a cada mano');
        await tap('channel-open', ms: 200);
        // La hoja sale y se firma antes de cerrar la caja.
        await wait(tester, 1500);
        expect(shown('channel-signing'), isTrue);
        expect(shown('channel-box-open'), isTrue, reason: 'Se firma antes de cerrar');
        await wait(tester, 3600);
        expect(shown('channel-box-shut'), isTrue);
        expect(shown('channel-signing'), isFalse);
        expect(shown('channel-copy-tu-10-0') && shown('channel-copy-tomas-10-0'), isTrue, reason: 'Dos copias');
        expect(find.text(text(open.line!)), findsOneWidget, reason: 'La cadena: la línea de abrir');
        opened = true;
      } else if (visible('channel-bucket-${water.pick}') && !picked) {
        // 2. Los cubos de tamaños: primero uno que no es.
        for (final n in water.sizes) {
          expect(find.text('$n ${n == 1 ? 'litro' : 'litros'}'), findsOneWidget);
        }
        final wrong = water.sizes.firstWhere((n) => n != water.pick);
        await tap('channel-bucket-$wrong');
        expect(bubble(), contains(text(water.wrong!)));
        await talk();
        await tap('channel-bucket-${water.pick}', ms: 1800);
        expect(shown('channel-buckets'), isTrue);
        expect(shown('channel-you-10') && shown('channel-other-0'), isTrue);
        picked = true;
      } else if (visible('channel-pay') && enabled('channel-pay')) {
        final p = pays.where((p) => p.from == channelYou).elementAt(paid);
        expect(find.text('${text(spec.labels['pay']!)} ${p.amount}'), findsOneWidget);
        await tap('channel-pay', ms: 1200);
        if (p.refuse != null) {
          // Pasar 8 con 7 en tu cubo: no pasa nada y Tomás dice que no.
          expect(bubble(), contains(text(p.refuse!)));
          expect(shown('channel-you-7') && shown('channel-other-3'), isTrue);
          expect(enabled('channel-pay'), isFalse, reason: 'El botón se queda, apagado');
          wasRefused = true;
          await talk();
        } else {
          expect(shown('channel-copy-tu-7-3'), isTrue, reason: 'La hoja se reescribe');
        }
        paid++;
      } else if (visible('channel-option-0')) {
        // La pregunta: primero mal.
        expect(bubble(), contains(text(ask.ask!.text)));
        final bad = ask.options.indexWhere((o) => !o.correct);
        await tap('channel-option-$bad');
        expect(bubble(), contains(text(ask.wrong!)));
        await talk();
        await tap('channel-option-${ask.options.indexWhere((o) => o.correct)}');
        asked = true;
      } else if (visible('channel-close')) {
        expect(shown('channel-you-9') && shown('channel-other-1'), isTrue, reason: 'Tomás pasó 2');
        expect(shown('channel-copy-tu-9-1'), isTrue);
        await tap('channel-close', ms: 600);
        // La caja vuelve, cerrada, y se abre con las dos llaves.
        expect(shown('channel-box-shut'), isTrue);
        await wait(tester, 3200);
        expect(shown('channel-box-open'), isTrue);
        expect(shown('channel-coins-tu-9') && shown('channel-coins-tomas-1'), isTrue);
        expect(find.text('9 monedas'), findsOneWidget);
        expect(find.text('1 moneda'), findsOneWidget);
        expect(find.text(text(open.line!)), findsOneWidget);
        expect(find.text(text(close.line!)), findsOneWidget, reason: 'La cadena: la línea de cerrar');
        closed = true;
      } else if (visible('channel-finish')) {
        await tap('channel-finish', ms: 600);
      } else if (visible('channel-next')) {
        await talk();
      } else {
        await wait(tester, 300);
      }
    }
    expect([opened, picked, wasRefused, asked, closed], everyElement(isTrue));
    expect(paid, 2);
    expect(refused.amount, 8);
    expect(e.scene.id, isNot('s3-cubos'));
    expect(tester.takeException(), isNull);
  });
}

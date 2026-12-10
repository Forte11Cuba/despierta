// Arreglos tras jugar el capítulo 3, probados como una persona: Recuperar con escritura rápida
// (nada borra ni salta casillas), en vertical con "Tu hoja" debajo a 360×640 y en pantalla ancha;
// el diálogo de Borrar cabe a 360 dp; Ajustes por secciones; bloques anteriores en Ver el bloque;
// y "La hoja" con una sola columna fija, abajo junto al botón, y la mano entrando desde abajo.

import 'package:despierta/bitcoin_apps/naranjita/naranjita_app.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_chain.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/minigames/table/table_stage.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/ui_strings.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<GameController> boot(WidgetTester tester, String start, Size size) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final c = (await tester.runAsync(() => GameController.load(store: MemorySaveStore(), start: start)))!;
    await tester.pumpWidget(DespiertaApp(controller: c));
    return c;
  }

  Future<void> wait(WidgetTester tester, [int ms = 600]) async {
    for (var i = 0; i < ms ~/ 100; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, String key) async {
    final f = find.byKey(ValueKey(key));
    expect(f, findsWidgets, reason: key);
    await tester.ensureVisible(f.first);
    await tester.tap(f.first);
    await wait(tester);
  }

  /// Hasta que se pide borrar la wallet (E6), con la mano del motor (ya probado en otros tests).
  Future<void> toWipe(WidgetTester tester, GameController c) async {
    final e = c.engine;
    for (var i = 0; i < 300 && !e.awaits(AwaitKind.wipeWallet); i++) {
      final a = e.pendingAwait;
      if (e.flashThought != null || (e.waitsForTap && e.autoAdvanceIn == null)) {
        e.advance();
      } else if (e.banner?.opensApp == true && e.awaits(AwaitKind.notification)) {
        e.tapBanner();
      } else if (a?.kind == AwaitKind.app) {
        while (e.screenApp != 'home') {
          e.goBack();
        }
        e.openApp(a!.value!);
      } else if (a?.kind == AwaitKind.copyAddress) {
        await tester.runAsync(() async {
          while (e.naranjita!.address == null) {
            await Future<void>.delayed(const Duration(milliseconds: 50));
          }
        });
        e.copyAddress();
      } else if (a?.kind == AwaitKind.paste) {
        if (e.openChatKey != e.pasteChat) e.openChat(e.pasteChat!);
        e.paste();
      } else if (a?.kind == AwaitKind.send) {
        e.send();
      }
      await wait(tester, 400);
    }
    expect(e.awaits(AwaitKind.wipeWallet), isTrue);
    while (e.screenApp != 'home') {
      await tap(tester, 'nav-back');
    }
    await tap(tester, 'home-naranjita');
    await tap(tester, 'naranjita-settings');
  }

  String slot(WidgetTester tester, int n) {
    final t = tester.widget<Text>(find.descendant(of: find.byKey(ValueKey('nj-slot-$n')), matching: find.byType(Text)));
    return t.data!.substring('$n. '.length);
  }

  for (final size in const [Size(360, 640), Size(1280, 720)]) {
    testWidgets('Recuperar a ${size.width.round()}×${size.height.round()}: escritura rápida, nada salta ni se borra', (
      tester,
    ) async {
      final c = await boot(tester, '03-twelve-words/s6-recibir', size);
      final e = c.engine;
      final w = e.naranjita!;
      final words = w.sheet!;
      await toWipe(tester, c);
      // Ajustes por secciones: lo peligroso aparte, Acerca de al final.
      expect(find.text(UiStrings.njSecBackup), findsOneWidget);
      expect(find.text(UiStrings.njSecPhone), findsOneWidget);
      await tap(tester, 'nj-wipe');
      // El diálogo cabe a 360 dp.
      final dialog = tester.getRect(find.descendant(of: find.byType(Dialog), matching: find.byType(Material)).first);
      expect(dialog.width, lessThanOrEqualTo(328));
      expect(tester.takeException(), isNull);
      await tap(tester, 'nj-wipe-yes');
      await tap(tester, 'nj-wipe-do');
      expect(w.hasWallet, isFalse);
      await tap(tester, 'nj-restore');
      expect(tester.takeException(), isNull, reason: 'Sin desbordamiento');
      // "Tu hoja" debajo del teléfono.
      final sheet = tester.getRect(find.byKey(const ValueKey('your-sheet')));
      final screen = tester.getRect(find.byKey(const ValueKey('nj-restore-screen')));
      expect(sheet.top, greaterThanOrEqualTo(screen.bottom - 1));

      // Rápido: las letras sin esperar, la sugerencia y en seguida la siguiente palabra.
      Future<void> fast(String word, {int letters = 4}) async {
        for (final ch in word.substring(0, word.length < letters ? word.length : letters).split('')) {
          await tester.tap(find.byKey(ValueKey('nj-key-$ch')));
          await tester.pump(const Duration(milliseconds: 30));
        }
        await tester.tap(find.byKey(ValueKey('nj-suggest-$word')));
        await tester.pump(const Duration(milliseconds: 30));
      }

      for (var i = 0; i < 8; i++) {
        await fast(words[i]);
      }
      for (var i = 0; i < 8; i++) {
        expect(slot(tester, i + 1), words[i]);
      }
      // Se salta a la 11 a mano: la 9 y la 10 siguen vacías y nada más cambia.
      await tester.tap(find.byKey(const ValueKey('nj-slot-11')));
      await tester.pump();
      await fast(words[10]);
      expect(slot(tester, 11), words[10]);
      expect(slot(tester, 9), '');
      expect(slot(tester, 10), '');
      // Tras la 11, a la siguiente vacía después de ella (la 12), no hacia atrás.
      await fast(words[11]);
      expect(slot(tester, 12), words[11]);
      // Ahora la 9 (primera vacía). A medio escribir se toca la 10: lo tecleado no se pierde ni va
      // a otra casilla; si lleva a una sola palabra, queda escrita en la 9.
      expect(slot(tester, 9), '');
      // La semilla es al azar: 103 palabras BIP-39 tienen solo 3 letras ("act", "add"…); esas se
      // teclean enteras (la exacta también resuelve, aunque empiece otras).
      final w9 = words[8];
      for (final ch in w9.substring(0, w9.length < 4 ? w9.length : 4).split('')) {
        await tester.tap(find.byKey(ValueKey('nj-key-$ch')));
        await tester.pump(const Duration(milliseconds: 30));
      }
      await tester.tap(find.byKey(const ValueKey('nj-slot-10')));
      await tester.pump();
      expect(slot(tester, 9), words[8], reason: 'Cuatro letras (o la palabra entera) bastan en la lista BIP-39');
      await fast(words[9]);
      for (var i = 0; i < 12; i++) {
        expect(slot(tester, i + 1), words[i], reason: 'casilla ${i + 1}');
      }
      // Corregir una casilla llena solo cambia esa.
      await tester.tap(find.byKey(const ValueKey('nj-slot-3')));
      await tester.pump();
      await fast(words[2]);
      for (var i = 0; i < 12; i++) {
        expect(slot(tester, i + 1), words[i]);
      }
      await tap(tester, 'nj-restore-do');
      await wait(tester, 2500);
      expect(w.hasWallet, isTrue);
      expect(tester.takeException(), isNull);
      await wait(tester, 4000);
    });
  }

  testWidgets('Ver el bloque: se puede ir a bloques anteriores, cada uno con su "hace…"', (tester) async {
    final c = await boot(tester, '03-twelve-words/s6-recibir', const Size(360, 640));
    final e = c.engine;
    await toWipe(tester, c);
    // De Ajustes, con la flecha de la app, al inicio de Naranjita.
    await tester.tap(find.descendant(of: find.byType(NjBar), matching: find.byType(IconButton)));
    await wait(tester);
    final w = e.naranjita!;
    await tap(tester, 'naranjita-movement-${w.lastConfirmed!.height}');
    await tap(tester, 'nj-view-block');
    await wait(tester, 1500);
    // El bloque del movimiento, el resaltado.
    final mine = find.descendant(
      of: find.byKey(const ValueKey('nj-my-block')),
      matching: find.byWidgetPredicate(
        (x) => x.key is ValueKey && '${(x.key as ValueKey).value}'.startsWith('nj-chain-'),
      ),
    );
    final h = int.parse('${(tester.widget(mine.first).key as ValueKey).value}'.split('-').last);
    // La fila de bloques (se fija ya: al desplazarse, el del jugador sale de la vista).
    final list = find.byWidget(
      tester.widget(find.ancestor(of: find.byKey(ValueKey('nj-chain-$h')), matching: find.byType(Scrollable)).first),
    );
    await tester.dragUntilVisible(find.byKey(ValueKey('nj-chain-${h - 10}')), list, const Offset(-200, 0));
    expect(find.byKey(ValueKey('nj-chain-${h - 10}')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(ValueKey('nj-chain-${h - 10}')),
        matching: find.text(UiStrings.njAgo(blockAges(w.tip!, w.tip! - h + 11)[w.tip! - h + 10])),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await wait(tester, 4000);
  });

  testWidgets(
    'La hoja como una persona: teléfono arriba, hoja abajo con una columna fija, la mano desde abajo al escribir',
    (tester) async {
      final c = await boot(tester, '03-twelve-words/s4-naranjita', const Size(360, 640));
      final e = c.engine;
      Future<void> thoughts() async {
        while (e.thought != null) {
          await tester.tap(find.byKey(const ValueKey('thought-overlay')));
          await wait(tester);
        }
      }

      Future<void> tapScreen() async {
        await tester.tapAt(const Offset(180, 200));
        await wait(tester);
      }

      Future<void> backupThoughts() async {
        while (find.byKey(const ValueKey('backup-thought')).evaluate().isNotEmpty) {
          await tapScreen();
        }
      }

      await wait(tester);
      while (e.screenApp != 'home') {
        await tap(tester, 'nav-back');
      }
      await tap(tester, 'home-apklisto');
      await thoughts();
      await tap(tester, 'apklisto-row-action-naranjita');
      await wait(tester, 3500);
      await thoughts();
      await tap(tester, 'apklisto-open');
      await tap(tester, 'nj-create');
      await tap(tester, 'nj-show-words');
      await backupThoughts();
      await tap(tester, 'backup-show');
      final words = e.naranjita!.mnemonic!.split(' ');
      final hand = find.byWidgetPredicate((w) => w is KitObject && w.kit.contains('escribe'));
      Rect? first;
      for (var i = 1; i <= 12; i++) {
        await backupThoughts();
        if (find.byKey(const ValueKey('backup-screenshot-0')).evaluate().isNotEmpty) {
          await tap(tester, 'backup-screenshot-0');
          await backupThoughts();
        }
        // El teléfono, arriba, enseña la palabra; la mano, junto al renglón que toca.
        final word = tester.getRect(find.byKey(ValueKey('backup-word-$i')));
        expect(hand, findsOneWidget);
        // La hoja, abajo, cerca del botón; la mano escribe en ella y entra desde abajo: la esquina de
        // la pieza junto a la punta del lápiz (girada, unos 16 por encima de la punta) en la hoja, a
        // la altura del renglón que toca, y la manga (la otra esquina) muy por debajo.
        final sheet = tester.getRect(find.byKey(ValueKey('backup-sheet-${i - 1}')));
        final button = tester.getRect(find.byKey(const ValueKey('backup-write')));
        expect(button.top - sheet.bottom, inInclusiveRange(0, 100), reason: 'La hoja, cerca del botón');
        // La pieza `escribe-abajo`, sin girar: la punta del lápiz arriba a la izquierda (medida en
        // la variante `n`) y la manga abajo a la derecha.
        final r = tester.getRect(hand);
        expect(tester.widget<KitObject>(hand).kit, 'hands-jugador-n-escribe-abajo');
        final tip = r.topLeft + Offset(0.014 * r.width, 0.044 * r.height);
        expect(sheet.contains(tip), isTrue, reason: 'La punta del lápiz, en la hoja');
        // En el lienzo la hoja mide 260 de ancho (escalado a la pantalla).
        final k = sheet.width / 260;
        expect(
          (tip.dy - (sheet.top + (8 + (i - 1) * 15.5 + 15.5 * 0.55) * k)).abs(),
          lessThan(3),
          reason: 'En el renglón $i',
        );
        expect(r.bottom, greaterThan(tip.dy + 150), reason: 'La manga, hacia abajo');
        expect(r.right, greaterThan(tip.dx + 150), reason: 'La manga, a la derecha');
        await tap(tester, 'backup-write');
        final line = tester.getRect(find.byKey(ValueKey('sheet-word-$i')));
        expect(line.top, greaterThan(word.bottom), reason: 'La hoja va debajo del teléfono');
        first ??= line;
        // Una sola columna: misma x, un renglón debajo del otro; el 1 no se mueve al escribir.
        expect(line.left, first.left);
        expect(tester.getRect(find.byKey(const ValueKey('sheet-word-1'))), first);
        if (i > 1) {
          expect(line.top, greaterThan(tester.getRect(find.byKey(ValueKey('sheet-word-${i - 1}'))).top));
        }
        expect(tester.widget<Text>(find.byKey(ValueKey('sheet-word-$i'))).data, '$i. ${words[i - 1]}');
      }
      await backupThoughts();
      await tap(tester, 'backup-done');
      expect(hand, findsNothing, reason: 'Sin mano cuando no escribe');
      for (var k = 0; k < 3; k++) {
        final ask = find.byWidgetPredicate(
          (w) => w.key is ValueKey && '${(w.key as ValueKey).value}'.startsWith('backup-ask-'),
        );
        final n = int.parse('${(tester.widget(ask).key as ValueKey).value}'.split('-').last);
        // Mientras se comprueba, la hoja entera a la vista: los botones no tapan el renglón 12.
        final buttons = tester.getRect(find.byKey(ValueKey('backup-option-${words[n - 1]}')));
        expect(tester.getRect(find.byKey(const ValueKey('sheet-word-12'))).bottom, lessThan(buttons.top));
        await tap(tester, 'backup-option-${words[n - 1]}');
      }
      await backupThoughts();
      // ¿Dónde la guardo? Los objetos no quedan tapados por los botones ni por una mano.
      expect(hand, findsNothing);
      final top = tester.getRect(find.byKey(const ValueKey('backup-store-libro'))).top;
      for (final kit in ['libro', 'funda']) {
        final obj = find.byWidgetPredicate((w) => w is KitObject && w.kit == kit);
        expect(tester.getRect(obj).bottom, lessThan(top), reason: kit);
      }
      // "Copia comprobada" en una línea, sin partir palabras.
      final verified = tester.widget<Text>(find.byKey(const ValueKey('backup-verified')));
      expect(verified.maxLines, 1);
      expect(verified.softWrap, isFalse);
      expect(tester.takeException(), isNull);
      await wait(tester, 4000);
    },
  );
}

// "El poder de las palabras" (capítulo 3) jugado como una persona: instalar Naranjita 1.2 desde la lista de Apklisto,
// crear la wallet (con los pensamientos de Más tarde y de Recuperar sin palabras), la hoja entera
// (captura bloqueada, comprobación con un fallo, dónde guardarla) y, más tarde, borrar la wallet y
// recuperarla escribiendo las 12 palabras con el teclado, mirando "Tu hoja".

import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/secure_screen.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<GameController> boot(WidgetTester tester, String start) async {
    tester.view.physicalSize = const Size(720, 1520);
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
    if (find.byKey(const ValueKey('hint-bubble')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const ValueKey('hint-bubble')));
      await tester.pump();
    }
    final f = find.byKey(ValueKey(key));
    expect(f, findsWidgets, reason: key);
    await tester.ensureVisible(f.first);
    await tester.tap(f.first);
    await wait(tester);
  }

  Future<void> closeThought(WidgetTester tester) async {
    final f = find.byKey(const ValueKey('thought-overlay'));
    expect(f, findsOneWidget);
    await tester.tap(f);
    await wait(tester);
  }

  testWidgets('instalar, crear la wallet y hacer la hoja', (tester) async {
    final c = await boot(tester, '03-twelve-words/s4-naranjita');
    final e = c.engine;
    expect(e.isInstalled('naranjita'), isFalse, reason: 'El teléfono viejo no la tiene');
    await wait(tester);
    while (e.screenApp != 'home') {
      await tap(tester, 'nav-back');
    }
    await tap(tester, 'home-apklisto');
    // Los pensamientos se cierran con un toque (el guion puede poner alguno antes de instalar).
    while (e.thought != null) {
      await closeThought(tester);
    }
    await tap(tester, 'apklisto-row-action-naranjita');
    expect(find.text(UiStrings.downloading), findsOneWidget);
    await wait(tester, 3500);
    while (e.thought != null) {
      await closeThought(tester);
    }
    await tap(tester, 'apklisto-open');
    // La Bienvenida de la 1.2 cumple el await: ahora se espera crear la wallet.
    expect(find.byKey(const ValueKey('nj-welcome12')), findsOneWidget);
    expect(e.awaits(AwaitKind.createWallet), isTrue);
    await tap(tester, 'nj-restore'); // Sin palabras que poner: pensamiento y se queda.
    expect(e.flashThought, isNotNull);
    await closeThought(tester);
    await tap(tester, 'nj-create');
    expect(find.text(UiStrings.njBackupTitle), findsOneWidget);
    await tap(tester, 'nj-later'); // Más tarde: pensamiento y la pantalla vuelve.
    await closeThought(tester);
    expect(find.text(UiStrings.njBackupTitle), findsOneWidget);
    await tap(tester, 'nj-show-words');
    // El minijuego: la hoja, protegida contra capturas.
    expect(e.scene.id, 's4-hoja');
    expect(secureOn, isTrue);
    final words = e.naranjita!.mnemonic!.split(' ');
    Future<void> tapScreen() async {
      await tester.tapAt(const Offset(180, 380));
      await wait(tester);
    }

    await tapScreen(); // Pensamiento de entrada
    await tap(tester, 'backup-show');
    for (var i = 1; i <= 12; i++) {
      expect(find.byKey(ValueKey('backup-word-$i')), findsOneWidget);
      expect(find.text('$i · ${words[i - 1]}'), findsOneWidget);
      await tap(tester, 'backup-write');
      expect(find.byKey(ValueKey('sheet-word-$i')), findsOneWidget);
      while (find.byKey(const ValueKey('backup-thought')).evaluate().isNotEmpty) {
        await tapScreen();
      }
      if (find.byKey(const ValueKey('backup-screenshot-0')).evaluate().isNotEmpty) {
        while (find.byKey(const ValueKey('backup-thought')).evaluate().isNotEmpty) {
          await tapScreen();
        }
        await tap(tester, 'backup-screenshot-0'); // Hacer una captura: bloqueada
        expect(find.byKey(const ValueKey('backup-blocked')), findsOneWidget);
        while (find.byKey(const ValueKey('backup-thought')).evaluate().isNotEmpty) {
          await tapScreen();
        }
      }
    }
    await tap(tester, 'backup-done');
    // Comprobar: primero una palabra equivocada, después las buenas mirando la hoja.
    var failed = false;
    for (var k = 0; k < 3; k++) {
      final ask = find.byWidgetPredicate(
        (w) => w.key is ValueKey && '${(w.key as ValueKey).value}'.startsWith('backup-ask-'),
      );
      final n = int.parse('${(tester.widget(ask).key as ValueKey).value}'.split('-').last);
      final good = words[n - 1];
      if (!failed) {
        final bad = find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey &&
              '${(w.key as ValueKey).value}'.startsWith('backup-option-') &&
              (w.key as ValueKey).value != 'backup-option-$good',
        );
        await tester.tap(bad.first);
        await wait(tester);
        expect(find.byKey(const ValueKey('backup-wrong')), findsOneWidget);
        failed = true;
      }
      await tap(tester, 'backup-option-$good');
    }
    // Dónde se guarda: la funda no; el libro sí.
    while (find.byKey(const ValueKey('backup-thought')).evaluate().isNotEmpty) {
      await tapScreen();
    }
    await tap(tester, 'backup-store-funda');
    await tapScreen();
    await tap(tester, 'backup-store-libro');
    await tapScreen();
    expect(e.scene.id, 's4-contar');
    expect(e.naranjita!.verified, isTrue);
    expect(e.naranjita!.sheet, words);
    expect(secureOn, isFalse);
    expect(tester.takeException(), isNull);
    await wait(tester, 4000);
  });

  testWidgets('borrar la wallet y recuperarla con las 12 palabras, mirando "Tu hoja"', (tester) async {
    final c = await boot(tester, '03-twelve-words/s6-recibir');
    final e = c.engine;
    final w = e.naranjita!;
    final words = w.sheet!;
    // Hasta que se pide borrar: los envíos de la dirección con la mano del motor (ya probados).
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
    expect(w.balance, 1000);
    // Como una persona: Naranjita › Ajustes › Borrar, con las dos confirmaciones.
    while (e.screenApp != 'home') {
      await tap(tester, 'nav-back');
    }
    await tap(tester, 'home-naranjita');
    await tap(tester, 'naranjita-settings');
    await tap(tester, 'nj-wipe');
    await tap(tester, 'nj-wipe-yes');
    await tap(tester, 'nj-wipe-do');
    expect(w.hasWallet, isFalse);
    expect(find.byKey(const ValueKey('nj-welcome12')), findsOneWidget);
    // Crear mientras se espera recuperar: no crea nada.
    await tap(tester, 'nj-create');
    expect(e.flashThought, isNotNull);
    expect(w.hasWallet, isFalse);
    await closeThought(tester);
    await tap(tester, 'nj-restore');
    expect(tester.takeException(), isNull, reason: 'Recuperar cabe con la hoja a la vista');
    // "Tu hoja", fuera del teléfono y visible mientras se escribe.
    expect(find.byKey(const ValueKey('your-sheet')), findsOneWidget);
    expect(secureOn, isTrue);
    Future<void> type(int slot, String word) async {
      await tap(tester, 'nj-slot-$slot');
      for (final ch in word.substring(0, word.length < 4 ? word.length : 4).split('')) {
        if (find.byKey(const ValueKey('hint-bubble')).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(const ValueKey('hint-bubble')));
          await tester.pump();
        }
        await tester.tap(find.byKey(ValueKey('nj-key-$ch')));
        await tester.pump();
      }
      await tap(tester, 'nj-suggest-$word');
    }

    // Primero, con las dos primeras palabras cambiadas de sitio: no se recupera.
    final swapped = [words[1], words[0], ...words.skip(2)];
    for (var i = 0; i < 12; i++) {
      await type(i + 1, swapped[i]);
    }
    await tap(tester, 'nj-restore-do');
    expect(find.byKey(const ValueKey('nj-restore-error')), findsOneWidget);
    expect(w.hasWallet, isFalse);
    // Se corrigen solo esas dos casillas.
    await type(1, words[0]);
    await type(2, words[1]);
    await tap(tester, 'nj-restore-do');
    expect(find.text(UiStrings.njRestoreSearching), findsOneWidget);
    await wait(tester, 2500);
    expect(w.hasWallet, isTrue);
    expect(w.balance, 1000);
    expect(e.awaits(AwaitKind.restoreWallet), isFalse);
    expect(
      find.byKey(const ValueKey('your-sheet')),
      findsNothing,
      reason: 'La hoja solo sale en Recuperar y Comprobar',
    );
    expect(tester.takeException(), isNull);
    await wait(tester, 4000);
  });
}

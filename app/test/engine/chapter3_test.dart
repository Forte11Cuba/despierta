// Capítulo 3 en el motor ("El poder de las palabras"): la caída, el teléfono viejo, Naranjita 1.2 (crear,
// la hoja, borrar, recuperar solo con la semilla del juego), la palabra 3 y los 9 000 sats a la
// segunda dirección.

import 'dart:io';

import 'package:despierta/bitcoin_apps/naranjita/naranjita_state.dart';
import 'package:despierta/bitcoin_apps/naranjita/wallet/bip39.dart';
import 'package:despierta/bitcoin_apps/naranjita/wallet/naranjita_wallet.dart';
import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/minigames/backup/backup_game.dart';
import 'package:flutter_test/flutter_test.dart';

import 'chapter1_test.dart' show Ch1Driver, chapter1Engine, loadChapter1;
import 'chapter2_test.dart' show loadChapter2, playChapter2;
import '../fixtures/sites.dart';

Chapter loadChapter3() {
  final characters = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
  return parseChapter(
    File('assets/content/chapters/03-twelve-words/script.yaml').readAsStringSync(),
    speakers: characters.keys.toSet(),
    folder: '03-twelve-words',
    sites: contentSites,
  );
}

/// Juega el capítulo 3 por el motor. [soporte]: la opción ante "Soporte Naranjita" (0 = darle la
/// palabra 3; 1 = no; 2 = preguntar a Faro). Devuelve las escenas por las que pasó.
/// Un paso del capítulo 3, como un toque. [soporte]: la opción ante "Soporte Naranjita" (0 = darle
/// la palabra 3; 1 = no; 2 = preguntar a Faro).
void chapter3Step(StoryEngine e, {int soporte = 1, void Function(StoryEngine)? onBackup}) {
  if (e.flashThought != null) {
    e.advance();
    return;
  }
  if (e.crackPending) {
    e.crackDone();
    return;
  }
  if (e.installing != null) {
    e.installDone();
    return;
  }
  final mg = e.minigame;
  if (mg is BackupSpec) {
    onBackup?.call(e);
    e.completeBackup();
    return;
  }
  if (mg != null) {
    e.completeMinigame();
    return;
  }
  if (e.banner?.opensApp == true && e.awaits(AwaitKind.notification)) {
    e.tapBanner();
    return;
  }
  final c = e.choices;
  if (c != null) {
    e.choose(e.scene.id == 's5-soporte' ? soporte : 0);
    return;
  }
  final a = e.pendingAwait;
  void openApp(String app) {
    for (var k = 0; k < 4 && e.screenApp != 'home' && e.screenApp != app; k++) {
      e.goBack();
    }
    if (e.screenApp != app) e.openApp(app);
  }

  switch (a?.kind) {
    case AwaitKind.app:
      openApp(a!.value!);
    case AwaitKind.install:
      openApp('apklisto');
      expect(e.install(a!.value!), isTrue, reason: 'instalar ${a.value}');
      e.installDone();
    case AwaitKind.alias:
      openApp('susurro');
      expect(e.confirmAlias(a!.value!), isTrue);
    case AwaitKind.createWallet:
      openApp('naranjita');
      expect(e.naranjitaCreate(), isTrue);
    case AwaitKind.wipeWallet:
      openApp('naranjita');
      e.naranjitaWipe();
    case AwaitKind.restoreWallet:
      openApp('naranjita');
      expect(e.naranjitaRestore(e.naranjita!.sheet!), RestoreResult.ok);
    case AwaitKind.copyAddress:
      openApp('naranjita');
      expect(e.naranjita!.address, isNotNull);
      e.copyAddress();
    case AwaitKind.paste:
      openApp('susurro');
      if (e.openChatKey != e.pasteChat) e.openChat(e.pasteChat!);
      e.paste();
    case AwaitKind.send:
      e.send();
    case AwaitKind.browser:
      // s5-faro (primer uso guiado de Balsa): la web de Naranjita por su camino, la ficha de Apklisto
      // y su Sitio web; después, el enlace Ayuda de esa página.
      if (e.screenApp == 'browser' && e.browserPage?.blocks.any((b) => b.to == a!.value) == true) {
        expect(e.openUrl(a!.value!), isTrue);
      } else {
        openApp('apklisto');
        final item = e.shelfItems.firstWhere((i) => e.websiteOf(i.app) == a!.value);
        expect(e.openWebsite(item), isTrue, reason: 'Sitio web de ${item.app}');
      }
    default:
      expect(e.waitsForTap, isTrue, reason: 'Atasco en ${e.scene.id}/${e.currentLine?.id} (${a?.kind})');
      e.advance();
  }
}

/// Juega el capítulo 3 por el motor. Devuelve las escenas por las que pasó.
List<String> playChapter3(
  StoryEngine e, {
  int soporte = 1,
  void Function(StoryEngine)? onBackup,
  bool Function(StoryEngine)? until,
}) {
  final scenes = <String>[];
  for (var i = 0; i < 4000 && e.phase != Phase.ended; i++) {
    if (scenes.isEmpty || scenes.last != e.scene.id) scenes.add(e.scene.id);
    if (until != null && until(e)) break;
    chapter3Step(e, soporte: soporte, onBackup: onBackup);
  }
  return scenes;
}

/// Estado al terminar el capítulo 2, para empezar el 3 a continuación.
GameState chapter2End() {
  final e1 = chapter1Engine();
  Ch1Driver(e1).run();
  final ch2 = loadChapter2();
  final e2 = StoryEngine(chapter: ch2, state: GameState.continueFrom(e1.state, loadChapter1(), ch2))..start();
  playChapter2(e2);
  expect(e2.phase, Phase.ended);
  return e2.state;
}

void main() {
  late final ch3 = loadChapter3();

  test('del capítulo 2 al 3: la caída, el teléfono viejo y la copia; 10 000 sats con copia', () {
    final prev = chapter2End();
    final oldSeed = prev.naranjita!.mnemonic!;
    final e = StoryEngine(chapter: ch3, state: GameState.continueFrom(prev, loadChapter2(), ch3))..start();
    String? seenSheet;
    final scenes = playChapter3(e, onBackup: (e) => seenSheet = e.naranjita!.mnemonic);
    expect(e.phase, Phase.ended);
    expect(scenes, containsAllInOrder(['s1-caida', 's3-telefono', 's4-hoja', 's6-recibir']));
    expect(scenes, isNot(contains('s5-rehacer')));
    final w = e.naranjita!;
    // La semilla vieja se borró de verdad: ni ella ni su huella.
    expect(w.mnemonic, isNot(oldSeed));
    expect(w.prints, isNot(contains(seedPrint(oldSeed))));
    expect(w.version, '1.2');
    expect(w.balance, 10000);
    expect(w.verified, isTrue);
    expect(w.sheet!.join(' '), w.mnemonic);
    expect(w.mnemonic, seenSheet);
    // Cada pago, a una dirección distinta: los 9 000 llegaron a m/84'/1'/0'/0/1.
    expect(w.movements.map((m) => m.addressIndex), [0, 1]);
    expect(w.address, deriveRegtestAddress(w.mnemonic!, path: "m/84'/1'/0'/0/2"));
    expect(e.state.phoneLook, 'old');
    expect(e.isInstalled('susurro'), isTrue);
  });

  test('dar la palabra 3 lleva a rehacer la copia con otra semilla', () {
    final e = StoryEngine(chapter: ch3, state: GameState.start(ch3))..start();
    final firsts = <String>[];
    final scenes = playChapter3(e, soporte: 0, onBackup: (e) => firsts.add(e.naranjita!.mnemonic!));
    expect(e.phase, Phase.ended);
    expect(scenes, containsAllInOrder(['s5-soporte', 's5-rehacer', 's5-hoja-nueva', 's6-recibir']));
    expect(firsts, hasLength(2));
    expect(firsts.first, isNot(firsts.last));
    final w = e.naranjita!;
    expect(w.mnemonic, firsts.last);
    expect(w.oldSheet!.join(' '), firsts.first, reason: 'La hoja vieja, rota');
    expect(w.backupPrint, seedPrint(firsts.last));
    expect(e.state.vars['palabra3'], 1);
    // El globo mostró la palabra 3 de la primera semilla.
    final soporte = e.conversations('teveotodus').firstWhere((c) => c.name == 'Soporte Naranjita');
    expect(
      soporte.messages.where((m) => m.speaker == 'player').map((m) => m.text),
      contains(firsts.first.split(' ')[2]),
    );
  });

  test('recuperar solo acepta la semilla del juego; borrar no deja la semilla, solo la huella', () {
    final w = NaranjitaState(version: '1.2');
    final seed = newGameMnemonic();
    w.create(seed);
    w.receive(1000);
    w.confirmLast();
    w.backedUp(seed.split(' '));
    w.wipe();
    expect(w.mnemonic, isNull);
    expect(w.toJson().toString(), isNot(contains(seed)), reason: 'Solo la hoja la guarda');
    // Una semilla válida que no generó el juego.
    final other = newGameMnemonic();
    expect(w.restore(other.split(' '), validateMnemonic), RestoreResult.notThisWallet);
    expect(w.hasWallet, isFalse);
    // La suma de control mal.
    final bad = [...seed.split(' ')]..[11] = seed.split(' ')[0] == 'zoo' ? 'abandon' : 'zoo';
    expect(w.restore(bad, validateMnemonic), isNot(RestoreResult.ok));
    expect(w.restore(seed.split(' '), validateMnemonic), RestoreResult.ok);
    expect(w.balance, 1000);
    expect(w.addressIndex, 1);
    expect(w.verified, isTrue);
  });

  test('mientras se espera restore_wallet, Crear no crea nada', () {
    final e = StoryEngine(chapter: ch3, state: GameState.start(ch3))..start();
    playChapter3(e, until: (e) => e.awaits(AwaitKind.restoreWallet));
    expect(e.awaits(AwaitKind.restoreWallet), isTrue);
    expect(e.naranjitaCreate(), isFalse);
    expect(e.naranjita!.hasWallet, isFalse);
    expect(e.flashThought, isNotNull, reason: 'Pensamiento de create_while_restoring');
  });

  test('las pantallas que muestran palabras: el minijuego no recibe palabras del guion', () {
    final spec = ch3.minigames['hoja']! as BackupSpec;
    final words = newGameMnemonic().split(' ');
    final g = BackupGame(spec, words, verifyWords: 3);
    expect(g.questions, hasLength(3));
    for (final q in g.questions) {
      expect(q.options, contains(words[q.position - 1]));
      expect(q.options.toSet(), hasLength(4));
      expect(q.options.where(words.contains), hasLength(1));
    }
  });
}

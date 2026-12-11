// Capítulo 2 en el motor, a continuación del capítulo 1 (registrado para probarlo seguido; el
// guion aún no está aprobado): herencia de la wallet, la cadena de Naranjita 1.1, la actualización
// y el recorrido completo hasta el final.

import 'dart:io';

import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'chapter1_test.dart' show Ch1Driver, chapter1Engine, loadChapter1;
import '../fixtures/sites.dart';

Chapter loadChapter2() {
  final characters = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
  return parseChapter(
    File('assets/content/chapters/02-everyones-ledger/script.yaml').readAsStringSync(),
    speakers: characters.keys.toSet(),
    folder: '02-everyones-ledger',
    sites: contentSites,
  );
}

/// Juega el capítulo 2 entero por el motor.
void playChapter2(StoryEngine e) {
  for (var i = 0; i < 3000 && e.phase != Phase.ended; i++) {
    if (e.installing != null) {
      e.installDone();
      continue;
    }
    if (e.minigame != null) {
      e.completeMinigame();
      continue;
    }
    if (e.banner?.opensApp == true && e.awaits(AwaitKind.notification)) {
      e.tapBanner();
      continue;
    }
    final c = e.choices;
    if (c != null) {
      e.choose(0);
      continue;
    }
    final a = e.pendingAwait;
    switch (a?.kind) {
      case AwaitKind.app:
        if (e.screenApp != 'home' && e.screenApp != a!.value) {
          e.goBack();
          if (e.screenApp != 'home') e.goBack();
        }
        e.openApp(a!.value!);
        if (a.value == 'naranjita' && e.naranjita!.whatsNewPending) e.naranjitaContinue();
      case AwaitKind.update:
        expect(e.update(a!.value!), isTrue);
        e.installDone();
      case AwaitKind.txDetails:
        e.naranjitaTxDetails();
      case AwaitKind.viewBlock:
        e.naranjitaViewBlock();
      case AwaitKind.findTx:
        e.naranjitaFindTx();
      default:
        expect(e.waitsForTap, isTrue, reason: 'Atasco en ${e.scene.id}/${e.currentLine?.id} (${a?.kind})');
        e.advance();
    }
  }
}

void main() {
  test('el capítulo 2 está registrado detrás del capítulo 1', () {
    expect(knownChapterFolders, containsAllInOrder(['01-melting-money', '02-everyones-ledger']));
    expect(File('pubspec.yaml').readAsStringSync(), contains('assets/content/chapters/02-everyones-ledger/'));
  });

  test('del capítulo 1 al 2: hereda la wallet, la actualiza y la cadena sube con el bloque nuevo', () {
    final e1 = chapter1Engine();
    Ch1Driver(e1).run();
    expect(e1.phase, Phase.ended);
    final ch2 = loadChapter2();
    final e = StoryEngine(chapter: ch2, state: GameState.continueFrom(e1.state, loadChapter1(), ch2))..start();
    final w = e.naranjita!;
    expect(w.mnemonic, e1.naranjita!.mnemonic);
    expect(w.version, '1.0');
    expect(w.confirmations(w.lastConfirmed!), ch2.naranjita!.confirmations);
    playChapter2(e);
    expect(e.phase, Phase.ended);
    expect(w.version, '1.1');
    expect(w.balance, 21000);
    expect(w.confirmations(w.lastConfirmed!), ch2.naranjita!.confirmations! + 1);
  });

  test('el capítulo 2 suelto se juega entero con la wallet de fallback', () {
    final ch2 = loadChapter2();
    final e = StoryEngine(chapter: ch2, state: GameState.start(ch2))..start();
    playChapter2(e);
    expect(e.phase, Phase.ended);
    expect(e.naranjita!.version, '1.1');
  });
}

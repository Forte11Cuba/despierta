// Un `notify` de mensajería cuyo chat está abierto se lee como un mensaje del chat: llega sin
// banner y pasa solo tras la pausa de lectura. La historia no se mueve de su app, y las líneas
// que esperan una acción siguen esperándola.

import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Juega con la mano del motor hasta que [done] se cumple.
  Future<void> playUntil(StoryEngine e, bool Function() done) async {
    for (var i = 0; i < 200 && !done(); i++) {
      final a = e.pendingAwait;
      if (a?.kind == AwaitKind.install) {
        while (e.screenApp != 'home') {
          e.goBack();
        }
        e.openApp('apklisto');
        e.install(a!.value!);
        e.installDone();
      } else if (a?.kind == AwaitKind.notification) {
        e.tapBanner();
      } else if (a?.kind == AwaitKind.copyAddress) {
        while (e.naranjita!.address == null) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
        e.copyAddress();
      } else if (a?.kind == AwaitKind.paste) {
        if (e.openChatKey != e.pasteChat) e.openChat(e.pasteChat!);
        e.paste();
      } else if (a?.kind == AwaitKind.send) {
        e.send();
      } else if (e.awaitedApp == 'naranjita' && e.screenApp == 'naranjita') {
        e.naranjitaStart();
      } else if (e.awaitedApp != null) {
        while (e.screenApp != 'home') {
          e.goBack();
        }
        e.openApp(e.awaitedApp!);
      } else {
        e.advance();
      }
    }
    expect(done(), isTrue);
  }

  /// La línea en curso pasa sola (como el temporizador de la pantalla) y no deja banner.
  void passesAlone(StoryEngine e, String id, String chat) {
    expect(e.currentLine?.id, id);
    expect(e.banner, isNull, reason: '$id: sin banner encima del chat abierto');
    expect(e.openChatKey, chat);
    expect(e.conversation(chat)!.messages.last.text, isNotEmpty);
    expect(e.autoAdvanceIn, isNotNull, reason: '$id: el chat está a la vista');
    e.advance();
  }

  test('cap. 1 s6-naranjita: tocar el banner de l10 abre el chat y l10–l12 pasan solas', () async {
    final c = await GameController.load(store: MemorySaveStore(), start: '01-melting-money/s6-naranjita');
    final e = c.engine;
    await playUntil(e, () => e.currentLine?.id == 'l10');

    final b = e.banner;
    expect(b, isNotNull);
    expect(b!.opensApp, isFalse);
    expect(e.screenApp, 'naranjita');
    expect(e.autoAdvanceIn, isNull, reason: 'Un banner sin abrir pide un toque');

    e.tapBanner();
    expect(e.screenApp, 'susurro');
    final chat = b.chatKey!;
    expect(e.openChatKey, chat);
    expect(e.storyApp, 'naranjita', reason: 'La historia sigue en Naranjita');

    passesAlone(e, 'l10', chat);
    passesAlone(e, 'l11', chat);
    passesAlone(e, 'l12', chat);

    expect(e.currentLine?.id, 'l13');
    expect(e.awaits(AwaitKind.copyAddress), isTrue);
    expect(e.autoAdvanceIn, isNull, reason: 'copy_address sigue esperando');
    expect(e.storyApp, 'naranjita');
    expect(e.banner, isNull);
  });

  test(
    'cap. 3 s6-recibir: tocar el banner de r2 abre el chat; t1–t3 pasan solas y el pensamiento pide toque',
    () async {
      final c = await GameController.load(store: MemorySaveStore(), start: '03-twelve-words/s6-recibir');
      final e = c.engine;
      await playUntil(e, () => e.currentLine?.id == 'r2' && e.banner != null);

      final b = e.banner!;
      expect(b.app, 'susurro');
      expect(e.autoAdvanceIn, isNull, reason: 'Un banner sin abrir pide un toque');
      e.tapBanner();
      final chat = b.chatKey!;
      expect(e.screenApp, 'susurro');
      expect(e.storyApp, 'naranjita');

      for (final id in ['r2', 't1', 't1b', 't2', 't3']) {
        passesAlone(e, id, chat);
      }
      expect(e.currentLine?.id, 't4');
      expect(e.currentLine?.thought, isTrue);
      expect(e.autoAdvanceIn, isNull, reason: 'Un pensamiento pide un toque');
      e.advance();
      expect(e.awaits(AwaitKind.wipeWallet), isTrue);
      expect(e.autoAdvanceIn, isNull);
    },
  );

  test('un notify con el chat cerrado sigue llegando como banner', () async {
    final c = await GameController.load(store: MemorySaveStore(), start: '03-twelve-words/s6-recibir');
    final e = c.engine;
    await playUntil(e, () => e.currentLine?.id == 'r2' && e.banner != null);
    // Sin tocarlo, el toque genérico lo pasa; el siguiente vuelve a ser banner.
    e.advance();
    expect(e.currentLine?.id, 't1');
    expect(e.banner, isNotNull);
    expect(e.autoAdvanceIn, isNull);
  });
}

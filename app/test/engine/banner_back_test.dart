// Prueba de la persona en Linux (10 dic 2026): en la bienvenida de Naranjita, Atrás no se resalta;
// y tocar un banner abre su app (y su chat) aunque el guion no lo espere.

import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bienvenida de Naranjita: Atrás no se resalta; el banner de Faro abre su chat', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final c = await GameController.load(store: MemorySaveStore(), start: '01-melting-money/s6-naranjita');
    final e = c.engine;
    for (var i = 0; i < 60 && !(e.awaits(AwaitKind.app) && e.awaitedApp == 'naranjita'); i++) {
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
      } else if (e.awaitedApp != null) {
        if (e.screenApp != 'home') e.goBack();
        e.openApp(e.awaitedApp!);
      } else {
        e.advance();
      }
    }
    expect(e.awaitedApp, 'naranjita');
    while (e.screenApp != 'home') {
      e.goBack();
    }
    e.openApp('naranjita');
    expect(e.screenApp, 'naranjita');
    expect(e.suggestsBack, isFalse, reason: 'Ya está en Naranjita: lo que se toca es Empezar');

    // Más adelante, Faro escribe por Susurro con un banner sin `await`: tocarlo abre su chat.
    for (var i = 0; i < 60 && e.banner == null; i++) {
      if (e.awaitedApp == 'naranjita') {
        e.naranjitaStart();
      } else {
        e.advance();
      }
    }
    final b = e.banner;
    expect(b, isNotNull);
    expect(b!.opensApp, isFalse);
    expect(e.screenApp, isNot(b.app));
    e.tapBanner();
    expect(e.banner, isNull);
    expect(e.screenApp, b.app);
    if (b.chatKey != null) expect(e.openChatKey, b.chatKey);
  });
}

// La pista "?" que dice dónde sigue la historia (revisión del guion del cap. 4, punto 19): nunca un
// id crudo ("home"), "Vuelve al chat X" si estás en otra conversación de la misma app, y "Abre X"
// si aún no has entrado en esa app.

import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'chapter1_test.dart' show Ch1Driver, chapter1Engine;

/// Juega el capítulo 1 hasta que la historia está en una conversación de una mensajería y el
/// jugador la tiene abierta.
StoryEngine _inStoryChat() {
  final e = chapter1Engine();
  final d = Ch1Driver(e);
  for (var i = 0; i < 3000; i++) {
    if (e.phase == Phase.story &&
        e.scene.kind == 'phone' &&
        chatApps.contains(e.storyApp) &&
        e.storyChat != null &&
        e.atStory &&
        e.hint == null &&
        e.currentLine?.thought != true &&
        e.conversationTitle(e.conversation(e.storyChat)!).isNotEmpty) {
      return e;
    }
    d.step();
  }
  fail('No se llegó a una conversación de la historia');
}

void main() {
  test('en otra conversación de la misma app: "Vuelve al chat de X"', () {
    final e = _inStoryChat();
    expect(e.fallbackHint, isNot(startsWith('Vuelve a ')));
    final name = e.conversationTitle(e.conversation(e.storyChat)!);
    e.goBack(); // a la lista de chats de la misma app
    expect(e.screenApp, e.storyApp);
    expect(e.fallbackHint, 'Vuelve al chat de $name para seguir.');
    expect(e.fallbackHint, UiStrings.hintGoToChat(name));
  });

  test('fuera de la app: "Vuelve a X" con su nombre, nunca el id', () {
    final e = _inStoryChat();
    final app = e.storyApp!;
    e
      ..goBack()
      ..goBack();
    expect(e.screenApp, 'home');
    expect(e.fallbackHint, UiStrings.hintGoTo(UiStrings.appNames[app]!));
    expect(e.fallbackHint, isNot(contains(app)));
  });

  test('si la historia sigue en el inicio: "Vuelve al inicio", no "home"', () {
    final e = _inStoryChat();
    e.storyApp = 'home';
    expect(e.fallbackHint, 'Vuelve al inicio para seguir.');
  });

  test('una app en la que aún no ha entrado: "Abre X"; después, "Vuelve a X"', () {
    final e = _inStoryChat();
    // La historia pasa a Mis notas (siempre instalada), donde el jugador no ha entrado.
    e.storyApp = 'notes';
    e.storyChat = null;
    expect(e.fallbackHint, 'Abre Mis notas para seguir.');
    e.openApp('notes');
    expect(e.screenApp, 'notes');
    e.goBack();
    expect(e.fallbackHint, 'Vuelve a Mis notas para seguir.');
  });
}

// Menú de inicio (specs/menu.md §8) y fase 0 de la librería (ficha, guardado por historia).

import 'dart:convert';
import 'dart:io';

import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/storage/save_store_io.dart';
import 'package:despierta/engine/story_manifest.dart';
import 'package:despierta/main.dart';
import 'package:despierta/menu/link_opener.dart';
import 'package:despierta/menu/menu_screen.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Una partida de antes del menú (sin `story`) en [start].
Future<Map<String, Object?>> _oldSave(WidgetTester tester, String start) async {
  final c = (await tester.runAsync(() => GameController.load(store: MemorySaveStore(), start: start)))!;
  final j = jsonDecode(jsonEncode(c.engine.state.toJson())) as Map<String, Object?>;
  c.dispose();
  expect(j.containsKey('story'), isFalse);
  return j;
}

Future<GameController> _open(WidgetTester tester, MemorySaveStore store, {Size size = const Size(720, 1280)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final c = (await tester.runAsync(() => GameController.open(store: store)))!;
  await tester.pumpWidget(DespiertaApp(controller: c));
  await tester.pump();
  return c;
}

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  testWidgets('sin partida: sin Continuar, Nueva partida naranja, y cerrar en "Configura" no crea partida', (
    tester,
  ) async {
    final store = MemorySaveStore();
    final c = await _open(tester, store);
    expect(_key('menu-screen'), findsOneWidget);
    expect(_key('menu-continue'), findsNothing);
    expect(find.ancestor(of: find.text(UiStrings.menuNewGame), matching: find.byType(FilledButton)), findsOneWidget);
    expect(c.started, isFalse);
    expect(store.files.containsKey('save'), isFalse, reason: 'el menú no escribe la partida');
    // La portada sin partida: la del Prólogo.
    expect(_key('cover-00-prologue/IMG-008'), findsOneWidget);

    await tester.tap(_key('menu-new-game'));
    await tester.pump();
    expect(c.inPhone, isTrue);
    expect(c.engine.scene.id, 's0-configura');
    expect(find.byType(AlertDialog), findsNothing, reason: 'sin partida no pide confirmar');
    // Se cierra la app en "Configura tu teléfono": la próxima vez no sale Continuar.
    final again = await _open(tester, store);
    expect(again.hasGame, isFalse);
    expect(_key('menu-continue'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('una partida de antes del menú sale como Continuar y retoma en la misma escena', (tester) async {
    final old = await _oldSave(tester, '01-melting-money/s4-imprenta');
    final store = MemorySaveStore();
    await store.write('save', old);
    await store.write('answers', {'sets': {}});
    final c = await _open(tester, store);
    expect(_key('menu-continue'), findsOneWidget);
    expect(find.text(UiStrings.chapterTitle(1, c.chapters[1].title)), findsOneWidget);
    // Portada del capítulo 1: la viñeta que lo anuncia al final del Prólogo.
    expect(_key('cover-00-prologue/IMG-010'), findsOneWidget);
    expect(c.started, isFalse);
    await tester.tap(_key('menu-continue'));
    await tester.pump();
    expect(c.engine.chapter.folder, '01-melting-money');
    expect(c.engine.scene.id, 's4-imprenta');
    // Al guardar, la partida lleva su historia.
    c.engine.advance();
    await tester.pump();
    expect(jsonDecode(store.files['save']!)['story'], 'despierta');

    // Tres rayas → menú; Continuar sigue donde estaba, sin reiniciar el motor.
    final engine = c.engine;
    final scene = engine.state.sceneId;
    await tester.tap(_key('menu-button'));
    await tester.pump();
    expect(_key('menu-screen'), findsOneWidget);
    await tester.tap(_key('menu-continue'));
    await tester.pump();
    expect(identical(c.engine, engine), isTrue);
    expect(c.engine.state.sceneId, scene);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Nueva partida con partida pide confirmar; Cancelar no borra; confirmar borra save y answers', (
    tester,
  ) async {
    final store = MemorySaveStore();
    await store.write('save', await _oldSave(tester, '01-melting-money/s4-imprenta'));
    await store.write('answers', {'sets': {}});
    await store.write('notice', {'seen': true});
    final c = await _open(tester, store);
    await tester.tap(_key('menu-new-game'));
    await tester.pumpAndSettle();
    expect(find.text(UiStrings.newGameTitle), findsOneWidget);
    expect(find.text(UiStrings.newGameBody), findsOneWidget);
    await tester.tap(_key('erase-cancel'));
    await tester.pumpAndSettle();
    expect(store.files.containsKey('save'), isTrue);
    expect(c.started, isFalse);

    await tester.tap(_key('menu-new-game'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(UiStrings.newGameYes));
    await tester.pump();
    expect(store.files.containsKey('answers'), isFalse);
    expect(store.files.containsKey('notice'), isTrue);
    expect(c.engine.scene.id, 's0-configura');
    expect(c.engine.chapter.number, 0);
    // Lo que el motor haya guardado ya es la partida nueva.
    final s = store.files['save'];
    if (s != null) expect(jsonDecode(s)['chapter'], c.chapters.first.id);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Ajustes: género sin arrancar el motor, el aviso, y Borrar la partida solo con partida', (
    tester,
  ) async {
    final store = MemorySaveStore();
    await store.write('save', await _oldSave(tester, '01-melting-money/s4-imprenta'));
    final c = await _open(tester, store);
    await tester.tap(_key('menu-settings'));
    await tester.pumpAndSettle();
    await tester.tap(_key('menu-gender-m'));
    await tester.pump();
    expect(jsonDecode(store.files['save']!)['gender'], 'm');
    expect(c.started, isFalse);
    await tester.tap(_key('menu-see-notice'));
    await tester.pumpAndSettle();
    expect(_key('notice-again'), findsOneWidget);
    expect(find.text('Despierta, Prueba.'), findsOneWidget, reason: 'El aviso, con el nombre de la partida');
    await tester.tap(find.text(UiStrings.close));
    await tester.pumpAndSettle();
    // Los botones de depuración no salen sin DEBUG_TOOLS (y ya no están en el teléfono).
    expect(_key('debug-goto'), findsNothing);
    await tester.tap(_key('menu-delete-game'));
    await tester.pumpAndSettle();
    expect(find.text(UiStrings.deleteGameTitle), findsOneWidget);
    await tester.tap(find.text(UiStrings.deleteGameYes));
    await tester.pumpAndSettle();
    expect(store.files.containsKey('save'), isFalse);
    expect(_key('menu-screen'), findsOneWidget);
    expect(_key('menu-continue'), findsNothing);
    await tester.tap(_key('menu-settings'));
    await tester.pumpAndSettle();
    expect(_key('menu-delete-game'), findsNothing);
    expect(_key('menu-gender-m'), findsNothing);
    // Atrás vuelve al menú.
    await tester.tap(_key('menu-back'));
    await tester.pumpAndSettle();
    expect(_key('menu-screen'), findsOneWidget);
  });

  testWidgets('Palabras: sin partida, el texto de lista vacía; con partida, lo mismo que Mis notas', (tester) async {
    final store = MemorySaveStore();
    await _open(tester, store);
    await tester.tap(_key('menu-words'));
    await tester.pumpAndSettle();
    expect(find.text(UiStrings.wordsEmpty), findsOneWidget);
    await tester.tap(_key('words-back'));
    await tester.pumpAndSettle();

    final store2 = MemorySaveStore();
    await store2.write('save', await _oldSave(tester, '02-everyones-ledger/s6-naranjita'));
    final c = await _open(tester, store2);
    final outside = c.menuWords.map((w) => w.term).toList();
    c.resume();
    expect(c.learnedWords.map((w) => w.term).toList(), outside);
    expect(outside, isNotEmpty);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Apps de verdad: índice en bloques, fichas de detalle y enlaces enteros', (tester) async {
    final store = MemorySaveStore();
    final c = await _open(tester, store);
    expect(c.realApps, isNotNull);
    expect(c.menuRealApps.every((a) => a.chapter == 0), isTrue);
    expect(c.menuRealApps.any((a) => a.id == 'naranjita'), isFalse);
    final links = FakeLinkOpener();
    c.links = links;
    await tester.tap(_key('menu-real-apps'));
    await tester.pumpAndSettle();

    // Índice del Prólogo: aviso, fila de consejos y un solo bloque sin cabeceras de grupo.
    expect(find.text(UiStrings.realAppsDisclaimer), findsOneWidget);
    expect(_key('real-apps-tips-row'), findsOneWidget);
    expect(find.text(UiStrings.realAppsGroupBitcoin), findsNothing);
    expect(find.text(UiStrings.realAppsGroupOther), findsNothing);

    // Ficha de consejos: abrir y volver con la flecha.
    await tester.tap(_key('real-apps-tips-row'));
    await tester.pump();
    expect(_key('real-apps-tips-detail'), findsOneWidget);
    expect(find.text(c.realApps!.intro), findsOneWidget);
    await tester.tap(_key('real-apps-detail-back'));
    await tester.pump();
    expect(_key('real-apps-tips-detail'), findsNothing);
    expect(_key('real-apps-tips-row'), findsOneWidget);

    // Ficha de una app con enlace: en el índice no salen los nombres reales; en la ficha sí, con el enlace entero.
    final withLink = c.menuRealApps.firstWhere((a) => a.realLife.any((r) => r.links.isNotEmpty));
    final realName = withLink.realLife.first.name;
    expect(find.textContaining(realName), findsNothing);
    final url = withLink.realLife.firstWhere((r) => r.links.isNotEmpty).links.first.url;
    await tester.tap(_key('real-app-${withLink.id}'));
    await tester.pump();
    expect(_key('real-app-detail-${withLink.id}'), findsOneWidget);
    expect(find.text(realName), findsOneWidget);
    await tester.ensureVisible(_key('real-link-$url'));
    await tester.pumpAndSettle();
    expect(find.text(url), findsOneWidget);
    await tester.tap(_key('real-link-$url'));
    await tester.pump();
    expect(links.opened, [url]);
    expect(LinkOpener.allowed('javascript:alert(1)'), isFalse);
    expect(LinkOpener.allowed('http://example.com'), isFalse);

    // Atrás de Android vuelve al índice, y un segundo Atrás vuelve al menú.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(_key('real-app-detail-${withLink.id}'), findsNothing);
    expect(_key('real-apps-tips-row'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_key('menu-screen'), findsOneWidget);

    // En el capítulo 1 ya hay apps de Bitcoin: aparecen las cabeceras Bitcoin y El teléfono.
    final store2 = MemorySaveStore();
    await store2.write('save', await _oldSave(tester, '01-melting-money/s4-imprenta'));
    final c2 = await _open(tester, store2);
    final ids = c2.menuRealApps.map((a) => a.id);
    expect(ids, containsAll(['naranjita', 'teveotodus']));
    expect(ids, isNot(contains('maranon')));
    await tester.tap(_key('menu-real-apps'));
    await tester.pumpAndSettle();
    expect(find.text(UiStrings.realAppsGroupBitcoin), findsOneWidget);
    expect(find.text(UiStrings.realAppsGroupOther), findsOneWidget);
    expect(
      tester.getTopLeft(_key('real-app-naranjita')).dy,
      lessThan(tester.getTopLeft(_key('real-app-teveotodus')).dy),
    );
  });

  testWidgets('el botón de menú se ve en la pantalla de bloqueo, estrecha y ancha', (tester) async {
    for (final size in [const Size(720, 1280), const Size(2400, 1400)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 2;
      final c = (await tester.runAsync(() => GameController.load(store: MemorySaveStore())))!;
      await tester.pumpWidget(DespiertaApp(controller: c));
      await tester.pump();
      final r = tester.getRect(_key('menu-button'));
      expect(r.height, greaterThanOrEqualTo(26));
      expect(tester.hitTestOnBinding(r.center).path.any((e) => e.target is RenderObject), isTrue);
      await tester.tap(_key('menu-button'));
      await tester.pump();
      expect(_key('menu-screen'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
    }
    tester.view.reset();
  });

  testWidgets('Ajustes: los botones de depuración, solo si se piden', (tester) async {
    final c = await _open(tester, MemorySaveStore());
    await tester.pumpWidget(MaterialApp(home: MenuSettingsPage(c: c, showDebug: true)));
    expect(_key('debug-goto'), findsOneWidget);
    expect(_key('debug-new-game'), findsOneWidget);
    expect(debugTools, isFalse, reason: 'Sin --dart-define=DEBUG_TOOLS=true');
  });

  testWidgets('Palabras del menú, con el estilo oscuro del menú', (tester) async {
    await _open(tester, MemorySaveStore());
    await tester.tap(_key('menu-words'));
    await tester.pumpAndSettle();
    final page = tester.widget<Material>(_key('words-page'));
    expect(page.color!.computeLuminance(), lessThan(0.1));
  });

  testWidgets('Historias: la tarjeta de Despierta con su progreso y el hueco gris sin texto', (tester) async {
    final store = MemorySaveStore();
    final c = await _open(tester, store);
    await tester.tap(_key('menu-stories'));
    await tester.pumpAndSettle();
    expect(find.text(c.story.tagline), findsOneWidget);
    expect(find.text(UiStrings.storyNotStarted), findsOneWidget);
    expect(_key('stories-hole'), findsOneWidget);
    expect(find.descendant(of: _key('stories-hole'), matching: find.byType(Text)), findsNothing);
    await tester.tap(_key('story-despierta'));
    await tester.pumpAndSettle();
    expect(_key('menu-screen'), findsOneWidget);
    expect(jsonDecode(store.files['story']!)['id'], 'despierta');
  });

  testWidgets('el menú cabe en 360×640 sin desbordes, con y sin partida', (tester) async {
    final store = MemorySaveStore();
    await _open(tester, store, size: const Size(720, 1280));
    expect(tester.takeException(), isNull);
    await store.write('save', await _oldSave(tester, '01-melting-money/s4-imprenta'));
    await _open(tester, store, size: const Size(720, 1280));
    expect(tester.takeException(), isNull);
    // Pantalla ancha (Linux): la portada centrada con bandas.
    await _open(tester, store, size: const Size(2400, 1400));
    expect(tester.takeException(), isNull);
  });

  testWidgets('la portada de cada capítulo es la viñeta que lo anuncia (menu.md §3.4)', (tester) async {
    final c = (await tester.runAsync(() => GameController.open(store: MemorySaveStore())))!;
    String? cover(int n) => coverFor(c.story, c.chapters, n);
    expect(cover(0), '00-prologue/IMG-008');
    expect(cover(1), '00-prologue/IMG-010');
    expect(cover(2), '01-melting-money/IMG-005');
    expect(cover(3), '02-everyones-ledger/IMG-005');
    expect(cover(4), '03-twelve-words/IMG-006');
    expect(cover(5), '04-the-lightning/IMG-004');
    expect(cover(6), '05-the-blackout/IMG-006');
    expect(cover(7), '06-the-plaza/IMG-003');
  });

  testWidgets('Reiniciar el capítulo: vuelve al principio con lo que había al empezarlo', (tester) async {
    final store = MemorySaveStore();
    final c = (await tester.runAsync(
      () => GameController.load(store: store, start: '01-melting-money/s4-imprenta', gender: 'f'),
    ))!;
    expect(store.files.containsKey('save-start'), isTrue, reason: 'Instantánea al empezar');
    final e0 = c.engine;
    final name = e0.state.name;
    // Algo cambia durante el capítulo.
    for (var i = 0; i < 5; i++) {
      e0.advance();
    }
    e0.state.vars['salto'] = 2;
    // Respuestas de otro capítulo: se quedan.
    store.files['answers'] = '{"v":1,"sets":{"diagnostic":{"taken_in":0,"answers":{}}}}';
    final ok = (await tester.runAsync(c.restartChapter))!;
    expect(ok, isTrue);
    final e = c.engine;
    expect(identical(e, e0), isFalse);
    expect(e.chapter.folder, '01-melting-money');
    expect(e.state.sceneId, e.chapter.scenes.first.id);
    expect((e.state.name, e.state.gender), (name, Gender.f));
    expect(e.state.vars['salto'], isNot(2));
    expect(c.inPhone, isTrue);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Reiniciar el capítulo en una partida sin instantánea (de antes): el principio rehecho', (tester) async {
    final store = MemorySaveStore();
    await store.write('save', await _oldSave(tester, '02-everyones-ledger/s6-naranjita'));
    final c = await _open(tester, store);
    expect(store.files.containsKey('save-start'), isFalse);
    await tester.tap(_key('menu-settings'));
    await tester.pumpAndSettle();
    await tester.tap(_key('menu-restart-chapter'));
    await tester.pumpAndSettle();
    expect(find.text(UiStrings.restartChapterBody), findsOneWidget);
    await tester.tap(find.text(UiStrings.restartChapterYes));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 3));
    expect(c.started, isTrue);
    expect(c.engine.chapter.folder, '02-everyones-ledger');
    expect(c.engine.state.sceneId, c.engine.chapter.scenes.first.id);
    expect(c.engine.state.name, 'Prueba');
    expect(store.files.containsKey('save-start'), isTrue);
    await tester.pump(const Duration(seconds: 2));
  });

  test('la ficha de la historia (story.yaml)', () {
    final s = StoryManifest.parse(File('../content/story.yaml').readAsStringSync());
    expect(s.id, bundledStoryId);
    expect(s.finalChapter, 9);
    expect(s.chapters.first, '00-prologue');
    expect(s.cover, '00-prologue/IMG-008');
    expect(() => StoryManifest.parse('id: x\ntitle: X\nschema_version: 99'), throwsFormatException);
  });

  test('"Terminada" solo tras el capítulo final de la historia, no tras el último del APK', () {
    const story = StoryManifest(id: 'despierta', title: 'Despierta', finalChapter: 9);
    Chapter ch(int n) => Chapter(number: n, id: 'c$n', title: 'C$n', folder: 'f$n', initialState: const {}, scenes: const []);
    SavedProgress p(int n, bool ended) =>
        SavedProgress(chapter: ch(n), sceneId: 'x', gender: Gender.n, seen: const {}, ended: ended);
    expect(p(6, true).finishedIn(story), isFalse);
    expect(p(9, false).finishedIn(story), isFalse);
    expect(p(9, true).finishedIn(story), isTrue);
  });

  test('guardado por historia: nombres y partidas sin `story`', () {
    expect(saveNameFor('despierta'), 'save');
    expect(answersNameFor('despierta'), 'answers');
    expect(saveNameFor('otra'), 'save-otra');
    expect(answersNameFor('otra'), 'answers-otra');
    expect(storyOfSave({'chapter': 'despierta'}), 'despierta');
    expect(storyOfSave({'story': 'otra'}), 'otra');
  });

  test('SaveStore.delete borra el archivo y su temporal, y no falla si no existe', () async {
    final dir = await Directory.systemTemp.createTemp('despierta-save');
    addTearDown(() => dir.delete(recursive: true));
    final s = FileSaveStore(dir);
    await s.write('save', {'a': 1});
    File('${dir.path}/save.json.tmp').writeAsStringSync('{}');
    expect(await s.read('save'), {'a': 1});
    await s.delete('save');
    expect(File('${dir.path}/save.json').existsSync(), isFalse);
    expect(File('${dir.path}/save.json.tmp').existsSync(), isFalse);
    await s.delete('save');
    // Una escritura en cola antes de borrar no vuelve a crear el archivo.
    s.write('answers', {'b': 2});
    await s.delete('answers');
    expect(await s.read('answers'), isNull);
    final m = MemorySaveStore();
    await m.write('x', {});
    await m.delete('x');
    expect(m.files, isEmpty);
  });
}

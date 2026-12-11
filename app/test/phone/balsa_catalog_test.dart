// Balsa y el catálogo común de webs (content/web/sites.yaml, script.md §2.10 y §2.10.1): webs
// vigentes por capítulo, la unión con el guion, el bloque `version`, los enlaces que aún no existen,
// el Sitio web de Apklisto y de Naranjita › Ajustes › Acerca de, Balsa sin conexión, Mensajes vacía y
// la pantalla de inicio con 11 iconos a 360×640.

import 'package:despierta/engine/debug_start.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/phone_shell.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engine/chapter3_test.dart' show chapter3Step;
import '../engine/chapter7_test.dart' show allChapters;

const _catalog = '''
published:
  app1: { 1: "1.0", 3: "1.2", 6: "1.4" }
sites:
  - url: app1.kvola
    chapter: 1
    app: app1
    title: App 1
    blocks:
      - heading: App 1
      - version: app1
      - link: { to: app1.kvola/ayuda, text: Ayuda }
  - url: app1.kvola/ayuda
    chapter: 3
    title: Ayuda
    blocks:
      - text: Ayuda.
  - url: copia.kvola
    chapter: 0
    copy: copia1
    title: Copia
    blocks:
      - version: copia1
''';

String _script(int n, {String web = ''}) =>
    '''
chapter: $n
id: c$n
title: C$n
phone:
  installed: [settings, browser]
$web
scenes:
  - id: s1
    kind: phone
    app: home
    lines:
      - id: l1
        speaker: guide
        text: Hola.
    next: end
''';

WebBlock? _block(WebPage? p, WebBlockKind k) => p?.blocks.where((b) => b.kind == k).firstOrNull;

Widget _shell(StoryEngine e, List<Chapter> chapters) =>
    MaterialApp(home: PhoneShell(c: GameController(chapters, e, MemorySaveStore())));

void _phoneSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('catálogo (script.md §2.10.1)', () {
    final sites = parseWebCatalog(_catalog);

    test('versión publicada: la del mayor capítulo que no pasa del actual, y la anterior', () {
      expect(sites.publishedVersion('app1', 0), isNull);
      expect(sites.publishedVersion('app1', 1), '1.0');
      expect(sites.publishedVersion('app1', 2), '1.0');
      expect(sites.publishedVersion('app1', 5), '1.2');
      expect(sites.publishedVersion('app1', 9), '1.4');
      expect(sites.previousVersion('app1', 6), '1.2');
      expect(sites.previousVersion('app1', 4), '1.0');
      expect(sites.previousVersion('app1', 1), isNull);
      expect(sites.publishedVersion('nada', 3), isNull);
    });

    test('webs vigentes, enlaces que aún no existen y bloque version resuelto', () {
      final c0 = parseChapter(_script(0), sites: sites);
      expect(c0.phone.page('app1.kvola'), isNull, reason: 'existe desde el capítulo 1');
      expect(c0.phone.page('copia.kvola'), isNotNull);
      expect(_block(c0.phone.page('copia.kvola'), WebBlockKind.version), isNull, reason: 'sin versión aún');

      final c1 = parseChapter(_script(1), sites: sites);
      final p1 = c1.phone.page('app1.kvola');
      expect(_block(p1, WebBlockKind.link), isNull, reason: 'Ayuda no existe hasta el capítulo 3');
      expect(_block(p1, WebBlockKind.version)!.value, '1.0');
      expect(c1.phone.websites, {'app1': 'app1.kvola', 'copia1': 'copia.kvola'});

      final c4 = parseChapter(_script(4), sites: sites);
      final p4 = c4.phone.page('app1.kvola');
      expect(_block(p4, WebBlockKind.link)!.to, 'app1.kvola/ayuda');
      expect(_block(p4, WebBlockKind.version)!.value, '1.2');
      expect(c4.phone.previousVersions['app1'], '1.0');
    });

    test('una página del guion con la misma url sustituye a la del catálogo', () {
      const web = '''
  web:
    pages:
      - url: app1.kvola
        title: Mía
        blocks:
          - heading: Del guion
''';
      final c = parseChapter(_script(3, web: web), sites: sites);
      expect(c.phone.web.where((p) => p.url == 'app1.kvola'), hasLength(1));
      expect(c.phone.page('app1.kvola')!.title, 'Mía');
      expect(c.phone.page('app1.kvola/ayuda'), isNotNull);
    });

    test('el catálogo de content/ carga en todos los capítulos', () {
      final chapters = allChapters();
      final byN = {for (final c in chapters) c.number: c};
      expect(byN[0]!.phone.page('teveotodus.kvola'), isNotNull);
      expect(byN[0]!.phone.page('naranjita.kvola'), isNull);
      // Capítulo 1: la web de Naranjita sin Ayuda, y la de la copia.
      expect(_block(byN[1]!.phone.page('naranjita.kvola'), WebBlockKind.link), isNull);
      expect(_block(byN[1]!.phone.page('naranjita.kvola'), WebBlockKind.version)!.value, '1.0');
      expect(byN[1]!.phone.websites['naranjita-max'], 'superappsgratis.kvola');
      // Capítulo 3: con Ayuda, versión 1.2.
      expect(_block(byN[3]!.phone.page('naranjita.kvola'), WebBlockKind.link)!.to, 'naranjita.kvola/ayuda');
      expect(_block(byN[3]!.phone.page('naranjita.kvola'), WebBlockKind.version)!.value, '1.2');
      // Capítulo 5: sin entrada propia, la del 4.
      expect(_block(byN[5]!.phone.page('naranjita.kvola'), WebBlockKind.version)!.value, '1.3');
      // Capítulo 7: mostron.kvola es la del guion (con Descargas).
      expect(_block(byN[7]!.phone.page('mostron.kvola'), WebBlockKind.link)!.to, 'mostron.kvola/descargas');
      // elTope tiene web aunque aún no sea app: sin ficha, nada la enlaza.
      expect(byN[0]!.phone.page('eltope.kvola'), isNotNull);
      final e = StoryEngine(chapter: byN[0]!)..start();
      expect(e.shelfItems.any((i) => i.app == 'eltope'), isFalse);
    });

    test('capítulo 6: la web enseña la 1.3 hasta que Apklisto ofrece la 1.4 (s6-direccion)', () {
      final chapters = allChapters();
      final ch6 = chapters.firstWhere((c) => c.number == 6);
      final block = _block(ch6.phone.page('naranjita.kvola'), WebBlockKind.version)!;
      expect(block.value, '1.4');
      final early = StoryEngine(chapter: ch6, state: debugStateAt(chapters, ch6, 's1-manana'))..start();
      expect(early.webVersion(block), '1.3');
      final late = StoryEngine(chapter: ch6, state: debugStateAt(chapters, ch6, 's6-direccion'))..start();
      expect(late.webVersion(block), '1.4');
    });
  });

  group('Balsa en la partida', () {
    late List<Chapter> chapters;
    setUpAll(() => chapters = allChapters());

    StoryEngine atFaro() {
      final ch3 = chapters.firstWhere((c) => c.number == 3);
      final e = StoryEngine(chapter: ch3, state: debugStateAt(chapters, ch3, 's5-faro'))..start();
      for (var i = 0; i < 200 && !e.awaits(AwaitKind.browser); i++) {
        chapter3Step(e);
      }
      expect(e.pendingAwait?.value, 'naranjita.kvola');
      return e;
    }

    test('sin conexión: no cumple el await y Balsa no enseña la página', () {
      final e = atFaro();
      e.setNetwork(online: false);
      expect(e.openUrl('naranjita.kvola'), isTrue);
      expect(e.screenApp, 'browser');
      expect(e.awaits(AwaitKind.browser), isTrue, reason: 'la página no se ha visto');
      e.setNetwork(online: true);
      e.goBack();
      expect(e.openUrl('naranjita.kvola'), isTrue);
      expect(e.awaits(AwaitKind.browser), isTrue);
      expect(e.pendingAwait?.value, 'naranjita.kvola/ayuda');
    });

    testWidgets('Balsa sin datos: "Sin conexión." en lugar de la página, también tras un enlace', (tester) async {
      _phoneSize(tester, const Size(360, 640));
      final e = atFaro();
      e.openUrl('naranjita.kvola');
      e.setNetwork(online: false);
      await tester.pumpWidget(_shell(e, chapters));
      await tester.pump();
      expect(find.text(UiStrings.webOffline), findsOneWidget);
      expect(find.byKey(const ValueKey('balsa-lock')), findsNothing);
      expect(find.byKey(const ValueKey('balsa-version')), findsNothing);
      e.setNetwork(online: true);
      e.goBack();
      e.openUrl('naranjita.kvola');
      await tester.pump();
      expect(find.text(UiStrings.webOffline), findsNothing);
      expect(find.text(UiStrings.webVersion('1.2')), findsOneWidget);
    });

    testWidgets('Balsa abierta sin más: la página en blanco', (tester) async {
      _phoneSize(tester, const Size(360, 640));
      final ch0 = chapters.firstWhere((c) => c.number == 0);
      final e = StoryEngine(
        chapter: ch0,
        state: debugStateAt(chapters, ch0, ch0.scenes.firstWhere((s) => s.kind == 'phone').id),
      )..start();
      e.openApp('browser');
      await tester.pumpWidget(_shell(e, chapters));
      await tester.pump();
      expect(e.screenApp, 'browser');
      expect(find.byKey(const ValueKey('balsa-blank')), findsOneWidget);
      expect(find.text(UiStrings.webNotFound), findsNothing);
    });

    testWidgets('Naranjita › Ajustes › Acerca de › Sitio web cumple el await y lleva a Ayuda', (tester) async {
      _phoneSize(tester, const Size(360, 640));
      final e = atFaro();
      await tester.pumpWidget(_shell(e, chapters));
      await tester.pump();
      while (e.screenApp != 'home') {
        e.goBack();
        await tester.pump();
      }
      await tester.tap(find.byKey(const ValueKey('home-naranjita')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('naranjita-settings')));
      await tester.pump();
      final site = find.byKey(const ValueKey('naranjita-website'));
      await tester.scrollUntilVisible(site, 200, scrollable: find.byType(Scrollable).last);
      expect(find.descendant(of: site, matching: find.text(UiStrings.website)), findsOneWidget);
      await tester.tap(site);
      await tester.pump();
      expect(e.screenApp, 'browser');
      expect(e.pendingAwait?.value, 'naranjita.kvola/ayuda', reason: 'cumplió await: {browser: naranjita.kvola}');
      await tester.tap(find.byKey(const ValueKey('balsa-link-naranjita.kvola/ayuda')));
      await tester.pump();
      expect(e.awaits(AwaitKind.browser), isFalse);
      expect(find.byKey(const ValueKey('balsa-page-naranjita.kvola/ayuda')), findsOneWidget);
    });

    testWidgets('Apklisto: Sitio web en la ficha de Naranjita sin website en el guion', (tester) async {
      _phoneSize(tester, const Size(360, 640));
      final e = atFaro();
      expect(e.chapter.phone.store.firstWhere((i) => i.app == 'naranjita').website, isNull);
      expect(e.websiteOf('naranjita'), 'naranjita.kvola');
      final item = e.shelfItems.firstWhere((i) => i.app == 'naranjita');
      expect(e.openWebsite(item), isTrue);
      expect(e.pendingAwait?.value, 'naranjita.kvola/ayuda');
    });

    testWidgets('Mensajes vacía: un aviso en el centro, sin lista', (tester) async {
      _phoneSize(tester, const Size(360, 640));
      final ch0 = chapters.firstWhere((c) => c.number == 0);
      final e = StoryEngine(
        chapter: ch0,
        state: debugStateAt(chapters, ch0, ch0.scenes.firstWhere((s) => s.kind == 'phone').id),
      )..start();
      expect(e.conversations('messages'), isEmpty);
      e.openApp('messages');
      await tester.pumpWidget(_shell(e, chapters));
      await tester.pump();
      expect(e.screenApp, 'messages');
      expect(find.byKey(const ValueKey('chat-list-empty')), findsOneWidget);
      expect(find.text(UiStrings.chatsEmpty), findsOneWidget);
    });

    testWidgets('inicio a 360×640 con 11 iconos: todos a la vista, sin desplazar', (tester) async {
      _phoneSize(tester, const Size(360, 640));
      final ch7 = chapters.firstWhere((c) => c.number == 7);
      final first = ch7.scenes.firstWhere((s) => s.kind == 'phone').id;
      final e = StoryEngine(chapter: ch7, state: debugStateAt(chapters, ch7, first))..start();
      e.screenApp = 'home';
      await tester.pumpWidget(_shell(e, chapters));
      await tester.pump();
      expect(e.installedApps, hasLength(11));
      for (final app in e.installedApps) {
        final f = find.byKey(ValueKey('home-$app'));
        expect(f, findsOneWidget, reason: app);
        final r = tester.getRect(f);
        expect(r.bottom, lessThanOrEqualTo(640), reason: '$app queda fuera ($r)');
        expect(f.hitTestable(), findsOneWidget, reason: app);
      }
    });
  });
}

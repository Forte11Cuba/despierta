import 'package:despierta/engine/card.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/storage/save_store.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/main.dart';
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engine/prologue_test.dart' show Bot, follow, ignore;

void main() {
  Future<GameController> boot(WidgetTester tester, MemorySaveStore store) async {
    final c = (await tester.runAsync(() => GameController.load(store: store)))!;
    // Pantalla de un teléfono de gama baja: 360 × 760 dp.
    tester.view.physicalSize = const Size(720, 1520);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(DespiertaApp(controller: c));
    return c;
  }

  testWidgets('la configuración y E1 se juegan con toques', (tester) async {
    final c = await boot(tester, MemorySaveStore());
    expect(find.text('¿Cómo te llamas?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Leo');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.arrow_forward));
    await tester.pump();
    await tester.tap(find.text('Prefiero no decirlo'));
    await tester.pump();
    // Viñeta: primero la imagen sola; el primer toque muestra el texto y no avanza.
    final first = c.engine.text(c.engine.currentLine!.text!);
    expect(find.text(first), findsNothing);
    final line = c.engine.currentLine!.id;
    await tester.tap(find.byKey(const ValueKey('comic-reveal')));
    await tester.pump();
    expect(c.engine.currentLine!.id, line);
    expect(find.text(first), findsOneWidget);
    // El texto va sobre una banda oscura, para que se lea sobre cualquier imagen.
    expect(find.ancestor(of: find.text(first), matching: find.byKey(const ValueKey('comic-band'))), findsOneWidget);
    // Los toques siguientes pasan las líneas de la viñeta, hasta el teléfono.
    while (c.engine.scene.kind == 'comic') {
      await tester.tapAt(const Offset(180, 400));
      await tester.pump();
    }
    // Pantalla de bloqueo: solo hora y batería (y el banner). No narra.
    expect(c.engine.screenApp, 'lockscreen');
    expect(find.byKey(const ValueKey('lock-clock')), findsOneWidget);
    expect(find.text('6:40'), findsWidgets);
    expect(find.text('23 %'), findsWidgets);
    expect(find.byKey(const ValueKey('status-clock')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    // Banner de TeVeoTodus: tocarlo abre la app.
    await tester.tap(find.text('Despierta, Leo.'));
    await tester.pump();
    expect(c.engine.screenApp, 'teveotodus');
    await tester.tapAt(const Offset(180, 400)); // "Despierta, Leo." ya está en el chat
    await tester.pump();
    expect(find.text('Tu dinero se está derritiendo. ¿No lo notas?'), findsOneWidget);
    await tester.tapAt(const Offset(180, 400));
    await tester.pump();
    // Lista de chats sin contadores: nada de "99+".
    expect(find.textContaining('99'), findsNothing);
    await tester.tap(find.text('No contestar'));
    await tester.pump();
    expect(find.text('Sé que ya lo leíste.'), findsOneWidget);

    // La tecla Atrás de Android, desde la conversación, vuelve a la lista de chats; desde la
    // lista, al inicio. Ninguna de las dos hace avanzar la historia.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect((c.engine.screenApp, c.engine.openChatKey), ('teveotodus', null));
    expect(find.text('TeVeoTodus'), findsOneWidget);
    await tester.tapAt(const Offset(180, 600));
    await tester.pump();
    expect(c.engine.currentLine!.id, 'l9');
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(c.engine.screenApp, 'home');
    await tester.tapAt(const Offset(180, 600));
    await tester.pump();
    expect(c.engine.currentLine!.id, 'l9');
    await tester.tap(find.byKey(const ValueKey('home-teveotodus')));
    await tester.pump();
    expect(find.text('Sé que ya lo leíste.'), findsOneWidget);

    while (c.engine.awaitedApp != 'apklisto') {
      await tester.tapAt(const Offset(180, 400));
      await tester.pump();
    }
    expect(find.text('Luego añádeme. Mi alias es faro.'), findsOneWidget);
    // Atrás (resaltado) → lista → inicio → Apklisto. La flecha de la barra hace lo mismo.
    final waiting = c.engine.currentLine!.id;
    expect(c.engine.suggestsBack, isTrue);
    await tester.tap(find.byKey(const ValueKey('chat-back')));
    await tester.pump();
    expect((c.engine.screenApp, c.engine.openChatKey), ('teveotodus', null));
    expect(c.engine.suggestsBack, isTrue);
    await tester.tap(find.byKey(const ValueKey('nav-back')));
    await tester.pump();
    expect(c.engine.screenApp, 'home');
    expect(c.engine.currentLine!.id, waiting);
    await tester.tap(find.byKey(const ValueKey('home-apklisto')));
    await tester.pump();
    // No hay resultado ya puesto: hay que tocar el buscador.
    expect(find.byKey(const ValueKey('apklisto-install')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('apklisto-search')));
    await tester.pump();
    // Sin escribir nada, tocar la sugerencia abre la ficha. Con ratón (como en Linux), tocar
    // fuera del campo le quita el foco: la sugerencia no debe desaparecer antes del toque.
    // Entre bajar y subir el dedo pasa al menos un fotograma, como en un teléfono real.
    final touch = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('apklisto-suggest-susurro'))),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(milliseconds: 80));
    await touch.up();
    await tester.pump();
    expect(find.text('Desarrollador'), findsOneWidget);
    expect(find.text('Equipo Susurro'), findsOneWidget);
    expect(find.text('Mensajería privada. Entras con un alias, sin número.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('apklisto-install')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Descargando…'), findsOneWidget);
    expect(find.byKey(const ValueKey('apklisto-open')), findsNothing);
    await tester.pump(const Duration(milliseconds: 2000));
    expect(find.text('Instalando…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('apklisto-open')));
    await tester.pump();
    expect(c.engine.screenApp, 'susurro');

    // Susurro recién instalada: lista vacía y "Añadir por alias". Atrás cierra el formulario.
    await tester.tap(find.byKey(const ValueKey('susurro-add')));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byKey(const ValueKey('susurro-add')), findsOneWidget);
    expect(c.engine.screenApp, 'susurro');
    await tester.tap(find.byKey(const ValueKey('susurro-add')));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'otro');
    await tester.tap(find.byTooltip('Añadir por alias'));
    await tester.pump();
    expect(find.text('No hay nadie con ese alias.'), findsOneWidget);
    await tester.tap(find.widgetWithText(ActionChip, 'faro'));
    await tester.pump();
    expect(find.text('Susurro no pidió tu número.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('TuZona: A un amigo lleva al formulario y ACEPTAR hace girar la ruedita', (tester) async {
    final c = await boot(tester, MemorySaveStore());
    Bot(c.engine, pick: follow).run(until: (e) => e.awaits(AwaitKind.pay));
    await tester.pump();
    expect(c.engine.screenApp, 'tuzona');
    expect(find.textContaining('Saldo disponible'), findsOneWidget);
    // Un servicio de decorado avisa y no se mueve de sitio.
    await tester.tap(find.byKey(const ValueKey('tuzona-service-5')));
    await tester.pump();
    expect(find.text('Servicio no disponible.'), findsOneWidget);
    expect(c.engine.awaits(AwaitKind.pay), isTrue);
    // Transferir → A un amigo → lista `friends` → `to` → formulario con los datos del guion.
    await tester.tap(find.byKey(const ValueKey('tuzona-service-0')));
    await tester.pump();
    expect(find.text('Recientes'), findsOneWidget);
    expect(find.text('ACEPTADA'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('tuzona-to-friend')));
    await tester.pump();
    final t = c.engine.scene.transfer!;
    expect(c.engine.tuzonaPage, TzPage.friends);
    for (final f in t.friends!) {
      expect(find.text(f), findsOneWidget);
    }
    await tester.tap(find.byKey(ValueKey('tuzona-friend-${t.friends!.indexOf(t.to!)}')));
    await tester.pump();
    expect(find.text('Transferir a un amigo'), findsOneWidget);
    expect(find.text(t.to!), findsOneWidget);
    expect(find.text(t.amount!), findsOneWidget);
    expect(find.text(t.note!), findsOneWidget);
    // Por amigos, la tarjeta del destinatario sale completa; la de origen, también.
    expect(find.text(formatCard(t.card!)), findsOneWidget);
    expect(find.text(formatCard(UiStrings.tzMyCardNumber)), findsOneWidget);
    expect(find.textContaining('•••• •••• ••••'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('tuzona-accept')));
    await tester.pump();
    expect(c.engine.loading, isTrue);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    // Un toque no la para: gira 5 s y se para sola.
    await tester.tapAt(const Offset(180, 300));
    await tester.pump(const Duration(seconds: 4));
    expect(c.engine.loading, isTrue);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(c.engine.loading, isFalse);
    expect(find.text('Servicio no disponible. Intente más tarde.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tuzona-retry')));
    await tester.pump();
    expect(c.engine.loading, isTrue);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(c.engine.awaits(AwaitKind.retry), isTrue);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('TuZona: Balance muestra el mismo saldo que el inicio', (tester) async {
    final c = await boot(tester, MemorySaveStore());
    Bot(c.engine, pick: follow).run(until: (e) => e.awaits(AwaitKind.pay));
    await tester.pump();
    final saldo = c.engine.balance;
    expect(find.textContaining(saldo), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('tuzona-service-1')));
    await tester.pump();
    expect(c.engine.tuzonaPage, TzPage.balance);
    expect(find.text('Servicio no disponible.'), findsNothing);
    expect(find.text('Balance'), findsOneWidget);
    expect(find.byKey(const ValueKey('tuzona-balance-amount')), findsOneWidget);
    expect(find.text(saldo), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tuzona-back')));
    await tester.pump();
    expect(c.engine.tuzonaPage, TzPage.home);
    expect(c.engine.awaits(AwaitKind.pay), isTrue);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('en los grupos se ve quién escribe', (tester) async {
    final c = await boot(tester, MemorySaveStore());
    Bot(c.engine, pick: follow).run(until: (e) => e.screenApp == 'teveotodus');
    await tester.pump();
    final grupo = c.engine.conversations('teveotodus').firstWhere((x) => x.name == 'Grupo del barrio');
    expect(grupo.previewSender, isNotNull);
    c.engine.goBack();
    c.engine.openApp('teveotodus');
    c.engine.openChat(grupo.key);
    await tester.pump();
    expect(find.text(grupo.previewSender!), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('un mensaje con `from` es un globo recibido y un chat privado lleva avatar de persona', (tester) async {
    final c = await boot(tester, MemorySaveStore());
    final e = c.engine;
    // Primera línea de un vecino (`from` sin `sender`) que no escribe el jugador: el motor abre su chat.
    Bot(e, pick: follow).run(
      until: (e) =>
          e.currentLine?.from != null &&
          e.currentLine?.sender == null &&
          e.currentLine?.speaker != 'player' &&
          e.banner == null,
    );
    final l = e.currentLine!;
    await tester.pump();
    expect(chatApps.contains(e.screenApp), isTrue);
    expect(e.atStory, isTrue);
    final conv = e.conversation(e.openChatKey)!;
    expect(conv.name, l.from);
    final msg = find.text(e.text(l.text!));
    expect(msg, findsOneWidget);
    Finder side(Alignment a) => find.byWidgetPredicate((w) => w is Align && w.alignment == a);
    // Globo a la izquierda (recibido), no texto centrado de sistema.
    expect(find.ancestor(of: msg, matching: side(Alignment.centerLeft)), findsOneWidget);
    expect(find.ancestor(of: msg, matching: find.byType(Center)), findsNothing);
    // Lo que escribió el jugador en ese chat va a la derecha (enviado).
    for (final m in conv.messages.where((m) => m.speaker == 'player')) {
      expect(find.ancestor(of: find.text(m.text), matching: side(Alignment.centerRight)), findsOneWidget);
    }
    // Avatar de persona, no de grupo.
    expect(find.byIcon(Icons.groups), findsNothing);
    expect(find.byIcon(Icons.person), findsOneWidget);
    // En la lista, los grupos llevan su icono y el chat privado el de persona.
    e.goBack();
    await tester.pump();
    expect(find.byIcon(Icons.groups), findsWidgets);
    expect(
      find.descendant(of: find.byKey(ValueKey('chat-${conv.key}')), matching: find.byIcon(Icons.person)),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('en un grupo, el mensaje con `from` lleva el nombre de `sender` encima del globo', (tester) async {
    final c = await boot(tester, MemorySaveStore());
    final e = c.engine;
    Bot(
      e,
      pick: follow,
    ).run(until: (e) => e.banner?.opensApp == true && e.currentLine?.from != null && e.currentLine?.sender != null);
    final l = e.currentLine!;
    e.tapBanner();
    await tester.pump();
    final msg = find.text(e.text(l.text!));
    expect(msg, findsOneWidget);
    expect(
      find.ancestor(
        of: msg,
        matching: find.byWidgetPredicate((w) => w is Align && w.alignment == Alignment.centerLeft),
      ),
      findsOneWidget,
    );
    expect(find.text(l.sender!), findsWidgets);
    expect(find.byIcon(Icons.groups), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  for (final (name, pick) in [('siguiendo la luz', follow), ('ignorando hasta la derrota', ignore)]) {
    testWidgets('el Prólogo entero se pinta sin errores, $name', (tester) async {
      final store = MemorySaveStore();
      final c = await boot(tester, store);
      final bot = Bot(c.engine, pick: pick);
      for (var i = 0; i < 600; i++) {
        if (c.engine.phase == Phase.ended) break;
        if (pick == ignore && c.engine.scene.id == 's8-faro' && c.engine.choices != null) break;
        bot.step();
        await tester.pump(const Duration(milliseconds: 120));
        expect(tester.takeException(), isNull, reason: '${c.engine.scene.id}/${c.engine.currentLine?.id}');
      }
      if (pick == follow) {
        expect(c.engine.phase, Phase.ended);
        // Sin pantalla de cierre del motor: se queda la portada del capítulo 1, con su texto.
        final cover = c.engine.chapter.sceneIndex['s7-capitulo1']!;
        expect(find.text(c.engine.text(cover.lines.last.text!)), findsOneWidget);
        expect(find.byKey(const ValueKey('comic-band')), findsOneWidget);
        // Sin diagnóstico en el Prólogo puede no haber respuestas guardadas; si las hay, sin nombre.
        expect(store.files['answers']?.toString() ?? '', isNot(contains('Ana')));
      } else {
        expect(find.text('Empezar otra vez'), findsOneWidget);
        // El indicador muestra el dólar de diciembre, destacado (cuando acaba el contador).
        await tester.pump(const Duration(seconds: 3));
        expect(find.text('1 USD = ${c.engine.moment!.rate} CUP'), findsWidgets);
        expect(c.engine.awaits(AwaitKind.tap), isFalse);
      }
      expect(store.files['save'], isNotNull);
      await tester.pump(const Duration(seconds: 3));
    });
  }
}

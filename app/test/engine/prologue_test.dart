import 'dart:io';

import 'package:despierta/engine/card.dart';
import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/engine/phone_state.dart';
import 'package:flutter_test/flutter_test.dart';

// Los tests leen el contenido real (el mismo que empaqueta la app) desde assets/content.
Chapter loadPrologue() {
  final characters = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
  return parseChapter(
    File('assets/content/chapters/00-prologue/script.yaml').readAsStringSync(),
    questionsYaml: File('assets/content/chapters/00-prologue/questions.yaml').readAsStringSync(),
    speakers: characters.keys.toSet(),
  );
}

/// Juega sola: hace lo que pide cada pantalla y apunta lo que se ve.
class Bot {
  Bot(this.engine, {required this.pick, this.startQuiz = true, this.name = 'Ana', this.gender = Gender.f});

  final StoryEngine engine;

  /// Elige una opción: recibe el id de escena y los textos de los botones.
  final int Function(String scene, List<String> choices) pick;
  final bool startQuiz;
  final String name;
  final Gender gender;

  final texts = <String>[];
  final scenes = <String>[];
  final moments = <String?>[];

  /// Objetivos a la vista, en orden de aparición (null: panel oculto).
  final objectives = <String?>[];

  /// Pensamientos del protagonista que se mostraron.
  final thoughts = <String>[];

  /// Hora y batería de cada escena `phone`, en orden.
  final clocks = <(String, String, int)>[];

  void _log() {
    final e = engine;
    if (scenes.isEmpty || scenes.last != e.scene.id) {
      scenes.add(e.scene.id);
      if (e.scene.kind == 'phone') clocks.add((e.scene.id, e.clock, e.battery));
    }
    if (e.phase == Phase.story) {
      final o = e.objective;
      if (objectives.isEmpty ? o != null : objectives.last != o) objectives.add(o);
    }
    final th = e.thought;
    if (th != null && (thoughts.isEmpty || thoughts.last != th)) thoughts.add(th);
    final l = e.currentLine;
    if (e.phase == Phase.story && l?.text != null) {
      final t = e.text(l!.text!);
      if (texts.isEmpty || texts.last != t) texts.add(t);
    }
    for (final ev in e.takeEvents()) {
      if (ev is MomentEvent) moments.add(ev.momentId);
    }
  }

  /// Avanza hasta que se cumpla [until] o se acabe el capítulo.
  void run({bool Function(StoryEngine e)? until, int maxSteps = 2000}) {
    for (var i = 0; i < maxSteps; i++) {
      _log();
      if (until != null && until(engine)) return;
      if (!step()) return;
    }
    fail('No terminó en $maxSteps pasos (escena ${engine.scene.id})');
  }

  /// Hace una acción. Devuelve false si el capítulo terminó.
  bool step() {
    _log();
    final e = engine;
    switch (e.phase) {
      case Phase.ended:
        return false;
      case Phase.setup:
        if (e.currentLine!.input == 'name') {
          expect(e.submitName(name), isTrue);
        } else {
          e.submitGender(gender);
        }
      case Phase.quizIntro:
        startQuiz ? e.quizStart() : e.quizLater();
      case Phase.quiz:
        e.quizAnswer(e.quizSession!.current!.options.first.id);
      case Phase.quizDone:
        e.advance();
      case Phase.story:
        final c = e.choices;
        if (c != null) {
          e.choose(pick(e.scene.id, c));
          return true;
        }
        if (e.loading) {
          // La ruedita de TuZona: en la app la para un temporizador de 5 s (GameController).
          expect(e.waitsForTap, isFalse, reason: 'El toque no acorta la ruedita');
          e.loadingDone();
          return true;
        }
        if (e.banner?.opensApp == true) {
          e.tapBanner();
          return true;
        }
        final a = e.pendingAwait;
        switch (a?.kind) {
          case AwaitKind.app:
            e.openApp(a!.value!);
          case AwaitKind.install:
            expect(e.install(a!.value!), isTrue);
            // "Descargando…" e "Instalando…": la interfaz llama a installDone a los ~3 s.
            expect(e.waitsForTap, isFalse);
            e.installDone();
          case AwaitKind.alias:
            expect(e.confirmAlias('Faro '), isTrue);
          case AwaitKind.pay:
            e.pay();
          case AwaitKind.retry:
            e.retry();
          case AwaitKind.card:
            e.tapCard('huevo');
          default:
            expect(e.waitsForTap, isTrue, reason: 'Atasco en ${e.scene.id}/${e.currentLine?.id}');
            e.advance();
        }
    }
    return true;
  }
}

PhoneState state(StoryEngine e) => e.state.phone;

/// Nota de honestidad tras seguir la luz después de un salto (s7-cierre/l1).
String _honesty(Chapter ch, StoryEngine e) => e.text(ch.sceneIndex['s7-cierre']!.lines.first.text!);

int pickOr(List<String> c, String t) => c.contains(t) ? c.indexOf(t) : 0;
int follow(String scene, List<String> c) => pickOr(c, 'Seguir la luz');
int ignore(String scene, List<String> c) => pickOr(c, 'Ignorar');

void main() {
  late Chapter ch;
  setUpAll(() => ch = loadPrologue());

  StoryEngine newEngine({List<GameState>? saves, QuizRecords? quizzes}) {
    final e = StoryEngine(
      chapter: ch,
      characterNames: {'guide': 'Faro', 'unknown': 'Número desconocido'},
      quizRecords: quizzes,
      onSave: saves == null ? null : (s) => saves.add(s),
    );
    e.start();
    return e;
  }

  test('el contenido carga y es válido', () {
    expect(ch.scenes.first.kind, 'setup');
    expect(ch.restartScene.id, 's1-amanecer');
    expect(ch.salary!.moments.last.usd, 7.25);
    expect((ch.initialClock, ch.initialBattery), ('6:40', 23));
    expect(ch.sceneIndex['s7-fin']!.titleCard, isTrue);
    expect(ch.sceneIndex['s7-fin']!.image, isNull);
    expect(ch.salary!.usdLabel, isNotNull);
    expect(ch.salary!.buysLabel, isNotNull);
  });

  test('recorrido completo siguiendo la luz', () {
    final e = newEngine();
    final bot = Bot(e, pick: follow)..run();
    expect(e.phase, Phase.ended);
    expect(e.state.ended, isTrue);
    expect(e.salto, 0);
    expect(bot.texts, contains('Despierta, Ana.'));
    expect(bot.texts, contains('Saldo disponible: 7074 CUP'));
    expect(
      bot.scenes,
      containsAllInOrder([
        's0-configura',
        's1-telefono',
        's4-mercado',
        's5-eleccion',
        's6-diagnostico',
        's7-gracias',
        's7-cierre',
        's7-faro',
        's7-fin',
        's7-capitulo1',
      ]),
    );
    expect(bot.scenes, isNot(contains('j1-despierta')));
    // E4: el indicador recorre marzo y las dos subidas del puesto.
    expect(bot.moments, ['2026-03', '2026-03-sube1', '2026-03-sube2']);
    // Sin salto no hay nota de honestidad.
    expect(bot.texts, isNot(contains(_honesty(ch, e))));
    // El motor no pone pantalla de cierre propia: se queda en la última del guion (la portada
    // del capítulo 1), con su texto.
    final cover = ch.sceneIndex['s7-capitulo1']!;
    expect(bot.texts.last, e.text(cover.lines.last.text!));
    expect(e.endText, e.text(cover.lines.last.text!));
    expect(e.state.endLine, 's7-capitulo1/l1');
    expect(e.scene.id, 's7-capitulo1');
    // Susurro se instaló desde Apklisto y aparece al final de la pantalla de inicio.
    expect(e.installedApps, ['teveotodus', 'tuzona', 'apklisto', 'settings', 'notes', 'susurro']);
    // Diagnóstico: 8 respuestas guardadas, sin nombre.
    final rec = e.quizRecords.sets['diagnostic']!;
    expect(rec.complete, isTrue);
    expect(rec.answers.length, 8);
    expect(rec.toJson().toString(), isNot(contains('Ana')));
  });

  test('"Ahora no" salta el diagnóstico', () {
    final e = newEngine();
    final bot = Bot(e, pick: follow, startQuiz: false)..run();
    expect(bot.scenes, containsAllInOrder(['s6-diagnostico', 's7-luego', 's7-cierre']));
    expect(e.quizRecords.sets, isEmpty);
  });

  test('ignorar hasta la derrota y reiniciar', () {
    final e = newEngine();
    final bot = Bot(e, pick: ignore)..run(until: (e) => e.scene.id == 's8-faro' && e.choices != null);
    expect(e.salto, 3);
    expect(
      bot.scenes,
      containsAllInOrder(['j1-despierta', 'j1-mercado', 's5-eleccion', 'j2-despierta', 's5-eleccion', 's8-derrota']),
    );
    // Cada salto recorre los meses uno a uno; la derrota se para en diciembre de 2026.
    expect(bot.moments, [
      '2026-03',
      '2026-03-sube1',
      '2026-03-sube2',
      '2026-04',
      '2026-05',
      '2026-06',
      '2026-07',
      '2026-08',
      '2026-09',
      '2026-10',
      '2026-11',
      '2026-12',
    ]);
    expect(e.moment!.usd, 7.25);
    expect(e.hud, 'salary');
    // Los mensajes de Faro se quedan: desde E1 hasta la derrota, en la misma conversación.
    final faroBefore = e.conversations('susurro').single;
    expect(
      faroBefore.messages.map((m) => m.text),
      containsAllInOrder([
        'Si un desconocido te pide cambiar de app, desconfía.',
        'Tu dinero está ahí.',
        'Te vuelvo a escribir. Esta vez, mira.',
      ]),
    );
    expect(e.choices, ['Empezar otra vez']);

    e.choose(0);
    // Tras `lose`: Susurro sigue instalada y Faro sigue de contacto (con nombre), sin mensajes.
    expect(e.installedApps, contains('susurro'));
    final faro = e.conversations('susurro').single;
    expect((faro.contact, faro.alias), ('guide', true));
    expect(faro.messages, isEmpty);
    expect(e.conversationTitle(faro), 'Faro');
    // TeVeoTodus vuelve a sus chats de ambiente, con su preview.
    final tvt = e.conversations('teveotodus');
    expect(tvt.every((c) => c.ambient && c.messages.isEmpty), isTrue);
    // En los grupos, la vista previa lleva delante quién escribe (`sender`).
    expect(e.conversationPreview(tvt.first), 'Mayra: ¿A alguien le llegó la corriente?');
    expect(e.state.vars, {'salto': 0, 'derrotas': 1});
    expect(e.state.momentId, isNull);
    expect(e.scene.id, 's1-amanecer');
    expect(e.state.name, 'Ana');
    expect(e.state.gender, Gender.f);

    // Tras una derrota, E1 es corta y empieza con un banner de Susurro.
    final bot2 = Bot(e, pick: follow)..run(until: (e) => e.scene.id == 's2-cola');
    expect(bot2.texts, contains('Despierta, Ana. Otra vez.'));
    expect(bot2.texts, isNot(contains('Tu dinero se está derritiendo. ¿No lo notas?')));
  });

  test('saltar escenas vistas aplica su último salary', () {
    final e = newEngine();
    Bot(e, pick: ignore).run(until: (e) => e.scene.id == 's8-faro' && e.choices != null);
    e.choose(0); // Empezar otra vez
    e.takeEvents();

    final skipped = <String>[];
    while (e.scene.id != 's5-eleccion') {
      expect(e.canSkip, isTrue, reason: e.scene.id);
      skipped.add(e.scene.id);
      e.skipScene();
    }
    expect(skipped, [
      's1-amanecer',
      's1-telefono',
      's1-nevera',
      's2-pollo',
      's2-cola',
      's2-una-hora',
      's2-cajero',
      's2-faro',
      's3-yunior',
      's3-tuzona',
      's4-mercado',
      's4-billetes',
      's4-faro',
      's5-luz',
    ]);
    // El indicador queda como si se hubiera jugado E4, sin animación.
    expect(e.state.momentId, '2026-03-sube2');
    // (Al entrar en E4 ya se aplicó su primera línea, que no espera; lo que cuenta es el último.)
    final ev = e.takeEvents().whereType<MomentEvent>().toList();
    expect((ev.last.momentId, ev.last.melt), ('2026-03-sube2', false));
    expect(ev.every((m) => !m.melt), isTrue);
    // Y el panel de objetivos, con el último objetivo de lo saltado (s5-luz).
    expect(e.objective, 'Vuelve a casa');
    // La hora y la batería, las de la escena en curso (s5-eleccion las declara).
    final eleccion = ch.sceneIndex['s5-eleccion']!;
    expect((e.clock, e.battery), (eleccion.clock, eleccion.battery));
    // La elección no se puede saltar.
    expect(e.canSkip, isFalse);

    // Saltar un salto entero deja el contador en junio.
    while (e.choices == null) {
      e.advance();
    }
    e.choose(1); // Ignorar
    expect(e.choices, isNull);
    e.advance(); // "Te vas a casa…"
    expect(e.scene.id, 'j1-amanecer');
    e.skipScene();
    expect(e.state.momentId, '2026-06');
    // Su `objective: null` oculta el panel, como si se hubiera jugado.
    expect(e.objective, isNull);
    expect(e.salto, 1);
  });

  test('una escena no vista no se puede saltar', () {
    final e = newEngine();
    Bot(e, pick: follow).run(until: (e) => e.scene.id == 's1-amanecer');
    expect(e.canSkip, isFalse);
  });

  group('variantes de género', () {
    String noContestar(Gender g) {
      final e = newEngine();
      final bot = Bot(e, gender: g, pick: (s, c) => pickOr(c, 'No contestar'))
        ..run(until: (e) => e.currentLine?.id == 'l9' && e.scene.id == 's1-telefono');
      return bot.texts.last;
    }

    test('m, f y n en una línea de E1', () {
      expect(noContestar(Gender.m), 'Sé que estás despierto.');
      expect(noContestar(Gender.f), 'Sé que estás despierta.');
      expect(noContestar(Gender.n), 'Sé que ya lo leíste.');
    });

    test('cambio de género desde Ajustes con la línea en pantalla', () {
      final e = newEngine();
      Bot(
        e,
        gender: Gender.n,
        pick: (s, c) => pickOr(c, 'No contestar'),
      ).run(until: (e) => e.currentLine?.id == 'l9' && e.scene.id == 's1-telefono');
      expect(e.text(e.currentLine!.text!), 'Sé que ya lo leíste.');
      e.setGender(Gender.m);
      expect(e.text(e.currentLine!.text!), 'Sé que estás despierto.');
    });
  });

  test('pista más clara con derrotas >= 2', () {
    const hint = 'Esta vez, síguela.';
    final e = newEngine();
    for (var d = 0; d < 2; d++) {
      final bot = Bot(e, pick: ignore)..run(until: (e) => e.scene.id == 's8-faro' && e.choices != null);
      expect(bot.texts, isNot(contains(hint)), reason: 'derrotas = $d');
      e.choose(0);
    }
    expect(e.state.vars['derrotas'], 2);
    final bot = Bot(e, pick: follow)..run(until: (e) => e.scene.id == 's5-eleccion' && e.choices != null);
    expect(bot.texts, containsAllInOrder(['Ya lo viste antes. Mirar a otro lado no lo para.', hint]));
  });

  test('seguir la luz tras un salto: nota de honestidad y {salario} del momento', () {
    final e = newEngine();
    var ignored = false;
    final bot = Bot(
      e,
      pick: (s, c) {
        if (c.contains('Ignorar') && !ignored) {
          ignored = true;
          return c.indexOf('Ignorar');
        }
        return follow(s, c);
      },
    )..run();
    expect(bot.texts, contains('Saldo disponible: 7074 CUP'));
    expect(bot.texts, contains(_honesty(ch, e)));
    expect(e.salto, 1);
  });

  test('TuZona: la ruedita no se acorta con un toque; al pararse sale el error', () {
    final e = newEngine();
    Bot(e, pick: follow).run(until: (e) => e.awaits(AwaitKind.pay));
    expect(e.screenApp, 'tuzona');
    e.pay();
    expect(e.loading, isTrue);
    expect(e.awaits(AwaitKind.retry), isFalse);
    expect(e.waitsForTap, isFalse);
    e.advance();
    expect(e.loading, isTrue, reason: 'El toque no la para: se para sola a los 5 s');
    e.loadingDone();
    expect(e.loading, isFalse);
    expect(e.awaits(AwaitKind.retry), isTrue);
    expect(e.text(e.currentLine!.text!), 'Servicio no disponible. Intente más tarde.');
    // Reintentar la vuelve a lanzar.
    e.retry();
    expect(e.loading, isTrue);
    e.loadingDone();
    expect(e.awaits(AwaitKind.retry), isTrue);
  });

  test('TuZona: Balance muestra el mismo saldo que el indicador y no avanza', () {
    final e = newEngine();
    Bot(e, pick: follow).run(until: (e) => e.awaits(AwaitKind.pay));
    final line = e.currentLine!.id;
    expect(e.balance, '${ch.salary!.cup} CUP');
    e.tuzonaBalance();
    expect(e.tuzonaPage, TzPage.balance);
    expect(e.hint, isNull, reason: 'Balance no tiene pista');
    expect(e.currentLine!.id, line);
    e.tuzonaBack();
    expect(e.tuzonaPage, TzPage.home);
    expect(e.awaits(AwaitKind.pay), isTrue);
  });

  test('objetivos: aparecen en el orden de la spec (§4.8), también en los saltos', () {
    final e = newEngine();
    final bot = Bot(e, pick: follow)..run();
    // El orden de la spec; el guion puede repetir alguno entre medias (p. ej., tras el cajero).
    expect(bot.objectives.first, 'Consigue algo de comer');
    expect(
      bot.objectives,
      containsAllInOrder([
        'Consigue algo de comer',
        'Consigue el paquete de pollo',
        'Saca efectivo en el cajero',
        'Paga el pollo por TuZona',
        'Compra huevos y arroz en la placita',
        'Vuelve a casa',
        null,
      ]),
    );
    expect(bot.objectives.last, isNull);
    expect(e.state.objectiveLine, isNull);

    final e2 = newEngine();
    final bot2 = Bot(e2, pick: ignore)..run(until: (e) => e.scene.id == 's8-faro');
    // En cada salto se ocultan y vuelven en el mismo orden; la derrota los oculta.
    const jump = [
      null,
      'Saca efectivo en el cajero',
      'Paga el pollo por TuZona',
      'Compra huevos y arroz en la placita',
      'Vuelve a casa',
    ];
    final fromJ1 = bot2.objectives.sublist(bot2.objectives.lastIndexOf('Vuelve a casa', bot2.objectives.length - 2));
    expect(fromJ1.first, 'Vuelve a casa');
    expect(bot2.objectives, containsAllInOrder([...jump, ...jump, null]));
    expect(bot2.objectives.last, isNull);
    // Tras `lose`, sin objetivo.
    Bot(e2, pick: ignore).run(until: (e) => e.choices != null);
    e2.choose(0);
    expect(e2.objective, isNull);
    expect(e2.state.objectiveLine, isNull);
  });

  test('objetivos: se guardan como referencia y siguen el género', () {
    final saves = <GameState>[];
    final e = newEngine(saves: saves);
    Bot(e, pick: follow).run(until: (e) => e.scene.id == 's2-cola');
    final restored = GameState.fromJson(saves.last.toJson(), ch)!;
    expect(restored.objectiveLine, 's2-pollo/l7');
    final e2 = StoryEngine(chapter: ch, state: restored)..start();
    expect(e2.objective, 'Saca efectivo en el cajero');
  });

  test('pensamientos: salen como nube y no van a ningún chat', () {
    final e = newEngine();
    final bot = Bot(e, pick: follow)..run();
    final thoughtLines = [
      for (final sc in ch.scenes)
        for (final l in sc.lines)
          if (l.thought) e.text(l.text!),
    ];
    expect(thoughtLines, isNotEmpty);
    expect(bot.thoughts, containsAllInOrder(['Tengo hambre. A ver qué hay para desayunar.', 'Nada. Ni un huevo.']));
    final all = [
      for (final c in state(e).chats)
        for (final m in c.messages) m.text,
    ];
    for (final t in thoughtLines) {
      expect(all, isNot(contains(t)), reason: 'Un pensamiento no es un mensaje: $t');
    }
  });

  test('pensamiento en el teléfono: se cierra al tocar aunque se mire otra app', () {
    final e = newEngine();
    Bot(e, pick: follow).run(until: (e) => e.thought != null && e.scene.kind == 'phone');
    expect(e.caption, isNull, reason: 'En el teléfono va en nube, no en el recuadro');
    expect(e.waitsForTap, isTrue);
    final line = e.currentLine!.id;
    e.goBack();
    expect(e.waitsForTap, isTrue);
    e.advance();
    expect(e.currentLine?.id, isNot(line));
  });

  test('hora y batería: por escena, se mantienen y vuelven a las iniciales tras perder', () {
    final e = newEngine();
    final bot = Bot(e, pick: ignore)..run(until: (e) => e.scene.id == 's8-faro' && e.choices != null);
    final byScene = {for (final (s, c, b) in bot.clocks) s: (c, b)};
    expect(byScene['s1-telefono'], ('6:40', 23));
    // Cada escena que declara hora y batería las aplica al empezar.
    for (final id in ['s2-pollo', 's3-tuzona', 's5-eleccion', 'j1-despierta', 'j2-despierta']) {
      final sc = ch.sceneIndex[id]!;
      expect(byScene[id], (sc.clock, sc.battery), reason: id);
    }
    // s8-faro no declara hora: se mantiene la de la última escena que la puso.
    expect(byScene['s8-faro'], byScene['s5-eleccion']);
    e.choose(0);
    expect((e.clock, e.battery), ('6:40', 23));
    expect((e.state.clock, e.state.battery), ('6:40', 23));
  });

  test('pantalla de título: sin objetivo, sin indicador, con el texto del guion', () {
    final e = newEngine();
    Bot(e, pick: follow).run(until: (e) => e.scene.id == 's7-fin');
    expect(e.scene.titleCard, isTrue);
    expect(e.hud, isNull);
    expect(e.objective, isNull);
    expect(e.caption, e.text(e.scene.lines.first.text!));
    e.advance();
    expect(e.scene.id, 's7-capitulo1');
  });

  test('TuZona, A una tarjeta: solo la de `transfer.card` abre el formulario', () {
    final e = newEngine();
    Bot(e, pick: follow).run(until: (e) => e.awaits(AwaitKind.pay));
    final t = e.transfer!;
    expect(t.card, hasLength(16));
    expect(luhnValid(t.card!), isFalse);
    expect(t.cardError, isNotNull);
    e.tuzonaTransfer();
    e.tuzonaToCard();
    expect(e.tuzonaPage, TzPage.card);
    // Otro número: no pasa y el jugador sigue en el mismo campo, sin límite de intentos.
    for (var i = 0; i < 3; i++) {
      expect(e.tuzonaEnterCard('1111 2222 3333 4444'), isFalse);
      expect(e.tuzonaPage, TzPage.card);
    }
    expect(e.tuzonaEnterCard(t.card!.substring(0, 15)), isFalse);
    // Con o sin espacios, cuentan solo las cifras.
    expect(e.tuzonaEnterCard(' ${formatCard(t.card!)} '), isTrue);
    expect((e.tuzonaPage, e.tuzonaVia, e.tuzonaCard), (TzPage.form, TzPage.card, t.card));
    expect(e.awaits(AwaitKind.pay), isTrue, reason: 'Abrir el formulario no paga');
    // La flecha vuelve a la tarjeta y de ahí a Transferir.
    e.tuzonaBack();
    expect(e.tuzonaPage, TzPage.card);
    e.tuzonaBack();
    expect(e.tuzonaPage, TzPage.transfer);
  });

  test('TuZona, A un amigo: la lista `friends` y solo `to` abre el formulario', () {
    final e = newEngine();
    Bot(e, pick: follow).run(until: (e) => e.awaits(AwaitKind.pay));
    final t = e.transfer!;
    expect(t.friends, contains(t.to));
    e.tuzonaTransfer();
    e.tuzonaToFriend();
    expect(e.tuzonaPage, TzPage.friends);
    expect(e.tuzonaPickFriend('Otro'), isFalse);
    expect(e.tuzonaPage, TzPage.friends);
    expect(e.tuzonaPickFriend(t.to!), isTrue);
    expect((e.tuzonaPage, e.tuzonaVia, e.tuzonaCard), (TzPage.form, TzPage.friends, null));
    e.pay();
    expect(e.loading, isTrue);
    expect(e.tuzonaPage, TzPage.form);
  });

  test('TuZona: Atrás del sistema va al inicio y al reabrir vuelve a la misma pantalla', () {
    final e = newEngine();
    Bot(e, pick: follow).run(until: (e) => e.awaits(AwaitKind.pay));
    e.tuzonaTransfer();
    e.tuzonaToCard();
    e.goBack();
    expect(e.screenApp, 'home');
    e.openApp('tuzona');
    expect((e.screenApp, e.tuzonaPage), ('tuzona', TzPage.card));
  });

  test('pistas: la de la línea que espera y, con `pay`, la de la pantalla de TuZona', () {
    final e = newEngine();
    // Una línea sin `await` no tiene pista.
    Bot(e, pick: follow).run(until: (e) => e.phase == Phase.story && e.currentLine?.awaitSpec == null);
    expect(e.hint, isNull);
    Bot(e, pick: follow).run(until: (e) => e.awaits(AwaitKind.app));
    final l = e.currentLine!;
    expect(e.hint, e.text(l.hint!));
    Bot(e, pick: follow).run(until: (e) => e.awaits(AwaitKind.pay));
    final screens = e.currentLine!.hintScreens!;
    final keys = <String>{};
    void check(TzPage p) {
      expect(e.tuzonaPage, p);
      expect(e.hint, screens[p.name] == null ? null : e.text(screens[p.name]!));
      keys.add(e.hintKey);
    }

    check(TzPage.home);
    e.tuzonaTransfer();
    check(TzPage.transfer);
    e.tuzonaToCard();
    check(TzPage.card);
    e.tuzonaBack();
    e.tuzonaToFriend();
    check(TzPage.friends);
    e.tuzonaPickFriend(e.transfer!.to!);
    check(TzPage.form);
    // El contador se reinicia al cambiar de pantalla: cada pantalla tiene su clave.
    expect(keys, hasLength(5));
    // Fuera de TuZona no hay pista por pantalla.
    e.goBack();
    expect(e.hint, isNull);
    // Tras ACEPTAR, la ruedita: no hay nada que esperar, no hay pista.
    e.openApp('tuzona');
    e.pay();
    expect(e.hint, isNull);
  });

  test('los mensajes se quedan entre escenas y saltos', () {
    final e = newEngine();
    Bot(e, pick: ignore).run(until: (e) => e.scene.id == 'j1-despierta' && e.banner != null);
    // El aviso del grupo (E2) quedó en su chat de TeVeoTodus, con quién lo escribió.
    final grupo = e.conversations('teveotodus').firstWhere((c) => c.name == 'Grupo del barrio');
    expect(grupo.messages.last.sender, isNotNull);
    expect(
      e.conversationPreview(grupo),
      '${grupo.messages.last.sender}: ¿Alguien sabe si el de la esquina tiene dinero?',
    );
    // La conversación con el número desconocido sigue en TeVeoTodus.
    final unknown = e.conversations('teveotodus').firstWhere((c) => c.contact == 'unknown');
    expect(unknown.messages.first.text, 'Despierta, Ana.');
    expect(e.conversationTitle(unknown), 'Número desconocido');
    // Tres meses después, Faro escribe en la misma conversación de Susurro.
    expect(e.banner!.chatKey, e.conversations('susurro').single.key);
    e.tapBanner();
    expect((e.screenApp, e.openChatKey), ('susurro', e.conversations('susurro').single.key));
    final texts = e.conversations('susurro').single.messages.map((m) => m.text).toList();
    expect(
      texts,
      containsAllInOrder([
        'Si un desconocido te pide cambiar de app, desconfía.',
        'Tu dinero está ahí.',
        'Te vas a casa. Ya lo mirarás otro día.',
        '¿Notas algo en tu dinero? ¿Alcanza para más?',
      ]),
    );
    expect(texts.where((t) => t == '¿Pero es tuyo si no lo puedes sacar?'), hasLength(1));
  });

  test('instalar Susurro desde Apklisto', () {
    final e = newEngine();
    Bot(e, pick: follow).run(until: (e) => e.awaits(AwaitKind.app) && e.awaitedApp == 'apklisto');
    expect(e.installedApps, ['teveotodus', 'tuzona', 'apklisto', 'settings', 'notes']);
    // Desde TeVeoTodus no se puede instalar nada: hay que ir a Apklisto.
    expect(e.install('susurro'), isFalse);
    e.goBack();
    e.openApp('apklisto');
    expect(e.awaits(AwaitKind.install), isTrue);
    expect(e.install('teveotodus'), isFalse);
    expect(e.install('susurro'), isTrue);
    expect(e.installing, 'susurro');
    expect(e.installedApps.last, isNot('susurro'), reason: 'Todavía se está descargando');
    expect(e.install('susurro'), isFalse, reason: 'Una sola descarga a la vez');
    e.installDone();
    expect(e.installing, isNull);
    expect(e.installedApps.last, 'susurro');
    // Abrir (en Apklisto) vale como tocar el icono.
    expect(e.awaitedApp, 'susurro');
    e.openApp('susurro');
    expect((e.screenApp, e.openChatKey), ('susurro', null));
    expect(e.conversations('susurro'), isEmpty);
    expect(e.awaits(AwaitKind.alias), isTrue);
    expect(e.confirmAlias('faro'), isTrue);
    final c = e.conversations('susurro').single;
    expect(e.openChatKey, c.key);
    expect(e.conversationTitle(c), ''); // Sin nombre hasta que habla Faro.
    expect(e.text(e.currentLine!.text!), 'Susurro no pidió tu número.');
  });

  test('Atrás: de la conversación a la lista, de la lista al inicio, sin avanzar la historia', () {
    final e = newEngine();
    Bot(e, pick: follow).run(until: (e) => e.scene.id == 's1-telefono');
    // En la pantalla de bloqueo no hay Atrás.
    expect(e.canGoBack, isFalse);
    e.goBack();
    expect(e.screenApp, 'lockscreen');

    Bot(e, pick: follow).run(until: (e) => e.currentLine?.id == 'l4');
    expect((e.screenApp, e.waitsForTap), ('teveotodus', true));
    final chat = e.openChatKey;
    expect(chat, isNotNull);
    // Primero, a la lista de chats de la misma app.
    e.goBack();
    expect((e.screenApp, e.openChatKey), ('teveotodus', null));
    expect(e.waitsForTap, isFalse);
    e.advance();
    expect(e.currentLine!.id, 'l4');
    // Desde la lista, al inicio.
    e.goBack();
    expect(e.screenApp, 'home');
    expect(e.waitsForTap, isFalse);
    e.advance();
    e.advance();
    expect(e.currentLine!.id, 'l4');
    // Desde la lista, tocar la conversación de la historia la retoma.
    e.openApp('teveotodus');
    e.goBack();
    e.openChat(chat!);
    expect(e.waitsForTap, isTrue);
    e.goBack();
    e.goBack();
    expect(e.screenApp, 'home');

    // Mirar otra app no hace nada.
    e.openApp('tuzona');
    expect(e.screenApp, 'tuzona');
    e.advance();
    e.pay();
    expect(e.currentLine!.id, 'l4');
    // Una app no instalada no se abre.
    e.goBack();
    e.openApp('susurro');
    expect(e.screenApp, 'home');

    // Abrir TeVeoTodus para mirar muestra la lista; su icono, como es la app de la historia,
    // la reabre en la conversación donde estaba.
    e.openApp('teveotodus');
    expect(e.openChatKey, chat);
    e.goBack();
    expect((e.screenApp, e.openChatKey), ('teveotodus', null));
    expect(e.choices, isNull);
    e.goBack();
    e.openApp('teveotodus');
    e.advance();
    expect(e.choices, isNotNull);
    e.goBack();
    expect(e.choices, isNull);
    e.choose(0);
    expect(e.currentLine!.id, 'c1');
    e.openApp('teveotodus');
    e.choose(2); // No contestar

    Bot(e, pick: follow).run(until: (e) => e.awaitedApp == 'apklisto');
    // Atrás se resalta mientras el guion espera otra app: primero a la lista, después al inicio.
    expect(e.openChatKey, isNotNull);
    expect(e.suggestsBack, isTrue);
    final line = e.currentLine!.id;
    e.goBack();
    expect((e.screenApp, e.openChatKey), ('teveotodus', null));
    expect(e.suggestsBack, isTrue);
    e.goBack();
    expect(e.screenApp, 'home');
    expect(e.suggestsBack, isFalse);
    expect(e.currentLine!.id, line);
    e.openApp('apklisto');
    expect(e.awaits(AwaitKind.install), isTrue);
  });

  test('un chat de ambiente se abre en solo lectura', () {
    final e = newEngine();
    Bot(e, pick: follow).run(until: (e) => e.currentLine?.id == 'l4' && e.scene.id == 's1-telefono');
    e.goBack();
    e.goBack();
    final familia = e.conversations('teveotodus').firstWhere((c) => c.name == 'Tía Carmen');
    e.openApp('apklisto'); // Mirar: Apklisto no es la app que espera el guion.
    e.goBack();
    e.openApp('settings');
    e.goBack();
    e.openApp('teveotodus');
    e.openChat(familia.key);
    expect(e.openChatKey, familia.key);
    expect(e.conversationPreview(familia), 'Avísame cuando tengas corriente.');
    expect(e.waitsForTap, isFalse);
    expect(e.currentLine!.id, 'l4');
  });

  test('una línea con `from` es un globo en el chat de `from`, no un aviso', () {
    final e = newEngine();
    // Las líneas con `notify` y `from` del capítulo, en orden.
    final fromLines = [
      for (final sc in ch.scenes)
        for (final l in sc.lines)
          if (l.from != null) l,
    ];
    expect(fromLines, isNotEmpty);
    // Se juega entero siguiendo la luz: los mensajes se quedan en su chat. Solo las líneas que se
    // mostraron (con una decisión, la rama que no se elige no llega al chat).
    final bot = Bot(e, pick: follow)..run();
    final shown = fromLines.where((l) => bot.texts.contains(e.text(l.text!))).toList();
    expect(shown, isNotEmpty);
    for (final l in shown) {
      final conv = state(e).chats.firstWhere((c) => c.name == l.from);
      final m = conv.messages.firstWhere((m) => m.text == e.text(l.text!));
      expect(m.isSystem, isFalse, reason: '${l.from}: no es un aviso del sistema');
      // Recibido salvo que escriba el jugador (entonces, enviado).
      expect(m.received, l.speaker != 'player');
      expect(m.speaker == 'player', l.speaker == 'player');
      expect(m.sender, l.sender);
      // Icono de grupo solo si alguien firma dentro (`sender`).
      if (l.sender != null) expect(conv.isGroup, isTrue, reason: l.from);
      // Lo recibido se guarda como recibido.
      expect(ChatMessage.fromJson(m.toJson()).received, m.received);
    }
    // Un chat con una persona (sin `sender`) no es un grupo.
    final privados = shown.where((l) => l.sender == null).map((l) => l.from).toSet();
    for (final name in privados) {
      final conv = state(e).chats.firstWhere((c) => c.name == name);
      expect(conv.isGroup, isFalse, reason: name);
    }
    // La narración (`system` sin `from`) sigue siendo un aviso.
    final narr = [
      for (final c in e.conversations('teveotodus'))
        for (final m in c.messages)
          if (m.speaker == 'system' && !m.received) m,
    ];
    expect(narr.every((m) => m.isSystem), isTrue);
  });

  test('la pantalla de cierre se retoma con el texto del guion', () {
    final saves = <GameState>[];
    final e = newEngine(saves: saves);
    Bot(e, pick: follow).run();
    final restored = GameState.fromJson(saves.last.toJson(), ch)!;
    final e2 = StoryEngine(chapter: ch, state: restored)..start();
    expect(e2.phase, Phase.ended);
    expect(e2.scene.id, 's7-capitulo1');
    expect(e2.endText, e2.text(ch.sceneIndex['s7-capitulo1']!.lines.last.text!));
  });

  test('un banner sin await solo se cierra al tocarlo', () {
    final e = newEngine();
    Bot(e, pick: follow).run(until: (e) => e.scene.id == 's2-una-hora' && e.banner != null);
    expect(e.banner!.sender, 'Grupo del barrio');
    expect(e.banner!.opensApp, isFalse);
    final line = e.currentLine!.id;
    e.tapBanner();
    expect(e.banner, isNull);
    expect(e.scene.id, 's2-una-hora');
    expect(e.currentLine!.id, line, reason: 'Cerrar el banner no avanza');
    e.advance();
    expect(e.currentLine?.id, isNot(line));
  });

  test('el alias de Susurro no acepta otro texto', () {
    final e = newEngine();
    Bot(e, pick: follow).run(until: (e) => e.awaits(AwaitKind.alias));
    expect(e.confirmAlias('otro'), isFalse);
    expect(e.awaits(AwaitKind.alias), isTrue);
    expect(e.confirmAlias('faro'), isTrue);
  });

  test('al cerrar y volver a abrir se retoma en la misma escena y el mismo salto', () {
    final saves = <GameState>[];
    final e = newEngine(saves: saves);
    Bot(e, pick: ignore).run(until: (e) => e.scene.id == 'j1-tuzona' && e.awaits(AwaitKind.pay));
    final json = saves.last.toJson();

    final restored = GameState.fromJson(json, ch)!;
    final e2 = StoryEngine(chapter: ch, state: restored)..start();
    expect(e2.scene.id, 'j1-tuzona');
    expect(e2.salto, 1);
    expect(e2.state.momentId, '2026-06');
    expect(e2.state.name, 'Ana');
    expect(e2.state.seen, contains('s1-telefono'));
    // Las apps instaladas y las conversaciones también se guardan.
    expect(e2.installedApps, contains('susurro'));
    expect(e2.conversations('susurro').single.messages.first.text, 'Susurro no pidió tu número.');
  });

  test('un guion con un goto roto no carga', () {
    const bad = '''
chapter: 9
id: roto
title: Roto
scenes:
  - id: a
    kind: phone
    app: susurro
    lines:
      - id: l1
        speaker: guide
        text: Hola
        goto: nada
''';
    expect(() => parseChapter(bad, speakers: {'guide'}), throwsA(isA<ContentException>()));
  });
}

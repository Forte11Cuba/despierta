// Capítulo 1 en el motor: herencia del Prólogo, Naranjita (instalar, recibir, confirmar), la copia
// de Apklisto en sus tres ramas, copiar/pegar/enviar, minijuegos y los tres meses.

import 'dart:io';

import 'package:despierta/bitcoin_apps/naranjita/wallet/naranjita_wallet.dart';
import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/minigames/auction/auction_game.dart';
import 'package:flutter_test/flutter_test.dart';

import 'prologue_test.dart' show Bot, follow, loadPrologue;
import '../fixtures/sites.dart';

Chapter loadChapter1() {
  final characters = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
  return parseChapter(
    File('assets/content/chapters/01-melting-money/script.yaml').readAsStringSync(),
    speakers: characters.keys.toSet(),
    folder: '01-melting-money',
    sites: contentSites,
  );
}

final _names = {
  for (final e in parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync()).entries)
    e.key: e.value,
};

/// Qué hace el jugador con Naranjita Max.
enum CopyPlan {
  /// No la toca.
  ignore,

  /// La instala y la abre: desvío s6-copia.
  open,

  /// La instala y no la abre; instala la buena después.
  installOnly,

  /// La instala, toca su icono cuando ya no se espera instalar la buena (no hay desvío).
  installThenTapLate,

  /// La instala y la desinstala por su cuenta antes de instalar la buena (copia = 2).
  uninstallFirst,
}

/// Estado como lo deja el Prólogo al terminar, con el mes dado.
GameState prologueEnd(Chapter prologue, int salto) {
  final s = GameState.start(prologue)
    ..vars['salto'] = salto
    ..name = 'Ana'
    ..gender = Gender.f
    ..ended = true;
  s.phone.installedExtra.add('susurro');
  return s;
}

StoryEngine chapter1Engine({int salto = 0, Gender gender = Gender.f}) {
  final prologue = loadPrologue();
  final prev = prologueEnd(prologue, salto)..gender = gender;
  final ch1 = loadChapter1();
  return StoryEngine(chapter: ch1, state: GameState.continueFrom(prev, prologue, ch1), characterNames: _names)..start();
}

/// Juega el capítulo 1 entero. Devuelve los textos que se vieron.
class Ch1Driver {
  Ch1Driver(this.e, {this.plan = CopyPlan.ignore, this.pickRight = true});

  final StoryEngine e;
  final CopyPlan plan;
  final bool pickRight;
  final texts = <String>[];
  final objectives = <String?>[];
  final scenes = <String>[];

  /// Líneas con texto que se vieron (`escena/línea`).
  final lines = <String>{};
  bool _copyHandled = false;

  void _log() {
    if (scenes.isEmpty || scenes.last != e.scene.id) scenes.add(e.scene.id);
    final l = e.currentLine;
    if (e.phase == Phase.story && l?.text != null) {
      lines.add('${e.scene.id}/${l!.id}');
      final t = e.text(l.text!);
      if (texts.isEmpty || texts.last != t) texts.add(t);
    }
    final o = e.objective;
    if (e.phase == Phase.story && (objectives.isEmpty || objectives.last != o)) objectives.add(o);
  }

  void run({int maxSteps = 3000}) {
    for (var i = 0; i < maxSteps; i++) {
      _log();
      if (e.phase == Phase.ended) return;
      step();
    }
    fail('Atasco en ${e.scene.id}/${e.currentLine?.id} (await ${e.pendingAwait?.kind})');
  }

  void step() {
    if (e.installing != null) {
      e.installDone();
      return;
    }
    if (e.minigame != null) {
      e.completeMinigame();
      return;
    }
    if (e.banner?.opensApp == true && e.awaits(AwaitKind.notification)) {
      e.tapBanner();
      return;
    }
    final c = e.choices;
    if (c != null) {
      // La correcta de cada pregunta de Faro es la que no empieza por las incorrectas conocidas;
      // basta con elegir la última o la primera según el plan.
      e.choose(pickRight ? c.length - 1 : 0);
      return;
    }
    final a = e.pendingAwait;
    switch (a?.kind) {
      case AwaitKind.app:
        e.openApp(a!.value!);
        if (a.value == 'naranjita' && e.screenApp == 'naranjita' && e.naranjita?.welcomed == false) {
          e.naranjitaStart();
        }
      case AwaitKind.install:
        e.goBack();
        e.openApp('apklisto');
        if (!_copyHandled && plan != CopyPlan.ignore) {
          _copyHandled = true;
          expect(e.install('naranjita-max'), isTrue);
          e.installDone();
          expect(e.isInstalled('naranjita-max'), isTrue);
          if (plan == CopyPlan.open) {
            e.openApp('naranjita-max');
            expect(e.inDetour, isTrue, reason: 'Abrirla mientras se espera la buena lanza el desvío');
          }
          if (plan == CopyPlan.uninstallFirst) {
            expect(e.uninstall('naranjita-max'), isTrue);
            // Una copia desinstalada no vuelve a salir ni se puede reinstalar (script.md §2.1).
            final item = e.storeItems.firstWhere((i) => i.app == 'naranjita');
            expect(e.copyOffered(item, item.copies.single), isFalse);
            e.openApp('apklisto');
            expect(e.install('naranjita-max'), isFalse);
          }
          return;
        }
        expect(e.install(a!.value!), isTrue);
        e.installDone();
        if (plan == CopyPlan.installThenTapLate && e.isInstalled('naranjita-max')) {
          e.goBack();
          e.openApp('naranjita-max');
          expect(e.inDetour, isFalse, reason: 'Ya no se espera instalar la buena: sin desvío');
          e.goBack();
        }
      case AwaitKind.uninstall:
        e.goBack();
        expect(e.uninstall(a!.value!), isTrue);
      case AwaitKind.copyAddress:
        e.goBack();
        e.openApp('naranjita');
        expect(e.naranjita!.address, isNotNull);
        e.copyAddress();
      case AwaitKind.paste:
        e.goBack();
        e.goBack();
        e.openApp('susurro');
        e.openChat(e.pasteChat!);
        expect(e.canPaste, isTrue);
        e.paste();
        expect(e.composer, e.clipboard);
      case AwaitKind.send:
        expect(e.canSend, isTrue);
        e.send();
      case AwaitKind.barter:
        playBarterStep(e);
      default:
        expect(e.waitsForTap, isTrue, reason: 'Atasco en ${e.scene.id}/${e.currentLine?.id}');
        e.advance();
    }
  }
}

/// Un paso del trueque en el teléfono (script.md §12.3.1) por el camino bueno: lámpara → Rolando,
/// seis huevos → Mayra, café → Yunior. Cada llamada hace una sola acción, como un toque.
void playBarterStep(StoryEngine e) {
  final b = e.barter!;
  if (b.handover != null) {
    e.barterHandoverDone();
    return;
  }
  const path = [('rolando', 'lampara', 1), ('mayra', 'huevos', 6), ('yunior', 'cafe', 1)];
  final next = path.firstWhere((p) => !b.traded(p.$1));
  final n = b.neighbor(next.$1);
  if (e.screenApp != b.spec.app) {
    if (e.screenApp != 'home') {
      e.goBack();
    } else {
      e.openApp(b.spec.app!);
    }
    return;
  }
  if (e.barterNeighborIn(e.conversation(e.openChatKey))?.id != n.id) {
    expect(e.openPrivate(e.barterName(n)), isTrue);
    return;
  }
  e.barterOffer(n.id, next.$2, next.$3);
}

void main() {
  test('el capítulo 1 se carga y sus minijuegos y desvíos son válidos', () {
    final ch = loadChapter1();
    expect(ch.number, 1);
    expect(ch.inherit, ['salto']);
    expect(ch.naranjitaVersion, '1.0');
    expect(ch.minigames.keys, containsAll(['barter', 'press']));
    expect(ch.minigames['press'], isA<AuctionSpec>(), reason: 'type: auction sustituye a press');
    expect(ch.phone.copy('naranjita-max'), isNotNull);
    expect(ch.sceneIndex['s4-imprenta']!.image, '00-prologue/IMG-010');
  });

  test('Faro no sabe del pollo: en s3-faro, el pollo lo nombra primero el jugador', () {
    final ch = loadChapter1();
    final lines = ch.sceneIndex['s3-faro']!.lines.where((l) => l.text != null).toList();
    final first = lines.indexWhere((l) => l.text!.resolve(Gender.n).toLowerCase().contains('pollo'));
    expect(first, greaterThanOrEqualTo(0));
    expect(lines[first].speaker, 'player');
    for (final l in lines.take(first)) {
      expect(l.speaker == 'guide' && l.text!.resolve(Gender.n).contains('pollo'), isFalse);
    }
  });

  test('la P5 (la última pregunta de Faro, en Naranjita) llega como aviso de Susurro', () {
    final ch = loadChapter1();
    final scene = ch.scenes.lastWhere((s) => s.lines.any((l) => l.choices != null));
    final i = scene.lines.lastIndexWhere((l) => l.choices != null);
    final question = scene.lines[i - 1];
    expect(question.speaker, 'guide');
    expect(question.notify, 'susurro');
    expect(question.awaitSpec?.kind, AwaitKind.notification);
  });

  for (final plan in CopyPlan.values) {
    test('recorrido completo, copia: ${plan.name}', () {
      final e = chapter1Engine();
      final d = Ch1Driver(e, plan: plan)..run();
      expect(e.phase, Phase.ended);
      final w = e.naranjita!;
      expect(w.balance, 21000);
      expect(w.movements.single.confirmed, isTrue);
      expect(isGameAddress(w.address!), isTrue);
      expect(w.address, deriveRegtestAddress(w.mnemonic!));
      expect(e.isInstalled('naranjita'), isTrue);
      expect(e.isInstalled('naranjita-max'), isFalse, reason: 'Nunca queda instalada');
      // Desde el 9 dic 2026 el jugador siempre le cuenta la copia a Faro, aunque no la instale.
      expect(e.state.vars['copia'], 3, reason: '3 = contada a Faro');
      expect(d.scenes.contains('s6-copia'), plan == CopyPlan.open);
      // Cada rama de la copia dice lo suyo a Faro: 0 la vio, 1 la instaló, 2 la quitó, 3 desvío.
      final told = switch (plan) {
        CopyPlan.ignore => ['k3a'],
        CopyPlan.installOnly || CopyPlan.installThenTapLate => ['k3', 'k6'],
        CopyPlan.uninstallFirst => ['k3b', 'k3c'],
        CopyPlan.open => <String>[],
      };
      for (final id in told) {
        expect(d.lines.any((l) => l.endsWith('/$id')), isTrue, reason: '${plan.name}: falta $id');
      }
      if (plan == CopyPlan.open) expect(d.lines.any((l) => l.endsWith('/l6b')), isTrue);
      // Tras desinstalarla, la copia ya no sale en Apklisto.
      if (plan != CopyPlan.ignore) {
        final item = e.chapter.phone.store.firstWhere((i) => i.app == 'naranjita');
        expect(e.copyOffered(item, item.copies.single), isFalse);
      }
      // La dirección se envió a Faro como mensaje del jugador.
      final faro = e.conversations('susurro').firstWhere((c) => c.contact == 'guide');
      expect(faro.messages.any((m) => m.speaker == 'player' && m.text == w.address), isTrue);
      // La semilla no se nombra ni se muestra.
      for (final t in d.texts) {
        expect(t.toLowerCase(), isNot(contains('semilla')));
        expect(t.toLowerCase(), isNot(contains('12 palabras')));
        // Ninguna pareja seguida de palabras de la semilla (una palabra suelta puede ser español: "digital").
        final words = w.mnemonic!.split(' ');
        for (var i = 0; i + 1 < words.length; i++) {
          expect(t, isNot(contains('${words[i]} ${words[i + 1]}')), reason: 'La semilla no sale en pantalla');
        }
      }
      // Nada se queda esperando: el capítulo termina con el objetivo oculto.
      expect(d.objectives.last, isNull);
    });
  }

  test('marzo, junio y septiembre: el indicador y las frases del mes', () {
    final lines = <int, List<String>>{};
    for (final salto in [0, 1, 2]) {
      final e = chapter1Engine(salto: salto);
      expect(e.salto, salto, reason: 'salto se hereda del Prólogo');
      final d = Ch1Driver(e)..run();
      lines[salto] = d.texts;
      expect(e.moment?.rate, [515, 590, 730][salto]);
    }
    expect(lines[0]!.any((t) => t.contains('Tardaste en venir')), isFalse);
    expect(lines[1]!.any((t) => t.contains('Tardaste en venir')), isTrue);
    expect(lines[2]!.any((t) => t.contains('Seis meses')), isTrue);
  });

  test('sin herencia (capítulo suelto) usa el state del guion', () {
    final ch1 = loadChapter1();
    final e = StoryEngine(chapter: ch1, characterNames: _names)..start();
    expect(e.salto, 0);
    expect(e.installedApps, containsAll(['teveotodus', 'tuzona', 'apklisto', 'settings', 'susurro']));
    Ch1Driver(e).run();
    expect(e.phase, Phase.ended);
  });

  test('el Prólogo entero y después el capítulo 1: hereda nombre, apps, chats y mes', () {
    final prologue = loadPrologue();
    final e0 = StoryEngine(chapter: prologue, characterNames: _names)..start();
    Bot(e0, pick: follow).run();
    expect(e0.phase, Phase.ended);
    final ch1 = loadChapter1();
    final s1 = GameState.continueFrom(e0.state, prologue, ch1);
    final e1 = StoryEngine(chapter: ch1, state: s1, characterNames: _names)..start();
    expect(e1.state.name, e0.state.name);
    expect(e1.state.gender, e0.state.gender);
    expect(e1.salto, e0.salto);
    expect(e1.installedApps.take(e0.installedApps.length), e0.installedApps);
    final faro0 = e0.conversations('susurro').firstWhere((c) => c.contact == 'guide');
    final faro1 = e1.conversations('susurro').firstWhere((c) => c.contact == 'guide');
    expect(faro1.messages.length, greaterThanOrEqualTo(faro0.messages.length));
    expect(e1.objective, isNull);
    // Los chats de ambiente que ya existían no se duplican.
    final names = e1.conversations('teveotodus').map((c) => c.name).whereType<String>().toList();
    expect(names.toSet().length, names.length);
    Ch1Driver(e1).run();
    expect(e1.phase, Phase.ended);
  });

  test('Apklisto no ofrece Naranjita hasta que el guion lo pide; la copia sale hasta instalar la buena', () {
    final e = chapter1Engine();
    expect(e.storeItems, isEmpty);
    Ch1Driver(e).run();
    expect(e.storeItems, isNotEmpty);
    final item = e.chapter.phone.store.single;
    expect(e.copyOffered(item, item.copies.single), isFalse, reason: 'Ya está instalada la buena');
  });

  test('instalar: Descargando… e Instalando… antes de que la app aparezca', () {
    final e = chapter1Engine();
    final d = Ch1Driver(e);
    for (var i = 0; i < 2000 && !e.awaits(AwaitKind.install); i++) {
      d.step();
    }
    e.goBack();
    e.openApp('apklisto');
    expect(e.install('naranjita'), isTrue);
    expect(e.isInstalled('naranjita'), isFalse);
    expect(e.naranjita, isNull);
    e.installDone();
    expect(e.isInstalled('naranjita'), isTrue);
    expect(e.naranjita!.mnemonic!.split(' '), hasLength(12));
    // Un `install` que ya se cumplió pasa solo: no queda esperando.
    expect(e.awaits(AwaitKind.install), isFalse);
  });

  test('solo las copias se pueden desinstalar', () {
    final e = chapter1Engine();
    expect(e.canUninstall('susurro'), isFalse);
    expect(e.uninstall('tuzona'), isFalse);
  });

  test('el guardado conserva la wallet y la herencia', () {
    final e = chapter1Engine(salto: 2);
    Ch1Driver(e).run();
    final json = e.state.toJson();
    final back = GameState.fromJson(json, e.chapter)!;
    expect(back.naranjita!.mnemonic, e.naranjita!.mnemonic);
    expect(back.naranjita!.balance, 21000);
    expect(back.inherited, {'salto': 2});
    expect(back.vars['salto'], 2);
  });
}

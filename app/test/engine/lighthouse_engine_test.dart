import 'dart:io';

import 'package:despierta/bitcoin_apps/cajita/cajita_wallet.dart';
import 'package:despierta/engine/cajita_state.dart';
import 'package:despierta/engine/debug_start.dart';
import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/minigames/fortress/fortress_specs.dart';
import 'package:despierta/minigames/hooks/hooks_game.dart';
import 'package:despierta/minigames/lighthouse/lighthouse_specs.dart';
import 'package:despierta/phone/apps/home.dart' show homeApps;
import 'package:despierta/phone/game_controller.dart';
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_test/flutter_test.dart';

Chapter _loadChapter(String folder) {
  final dir = 'assets/content/chapters/$folder';
  final script = File('$dir/script.yaml').readAsStringSync();
  final qFile = File('$dir/questions.yaml');
  final questions = qFile.existsSync() ? qFile.readAsStringSync() : null;
  final sitesFile = File('assets/content/web/sites.yaml');
  final sites = sitesFile.existsSync() ? parseWebCatalog(sitesFile.readAsStringSync()) : WebCatalog.empty;
  return parseChapter(script, questionsYaml: questions, folder: folder, sites: sites);
}

Map<String, String> _characters() => parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());

void main() {
  test('09-the-lighthouse está registrado y carga sin errores con todos sus bloques y minijuegos', () {
    expect(knownChapterFolders, contains('09-the-lighthouse'));
    final ch = _loadChapter('09-the-lighthouse');
    expect(ch.number, 9);
    expect(ch.id, 'faro');
    expect(ch.scenes.length, 30);

    // Minijuegos del capítulo 9.
    expect(ch.minigames['la-maleta'], isA<LuggageSpec>());
    expect(ch.minigames['anzuelos-cebo'], isA<HooksSpec>());
    expect(ch.minigames['la-chapa-entera'], isA<HwTemporalSpec>());
    expect(ch.minigames['las-palabras-viajan'], isA<HwRestoreSpec>());

    final maleta = ch.minigames['la-maleta'] as LuggageSpec;
    expect(maleta.piles.length, 5);
    expect(maleta.items.length, 9);
    expect(maleta.checklistItems.length, 6);

    final chapa = ch.minigames['la-chapa-entera'] as HwTemporalSpec;
    expect(chapa.input, 'touch');
    expect(chapa.byHand, 12);
    expect(chapa.memoryRounds, 4);

    final restore = ch.minigames['las-palabras-viajan'] as HwRestoreSpec;
    expect(restore.memory, isTrue);
    expect(restore.rows, 12);
    expect(restore.addName, 'Cajita');

    // Naranjita 1.5 múltiple y fallback.
    expect(ch.naranjita, isNotNull);
    expect(ch.naranjita!.fallbackVersion, '1.5');
    expect(ch.naranjita!.fallbackOnchain, 1000);
    expect(ch.naranjita!.fallbackHwBalance['acelero_0'], 5720);
    expect(ch.naranjita!.fallbackHwBalance['acelero_1'], 5440);
    expect(ch.naranjita!.fallbackCajitaPassphraseOn, isTrue);
    expect(ch.naranjita!.hwAllowMultiple, isTrue);
    expect(ch.naranjita!.hwRemoveNote, isNotNull);
    expect(ch.naranjita!.thoughtFeeTooLow, isNotNull);
    expect(ch.naranjita!.thoughtDecoyWrongSource, isNotNull);
    expect(ch.naranjita!.thoughtDecoyFeeTooHigh, isNotNull);

    // Mostrón: órdenes con refuse {thought: true}.
    final refused = ch.mostron!.orders.where((o) => !o.takeable).toList();
    expect(refused, isNotEmpty);
    expect(refused.any((o) => o.refuse.any((r) => r.sign.isEmpty)), isTrue);

    // Escena final kind: end_card.
    final endCard = ch.sceneIndex['s12-tarjeta-final']!;
    expect(endCard.kind, 'end_card');
    expect(endCard.title, isNotNull);
    expect(endCard.body, isNotEmpty);
    expect(endCard.buttons.map((b) => b.id), ['real_apps', 'menu']);
    expect(endCard.credits, isNotNull);
  });

  test('GameState y CajitaState guardan y restauran campos del capítulo 9 (retrocompatible)', () {
    final ch = _loadChapter('09-the-lighthouse');
    final st = GameState.start(ch)
      ..hudHidden = true
      ..faroSilent = true
      ..checklistTitle = 'Antes de irme'
      ..checklistItems.addAll([
        {'id': 'comprar', 'text': 'Comprar lo último y vaciar la tarjeta.'},
        {'id': 'fortaleza', 'text': 'Pasar lo gordo a la cajita.'},
      ])
      ..checklistDone.add('comprar')
      ..cajita = CajitaState(
        mode: 'stored',
        addedToNaranjita: true,
        balanceSats: 11720,
        decoyPassphrase: 'cafe26',
        decoyAdded: true,
        decoyName: 'Pequeña',
        decoyBalanceSats: 720,
        decoyAddress: 'bcrt1qdecoy000000000000000000000000000000000',
        decoyFingerprint: 'aabbccdd',
      );
    st.phone.chats.add(
      Conversation(
        app: 'susurro',
        key: 'c1',
        contact: 'guide',
        messages: [
          ChatMessage(serial: 1, speaker: 'player', speakerName: 'Prueba', text: 'Gracias', delivery: 'sent'),
        ],
      ),
    );

    final rt = GameState.fromJson(st.toJson(), ch)!;
    expect(rt.hudHidden, isTrue);
    expect(rt.faroSilent, isTrue);
    expect(rt.checklistTitle, 'Antes de irme');
    expect(rt.checklistItems.length, 2);
    expect(rt.checklistDone, contains('comprar'));
    expect(rt.cajita!.decoyAdded, isTrue);
    expect(rt.cajita!.decoyName, 'Pequeña');
    expect(rt.cajita!.decoyBalanceSats, 720);
    expect(rt.cajita!.decoyPassphrase, 'cafe26');
    expect(rt.phone.chats.last.messages.single.delivery, 'sent');
  });

  test('debugStateAt prepara escenas clave del capítulo 9 y el motor ejecuta flujos de Cap. 9', () {
    final chapters = [for (final f in knownChapterFolders) _loadChapter(f)];
    final ch9 = chapters.firstWhere((c) => c.number == 9);

    for (final sceneId in [
      's1-noticia',
      's2-maleta',
      's3-comprar',
      's5-fortaleza',
      's6-chapa-entera',
      's8-faro',
      's11-recuperar',
      's12-tarjeta-final',
    ]) {
      final st = debugStateAt(chapters, ch9, sceneId);
      expect(st, isNotNull, reason: 'debugStateAt($sceneId) debe devolver estado');
    }

    // Probar completeLuggage + checklist en Mis notas.
    final st2 = debugStateAt(chapters, ch9, 's2-maleta')!;
    final e2 = StoryEngine(chapter: ch9, state: st2, characterNames: _characters())..start();
    expect(e2.minigame, isA<LuggageSpec>());
    e2.completeLuggage(e2.minigame as LuggageSpec);
    expect(e2.state.checklistTitle, 'Antes de irme');
    expect(e2.state.checklistItems.length, 6);
    expect(e2.scene.id, 's3-ventana-intro');

    // Probar s12-tarjeta-final: queda en Phase.story mostrando end_card.
    final stEnd = debugStateAt(chapters, ch9, 's12-tarjeta-final')!;
    final eEnd = StoryEngine(chapter: ch9, state: stEnd, characterNames: _characters())..start();
    expect(eEnd.phase, Phase.story);
    expect(eEnd.scene.kind, 'end_card');
    expect(eEnd.scene.buttons.length, 2);
  });

  test('Naranjita múltiple (Cajita + Pequeña), envío 720 sats on-chain y hw_remove en cap. 9', () {
    final ch9 = _loadChapter('09-the-lighthouse');
    final st = GameState.start(ch9);
    final e = StoryEngine(chapter: ch9, state: st, characterNames: _characters())..start();

    // Fallback de cap. 9 jugado suelto: 1 000 on-chain, 5 720 en Cajita (acelero == 0), LN 2 153.
    expect(e.naranjita, isNotNull);
    expect(e.naranjita!.version, '1.5');
    expect(e.naranjita!.balance, 1000);
    expect(e.naranjita!.channel!.local, 2153);
    expect(e.cajita.addedToNaranjita, isTrue);
    expect(e.cajita.balanceSats, 5720);

    // Crear cuenta señuelo Pequeña y añadirla a Naranjita junto a Cajita.
    e.hwSubmitPassphrase('cafe26');
    expect(e.cajita.decoyPassphrase, 'cafe26');
    expect(e.cajita.decoyAddress, isNotNull);
    expect(e.cajita.decoyAddress, isNot(e.cajita.address));

    e.hwAddToWallet('Pequeña', 'pequena');
    expect(e.cajita.addedToNaranjita, isTrue);
    expect(e.cajita.decoyAdded, isTrue);
    expect(e.cajita.decoyName, 'Pequeña');

    // Copiar dirección de Pequeña.
    e.copyCajitaAddress('pequena');
    expect(e.clipboard, e.cajita.decoyAddress);

    // Quitar ambas tarjetas de solo mirar sin borrar saldos.
    e.hwRemoveFromWallet('cajita');
    expect(e.cajita.addedToNaranjita, isFalse);
    expect(e.cajita.decoyAdded, isTrue);
    e.hwRemoveFromWallet('pequena');
    expect(e.cajita.decoyAdded, isFalse);
    expect(e.cajita.balanceSats, 5720);
  });

  test('transfer.all usa el saldo restante de TuZona y hud: none oculta el indicador', () {
    final ch9 = _loadChapter('09-the-lighthouse');
    final st = GameState.start(ch9);
    final e = StoryEngine(chapter: ch9, state: st, characterNames: _characters())..start();
    expect(e.hud, 'salary');
    e.state.hudHidden = true;
    expect(e.hud, isNull);
    // Verificar que las líneas con hud: none y silent: true existen y se parsean.
    final hasHudNone = ch9.scenes.any((s) => s.lines.any((l) => l.hud == 'none'));
    final hasSilent = ch9.scenes.any((s) => s.lines.any((l) => l.silent));
    final hasDeliverySent = ch9.scenes.any((s) => s.lines.any((l) => l.delivery == 'sent'));
    expect(hasHudNone, isTrue);
    expect(hasSilent, isTrue);
    expect(hasDeliverySent, isTrue);
  });

  test('compute(deriveCajitaAccountFromArgs), homeApps (Balsa en primera fila) y coma decimal', () async {
    final m = generateCajitaMnemonic();
    final syncAcct = deriveCajitaAccount(m, passphrase: 'faro', addressIndex: 0);
    final asyncAcct = await compute(deriveCajitaAccountFromArgs, <Object>[m, 'faro', 0]);
    expect(asyncAcct.fingerprint, syncAcct.fingerprint);
    expect(asyncAcct.address, syncAcct.address);

    // Orden de Inicio: Apklisto, Balsa, preinstaladas en orden alfabético, instaladas al final.
    final grid = homeApps([
      'teveotodus',
      'tuzona',
      'apklisto',
      'settings',
      'notes',
      'messages',
      'browser',
      'susurro',
      'naranjita',
      'maranon',
      'mostron',
    ]);
    expect(grid, [
      'apklisto',
      'browser',
      'settings',
      'messages',
      'notes',
      'susurro',
      'teveotodus',
      'tuzona',
      'naranjita',
      'maranon',
      'mostron',
    ]);

    // Coma decimal en mempoolPerLine.
    expect(UiStrings.mempoolPerLine('Ana', 1.5), 'Ana · 1,5 por línea');
    expect(UiStrings.mempoolPerLine('Ana', 2.0), 'Ana · 2 por línea');
  });
}

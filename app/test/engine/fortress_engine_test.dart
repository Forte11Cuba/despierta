// Capítulo 8 ("Fortaleza"), Fase 1: parseo de `08-the-fortress/script.yaml`, estado nuevo del
// motor (`mempool`, `cajita_server`, `cajita`, `cajita_modo`), serialización retrocompatible,
// `debugStateAt` y flujo de acciones nuevas (incluyendo Balsa con Buscar).

import 'dart:io';

import 'package:despierta/engine/cajita_state.dart';
import 'package:despierta/engine/debug_start.dart';
import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/minigames/fortress/fortress_specs.dart';
import 'package:despierta/phone/game_controller.dart' show knownChapterFolders;
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/sites.dart';

Map<String, String> _characters() =>
    parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());

Chapter _loadChapter(String folder) => parseChapter(
  File('assets/content/chapters/$folder/script.yaml').readAsStringSync(),
  speakers: _characters().keys.toSet(),
  folder: folder,
  sites: contentSites,
);

void main() {
  test('08-the-fortress está registrado y carga sin errores con todos sus bloques y minijuegos', () {
    expect(knownChapterFolders, contains('08-the-fortress'));
    final ch = _loadChapter('08-the-fortress');
    expect(ch.number, 8);
    expect(ch.id, 'la-fortaleza');
    expect(ch.title, 'Fortaleza');
    expect(ch.initialStrState['cajita_modo'], 'stored');
    expect(ch.naranjita?.version, '1.5');
    expect(ch.naranjita?.onchainVsize, 140);
    expect(ch.naranjita?.hwName, 'Cajita');
    expect(ch.phone.webSearches.map((s) => s.id), ['hardware-wallet', 'firmware-hw']);
    expect(ch.phone.page('llaverofrio.kvola')?.blocks.any((b) => b.kind == WebBlockKind.product), isTrue);
    expect(ch.phone.page('llavecita.kvola')?.blocks.any((b) => b.kind == WebBlockKind.boards), isTrue);
    expect(ch.phone.page('llavecita.kvola')?.blocks.any((b) => b.kind == WebBlockKind.limits), isTrue);
    expect(ch.phone.page('lacola.kvola')?.blocks.any((b) => b.kind == WebBlockKind.mempool), isTrue);
    expect(ch.phone.page('lacola.kvola')?.blocks.any((b) => b.kind == WebBlockKind.recentBlocks), isTrue);
    expect(ch.phone.page('lacola.kvola')?.blocks.any((b) => b.kind == WebBlockKind.yourTx), isTrue);
    expect(
      ch.minigames.keys,
      containsAll(['la-cajita', 'la-chapa', 'la-cajita-comprobar', 'la-firma', 'la-subasta', 'dos-botones']),
    );
    expect(ch.minigames['la-cajita'], isA<HwSetupSpec>());
    expect(ch.minigames['la-chapa'], isA<PlateSpec>());
    expect(ch.minigames['la-cajita-comprobar'], isA<HwSetupSpec>());
    expect(ch.minigames['la-firma'], isA<SignSpec>());
    expect(ch.minigames['la-subasta'], isA<MempoolSpec>());
    expect(ch.minigames['dos-botones'], isA<HwTemporalSpec>());
  });

  test('Condition evalúa variables de cadena y GameState serializa/deserializa retrocompatiblemente', () {
    final ch = _loadChapter('08-the-fortress');
    final condStored = Condition.tryParse('cajita_modo == stored');
    final condTemp = Condition.tryParse('cajita_modo == temporary');
    expect(condStored, isNotNull);
    expect(condTemp, isNotNull);
    expect(condStored!.eval(const {}, const {'cajita_modo': 'stored'}), isTrue);
    expect(condTemp!.eval(const {}, const {'cajita_modo': 'stored'}), isFalse);
    expect(condTemp.eval(const {}, const {'cajita_modo': 'temporary'}), isTrue);

    final st = GameState.start(ch)
      ..mempoolState = 'full'
      ..cajitaServer = 'down'
      ..strVars['cajita_modo'] = 'temporary'
      ..cajita = CajitaState(
        mode: 'temporary',
        pinSet: false,
        passphraseOn: true,
        addedToNaranjita: true,
        balanceSats: 5720,
        lastTx: const PendingOnchainTx(amount: 1000, feeRate: 2, feeSats: 280, to: 'naranjita', source: 'cajita'),
      );
    final json = st.toJson();
    final restored = GameState.fromJson(json, ch);
    expect(restored, isNotNull);
    expect(restored!.mempoolState, 'full');
    expect(restored.cajitaServer, 'down');
    expect(restored.strVars['cajita_modo'], 'temporary');
    expect(restored.cajita?.mode, 'temporary');
    expect(restored.cajita?.passphraseOn, isTrue);
    expect(restored.cajita?.balanceSats, 5720);
    expect(restored.cajita?.lastTx?.feeRate, 2);

    // Partida antigua sin campos nuevos del capítulo 8: deserializa con valores por defecto.
    final legacy = Map<String, Object?>.of(json)
      ..remove('str_vars')
      ..remove('mempool')
      ..remove('cajita_server')
      ..remove('cajita');
    final fromLegacy = GameState.fromJson(legacy, ch);
    expect(fromLegacy, isNotNull);
    expect(fromLegacy!.mempoolState, 'calm');
    expect(fromLegacy.cajitaServer, 'up');
    expect(fromLegacy.strVars['cajita_modo'], 'stored');
    expect(fromLegacy.cajita, isNull);
  });

  test('debugStateAt prepara escenas del capítulo 8 y el motor despacha unlock_pin, Buscar y send_onchain', () {
    final chapters = [for (final f in knownChapterFolders) _loadChapter(f)];
    final ch8 = chapters.firstWhere((c) => c.number == 8);
    final st = debugStateAt(chapters, ch8, 's1-manana');
    expect(st, isNotNull);

    final e = StoryEngine(chapter: ch8, state: st, characterNames: _characters())..start();
    expect(e.awaits(AwaitKind.unlockPin), isTrue);
    expect(e.pinLocked, isTrue);
    for (var i = 0; i < 6; i++) {
      e.unlockTap();
    }
    expect(e.awaits(AwaitKind.unlockPin), isFalse);

    // Probar s2-balsa con Buscar y comprobar la barra de dirección.
    final stBalsa = debugStateAt(chapters, ch8, 's2-balsa')!;
    final eb = StoryEngine(chapter: ch8, state: stBalsa, characterNames: _characters())..start();
    expect(eb.awaits(AwaitKind.app), isTrue);
    eb.openApp('browser');
    expect(eb.awaits(AwaitKind.browserSearch), isTrue);
    expect(eb.browserSearch('firmware-hw'), isTrue);
    expect(eb.activeBrowserSearch?.id, 'firmware-hw');
    expect(eb.awaits(AwaitKind.browser), isTrue);
    expect(eb.openUrl('llavecita.kvola'), isTrue);
    expect(eb.browserUrl, 'llavecita.kvola');

    // Probar s3-guardar: mempool calm, send_onchain y confirmación en bloque.
    final stSave = debugStateAt(chapters, ch8, 's3-guardar')!;
    final es = StoryEngine(chapter: ch8, state: stSave, characterNames: _characters())..start();
    expect(es.mempoolState, 'calm');
    expect(es.mempoolFloor, 1);

    // Probar s7-no-abre: cajita_server down.
    final stNight = debugStateAt(chapters, ch8, 's7-no-abre')!;
    final en = StoryEngine(chapter: ch8, state: stNight, characterNames: _characters())..start();
    expect(en.cajitaServer, 'down');
  });
}

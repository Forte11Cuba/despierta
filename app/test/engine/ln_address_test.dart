// Naranjita 1.4 y la dirección Lightning (capítulo 6, E6b; specs/06-the-plaza.md §4.6b y §7.12):
// la tabla de funciones, el nombre de la dirección, la escena entera con su nombre y con el apodo
// (Copiar y Pegar, o Compartir), la herencia a los capítulos siguientes y que actualizar no toca los
// pagos retenidos de Mostrón.

import 'dart:convert';
import 'dart:io';

import 'package:despierta/bitcoin_apps/naranjita/features.dart';
import 'package:despierta/bitcoin_apps/naranjita/lightning/ln_address.dart';
import 'package:despierta/bitcoin_apps/naranjita/lightning/ln_state.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_state.dart';
import 'package:despierta/engine/debug_start.dart';
import 'package:despierta/engine/game_state.dart';
import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';
import 'package:despierta/engine/story_engine.dart';
import 'package:despierta/phone/game_controller.dart' show knownChapterFolders;
import 'package:despierta/phone/ui_strings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'chapter6_test.dart' as c6;
import '../fixtures/sites.dart';

List<Chapter> _all() {
  final characters = parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync());
  return [
    for (final f in knownChapterFolders)
      parseChapter(
        File('assets/content/chapters/$f/script.yaml').readAsStringSync(),
        questionsYaml: File('assets/content/chapters/$f/questions.yaml').existsSync()
            ? File('assets/content/chapters/$f/questions.yaml').readAsStringSync()
            : null,
        speakers: characters.keys.toSet(),
        folder: f,
        sites: contentSites,
      ),
  ];
}

/// Un capítulo 7 mínimo jugado suelto: Naranjita 1.4 sin crear dirección.
const _chapter7 = '''
chapter: 7
id: test-7
title: Prueba
naranjita:
  version: "1.4"
  ln_address:
    domain: naranjita.kvola
    nicknames: [mamey27, guayaba14]
  fallback:
    version: "1.4"
    channel: 9800
    local: 9293
    verified: true
    FALLBACK
scenes:
  - id: s1
    kind: phone
    app: home
    lines:
      - id: t1
        speaker: player
        thought: true
        text: "Mi dirección: {ln_address}"
    next: end
''';

Chapter _ch7({String fallback = ''}) => parseChapter(
  _chapter7.replaceFirst('FALLBACK', fallback),
  speakers: parseCharacters(File('assets/content/canon/characters.yaml').readAsStringSync()).keys.toSet(),
);

/// Juega desde s6-direccion hasta el final del capítulo con [name], eligiendo el apodo o su nombre.
StoryEngine _playE6b(List<Chapter> chapters, {required String name, required bool nickname, bool share = false}) {
  final ch = chapters.firstWhere((c) => c.number == 6);
  final st = debugStateAt(chapters, ch, 's6-direccion')!..name = name;
  final e = StoryEngine(chapter: ch, state: st)..start();
  expect(e.scene.id, 's6-direccion');
  c6.useNickname = nickname;
  c6.useShare = share;
  final tried = <String>{};
  final waited = <AwaitKind>{};
  for (var i = 0; i < 600 && e.scene.id == 's6-direccion'; i++) {
    if (e.pendingAwait case final p?) waited.add(p.kind);
    c6.step(e, tried);
  }
  // Con Compartir, la dirección ya está en la caja: `{app: teveotodus}` y `paste` pasan solos.
  if (share) expect(waited.contains(AwaitKind.paste), isFalse);
  if (!share) expect(waited.contains(AwaitKind.paste), isTrue);
  c6.useNickname = true;
  c6.useShare = false;
  expect(e.scene.id, 's7-noche', reason: 'E6b termina y sigue la noche');
  return e;
}

void main() {
  test('la tabla de funciones: 1.4 trae la dirección Lightning; nunca se comparan versiones como texto', () {
    expect(naranjitaHas('1.3', Feature.lnAddressReceive), isFalse);
    expect(naranjitaHas('1.4', Feature.lnAddressReceive), isTrue);
    expect(naranjitaHas('1.4', Feature.lnAddressSend), isTrue);
    expect(naranjitaHas('1.4', Feature.sendOnchain), isFalse);
    expect(naranjitaHas('1.5', Feature.sendOnchain), isTrue);
    expect(naranjitaHas('1.5', Feature.hwWatch), isTrue);
    // Una etiqueta desconocida toma la publicada más alta que no la pasa, como número.
    expect(naranjitaHas('1.10', Feature.hwWatch), isTrue, reason: '"1.10" va después de "1.5"');
    expect(naranjitaHas('1.3.1', Feature.lnAddressReceive), isFalse);
    // Cada versión publicada contiene la anterior: una función publicada no se quita.
    final vs = naranjitaReleases.keys.toList()..sort(compareVersions);
    for (var i = 1; i < vs.length; i++) {
      expect(naranjitaReleases[vs[i]]!.containsAll(naranjitaReleases[vs[i - 1]]!), isTrue, reason: vs[i]);
      expect(UiStrings.njFeatures.containsKey(vs[i]), isTrue, reason: 'Ajustes describe la ${vs[i]}');
    }
    expect(UiStrings.njVersion('1.4'), contains('dirección Lightning'));
  });

  test('el nombre de la dirección: minúsculas, sin tildes, ñ→n, ü→u, sin espacios ni guiones', () {
    expect(lnNameFromPlayer('José Martí'), 'josemarti');
    expect(lnNameFromPlayer('Ñúñez'), 'nunez');
    expect(lnNameFromPlayer('  Agüero  de la  Paz '), 'aguerodelapaz');
    expect(lnNameFromPlayer("O'Farrill-Pérez"), 'ofarrillperez');
    expect(lnNameFromPlayer('Ana_María 2'), 'anamaria2');
    expect(lnNameFromPlayer('--Lía--'), 'lia');
    expect(lnNameFromPlayer('¡¿!?'), isNull, reason: 'Vacío: solo sale el apodo');
    expect(lnNameFromPlayer('🙂'), isNull);
    for (final n in ['José Martí', 'Agüero de la Paz', "O'Farrill-Pérez"]) {
      expect(isNaranjitaLnName(lnNameFromPlayer(n)!), isTrue, reason: n);
    }
    // El apodo: de la lista, siempre el mismo para la misma wallet.
    const nicks = ['mamey27', 'guayaba14', 'caimito08'];
    expect(nicks, contains(lnNicknameFor(nicks, 'abc')));
    expect(lnNicknameFor(nicks, 'abc'), lnNicknameFor(nicks, 'abc'));
  });

  test('E6b con su nombre: Copiar, Pegar, Enviar; la tía paga a la dirección', () {
    final chapters = _all();
    final e = _playE6b(chapters, name: 'José Martí', nickname: false);
    final w = e.naranjita!;
    expect(w.version, '1.4');
    expect(w.lnAddress, 'josemarti@naranjita.kvola');
    expect(e.fill('{ln_address}'), 'josemarti@naranjita.kvola');
    // El jugador mandó la dirección entera a Tía Carmen.
    final carmen = e.conversations('teveotodus').firstWhere((c) => e.conversationTitle(c) == 'Tía Carmen');
    expect(carmen.messages.where((m) => m.speaker == 'player').map((m) => m.text), contains(w.lnAddress));
    // El cobro: "Recibido · a tu dirección Lightning", sin factura previa del jugador, sin bloque.
    final p = w.lightning.payments.last;
    expect((p.toAddress, p.incoming, p.sats, p.hold), (true, true, 4869, null));
    expect((w.lightning.sendable, w.lightning.receivable), (9293, 507));
  });

  test('E6b con el apodo y Compartir: la dirección queda en la caja; `app` y `paste` pasan solos', () {
    final chapters = _all();
    final e = _playE6b(chapters, name: 'Prueba', nickname: true, share: true);
    final w = e.naranjita!;
    final nick = e.lnAddressOptions.nickname!;
    expect(chapters.firstWhere((c) => c.number == 6).naranjita!.lnAddress!.nicknames, contains(nick));
    expect(w.lnAddress, '$nick@naranjita.kvola');
    final carmen = e.conversations('teveotodus').firstWhere((c) => e.conversationTitle(c) == 'Tía Carmen');
    expect(carmen.messages.where((m) => m.speaker == 'player').map((m) => m.text), contains(w.lnAddress));
    expect(w.lightning.payments.where((p) => p.toAddress), hasLength(1));
  });

  test('el pensamiento sale según lo elegido, y una dirección creada no cambia', () {
    final chapters = _all();
    final ch = chapters.firstWhere((c) => c.number == 6);
    final st = debugStateAt(chapters, ch, 's6-direccion')!;
    final e = StoryEngine(chapter: ch, state: st)..start();
    final tried = <String>{};
    for (var i = 0; i < 200 && !e.awaits(AwaitKind.createLnAddress); i++) {
      c6.step(e, tried);
    }
    expect(e.awaits(AwaitKind.createLnAddress), isTrue);
    // Antes de crearla, `{ln_address}` está vacío y Compartir/Copiar no hacen nada.
    expect(e.naranjita!.lnAddress, isNull);
    if (e.screenApp != 'naranjita') {
      for (var i = 0; i < 6 && e.screenApp != 'home'; i++) {
        e.goBack();
      }
      e.openApp('naranjita');
    }
    final a = e.naranjitaCreateLnAddress(nickname: false);
    expect(a, 'prueba@naranjita.kvola');
    expect(e.flashThought, 'Quien la vea sabrá que es mía.');
    expect(e.naranjitaCreateLnAddress(nickname: true), a, reason: 'Sin cambiar el nombre en la 1.4');
  });

  test('la dirección se guarda, se hereda al capítulo siguiente y vuelve al recuperar la semilla', () {
    final chapters = _all();
    final ch = chapters.firstWhere((c) => c.number == 6);
    final st = debugStateAt(chapters, ch, 's7-noche')!;
    final addr = st.naranjita!.lnAddress;
    final first = ch.naranjita!.lnAddress!.nicknames.first;
    expect(addr, '$first@naranjita.kvola', reason: 'En las pruebas, el primer apodo');
    expect(isNaranjitaLnName(first), isTrue);
    final back = GameState.fromJson(jsonDecode(jsonEncode(st.toJson())) as Map<String, Object?>, ch)!;
    expect((back.naranjita!.version, back.naranjita!.lnAddress), ('1.4', addr));
    // Capítulo siguiente: la versión y la dirección pasan.
    final c7 = _ch7();
    final next = GameState.continueFrom(back, ch, c7);
    final e = StoryEngine(chapter: c7, state: next)..start();
    expect(e.naranjita!.lnAddress, addr);
    expect(e.text(e.currentLine!.text!), 'Mi dirección: $addr');
    // Borrar la wallet la quita; recuperar la misma semilla la devuelve (el servidor la asocia).
    final w = NaranjitaState(version: '1.4', mnemonic: back.naranjita!.mnemonic)
      ..createLnAddress('mamey27', 'naranjita.kvola');
    final seed = w.mnemonic!.split(' ');
    w.wipe();
    expect(w.lnAddress, isNull);
    expect(w.restore(seed, (_) => true), RestoreResult.ok);
    expect(w.lnAddress, 'mamey27@naranjita.kvola');
  });

  test('capítulo 7 suelto: la 1.4 con la dirección de `fallback` (o el primer apodo)', () {
    var e = StoryEngine(chapter: _ch7())..start();
    expect(e.naranjita!.version, '1.4');
    expect(e.naranjita!.lnAddress, 'mamey27@naranjita.kvola');
    e = StoryEngine(chapter: _ch7(fallback: 'ln_address: guayaba14@naranjita.kvola'))..start();
    expect(e.naranjita!.lnAddress, 'guayaba14@naranjita.kvola');
  });

  test('la 1.4 no sale en Apklisto hasta E6b, y actualizar no toca un pago retenido de Mostrón', () {
    final chapters = _all();
    final ch = chapters.firstWhere((c) => c.number == 6);
    // En la tarde (E4), Apklisto ya está abierta por Mostrón, pero la 1.4 no se ofrece todavía.
    final s4 = debugStateAt(chapters, ch, 's4-tarde')!;
    final e4 = StoryEngine(chapter: ch, state: s4)..start();
    expect(e4.storeItems.map((i) => i.app), isNot(contains('naranjita')));
    // En E6b, con un pago retenido aún pendiente (puesto a mano), se actualiza.
    final st = debugStateAt(chapters, ch, 's6-direccion')!;
    final w = st.naranjita!;
    final inv = w.addInvoiceFrom('Mostrón', 1000, 'Mostrón', hold: true, day: 6, clock: '6:15');
    expect(w.payInvoice(inv.code, day: 6, clock: '6:15'), isNull);
    final before = (w.lightning.sendable, w.lightning.held, w.lightning.payments.length, w.movements.length);
    final e = StoryEngine(chapter: ch, state: st)..start();
    final tried = <String>{};
    for (var i = 0; i < 200 && !e.awaits(AwaitKind.update); i++) {
      c6.step(e, tried);
    }
    expect(e.storeItems.map((i) => i.app), contains('naranjita'));
    c6.step(e, tried);
    final after = e.naranjita!;
    expect(after.version, '1.4');
    expect(after.has(Feature.lnAddressReceive), isTrue);
    expect((
      after.lightning.sendable,
      after.lightning.held,
      after.lightning.payments.length,
      after.movements.length,
    ), before);
    expect(after.lightning.payments.last.hold, LnHold.held);
    expect(after.settleHold(inv.code, paid: true), isTrue);
    expect(after.lightning.held, 0);
  });
}

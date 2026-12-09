// Solo para depurar: empezar una partida nueva directamente en una escena
// (`--dart-define=START=<capítulo>/<escena>`), con un estado razonable de lo anterior. No es una
// partida jugada: es el capítulo "suelto" más lo que los guiones dan por hecho hasta ese punto
// (apps instaladas, Faro en Susurro, las señas de los vecinos, Naranjita con sus movimientos).
// Dart puro.

import '../bitcoin_apps/naranjita/naranjita_state.dart';
import '../bitcoin_apps/naranjita/wallet/naranjita_wallet.dart';
import 'game_state.dart';
import 'model.dart';
import 'phone_state.dart';

/// Estado para empezar en [sceneId] del capítulo [target] (de [chapters], en orden). Null si la
/// escena no existe.
GameState? debugStateAt(List<Chapter> chapters, Chapter target, String sceneId, {Gender gender = Gender.n}) {
  final at = target.scenes.indexWhere((s) => s.id == sceneId);
  if (at < 0) return null;
  final before = [
    for (final ch in chapters)
      if (ch.number < target.number) ch,
  ];

  final inherited = <String>[];
  final signs = <String, String>{};
  NaranjitaState? wallet;
  var faro = false;
  String? look;

  // Lo que hace un capítulo (o el trozo jugado del de destino): instalar, recibir, confirmar…
  void walk(Chapter ch, Iterable<Scene> scenes) {
    signs.addAll(ch.phone.contacts);
    for (final a in ch.phone.installed) {
      if (!inherited.contains(a)) inherited.add(a);
    }
    for (final s in scenes) {
      for (final l in s.lines) {
        final a = l.awaitSpec;
        // `new_phone`: solo quedan esas apps; Naranjita, mensajes y alias se van.
        final np = l.newPhone;
        if (np != null) {
          inherited
            ..clear()
            ..addAll(np.installed);
          wallet = null;
          faro = false;
          look = np.look;
          continue;
        }
        // Naranjita 1.2: crear la wallet (y su copia, que hace el minijuego siguiente).
        if (a?.kind == AwaitKind.createWallet) {
          final seed = newGameMnemonic();
          wallet = (wallet ?? NaranjitaState(version: ch.naranjitaVersion ?? '1.2'))
            ..create(seed)
            ..backedUp(seed.split(' '));
        }
        if (a?.kind == AwaitKind.wipeWallet) wallet?.wipe();
        if (a?.kind == AwaitKind.restoreWallet && wallet?.sheet != null) {
          wallet!.restore(wallet!.sheet!, (_) => true);
        }
        if (a?.kind == AwaitKind.install && a!.value != null && ch.phone.copy(a.value!) == null) {
          if (!inherited.contains(a.value)) inherited.add(a.value!);
        }
        if (a?.kind == AwaitKind.alias) faro = true;
        if (l.speaker == 'guide' && (s.app == 'susurro' || l.notify == 'susurro')) faro = true;
        if (inherited.contains('naranjita') && compareVersions(ch.naranjitaVersion ?? '1.0', '1.2') < 0) {
          wallet ??= NaranjitaState(mnemonic: newGameMnemonic(), welcomed: true, version: ch.naranjitaVersion ?? '1.0');
        }
        if (wallet != null && wallet!.hasWallet) {
          if (l.receive != null) wallet!.receive(l.receive!, day: ch.number, clock: s.clock);
          if (l.confirm) wallet!.confirmLast();
        }
        if (a?.kind == AwaitKind.update && a!.value == 'naranjita') {
          final v = ch.phone.store.where((i) => i.app == 'naranjita').firstOrNull?.version;
          if (v != null) wallet?.version = v;
        }
      }
    }
  }

  for (final ch in before) {
    walk(ch, ch.scenes);
  }
  final prevApps = List.of(inherited);
  walk(target, target.scenes.take(at));

  final phone = PhoneState(
    chats: PhoneState.ambientChats(target.phone),
    inherited: prevApps,
    installedExtra: [
      for (final a in inherited)
        if (!prevApps.contains(a)) a,
    ],
    signs: signs,
    icons: {
      for (final ch in [...before, target]) ...ch.phone.contactIcons,
    },
    removed: [
      for (final a in {...prevApps, ...target.phone.installed})
        if (!inherited.contains(a)) a,
    ],
  );
  if (faro && inherited.contains('susurro')) {
    phone.chats.add(Conversation(app: 'susurro', key: 'c${phone.serial++}', contact: 'guide', alias: true));
  }
  final clock = target.scenes.take(at + 1).lastWhere((s) => s.clock != null, orElse: () => target.scenes.first);
  return GameState(
    chapterId: target.id,
    sceneId: sceneId,
    vars: GameState.startVars(target, const {}),
    name: 'Prueba',
    gender: gender,
    seen: {for (final s in target.scenes.take(at)) s.id},
    clock: clock.clock ?? target.initialClock,
    battery: clock.battery ?? target.initialBattery,
    phone: phone,
    naranjita: wallet,
    phoneLook: look,
    storeOpen: target.scenes
        .take(at)
        .any((s) => s.lines.any((l) => l.awaitSpec?.kind == AwaitKind.install || l.notify == 'apklisto')),
  );
}

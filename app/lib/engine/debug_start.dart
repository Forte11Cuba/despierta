// Solo para depurar: empezar una partida nueva directamente en una escena
// (`--dart-define=START=<capítulo>/<escena>`), con un estado razonable de lo anterior. No es una
// partida jugada: es el capítulo "suelto" más lo que los guiones dan por hecho hasta ese punto
// (apps instaladas, Faro en Susurro, las señas de los vecinos, Naranjita con sus movimientos).
// Dart puro.

import '../bitcoin_apps/maranon/maranon_state.dart';
import '../bitcoin_apps/naranjita/naranjita_chain.dart';
import '../minigames/blackout/blackout_game.dart';
import '../minigames/vouchers/vouchers_game.dart';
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
  // Capítulo 5: Marañón y los datos.
  MaranonState? mr;
  var offline = false;
  // Una sola cadena para toda la partida, aunque cambien la wallet y el teléfono.
  final chain = SimChain();
  var faro = false;
  String? look;

  // Lo que hace un capítulo (o el trozo jugado del de destino): instalar, recibir, confirmar…
  String? clockNow;
  void walk(Chapter ch, Iterable<Scene> scenes) {
    signs.addAll(ch.phone.contacts);
    for (final a in ch.phone.installed) {
      if (!inherited.contains(a)) inherited.add(a);
    }
    offline = false;
    for (final s in scenes) {
      if (s.clock != null) clockNow = s.clock;
      // Minijuegos del capítulo 5: las fichas y los vales que mueven (como los jugaría el jugador).
      final mg = s.kind == 'minigame' ? ch.minigames[s.minigame] : null;
      if (mg is BlackoutSpec && mr != null) {
        for (final id in mg.required) {
          for (final st in mg.spots.firstWhere((x) => x.id == id).steps) {
            if (st.kind == BlackoutStepKind.pay) mr!.take(mg.mint, st.tokens);
            if (st.kind == BlackoutStepKind.receive) {
              mr!.add(mg.mint, st.tokens);
              if (st.voucher != null) mr!.paper.add(st.voucher!);
            }
          }
        }
      }
      if (mg is VouchersSpec && mr != null) {
        for (final st in mg.steps.where((x) => x.kind == VouchersStepKind.scan)) {
          mr!.add(mg.mint, ch.maranon?.voucher(st.voucher!)?.tokens ?? const []);
          mr!.paper.remove(st.voucher);
        }
      }
      for (final l in s.lines) {
        final a = l.awaitSpec;
        if (l.network != null) offline = l.network == 'offline';
        if (a?.kind == AwaitKind.install && a!.value == 'maranon') {
          mr ??= MaranonState(version: ch.maranon?.version ?? '1.0');
        }
        if (a?.kind == AwaitKind.addMint) mr?.mints.add(a!.value!);
        if (a?.data case final MeltAwait m when a!.kind == AwaitKind.melt) mr?.take(mr!.mints.first, m.tokens);
        if (a?.data case final MintTokensAwait m when wallet != null && mr != null) {
          final inv = wallet!.addInvoiceFrom(
            ch.maranon?.mint(m.mint)?.name ?? m.mint,
            m.amount,
            m.note,
            fee: m.fee,
            day: ch.number,
            clock: clockNow,
          );
          mr!.bills[inv.code] = MintBill(m.mint, m.tokens);
        }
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
          wallet = (wallet ?? NaranjitaState(version: ch.naranjitaVersion ?? '1.2', chain: chain))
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
          wallet ??= NaranjitaState(
            mnemonic: newGameMnemonic(),
            welcomed: true,
            version: ch.naranjitaVersion ?? '1.0',
            chain: chain,
          );
        }
        if (wallet != null && wallet!.hasWallet) {
          final w = wallet!;
          if (l.receive != null) w.receive(l.receive!, day: ch.number, clock: s.clock);
          if (l.confirm) w.confirmLast();
          if (l.block != null) w.addBlocks(l.block!);
          // Naranjita 1.3: el canal, las facturas y los pagos, como los haría el jugador.
          if (l.receiveLnFail != null) w.receiveLn(l.receiveLnFail!, day: ch.number, clock: clockNow);
          if (l.receiveLn != null) w.receiveLn(l.receiveLn!, day: ch.number, clock: clockNow);
          final inv = l.invoice;
          if (inv != null) {
            w.addInvoiceFrom(inv.from, inv.amount, inv.note, fee: inv.fee, day: ch.number, clock: clockNow);
          }
          final data = a?.data;
          if (data is OpenChannelAwait) {
            w.openChannel(data.amount, fee: data.fees[data.expect] ?? 0, day: ch.number, clock: clockNow);
          }
          if (data is CreateInvoiceAwait) w.createInvoice(data.amount, data.note, day: ch.number, clock: clockNow);
          if (a?.kind == AwaitKind.payInvoice) {
            final code = w.lightning.lastToPay?.code;
            if (code != null) w.payInvoice(code, day: ch.number, clock: clockNow);
            final bill = code == null ? null : mr?.bills.remove(code);
            if (bill != null) mr!.add(bill.mint, bill.tokens);
          }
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
    chain: chain,
    phoneLook: look,
    maranon: mr,
    offline: offline,
    storeOpen: target.scenes
        .take(at)
        .any((s) => s.lines.any((l) => l.awaitSpec?.kind == AwaitKind.install || l.notify == 'apklisto')),
  );
}

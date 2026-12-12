// Solo para depurar: empezar una partida nueva directamente en una escena
// (`--dart-define=START=<capítulo>/<escena>`), con un estado razonable de lo anterior. No es una
// partida jugada: es el capítulo "suelto" más lo que los guiones dan por hecho hasta ese punto
// (apps instaladas, Faro en Susurro, las señas de los vecinos, Naranjita con sus movimientos).
// Dart puro.

import '../bitcoin_apps/cajita/cajita_wallet.dart';
import '../bitcoin_apps/maranon/maranon_state.dart';
import '../bitcoin_apps/mostron/mostron_state.dart';
import '../minigames/dispute/dispute_game.dart';
import '../minigames/hooks/hooks_game.dart';
import '../minigames/apk_check/apk_check_game.dart';
import '../minigames/fortress/fortress_specs.dart';
import '../minigames/lighthouse/lighthouse_specs.dart';
import 'tuzona_state.dart';
import '../bitcoin_apps/naranjita/naranjita_chain.dart';
import '../minigames/blackout/blackout_game.dart';
import '../minigames/vouchers/vouchers_game.dart';
import '../bitcoin_apps/naranjita/naranjita_state.dart';
import '../bitcoin_apps/naranjita/features.dart';
import '../bitcoin_apps/naranjita/wallet/naranjita_wallet.dart';
import 'cajita_state.dart';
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
  // Capítulo 6: Mostrón, el Historial de TuZona y el momento del indicador.
  MostronState? ms;
  TuzonaState? tz;
  String? moment;
  // Capítulo 7: los Agentes marcados, los chats bloqueados, el archivo recibido y el PIN.
  final hooked = <String>{};
  final blocked = <String>{};
  final files = <String>[];
  var pin = false;
  // Capítulo 8: mempool, servidor de la cajita y estado base de la cajita.
  var mempoolState = 'calm';
  var cajitaServer = 'up';
  CajitaState? cajita;
  // Capítulo 9: HUD oculto, silencio de Faro y lista "Antes de irme".
  var hudHidden = false;
  var faroSilent = false;
  String? checklistTitle;
  final checklistItems = <Map<String, String>>[];
  final checklistDone = <String>{};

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
      if (mg is DisputeSpec) {
        final t = ms?.trade(mg.trade);
        final cancel = !mg.steps.any((x) => x.kind == DisputeStepKind.result && x.result == 'settle');
        if (t?.holdCode != null) wallet?.settleHold(t!.holdCode!, paid: !cancel);
        t?.status = cancel ? TradeStatus.canceledByAdmin : TradeStatus.settledByAdmin;
      }
      if (mg is HooksSpec) hooked.add(mg.markAgent);
      if (mg is ApkCheckSpec) files.remove(mg.fileName);
      if (mg is HwSetupSpec || mg is PlateSpec || mg is SignSpec || mg is HwTemporalSpec) {
        final c = cajita ??= CajitaState();
        c.mnemonic ??= generateCajitaMnemonic();
        if (c.address == null || c.watchFingerprint == null) {
          final acct = deriveCajitaAccount(c.mnemonic!, passphrase: c.passphrase ?? '', addressIndex: c.addressIndex);
          c.address ??= acct.address;
          c.watchFingerprint ??= acct.fingerprint;
        }
        if (mg is HwSetupSpec && mg.phase == 'create') {
          c
            ..connected = true
            ..passphraseOn = true;
        } else if (mg is SignSpec) {
          c
            ..balanceSats = (c.balanceSats - 1280).clamp(0, c.balanceSats)
            ..lastTx = PendingOnchainTx(
              amount: 1000,
              feeRate: 2,
              feeSats: 280,
              to: 'naranjita',
              source: 'cajita',
              toAddress: wallet?.address,
            );
          c.movements.add(const CajitaMovement(amount: 1000, incoming: false, feeRate: 2, feeSats: 280));
        } else if (mg is HwTemporalSpec) {
          c
            ..connected = true
            ..unlocked = true
            ..temporaryOpen = true
            ..activeFingerprint = c.watchFingerprint;
        } else if (mg is HwRestoreSpec) {
          c
            ..connected = true
            ..unlocked = true
            ..addedToNaranjita = true
            ..pinSet = c.mode == 'stored'
            ..activeFingerprint = c.watchFingerprint;
        }
      }
      if (mg is LuggageSpec) {
        checklistTitle = mg.checklistTitle;
        checklistItems
          ..clear()
          ..addAll([for (final e in mg.checklistItems) {'id': e.id, 'text': e.text}]);
      }
      if (mg is VouchersSpec && mr != null) {
        for (final st in mg.steps.where((x) => x.kind == VouchersStepKind.scan)) {
          mr!.add(mg.mint, ch.maranon?.voucher(st.voucher!)?.tokens ?? const []);
          mr!.paper.remove(st.voucher);
        }
      }
      for (final l in s.lines) {
        final a = l.awaitSpec;
        if (ch == target) {
          final vars = GameState.startVars(target, const {});
          if (l.salary != null && (l.condition == null || l.condition!.eval(vars))) moment = l.salary;
          _mostronLine(
            ch,
            s,
            l,
            wallet,
            () => ms ??= MostronState(welcomed: true),
            () => tz ??= TuzonaState(),
            clockNow,
            moment,
          );
        }
        if (l.network != null) offline = l.network == 'offline';
        if (l.mempool != null) mempoolState = l.mempool!;
        if (l.cajitaServer != null) cajitaServer = l.cajitaServer!;
        if (l.hud == 'none') hudHidden = true;
        if (l.checklistDone != null) checklistDone.add(l.checklistDone!);
        if (l.silent) faroSilent = true;
        if (a?.kind == AwaitKind.hwPassphraseOn) (cajita ??= CajitaState()).passphraseOn = true;
        if (a?.kind == AwaitKind.hwPassphrase) {
          final c = cajita ??= CajitaState();
          c.mnemonic ??= generateCajitaMnemonic();
          final role = a?.data is HwPassphraseAwait ? (a!.data as HwPassphraseAwait).role : 'decoy';
          if (role == 'decoy') {
            c.decoyPassphrase ??= 'cafe26';
            final acct = deriveCajitaAccount(c.mnemonic!, passphrase: c.decoyPassphrase!, addressIndex: 0);
            c
              ..decoyAddress = acct.address
              ..decoyFingerprint = acct.fingerprint
              ..unlocked = true
              ..activeFingerprint = acct.fingerprint;
          }
        }
        if (a?.kind == AwaitKind.hwAdd) {
          final c = cajita ??= CajitaState();
          final spec = a?.data is HwAddAwait ? a!.data as HwAddAwait : null;
          if (spec?.id == 'pequena') {
            c.decoyAdded = true;
            final nm = spec?.name;
            if (nm != null) c.decoyName = nm;
          } else {
            c.addedToNaranjita = true;
          }
        }
        if (a?.kind == AwaitKind.hwRemove) {
          final c = cajita ??= CajitaState();
          if (a?.value == 'pequena') {
            c.decoyAdded = false;
          } else {
            c.addedToNaranjita = false;
          }
        }
        if (a?.kind == AwaitKind.hwPin) {
          final c = cajita ??= CajitaState();
          c
            ..pinSet = true
            ..unlocked = true
            ..connected = true
            ..activeFingerprint = c.watchFingerprint;
        }
        if (a?.kind == AwaitKind.swap && a?.data is SwapAwait && wallet != null && wallet!.channel != null) {
          final spec = a!.data as SwapAwait;
          if (spec.direction == 'ln_to_onchain') {
            wallet!.channel!.local = (wallet!.channel!.local - spec.amount).clamp(0, wallet!.channel!.capacity);
            wallet!.movements.add(NaranjitaMovement(spec.amount, confirmed: true, day: ch.number));
          } else if (spec.direction == 'onchain_to_ln') {
            wallet!.movements.add(NaranjitaMovement(-spec.amount, confirmed: true, day: ch.number));
            wallet!.channel!.local = (wallet!.channel!.local + spec.amount).clamp(0, wallet!.channel!.capacity);
          }
        }
        if (a?.kind == AwaitKind.sendOnchain && a?.data is SendOnchainAwait) {
          final spec = a!.data as SendOnchainAwait;
          final c = cajita ??= CajitaState();
          final rate = switch (spec.fee) {
            'high' => mempoolState == 'full' ? 8 : 4,
            'normal' => mempoolState == 'full' ? 4 : 2,
            _ => mempoolState == 'full' ? 2 : 1,
          };
          final feeSats = rate * 140;
          c.lastTx = PendingOnchainTx(
            amount: spec.amount,
            feeRate: rate,
            feeSats: feeSats,
            to: spec.to,
            source: spec.source,
            toAddress: spec.to == 'pequena' ? c.decoyAddress : c.address,
          );
          if (spec.source == 'lightning' && wallet?.channel != null) {
            wallet!.channel!.local = (wallet!.channel!.local - spec.amount - feeSats).clamp(0, wallet!.channel!.capacity);
          } else if (spec.source == 'onchain' && wallet != null) {
            wallet!.movements.add(NaranjitaMovement(-(spec.amount + feeSats), confirmed: true, day: ch.number));
          }
          if (spec.to == 'cajita') {
            c.pendingInSats += spec.amount;
            c.movements.add(
              CajitaMovement(amount: spec.amount, incoming: true, feeRate: rate, feeSats: feeSats, fromLightning: spec.source == 'lightning'),
            );
          } else if (spec.to == 'pequena') {
            c.decoyPendingInSats += spec.amount;
            c.decoyMovements.add(
              CajitaMovement(amount: spec.amount, incoming: true, feeRate: rate, feeSats: feeSats),
            );
          }
        }
        if (l.block != null && cajita?.lastTx != null && !cajita!.lastTx!.confirmed) {
          final floor = mempoolState == 'full' ? 4 : 1;
          if (cajita!.lastTx!.feeRate >= floor) {
            final h = (chain.tip ?? 100) + l.block!;
            cajita!.lastTx = cajita!.lastTx!.copyWith(blockHeight: h);
            if (cajita!.lastTx!.to == 'cajita') {
              cajita!.balanceSats += cajita!.pendingInSats;
              cajita!.pendingInSats = 0;
              for (var i = cajita!.movements.length - 1; i >= 0; i--) {
                if (!cajita!.movements[i].confirmed && cajita!.movements[i].incoming) {
                  cajita!.movements[i] = cajita!.movements[i].copyWith(blockHeight: h);
                  break;
                }
              }
            } else if (cajita!.lastTx!.to == 'pequena') {
              cajita!.decoyBalanceSats += cajita!.decoyPendingInSats;
              cajita!.decoyPendingInSats = 0;
              for (var i = cajita!.decoyMovements.length - 1; i >= 0; i--) {
                if (!cajita!.decoyMovements[i].confirmed && cajita!.decoyMovements[i].incoming) {
                  cajita!.decoyMovements[i] = cajita!.decoyMovements[i].copyWith(blockHeight: h);
                  break;
                }
              }
            }
          }
        }
        if (a?.kind == AwaitKind.hwReset) {
          (cajita ??= CajitaState())
            ..pinSet = false
            ..passphraseOn = false
            ..unlocked = false
            ..temporaryOpen = false
            ..mode = 'temporary';
        }
        if (a?.kind == AwaitKind.block) blocked.add(a!.value!);
        if (a?.kind == AwaitKind.settings) pin = true;
        if (l.bluetooth != null && !files.contains(l.bluetooth!.fileName)) files.add(l.bluetooth!.fileName);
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
        if (inherited.contains('naranjita') && !naranjitaHas(ch.naranjitaVersion ?? '1.0', Feature.backup)) {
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
        // Naranjita 1.4: la dirección Lightning, con el primer apodo (en las pruebas, el primero:
        // script.md §2.5), y los cobros a ella (spec 06 §7.12).
        final addr = ch.naranjita?.lnAddress;
        if (a?.kind == AwaitKind.createLnAddress && addr != null && addr.nicknames.isNotEmpty) {
          wallet?.createLnAddress(addr.nicknames.first, addr.domain);
        }
        if (wallet != null && (l.receiveLnAddress != null || l.receiveLnAddressLock != null)) {
          final o = l.receiveLnAddressLock == null ? null : ch.mostron?.order(l.receiveLnAddressLock);
          final base = o?.satsAt(ch.mostron!.usdBtc, ch.salary?.rateAt(moment));
          final sats = base == null ? l.receiveLnAddress : base + ch.mostron!.halfFee(base);
          if (sats != null) wallet!.receiveLnAddress(sats, day: ch.number, clock: clockNow);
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
    numbers: {
      for (final ch in [...before, target]) ...ch.phone.contactNumbers,
    },
    copies: {
      for (final ch in [...before, target]) ...ch.phone.contactCopies,
    },
    hooked: hooked,
    blocked: blocked,
    files: files,
    pinSet: pin,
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
    strVars: GameState.startStrVars(target, const {}),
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
    mostron: ms,
    tuzona: tz,
    momentId: moment,
    mempoolState: mempoolState,
    cajitaServer: cajitaServer,
    cajita: cajita,
    hudHidden: hudHidden,
    faroSilent: faroSilent,
    checklistTitle: checklistTitle,
    checklistItems: checklistItems,
    checklistDone: checklistDone,
    storeOpen: target.scenes
        .take(at)
        .any((s) => s.lines.any((l) => l.awaitSpec?.kind == AwaitKind.install || l.notify == 'apklisto')),
  );
}

/// Capítulo 6: lo que harían el jugador y la otra parte en Mostrón y en TuZona con la línea [l].
void _mostronLine(
  Chapter ch,
  Scene s,
  Line l,
  NaranjitaState? w,
  MostronState Function() ms,
  TuzonaState Function() tz,
  String? clock,
  String? moment,
) {
  final spec = ch.mostron;
  final a = l.awaitSpec;
  final month = moment == null || moment.length < 7 ? ch.salary?.moments.firstOrNull?.id : moment.substring(0, 7);
  int cup(String id) => spec?.order(id)?.cupAt(month).firstOrNull ?? 0;
  if (a?.kind == AwaitKind.install && a!.value == 'mostron') ms();
  if (spec == null) return;
  final latest = ms().ordered.firstOrNull;
  switch (a?.kind) {
    case AwaitKind.chooseNode:
      ms().node = a!.value;
    case AwaitKind.takeOrder:
      ms().open(a!.value!, buy: true, status: TradeStatus.waitingBuyerInvoice);
    case AwaitKind.submitInvoice:
      latest?.status = TradeStatus.waitingPayment;
    case AwaitKind.fiatSent:
      latest?.status = TradeStatus.fiatSent;
    case AwaitKind.rate:
      latest?.stars = 5;
    case AwaitKind.createOrder:
      ms().open(a!.value!, buy: false, status: TradeStatus.pending);
    case AwaitKind.lock:
      if (latest?.holdCode != null) w?.payInvoice(latest!.holdCode!, day: ch.number, clock: clock);
      latest?.status = TradeStatus.active;
    case AwaitKind.release:
      if (latest?.holdCode != null) w?.settleHold(latest!.holdCode!, paid: true);
      latest?.status = TradeStatus.success;
    case AwaitKind.pay when s.transfer?.order != null && ch.tuzona?.loading != null:
      final t = s.transfer!;
      tz().entries.add(
        TzEntry(
          amount: -cup(t.order!),
          op: t.op ?? '',
          time: clockTo24(clock ?? '0:00'),
          card: t.card,
          bank: t.bank,
          note: t.note ?? '',
        ),
      );
    default:
      break;
  }
  final id = l.trade;
  if (id != null && l.counterpartMarks != null) {
    final t = ms().trade(id);
    switch (l.counterpartMarks) {
      case 'take':
        final tr = t ?? ms().open(id, buy: false, status: TradeStatus.pending);
        tr.status = TradeStatus.waitingPayment;
        final sats = spec.order(id)?.satsAt(spec.usdBtc, ch.salary?.rateAt(moment)) ?? 0;
        tr.holdCode = w
            ?.addInvoiceFrom('Mostrón', sats + spec.halfFee(sats), 'Mostrón', day: ch.number, clock: clock, hold: true)
            .code;
      case 'lock':
        (t ?? ms().open(id, buy: true, status: TradeStatus.active)).status = TradeStatus.active;
      case 'fiat_sent':
        t?.status = TradeStatus.fiatSent;
      case 'release':
        t?.status = TradeStatus.success;
      case 'dispute':
        t?.status = TradeStatus.dispute;
    }
  }
  for (final (m, incoming) in [(l.tuzonaIncome, true), (l.tuzonaOutgoing, false)]) {
    if (m == null) continue;
    final c = cup(m.order);
    tz().entries.add(
      TzEntry(
        amount: incoming ? c : -c,
        op: m.op,
        time: clockTo24(clock ?? '0:00'),
        card: m.toCard,
        bank: m.bank,
        note: m.note ?? '',
      ),
    );
  }
}

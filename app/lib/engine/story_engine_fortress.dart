// Capítulo 8, "Fortaleza" (specs/08-the-fortress.md §8, §9 y §15): Balsa con Buscar, estado de
// la mempool y del servidor de la cajita, Naranjita 1.5 (Enviar › On-chain, comisiones dinámicas,
// Acelerar, tarjeta Cajita · solo mirar) y acciones de la cajita. Parte del motor. Dart puro.

part of 'story_engine.dart';

extension FortressEngine on StoryEngine {
  // --- Mempool y servidor de la cajita ---

  /// Estado actual de la cola: `calm` (raya 1 sat/vB) o `full` (raya 4 sat/vB).
  String get mempoolState => state.mempoolState;

  /// Mínimo en sat/vB para entrar en el próximo bloque según la cola actual.
  int get mempoolFloor => state.mempoolState == 'full' ? 4 : 1;

  /// Estado del servidor de PIN de la cajita: `up` o `down`.
  String get cajitaServer => state.cajitaServer;

  /// Estado de la cajita (lo crea si todavía no existía).
  CajitaState get cajita => state.cajita ??= CajitaState(mode: state.strVars['cajita_modo'] ?? 'stored');

  /// Estado de la cajita sin crearlo.
  CajitaState? get cajitaOrNull => state.cajita;

  /// Asegura que la cajita tenga semilla y dirección `bcrt1q…` derivadas (por ejemplo, al saltar a
  /// una escena con `debugStateAt` o tras completar un minijuego placeholder en Fase 2).
  CajitaState ensureCajitaWallet() {
    final c = cajita;
    c.mnemonic ??= generateCajitaMnemonic();
    if (c.address == null || c.watchFingerprint == null) {
      final acct = deriveCajitaAccount(c.mnemonic!, passphrase: c.passphrase ?? '', addressIndex: c.addressIndex);
      c.address ??= acct.address;
      c.watchFingerprint ??= acct.fingerprint;
      if (c.unlocked) c.activeFingerprint ??= acct.fingerprint;
    }
    return c;
  }

  /// Asegura que la cuenta señuelo ("Pequeña", cap. 9) tenga dirección y huella derivadas.
  CajitaState ensureDecoyWallet([String? passphrase]) {
    final c = ensureCajitaWallet();
    if (passphrase != null && passphrase.isNotEmpty) {
      c.decoyPassphrase = passphrase;
    }
    final pass = c.decoyPassphrase ?? 'cafe26';
    if (c.decoyAddress == null || c.decoyFingerprint == null) {
      final acct = deriveCajitaAccount(c.mnemonic!, passphrase: pass, addressIndex: 0);
      c.decoyAddress = acct.address;
      c.decoyFingerprint = acct.fingerprint;
    }
    return c;
  }

  /// Tasa informal CUP/USD del mes actual (`salto`), para calcular "≈ N CUP" en las tiendas de Balsa.
  int get currentCupRate {
    final s = chapter.salary;
    if (s != null) {
      final r = s.rateAt(state.momentId);
      if (r != null && r > 0) return r.round();
      final bySalto = switch (salto) {
        1 => '2026-06',
        2 => '2026-09',
        _ => '2026-03',
      };
      final m = s.moments.where((x) => x.id.startsWith(bySalto)).firstOrNull;
      if (m != null && m.rate > 0) return m.rate.round();
    }
    return switch (salto) {
      1 => 590,
      2 => 730,
      _ => 515,
    };
  }

  // --- Balsa: Buscar (specs/08-the-fortress.md §9.7 y §15.8b) ---

  /// Búsquedas declaradas en el guion del capítulo.
  List<WebSearch> get browserSearches => chapter.phone.webSearches;

  /// Búsqueda activa en pantalla de resultados de Balsa, si hay una abierta.
  WebSearch? get activeBrowserSearch => chapter.phone.search(browserSearchId);

  /// Ejecuta una búsqueda declarada por [searchId] y abre su pantalla de resultados.
  bool browserSearch(String searchId) {
    if (phase != Phase.story || scene.kind != 'phone') return false;
    final search = chapter.phone.search(searchId);
    if (search == null || !isInstalled('browser')) return false;
    if (screenApp != 'browser') {
      _browserFrom = (app: screenApp, chat: openChatKey);
      _browserHistory.clear();
    }
    browserSearchId = searchId;
    browserUrl = null;
    browserMissing = null;
    browserBarOpen = false;
    screenApp = 'browser';
    openChatKey = null;
    if (!state.offline && awaits(AwaitKind.browserSearch) && pendingAwait!.value == searchId) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
    return true;
  }

  /// Confirma en la cadena el pago on-chain pendiente si su comisión llega a la raya de la cola.
  void _applyFortressBlock() {
    final c = state.cajita;
    final tx = c?.lastTx;
    if (c == null || tx == null || tx.confirmed) return;
    if (tx.feeRate < mempoolFloor) return;
    final height = state.chain.tip ?? 1;
    c.lastTx = tx.copyWith(blockHeight: height);
    if (tx.to == 'cajita') {
      if (c.pendingInSats > 0) {
        c.balanceSats += c.pendingInSats;
        c.pendingInSats = 0;
      }
      for (var i = c.movements.length - 1; i >= 0; i--) {
        if (!c.movements[i].confirmed && c.movements[i].incoming) {
          c.movements[i] = c.movements[i].copyWith(blockHeight: height);
          break;
        }
      }
    } else if (tx.to == 'pequena') {
      if (c.decoyPendingInSats > 0) {
        c.decoyBalanceSats += c.decoyPendingInSats;
        c.decoyPendingInSats = 0;
      }
      for (var i = c.decoyMovements.length - 1; i >= 0; i--) {
        if (!c.decoyMovements[i].confirmed && c.decoyMovements[i].incoming) {
          c.decoyMovements[i] = c.decoyMovements[i].copyWith(blockHeight: height);
          break;
        }
      }
    } else if (tx.to == 'naranjita') {
      // El pago de prueba de la cajita a Naranjita On-chain entra en el bloque.
      final w = state.naranjita;
      if (w != null) {
        w.movements.add(
          NaranjitaMovement(
            tx.amount,
            confirmed: true,
            day: chapter.number,
            clock: state.clock,
            height: height,
            addressIndex: w.addressIndex,
            seq: ++w.seq,
          ),
        );
      }
      for (var i = c.movements.length - 1; i >= 0; i--) {
        if (!c.movements[i].confirmed && !c.movements[i].incoming) {
          c.movements[i] = c.movements[i].copyWith(blockHeight: height, feeRate: tx.feeRate, feeSats: tx.feeSats);
          break;
        }
      }
    }
  }

  // --- Acciones de Naranjita 1.5 y la cajita ---

  /// Copia la dirección de recibir de una cuenta de solo mirar (`cajita` o `pequena`).
  void copyCajitaAddress([String id = 'cajita']) {
    final c = id == 'pequena' ? ensureDecoyWallet() : ensureCajitaWallet();
    final a = id == 'pequena' ? c.decoyAddress : c.address;
    if (phase != Phase.story || a == null) return;
    clipboard = a;
    if (awaits(AwaitKind.copyAddress) && (pendingAwait!.value == null || pendingAwait!.value == id)) {
      _storyHere();
      _finishLine();
    } else {
      _changed();
    }
  }

  /// Enchufa el cable de la cajita (`await: hw_cable`).
  bool hwConnectCable() {
    if (phase != Phase.story) return false;
    ensureCajitaWallet().connected = true;
    if (awaits(AwaitKind.hwCable)) {
      _storyHere();
      _finishLine();
      return true;
    }
    _changed();
    return true;
  }

  /// Activa la contraseña extra en la cajita (`await: hw_passphrase_on`).
  bool hwEnablePassphrase() {
    if (phase != Phase.story) return false;
    cajita.passphraseOn = true;
    if (awaits(AwaitKind.hwPassphraseOn)) {
      _storyHere();
      _finishLine();
      return true;
    }
    _changed();
    return true;
  }

  /// Añade la cajita (o la cuenta señuelo `pequena` en cap. 9) en modo solo mirar a Naranjita (`await: hw_add`).
  bool hwAddToWallet([String? name, String? id]) {
    if (phase != Phase.story) return false;
    final spec = awaits(AwaitKind.hwAdd) && pendingAwait!.data is HwAddAwait
        ? pendingAwait!.data as HwAddAwait
        : null;
    final targetId = id ?? spec?.id ?? 'cajita';
    if (targetId == 'pequena') {
      final c = ensureDecoyWallet();
      if (name != null && name.trim().isNotEmpty) {
        c.decoyName = name.trim();
      } else if (spec?.name case final nm?) {
        c.decoyName = nm;
      }
      c.decoyAdded = true;
    } else {
      final c = ensureCajitaWallet();
      if (name != null && name.trim().isNotEmpty) c.hwName = name.trim();
      c.addedToNaranjita = true;
    }
    if (awaits(AwaitKind.hwAdd) && (spec?.id == null || spec!.id == targetId)) {
      _storyHere();
      _finishLine();
      return true;
    }
    _changed();
    return true;
  }

  /// Quita una tarjeta de solo mirar (`cajita` o `pequena`) de Naranjita (`await: hw_remove`).
  bool hwRemoveFromWallet([String id = 'cajita']) {
    if (id == 'pequena') {
      cajita.decoyAdded = false;
    } else {
      cajita.addedToNaranjita = false;
    }
    if (phase == Phase.story &&
        awaits(AwaitKind.hwRemove) &&
        (pendingAwait!.value == null || pendingAwait!.value == id)) {
      _storyHere();
      _finishLine();
      return true;
    }
    _changed();
    return false;
  }

  /// Escribe la contraseña extra (real o señuelo) en la cajita (`await: hw_passphrase`).
  bool hwSubmitPassphrase(String passphrase) {
    if (phase != Phase.story) return false;
    final clean = passphrase.trim();
    if (clean.isEmpty) return false;
    final spec = awaits(AwaitKind.hwPassphrase) && pendingAwait!.data is HwPassphraseAwait
        ? pendingAwait!.data as HwPassphraseAwait
        : null;
    final role = spec?.role ?? 'decoy';
    if (role == 'decoy') {
      final c = ensureCajitaWallet();
      c.decoyPassphrase = clean;
      final acct = deriveCajitaAccount(c.mnemonic!, passphrase: clean, addressIndex: 0);
      c
        ..decoyAddress = acct.address
        ..decoyFingerprint = acct.fingerprint
        ..unlocked = true
        ..activeFingerprint = acct.fingerprint;
    } else {
      final c = ensureCajitaWallet();
      c.passphrase = clean;
      final acct = deriveCajitaAccount(c.mnemonic!, passphrase: clean, addressIndex: c.addressIndex);
      c
        ..address = acct.address
        ..watchFingerprint = acct.fingerprint
        ..unlocked = true
        ..activeFingerprint = acct.fingerprint;
    }
    if (awaits(AwaitKind.hwPassphrase)) {
      _storyHere();
      _finishLine();
      return true;
    }
    _changed();
    return true;
  }

  /// Reabre la cajita en modo sin guardar (`await: hw_temporal` en cap. 9).
  bool hwCompleteTemporal() {
    if (phase != Phase.story) return false;
    final c = ensureCajitaWallet();
    c
      ..connected = true
      ..unlocked = true
      ..temporaryOpen = true
      ..activeFingerprint = c.watchFingerprint;
    if (awaits(AwaitKind.hwTemporal)) {
      _storyHere();
      _finishLine();
      return true;
    }
    _changed();
    return true;
  }

  /// Pone el PIN nuevo en la cajita (`await: hw_pin`).
  bool hwSetPin() {
    if (phase != Phase.story) return false;
    final c = ensureCajitaWallet();
    c
      ..pinSet = true
      ..unlocked = true
      ..activeFingerprint = c.watchFingerprint;
    if (awaits(AwaitKind.hwPin)) {
      _storyHere();
      _finishLine();
      return true;
    }
    _changed();
    return true;
  }

  /// Comprueba la dirección en la pantalla de la cajita (`await: hw_receive_check`).
  bool hwConfirmReceiveAddress() {
    if (phase != Phase.story) return false;
    if (awaits(AwaitKind.hwReceiveCheck)) {
      _storyHere();
      _finishLine();
      return true;
    }
    return false;
  }

  /// Intenta abrir la cajita con el PIN (`await: hw_unlock`).
  bool hwUnlock() {
    if (phase != Phase.story) return false;
    final c = ensureCajitaWallet();
    if (state.cajitaServer == 'up') {
      c
        ..unlocked = true
        ..activeFingerprint = c.watchFingerprint;
    }
    if (awaits(AwaitKind.hwUnlock)) {
      _storyHere();
      _finishLine();
      return true;
    }
    _changed();
    return true;
  }

  /// Restablece la cajita (`await: hw_reset`): borra el PIN y desactiva la contraseña extra.
  bool hwReset() {
    if (phase != Phase.story) return false;
    cajita
      ..pinSet = false
      ..passphraseOn = false
      ..unlocked = false
      ..temporaryOpen = false
      ..activeFingerprint = null
      ..mode = 'temporary';
    if (awaits(AwaitKind.hwReset)) {
      _storyHere();
      _finishLine();
      return true;
    }
    _changed();
    return true;
  }

  /// Desenchufa el cable de la cajita (`await: hw_unplug`).
  bool hwUnplug() {
    if (phase != Phase.story) return false;
    cajita
      ..connected = false
      ..unlocked = false
      ..temporaryOpen = false
      ..activeFingerprint = null;
    if (awaits(AwaitKind.hwUnplug)) {
      _storyHere();
      _finishLine();
      return true;
    }
    _changed();
    return true;
  }

  /// Aviso al intentar elegir "Sale de: On-chain" con saldo 0 en la cadena.
  void naranjitaWrongSource() {
    final t = chapter.naranjita?.thoughtWrongSource;
    if (t != null) {
      _thoughtQueue.add(t);
      _changed();
    }
  }

  /// Importe sugerido en Enviar › On-chain según el `await` actual.
  int? get onchainSuggestAmount {
    if (awaits(AwaitKind.sendOnchain)) return (pendingAwait!.data as SendOnchainAwait).amount;
    return null;
  }

  /// Importe y dirección sugeridos en Cambiar (swap Lightning ↔ On-chain) según el `await` actual.
  int? get swapSuggestAmount {
    if (awaits(AwaitKind.swap)) return (pendingAwait!.data as SwapAwait).amount;
    return null;
  }

  String? get swapSuggestDirection {
    if (awaits(AwaitKind.swap)) return (pendingAwait!.data as SwapAwait).direction;
    return null;
  }

  /// Cambia sats entre Lightning y On-chain dentro de Naranjita 1.5 (`await: swap`).
  bool swapSats({required String direction, required int amount}) {
    if (phase != Phase.story || amount <= 0) return false;
    final w = state.naranjita;
    final ch = w?.channel;
    if (w == null || ch == null) return false;
    if (direction == 'ln_to_onchain') {
      if (ch.local < amount) return false;
      ch.local = (ch.local - amount).clamp(0, ch.capacity);
      w.movements.add(
        NaranjitaMovement(
          amount,
          confirmed: true,
          day: chapter.number,
          clock: state.clock,
          height: state.chain.tip,
          addressIndex: w.addressIndex,
          seq: ++w.seq,
        ),
      );
    } else if (direction == 'onchain_to_ln') {
      if (w.balance < amount || w.lightning.receivable < amount) return false;
      w.movements.add(
        NaranjitaMovement(
          -amount,
          confirmed: true,
          day: chapter.number,
          clock: state.clock,
          height: state.chain.tip,
          addressIndex: w.addressIndex,
          seq: ++w.seq,
        ),
      );
      ch.local = (ch.local + amount).clamp(0, ch.capacity);
    } else {
      return false;
    }
    if (awaits(AwaitKind.swap)) {
      final spec = pendingAwait!.data as SwapAwait;
      if (spec.direction == direction && spec.amount == amount) {
        _storyHere();
        _finishLine();
        return true;
      }
    }
    _changed();
    return true;
  }

  /// Envía un pago on-chain (`await: send_onchain`).
  bool sendOnchain({
    required String to,
    required int amount,
    required String source,
    required String fee,
  }) {
    if (phase != Phase.story || !awaits(AwaitKind.sendOnchain)) return false;
    final spec = pendingAwait!.data as SendOnchainAwait;
    if (spec.to != to || spec.amount != amount) return false;
    if (spec.source != source) {
      if (spec.to == 'pequena') {
        final t = chapter.naranjita?.thoughtDecoyWrongSource;
        if (t != null) {
          _thoughtQueue.add(t);
          _changed();
        }
      }
      return false;
    }
    if (spec.fee != fee) {
      state.vars.addAll(spec.feeWrongSet);
      final GText? t;
      if (spec.to == 'pequena') {
        t = chapter.naranjita?.thoughtDecoyFeeTooHigh ?? chapter.naranjita?.thoughtFeeTooHigh;
      } else if (fee == 'low' && spec.fee != 'low') {
        t = chapter.naranjita?.thoughtFeeTooLow ?? chapter.naranjita?.thoughtFeeTooHigh;
      } else {
        t = chapter.naranjita?.thoughtFeeTooHigh;
      }
      if (t != null) _thoughtQueue.add(t);
      _changed();
      return false;
    }
    final vsize = chapter.naranjita?.onchainVsize ?? 140;
    final rate = _feeRateFor(fee);
    final feeSats = rate * vsize;
    final c = to == 'pequena' ? ensureDecoyWallet() : ensureCajitaWallet();
    final destAddr = switch (to) {
      'cajita' => c.address,
      'pequena' => c.decoyAddress,
      _ => state.naranjita?.address,
    };
    c.lastTx = PendingOnchainTx(
      amount: amount,
      feeRate: rate,
      feeSats: feeSats,
      to: to,
      source: source,
      toAddress: destAddr,
    );
    if (source == 'lightning') {
      // Cambio atómico desde Lightning: baja el agua del cubo y sube el hueco (spec §9.2 y §11.1).
      final ch = state.naranjita?.channel;
      if (ch != null) {
        ch.local = (ch.local - amount - feeSats).clamp(0, ch.capacity);
      }
    } else if (source == 'onchain') {
      final w = state.naranjita;
      if (w != null) {
        w.movements.add(
          NaranjitaMovement(
            -(amount + feeSats),
            confirmed: true,
            day: chapter.number,
            clock: state.clock,
            height: state.chain.tip,
            addressIndex: w.addressIndex,
            seq: ++w.seq,
          ),
        );
      }
    }
    if (to == 'cajita') {
      c.pendingInSats += amount;
      c.movements.add(
        CajitaMovement(
          amount: amount,
          incoming: true,
          feeRate: rate,
          feeSats: feeSats,
          fromLightning: source == 'lightning',
        ),
      );
    } else if (to == 'pequena') {
      c.decoyPendingInSats += amount;
      c.decoyMovements.add(
        CajitaMovement(
          amount: amount,
          incoming: true,
          feeRate: rate,
          feeSats: feeSats,
        ),
      );
    } else if (source == 'cajita') {
      c.balanceSats = (c.balanceSats - amount - feeSats).clamp(0, c.balanceSats);
      c.movements.add(
        CajitaMovement(amount: amount, incoming: false, feeRate: rate, feeSats: feeSats),
      );
    }
    _storyHere();
    _finishLine();
    return true;
  }

  /// Acelera el pago pendiente (`await: accelerate`).
  bool accelerateOnchain(String fee) {
    if (phase != Phase.story || !awaits(AwaitKind.accelerate)) return false;
    final spec = pendingAwait!.data as AccelerateAwait;
    if (spec.fee != fee) {
      if (spec.highThink != null) _thoughtQueue.add(spec.highThink!);
      _changed();
      return false;
    }
    final vsize = chapter.naranjita?.onchainVsize ?? 140;
    final rate = _feeRateFor(fee);
    final newFeeSats = rate * vsize;
    final c = cajita;
    if (c.lastTx != null && !c.lastTx!.confirmed) {
      final deltaFee = newFeeSats - c.lastTx!.feeSats;
      if (c.lastTx!.source == 'cajita' && deltaFee > 0) {
        c.balanceSats = (c.balanceSats - deltaFee).clamp(0, c.balanceSats);
      }
      c.lastTx = c.lastTx!.copyWith(feeRate: rate, feeSats: newFeeSats);
      for (var i = c.movements.length - 1; i >= 0; i--) {
        if (!c.movements[i].confirmed && !c.movements[i].incoming) {
          c.movements[i] = c.movements[i].copyWith(feeRate: rate, feeSats: newFeeSats);
          break;
        }
      }
    }
    _storyHere();
    _finishLine();
    return true;
  }

  /// Firma un pago con la cajita (`await: sign`).
  bool signWithCajita() {
    if (phase != Phase.story || !awaits(AwaitKind.sign)) return false;
    _storyHere();
    _finishLine();
    return true;
  }

  /// Completa un minijuego del capítulo 8 actualizando el estado coherente de la cajita.
  void completeFortressMinigame([Map<String, int> vars = const {}]) {
    final mg = minigame;
    if (mg == null) return;
    state.vars.addAll(vars);
    if (mg is HwSetupSpec && mg.phase == 'create') {
      final c = ensureCajitaWallet();
      c
        ..connected = true
        ..passphraseOn = true;
    } else if (mg is SignSpec) {
      // Registra el envío de prueba de 1 000 sats a Naranjita (2 sat/vB = 280 sats, cola full).
      final c = ensureCajitaWallet();
      final feeSats = 2 * (chapter.naranjita?.onchainVsize ?? 140);
      c
        ..balanceSats = (c.balanceSats - mg.txAmount - feeSats).clamp(0, c.balanceSats)
        ..lastTx = PendingOnchainTx(
          amount: mg.txAmount,
          feeRate: 2,
          feeSats: feeSats,
          to: 'naranjita',
          source: 'cajita',
          toAddress: state.naranjita?.address,
        );
      c.movements.add(CajitaMovement(amount: mg.txAmount, incoming: false, feeRate: 2, feeSats: feeSats));
    } else if (mg is HwTemporalSpec) {
      final c = ensureCajitaWallet();
      c
        ..connected = true
        ..unlocked = true
        ..temporaryOpen = true
        ..activeFingerprint = c.watchFingerprint;
    } else if (mg is HwRestoreSpec) {
      final c = ensureCajitaWallet();
      c
        ..connected = true
        ..unlocked = true
        ..addedToNaranjita = true
        ..pinSet = c.mode == 'stored'
        ..activeFingerprint = c.watchFingerprint;
    }
    completeMinigame();
  }

  /// Completa el minijuego de la maleta (cap. 9) y guarda la lista "Antes de irme" en Mis notas.
  void completeLuggage(LuggageSpec spec) {
    state.checklistTitle = spec.checklistTitle;
    state.checklistItems
      ..clear()
      ..addAll([for (final e in spec.checklistItems) {'id': e.id, 'text': e.text}]);
    completeMinigame();
  }

  int _feeRateFor(String fee) {
    final full = state.mempoolState == 'full';
    return switch (fee) {
      'low' => full ? 2 : 1,
      'normal' => full ? 4 : 2,
      'high' => full ? 8 : 4,
      _ => full ? 2 : 1,
    };
  }
}

// Estado de la hardware wallet ("la cajita") y del pago on-chain pendiente (capítulo 8,
// specs/08-the-fortress.md §8.3, §9.3, §9.6 y §15). Dart puro: sin dependencias de Flutter.

/// Un movimiento en la tarjeta de la cajita (entrante o saliente, pendiente o confirmado).
class CajitaMovement {
  const CajitaMovement({
    required this.amount,
    required this.incoming,
    this.feeRate,
    this.feeSats,
    this.blockHeight,
    this.fromLightning = false,
  });

  /// Sats recibidos (si [incoming]) o enviados (si ![incoming], sin incluir la comisión).
  final int amount;
  final bool incoming;
  final int? feeRate;
  final int? feeSats;

  /// Altura del bloque en que entró. Null mientras sigue pendiente en la cola.
  final int? blockHeight;

  /// Si salió de Lightning (cambio atómico del nodo de Naranjita: no tiene Acelerar).
  final bool fromLightning;

  bool get confirmed => blockHeight != null;

  CajitaMovement copyWith({int? feeRate, int? feeSats, int? blockHeight}) => CajitaMovement(
    amount: amount,
    incoming: incoming,
    feeRate: feeRate ?? this.feeRate,
    feeSats: feeSats ?? this.feeSats,
    blockHeight: blockHeight ?? this.blockHeight,
    fromLightning: fromLightning,
  );

  Map<String, Object?> toJson() => {
    'amount': amount,
    'in': incoming,
    'fee_rate': ?feeRate,
    'fee_sats': ?feeSats,
    'block': ?blockHeight,
    if (fromLightning) 'from_ln': true,
  };

  static CajitaMovement? fromJson(Map? j) {
    if (j == null) return null;
    try {
      return CajitaMovement(
        amount: (j['amount'] as num).toInt(),
        incoming: j['in'] == true,
        feeRate: (j['fee_rate'] as num?)?.toInt(),
        feeSats: (j['fee_sats'] as num?)?.toInt(),
        blockHeight: (j['block'] as num?)?.toInt(),
        fromLightning: j['from_ln'] == true,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Un pago on-chain enviado en el capítulo 8 (pendiente en la mempool o ya confirmado).
class PendingOnchainTx {
  const PendingOnchainTx({
    required this.amount,
    required this.feeRate,
    required this.feeSats,
    required this.to,
    required this.source,
    this.blockHeight,
    this.toAddress,
  });

  final int amount;
  final int feeRate;
  final int feeSats;
  final String to;
  final String source;

  /// Altura del bloque en que entró. Null mientras sigue pendiente en la cola.
  final int? blockHeight;

  /// Dirección de destino concreta (opcional, para mostrar en Resumen y firma).
  final String? toAddress;

  bool get confirmed => blockHeight != null;

  PendingOnchainTx copyWith({int? feeRate, int? feeSats, int? blockHeight, String? toAddress}) => PendingOnchainTx(
    amount: amount,
    feeRate: feeRate ?? this.feeRate,
    feeSats: feeSats ?? this.feeSats,
    to: to,
    source: source,
    blockHeight: blockHeight ?? this.blockHeight,
    toAddress: toAddress ?? this.toAddress,
  );

  Map<String, Object?> toJson() => {
    'amount': amount,
    'fee_rate': feeRate,
    'fee_sats': feeSats,
    'to': to,
    'source': source,
    'block': ?blockHeight,
    'to_address': ?toAddress,
  };

  static PendingOnchainTx? fromJson(Map? j) {
    if (j == null) return null;
    try {
      return PendingOnchainTx(
        amount: (j['amount'] as num).toInt(),
        feeRate: (j['fee_rate'] as num).toInt(),
        feeSats: (j['fee_sats'] as num).toInt(),
        to: '${j['to'] ?? ''}',
        source: '${j['source'] ?? ''}',
        blockHeight: (j['block'] as num?)?.toInt(),
        toAddress: j['to_address'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Estado persistible de la cajita (se hereda entre capítulos a partir del capítulo 8).
class CajitaState {
  CajitaState({
    this.mode = 'stored',
    this.pinSet = false,
    this.passphraseOn = false,
    this.connected = false,
    this.unlocked = false,
    this.temporaryOpen = false,
    this.addedToNaranjita = false,
    this.balanceSats = 0,
    this.pendingInSats = 0,
    this.lastTx,
    this.mnemonic,
    this.passphrase,
    this.watchFingerprint,
    this.activeFingerprint,
    this.addressIndex = 0,
    this.address,
    this.hwName = 'Cajita',
    List<CajitaMovement>? movements,
    this.decoyPassphrase,
    this.decoyAdded = false,
    this.decoyName = 'Pequeña',
    this.decoyBalanceSats = 0,
    this.decoyPendingInSats = 0,
    this.decoyAddress,
    this.decoyFingerprint,
    List<CajitaMovement>? decoyMovements,
  }) : movements = movements ?? [],
       decoyMovements = decoyMovements ?? [];

  /// `stored` (con PIN) o `temporary` (sin guardar). Coincide con `cajita_modo`.
  String mode;

  /// Si tiene semilla y PIN guardados dentro (`cajita_pin_set`).
  bool pinSet;

  /// Si pide la contraseña extra siempre (`cajita_passphrase_on`).
  bool passphraseOn;

  /// Si el cable está enchufado al teléfono ahora mismo.
  bool connected;

  /// Si la cajita está abierta en esta sesión.
  bool unlocked;

  /// Si está abierta sin guardar (hasta desenchufar).
  bool temporaryOpen;

  /// Si Naranjita ya la tiene añadida en modo solo mirar.
  bool addedToNaranjita;

  /// Saldo confirmado en la cajita (sats).
  int balanceSats;

  /// Saldo entrante pendiente de confirmación (sats).
  int pendingInSats;

  /// Último pago on-chain (pendiente o confirmado), para La Cola (`your_tx`) y Acelerar.
  PendingOnchainTx? lastTx;

  /// Semilla BIP-39 de 12 palabras de la cajita (propia, distinta de la de Naranjita).
  String? mnemonic;

  /// Contraseña extra elegida por el jugador (solo minúsculas a-z, 8 a 16 letras).
  String? passphrase;

  /// Huella de 8 hex de la cuenta de solo mirar añadida a Naranjita.
  String? watchFingerprint;

  /// Huella de 8 hex de la sesión abierta actualmente en la cajita.
  String? activeFingerprint;

  /// Índice de dirección de recibir (`m/84'/1'/0'/0/[addressIndex]`).
  int addressIndex;

  /// Dirección `bcrt1q…` derivada en caché para el modo solo mirar.
  String? address;

  /// Nombre con el que aparece la tarjeta en Naranjita (por defecto "Cajita").
  String hwName;

  /// Movimientos de la tarjeta Cajita (el más antiguo primero).
  final List<CajitaMovement> movements;

  // Capítulo 9: wallet de señuelo ("Pequeña"), mismas 12 palabras con otra contraseña extra.
  String? decoyPassphrase;
  bool decoyAdded;
  String decoyName;
  int decoyBalanceSats;
  int decoyPendingInSats;
  String? decoyAddress;
  String? decoyFingerprint;
  final List<CajitaMovement> decoyMovements;

  /// Cantidad de pagos pendientes en la tarjeta de la cajita.
  int get pendingCount => movements.where((m) => !m.confirmed).length;

  /// ¿La cajita abierta coincide con la tarjeta de solo mirar en Naranjita?
  bool get matchesWatchOnly =>
      watchFingerprint == null || activeFingerprint == null || watchFingerprint == activeFingerprint;

  CajitaState copy() => CajitaState(
    mode: mode,
    pinSet: pinSet,
    passphraseOn: passphraseOn,
    connected: connected,
    unlocked: unlocked,
    temporaryOpen: temporaryOpen,
    addedToNaranjita: addedToNaranjita,
    balanceSats: balanceSats,
    pendingInSats: pendingInSats,
    lastTx: lastTx?.copyWith(),
    mnemonic: mnemonic,
    passphrase: passphrase,
    watchFingerprint: watchFingerprint,
    activeFingerprint: activeFingerprint,
    addressIndex: addressIndex,
    address: address,
    hwName: hwName,
    movements: [for (final m in movements) m.copyWith()],
    decoyPassphrase: decoyPassphrase,
    decoyAdded: decoyAdded,
    decoyName: decoyName,
    decoyBalanceSats: decoyBalanceSats,
    decoyPendingInSats: decoyPendingInSats,
    decoyAddress: decoyAddress,
    decoyFingerprint: decoyFingerprint,
    decoyMovements: [for (final m in decoyMovements) m.copyWith()],
  );

  Map<String, Object?> toJson() => {
    'mode': mode,
    if (pinSet) 'pin_set': true,
    if (passphraseOn) 'passphrase_on': true,
    if (connected) 'connected': true,
    if (unlocked) 'unlocked': true,
    if (temporaryOpen) 'temporary_open': true,
    if (addedToNaranjita) 'added': true,
    if (balanceSats != 0) 'balance': balanceSats,
    if (pendingInSats != 0) 'pending_in': pendingInSats,
    'last_tx': ?lastTx?.toJson(),
    'mnemonic': ?mnemonic,
    'passphrase': ?passphrase,
    'watch_fp': ?watchFingerprint,
    'active_fp': ?activeFingerprint,
    if (addressIndex != 0) 'ai': addressIndex,
    'address': ?address,
    if (hwName != 'Cajita') 'hw_name': hwName,
    if (movements.isNotEmpty) 'movements': [for (final m in movements) m.toJson()],
    'decoy_pass': ?decoyPassphrase,
    if (decoyAdded) 'decoy_added': true,
    if (decoyName != 'Pequeña') 'decoy_name': decoyName,
    if (decoyBalanceSats != 0) 'decoy_balance': decoyBalanceSats,
    if (decoyPendingInSats != 0) 'decoy_pending_in': decoyPendingInSats,
    'decoy_address': ?decoyAddress,
    'decoy_fp': ?decoyFingerprint,
    if (decoyMovements.isNotEmpty) 'decoy_movements': [for (final m in decoyMovements) m.toJson()],
  };

  static CajitaState fromJson(Map j) => CajitaState(
    mode: j['mode'] == 'temporary' ? 'temporary' : 'stored',
    pinSet: j['pin_set'] == true,
    passphraseOn: j['passphrase_on'] == true,
    connected: j['connected'] == true,
    unlocked: j['unlocked'] == true,
    temporaryOpen: j['temporary_open'] == true,
    addedToNaranjita: j['added'] == true,
    balanceSats: (j['balance'] as num?)?.toInt() ?? 0,
    pendingInSats: (j['pending_in'] as num?)?.toInt() ?? 0,
    lastTx: PendingOnchainTx.fromJson(j['last_tx'] as Map?),
    mnemonic: j['mnemonic'] as String?,
    passphrase: j['passphrase'] as String?,
    watchFingerprint: j['watch_fp'] as String?,
    activeFingerprint: j['active_fp'] as String?,
    addressIndex: (j['ai'] as num?)?.toInt() ?? 0,
    address: j['address'] as String?,
    hwName: (j['hw_name'] as String?) ?? 'Cajita',
    movements: [
      for (final raw in (j['movements'] as List? ?? const [])) ?CajitaMovement.fromJson(raw as Map?),
    ],
    decoyPassphrase: j['decoy_pass'] as String?,
    decoyAdded: j['decoy_added'] == true,
    decoyName: (j['decoy_name'] as String?) ?? 'Pequeña',
    decoyBalanceSats: (j['decoy_balance'] as num?)?.toInt() ?? 0,
    decoyPendingInSats: (j['decoy_pending_in'] as num?)?.toInt() ?? 0,
    decoyAddress: j['decoy_address'] as String?,
    decoyFingerprint: j['decoy_fp'] as String?,
    decoyMovements: [
      for (final raw in (j['decoy_movements'] as List? ?? const [])) ?CajitaMovement.fromJson(raw as Map?),
    ],
  );
}

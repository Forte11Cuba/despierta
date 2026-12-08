// Estado de Naranjita que se guarda con la partida y pasa de un capítulo al siguiente
// (specs/01-melting-money.md §7 y §13): la semilla, la dirección derivada, si ya se pasó la
// bienvenida y los movimientos. Dart puro.

/// Un movimiento entrante. En la versión 1.0 todo es simulado en el teléfono (`receive`/`confirm`).
class NaranjitaMovement {
  NaranjitaMovement(this.sats, {this.confirmed = false});

  final int sats;
  bool confirmed;

  NaranjitaMovement copy() => NaranjitaMovement(sats, confirmed: confirmed);

  Map<String, Object?> toJson() => {'sats': sats, 'ok': confirmed};

  static NaranjitaMovement fromJson(Map j) =>
      NaranjitaMovement((j['sats'] as num).toInt(), confirmed: (j['ok'] as bool?) ?? false);
}

class NaranjitaState {
  NaranjitaState({required this.mnemonic, this.address, this.welcomed = false, List<NaranjitaMovement>? movements})
    : movements = movements ?? [];

  /// Semilla BIP39 de 12 palabras, generada en el teléfono al instalar. En el capítulo 1 no se
  /// muestra ni se nombra. Es la fuente de verdad: la dirección se puede volver a derivar.
  final String mnemonic;

  /// Dirección de recibir (`m/84'/1'/0'/0/0`, `bcrt1q…`). Caché de la derivación: null mientras se
  /// calcula (tarda un poco en un teléfono de gama baja) o si el guardado no la trae.
  String? address;

  /// Ya se tocó **Empezar** en la bienvenida.
  bool welcomed;

  /// Movimientos, el más antiguo primero.
  final List<NaranjitaMovement> movements;

  /// Saldo: solo lo confirmado.
  int get balance => movements.where((m) => m.confirmed).fold(0, (a, m) => a + m.sats);

  /// Último movimiento pendiente, si lo hay.
  NaranjitaMovement? get lastPending => movements.where((m) => !m.confirmed).lastOrNull;

  NaranjitaState copy() => NaranjitaState(
    mnemonic: mnemonic,
    address: address,
    welcomed: welcomed,
    movements: [for (final m in movements) m.copy()],
  );

  Map<String, Object?> toJson() => {
    'mnemonic': mnemonic,
    'address': address,
    'welcomed': welcomed,
    'movements': [for (final m in movements) m.toJson()],
  };

  static NaranjitaState fromJson(Map j) => NaranjitaState(
    mnemonic: j['mnemonic'] as String,
    address: j['address'] as String?,
    welcomed: (j['welcomed'] as bool?) ?? false,
    movements: [for (final m in (j['movements'] as List? ?? const [])) NaranjitaMovement.fromJson(m as Map)],
  );
}

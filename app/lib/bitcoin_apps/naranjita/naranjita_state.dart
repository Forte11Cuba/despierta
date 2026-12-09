// Estado de Naranjita que se guarda con la partida y pasa de un capítulo al siguiente
// (specs/01-melting-money.md §7, 02-everyones-ledger.md §7 y 03-twelve-words.md §7): la semilla,
// la dirección derivada, si ya se pasó la bienvenida, la versión instalada, los movimientos, la
// cadena simulada de la 1.1 y, desde la 1.2, la copia de seguridad (la hoja), las huellas de las
// semillas que generó el juego y lo que "está en la cadena" de cada una. Dart puro.
//
// Seguridad (script.md §2.5, notas del capítulo 3): para comprobar una recuperación no se guarda
// otra copia de la semilla, solo su huella. La hoja (las palabras que el jugador copió en el
// minijuego) es un objeto del juego: se guarda en la partida, como la semilla, en el
// almacenamiento privado y excluida de la copia de seguridad de Android.

import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'naranjita_chain.dart';

/// Huella de una semilla: un hash con etiqueta (no permite recuperar la semilla).
String seedPrint(String mnemonic) => sha256
    .convert(utf8.encode('despierta/print/${mnemonic.trim().toLowerCase().split(RegExp(r'\s+')).join(' ')}'))
    .toString();

/// Un movimiento entrante. Todo es simulado en el teléfono (`receive`/`confirm`/`block`).
class NaranjitaMovement {
  NaranjitaMovement(this.sats, {this.confirmed = false, this.day, this.clock, this.height, this.addressIndex});

  final int sats;
  bool confirmed;

  /// Capítulo (un capítulo es un día) y hora de la barra de estado al recibirlo: la fecha de los
  /// Detalles. Null en partidas guardadas antes de la 1.1.
  final int? day;
  final String? clock;

  /// Bloque en el que entró (1.1). Null mientras no hay cadena (1.0) o si está pendiente.
  int? height;

  /// Dirección (índice de `m/84'/1'/0'/0/i`) que recibió el pago (1.2).
  final int? addressIndex;

  NaranjitaMovement copy() =>
      NaranjitaMovement(sats, confirmed: confirmed, day: day, clock: clock, height: height, addressIndex: addressIndex);

  Map<String, Object?> toJson() => {
    'sats': sats,
    'ok': confirmed,
    if (day != null) 'day': day,
    if (clock != null) 'clock': clock,
    if (height != null) 'height': height,
    if (addressIndex != null) 'ai': addressIndex,
  };

  static NaranjitaMovement fromJson(Map j) => NaranjitaMovement(
    (j['sats'] as num).toInt(),
    confirmed: (j['ok'] as bool?) ?? false,
    day: (j['day'] as num?)?.toInt(),
    clock: j['clock'] as String?,
    height: (j['height'] as num?)?.toInt(),
    addressIndex: (j['ai'] as num?)?.toInt(),
  );
}

/// Resultado de **Recuperar una wallet**.
enum RestoreResult { ok, invalid, notThisWallet }

class NaranjitaState {
  NaranjitaState({
    this.mnemonic,
    this.address,
    this.welcomed = false,
    this.version = '1.0',
    this.whatsNewPending = false,
    this.tip,
    this.addressIndex = 0,
    this.verified = false,
    this.sheet,
    this.oldSheet,
    Set<String>? prints,
    this.backupPrint,
    Map<String, List<NaranjitaMovement>>? ledger,
    List<NaranjitaMovement>? movements,
  }) : movements = movements ?? [],
       prints = prints ?? {if (mnemonic != null) seedPrint(mnemonic)},
       ledger = ledger ?? {};

  /// Semilla BIP39 de 12 palabras, generada en el teléfono. Null sin wallet (la 1.2 recién
  /// instalada, o tras **Borrar la wallet de este teléfono**).
  String? mnemonic;

  bool get hasWallet => mnemonic != null;

  /// Dirección de recibir que se muestra (`m/84'/1'/0'/0/[addressIndex]`, `bcrt1q…`). Caché de la
  /// derivación: null mientras se calcula.
  String? address;

  /// Índice de la dirección de recibir. En la 1.2, cada pago recibido pasa a la siguiente.
  int addressIndex;

  /// Ya se tocó **Empezar** en la bienvenida (1.0 y 1.1).
  bool welcomed;

  /// Versión instalada ("1.0", "1.1", "1.2").
  String version;

  /// Se acaba de actualizar: al abrirla se ven las Novedades con **Seguir** (script.md §2.1).
  bool whatsNewPending;

  /// Altura del bloque más nuevo de la cadena (1.1). Null hasta que hace falta.
  int? tip;

  /// La copia de la semilla actual está comprobada (1.2).
  bool verified;

  /// "Tu hoja": las palabras que copió el jugador en el minijuego `backup` (la última hoja).
  List<String>? sheet;

  /// La hoja anterior, rota en pedacitos tras una copia corta (solo para el dibujo).
  List<String>? oldSheet;

  /// Huellas de las semillas que generó el juego en este teléfono: Recuperar solo acepta esas.
  final Set<String> prints;

  /// Huella de la última semilla respaldada (la que cumple `restore_wallet`).
  String? backupPrint;

  /// Lo que "está en la cadena" de cada semilla borrada (por su huella): sus movimientos vuelven
  /// al recuperarla.
  final Map<String, List<NaranjitaMovement>> ledger;

  /// Movimientos, el más antiguo primero.
  final List<NaranjitaMovement> movements;

  /// Saldo: solo lo confirmado.
  int get balance => movements.where((m) => m.confirmed).fold(0, (a, m) => a + m.sats);

  /// Último movimiento pendiente, si lo hay.
  NaranjitaMovement? get lastPending => movements.where((m) => !m.confirmed).lastOrNull;

  /// Último movimiento confirmado, si lo hay.
  NaranjitaMovement? get lastConfirmed => movements.where((m) => m.confirmed).lastOrNull;

  /// Ruta de la dirección de recibir actual.
  String get receivePathNow => "m/84'/1'/0'/0/$addressIndex";

  /// Confirmaciones de [m]: su bloque y todos los de encima (script.md §2.5). 0 si no está en un bloque.
  int confirmations(NaranjitaMovement m) {
    final h = m.height, t = tip;
    if (!m.confirmed || h == null || t == null) return 0;
    return t - h + 1;
  }

  /// Id de la transacción de [m] (64 hexadecimales), derivado de forma determinista.
  String txid(NaranjitaMovement m) => deriveTxid(mnemonic ?? '', movements.indexOf(m), m.sats);

  /// Pone la cadena (Naranjita 1.1) si aún no la hay: el último movimiento confirmado queda en un
  /// bloque derivado de la semilla, con [confirmations] confirmaciones; los anteriores, más abajo.
  void ensureChain(int confirmations) {
    if (tip != null) return;
    final last = lastConfirmed;
    if (last == null) return;
    final base = baseHeight(mnemonic ?? '');
    last.height = base;
    tip = base + confirmations - 1;
    final earlier = movements.where((m) => m.confirmed && m != last && m.height == null).toList();
    for (var i = 0; i < earlier.length; i++) {
      earlier[i].height = base - 6 * (earlier.length - i);
    }
  }

  bool get _blocks => !version.startsWith('1.0');

  /// `receive`: un movimiento entrante a la dirección actual. En la 1.2, la dirección siguiente
  /// queda para el próximo pago (devuelve true si hay que derivarla).
  bool receive(int sats, {int? day, String? clock}) {
    movements.add(NaranjitaMovement(sats, day: day, clock: clock, addressIndex: addressIndex));
    if (version.compareTo('1.2') >= 0) {
      addressIndex++;
      address = null;
      return true;
    }
    return false;
  }

  /// `confirm`: el último pendiente entra en el bloque siguiente, si hay cadena (desde la 1.1).
  void confirmLast() {
    final m = lastPending;
    if (m == null) return;
    m.confirmed = true;
    if (tip == null && _blocks) tip = baseHeight(mnemonic ?? '') + 300;
    if (tip != null) {
      tip = tip! + 1;
      m.height = tip;
    }
  }

  /// `block: n`: llegan n bloques encima. Sin cadena, no hace nada.
  void addBlocks(int n) {
    if (tip != null) tip = tip! + n;
  }

  /// **Crear una wallet nueva** (1.2): semilla nueva, sin copia comprobada.
  void create(String newMnemonic) {
    mnemonic = newMnemonic;
    prints.add(seedPrint(newMnemonic));
    address = null;
    addressIndex = 0;
    verified = false;
    movements.clear();
  }

  /// La copia de la semilla actual está escrita y comprobada (fin del minijuego `backup`).
  void backedUp(List<String> words, {bool short = false}) {
    if (short && sheet != null) oldSheet = sheet;
    sheet = List.of(words);
    verified = true;
    if (mnemonic != null) backupPrint = seedPrint(mnemonic!);
  }

  /// **Borrar la wallet de este teléfono**: la semilla desaparece; sus movimientos siguen "en la
  /// cadena" (por su huella) para cuando se recupere.
  void wipe() {
    final m = mnemonic;
    if (m == null) return;
    ledger[seedPrint(m)] = [for (final x in movements) x.copy()];
    mnemonic = null;
    address = null;
    addressIndex = 0;
    verified = false;
    movements.clear();
  }

  /// **Recuperar una wallet** con [words]. Solo acepta una semilla que generó el juego aquí.
  RestoreResult restore(List<String> words, bool Function(String) valid) {
    final m = words.map((w) => w.trim().toLowerCase()).join(' ');
    if (!valid(m)) return RestoreResult.invalid;
    final p = seedPrint(m);
    if (!prints.contains(p)) return RestoreResult.notThisWallet;
    mnemonic = m;
    address = null;
    movements
      ..clear()
      ..addAll([for (final x in ledger[p] ?? const <NaranjitaMovement>[]) x.copy()]);
    addressIndex = version.compareTo('1.2') >= 0 ? movements.length : 0;
    verified = p == backupPrint;
    return RestoreResult.ok;
  }

  NaranjitaState copy() => NaranjitaState(
    mnemonic: mnemonic,
    address: address,
    welcomed: welcomed,
    version: version,
    whatsNewPending: whatsNewPending,
    tip: tip,
    addressIndex: addressIndex,
    verified: verified,
    sheet: sheet == null ? null : List.of(sheet!),
    oldSheet: oldSheet == null ? null : List.of(oldSheet!),
    prints: Set.of(prints),
    backupPrint: backupPrint,
    ledger: {
      for (final e in ledger.entries) e.key: [for (final m in e.value) m.copy()],
    },
    movements: [for (final m in movements) m.copy()],
  );

  Map<String, Object?> toJson() => {
    'mnemonic': mnemonic,
    'address': address,
    'welcomed': welcomed,
    'version': version,
    if (whatsNewPending) 'whats_new': true,
    if (tip != null) 'tip': tip,
    if (addressIndex != 0) 'ai': addressIndex,
    if (verified) 'verified': true,
    'sheet': ?sheet,
    'old_sheet': ?oldSheet,
    'prints': prints.toList(),
    'backup': ?backupPrint,
    if (ledger.isNotEmpty)
      'ledger': {
        for (final e in ledger.entries) e.key: [for (final m in e.value) m.toJson()],
      },
    'movements': [for (final m in movements) m.toJson()],
  };

  static NaranjitaState fromJson(Map j) => NaranjitaState(
    mnemonic: j['mnemonic'] as String?,
    address: j['address'] as String?,
    welcomed: (j['welcomed'] as bool?) ?? false,
    version: (j['version'] as String?) ?? '1.0',
    whatsNewPending: (j['whats_new'] as bool?) ?? false,
    tip: (j['tip'] as num?)?.toInt(),
    addressIndex: (j['ai'] as num?)?.toInt() ?? 0,
    verified: (j['verified'] as bool?) ?? false,
    sheet: (j['sheet'] as List?)?.cast<String>(),
    oldSheet: (j['old_sheet'] as List?)?.cast<String>(),
    prints: j['prints'] == null ? null : {...(j['prints'] as List).cast<String>()},
    backupPrint: j['backup'] as String?,
    ledger: {
      for (final e in ((j['ledger'] as Map?) ?? const {}).entries)
        '${e.key}': [for (final m in e.value as List) NaranjitaMovement.fromJson(m as Map)],
    },
    movements: [for (final m in (j['movements'] as List? ?? const [])) NaranjitaMovement.fromJson(m as Map)],
  );
}

// Estado de Naranjita que se guarda con la partida y pasa de un capítulo al siguiente
// (specs/01-melting-money.md §7, 02-everyones-ledger.md §7 y 03-twelve-words.md §7): la semilla,
// la dirección derivada, si ya se pasó la bienvenida, la versión instalada, los movimientos, la
// cadena simulada de la 1.1 y, desde la 1.2, la copia de seguridad (la hoja), las huellas de las
// semillas que generó el juego y lo que "está en la cadena" de cada una. Dart puro.
//
// La cadena (su altura) no es de la wallet: es de la partida ([SimChain], en `GameState`), y la
// comparten todas las wallets de la historia. Una wallet suelta (tests) tiene la suya.
//
// Seguridad (script.md §2.5, notas del capítulo 3): para comprobar una recuperación no se guarda
// otra copia de la semilla, solo su huella. La hoja (las palabras que el jugador copió en el
// minijuego) es un objeto del juego: se guarda en la partida, como la semilla, en el
// almacenamiento privado y excluida de la copia de seguridad de Android.
//
// Naranjita 1.3 (Lightning, lightning/ln_state.dart): el canal con el nodo de Naranjita, las
// facturas y los pagos van en [NaranjitaState.lightning]. Abrir el canal gasta de la cadena: es un
// movimiento de salida (`kind: open`, sats negativos) que queda Pendiente hasta el bloque siguiente.
// Los pagos de Lightning no tienen bloque.

import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'features.dart';
import 'lightning/invoice.dart';
import 'lightning/ln_state.dart';
import 'naranjita_chain.dart';

/// Huella de una semilla: un hash con etiqueta (no permite recuperar la semilla).
String seedPrint(String mnemonic) => sha256
    .convert(utf8.encode('despierta/print/${mnemonic.trim().toLowerCase().split(RegExp(r'\s+')).join(' ')}'))
    .toString();

/// Un movimiento en la cadena. Todo es simulado en el teléfono (`receive`/`confirm`/`block`). Casi
/// todos son entrantes; desde la 1.3, "Abrir canal" sale (`kind: open`, [sats] negativos).
class NaranjitaMovement {
  NaranjitaMovement(
    this.sats, {
    this.confirmed = false,
    this.day,
    this.clock,
    this.height,
    this.addressIndex,
    this.kind,
    this.seq,
  });

  /// Movimiento "Abrir canal" (1.3).
  static const open = 'open';

  /// Positivo si entra; negativo si sale (abrir un canal: lo puesto, comisión incluida).
  final int sats;

  /// Null: recibido. [open]: la apertura de un canal de Lightning.
  final String? kind;

  bool get isChannelOpen => kind == open;

  /// Orden entre movimientos de la cadena y pagos de Lightning (1.3). Null en los anteriores.
  final int? seq;
  bool confirmed;

  /// Capítulo (un capítulo es un día) y hora de la barra de estado al recibirlo: la fecha de los
  /// Detalles. Null en partidas guardadas antes de la 1.1.
  final int? day;
  final String? clock;

  /// Bloque en el que entró (1.1). Null mientras no hay cadena (1.0) o si está pendiente.
  int? height;

  /// Dirección (índice de `m/84'/1'/0'/0/i`) que recibió el pago (1.2).
  final int? addressIndex;

  NaranjitaMovement copy() => NaranjitaMovement(
    sats,
    confirmed: confirmed,
    day: day,
    clock: clock,
    height: height,
    addressIndex: addressIndex,
    kind: kind,
    seq: seq,
  );

  Map<String, Object?> toJson() => {
    'sats': sats,
    'ok': confirmed,
    if (day != null) 'day': day,
    if (clock != null) 'clock': clock,
    if (height != null) 'height': height,
    if (addressIndex != null) 'ai': addressIndex,
    'kind': ?kind,
    'seq': ?seq,
  };

  static NaranjitaMovement fromJson(Map j) => NaranjitaMovement(
    (j['sats'] as num).toInt(),
    confirmed: (j['ok'] as bool?) ?? false,
    day: (j['day'] as num?)?.toInt(),
    clock: j['clock'] as String?,
    height: (j['height'] as num?)?.toInt(),
    addressIndex: (j['ai'] as num?)?.toInt(),
    kind: j['kind'] as String?,
    seq: (j['seq'] as num?)?.toInt(),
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
    SimChain? chain,
    this.addressIndex = 0,
    this.verified = false,
    this.sheet,
    this.oldSheet,
    Set<String>? prints,
    this.backupPrint,
    Map<String, List<NaranjitaMovement>>? ledger,
    List<NaranjitaMovement>? movements,
    LightningState? lightning,
    Map<String, LightningState>? lnLedger,
    this.seq = 0,
    this.lnAddressOwner,
    this._lnAddress,
  }) : movements = movements ?? [],
       lightning = lightning ?? LightningState(),
       lnLedger = lnLedger ?? {},
       prints = prints ?? {if (mnemonic != null) seedPrint(mnemonic)},
       ledger = ledger ?? {},
       chain = chain ?? SimChain();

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

  /// Versión instalada ("1.0", "1.1", "1.2"…). Lo que hace cada una lo dice [has].
  String version;

  /// ¿La versión instalada tiene la función [f]? (tabla de `features.dart`; nunca se comparan
  /// versiones a mano).
  bool has(Feature f) => naranjitaHas(version, f);

  // --- Dirección Lightning (1.4) ---

  String? _lnAddress;

  /// Huella de la semilla dueña de la dirección: el servidor la asocia a la wallet, así que al
  /// borrarla deja de verse y al recuperar la misma semilla vuelve (spec 06 §7.12, punto 10).
  String? lnAddressOwner;

  /// La dirección Lightning del jugador (`mamey27@naranjita.kvola`), si la creó con esta semilla.
  String? get lnAddress {
    final a = _lnAddress, m = mnemonic;
    if (a == null || m == null) return null;
    return lnAddressOwner == null || lnAddressOwner == seedPrint(m) ? a : null;
  }

  /// **Crear mi dirección**: `name@domain`. No cambia una ya creada (sin borrar ni cambiar el
  /// nombre en la 1.4). Null si no se puede (sin la función o sin wallet).
  String? createLnAddress(String name, String domain) {
    if (!has(Feature.lnAddressReceive) || mnemonic == null) return null;
    final have = lnAddress;
    if (have != null) return have;
    _lnAddress = '$name@$domain';
    lnAddressOwner = seedPrint(mnemonic!);
    return _lnAddress;
  }

  /// Línea `receive_ln_address`: alguien paga a la dirección. El servidor hace una factura nueva
  /// para ese importe y se cobra al momento si cabe. Null si entró.
  LnError? receiveLnAddress(int sats, {int? day, String? clock}) {
    if (lnAddress == null) return LnError.invalid;
    final err = lightning.checkReceive(sats);
    if (err != null) {
      if (err == LnError.noRoom) lightning.failed = LnFailedReceive(sats, lightning.receivable, _nextSeq());
      return err;
    }
    final inv = createInvoice(sats, '', day: day, clock: clock);
    final e = receiveInvoice(inv.code, day: day, clock: clock);
    if (e != null) return e;
    final p = lightning.payments.removeLast();
    lightning.payments.add(
      LnPayment(
        sats: p.sats,
        incoming: true,
        note: p.note,
        invoice: p.invoice,
        seq: p.seq,
        day: p.day,
        clock: p.clock,
        toAddress: true,
      ),
    );
    return null;
  }

  /// Se acaba de actualizar: al abrirla se ven las Novedades con **Seguir** (script.md §2.1).
  bool whatsNewPending;

  /// La cadena de la partida: `GameState` la engancha al poner la wallet. No se guarda con la
  /// wallet (salvo la `tip` de partidas antiguas, que `fromJson` lee para migrarla).
  SimChain chain;

  /// Altura del bloque más nuevo de la cadena (1.1). Null hasta que hace falta.
  int? get tip => chain.tip;

  /// Bloque más alto en el que entró un movimiento de esta wallet (también de las borradas).
  int? get highestBlock {
    int? best;
    for (final m in [...movements, for (final l in ledger.values) ...l]) {
      final h = m.height;
      if (h != null && (best == null || h > best)) best = h;
    }
    return best;
  }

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

  /// Saldo en la cadena: lo que entró, cuando confirma; lo que sale (abrir un canal), en cuanto se
  /// firma, aunque esté pendiente.
  int get balance => movements.where((m) => m.confirmed || m.sats < 0).fold(0, (a, m) => a + m.sats);

  /// Último cobro pendiente, si lo hay (`confirm` no toca la apertura de un canal).
  NaranjitaMovement? get lastPending => movements.where((m) => !m.confirmed && !m.isChannelOpen).lastOrNull;

  /// Último cobro confirmado, si lo hay.
  NaranjitaMovement? get lastConfirmed => movements.where((m) => m.confirmed && !m.isChannelOpen).lastOrNull;

  // --- Lightning (1.3) ---

  /// Canal, facturas y pagos de Lightning de la semilla actual.
  LightningState lightning;

  /// Lo de Lightning de cada semilla borrada (por su huella): vuelve al recuperarla, porque el nodo
  /// de Naranjita guarda una copia cifrada del estado de los canales (specs/04-the-lightning.md §7).
  final Map<String, LightningState> lnLedger;

  /// Contador para ordenar movimientos de la cadena y pagos de Lightning en una sola lista.
  int seq;

  int _nextSeq() => ++seq;

  /// El canal con el nodo de Naranjita, si lo hay.
  LnChannel? get channel => lightning.channel;

  /// El canal que abrió el movimiento [m] ("Abrir canal").
  LnChannel? channelOf(NaranjitaMovement m) =>
      m.isChannelOpen ? lightning.channels.where((c) => c.seq == m.seq).firstOrNull : null;

  /// Movimiento "Abrir canal" de [c].
  NaranjitaMovement? openMovement(LnChannel c) => movements.where((m) => m.isChannelOpen && m.seq == c.seq).firstOrNull;

  /// **Abrir canal** con el nodo de Naranjita: [amount] sats confirmados salen de la cadena; [fee]
  /// es la comisión de cadena y el resto, la capacidad del canal, toda de tu lado. La apertura queda
  /// **Pendiente** hasta el bloque siguiente. Null si se abre; si no, por qué no.
  LnError? openChannel(int amount, {int fee = defaultOpenFee, int? day, String? clock}) {
    if (lightning.channel != null) return LnError.channelExists;
    if (amount <= fee || fee < 0) return LnError.tooSmall;
    if (amount > balance) return LnError.notEnoughOnChain;
    chain.start(baseHeight(mnemonic ?? '') + 300);
    final n = _nextSeq();
    movements.add(NaranjitaMovement(-amount, day: day, clock: clock, kind: NaranjitaMovement.open, seq: n));
    lightning.channels.add(
      LnChannel(capacity: amount - fee, local: amount - fee, openFee: fee, fundingTip: chain.tip!, seq: n),
    );
    return null;
  }

  /// `fallback.channel` (script.md §2.5): un canal ya confirmado de [capacity], todo de tu lado,
  /// abierto con lo que había llegado por la cadena ese día. La cadena queda en 0.
  void addConfirmedChannel(int capacity, {int? day}) {
    chain.start(baseHeight(mnemonic ?? '') + 300);
    final t = chain.tip!;
    movements.add(NaranjitaMovement(capacity, confirmed: true, day: day, height: t - 6));
    final n = _nextSeq();
    movements.add(
      NaranjitaMovement(-capacity, confirmed: true, day: day, height: t, kind: NaranjitaMovement.open, seq: n),
    );
    lightning.channels.add(
      LnChannel(capacity: capacity, local: capacity, openFee: 0, fundingTip: t - 1, fundingHeight: t, seq: n),
    );
  }

  /// La apertura de un canal entra en el primer bloque después de abrirlo. Se llama cuando sube la
  /// cadena (`confirm`, `block`, al cargar o al enganchar la wallet a la cadena de la partida).
  void syncChain() {
    final t = tip;
    if (t == null) return;
    for (final c in lightning.channels) {
      if (c.pending && t > c.fundingTip) c.fundingHeight = c.fundingTip + 1;
      final m = openMovement(c);
      if (m != null && !c.pending && !m.confirmed) {
        m.confirmed = true;
        m.height = c.fundingHeight;
      }
    }
  }

  /// **Crear factura** del jugador: [sats] y [note], creada ahora (día y hora de la barra).
  LnInvoice createInvoice(int sats, String note, {int? day, String? clock}) {
    final n = _nextSeq();
    final at = gameMinutes(day, clock);
    final inv = LnInvoice(
      code: encodeInvoice(sats: sats, note: note, minutes: at, salt: 'mine/$n/${seedPrint(mnemonic ?? '')}'),
      sats: sats,
      note: note,
      createdAt: at,
      seq: n,
    );
    lightning.invoices.add(inv);
    return inv;
  }

  /// Una factura de otra persona ([from]: "Tomás"), para escanearla o pegarla (línea `invoice`).
  /// [fee]: lo que costaría pagarla (0: subsidiado por el nodo de Naranjita).
  LnInvoice addInvoiceFrom(
    String from,
    int sats,
    String note, {
    int fee = 0,
    int? day,
    String? clock,
    bool hold = false,
  }) {
    final n = _nextSeq();
    final at = gameMinutes(day, clock);
    final inv = LnInvoice(
      code: encodeInvoice(sats: sats, note: note, minutes: at, salt: 'from/$from/$n'),
      sats: sats,
      note: note,
      createdAt: at,
      seq: n,
      from: from,
      fee: fee,
      hold: hold,
    );
    lightning.invoices.add(inv);
    return inv;
  }

  /// **Pagar** la factura [raw]: sale de tu lado del canal y pasa por el nodo de Naranjita, al
  /// momento. Sin bloque. Null si se pagó; si no, por qué no.
  LnError? payInvoice(String raw, {int? day, String? clock}) {
    final err = lightning.checkPay(raw, gameMinutes(day, clock));
    if (err != null) return err;
    final inv = lightning.find(raw)!;
    final c = lightning.channel!;
    // Factura retenida: el pago queda pendiente y el cubo no baja hasta que se libera.
    if (!inv.hold) c.local -= inv.sats + inv.fee;
    inv.paid = true;
    lightning.payments.add(
      LnPayment(
        sats: inv.sats,
        fee: inv.fee,
        incoming: false,
        note: inv.note,
        invoice: inv.code,
        peer: inv.from,
        day: day,
        clock: clock,
        seq: _nextSeq(),
        hold: inv.hold ? LnHold.held : null,
      ),
    );
    return null;
  }

  /// El pago retenido de la factura [code]: se libera (`paid`: sale del canal) o se cancela
  /// (`canceled`: no salió). False si no hay un pago retenido de esa factura.
  bool settleHold(String code, {required bool paid}) {
    final p = lightning.payments.where((x) => x.invoice == normalizeInvoice(code) && x.held).firstOrNull;
    if (p == null) return false;
    p.hold = paid ? LnHold.paid : LnHold.canceled;
    if (paid) lightning.channel!.local -= p.sats + p.fee;
    return true;
  }

  /// Alguien paga la factura del jugador [raw]: entra de tu lado si hay hueco. Si no cabe, queda
  /// apuntado en [LightningState.failed] ("No cabe"). Null si entró.
  LnError? receiveInvoice(String raw, {int? day, String? clock}) {
    final inv = lightning.find(raw);
    if (inv == null || !inv.mine) return LnError.invalid;
    if (inv.paid) return LnError.alreadyPaid;
    if (inv.expiredAt(gameMinutes(day, clock))) return LnError.expired;
    final err = lightning.checkReceive(inv.sats);
    if (err != null) {
      if (err == LnError.noRoom) lightning.failed = LnFailedReceive(inv.sats, lightning.receivable, _nextSeq());
      return err;
    }
    lightning.channel!.local += inv.sats;
    inv.paid = true;
    lightning.failed = null;
    lightning.payments.add(
      LnPayment(
        sats: inv.sats,
        incoming: true,
        note: inv.note,
        invoice: inv.code,
        day: day,
        clock: clock,
        seq: _nextSeq(),
      ),
    );
    return null;
  }

  /// Línea `receive_ln: <sats>` (y `receive_ln_fail`): pagan la última factura del jugador sin
  /// cobrar. Si no hay ninguna de ese importe, se crea una (capítulo jugado suelto).
  LnError? receiveLn(int sats, {String note = '', int? day, String? clock}) {
    final inv = lightning.lastOwnOpen;
    final code = inv != null && inv.sats == sats ? inv.code : createInvoice(sats, note, day: day, clock: clock).code;
    return receiveInvoice(code, day: day, clock: clock);
  }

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
  /// La semilla solo elige dónde empieza la cadena: luego es de la partida y no cambia con ella.
  void ensureChain(int confirmations) {
    if (tip != null) return;
    final last = lastConfirmed;
    if (last == null) return;
    final base = baseHeight(mnemonic ?? '');
    last.height = base;
    chain.start(base + confirmations - 1);
    final earlier = movements.where((m) => m.confirmed && m != last && m.height == null).toList();
    for (var i = 0; i < earlier.length; i++) {
      earlier[i].height = base - 6 * (earlier.length - i);
    }
    syncChain();
  }

  bool get _blocks => has(Feature.blocks);

  /// `receive`: un movimiento entrante a la dirección actual. En la 1.2, la dirección siguiente
  /// queda para el próximo pago (devuelve true si hay que derivarla).
  bool receive(int sats, {int? day, String? clock}) {
    final ln = has(Feature.lightning);
    movements.add(
      NaranjitaMovement(sats, day: day, clock: clock, addressIndex: addressIndex, seq: ln ? _nextSeq() : null),
    );
    if (has(Feature.backup)) {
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
    if (_blocks) chain.start(baseHeight(mnemonic ?? '') + 300);
    if (tip != null) {
      chain.advance(1);
      m.height = tip;
    }
    syncChain();
  }

  /// `block: n`: llegan n bloques encima (y entra la apertura de un canal pendiente). Sin cadena,
  /// no hace nada.
  void addBlocks(int n) {
    chain.advance(n);
    syncChain();
  }

  /// **Crear una wallet nueva** (1.2): semilla nueva, sin copia comprobada.
  void create(String newMnemonic) {
    mnemonic = newMnemonic;
    prints.add(seedPrint(newMnemonic));
    address = null;
    addressIndex = 0;
    verified = false;
    movements.clear();
    lightning = LightningState();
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
    if (!lightning.isEmpty) lnLedger[seedPrint(m)] = lightning.copy();
    lightning = LightningState();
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
    lightning = lnLedger[p]?.copy() ?? LightningState();
    syncChain();
    addressIndex = has(Feature.backup) ? movements.where((m) => !m.isChannelOpen).length : 0;
    verified = p == backupPrint;
    return RestoreResult.ok;
  }

  NaranjitaState copy() => NaranjitaState(
    mnemonic: mnemonic,
    address: address,
    welcomed: welcomed,
    version: version,
    whatsNewPending: whatsNewPending,
    chain: chain.copy(),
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
    lightning: lightning.copy(),
    lnLedger: {for (final e in lnLedger.entries) e.key: e.value.copy()},
    seq: seq,
    lnAddress: _lnAddress,
    lnAddressOwner: lnAddressOwner,
  );

  Map<String, Object?> toJson() => {
    'mnemonic': mnemonic,
    'address': address,
    'welcomed': welcomed,
    'version': version,
    if (whatsNewPending) 'whats_new': true,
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
    if (!lightning.isEmpty) 'ln': lightning.toJson(),
    if (lnLedger.isNotEmpty) 'ln_ledger': {for (final e in lnLedger.entries) e.key: e.value.toJson()},
    if (seq != 0) 'seq': seq,
    'ln_address': ?_lnAddress,
    'ln_address_owner': ?lnAddressOwner,
  };

  static NaranjitaState fromJson(Map j) => NaranjitaState(
    mnemonic: j['mnemonic'] as String?,
    address: j['address'] as String?,
    welcomed: (j['welcomed'] as bool?) ?? false,
    version: (j['version'] as String?) ?? '1.0',
    whatsNewPending: (j['whats_new'] as bool?) ?? false,
    // Partidas de antes de la cadena global: la altura iba con la wallet. `GameState` la recoge.
    chain: SimChain((j['tip'] as num?)?.toInt()),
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
    // 1.3: partidas anteriores no traen nada de Lightning.
    lightning: LightningState.fromJson(j['ln'] as Map?),
    lnLedger: {
      for (final e in ((j['ln_ledger'] as Map?) ?? const {}).entries)
        '${e.key}': LightningState.fromJson(e.value as Map),
    },
    seq: (j['seq'] as num?)?.toInt() ?? 0,
    lnAddress: j['ln_address'] as String?,
    lnAddressOwner: j['ln_address_owner'] as String?,
  );
}

// Lightning de Naranjita 1.3: el canal con el nodo de Naranjita, las facturas y los pagos.
// Dart puro; se guarda con la wallet (`NaranjitaState.lightning`).
//
// Modelo (decidido por la persona, 9 dic 2026):
// - El jugador abre él mismo un canal con **el nodo de Naranjita** con sats de la cadena: la
//   apertura es una transacción en la cadena (Pendiente hasta el bloque siguiente) que paga una
//   comisión de cadena; la capacidad es lo puesto menos esa comisión, todo de su lado.
// - Otros (Tomás) tienen canal con el mismo nodo: pagarles pasa por el nodo, al momento y hoy sin
//   comisión (Naranjita subsidia los pagos por sus canales; no será siempre así). Lo que se paga
//   pasa del lado del jugador al del nodo; el total del canal no cambia.
// - Recibir exige hueco de tu lado (lo que está del lado del nodo): si no cabe, el cobro falla.
// - Las facturas (`lnbcrt…`) llevan importe, nota y caducidad (1 h) y sirven una vez.
// - Un pago Lightning no entra en ningún bloque; la apertura del canal, sí.
//
// La parte de la cadena (el movimiento "Abrir canal" y su bloque) la lleva `NaranjitaState`.

import 'invoice.dart';

/// El único nodo con el que abre canal Naranjita (en el juego).
const naranjitaNode = 'naranjita';

/// Comisión de cadena por abrir el canal (sats), si el guion no dice otra.
const defaultOpenFee = 200;

/// Por qué no se puede hacer algo con Lightning.
enum LnError {
  /// No hay canal: hay que abrir uno.
  noChannel,

  /// El canal está abierto pero su transacción aún no ha entrado en un bloque.
  channelPending,

  /// Ya hay un canal (Naranjita 1.3 solo abre uno).
  channelExists,

  /// No hay bastantes sats confirmados en la cadena para abrir el canal.
  notEnoughOnChain,

  /// Lo que se pone no cubre la comisión de cadena (o no es positivo).
  tooSmall,

  /// No hay bastantes sats de tu lado del canal para pagar.
  notEnough,

  /// "No cabe": no hay hueco de tu lado para recibir ese importe.
  noRoom,

  /// La factura ya se pagó (sirve una vez).
  alreadyPaid,

  /// La factura caducó.
  expired,

  /// No es una factura, tiene una letra cambiada o no se sabe a quién pagar.
  invalid,

  /// Es una factura de la red real: Naranjita solo usa el Simulador.
  otherNetwork,

  /// Es una factura tuya: no te puedes pagar a ti.
  ownInvoice,
}

/// El canal con el nodo de Naranjita. `local`: tus sats (el agua del cubo, "Puedes enviar");
/// `remote`: los del nodo (el hueco, "Puedes recibir"). `local + remote = capacity` siempre.
class LnChannel {
  LnChannel({
    required this.capacity,
    required this.local,
    required this.openFee,
    required this.fundingTip,
    required this.seq,
    this.fundingHeight,
    this.peer = naranjitaNode,
  }) : assert(local >= 0 && local <= capacity);

  final int capacity;
  int local;
  int get remote => capacity - local;

  /// Comisión de cadena que costó abrirlo.
  final int openFee;

  /// Altura de la cadena al abrirlo: la apertura entra en el bloque siguiente (`fundingTip + 1`).
  final int fundingTip;

  /// Bloque en el que entró la apertura. Null: **Pendiente**.
  int? fundingHeight;

  bool get pending => fundingHeight == null;

  /// Número del movimiento "Abrir canal" (su `seq`).
  final int seq;

  final String peer;

  LnChannel copy() => LnChannel(
    capacity: capacity,
    local: local,
    openFee: openFee,
    fundingTip: fundingTip,
    seq: seq,
    fundingHeight: fundingHeight,
    peer: peer,
  );

  Map<String, Object?> toJson() => {
    'cap': capacity,
    'local': local,
    'remote': remote,
    'fee': openFee,
    'ftip': fundingTip,
    'fh': ?fundingHeight,
    'seq': seq,
    if (peer != naranjitaNode) 'peer': peer,
  };

  static LnChannel fromJson(Map j) {
    final cap = (j['cap'] as num).toInt();
    return LnChannel(
      capacity: cap,
      local: (j['local'] as num).toInt().clamp(0, cap),
      openFee: (j['fee'] as num?)?.toInt() ?? defaultOpenFee,
      fundingTip: (j['ftip'] as num).toInt(),
      fundingHeight: (j['fh'] as num?)?.toInt(),
      seq: (j['seq'] as num?)?.toInt() ?? 0,
      peer: (j['peer'] as String?) ?? naranjitaNode,
    );
  }
}

/// Una factura: de las que crea el jugador (`from == null`) o de otra persona (Tomás) para pagar.
class LnInvoice {
  LnInvoice({
    required this.code,
    required this.sats,
    required this.note,
    required this.createdAt,
    required this.seq,
    this.from,
    this.fee = 0,
    this.expiryMinutes = invoiceExpiryMinutes,
    this.paid = false,
    this.hold = false,
  });

  /// Factura retenida (*hold invoice*, capítulo 6): pagarla deja el pago **Pendiente · retenido**
  /// hasta que se libera o se cancela (script.md §2.5).
  final bool hold;

  /// La factura escrita (`lnbcrt…`).
  final String code;
  final int sats;
  final String note;

  /// Quién cobra. Null: el jugador (una factura suya).
  final String? from;

  bool get mine => from == null;

  /// Comisión que paga quien paga esta factura (0: el nodo de Naranjita la subsidia).
  final int fee;

  /// Minuto del juego en que se creó ([gameMinutes]).
  final int createdAt;
  final int expiryMinutes;

  bool expiredAt(int now) => now >= createdAt + expiryMinutes;

  /// Ya se pagó: sirve una vez.
  bool paid;

  final int seq;

  LnInvoice copy() => LnInvoice(
    code: code,
    sats: sats,
    note: note,
    createdAt: createdAt,
    seq: seq,
    from: from,
    fee: fee,
    expiryMinutes: expiryMinutes,
    paid: paid,
    hold: hold,
  );

  Map<String, Object?> toJson() => {
    if (hold) 'hold': true,
    'code': code,
    'sats': sats,
    'note': note,
    'at': createdAt,
    'seq': seq,
    'from': ?from,
    if (fee != 0) 'fee': fee,
    if (expiryMinutes != invoiceExpiryMinutes) 'exp': expiryMinutes,
    if (paid) 'paid': true,
  };

  static LnInvoice fromJson(Map j) => LnInvoice(
    code: j['code'] as String,
    sats: (j['sats'] as num).toInt(),
    note: (j['note'] as String?) ?? '',
    createdAt: (j['at'] as num?)?.toInt() ?? 0,
    seq: (j['seq'] as num?)?.toInt() ?? 0,
    from: j['from'] as String?,
    fee: (j['fee'] as num?)?.toInt() ?? 0,
    expiryMinutes: (j['exp'] as num?)?.toInt() ?? invoiceExpiryMinutes,
    paid: (j['paid'] as bool?) ?? false,
    hold: j['hold'] == true,
  );
}

/// Un pago de Lightning, enviado o recibido. **Sin bloque**: no está en la cadena.
class LnPayment {
  LnPayment({
    required this.sats,
    required this.incoming,
    required this.note,
    required this.invoice,
    required this.seq,
    this.fee = 0,
    this.peer,
    this.day,
    this.clock,
    this.hold,
    this.toAddress = false,
  });

  /// Naranjita 1.4: cobro a la dirección Lightning del jugador (el teléfono hizo una factura nueva
  /// para este pago; specs/06-the-plaza.md §7.12).
  final bool toAddress;

  /// Pago a una factura retenida: `held` (pendiente, no se puede gastar), `paid` (liberado) o
  /// `canceled` (no salió de tu wallet). Null: un pago normal.
  String? hold;

  bool get held => hold == LnHold.held;

  final int sats;
  final bool incoming;

  /// Comisión pagada (solo en los que salen).
  final int fee;
  final String note;

  /// La factura pagada o cobrada.
  final String invoice;

  /// A quién se pagó (la `from` de su factura). Null en los recibidos.
  final String? peer;
  final int? day;
  final String? clock;
  final int seq;

  LnPayment copy() => LnPayment(
    sats: sats,
    incoming: incoming,
    note: note,
    invoice: invoice,
    seq: seq,
    fee: fee,
    peer: peer,
    day: day,
    clock: clock,
    hold: hold,
    toAddress: toAddress,
  );

  Map<String, Object?> toJson() => {
    'hold': ?hold,
    if (toAddress) 'addr': true,
    'sats': sats,
    'in': incoming,
    'note': note,
    'inv': invoice,
    'seq': seq,
    if (fee != 0) 'fee': fee,
    'peer': ?peer,
    'day': ?day,
    'clock': ?clock,
  };

  static LnPayment fromJson(Map j) => LnPayment(
    sats: (j['sats'] as num).toInt(),
    incoming: (j['in'] as bool?) ?? false,
    note: (j['note'] as String?) ?? '',
    invoice: (j['inv'] as String?) ?? '',
    seq: (j['seq'] as num?)?.toInt() ?? 0,
    fee: (j['fee'] as num?)?.toInt() ?? 0,
    peer: j['peer'] as String?,
    day: (j['day'] as num?)?.toInt(),
    clock: j['clock'] as String?,
    hold: j['hold'] as String?,
    toAddress: j['addr'] == true,
  );
}

/// Estados de un pago retenido ([LnPayment.hold]).
abstract final class LnHold {
  static const held = 'held';
  static const paid = 'paid';
  static const canceled = 'canceled';
}

/// Un cobro que no entró ("No cabe"): lo que intentaron pagarte y el hueco que había.
class LnFailedReceive {
  const LnFailedReceive(this.sats, this.room, this.seq);

  final int sats;
  final int room;
  final int seq;

  Map<String, Object?> toJson() => {'sats': sats, 'room': room, 'seq': seq};

  static LnFailedReceive fromJson(Map j) =>
      LnFailedReceive((j['sats'] as num).toInt(), (j['room'] as num).toInt(), (j['seq'] as num?)?.toInt() ?? 0);
}

/// Lo de Lightning de una wallet: su canal, las facturas que conoce y sus pagos.
class LightningState {
  LightningState({List<LnChannel>? channels, List<LnInvoice>? invoices, List<LnPayment>? payments, this.failed})
    : channels = channels ?? [],
      invoices = invoices ?? [],
      payments = payments ?? [];

  /// Canales (en la 1.3, como mucho uno: con el nodo de Naranjita).
  final List<LnChannel> channels;

  /// Facturas creadas por el jugador y de otras personas, la más antigua primero.
  final List<LnInvoice> invoices;

  /// Pagos enviados y recibidos, el más antiguo primero.
  final List<LnPayment> payments;

  /// El último cobro que no cupo. Se borra al recibir uno que sí entra.
  LnFailedReceive? failed;

  bool get isEmpty => channels.isEmpty && invoices.isEmpty && payments.isEmpty && failed == null;

  LnChannel? get channel => channels.firstOrNull;

  /// "Puedes enviar": tus sats en el canal (también con el canal pendiente, para el cubo), menos lo
  /// retenido por un pago a una factura retenida (script.md §2.5).
  int get sendable => (channel?.local ?? 0) - held;

  /// Lo retenido: los pagos a facturas retenidas que aún no se liberan ni se cancelan.
  int get held => payments.where((p) => p.held).fold(0, (a, p) => a + p.sats + p.fee);

  /// "Puedes recibir": el hueco de tu lado.
  int get receivable => channel?.remote ?? 0;

  /// Busca una factura por su texto (pegado o escaneado).
  LnInvoice? find(String raw) {
    final code = normalizeInvoice(raw);
    return invoices.where((i) => i.code == code).firstOrNull;
  }

  /// La última factura de otra persona sin pagar: la que tiene delante la cámara (`scan`).
  LnInvoice? get lastToPay => invoices.where((i) => !i.mine && !i.paid).lastOrNull;

  /// La última factura del jugador sin cobrar.
  LnInvoice? get lastOwnOpen => invoices.where((i) => i.mine && !i.paid).lastOrNull;

  /// El último pago (para `ln_details`).
  LnPayment? get lastPayment => payments.lastOrNull;

  /// ¿Se puede pagar [raw] ahora ([now]: minuto del juego)? Null: sí.
  LnError? checkPay(String raw, int now) {
    final d = decodeInvoice(raw);
    if (d.kind == InvoiceKind.otherNetwork) return LnError.otherNetwork;
    if (d.kind == InvoiceKind.invalid) return LnError.invalid;
    final inv = find(raw);
    if (inv == null) return LnError.invalid;
    if (inv.mine) return LnError.ownInvoice;
    if (inv.paid) return LnError.alreadyPaid;
    if (inv.expiredAt(now)) return LnError.expired;
    final c = channel;
    if (c == null) return LnError.noChannel;
    if (c.pending) return LnError.channelPending;
    if (sendable < inv.sats + inv.fee) return LnError.notEnough;
    return null;
  }

  /// ¿Cabe un cobro de [sats]? Null: sí.
  LnError? checkReceive(int sats) {
    final c = channel;
    if (c == null) return LnError.noChannel;
    if (c.pending) return LnError.channelPending;
    if (sats > c.remote) return LnError.noRoom;
    return null;
  }

  LightningState copy() => LightningState(
    channels: [for (final c in channels) c.copy()],
    invoices: [for (final i in invoices) i.copy()],
    payments: [for (final p in payments) p.copy()],
    failed: failed,
  );

  Map<String, Object?> toJson() => {
    if (channels.isNotEmpty) 'channels': [for (final c in channels) c.toJson()],
    if (invoices.isNotEmpty) 'invoices': [for (final i in invoices) i.toJson()],
    if (payments.isNotEmpty) 'payments': [for (final p in payments) p.toJson()],
    'failed': ?failed?.toJson(),
  };

  static LightningState fromJson(Map? j) {
    if (j == null) return LightningState();
    return LightningState(
      channels: [for (final c in (j['channels'] as List? ?? const [])) LnChannel.fromJson(c as Map)],
      invoices: [for (final i in (j['invoices'] as List? ?? const [])) LnInvoice.fromJson(i as Map)],
      payments: [for (final p in (j['payments'] as List? ?? const [])) LnPayment.fromJson(p as Map)],
      failed: j['failed'] == null ? null : LnFailedReceive.fromJson(j['failed'] as Map),
    );
  }
}

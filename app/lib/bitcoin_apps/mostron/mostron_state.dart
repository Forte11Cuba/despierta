// Mostrón (script.md §2.9, specs/06-the-plaza.md §7): lo que se guarda de la app P2P del juego.
// Imita los flujos de Mostro con código propio. Los estados de cada operación usan los nombres del
// protocolo de Mostro. Dart puro.

/// Estados de una operación (script.md §2.9.2).
abstract final class TradeStatus {
  static const pending = 'pending';
  static const waitingBuyerInvoice = 'waiting-buyer-invoice';
  static const waitingPayment = 'waiting-payment';
  static const active = 'active';
  static const fiatSent = 'fiat-sent';
  static const settledHoldInvoice = 'settled-hold-invoice';
  static const success = 'success';
  static const canceled = 'canceled';
  static const cooperativelyCanceled = 'cooperatively-canceled';
  static const canceledByAdmin = 'canceled-by-admin';
  static const settledByAdmin = 'settled-by-admin';
  static const dispute = 'dispute';
  static const expired = 'expired';

  /// Cerradas: ya no piden nada.
  static const closed = {success, canceled, cooperativelyCanceled, canceledByAdmin, settledByAdmin, expired};

  /// Con los sats de quien vende ya bloqueados.
  static const locked = {active, fiatSent, dispute};
}

/// Una operación: la de una orden del libro que tomó el jugador o la de una orden suya que tomó
/// otra persona. Su id es el de la orden.
class MostronTrade {
  MostronTrade({required this.order, required this.buy, required this.status, this.holdCode, this.stars, this.at = 0});

  final String order;

  /// El jugador compra (tomó una orden de venta del libro).
  final bool buy;
  String status;

  /// Venta: la factura retenida que paga el jugador con Naranjita.
  String? holdCode;

  /// Calificación que dio el jugador (1–5). Null: sin calificar.
  int? stars;

  /// Orden en el que empezó (para las listas).
  final int at;

  bool get closed => TradeStatus.closed.contains(status);

  MostronTrade copy() => MostronTrade(order: order, buy: buy, status: status, holdCode: holdCode, stars: stars, at: at);

  Map<String, Object?> toJson() => {
    'order': order,
    'buy': buy,
    'status': status,
    'hold': ?holdCode,
    'stars': ?stars,
    'at': at,
  };

  static MostronTrade fromJson(Map j) => MostronTrade(
    order: '${j['order']}',
    buy: j['buy'] == true,
    status: '${j['status']}',
    holdCode: j['hold'] as String?,
    stars: (j['stars'] as num?)?.toInt(),
    at: (j['at'] as num?)?.toInt() ?? 0,
  );
}

class MostronState {
  MostronState({this.welcomed = false, Map<String, MostronTrade>? trades}) : trades = trades ?? {};

  /// Ya se tocó **Empezar** en la pantalla de la primera vez.
  bool welcomed;
  final Map<String, MostronTrade> trades;

  MostronTrade? trade(String? id) => trades[id];

  /// Empieza una operación (al tomar una orden o al publicar una del jugador).
  MostronTrade open(String order, {required bool buy, required String status}) =>
      trades[order] = MostronTrade(order: order, buy: buy, status: status, at: trades.length);

  /// Las operaciones, la más reciente primero.
  List<MostronTrade> get ordered => trades.values.toList()..sort((a, b) => b.at.compareTo(a.at));

  MostronState copy() =>
      MostronState(welcomed: welcomed, trades: {for (final e in trades.entries) e.key: e.value.copy()});

  Map<String, Object?> toJson() => {
    'welcomed': welcomed,
    'trades': [for (final t in trades.values) t.toJson()],
  };

  static MostronState fromJson(Map j) => MostronState(
    welcomed: j['welcomed'] == true,
    trades: {
      for (final t in ((j['trades'] as List?) ?? const []).cast<Map>()) '${t['order']}': MostronTrade.fromJson(t),
    },
  );
}

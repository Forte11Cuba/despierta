// TuZona que funciona (script.md §2.3.1, capítulo 6): lo que se guarda del Historial (las
// transferencias del jugador y los ingresos), como en EnZona. Los movimientos fijos del guion
// (`tuzona.movements`) no se guardan: se leen del capítulo. Dart puro.

import 'model.dart';

/// Un movimiento del Historial. [amount] en CUP, negativo si sale.
class TzEntry {
  const TzEntry({
    required this.amount,
    required this.op,
    required this.time,
    this.day = 'hoy',
    this.card,
    this.bank,
    this.note = '',
    this.label,
    this.mobile,
  });

  final int amount;

  /// No.Operación (11 caracteres).
  final String op;

  /// `hoy`, `ayer` o `anteayer`.
  final String day;

  /// "H:MM", de 0 a 23 (dato del banco).
  final String time;

  /// Lo que pagas tú: la tarjeta de destino (solo cifras) y su banco. En un ingreso, nada.
  final String? card;
  final String? bank;

  /// Concepto (descripción).
  final String note;

  /// Pagos de servicios (`tuzona.movements`): su nombre, sin tarjeta.
  final String? label;
  final String? mobile;

  bool get incoming => amount > 0;

  /// Un movimiento fijo del guion (`tuzona.movements`), con el importe del mes [month]. Una
  /// transferencia tuya lleva la tarjeta y el banco (su `label` es la descripción); un ingreso, nada.
  factory TzEntry.fromSpec(TzMovementSpec m, {String? month}) => TzEntry(
    amount: m.amountAt(month),
    op: m.op,
    time: m.time,
    day: m.day,
    card: m.toCard,
    bank: m.bank,
    note: m.toCard != null ? m.label : '',
    label: m.toCard != null || m.income ? null : m.label,
  );

  Map<String, Object?> toJson() => {
    'amount': amount,
    'op': op,
    'time': time,
    'day': day,
    'card': ?card,
    'bank': ?bank,
    if (note.isNotEmpty) 'note': note,
    'label': ?label,
    'mobile': ?mobile,
  };

  static TzEntry fromJson(Map j) => TzEntry(
    amount: (j['amount'] as num).toInt(),
    op: '${j['op']}',
    time: '${j['time']}',
    day: (j['day'] as String?) ?? 'hoy',
    card: j['card'] as String?,
    bank: j['bank'] as String?,
    note: (j['note'] as String?) ?? '',
    label: j['label'] as String?,
    mobile: j['mobile'] as String?,
  );

  /// Minutos del día, para ordenar.
  int get minutes {
    final p = time.split(':');
    return (int.tryParse(p.first) ?? 0) * 60 + (p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0);
  }
}

class TuzonaState {
  TuzonaState([List<TzEntry>? entries]) : entries = entries ?? [];

  /// Lo que pasó en este capítulo, en orden.
  final List<TzEntry> entries;

  TuzonaState copy() => TuzonaState(List.of(entries));

  Map<String, Object?> toJson() => {
    'entries': [for (final e in entries) e.toJson()],
  };

  static TuzonaState fromJson(Map j) =>
      TuzonaState([for (final e in ((j['entries'] as List?) ?? const []).cast<Map>()) TzEntry.fromJson(e)]);
}

/// La hora de la barra de estado ("H:MM", de 12 horas, sin a. m. ni p. m.) en 24 horas. La barra no
/// dice si es de mañana o de tarde: en los capítulos, las horas de 8 a 11 son de mañana y las de
/// 12 a 7, de tarde o de noche.
///
/// [sevenIsMorning]: las 7 son de mañana (un capítulo que empieza a las 7:50, como el 7). El motor lo
/// decide por las horas de las escenas anteriores del capítulo.
String clockTo24(String clock, {int addMinutes = 0, bool sevenIsMorning = false}) {
  final p = clock.split(':');
  var h = int.tryParse(p.first) ?? 0;
  final m = p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0;
  if (h >= 1 && h <= (sevenIsMorning ? 6 : 7)) h += 12;
  final total = (h * 60 + m + addMinutes) % (24 * 60);
  return '${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')}';
}

/// "18:02" → "6:02 PM", como lo muestra el banco.
String time12(String time24) {
  final p = time24.split(':');
  final h = int.tryParse(p.first) ?? 0;
  final m = p.length > 1 ? p[1].padLeft(2, '0') : '00';
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:$m ${h < 12 ? 'AM' : 'PM'}';
}

/// Importe como lo muestra el banco: "-770.00 CUP".
String tzAmount(int cup) => '${cup < 0 ? '-' : '+'}${cup.abs()}.00 CUP';

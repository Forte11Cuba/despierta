// Facturas de Lightning de Naranjita 1.3, con la forma de una BOLT11 de regtest (`lnbcrt…`).
//
// Sin red y sin firmar de verdad: la factura se arma con los campos de una BOLT11 (importe en la
// parte legible, fecha, hash del pago, secreto, nota, caducidad y una "firma") y se cierra con el
// checksum Bech32 real, de forma determinista (SHA-256). Así:
// - todas las facturas del mismo importe empiezan igual (`lnbcrt80u1p…`), como en la red;
// - el final (la "firma" y el checksum) cambia de una factura a otra: es lo que se comprueba al
//   pegarla;
// - una letra cambiada rompe el checksum y la factura deja de valer.
// Solo regtest: una factura de la red real (`lnbc…` sin `rt`) se rechaza siempre. Dart puro.

import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../wallet/bech32.dart';

/// Parte legible de una factura del Simulador (regtest). En la red real sería `lnbc`.
const lnHrp = 'lnbcrt';

/// Caducidad de las facturas de Naranjita: 1 hora.
const invoiceExpiryMinutes = 60;

/// Segundos Unix del minuto 0 del juego (1 dic 2026, 00:00 UTC). El minuto de una factura es
/// `día × 1440 + hora de la barra de estado` ([gameMinutes]).
const _epoch = 1796083200;

/// Minuto absoluto del juego: el día (número de capítulo) y la hora de la barra de estado ("8:10").
int gameMinutes(int? day, String? clock) {
  final p = (clock ?? '0:00').split(':');
  final h = int.tryParse(p.first) ?? 0;
  final m = p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0;
  return (day ?? 0) * 1440 + h * 60 + m;
}

/// Importe en la parte legible de BOLT11: `m` (mili-BTC), `u` (micro), `n` (nano). 15 000 sats son
/// 150 µBTC: "150u"; 8 001 sats, "80010n".
String invoiceAmountPart(int sats) {
  if (sats <= 0) throw ArgumentError.value(sats, 'sats');
  if (sats % 100000 == 0) return '${sats ~/ 100000}m';
  if (sats % 100 == 0) return '${sats ~/ 100}u';
  return '${sats * 10}n';
}

/// Lo contrario de [invoiceAmountPart]. Null si no es un importe de sats entero.
int? _amountFromPart(String part) {
  final m = RegExp(r'^([1-9][0-9]*)([munp])$').firstMatch(part);
  if (m == null) return null;
  final n = int.parse(m.group(1)!);
  return switch (m.group(2)) {
    'm' => n * 100000,
    'u' => n * 100,
    'n' => n % 10 == 0 ? n ~/ 10 : null,
    _ => n % 10000 == 0 ? n ~/ 10000 : null,
  };
}

List<int> _intWords(int v, int n) => [for (var i = n - 1; i >= 0; i--) (v >> (5 * i)) & 31];

List<int> _tag(int tag, List<int> words) => [tag, words.length >> 5, words.length & 31, ...words];

List<int> _bytes(String s) => sha256.convert(utf8.encode(s)).bytes;

/// Arma una factura de [sats] con la nota [note], creada en el minuto [minutes] del juego. [salt]
/// distingue facturas iguales (quién la crea y su número): con otro salt, otro final.
String encodeInvoice({
  required int sats,
  required String note,
  required int minutes,
  required String salt,
  int expiryMinutes = invoiceExpiryMinutes,
}) {
  final base = 'despierta/ln/$salt/$sats/$minutes/$note';
  final expiry = expiryMinutes * 60;
  var expiryWords = 1;
  while (expiry >> (5 * expiryWords) != 0) {
    expiryWords++;
  }
  final data = <int>[
    ..._intWords(_epoch + minutes * 60, 7), // fecha (35 bits): empieza por "p" hasta 2038
    ..._tag(1, convertBits(_bytes('$base/hash'), 8, 5, pad: true)!), // p: hash del pago
    ..._tag(16, convertBits(_bytes('$base/secret'), 8, 5, pad: true)!), // s: secreto
    ..._tag(13, convertBits(utf8.encode(note), 8, 5, pad: true)!), // d: la nota
    ..._tag(6, _intWords(expiry, expiryWords)), // x: caducidad
    // "Firma" (65 bytes): no es de verdad, pero tiene su tamaño y cambia con cada factura.
    ...convertBits([..._bytes('$base/sig/r'), ..._bytes('$base/sig/s'), 1], 8, 5, pad: true)!,
  ];
  return bech32Encode('$lnHrp${invoiceAmountPart(sats)}', data);
}

/// Limpia lo que se pega: espacios, saltos de línea y el prefijo `lightning:`; en minúsculas.
String normalizeInvoice(String s) {
  var t = s.replaceAll(RegExp(r'\s+'), '').toLowerCase();
  if (t.startsWith('lightning:')) t = t.substring('lightning:'.length);
  return t;
}

/// Qué es un texto pegado o escaneado.
enum InvoiceKind {
  /// Una factura del Simulador bien formada.
  regtest,

  /// Una factura de la red real (`lnbc…`, `lntb…`…): Naranjita no la acepta nunca.
  otherNetwork,

  /// No es una factura (o tiene una letra cambiada).
  invalid,
}

/// Lo que se lee de una factura sin buscarla en ningún sitio.
class DecodedInvoice {
  const DecodedInvoice(this.kind, {this.sats, this.note});

  final InvoiceKind kind;
  final int? sats;
  final String? note;
}

/// Lee [raw]: red, importe y nota. Comprueba el checksum (una letra cambiada la invalida).
DecodedInvoice decodeInvoice(String raw) {
  final s = normalizeInvoice(raw);
  if (!s.startsWith('ln')) return const DecodedInvoice(InvoiceKind.invalid);
  final dec = bech32Decode(s, maxLength: 2048);
  if (dec == null) return const DecodedInvoice(InvoiceKind.invalid);
  final hrp = dec.$1;
  if (!hrp.startsWith(lnHrp)) {
    return DecodedInvoice(
      hrp.startsWith('lnbc') || hrp.startsWith('lntb') || hrp.startsWith('lntbs')
          ? InvoiceKind.otherNetwork
          : InvoiceKind.invalid,
    );
  }
  final sats = _amountFromPart(hrp.substring(lnHrp.length));
  if (sats == null) return const DecodedInvoice(InvoiceKind.invalid);
  // Campos con etiqueta tras la fecha, hasta la firma (104 palabras al final).
  final words = dec.$2;
  String? note;
  var i = 7;
  while (i + 3 <= words.length - 104) {
    final tag = words[i], len = (words[i + 1] << 5) | words[i + 2];
    final end = i + 3 + len;
    if (end > words.length - 104) return const DecodedInvoice(InvoiceKind.invalid);
    if (tag == 13) {
      final b =
          convertBits(words.sublist(i + 3, end), 5, 8, pad: false) ??
          convertBits(words.sublist(i + 3, end), 5, 8, pad: true);
      if (b != null) {
        // Los bits de relleno pueden dejar un byte 0 al final.
        final bytes = [...b];
        while (bytes.isNotEmpty && bytes.last == 0) {
          bytes.removeLast();
        }
        note = utf8.decode(bytes, allowMalformed: true);
      }
    }
    i = end;
  }
  return DecodedInvoice(InvoiceKind.regtest, sats: sats, note: note);
}

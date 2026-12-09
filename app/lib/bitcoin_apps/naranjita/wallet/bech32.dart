// Bech32 (BIP173) y direcciones SegWit v0. Solo v0: Naranjita usa P2WPKH. Bech32m (BIP350, v1+)
// no hace falta todavía.

import 'dart:typed_data';

const _charset = 'qpzry9x8gf2tvdw0s3jn54khce6mua7l';
const _gen = [0x3b6a57b2, 0x26508e6d, 0x1ea119fa, 0x3d4233dd, 0x2a1462b3];

int _polymod(List<int> values) {
  var chk = 1;
  for (final v in values) {
    final b = chk >> 25;
    chk = ((chk & 0x1ffffff) << 5) ^ v;
    for (var i = 0; i < 5; i++) {
      if ((b >> i) & 1 == 1) chk ^= _gen[i];
    }
  }
  return chk;
}

List<int> _hrpExpand(String hrp) => [for (final c in hrp.codeUnits) c >> 5, 0, for (final c in hrp.codeUnits) c & 31];

String bech32Encode(String hrp, List<int> data) {
  final values = [..._hrpExpand(hrp), ...data];
  final mod = _polymod([...values, 0, 0, 0, 0, 0, 0]) ^ 1;
  final checksum = [for (var i = 0; i < 6; i++) (mod >> (5 * (5 - i))) & 31];
  return '${hrp}1${[...data, ...checksum].map((d) => _charset[d]).join()}';
}

/// Devuelve (hrp, datos sin checksum) o null si la cadena no es Bech32 válido. [maxLength]: 90 en
/// las direcciones (BIP173); las facturas de Lightning (BOLT11) no tienen ese límite.
(String, List<int>)? bech32Decode(String s, {int maxLength = 90}) {
  if (s.length > maxLength) return null;
  if (s.codeUnits.any((c) => c < 33 || c > 126)) return null;
  if (s.toLowerCase() != s && s.toUpperCase() != s) return null; // mayúsculas y minúsculas mezcladas
  final lower = s.toLowerCase();
  final pos = lower.lastIndexOf('1');
  if (pos < 1 || pos + 7 > lower.length) return null;
  final hrp = lower.substring(0, pos);
  final data = <int>[];
  for (final ch in lower.substring(pos + 1).split('')) {
    final d = _charset.indexOf(ch);
    if (d < 0) return null;
    data.add(d);
  }
  if (_polymod([..._hrpExpand(hrp), ...data]) != 1) return null;
  return (hrp, data.sublist(0, data.length - 6));
}

/// Reagrupa bits (8 → 5 al codificar; 5 → 8 al decodificar).
List<int>? convertBits(List<int> data, int from, int to, {required bool pad}) {
  var acc = 0, bits = 0;
  final out = <int>[];
  final maxv = (1 << to) - 1;
  for (final v in data) {
    if (v < 0 || v >> from != 0) return null;
    acc = (acc << from) | v;
    bits += from;
    while (bits >= to) {
      bits -= to;
      out.add((acc >> bits) & maxv);
    }
  }
  if (pad) {
    if (bits > 0) out.add((acc << (to - bits)) & maxv);
  } else if (bits >= from || ((acc << (to - bits)) & maxv) != 0) {
    return null;
  }
  return out;
}

/// Dirección SegWit v0 (P2WPKH con 20 bytes, P2WSH con 32).
String segwitV0Address(String hrp, List<int> program) {
  if (program.length != 20 && program.length != 32) throw ArgumentError('Programa v0 de longitud no válida');
  return bech32Encode(hrp, [0, ...convertBits(program, 8, 5, pad: true)!]);
}

/// Decodifica una dirección SegWit v0 de la red [hrp]. Null si no es válida o es de otra red.
Uint8List? decodeSegwitV0(String hrp, String address) {
  final dec = bech32Decode(address);
  if (dec == null || dec.$1 != hrp || dec.$2.isEmpty) return null;
  final version = dec.$2.first;
  if (version != 0) return null; // v1+ va con Bech32m (BIP350)
  final prog = convertBits(dec.$2.sublist(1), 5, 8, pad: false);
  if (prog == null || (prog.length != 20 && prog.length != 32)) return null;
  return Uint8List.fromList(prog);
}

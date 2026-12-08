// Funciones hash que necesita la wallet: SHA-256 y SHA-512 (paquete `crypto`), PBKDF2-HMAC-SHA512
// (BIP39), RIPEMD-160 y HASH160 (direcciones). Dart puro, sin red.

import 'dart:typed_data';

import 'package:crypto/crypto.dart' as c;

Uint8List sha256(List<int> data) => Uint8List.fromList(c.sha256.convert(data).bytes);

Uint8List hmacSha512(List<int> key, List<int> data) => Uint8List.fromList(c.Hmac(c.sha512, key).convert(data).bytes);

/// PBKDF2 con HMAC-SHA512 (RFC 8018). BIP39 lo usa con 2048 iteraciones y 64 bytes.
Uint8List pbkdf2HmacSha512(List<int> password, List<int> salt, int iterations, int length) {
  final hmac = c.Hmac(c.sha512, password);
  final out = BytesBuilder(copy: false);
  for (var block = 1; out.length < length; block++) {
    final first = [...salt, (block >> 24) & 0xff, (block >> 16) & 0xff, (block >> 8) & 0xff, block & 0xff];
    var u = hmac.convert(first).bytes;
    final t = Uint8List.fromList(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < t.length; j++) {
        t[j] ^= u[j];
      }
    }
    out.add(t);
  }
  return Uint8List.sublistView(out.takeBytes(), 0, length);
}

/// RIPEMD-160(SHA-256(data)): el programa de una dirección P2WPKH.
Uint8List hash160(List<int> data) => ripemd160(sha256(data));

/// RIPEMD-160 (Dobbertin, Bosselaers y Preneel, 1996). Solo lo usa [hash160].
Uint8List ripemd160(List<int> data) {
  final len = data.length;
  final padded = len + 1 + ((55 - len) % 64 + 64) % 64 + 8;
  final msg = Uint8List(padded)..setAll(0, data);
  msg[len] = 0x80;
  final bits = len * 8;
  for (var i = 0; i < 8; i++) {
    msg[padded - 8 + i] = (bits >> (8 * i)) & 0xff; // little endian (los bits altos son 0 en la práctica)
  }

  var h0 = 0x67452301, h1 = 0xefcdab89, h2 = 0x98badcfe, h3 = 0x10325476, h4 = 0xc3d2e1f0;
  final x = List<int>.filled(16, 0);
  for (var off = 0; off < padded; off += 64) {
    for (var i = 0; i < 16; i++) {
      final p = off + i * 4;
      x[i] = msg[p] | (msg[p + 1] << 8) | (msg[p + 2] << 16) | (msg[p + 3] << 24);
    }
    var al = h0, bl = h1, cl = h2, dl = h3, el = h4;
    var ar = h0, br = h1, cr = h2, dr = h3, er = h4;
    for (var j = 0; j < 80; j++) {
      final round = j ~/ 16;
      var t = _add(_add(al, _f(round, bl, cl, dl)), _add(x[_rl[j]], _kl[round]));
      t = _add(_rotl(t, _sl[j]), el);
      al = el;
      el = dl;
      dl = _rotl(cl, 10);
      cl = bl;
      bl = t;

      t = _add(_add(ar, _f(4 - round, br, cr, dr)), _add(x[_rr[j]], _kr[round]));
      t = _add(_rotl(t, _sr[j]), er);
      ar = er;
      er = dr;
      dr = _rotl(cr, 10);
      cr = br;
      br = t;
    }
    final t = _add(_add(h1, cl), dr);
    h1 = _add(_add(h2, dl), er);
    h2 = _add(_add(h3, el), ar);
    h3 = _add(_add(h4, al), br);
    h4 = _add(_add(h0, bl), cr);
    h0 = t;
  }
  final out = Uint8List(20);
  final hs = [h0, h1, h2, h3, h4];
  for (var i = 0; i < 5; i++) {
    for (var b = 0; b < 4; b++) {
      out[i * 4 + b] = (hs[i] >> (8 * b)) & 0xff;
    }
  }
  return out;
}

int _add(int a, int b) => (a + b) & 0xffffffff;
int _rotl(int x, int n) => ((x << n) | (x >> (32 - n))) & 0xffffffff;

int _f(int round, int x, int y, int z) {
  switch (round) {
    case 0:
      return x ^ y ^ z;
    case 1:
      return (x & y) | (~x & 0xffffffff & z);
    case 2:
      return ((x | (~y & 0xffffffff)) ^ z) & 0xffffffff;
    case 3:
      return (x & z) | (y & ~z & 0xffffffff);
    default:
      return (x ^ (y | (~z & 0xffffffff))) & 0xffffffff;
  }
}

const _kl = [0x00000000, 0x5a827999, 0x6ed9eba1, 0x8f1bbcdc, 0xa953fd4e];
const _kr = [0x50a28be6, 0x5c4dd124, 0x6d703ef3, 0x7a6d76e9, 0x00000000];

const _rl = [
  0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, //
  7, 4, 13, 1, 10, 6, 15, 3, 12, 0, 9, 5, 2, 14, 11, 8,
  3, 10, 14, 4, 9, 15, 8, 1, 2, 7, 0, 6, 13, 11, 5, 12,
  1, 9, 11, 10, 0, 8, 12, 4, 13, 3, 7, 15, 14, 5, 6, 2,
  4, 0, 5, 9, 7, 12, 2, 10, 14, 1, 3, 8, 11, 6, 15, 13,
];
const _rr = [
  5, 14, 7, 0, 9, 2, 11, 4, 13, 6, 15, 8, 1, 10, 3, 12, //
  6, 11, 3, 7, 0, 13, 5, 10, 14, 15, 8, 12, 4, 9, 1, 2,
  15, 5, 1, 3, 7, 14, 6, 9, 11, 8, 12, 2, 10, 0, 4, 13,
  8, 6, 4, 1, 3, 11, 15, 0, 5, 12, 2, 13, 9, 7, 10, 14,
  12, 15, 10, 4, 1, 5, 8, 7, 6, 2, 13, 14, 0, 3, 9, 11,
];
const _sl = [
  11, 14, 15, 12, 5, 8, 7, 9, 11, 13, 14, 15, 6, 7, 9, 8, //
  7, 6, 8, 13, 11, 9, 7, 15, 7, 12, 15, 9, 11, 7, 13, 12,
  11, 13, 6, 7, 14, 9, 13, 15, 14, 8, 13, 6, 5, 12, 7, 5,
  11, 12, 14, 15, 14, 15, 9, 8, 9, 14, 5, 6, 8, 6, 5, 12,
  9, 15, 5, 11, 6, 8, 13, 12, 5, 12, 13, 14, 11, 8, 5, 6,
];
const _sr = [
  8, 9, 9, 11, 13, 15, 15, 5, 7, 7, 8, 11, 14, 14, 12, 6, //
  9, 13, 15, 7, 12, 8, 9, 11, 7, 7, 12, 7, 6, 15, 13, 11,
  9, 7, 15, 11, 8, 6, 6, 14, 12, 13, 5, 14, 13, 13, 7, 5,
  15, 5, 8, 11, 14, 14, 6, 14, 6, 9, 12, 9, 12, 5, 15, 8,
  8, 5, 12, 9, 12, 5, 14, 6, 8, 13, 6, 5, 15, 13, 11, 11,
];

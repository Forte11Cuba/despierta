// Lo mínimo de la curva secp256k1 para BIP32: sumar escalares módulo n y calcular la clave
// pública comprimida de una clave privada (k·G). Coordenadas jacobianas con BigInt.
//
// No es de tiempo constante: no hace falta. Las semillas del juego son de práctica, se tratan
// como comprometidas y solo sirven en regtest (docs/architecture.md §0; specs/01-melting-money.md §7.1).

import 'dart:typed_data';

final BigInt _p = BigInt.parse('fffffffffffffffffffffffffffffffffffffffffffffffffffffffefffffc2f', radix: 16);

/// Orden del grupo.
final BigInt curveOrder = BigInt.parse('fffffffffffffffffffffffffffffffebaaedce6af48a03bbfd25e8cd0364141', radix: 16);

final BigInt _gx = BigInt.parse('79be667ef9dcbbac55a06295ce870b07029bfcdb2dce28d959f2815b16f81798', radix: 16);
final BigInt _gy = BigInt.parse('483ada7726a3c4655da4fbfc0e1108a8fd17b448a68554199c47d08ffb10d4b8', radix: 16);

class _Jac {
  const _Jac(this.x, this.y, this.z);
  final BigInt x, y, z;
  bool get infinity => z == BigInt.zero;
}

final _inf = _Jac(BigInt.one, BigInt.one, BigInt.zero);

_Jac _double(_Jac a) {
  if (a.infinity || a.y == BigInt.zero) return _inf;
  final ysq = (a.y * a.y) % _p;
  final s = (BigInt.from(4) * a.x * ysq) % _p;
  final m = (BigInt.from(3) * a.x * a.x) % _p; // a = 0 en secp256k1
  final nx = (m * m - BigInt.two * s) % _p;
  final ny = (m * (s - nx) - BigInt.from(8) * ysq * ysq) % _p;
  final nz = (BigInt.two * a.y * a.z) % _p;
  return _Jac(nx, ny, nz);
}

_Jac _add(_Jac a, _Jac b) {
  if (a.infinity) return b;
  if (b.infinity) return a;
  final z1z1 = (a.z * a.z) % _p;
  final z2z2 = (b.z * b.z) % _p;
  final u1 = (a.x * z2z2) % _p;
  final u2 = (b.x * z1z1) % _p;
  final s1 = (a.y * b.z * z2z2) % _p;
  final s2 = (b.y * a.z * z1z1) % _p;
  if (u1 == u2) return s1 == s2 ? _double(a) : _inf;
  final h = (u2 - u1) % _p;
  final r = (s2 - s1) % _p;
  final h2 = (h * h) % _p;
  final h3 = (h * h2) % _p;
  final u1h2 = (u1 * h2) % _p;
  final nx = (r * r - h3 - BigInt.two * u1h2) % _p;
  final ny = (r * (u1h2 - nx) - s1 * h3) % _p;
  final nz = (h * a.z * b.z) % _p;
  return _Jac(nx, ny, nz);
}

/// Clave pública comprimida (33 bytes) de la clave privada [k] (1 ≤ k < n).
Uint8List publicKeyOf(BigInt k) {
  if (k <= BigInt.zero || k >= curveOrder) throw ArgumentError('Clave privada fuera de rango');
  var r = _inf;
  var g = _Jac(_gx, _gy, BigInt.one);
  for (var i = 0; i < k.bitLength; i++) {
    if ((k >> i).isOdd) r = _add(r, g);
    g = _double(g);
  }
  final zi = r.z.modInverse(_p);
  final zi2 = (zi * zi) % _p;
  final x = (r.x * zi2) % _p;
  final y = (r.y * zi2 * zi) % _p;
  return Uint8List.fromList([y.isEven ? 2 : 3, ...bigToBytes(x, 32)]);
}

BigInt bytesToBig(List<int> b) {
  var r = BigInt.zero;
  for (final x in b) {
    r = (r << 8) | BigInt.from(x);
  }
  return r;
}

Uint8List bigToBytes(BigInt v, int length) {
  final out = Uint8List(length);
  var x = v;
  for (var i = length - 1; i >= 0; i--) {
    out[i] = (x & BigInt.from(0xff)).toInt();
    x = x >> 8;
  }
  return out;
}

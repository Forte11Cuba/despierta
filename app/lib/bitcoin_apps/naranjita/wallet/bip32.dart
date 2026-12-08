// BIP32: claves extendidas privadas y derivación de hijas (normales y endurecidas).

import 'dart:convert';
import 'dart:typed_data';

import 'hashes.dart';
import 'secp256k1.dart';

const hardened = 0x80000000;

class ExtendedKey {
  ExtendedKey._(this.privateKey, this.chainCode, {this.depth = 0, this.parentFingerprint = 0, this.index = 0});

  /// Clave maestra a partir de la semilla (BIP32, "Bitcoin seed").
  factory ExtendedKey.master(List<int> seed) {
    final i = hmacSha512(utf8.encode('Bitcoin seed'), seed);
    final k = bytesToBig(i.sublist(0, 32));
    if (k == BigInt.zero || k >= curveOrder) throw StateError('Semilla no válida para BIP32');
    return ExtendedKey._(Uint8List.sublistView(i, 0, 32), Uint8List.sublistView(i, 32));
  }

  final Uint8List privateKey;
  final Uint8List chainCode;
  final int depth;
  final int parentFingerprint;
  final int index;

  late final Uint8List publicKey = publicKeyOf(bytesToBig(privateKey));

  /// Primeros 4 bytes de HASH160 de la clave pública.
  int get fingerprint {
    final h = hash160(publicKey);
    return (h[0] << 24) | (h[1] << 16) | (h[2] << 8) | h[3];
  }

  /// Hija número [i]; endurecida si i ≥ 2³¹.
  ExtendedKey child(int i) {
    final data = BytesBuilder(copy: false);
    if (i >= hardened) {
      data
        ..addByte(0)
        ..add(privateKey);
    } else {
      data.add(publicKey);
    }
    data.add([(i >> 24) & 0xff, (i >> 16) & 0xff, (i >> 8) & 0xff, i & 0xff]);
    final h = hmacSha512(chainCode, data.takeBytes());
    final il = bytesToBig(h.sublist(0, 32));
    final k = (il + bytesToBig(privateKey)) % curveOrder;
    // Caso con probabilidad < 2⁻¹²⁷: BIP32 dice pasar al índice siguiente.
    if (il >= curveOrder || k == BigInt.zero) return child(i + 1);
    return ExtendedKey._(
      bigToBytes(k, 32),
      Uint8List.sublistView(h, 32),
      depth: depth + 1,
      parentFingerprint: fingerprint,
      index: i,
    );
  }

  /// Ruta como `m/84'/1'/0'/0/0` (también admite `h` o `H` para las endurecidas).
  ExtendedKey derivePath(String path) {
    final parts = path.split('/');
    if (parts.first != 'm') throw ArgumentError('La ruta debe empezar por m: $path');
    var key = this;
    for (final p in parts.skip(1)) {
      final hard = p.endsWith("'") || p.endsWith('h') || p.endsWith('H');
      final n = int.parse(hard ? p.substring(0, p.length - 1) : p);
      if (n < 0 || n >= hardened) throw ArgumentError('Índice fuera de rango: $p');
      key = key.child(hard ? n + hardened : n);
    }
    return key;
  }
}

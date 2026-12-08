// BIP39: entropía → frase de palabras → semilla de 64 bytes. Lista inglesa.

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'bip39_english.dart';
import 'hashes.dart';

/// Frase de [entropy] (16, 20, 24, 28 o 32 bytes → 12 a 24 palabras).
String entropyToMnemonic(List<int> entropy) {
  final n = entropy.length;
  if (n < 16 || n > 32 || n % 4 != 0) throw ArgumentError('Entropía de longitud no válida: $n');
  final checksumBits = n * 8 ~/ 32;
  final hash = sha256(entropy);
  final bits = StringBuffer();
  for (final b in entropy) {
    bits.write(b.toRadixString(2).padLeft(8, '0'));
  }
  bits.write(hash[0].toRadixString(2).padLeft(8, '0').substring(0, checksumBits));
  final s = bits.toString();
  return [for (var i = 0; i < s.length; i += 11) bip39English[int.parse(s.substring(i, i + 11), radix: 2)]].join(' ');
}

/// Frase nueva de [words] palabras con entropía segura del sistema ([Random.secure]).
String generateMnemonic({int words = 12, Random? random}) {
  final rnd = random ?? Random.secure();
  final bytes = words * 11 * 32 ~/ 33 ~/ 8;
  return entropyToMnemonic([for (var i = 0; i < bytes; i++) rnd.nextInt(256)]);
}

/// La frase tiene palabras de la lista y su checksum cuadra.
bool validateMnemonic(String mnemonic) {
  final words = mnemonic.trim().split(RegExp(r'\s+'));
  if (words.length < 12 || words.length > 24 || words.length % 3 != 0) return false;
  final bits = StringBuffer();
  for (final w in words) {
    final i = _index[w];
    if (i == null) return false;
    bits.write(i.toRadixString(2).padLeft(11, '0'));
  }
  final s = bits.toString();
  final checksumBits = s.length ~/ 33;
  final entBits = s.length - checksumBits;
  final entropy = [for (var i = 0; i < entBits; i += 8) int.parse(s.substring(i, i + 8), radix: 2)];
  return entropyToMnemonic(entropy) == words.join(' ');
}

final Map<String, int> _index = {for (var i = 0; i < bip39English.length; i++) bip39English[i]: i};

/// Semilla BIP39 (PBKDF2-HMAC-SHA512, 2048 iteraciones). La lista inglesa es ASCII, así que la
/// normalización NFKD no cambia la frase; la contraseña opcional debe ser ASCII también.
Uint8List mnemonicToSeed(String mnemonic, {String passphrase = ''}) {
  final m = mnemonic.trim().split(RegExp(r'\s+')).join(' ');
  return pbkdf2HmacSha512(utf8.encode(m), utf8.encode('mnemonic$passphrase'), 2048, 64);
}

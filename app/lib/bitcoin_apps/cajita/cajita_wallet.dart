// Claves y derivación de la cajita (specs/08-the-fortress.md §8.3). Dart puro.
//
// Reglas:
// - Solo derivación BIP84 en regtest (`m/84'/1'/0'`, direcciones `bcrt1q…`), nunca mainnet.
// - Separada del módulo de Naranjita: Naranjita solo recibe la huella y direcciones de solo mirar.
// - La contraseña extra (passphrase BIP-39) cambia la semilla derivada, la huella y las direcciones.

import 'dart:math';

import '../naranjita/wallet/bech32.dart';
import '../naranjita/wallet/bip32.dart';
import '../naranjita/wallet/bip39.dart';
import '../naranjita/wallet/bip39_english.dart';
import '../naranjita/wallet/hashes.dart';
import '../naranjita/wallet/naranjita_wallet.dart' show regtestHrp;

/// Longitud permitida de la contraseña extra en el juego (specs/08-the-fortress.md §8.3).
const cajitaPassphraseMin = 8;
const cajitaPassphraseMax = 16;

/// Resultado de comprobar la contraseña extra al crear la wallet.
enum CajitaPassphraseError { ok, tooShort, tooLong, invalidChars, inSeed }

/// Cuenta derivada de la cajita (solo lo que deja mirar: huella de 8 hex y dirección `bcrt1q…`).
class CajitaAccount {
  const CajitaAccount({required this.fingerprint, required this.address, required this.addressIndex});

  /// Huella de la llave maestra (primeros 4 bytes de HASH160(pubkey), 8 caracteres hex).
  final String fingerprint;

  /// Dirección BIP84 de regtest (`bcrt1q…`) en `m/84'/1'/0'/0/[addressIndex]`.
  final String address;

  final int addressIndex;
}

/// Genera una semilla nueva de 12 palabras BIP-39 (lista inglesa) con entropía segura del sistema.
String generateCajitaMnemonic({Random? random}) => generateMnemonic(words: 12, random: random);

/// Comprueba si [mnemonic] es una frase BIP-39 inglesa válida.
bool isValidCajitaMnemonic(String mnemonic) => validateMnemonic(mnemonic);

/// Comprueba las reglas del juego para la contraseña extra: solo minúsculas `a`–`z`, de 8 a 16
/// letras, y ninguna de las 12 palabras de [seedWords].
CajitaPassphraseError validateCajitaPassphrase(String passphrase, List<String> seedWords) {
  if (!RegExp(r'^[a-z]*$').hasMatch(passphrase)) return CajitaPassphraseError.invalidChars;
  if (passphrase.length < cajitaPassphraseMin) return CajitaPassphraseError.tooShort;
  if (passphrase.length > cajitaPassphraseMax) return CajitaPassphraseError.tooLong;
  final lowerSeed = {for (final w in seedWords) w.trim().toLowerCase()};
  if (lowerSeed.contains(passphrase)) return CajitaPassphraseError.inSeed;
  return CajitaPassphraseError.ok;
}

final Map<String, CajitaAccount> _accountCache = {};

/// Deriva la huella maestra (8 hex) y la dirección de recibir `m/84'/1'/0'/0/[addressIndex]`
/// en regtest (`bcrt1q…`) a partir de [mnemonic] y [passphrase].
CajitaAccount deriveCajitaAccount(String mnemonic, {String passphrase = '', int addressIndex = 0}) {
  final cacheKey = '$mnemonic\x00$passphrase\x00$addressIndex';
  final cached = _accountCache[cacheKey];
  if (cached != null) return cached;
  final seed = mnemonicToSeed(mnemonic, passphrase: passphrase);
  final master = ExtendedKey.master(seed);
  final fpBytes = hash160(master.publicKey).sublist(0, 4);
  final fp = [for (final b in fpBytes) b.toRadixString(16).padLeft(2, '0')].join();
  final key = master.derivePath("m/84'/1'/0'/0/$addressIndex");
  final addr = segwitV0Address(regtestHrp, hash160(key.publicKey));
  final acct = CajitaAccount(fingerprint: fp, address: addr, addressIndex: addressIndex);
  if (_accountCache.length >= 16) _accountCache.clear();
  _accountCache[cacheKey] = acct;
  return acct;
}

/// Punto de entrada para `compute(...)` en un isolate (evita tirones de PBKDF2 en gama baja).
CajitaAccount deriveCajitaAccountFromArgs(List<Object> args) => deriveCajitaAccount(
  args[0] as String,
  passphrase: args[1] as String,
  addressIndex: args[2] as int,
);

/// Palabras de la lista BIP-39 inglesa que empiezan por [prefix] (en minúsculas).
List<String> bip39Candidates(String prefix) {
  final p = prefix.toLowerCase();
  if (p.isEmpty) return bip39English;
  return [
    for (final w in bip39English)
      if (w.startsWith(p)) w,
  ];
}

/// Conjunto de letras `a`–`z` que pueden seguir a [prefix] para formar al menos una palabra BIP-39.
Set<String> bip39ValidNextLetters(String prefix) {
  final p = prefix.toLowerCase();
  final len = p.length;
  final out = <String>{};
  for (final w in bip39English) {
    if (w.length > len && w.startsWith(p)) {
      out.add(w[len]);
    }
  }
  return out;
}

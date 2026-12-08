// Claves de Naranjita: semilla BIP39 de 12 palabras generada en el teléfono y dirección de
// recibir BIP84 de regtest (specs/01-melting-money.md §7.1).
//
// Reglas del proyecto (docs/architecture.md §0 y restricciones de la app):
// - Una semilla BIP39 vale en cualquier red, así que lo que se restringe es la derivación: aquí
//   solo existe la ruta de pruebas (coin type 1') y el prefijo de regtest `bcrt`. No hay forma de
//   pedir una dirección de mainnet, y [isGameAddress] rechaza `bc1…` y `tb1…`.
// - Las semillas del juego se tratan como comprometidas: no se protegen como las de una wallet
//   real (van en el archivo de la partida), y el juego nunca pide sats reales.
// - Todo local, sin red.

import 'dart:typed_data';

import 'bech32.dart';
import 'bip32.dart';
import 'bip39.dart';
import 'hashes.dart';

/// Prefijo (HRP) de las direcciones SegWit de regtest.
const regtestHrp = 'bcrt';

/// BIP84, red de pruebas (coin type 1'), cuenta 0, cadena de recibir, primera dirección.
/// El Modo Simulador real usará la misma ruta con la misma semilla (spec §7.1).
const receivePath = "m/84'/1'/0'/0/0";

/// Semilla nueva de 12 palabras, con entropía segura del sistema.
String newGameMnemonic() => generateMnemonic(words: 12);

/// Dirección P2WPKH de regtest (`bcrt1q…`) de la ruta [path] (por defecto [receivePath]).
///
/// Tarda: PBKDF2 hace 2048 rondas de HMAC-SHA512. En el teléfono se llama fuera del hilo de la
/// interfaz (ver `GameController`).
String deriveRegtestAddress(String mnemonic, {String path = receivePath}) {
  if (!path.startsWith("m/84'/1'/")) throw ArgumentError('Naranjita solo deriva rutas BIP84 de pruebas');
  final key = ExtendedKey.master(mnemonicToSeed(mnemonic)).derivePath(path);
  return segwitV0Address(regtestHrp, hash160(key.publicKey));
}

/// La dirección es de regtest, P2WPKH (`bcrt1q`, 20 bytes) y su checksum Bech32 cuadra.
bool isGameAddress(String address) {
  if (!address.toLowerCase().startsWith('${regtestHrp}1q')) return false;
  final Uint8List? program = decodeSegwitV0(regtestHrp, address);
  return program != null && program.length == 20;
}

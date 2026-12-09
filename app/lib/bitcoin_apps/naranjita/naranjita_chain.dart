// La cadena de bloques simulada de Naranjita 1.1 (specs/02-everyones-ledger.md §7, script.md §2.5).
//
// Sin red: el número de bloque, el id de la transacción y las demás transacciones de un bloque se
// derivan de forma determinista (SHA-256), para que sean siempre los mismos en la misma partida.
// En el Modo Simulador real saldrán de la regtest del curso. Solo se muestran direcciones de
// regtest (`bcrt1q…`), y las de los demás van abreviadas: no son direcciones reales de nadie.
// Dart puro.

import 'dart:convert';

import 'package:crypto/crypto.dart';

List<int> _hash(String s) => sha256.convert(utf8.encode(s)).bytes;

int _u32(List<int> b, int at) => (b[at] << 24) | (b[at + 1] << 16) | (b[at + 2] << 8) | b[at + 3];

/// Id de la transacción: 64 caracteres hexadecimales.
String deriveTxid(String mnemonic, int index, int sats) =>
    sha256.convert(utf8.encode('despierta/tx/$index/$sats/$mnemonic')).toString();

/// Bloque del primer pago confirmado: en el rango de una regtest de curso (de 2000 a 7999).
int baseHeight(String mnemonic) => 2000 + _u32(_hash('despierta/height/$mnemonic'), 0) % 6000;

/// "abcd efgh …": grupos de 4, como la dirección en Recibir.
String groupsOf4(String s) {
  final b = StringBuffer();
  for (var i = 0; i < s.length; i += 4) {
    if (i > 0) b.write(' ');
    b.write(s.substring(i, i + 4 > s.length ? s.length : i + 4));
  }
  return b.toString();
}

/// Dirección abreviada: "bcrt1qab3f…k9x2".
String shortAddress(String address) =>
    address.length <= 16 ? address : '${address.substring(0, 10)}…${address.substring(address.length - 4)}';

class BlockTx {
  const BlockTx(this.sats, this.from, this.to, {this.mine = false});

  final int sats;

  /// Direcciones abreviadas (`bcrt1q…`): de dónde sale y a dónde va.
  final String from;
  final String to;

  /// La del jugador.
  final bool mine;
}

const _bech32 = 'qpzry9x8gf2tvdw0s3jn54khce6mua7l';

/// Una dirección de regtest abreviada, inventada a partir de [seed]: no es de nadie.
String fakeShortAddress(String seed) {
  final r = _hash('despierta/addr/$seed');
  final chars = [for (var k = 0; k < 8; k++) _bech32[r[k] % 32]].join();
  return 'bcrt1q${chars.substring(0, 4)}…${chars.substring(4)}';
}

/// Dirección (abreviada) de quien le pagó al jugador: siempre la misma para la misma partida.
String payerShortAddress(String mnemonic, int index) => fakeShortAddress('payer/$index/$mnemonic');

/// Transacciones de un bloque: unas pocas, generadas por el motor, cada una de una dirección a
/// otra. Si [mine] no es null, la del jugador va entre ellas, en un sitio que depende del bloque.
List<BlockTx> blockTransactions(int height, {BlockTx? mine}) {
  final h = _hash('despierta/block/$height');
  final count = 3 + h[0] % 3; // 3–5 ajenas
  final out = <BlockTx>[];
  for (var i = 0; i < count; i++) {
    final r = _hash('despierta/block/$height/$i');
    final sats = 1000 + _u32(r, 0) % 250000;
    out.add(BlockTx(sats ~/ 100 * 100, fakeShortAddress('$height/$i/from'), fakeShortAddress('$height/$i/to')));
  }
  if (mine != null) out.insert(h[1] % (count + 1), mine);
  return out;
}

/// Cuántas transacciones tiene el bloque [height] (con la del jugador, si está en él).
int blockTxCount(int height, {bool withMine = false}) =>
    3 + _hash('despierta/block/$height')[0] % 3 + (withMine ? 1 : 0);

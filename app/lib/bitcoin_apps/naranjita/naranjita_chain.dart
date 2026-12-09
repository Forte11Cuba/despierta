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

/// Bloque del primer pago confirmado: en el rango de una regtest de curso (de 2000 a 7999). Solo
/// sirve para poner la cadena la primera vez (ver [SimChain]); después la altura ya no depende de
/// ninguna semilla.
int baseHeight(String mnemonic) => 2000 + _u32(_hash('despierta/height/$mnemonic'), 0) % 6000;

/// La cadena simulada: una sola por partida, la misma para todas las wallets y todos los teléfonos
/// de la historia ("el libro de todos"). Se guarda en la partida (`GameState`), fuera del estado de
/// la wallet, y su altura solo crece: cambiar de semilla o de teléfono no la mueve.
class SimChain {
  SimChain([this._tip]);

  int? _tip;

  /// Altura del bloque más nuevo. Null hasta que alguna wallet la necesita (Naranjita 1.1).
  int? get tip => _tip;

  /// Pone la cadena en [height] si aún no la hay.
  void start(int height) => _tip ??= height;

  /// Llegan [n] bloques encima. Sin cadena, no hace nada.
  void advance(int n) {
    if (_tip != null && n > 0) _tip = _tip! + n;
  }

  /// Sube la altura hasta [height] si va por debajo (nunca la baja).
  void raiseTo(int? height) {
    if (height != null && (_tip == null || height > _tip!)) _tip = height;
  }

  SimChain copy() => SimChain(_tip);
}

/// Desfase (0–7 min) de la hora de salida del bloque [height] respecto a la rejilla de 10 minutos.
int _jitter(int height) => _hash('despierta/time/$height')[0] % 8;

/// Minutos entre el bloque `height - 1` y el [height]: de 3 a 17, media de 10, distintos en cada
/// bloque pero siempre los mismos (sin azar real), para no enseñar "un bloque cada 10 minutos
/// exactos". Cada bloque sale a `10 × altura + desfase`: así, contados desde el más nuevo, N bloques
/// son N × 10 minutos ± 7, y las cuentas del guion (p. ej. 197 confirmaciones en 32 h 43 min)
/// siguen cuadrando.
int blockInterval(int height) => 10 + _jitter(height) - _jitter(height - 1);

/// Minutos desde que salió el bloque [height], con [tip] el más nuevo (0: "ahora").
int blockAge(int tip, int height) => tip == height ? 0 : 10 * (tip - height) + _jitter(tip) - _jitter(height);

/// [blockAge] de los [count] bloques desde el más nuevo hacia atrás: `[i]` es el bloque `tip - i`.
List<int> blockAges(int tip, int count) => [for (var i = 0; i < count; i++) blockAge(tip, tip - i)];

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

/// Unos pagos de ejemplo de un bloque (de 3 a 5), generados por el motor, cada uno de una
/// dirección a otra. El resto se cuenta ("… y N más"), no se lista.
List<BlockTx> blockTransactions(int height) {
  final h = _hash('despierta/block/$height');
  final count = 3 + h[0] % 3;
  return [
    for (var i = 0; i < count; i++)
      () {
        final r = _hash('despierta/block/$height/$i');
        final sats = 1000 + _u32(r, 0) % 250000;
        return BlockTx(sats ~/ 100 * 100, fakeShortAddress('$height/$i/from'), fakeShortAddress('$height/$i/to'));
      }(),
  ];
}

/// Cuántas transacciones tiene el bloque [height], con la de las monedas nuevas y la del jugador
/// si va en él: de 1 500 a 4 000, como un bloque lleno.
int blockTxCount(int height) => 1500 + _u32(_hash('despierta/count/$height'), 0) % 2501;

/// Tamaño del bloque [height] en décimas de MB: de 1,6 a 2,3 (todos van llenos).
int blockSizeTenths(int height) => 16 + _hash('despierta/size/$height')[0] % 8;

/// Comisión mediana del bloque [height], en sat/vB (de 2 a 25).
int blockMedianFee(int height) => 2 + _hash('despierta/fee/$height')[0] % 24;

/// Un bloque en espera (Naranjita 1.3): lo que entraría en los próximos bloques, de la comisión
/// más alta a la más baja. [minutes]: cuándo saldría, más o menos.
class PendingBlock {
  const PendingBlock(this.minutes, this.feeRate);

  final int minutes;

  /// Comisión aproximada, en sat/vB.
  final int feeRate;
}

/// Los [n] bloques en espera encima de [tip]: el primero en ~10 minutos con la comisión más alta;
/// cada siguiente, 10 minutos después y más barato. Siempre los mismos para la misma altura.
List<PendingBlock> pendingBlocks(int tip, {int n = 3}) {
  final r = _hash('despierta/pending/$tip');
  var fee = 14 + r[0] % 12; // 14–25
  final out = <PendingBlock>[];
  for (var i = 0; i < n; i++) {
    out.add(PendingBlock(10 * (i + 1), fee));
    fee = fee * (45 + r[i + 1] % 16) ~/ 100; // baja a un 45–60 %
    if (fee < 1) fee = 1;
  }
  return out;
}

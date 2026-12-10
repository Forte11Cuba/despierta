// Marañón, la wallet de fichas de ecash del juego (script.md §2.8, specs/05-the-blackout.md §7).
// Dart puro; se guarda con la partida y se hereda entre capítulos, como Naranjita.
//
// Las fichas son potencias de 2 (como en Cashu) y las fija el guion: el motor solo lleva la cuenta
// de qué fichas tiene el teléfono en cada mint. Sin red: cargar es pagar con Naranjita una factura
// de la mint; pagar sin conexión es pasar fichas que ya tienes (no se pueden partir sin la mint);
// canjear un vale cambia su QR por fichas nuevas; pasar a una wallet paga una factura con fichas.

import 'dart:convert';

import 'package:crypto/crypto.dart';

/// [amount] en fichas de potencias de 2 (su descomposición binaria), de la más grande a la más
/// pequeña.
List<int> powersOfTwo(int amount) => [
  for (var b = 30; b >= 0; b--)
    if (amount >> b & 1 == 1) 1 << b,
];

/// Un vale de papel listo para dibujar: su token falso `cashuB…` (nunca uno real), su cifra, el
/// nombre de su mint y, en una viñeta, dónde va (`screen` o `screen_corners`, fracciones de la
/// imagen).
typedef VoucherDrawing = ({
  String id,
  String token,
  int amount,
  String mint,
  List<double>? screen,
  List<double>? corners,
});

/// Una factura de la mint (Cargar) a la espera de que la pague Naranjita: las fichas que llegan.
class MintBill {
  const MintBill(this.mint, this.tokens);

  final String mint;
  final List<int> tokens;

  int get amount => tokens.fold(0, (a, t) => a + t);

  Map<String, Object?> toJson() => {'mint': mint, 'tokens': tokens};

  static MintBill fromJson(Map j) =>
      MintBill('${j['mint']}', [for (final t in (j['tokens'] as List? ?? const [])) (t as num).toInt()]);
}

class MaranonState {
  MaranonState({
    this.version = '1.0',
    Set<String>? mints,
    Map<String, List<int>>? tokens,
    Map<String, MintBill>? bills,
    Map<String, MintBill>? held,
    Set<String>? paper,
    Set<String>? down,
    this.received,
  }) : mints = mints ?? {},
       tokens = tokens ?? {},
       bills = bills ?? {},
       held = held ?? {},
       paper = paper ?? {},
       down = down ?? {};

  String version;

  /// Mints añadidas (ids de `maranon.mints`).
  final Set<String> mints;

  /// Fichas del teléfono por mint.
  final Map<String, List<int>> tokens;

  /// Facturas de Cargar sin pagar: código de la factura → fichas que llegan.
  final Map<String, MintBill> bills;

  /// Facturas retenidas (Mostrón) pagadas con fichas: las fichas quedan pendientes hasta que se
  /// libera (se van) o se cancela (vuelven). Por código de factura.
  final Map<String, MintBill> held;

  /// Vales en papel en la jaba (ids de `maranon.vouchers`), sin canjear.
  final Set<String> paper;

  /// Mints que no responden (`mint_down`).
  final Set<String> down;

  /// "Fichas recibidas: N sats" pendiente de ver en el inicio (null: nada nuevo).
  int? received;

  List<int> of(String mint) => tokens[mint] ?? const [];

  int balance(String mint) => of(mint).fold(0, (a, t) => a + t);

  int get total => tokens.values.expand((t) => t).fold(0, (a, t) => a + t);

  void add(String mint, List<int> t) => tokens[mint] = [...of(mint), ...t];

  /// ¿Están todas las fichas [t] en [mint]?
  bool has(String mint, List<int> t) {
    final rest = [...of(mint)];
    return t.every(rest.remove);
  }

  /// Quita [t] de las fichas de [mint]. False (y no quita nada) si falta alguna.
  bool take(String mint, List<int> t) {
    final rest = [...of(mint)];
    for (final x in t) {
      if (!rest.remove(x)) return false;
    }
    tokens[mint] = rest;
    return true;
  }

  /// Fichas de [mint] que suman justo [amount] (de las más grandes a las más pequeñas), o null si
  /// no hay ninguna combinación exacta.
  List<int>? exact(String mint, int amount) => _subsetFor(of(mint), amount);

  /// La suma más pequeña de fichas de [mint] que pasa de [amount] (lo que puedes dar sin cambio),
  /// o null si no llega.
  int? smallestOver(String mint, int amount) {
    final sums = <int>{0};
    for (final t in of(mint)) {
      sums.addAll([for (final s in sums) s + t]);
    }
    final over = sums.where((s) => s > amount).toList()..sort();
    return over.firstOrNull;
  }

  /// Las fichas de [mint] que Marañón sugiere dar por [amount] sin conexión (sin datos no se
  /// pueden partir): las que suman justo [amount] o, si no hay, las de menor suma que pasa de él
  /// (con menos fichas si hay empate). Null si no llegan.
  List<int>? suggest(String mint, int amount) => suggestFrom(of(mint), amount);

  static List<int>? suggestFrom(List<int> have, int amount) {
    final exact = _subsetFor(have, amount);
    if (exact != null) return exact;
    final sorted = [...have]..sort((a, b) => b.compareTo(a));
    // Suma → las fichas que la dan (las de menos fichas).
    final best = <int, List<int>>{0: []};
    for (final t in sorted) {
      for (final e in best.entries.toList()) {
        final sum = e.key + t, pick = [...e.value, t];
        final old = best[sum];
        if (old == null || pick.length < old.length) best[sum] = pick;
      }
    }
    final over = best.keys.where((s) => s > amount).toList()..sort();
    return over.isEmpty ? null : best[over.first];
  }

  static List<int>? _subsetFor(List<int> have, int amount) {
    final sorted = [...have]..sort((a, b) => b.compareTo(a));
    List<int>? go(int i, int left) {
      if (left == 0) return [];
      if (i >= sorted.length || left < 0) return null;
      final withIt = go(i + 1, left - sorted[i]);
      if (withIt != null) return [sorted[i], ...withIt];
      return go(i + 1, left);
    }

    return go(0, amount);
  }

  MaranonState copy() => MaranonState(
    version: version,
    mints: Set.of(mints),
    tokens: {for (final e in tokens.entries) e.key: List.of(e.value)},
    bills: Map.of(bills),
    held: Map.of(held),
    paper: Set.of(paper),
    down: Set.of(down),
    received: received,
  );

  Map<String, Object?> toJson() => {
    'version': version,
    'mints': mints.toList(),
    'tokens': tokens,
    if (bills.isNotEmpty) 'bills': {for (final e in bills.entries) e.key: e.value.toJson()},
    if (held.isNotEmpty) 'held': {for (final e in held.entries) e.key: e.value.toJson()},
    if (paper.isNotEmpty) 'paper': paper.toList(),
    if (down.isNotEmpty) 'down': down.toList(),
    'received': ?received,
  };

  static MaranonState fromJson(Map j) => MaranonState(
    version: (j['version'] as String?) ?? '1.0',
    mints: {...(j['mints'] as List? ?? const []).cast<String>()},
    tokens: {
      for (final e in ((j['tokens'] as Map?) ?? const {}).entries)
        '${e.key}': [for (final t in e.value as List) (t as num).toInt()],
    },
    bills: {for (final e in ((j['bills'] as Map?) ?? const {}).entries) '${e.key}': MintBill.fromJson(e.value as Map)},
    held: {for (final e in ((j['held'] as Map?) ?? const {}).entries) '${e.key}': MintBill.fromJson(e.value as Map)},
    paper: {...(j['paper'] as List? ?? const []).cast<String>()},
    down: {...(j['down'] as List? ?? const []).cast<String>()},
    received: (j['received'] as num?)?.toInt(),
  );
}

// --- El QR de un vale: un token `cashuB…` con formato válido pero FALSO -------------------------
//
// Nunca un token real (script.md §2.8): las firmas y los secretos salen de un SHA-256 del id del
// vale, y la mint va en un dominio `.kvola` (el del juego, que no existe fuera de él), así que no
// se puede canjear en ninguna mint. El mismo vale da siempre el mismo QR (en la viñeta, en la foto
// del grupo y en la mesa). Formato: el de los tokens V4 de Cashu (NUT-00): `cashuB` + base64url
// sin relleno de un mapa CBOR.

List<int> _sha(String s) => sha256.convert(utf8.encode(s)).bytes;

/// Codificador CBOR mínimo: enteros sin signo, bytes, texto, listas y mapas.
List<int> _cbor(Object v) {
  List<int> head(int major, int n) {
    if (n < 24) return [major << 5 | n];
    if (n < 256) return [major << 5 | 24, n];
    if (n < 65536) return [major << 5 | 25, n >> 8, n & 255];
    return [major << 5 | 26, n >> 24 & 255, n >> 16 & 255, n >> 8 & 255, n & 255];
  }

  return switch (v) {
    final int n => head(0, n),
    final _Bytes b => [...head(2, b.b.length), ...b.b],
    final String s => [...head(3, utf8.encode(s).length), ...utf8.encode(s)],
    final List l => [...head(4, l.length), for (final x in l) ..._cbor(x as Object)],
    final Map m => [
      ...head(5, m.length),
      for (final e in m.entries) ...[..._cbor(e.key as Object), ..._cbor(e.value as Object)],
    ],
    _ => throw ArgumentError(v),
  };
}

/// Bytes para el CBOR (que no se confundan con una lista de enteros).
class _Bytes {
  const _Bytes(this.b);
  final List<int> b;
}

/// El token falso del vale [voucherId] de [mintUrl] con las fichas [tokens] (o una de [amount]).
String fakeCashuToken(String voucherId, String mintUrl, int amount, {List<int> tokens = const []}) {
  final toks = tokens.isEmpty ? [amount] : tokens;
  final token = {
    'm': mintUrl,
    'u': 'sat',
    't': [
      {
        'i': _Bytes([0, ..._sha('despierta/keyset/$mintUrl').take(7)]),
        'p': [
          for (var i = 0; i < toks.length; i++)
            {
              'a': toks[i],
              's': _sha('despierta/voucher/$voucherId/$i/secret')
                  .map((b) => b.toRadixString(16).padLeft(2, '0'))
                  .join(),
              'c': _Bytes([2, ..._sha('despierta/voucher/$voucherId/$i/sig')]),
            },
        ],
      },
    ],
  };
  final bytes = _cbor(token);
  return 'cashuB${base64Url.encode(bytes).replaceAll('=', '')}';
}

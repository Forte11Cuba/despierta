// Naranjita 1.4: la dirección Lightning del jugador (specs/06-the-plaza.md §7.12). Dart puro.
//
// `nombre@dominio` (LUD-16). El nombre lo elige el jugador entre dos: su nombre pasado a minúsculas
// sin tildes ni signos, o un apodo de la lista del guion (fruta y dos cifras). El dominio va fijo
// (`naranjita.ln_address.domain`). LUD-16 admite en el nombre a-z, 0-9, `-`, `_` y `.`; Naranjita
// solo usa a-z y 0-9 (decisión de la persona, 10 dic 2026: "José Martí" → `josemarti`).

/// Letras con tilde o diéresis → sin ella; ñ → n.
const _plainLetters = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', //
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', //
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', //
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', //
  'ñ': 'n', 'ç': 'c', 'ý': 'y', 'ÿ': 'y',
};

/// El nombre del jugador como nombre de dirección: minúsculas; tildes fuera (á→a…), ñ→n, ü→u;
/// los espacios y los guiones se quitan (sin `-`); todo lo que no sea a-z o 0-9, fuera.
/// "José Martí" → `josemarti`. Null si queda vacío (entonces solo sale el apodo).
String? lnNameFromPlayer(String? name) {
  if (name == null) return null;
  final b = StringBuffer();
  for (final ch in name.trim().toLowerCase().split('')) {
    final c = _plainLetters[ch] ?? ch;
    if (RegExp(r'^[a-z0-9]$').hasMatch(c)) b.write(c);
  }
  final out = b.toString();
  return out.isEmpty ? null : out;
}

/// Nombre válido para Naranjita: solo a-z y 0-9.
bool isNaranjitaLnName(String s) => RegExp(r'^[a-z0-9]+$').hasMatch(s);

/// El apodo que propone Naranjita: uno de la lista, siempre el mismo para la misma semilla.
/// [key] es la huella de la semilla (o cualquier texto estable de la partida).
String? lnNicknameFor(List<String> nicknames, String key) {
  if (nicknames.isEmpty) return null;
  var h = 0;
  for (final r in key.runes) {
    h = (h * 31 + r) & 0x7fffffff;
  }
  return nicknames[h % nicknames.length];
}

/// Parte de antes y de después de la @ (`mamey27`, `naranjita.kvola`).
(String name, String domain) splitLnAddress(String address) {
  final i = address.indexOf('@');
  return i < 0 ? (address, '') : (address.substring(0, i), address.substring(i + 1));
}

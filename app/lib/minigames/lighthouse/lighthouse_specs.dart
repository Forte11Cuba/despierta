// Especificaciones tipadas y lógica pura de los minijuegos nuevos del capítulo 9 ("Faro"):
// - `LuggageSpec` y `LuggageGame` (`type: luggage`: "La maleta", specs/09-the-lighthouse.md §5)
// - `HwRestoreSpec` (`type: hw_restore`: "Las palabras viajan", specs/09-the-lighthouse.md §7)
// Dart puro.

import '../../engine/model.dart' show GText, gtextOf;

GText _gt(Object? raw, [String fallback = '']) => gtextOf(raw) ?? GText.plain(fallback);

Map<String, int> _intMap(Object? raw) {
  if (raw is! Map) return const {};
  return {for (final e in raw.entries) '${e.key}': (e.value as num).toInt()};
}

Map<String, String> _strMap(Object? raw) {
  if (raw is! Map) return const {};
  return {for (final e in raw.entries) '${e.key}': '${e.value}'};
}

/// Un montón de "La maleta" (Se cambia, Se pasa, A la fortaleza, Conmigo, Se queda).
class LuggagePile {
  const LuggagePile({required this.id, required this.label});

  final String id;
  final String label;
}

/// Una opción para un objeto de "La maleta".
class LuggageOption {
  const LuggageOption({required this.text, this.correct = false, this.thought});

  final GText text;
  final bool correct;
  final GText? thought;
}

/// Un objeto a ordenar en "La maleta".
class LuggageItem {
  const LuggageItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.pile,
    required this.options,
  });

  final String id;
  final String label;
  final String icon;
  final String pile;
  final List<LuggageOption> options;
}

/// Un elemento de la lista "Antes de irme" que aparece en Mis notas al terminar "La maleta".
class ChecklistEntry {
  const ChecklistEntry({required this.id, required this.text});

  final String id;
  final String text;
}

/// Minijuego 1 del capítulo 9 (`type: luggage`): "La maleta".
class LuggageSpec {
  const LuggageSpec({
    required this.id,
    this.background,
    this.piles = const [],
    this.minimal = const [],
    this.items = const [],
    this.doneThink,
    this.checklistTitle,
    this.checklistItems = const [],
    this.hints = const [],
  });

  final String id;
  final String? background;
  final List<LuggagePile> piles;
  final List<String> minimal;
  final List<LuggageItem> items;
  final GText? doneThink;
  final String? checklistTitle;
  final List<ChecklistEntry> checklistItems;
  final List<String> hints;

  factory LuggageSpec.parse(String id, Map raw) {
    final cl = raw['checklist'] as Map?;
    return LuggageSpec(
      id: id,
      background: raw['background']?.toString(),
      piles: [
        for (final p in (raw['piles'] as List? ?? const []))
          if (p is Map) LuggagePile(id: '${p['id']}', label: '${p['label']}'),
      ],
      minimal: [for (final m in (raw['minimal'] as List? ?? const [])) '$m'],
      items: [
        for (final it in (raw['items'] as List? ?? const []))
          if (it is Map)
            LuggageItem(
              id: '${it['id']}',
              label: '${it['label']}',
              icon: '${it['icon'] ?? ''}',
              pile: '${it['pile'] ?? ''}',
              options: [
                for (final o in (it['options'] as List? ?? const []))
                  if (o is Map)
                    LuggageOption(
                      text: _gt(o['text']),
                      correct: o['correct'] == true,
                      thought: o.containsKey('thought') ? _gt(o['thought']) : null,
                    ),
              ],
            ),
      ],
      doneThink: raw.containsKey('done_think') ? _gt(raw['done_think']) : null,
      checklistTitle: cl?['title']?.toString(),
      checklistItems: [
        for (final ci in (cl?['items'] as List? ?? const []))
          if (ci is Map) ChecklistEntry(id: '${ci['id']}', text: '${ci['text']}'),
      ],
      hints: [for (final h in (raw['hints'] as List? ?? const [])) '$h'],
    );
  }
}

/// Lógica pura de "La maleta": coloca cada objeto en su sitio sin derrota.
class LuggageGame {
  LuggageGame(this.spec);

  final LuggageSpec spec;

  /// Objetos ya colocados (id -> pileId).
  final Map<String, String> placed = {};

  /// Índice del objeto actual (o null si todos están colocados).
  int index = 0;

  bool get done => placed.length >= spec.items.length;

  LuggageItem? get current => index < spec.items.length ? spec.items[index] : null;

  /// Elige la opción [optionIndex] para el objeto actual.
  /// Devuelve `null` si fue correcta (y avanza), o el pensamiento de corrección si fue incorrecta.
  GText? choose(int optionIndex) {
    final item = current;
    if (item == null || optionIndex < 0 || optionIndex >= item.options.length) return null;
    final opt = item.options[optionIndex];
    if (!opt.correct) return opt.thought;
    placed[item.id] = item.pile;
    index++;
    return null;
  }
}

/// Minijuego 3 del capítulo 9 (`type: hw_restore`): "Las palabras viajan" (recuperar de memoria).
class HwRestoreSpec {
  const HwRestoreSpec({
    required this.id,
    this.background,
    this.memory = true,
    this.input = 'touch',
    this.rows = 12,
    this.minimalRows = 4,
    this.introThink,
    this.storedNeedPassphraseThink,
    this.storedNeedPassphraseHint,
    this.storedNewWalletWrongThink,
    this.storedReadyScreen,
    this.storedPinThink,
    this.storedServerThink,
    this.tempServerThink,
    this.mismatchNaranjita = '0 sats.',
    this.mismatchThink,
    this.mismatchSet = const {},
    this.decoyNaranjita = '720 sats.',
    this.decoyThink,
    this.addName = 'Cajita',
    this.hints = const {},
  });

  final String id;
  final String? background;
  final bool memory;
  final String input;
  final int rows;
  final int minimalRows;
  final GText? introThink;

  final GText? storedNeedPassphraseThink;
  final String? storedNeedPassphraseHint;
  final GText? storedNewWalletWrongThink;
  final String? storedReadyScreen;
  final GText? storedPinThink;
  final GText? storedServerThink;
  final GText? tempServerThink;

  final String mismatchNaranjita;
  final GText? mismatchThink;
  final Map<String, int> mismatchSet;
  final String decoyNaranjita;
  final GText? decoyThink;
  final String addName;
  final Map<String, String> hints;

  factory HwRestoreSpec.parse(String id, Map raw) {
    final st = raw['stored'] as Map? ?? const {};
    final tm = raw['temporary'] as Map? ?? const {};
    final pp = raw['passphrase'] as Map? ?? const {};
    return HwRestoreSpec(
      id: id,
      background: raw['background']?.toString(),
      memory: raw['memory'] != false,
      input: '${raw['input'] ?? 'touch'}',
      rows: (raw['rows'] as num?)?.toInt() ?? 12,
      minimalRows: (raw['minimal_rows'] as num?)?.toInt() ?? 4,
      introThink: raw.containsKey('intro_think') ? _gt(raw['intro_think']) : null,
      storedNeedPassphraseThink: st.containsKey('need_passphrase_think') ? _gt(st['need_passphrase_think']) : null,
      storedNeedPassphraseHint: st['need_passphrase_hint']?.toString(),
      storedNewWalletWrongThink: st.containsKey('new_wallet_wrong_think') ? _gt(st['new_wallet_wrong_think']) : null,
      storedReadyScreen: st['ready_screen']?.toString(),
      storedPinThink: st.containsKey('pin_think') ? _gt(st['pin_think']) : null,
      storedServerThink: st.containsKey('server_think') ? _gt(st['server_think']) : null,
      tempServerThink: tm.containsKey('server_think') ? _gt(tm['server_think']) : null,
      mismatchNaranjita: '${pp['mismatch_naranjita'] ?? '0 sats.'}',
      mismatchThink: pp.containsKey('mismatch_think') ? _gt(pp['mismatch_think']) : null,
      mismatchSet: _intMap(pp['mismatch_set']),
      decoyNaranjita: '${pp['decoy_naranjita'] ?? '720 sats.'}',
      decoyThink: pp.containsKey('decoy_think') ? _gt(pp['decoy_think']) : null,
      addName: '${raw['add_name'] ?? 'Cajita'}',
      hints: _strMap(raw['hints']),
    );
  }
}

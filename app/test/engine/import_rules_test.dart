// Fronteras dentro de app/lib (fase 0 de la librería de apps, auditoría del 9 dic 2026 §6.6):
// el motor (`engine/`) no importa el teléfono (`phone/`) ni el menú (`menu/`). Las excepciones de
// hoy son deuda anotada: no se añaden más.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Deuda conocida: archivo de `engine/` → import permitido.
const _knownDebt = {
  'story_engine.dart': {'../phone/ui_strings.dart'},
};

void main() {
  test('engine/ no importa phone/ ni menu/', () {
    final re = RegExp(r'''^\s*(?:import|export)\s+'([^']+)';''', multiLine: true);
    final bad = <String>[];
    for (final f in Directory('lib/engine').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final name = f.uri.pathSegments.last;
      for (final m in re.allMatches(f.readAsStringSync())) {
        final target = m[1]!;
        final crosses = RegExp(r'(^|/)(phone|menu)/').hasMatch(target.replaceFirst('package:despierta/', ''));
        if (crosses && !(_knownDebt[name]?.contains(target) ?? false)) bad.add('${f.path} → $target');
      }
    }
    expect(bad, isEmpty);
  });
}

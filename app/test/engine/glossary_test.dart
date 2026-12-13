// El diccionario "Palabras" de Mis notas (T-050): qué fichas entran, cuándo se desbloquean, en qué
// orden salen y qué dibujito lleva cada una, con el glosario de verdad (content/canon/glossary.yaml).

import 'dart:io';

import 'package:despierta/engine/glossary.dart';
import 'package:despierta/engine/model.dart';
import 'package:flutter_test/flutter_test.dart';

/// Los assets de imagen del APK, como los daría el manifiesto.
Set<String> imageAssets() => {
  for (final f in Directory('assets/images').listSync(recursive: true))
    if (f is File) f.path.replaceAll(r'\', '/'),
};

Glossary loadGlossary({Set<String>? assets}) =>
    Glossary.parse(File('assets/content/canon/glossary.yaml').readAsStringSync(), assets: assets ?? imageAssets());

void main() {
  final g = loadGlossary();
  GlossaryEntry entry(String term) => g.entries.firstWhere((e) => e.term == term);
  List<String> terms(List<GlossaryEntry> l) => [for (final e in l) e.term];

  test('solo entran los términos con definición, en orden alfabético sin tildes', () {
    expect(g.entries, isNotEmpty);
    expect(terms(g.entries), isNot(contains('Simulador')));
    final keys = [for (final e in g.entries) e.sortKey];
    expect(keys, [...keys]..sort());
    // "árbitro" va con la a, no al final.
    expect(terms(g.entries).indexOf('árbitro'), lessThan(terms(g.entries).indexOf('Bitcoin')));
    expect(foldForSearch('Señal Árbitro'), 'sen~al arbitro');
  });

  test('se desbloquean al pasar por su escena; los capítulos anteriores, todos', () {
    // Prólogo: ninguna.
    expect(g.learned(0, {'s1'}), isEmpty);
    // Capítulo 2, en la escena de los dados: todo el capítulo 1 y la huella, pero aún no el bloque.
    final atDice = terms(g.learned(2, {'s1-apagon', 's3-dados', 's4-dados'}));
    expect(atDice, containsAll(['inflación', 'Bitcoin', 'sats', 'wallet', 'dirección', 'Pendiente', 'huella']));
    expect(atDice, isNot(contains('bloque')));
    expect(atDice, isNot(contains('semilla')));
    // Al llegar a Faro, el bloque, el nodo y el halving.
    expect(terms(g.learned(2, {'s4-dados', 's5-faro'})), containsAll(['bloque', 'nodo', 'halving']));
    // La misma escena en otro capítulo no cuenta.
    expect(terms(g.learned(3, {'s5-faro'})), isNot(contains('autocustodia')));
  });

  test('los `more` se añaden al llegar a su escena', () {
    GlossaryEntry nodo(int ch, Set<String> seen) => g.learned(ch, seen).firstWhere((e) => e.term == 'nodo');
    expect(nodo(3, {}).more, isEmpty);
    expect(nodo(4, {'s1'}).more, isEmpty);
    expect(nodo(4, {'s3-ruta'}).more.single.text, startsWith('En Lightning'));
    expect(nodo(5, {}).more, hasLength(1));
    expect(nodo(7, {}).more, hasLength(2));
  });

  test('el dibujito sale de image_idea cuando apunta a algo que ya existe', () {
    String? asset(String term, [Gender gender = Gender.n]) => switch (entry(term).picture) {
      final AssetPicture p => p.pathFor(gender),
      _ => null,
    };
    MotorDrawing? motor(String term) => switch (entry(term).picture) {
      MotorPicture(:final drawing) => drawing,
      _ => null,
    };
    expect(asset('semilla'), 'assets/images/kit/hoja-doblada.webp');
    expect(asset('inflación'), 'assets/images/kit/imprenta.webp');
    expect(asset('vale'), 'assets/images/kit/vale.webp');
    // "Motor: … Alternativa: kit/…": la pieza del kit si la app no la dibuja.
    expect(asset('cadena de bloques'), 'assets/images/kit/cuaderno-abierto.webp');
    // Si la idea junta varias piezas, la primera que exista (las manos del jugador, por género).
    expect(asset('autocustodia'), 'assets/images/kit/hands-jugador-n-sujeta.webp');
    expect(asset('P2P'), 'assets/images/kit/billete-moneda.webp');
    // Las manos del jugador, según el género.
    final hands = GlossaryPicture.resolve('Las manos (kit/hands-jugador-*-sujeta).', assets: imageAssets());
    expect((hands! as AssetPicture).pathFor(Gender.f), 'assets/images/kit/hands-jugador-f-sujeta.webp');
    expect(GlossaryPicture.resolve('04-the-lightning/IMG-010', assets: imageAssets()), isA<AssetPicture>());
    expect(motor('wallet'), MotorDrawing.naranjitaIcon);
    expect(motor('huella'), MotorDrawing.seal);
    expect(motor('liquidez'), MotorDrawing.bucket);
    expect(motor('canal'), MotorDrawing.bucketPair);
    // Las piezas de las láminas del diccionario (KIT-palabras-*, 9 dic 2026).
    expect(asset('Pendiente'), 'assets/images/kit/reloj-arena.webp');
    expect(asset('ruta'), 'assets/images/kit/cordel-ruta.webp');
    // Una lámina que aún no está en el APK no se usa.
    expect(loadGlossary(assets: {}).entries.firstWhere((e) => e.term == 'semilla').picture, isNull);
  });

  test('todas las imágenes elegidas están en el APK', () {
    final assets = imageAssets();
    for (final e in g.entries) {
      if (e.picture case final AssetPicture p) {
        for (final gender in Gender.values) {
          expect(assets, contains(p.pathFor(gender)), reason: e.term);
        }
      }
    }
  });

  test('T-097: relacionadas y autocustodiar dentro de autocustodia', () {
    // Sin ficha propia: el verbo va como `more` de autocustodia (capítulo 5).
    expect(terms(g.entries), isNot(contains('autocustodiar')));
    expect(entry('autocustodia').more.map((m) => m.text).join(), contains('autocustodiar'));
    expect(entry('autocustodia').more.single.at.chapter, 5);
    final all = g.entries;
    // Solas, desde el texto (con o sin plural)...
    expect(terms(relatedWords(entry('ruta'), all)), ['canal', 'Lightning']);
    // ...o a mano con `related`, cuando el texto engaña ("vale menos", "el libro de todos").
    expect(terms(relatedWords(entry('inflación'), all)), ['Bitcoin']);
    expect(terms(relatedWords(entry('bloque'), all)), ['cadena de bloques', 'huella', 'confirmación', 'minar']);
    // Solo entre las aprendidas.
    final ch2 = g.learned(2, {'s5-faro'});
    expect(terms(relatedWords(entry('bloque'), ch2)), isNot(contains('confirmación')));
  });

  test('T-097: pila de fichas: apila, no duplica (recorta), Atrás quita la última y tiene tope', () {
    final s = <String>[];
    pushWordStack(s, 'bloque');
    pushWordStack(s, 'huella');
    pushWordStack(s, 'cadena de bloques');
    expect(s, ['bloque', 'huella', 'cadena de bloques']);
    pushWordStack(s, 'huella');
    expect(s, ['bloque', 'huella']);
    pushWordStack(s, null);
    expect(s, ['bloque']);
    pushWordStack(s, null);
    pushWordStack(s, null);
    expect(s, isEmpty);
    for (var i = 0; i < wordStackMax + 3; i++) {
      pushWordStack(s, 'p$i');
    }
    expect(s.length, wordStackMax);
    expect(s.last, 'p${wordStackMax + 2}');
  });
}

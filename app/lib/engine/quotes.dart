// Citas del canon (`content/canon/quotes.yaml`, script.md §8.5): la línea `quote` dibuja una
// tarjeta con la frase y su firma. La frase es literal: no pasa por las variantes de género ni por
// los placeholders. Dart puro.

import 'package:yaml/yaml.dart';

class Quote {
  const Quote({required this.id, required this.text, required this.author, required this.work, required this.year});

  final String id;
  final String text;
  final String author;
  final String work;
  final int year;

  /// La firma, con comillas rectas: `José Martí, "Propósitos", 1881`.
  String get signature => '$author, "$work", $year';

  /// Lee la lista `quotes`. Solo las citas completas y con `certainty: alta`.
  static Map<String, Quote> parseAll(String yaml) {
    final doc = loadYaml(yaml);
    final list = doc is Map ? doc['quotes'] : null;
    return {
      for (final q in (list is List ? list : const []).whereType<Map>())
        if (q['id'] is String &&
            q['text'] is String &&
            q['author'] is String &&
            q['work'] is String &&
            q['year'] is int &&
            q['certainty'] == 'alta')
          q['id'] as String: Quote(
            id: q['id'] as String,
            text: (q['text'] as String).trim(),
            author: q['author'] as String,
            work: q['work'] as String,
            year: q['year'] as int,
          ),
    };
  }
}

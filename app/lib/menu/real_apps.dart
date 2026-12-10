// "Apps de verdad" (specs/menu.md §3.8): `content/canon/apps.yaml`, fuera del teléfono. Solo datos;
// la pantalla está en real_apps_page.dart.

import 'package:yaml/yaml.dart';

/// Un enlace de `get`: se muestra entero y se puede copiar; nunca se abre.
typedef RealLink = ({String where, String url});

/// Una app real equivalente (`real_life`).
class RealEquivalent {
  const RealEquivalent({
    required this.name,
    required this.what,
    required this.custody,
    required this.layers,
    required this.links,
    this.note,
  });

  final String name;
  final String what;

  /// self · custodial · noncustodial · depends · none.
  final String custody;

  /// onchain · lightning · ecash.
  final List<String> layers;
  final List<RealLink> links;
  final String? note;
}

/// Una app del juego (`apps[]`).
class RealApp {
  const RealApp({
    required this.id,
    required this.name,
    required this.chapter,
    required this.does,
    this.parodies,
    this.inspiredBy,
    this.honest,
    this.note,
    this.realLife = const [],
  });

  final String id;
  final String name;
  final int chapter;
  final String does;
  final String? parodies;
  final String? inspiredBy;
  final String? honest;
  final String? note;
  final List<RealEquivalent> realLife;
}

class RealApps {
  const RealApps({required this.intro, required this.tips, required this.apps});

  final String intro;
  final List<String> tips;
  final List<RealApp> apps;

  static String _t(Object? v) => v == null ? '' : '$v'.trim();
  static String? _o(Object? v) => v == null ? null : '$v'.trim();

  static RealApps parse(String yaml) {
    final m = loadYaml(yaml) as Map;
    return RealApps(
      intro: _t(m['intro']),
      tips: [for (final t in (m['tips'] as List? ?? const [])) _t(t)],
      apps: [
        for (final a in (m['apps'] as List? ?? const []).cast<Map>())
          RealApp(
            id: _t(a['id']),
            name: _t(a['name']),
            chapter: (a['chapter'] as num?)?.toInt() ?? 0,
            does: _t(a['does']),
            parodies: _o(a['parodies']),
            inspiredBy: _o(a['inspired_by']),
            honest: _o(a['honest']),
            note: _o(a['note']),
            realLife: [
              for (final r in (a['real_life'] as List? ?? const []).cast<Map>())
                RealEquivalent(
                  name: _t(r['name']),
                  what: _t(r['what']),
                  custody: _t(r['custody']),
                  layers: [for (final l in (r['layer'] as List? ?? const [])) _t(l)],
                  links: [
                    for (final g in (r['get'] as List? ?? const []).cast<Map>())
                      (where: _t(g['where']), url: _t(g['url'])),
                  ],
                  note: _o(r['note']),
                ),
            ],
          ),
      ],
    );
  }
}

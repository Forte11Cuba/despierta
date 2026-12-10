// Naranjita por funciones (tablero T-068; specs/06-the-plaza.md §7.12): el código pregunta
// `has(Feature.lightning)` en lugar de comparar versiones. Cada versión publicada es un conjunto de
// funciones que **no cambia nunca**: solo se añaden versiones nuevas. Dart puro.

import '../../engine/model.dart' show compareVersions;

/// Una función de Naranjita. Cada una es un id estable con su comportamiento.
enum Feature {
  /// Recibir por la cadena (1.0).
  receive,

  /// Ver en qué bloque está cada movimiento (1.1).
  blocks,

  /// Copia de seguridad con 12 palabras, borrar y recuperar; cada cobro, a una dirección nueva (1.2).
  backup,

  /// Lightning: el canal, las facturas y los pagos (1.3).
  lightning,

  /// Tu dirección Lightning para cobrar (1.4, capítulo 6).
  lnAddressReceive,

  /// Pagar a una dirección Lightning (1.4; sin pantallas todavía: no se usa en los capítulos 6 y 7).
  lnAddressSend,

  /// Enviar por la cadena, eligiendo la comisión (1.5, capítulo 8).
  sendOnchain,

  /// Mirar una hardware wallet (1.5, capítulo 8).
  hwWatch,
}

/// Las versiones publicadas y sus funciones. Una versión publicada no cambia nunca.
const Map<String, Set<Feature>> naranjitaReleases = {
  '1.0': {Feature.receive},
  '1.1': {Feature.receive, Feature.blocks},
  '1.2': {Feature.receive, Feature.blocks, Feature.backup},
  '1.3': {Feature.receive, Feature.blocks, Feature.backup, Feature.lightning},
  '1.4': {
    Feature.receive,
    Feature.blocks,
    Feature.backup,
    Feature.lightning,
    Feature.lnAddressReceive,
    Feature.lnAddressSend,
  },
  '1.5': {
    Feature.receive,
    Feature.blocks,
    Feature.backup,
    Feature.lightning,
    Feature.lnAddressReceive,
    Feature.lnAddressSend,
    Feature.sendOnchain,
    Feature.hwWatch,
  },
};

/// Funciones de [version]. Una etiqueta que no está en la tabla (por ejemplo, de una partida de una
/// versión más nueva del juego) toma la de la versión publicada más alta que no la pasa, comparando
/// como números ("1.10" va después de "1.3").
Set<Feature> naranjitaFeatures(String version) {
  final exact = naranjitaReleases[version];
  if (exact != null) return exact;
  String? best;
  for (final v in naranjitaReleases.keys) {
    if (compareVersions(v, version) <= 0 && (best == null || compareVersions(v, best) > 0)) best = v;
  }
  return naranjitaReleases[best ?? '1.0']!;
}

/// ¿Tiene [version] la función [f]?
bool naranjitaHas(String version, Feature f) => naranjitaFeatures(version).contains(f);

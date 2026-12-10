// Guardado local de la partida. Sin servicios externos: un archivo JSON en la carpeta
// privada de la app (Android) o en ~/.local/share/despierta (Linux).

import 'dart:convert';

import 'save_store_stub.dart' if (dart.library.io) 'save_store_io.dart' as impl;

abstract class SaveStore {
  Future<Map<String, Object?>?> read(String name);
  Future<void> write(String name, Map<String, Object?> json);

  /// Borra el archivo [name] (y su temporal, si quedó). No falla si no existe (menu.md §7).
  Future<void> delete(String name);

  /// Almacén real de la plataforma (archivo en disco; en memoria en la web).
  static Future<SaveStore> platform() => impl.createPlatformStore();
}

/// Para tests y para la web (que no es el formato principal).
class MemorySaveStore implements SaveStore {
  final Map<String, String> files = {};

  @override
  Future<Map<String, Object?>?> read(String name) async {
    final s = files[name];
    return s == null ? null : (jsonDecode(s) as Map).cast<String, Object?>();
  }

  @override
  Future<void> write(String name, Map<String, Object?> json) async => files[name] = jsonEncode(json);

  @override
  Future<void> delete(String name) async => files.remove(name);
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'save_store.dart';

const _channel = MethodChannel('despierta/storage');

Future<SaveStore> createPlatformStore() async => FileSaveStore(await _saveDirectory());

/// Android: `filesDir` de la app (MainActivity.kt). Linux y otros: carpeta de datos del usuario.
Future<Directory> _saveDirectory() async {
  if (Platform.isAndroid) {
    final path = await _channel.invokeMethod<String>('filesDir');
    return Directory(path!);
  }
  final env = Platform.environment;
  final base = env['XDG_DATA_HOME'] ?? '${env['HOME'] ?? Directory.systemTemp.path}/.local/share';
  return Directory('$base/despierta');
}

class FileSaveStore implements SaveStore {
  FileSaveStore(this.dir);

  final Directory dir;
  Future<void> _queue = Future.value();

  File _file(String name) => File('${dir.path}/$name.json');

  @override
  Future<Map<String, Object?>?> read(String name) async {
    try {
      final f = _file(name);
      if (!await f.exists()) return null;
      return (jsonDecode(await f.readAsString()) as Map).cast<String, Object?>();
    } catch (_) {
      return null; // Un archivo dañado no debe impedir jugar: se empieza de nuevo.
    }
  }

  /// Escribe en un archivo temporal y lo renombra, para no dejar un guardado a medias
  /// si el teléfono se apaga (apagones). Las escrituras van en cola, en orden.
  @override
  Future<void> write(String name, Map<String, Object?> json) {
    final data = jsonEncode(json);
    return _queue = _queue
        .then((_) async {
          await dir.create(recursive: true);
          final tmp = File('${dir.path}/$name.json.tmp');
          await tmp.writeAsString(data, flush: true);
          await tmp.rename(_file(name).path);
        })
        .catchError((_) {});
  }

  /// En la misma cola que las escrituras: una escritura pendiente no vuelve a crear el archivo
  /// después de borrarlo.
  @override
  Future<void> delete(String name) {
    return _queue = _queue
        .then((_) async {
          for (final f in [_file(name), File('${dir.path}/$name.json.tmp')]) {
            if (await f.exists()) await f.delete();
          }
        })
        .catchError((_) {});
  }
}

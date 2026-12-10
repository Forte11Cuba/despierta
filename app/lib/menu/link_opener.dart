// Abrir un enlace de "Apps de verdad" en el navegador del sistema (decidido por la persona el
// 10 dic 2026). Sin paquetes: en Android, un Intent ACTION_VIEW por el canal "despierta/links"
// (MainActivity.kt); en Linux, `xdg-open`. Solo enlaces https enteros; nunca desde el teléfono
// del juego.

import 'dart:io' show Platform, Process, ProcessStartMode;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract class LinkOpener {
  /// Abre [url] fuera de la app. Devuelve si se pudo.
  Future<bool> open(String url);

  /// El de la plataforma (Android, Linux) o uno que no hace nada (web y tests).
  static LinkOpener platform() {
    if (kIsWeb) return const NoLinkOpener();
    if (Platform.isAndroid) return const AndroidLinkOpener();
    if (Platform.isLinux) return const LinuxLinkOpener();
    return const NoLinkOpener();
  }

  /// Solo `https://` con dominio: nada de `javascript:`, `file:` ni enlaces del juego.
  static bool allowed(String url) {
    final u = Uri.tryParse(url);
    return u != null && u.scheme == 'https' && u.host.isNotEmpty;
  }
}

class AndroidLinkOpener implements LinkOpener {
  const AndroidLinkOpener();

  static const _channel = MethodChannel('despierta/links');

  @override
  Future<bool> open(String url) async {
    if (!LinkOpener.allowed(url)) return false;
    try {
      return await _channel.invokeMethod<bool>('open', url) ?? false;
    } catch (_) {
      return false;
    }
  }
}

class LinuxLinkOpener implements LinkOpener {
  const LinuxLinkOpener();

  @override
  Future<bool> open(String url) async {
    if (!LinkOpener.allowed(url)) return false;
    try {
      await Process.start('xdg-open', [url], mode: ProcessStartMode.detached);
      return true;
    } catch (_) {
      return false;
    }
  }
}

class NoLinkOpener implements LinkOpener {
  const NoLinkOpener();

  @override
  Future<bool> open(String url) async => false;
}

/// Para los tests: apunta lo que se abriría.
class FakeLinkOpener implements LinkOpener {
  final opened = <String>[];

  @override
  Future<bool> open(String url) async {
    if (!LinkOpener.allowed(url)) return false;
    opened.add(url);
    return true;
  }
}

// Protección de las pantallas con las 12 palabras (specs/03-twelve-words.md §13, punto 9): en
// Android, FLAG_SECURE (sin capturas y fuera de la vista de apps recientes), con un MethodChannel
// pequeño en MainActivity.kt, sin paquetes. En las demás plataformas no hace nada.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const _channel = MethodChannel('despierta/secure');

/// Cuántas pantallas protegidas hay a la vista (la protección se quita cuando no queda ninguna).
int _active = 0;

/// Última orden enviada (para los tests).
@visibleForTesting
bool secureOn = false;

Future<void> _apply() async {
  final on = _active > 0;
  if (on == secureOn) return;
  secureOn = on;
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  try {
    await _channel.invokeMethod<void>('setSecure', on);
  } on MissingPluginException {
    // Sin la parte nativa (tests): nada.
  }
}

/// Mientras está en pantalla, la ventana no admite capturas.
class SecureScreen extends StatefulWidget {
  const SecureScreen({super.key, required this.child});

  final Widget child;

  @override
  State<SecureScreen> createState() => _SecureScreenState();
}

class _SecureScreenState extends State<SecureScreen> {
  @override
  void initState() {
    super.initState();
    _active++;
    _apply();
  }

  @override
  void dispose() {
    _active--;
    _apply();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

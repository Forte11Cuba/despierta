// Modo de grabación de pantalla: `--dart-define=RECORDING=true` (por defecto, apagado).
//
// Con la bandera:
// - `START=<capítulo>/<escena>` y `GENDER` funcionan también en `--profile` (no solo en depuración),
//   para que las animaciones vayan fluidas.
// - No se pinta ninguna marca de depuración, y el "?" de las pistas no late.
// - En Linux, la ventana es de 9:16 (720×1280 si cabe en el monitor; si no, 540×960 o 360×640) y la
//   app se dibuja en un lienzo lógico de 360×640 escalado a la ventana.
//
// Sin la bandera, la app se comporta exactamente igual que siempre.
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// `--dart-define=RECORDING=true`: modo de grabación de pantalla.
const kRecording = bool.fromEnvironment('RECORDING');

/// Si `START=`/`GENDER=` se aplican: en depuración o en modo de grabación.
bool startAllowed({required bool debug, required bool recording}) => debug || recording;

/// [startAllowed] para esta compilación.
const kStartAllowed = kDebugMode || kRecording;

/// El lienzo lógico de las tomas (9:16).
const recordingCanvas = Size(360, 640);

/// En Linux y con la bandera, pide al runner la ventana de 9:16. Sin la bandera, no hace nada.
Future<void> setUpRecordingWindow({bool enabled = kRecording}) async {
  if (!enabled || kIsWeb || !Platform.isLinux) return;
  try {
    await const MethodChannel('despierta/window').invokeMethod<void>('recordingSize');
  } on MissingPluginException {
    // Un runner sin el canal: se queda la ventana de siempre y el lienzo se encaja igual.
  } on PlatformException {
    // Ídem.
  }
}

/// Encaja la app en un lienzo lógico de [recordingCanvas], centrado y escalado a la ventana, con
/// bandas negras si la ventana no es de 9:16. Con [enabled] falso devuelve [child] tal cual.
class RecordingFrame extends StatelessWidget {
  const RecordingFrame({super.key, required this.child, this.enabled = false});

  /// Lo normal: activo solo con la bandera y en Linux.
  static bool get defaultEnabled => kRecording && !kIsWeb && Platform.isLinux;

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final base = MediaQuery.of(context);
    final w = base.size.width / recordingCanvas.width, h = base.size.height / recordingCanvas.height;
    final scale = (w < h ? w : h).clamp(0.1, 100.0).toDouble();
    return ColoredBox(
      color: const Color(0xFF000000),
      child: Center(
        child: AspectRatio(
          aspectRatio: recordingCanvas.width / recordingCanvas.height,
          child: FittedBox(
            child: SizedBox.fromSize(
              size: recordingCanvas,
              child: MediaQuery(
                data: base.copyWith(
                  size: recordingCanvas,
                  devicePixelRatio: base.devicePixelRatio * scale,
                  padding: EdgeInsets.zero,
                  viewPadding: EdgeInsets.zero,
                  viewInsets: EdgeInsets.zero,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

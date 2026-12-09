package org.cubabitcoin.despierta

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Único código nativo de la app, sin paquetes:
 * - "despierta/storage": dice a Dart en qué carpeta privada guardar la partida (sustituye a
 *   path_provider, que en sus versiones actuales añade jni y una biblioteca nativa).
 * - "despierta/secure": FLAG_SECURE mientras se ven las 12 palabras (el minijuego de la copia,
 *   "Tu hoja" y Recuperar): sin capturas y fuera de la vista de apps recientes
 *   (specs/03-twelve-words.md §13, punto 9).
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "despierta/storage")
            .setMethodCallHandler { call, result ->
                if (call.method == "filesDir") result.success(filesDir.absolutePath)
                else result.notImplemented()
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "despierta/secure")
            .setMethodCallHandler { call, result ->
                if (call.method == "setSecure") {
                    val on = call.arguments as? Boolean ?: false
                    runOnUiThread {
                        if (on) window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        else window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                    result.success(null)
                } else result.notImplemented()
            }
    }
}

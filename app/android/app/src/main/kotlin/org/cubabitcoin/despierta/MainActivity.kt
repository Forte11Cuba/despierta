package org.cubabitcoin.despierta

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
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
 * - "despierta/links": abre un enlace https de "Apps de verdad" (menú de inicio) en el navegador
 *   del sistema, con un Intent ACTION_VIEW (sustituye a url_launcher).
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
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "despierta/links")
            .setMethodCallHandler { call, result ->
                val url = call.arguments as? String
                if (call.method != "open" || url == null) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val uri = Uri.parse(url)
                if (uri.scheme != "https" || uri.host.isNullOrEmpty()) {
                    result.success(false)
                    return@setMethodCallHandler
                }
                try {
                    startActivity(Intent(Intent.ACTION_VIEW, uri).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                    result.success(true)
                } catch (e: ActivityNotFoundException) {
                    result.success(false)
                }
            }
    }
}

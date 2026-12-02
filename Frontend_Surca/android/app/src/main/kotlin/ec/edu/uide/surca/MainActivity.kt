package ec.edu.uide.surca

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Compartir un producto con otras aplicaciones.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ec.edu.uide.surca/compartir")
            .setMethodCallHandler { llamada, respuesta ->
                val dato = llamada.arguments as? String ?: ""
                val intento = when (llamada.method) {
                    "abrir" -> Intent(Intent.ACTION_VIEW, Uri.parse(dato))
                    "menu" -> Intent.createChooser(
                        Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TEXT, dato)
                        },
                        "Compartir producto",
                    )
                    else -> null
                }
                if (intento == null) {
                    respuesta.notImplemented()
                } else {
                    try {
                        startActivity(intento)
                        respuesta.success(true)
                    } catch (e: ActivityNotFoundException) {
                        respuesta.success(false)
                    }
                }
            }
    }
}

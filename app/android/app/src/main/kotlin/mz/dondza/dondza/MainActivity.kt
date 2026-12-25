package mz.dondza.dondza

import android.Manifest
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * A actividade da app. Atende o canal `dondza/lembretes`
 * (`servico_lembretes.dart`): pedir a licença das notificações, marcar ou
 * desmarcar o lembrete diário e abrir as definições.
 */
class MainActivity : FlutterActivity() {
    /** A resposta ao pedido de licença que está no ecrã. */
    private var pedido: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CANAL)
            .setMethodCallHandler { chamada, resposta ->
                when (chamada.method) {
                    "pedirPermissao" -> pedirPermissao(resposta)
                    "agendar" -> {
                        Lembretes.agendar(this, chamada.argument<Int>("hora") ?: 18)
                        resposta.success(null)
                    }
                    "cancelar" -> {
                        Lembretes.cancelar(this)
                        resposta.success(null)
                    }
                    "abrirDefinicoes" -> {
                        abrirDefinicoes()
                        resposta.success(null)
                    }
                    else -> resposta.notImplemented()
                }
            }
    }

    private fun pedirPermissao(resposta: MethodChannel.Result) {
        // Antes do Android 13 não há pedido: vale o que estiver nas definições.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            resposta.success(
                getSystemService(NotificationManager::class.java).areNotificationsEnabled(),
            )
            return
        }
        if (pedido != null) {
            resposta.error("ocupado", "Já há um pedido no ecrã.", null)
            return
        }
        pedido = resposta
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), PEDIDO)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != PEDIDO) return
        pedido?.success(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED)
        pedido = null
    }

    private fun abrirDefinicoes() {
        val intencao = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        } else {
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", packageName, null),
            )
        }
        startActivity(intencao)
    }

    private companion object {
        const val CANAL = "dondza/lembretes"
        const val PEDIDO = 7301
    }
}

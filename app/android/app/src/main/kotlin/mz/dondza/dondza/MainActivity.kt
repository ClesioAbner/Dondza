package mz.dondza.dondza

import android.Manifest
import android.app.NotificationManager
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject

/**
 * A actividade da app. Atende quatro canais:
 * - `dondza/lembretes` (`servico_lembretes.dart`): pedir a licença das
 *   notificações, marcar os próximos avisos, abrir as definições e dizer se
 *   a app abriu por «Marrar agora»;
 * - `dondza/ficheiros`: o selector de ficheiros (`seletor_ficheiros.dart`) e
 *   o de fotografias (`seletor_fotografia.dart`).
 * - `dondza/partilhar` (`partilha.dart`): partilhar um texto (o código de uma
 *   sala, a app) e abrir a página da app na Play Store.
 * - `dondza/app` (`versao_app.dart`): a versão instalada («1.0.0») e o
 *   modelo do telemóvel.
 */
class MainActivity : FlutterActivity() {
    /** A resposta ao pedido de licença que está no ecrã. */
    private var pedido: MethodChannel.Result? = null

    /** A app abriu por «Marrar agora» e a app ainda não perguntou. */
    private var abertura: String? = null

    private val ficheiros = SeletorFicheiros(this)
    private val fotografias = SeletorFotografia(this)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CANAL)
            .setMethodCallHandler { chamada, resposta ->
                when (chamada.method) {
                    "pedirPermissao" -> pedirPermissao(resposta)
                    "temPermissao" -> resposta.success(temPermissao())
                    "marcar" -> {
                        val avisos = chamada.argument<List<Map<String, Any?>>>("avisos").orEmpty()
                        Lembretes.marcar(this, JSONArray(avisos.map { JSONObject(it) }).toString())
                        resposta.success(null)
                    }
                    "abertura" -> {
                        resposta.success(abertura)
                        abertura = null
                    }
                    "abrirDefinicoes" -> {
                        abrirDefinicoes()
                        resposta.success(null)
                    }
                    else -> resposta.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CANAL_FICHEIROS)
            .setMethodCallHandler { chamada, resposta ->
                when (chamada.method) {
                    "escolher" -> {
                        val limite = chamada.argument<Number>("limite")?.toLong() ?: 0L
                        ficheiros.escolher(limite, resposta)
                    }
                    "fotografia" -> fotografias.escolher(resposta)
                    else -> resposta.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CANAL_APP)
            .setMethodCallHandler { chamada, resposta ->
                when (chamada.method) {
                    "versao" -> resposta.success(versao())
                    "numeroVersao" -> resposta.success(numeroVersao())
                    "modelo" -> resposta.success("${Build.MANUFACTURER} ${Build.MODEL}")
                    else -> resposta.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CANAL_PARTILHAR)
            .setMethodCallHandler { chamada, resposta ->
                when (chamada.method) {
                    "partilhar" -> {
                        partilhar(
                            chamada.argument<String>("texto") ?: "",
                            chamada.argument<String>("pacote"),
                        )
                        resposta.success(null)
                    }
                    "loja" -> {
                        abrirLoja()
                        resposta.success(null)
                    }
                    "email" -> {
                        escreverEmail(
                            chamada.argument<String>("para") ?: "",
                            chamada.argument<String>("assunto") ?: "",
                            chamada.argument<String>("texto"),
                        )
                        resposta.success(null)
                    }
                    "link" -> {
                        abrirLink(chamada.argument<String>("endereco") ?: "")
                        resposta.success(null)
                    }
                    "temEmail" -> resposta.success(
                        caixaDoEmail().resolveActivity(packageManager) != null,
                    )
                    "abrirEmail" -> {
                        abrirEmail()
                        resposta.success(null)
                    }
                    else -> resposta.notImplemented()
                }
            }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        abertura = intent?.getStringExtra(Lembretes.EXTRA_ABRIR)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        abertura = intent.getStringExtra(Lembretes.EXTRA_ABRIR) ?: abertura
    }

    /** Se a app pode mostrar notificações agora (sem perguntar nada). */
    private fun temPermissao(): Boolean {
        val licenca = Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        return licenca &&
            getSystemService(NotificationManager::class.java).areNotificationsEnabled()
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

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (!ficheiros.resultado(requestCode, resultCode, data) &&
            !fotografias.resultado(requestCode, resultCode, data)
        ) {
            super.onActivityResult(requestCode, resultCode, data)
        }
    }

    /**
     * Abre [pacote] (o WhatsApp) com o [texto]; se não estiver instalado, a
     * folha de partilha do sistema.
     */
    private fun partilhar(texto: String, pacote: String?) {
        val envio = Intent(Intent.ACTION_SEND)
            .setType("text/plain")
            .putExtra(Intent.EXTRA_TEXT, texto)
        if (pacote != null) {
            try {
                startActivity(Intent(envio).setPackage(pacote))
                return
            } catch (semApp: ActivityNotFoundException) {
                // Sem essa app: escolhe-se outra.
            }
        }
        startActivity(Intent.createChooser(envio, null))
    }

    /** Abre a página da app na Play Store; sem a Play Store, no navegador. */
    private fun abrirLoja() {
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=$packageName")))
        } catch (semLoja: ActivityNotFoundException) {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(LOJA_WEB + packageName)))
        }
    }

    /** Uma mensagem nova na app de e-mail (só as apps de e-mail respondem a mailto). */
    private fun escreverEmail(para: String, assunto: String, texto: String?) {
        val intencao = Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:"))
            .putExtra(Intent.EXTRA_EMAIL, arrayOf(para))
            .putExtra(Intent.EXTRA_SUBJECT, assunto)
        if (texto != null) intencao.putExtra(Intent.EXTRA_TEXT, texto)
        try {
            startActivity(intencao)
        } catch (semEmail: ActivityNotFoundException) {
            // Sem app de e-mail: não há nada a abrir.
        }
    }

    /** A caixa de entrada da app de e-mail, sem escrever mensagem nova. */
    private fun caixaDoEmail(): Intent =
        Intent.makeMainSelectorActivity(Intent.ACTION_MAIN, Intent.CATEGORY_APP_EMAIL)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

    /** «Abrir o e-mail» (Esqueci a password, Confirmar o e-mail). */
    private fun abrirEmail() {
        try {
            startActivity(caixaDoEmail())
        } catch (semEmail: ActivityNotFoundException) {
            // Sem app de e-mail: o botão nem devia aparecer.
        }
    }

    /** Um link dos textos legais, no navegador. */
    private fun abrirLink(endereco: String) {
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(endereco)))
        } catch (semNavegador: ActivityNotFoundException) {
            // Sem navegador: não há nada a abrir.
        }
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

    /** O `versionCode` instalado (o +número do pubspec), para o estado.json. */
    private fun numeroVersao(): Long? =
        try {
            val info = packageManager.getPackageInfo(packageName, 0)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                info.longVersionCode
            } else {
                @Suppress("DEPRECATION")
                info.versionCode.toLong()
            }
        } catch (erro: PackageManager.NameNotFoundException) {
            null
        }

    /** O `versionName` instalado (o `version` do pubspec, sem o +número). */
    private fun versao(): String? =
        try {
            packageManager.getPackageInfo(packageName, 0).versionName
        } catch (erro: PackageManager.NameNotFoundException) {
            null
        }

    private companion object {
        const val CANAL = "dondza/lembretes"
        const val CANAL_FICHEIROS = "dondza/ficheiros"
        const val CANAL_PARTILHAR = "dondza/partilhar"
        const val CANAL_APP = "dondza/app"
        const val LOJA_WEB = "https://play.google.com/store/apps/details?id="
        const val PEDIDO = 7301
    }
}

package mz.dondza.dondza

import android.app.Activity
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * A fotografia de perfil, para o canal `dondza/ficheiros` («fotografia»,
 * `seletor_fotografia.dart`). Usa o selector de fotografias do Android (ou o
 * de ficheiros, nos Android antigos): sem licença de armazenamento. Guarda
 * uma cópia quadrada de [LADO] px na pasta da app e devolve o caminho.
 */
class SeletorFotografia(private val actividade: Activity) {
    private var pedido: MethodChannel.Result? = null
    private val trabalho = Executors.newSingleThreadExecutor()
    private val principal = Handler(Looper.getMainLooper())

    fun escolher(resposta: MethodChannel.Result) {
        if (pedido != null) {
            resposta.error("ocupado", "O selector já está aberto.", null)
            return
        }
        pedido = resposta
        val intencao = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            Intent(MediaStore.ACTION_PICK_IMAGES).setType("image/*")
        } else {
            Intent(Intent.ACTION_OPEN_DOCUMENT)
                .addCategory(Intent.CATEGORY_OPENABLE)
                .setType("image/*")
        }
        actividade.startActivityForResult(intencao, PEDIDO)
    }

    /** Trata o resultado do selector; `false` se o resultado não é dele. */
    fun resultado(codigo: Int, estado: Int, dados: Intent?): Boolean {
        if (codigo != PEDIDO) return false
        val resposta = pedido ?: return true
        pedido = null
        val uri = dados?.data
        if (estado != Activity.RESULT_OK || uri == null) {
            resposta.success(null)
            return true
        }
        trabalho.execute {
            val guardada = runCatching { guardar(uri) }
            principal.post {
                guardada.fold(
                    { resposta.success(it) },
                    { resposta.error("fotografia", it.message, null) },
                )
            }
        }
        return true
    }

    private fun guardar(uri: Uri): String {
        val resolvedor = actividade.contentResolver
        // Primeiro só as medidas, para ler a imagem já reduzida.
        val medidas = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        resolvedor.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, medidas) }
        var reducao = 1
        while (minOf(medidas.outWidth, medidas.outHeight) / (reducao * 2) >= LADO) {
            reducao *= 2
        }
        val opcoes = BitmapFactory.Options().apply { inSampleSize = reducao }
        val imagem = resolvedor.openInputStream(uri)?.use {
            BitmapFactory.decodeStream(it, null, opcoes)
        } ?: error("Não é uma imagem.")
        val rodada = rodar(imagem, uri)
        val lado = minOf(rodada.width, rodada.height)
        val quadrada = Bitmap.createBitmap(
            rodada,
            (rodada.width - lado) / 2,
            (rodada.height - lado) / 2,
            lado,
            lado,
        )
        val final = Bitmap.createScaledBitmap(quadrada, LADO, LADO, true)

        // Um nome novo de cada vez: a app não mostra uma cópia antiga em cache.
        // A cópia antiga não se apaga aqui: a app apaga-a só depois de
        // «Guardar» (se a pessoa sair sem guardar, o perfil ainda a usa).
        val pasta = actividade.filesDir
        val ficheiro = File(pasta, "$PREFIXO${System.currentTimeMillis()}.jpg")
        ficheiro.outputStream().use { final.compress(Bitmap.CompressFormat.JPEG, 88, it) }
        return ficheiro.absolutePath
    }

    /** As fotografias da câmara trazem a rotação à parte (EXIF). */
    private fun rodar(imagem: Bitmap, uri: Uri): Bitmap {
        val orientacao = actividade.contentResolver.openInputStream(uri)?.use {
            ExifInterface(it).getAttributeInt(
                ExifInterface.TAG_ORIENTATION,
                ExifInterface.ORIENTATION_NORMAL,
            )
        } ?: ExifInterface.ORIENTATION_NORMAL
        val graus = when (orientacao) {
            ExifInterface.ORIENTATION_ROTATE_90 -> 90f
            ExifInterface.ORIENTATION_ROTATE_180 -> 180f
            ExifInterface.ORIENTATION_ROTATE_270 -> 270f
            else -> return imagem
        }
        val matriz = Matrix().apply { postRotate(graus) }
        return Bitmap.createBitmap(imagem, 0, 0, imagem.width, imagem.height, matriz, true)
    }

    private companion object {
        const val PEDIDO = 7303
        const val LADO = 480
        const val PREFIXO = "perfil-"
    }
}

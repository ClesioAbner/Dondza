package mz.dondza.dondza

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.InputStream
import java.util.concurrent.Executors

/**
 * O selector de ficheiros do sistema, para o canal `dondza/ficheiros`
 * (`seletor_ficheiros.dart`). Sem licença de armazenamento: a app só vê o
 * ficheiro que o aluno escolher. Só lê ficheiros até ao limite pedido.
 */
class SeletorFicheiros(private val actividade: Activity) {
    /** A resposta ao pedido que está no ecrã. */
    private var pedido: MethodChannel.Result? = null
    private var limite = 0L
    private val trabalho = Executors.newSingleThreadExecutor()
    private val principal = Handler(Looper.getMainLooper())

    fun escolher(limite: Long, resposta: MethodChannel.Result) {
        if (pedido != null) {
            resposta.error("ocupado", "O selector já está aberto.", null)
            return
        }
        pedido = resposta
        this.limite = limite
        val intencao = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "*/*"
            putExtra(Intent.EXTRA_MIME_TYPES, arrayOf(PDF, DOCX))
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
        // Ler o ficheiro fora da linha principal, para não prender o ecrã.
        trabalho.execute {
            val lido = runCatching { ler(uri) }
            principal.post {
                lido.fold(
                    { resposta.success(it) },
                    { resposta.error("leitura", it.message, null) },
                )
            }
        }
        return true
    }

    private fun ler(uri: Uri): Map<String, Any?> {
        var nome = uri.lastPathSegment ?: ""
        var tamanho = -1L
        actividade.contentResolver.query(
            uri,
            arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE),
            null,
            null,
            null,
        )?.use { linha ->
            if (linha.moveToFirst()) {
                val iNome = linha.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                val iTamanho = linha.getColumnIndex(OpenableColumns.SIZE)
                if (iNome >= 0 && !linha.isNull(iNome)) nome = linha.getString(iNome)
                if (iTamanho >= 0 && !linha.isNull(iTamanho)) tamanho = linha.getLong(iTamanho)
            }
        }
        if (tamanho > limite) {
            return mapOf("nome" to nome, "tamanho" to tamanho, "bytes" to null)
        }
        // Lê no máximo um byte a mais do que o limite: chega para saber que
        // passa.
        val bytes = actividade.contentResolver.openInputStream(uri)
            ?.use { lerAte(it, limite + 1) }
            ?: ByteArray(0)
        return mapOf(
            "nome" to nome,
            "tamanho" to bytes.size.toLong(),
            "bytes" to if (bytes.size > limite) null else bytes,
        )
    }

    private fun lerAte(entrada: InputStream, maximo: Long): ByteArray {
        val saida = ByteArrayOutputStream()
        val bloco = ByteArray(64 * 1024)
        var total = 0L
        while (total < maximo) {
            val pedir = minOf(bloco.size.toLong(), maximo - total).toInt()
            val lidos = entrada.read(bloco, 0, pedir)
            if (lidos < 0) break
            saida.write(bloco, 0, lidos)
            total += lidos
        }
        return saida.toByteArray()
    }

    private companion object {
        const val PEDIDO = 7302
        const val PDF = "application/pdf"
        const val DOCX =
            "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
    }
}

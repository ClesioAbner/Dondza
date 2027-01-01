package mz.dondza.dondza

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

/**
 * Os lembretes (`agenda_lembretes.dart`): a app manda os próximos avisos,
 * cada um com a hora local, o título e o texto, e o telemóvel mostra-os sem
 * internet. Cada aviso é um alarme inexacto (sem a licença de alarme
 * exacto). A lista fica guardada para voltar a marcar depois de reiniciar o
 * telemóvel e quando muda a hora ou o fuso ([ArranqueReceiver]).
 *
 * O aviso tem dois botões: «Marrar agora» abre o passo actual e «Daqui a 1
 * hora» repete-o uma vez.
 */
object Lembretes {
    private const val PREFS = "dondza_lembretes"
    private const val AVISOS = "avisos"
    private const val CANAL = "lembretes"
    private const val NOTIFICACAO = 1

    /** O código de cada alarme: [PRIMEIRO] + a posição na lista. */
    private const val PRIMEIRO = 100
    private const val ADIADO = 99
    private const val MAXIMO = 14

    const val EXTRA_TITULO = "titulo"
    const val EXTRA_TEXTO = "texto"
    const val EXTRA_REPETIDO = "repetido"

    /** O que a app recebe ao abrir por «Marrar agora». */
    const val EXTRA_ABRIR = "dondza.abrir"
    const val ABRIR_PASSO = "passo"

    /** Troca os avisos marcados pelos de [json] (uma lista vazia apaga-os). */
    fun marcar(context: Context, json: String) {
        desmarcarTodos(context)
        prefs(context).edit().putString(AVISOS, json).apply()
        marcarGuardados(context)
    }

    /** Depois de reiniciar ou de mudar o fuso, os alarmes perdem-se ou mudam. */
    fun reagendar(context: Context) {
        desmarcarTodos(context)
        marcarGuardados(context)
    }

    private fun marcarGuardados(context: Context) {
        val lista = JSONArray(prefs(context).getString(AVISOS, "[]"))
        val agora = System.currentTimeMillis()
        for (i in 0 until minOf(lista.length(), MAXIMO)) {
            val aviso = lista.getJSONObject(i)
            val quando = quando(aviso)
            if (quando <= agora) continue
            alarmes(context).set(
                AlarmManager.RTC_WAKEUP,
                quando,
                alarme(
                    context,
                    PRIMEIRO + i,
                    aviso.getString("titulo"),
                    aviso.getString("texto"),
                    repetido = false,
                ),
            )
        }
    }

    private fun desmarcarTodos(context: Context) {
        for (i in 0 until MAXIMO) {
            alarmes(context).cancel(alarme(context, PRIMEIRO + i, "", "", false))
        }
        alarmes(context).cancel(alarme(context, ADIADO, "", "", true))
    }

    /** A hora local do aviso, em milissegundos. */
    private fun quando(aviso: JSONObject): Long = Calendar.getInstance().apply {
        set(
            aviso.getInt("ano"),
            aviso.getInt("mes") - 1,
            aviso.getInt("dia"),
            aviso.getInt("hora"),
            aviso.getInt("minuto"),
            0,
        )
        set(Calendar.MILLISECOND, 0)
    }.timeInMillis

    fun mostrar(context: Context, titulo: String, texto: String, repetido: Boolean) {
        val notificacoes = context.getSystemService(NotificationManager::class.java)
        if (!notificacoes.areNotificationsEnabled()) return
        val construtor = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            notificacoes.createNotificationChannel(
                NotificationChannel(CANAL, "Lembretes", NotificationManager.IMPORTANCE_DEFAULT),
            )
            Notification.Builder(context, CANAL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val marrar = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java)
                .putExtra(EXTRA_ABRIR, ABRIR_PASSO)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        construtor
            .setSmallIcon(R.drawable.ic_notificacao)
            .setContentTitle(titulo)
            .setContentText(texto)
            .setStyle(Notification.BigTextStyle().bigText(texto))
            .setContentIntent(marrar)
            .setAutoCancel(true)
            .addAction(Notification.Action.Builder(null, "Marrar agora", marrar).build())
        if (!repetido) {
            val adiar = PendingIntent.getBroadcast(
                context,
                1,
                Intent(context, AdiarReceiver::class.java)
                    .putExtra(EXTRA_TITULO, titulo)
                    .putExtra(EXTRA_TEXTO, texto),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            construtor.addAction(Notification.Action.Builder(null, "Daqui a 1 hora", adiar).build())
        }
        notificacoes.notify(NOTIFICACAO, construtor.build())
    }

    /** «Daqui a 1 hora»: fecha o aviso e mostra-o outra vez, só mais uma. */
    fun adiar(context: Context, titulo: String, texto: String) {
        context.getSystemService(NotificationManager::class.java).cancel(NOTIFICACAO)
        alarmes(context).set(
            AlarmManager.RTC_WAKEUP,
            System.currentTimeMillis() + HORA,
            alarme(context, ADIADO, titulo, texto, repetido = true),
        )
    }

    private fun alarme(
        context: Context,
        codigo: Int,
        titulo: String,
        texto: String,
        repetido: Boolean,
    ) = PendingIntent.getBroadcast(
        context,
        codigo,
        Intent(context, LembreteReceiver::class.java)
            .putExtra(EXTRA_TITULO, titulo)
            .putExtra(EXTRA_TEXTO, texto)
            .putExtra(EXTRA_REPETIDO, repetido),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun alarmes(context: Context) =
        context.getSystemService(AlarmManager::class.java)

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private const val HORA = 60L * 60L * 1000L
}

/** Recebe o alarme de um aviso e mostra-o. */
class LembreteReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val titulo = intent.getStringExtra(Lembretes.EXTRA_TITULO) ?: return
        Lembretes.mostrar(
            context,
            titulo,
            intent.getStringExtra(Lembretes.EXTRA_TEXTO) ?: "",
            intent.getBooleanExtra(Lembretes.EXTRA_REPETIDO, false),
        )
    }
}

/** O botão «Daqui a 1 hora». */
class AdiarReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val titulo = intent.getStringExtra(Lembretes.EXTRA_TITULO) ?: return
        Lembretes.adiar(context, titulo, intent.getStringExtra(Lembretes.EXTRA_TEXTO) ?: "")
    }
}

/** Volta a marcar os avisos depois de reiniciar e quando muda a hora ou o fuso. */
class ArranqueReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            -> Lembretes.reagendar(context)
        }
    }
}

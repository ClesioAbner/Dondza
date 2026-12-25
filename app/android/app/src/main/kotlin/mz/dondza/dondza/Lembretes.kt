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
import java.util.Calendar

/**
 * O lembrete diário: um alarme inexacto que se repete todos os dias à hora
 * escolhida e mostra uma notificação. A hora fica guardada para voltar a
 * marcar o alarme quando o telemóvel reinicia ([ArranqueReceiver]).
 */
object Lembretes {
    private const val PREFS = "dondza_lembretes"
    private const val HORA = "hora"
    private const val CANAL = "lembretes"
    private const val NOTIFICACAO = 1

    fun agendar(context: Context, hora: Int) {
        prefs(context).edit().putInt(HORA, hora).apply()
        marcar(context, hora)
    }

    fun cancelar(context: Context) {
        prefs(context).edit().remove(HORA).apply()
        alarmes(context).cancel(alarme(context))
    }

    /** Depois de reiniciar o telemóvel, os alarmes perdem-se. */
    fun reagendar(context: Context) {
        val hora = prefs(context).getInt(HORA, -1)
        if (hora >= 0) marcar(context, hora)
    }

    fun mostrar(context: Context) {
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
        val abrir = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            PendingIntent.FLAG_IMMUTABLE,
        )
        val notificacao = construtor
            .setSmallIcon(R.drawable.ic_launcher_foreground)
            .setContentTitle("DONDZA")
            .setContentText("Está na hora da lição de hoje.")
            .setContentIntent(abrir)
            .setAutoCancel(true)
            .build()
        notificacoes.notify(NOTIFICACAO, notificacao)
    }

    private fun marcar(context: Context, hora: Int) {
        val agora = Calendar.getInstance()
        val proximo = (agora.clone() as Calendar).apply {
            set(Calendar.HOUR_OF_DAY, hora)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (!after(agora)) add(Calendar.DAY_OF_YEAR, 1)
        }
        alarmes(context).setInexactRepeating(
            AlarmManager.RTC_WAKEUP,
            proximo.timeInMillis,
            AlarmManager.INTERVAL_DAY,
            alarme(context),
        )
    }

    private fun alarme(context: Context) = PendingIntent.getBroadcast(
        context,
        0,
        Intent(context, LembreteReceiver::class.java),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun alarmes(context: Context) =
        context.getSystemService(AlarmManager::class.java)

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
}

/** Recebe o alarme diário e mostra o lembrete. */
class LembreteReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) = Lembretes.mostrar(context)
}

/** Volta a marcar o lembrete depois de o telemóvel reiniciar. */
class ArranqueReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) Lembretes.reagendar(context)
    }
}

package com.lumora.lumora

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.util.DisplayMetrics
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import androidx.core.content.ContextCompat

/**
 * Dono do filtro. Lê a [Config] e decide, a cada minuto (e ao ligar a tela),
 * se o filtro aparece. Assim o horário automático funciona sem alarmes
 * nem permissões extras.
 */
class OverlayService : Service() {
    private var wm: WindowManager? = null
    private var raiz: FrameLayout? = null
    private var camadaQuente: View? = null
    private var camadaEscura: View? = null
    private var registrado = false
    private val handler = android.os.Handler(android.os.Looper.getMainLooper())
    private val retomar = Runnable { avaliar() }

    private val ticker = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) = avaliar()
    }

    override fun onCreate() {
        super.onCreate()
        instance = this
    }

    override fun onBind(intent: Intent?): IBinder? = null

    /** Ao girar a tela, o tamanho do filtro precisa ser recalculado (senão corta no meio). */
    override fun onConfigurationChanged(newConfig: android.content.res.Configuration) {
        super.onConfigurationChanged(newConfig)
        esconder()
        avaliar()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACAO_PAUSAR) {
            Config.load(this).copy(pausedUntil = System.currentTimeMillis() + PAUSA_MS).save(this)
        }
        // Precisa chamar startForeground logo após ser iniciado como serviço em primeiro plano.
        notificar(Config.load(this), false)
        registrar()
        avaliar()
        return START_STICKY
    }

    private fun registrar() {
        if (registrado) return
        val f = IntentFilter().apply {
            addAction(Intent.ACTION_TIME_TICK)
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_TIME_CHANGED)
            addAction(Intent.ACTION_TIMEZONE_CHANGED)
        }
        ContextCompat.registerReceiver(this, ticker, f, ContextCompat.RECEIVER_NOT_EXPORTED)
        registrado = true
    }

    fun avaliar() {
        var cfg = Config.load(this)
        if (!cfg.manual && !cfg.auto) {
            esconder()
            stopSelf()
            return
        }
        val dentro = cfg.inWindow(Config.nowMinutes())
        val situacao = if (dentro) 1 else 0
        if (cfg.auto && cfg.lastInWindow != situacao) {
            // Virou o horário: o ajuste manual vale só até aqui.
            cfg = cfg.copy(override = -1, lastInWindow = situacao)
            cfg.save(this)
        }
        val pausado = cfg.isPaused()
        val mostrar = cfg.shouldShow(dentro) && !pausado
        if (pausado) {
            // volta sozinho quando a pausa termina
            handler.removeCallbacks(retomar)
            handler.postDelayed(retomar, (cfg.pausedUntil - System.currentTimeMillis()).coerceAtLeast(1000))
        }
        if (mostrar) {
            val (f, d) = cfg.levels(Config.nowMinutes())
            mostrar(f, d)
        } else {
            esconder()
        }
        notificar(cfg, mostrar, pausado)
    }

    private fun mostrar(filtro: Int, escurecer: Int) {
        try {
            if (raiz == null) {
                wm = getSystemService(WINDOW_SERVICE) as WindowManager
                val quente = View(this)
                val escura = View(this)
                camadaQuente = quente
                camadaEscura = escura
                val r = FrameLayout(this).apply {
                    addView(quente, FrameLayout.LayoutParams(-1, -1))
                    addView(escura, FrameLayout.LayoutParams(-1, -1))
                }
                val tipo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                    WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
                else
                    @Suppress("DEPRECATION") WindowManager.LayoutParams.TYPE_PHONE
                // Tamanho real da tela + folga, para cobrir também barras de status e navegação.
                val metrics = DisplayMetrics()
                @Suppress("DEPRECATION")
                wm?.defaultDisplay?.getRealMetrics(metrics)
                val params = WindowManager.LayoutParams(
                    metrics.widthPixels + 200,
                    metrics.heightPixels + 400,
                    tipo,
                    WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                        WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                        WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
                        WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                        WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
                    PixelFormat.TRANSLUCENT
                )
                // Android 12+ bloqueia toques que atravessam janelas com opacidade acima de 0,8
                // (por isso diálogos do sistema ficavam sem resposta). Mantemos 0,8 e
                // compensamos o valor nas camadas.
                params.alpha = JANELA_ALFA
                params.gravity = Gravity.TOP or Gravity.START
                params.x = -100
                params.y = -200
                wm?.addView(r, params)
                raiz = r
            }
            // Tom laranja (âmbar) absorve o azul. Máximo de ~60% de opacidade.
            val alfaQuente = (filtro.coerceIn(0, 100) * 0.6 * 2.55 / JANELA_ALFA).toInt().coerceAtMost(255)
            camadaQuente?.setBackgroundColor(Color.argb(alfaQuente, 255, 110, 0))
            val alfaEscuro = (escurecer.coerceIn(0, 80) * 2.55 / JANELA_ALFA).toInt().coerceAtMost(255)
            camadaEscura?.setBackgroundColor(Color.argb(alfaEscuro, 0, 0, 0))
        } catch (e: Exception) {
            // Sem permissão de sobreposição: o app avisa o usuário na próxima abertura.
            raiz = null
        }
    }

    private fun esconder() {
        raiz?.let { runCatching { wm?.removeView(it) } }
        raiz = null
    }

    private fun notificar(cfg: Config, mostrando: Boolean, pausado: Boolean = false) {
        val id = "lumora_canal"
        val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            nm.createNotificationChannel(
                NotificationChannel(id, "Lumora", NotificationManager.IMPORTANCE_LOW)
            )
        }
        val texto = when {
            pausado -> "Pausado por 2 min"
            !cfg.auto -> "Filtro ativo"
            mostrando -> "Automático: ativo até ${Config.fmt(cfg.endMin)}"
            else -> "Automático: liga às ${Config.fmt(cfg.startMin)}"
        }
        val abrir = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            Notification.Builder(this, id)
        else
            @Suppress("DEPRECATION") Notification.Builder(this)
        val notif = builder
            .setContentTitle("Lumora")
            .setContentText(texto)
            .setSmallIcon(android.R.drawable.ic_menu_view)
            .setContentIntent(abrir)
            .addAction(
                Notification.Action.Builder(
                    null, "Pausar 2 min",
                    PendingIntent.getService(
                        this, 1,
                        Intent(this, OverlayService::class.java).setAction(ACAO_PAUSAR),
                        PendingIntent.FLAG_IMMUTABLE
                    )
                ).build()
            )
            .setOngoing(true)
            .build()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(1, notif, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        } else {
            startForeground(1, notif)
        }
    }

    companion object {
        @Volatile
        var instance: OverlayService? = null
        const val JANELA_ALFA = 0.8f
        const val ACAO_PAUSAR = "com.lumora.lumora.PAUSAR"
        const val PAUSA_MS = 2 * 60 * 1000L
    }

    override fun onDestroy() {
        handler.removeCallbacks(retomar)
        if (registrado) runCatching { unregisterReceiver(ticker) }
        registrado = false
        if (instance === this) instance = null
        esconder()
        super.onDestroy()
    }
}

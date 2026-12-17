package com.lumora.lumora

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout

class OverlayService : Service() {
    private var wm: WindowManager? = null
    private var raiz: FrameLayout? = null
    private lateinit var camadaQuente: View
    private lateinit var camadaEscura: View

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        iniciarPrimeiroPlano()
        val filtro = intent?.getIntExtra("filtro", 50) ?: 50
        val escurecer = intent?.getIntExtra("escurecer", 0) ?: 0
        mostrar(filtro, escurecer)
        return START_STICKY
    }

    private fun mostrar(filtro: Int, escurecer: Int) {
        if (raiz == null) {
            wm = getSystemService(WINDOW_SERVICE) as WindowManager
            camadaQuente = View(this)
            camadaEscura = View(this)
            raiz = FrameLayout(this).apply {
                addView(camadaQuente, FrameLayout.LayoutParams(-1, -1))
                addView(camadaEscura, FrameLayout.LayoutParams(-1, -1))
            }
            val tipo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            else
                @Suppress("DEPRECATION") WindowManager.LayoutParams.TYPE_PHONE
            // Tamanho real da tela + folga, para cobrir também barras de status e navegação.
            val metrics = android.util.DisplayMetrics()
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
            params.gravity = android.view.Gravity.TOP or android.view.Gravity.START
            params.x = -100
            params.y = -200
            wm?.addView(raiz, params)
        }
        // Tom laranja (ambar): absorve o azul. Maximo de ~60% de opacidade.
        val alfaQuente = (filtro.coerceIn(0, 100) * 0.6 * 2.55).toInt()
        camadaQuente.setBackgroundColor(Color.argb(alfaQuente, 255, 110, 0))
        val alfaEscuro = (escurecer.coerceIn(0, 80) * 2.55).toInt()
        camadaEscura.setBackgroundColor(Color.argb(alfaEscuro, 0, 0, 0))
    }

    private fun iniciarPrimeiroPlano() {
        val id = "lumora_canal"
        val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            nm.createNotificationChannel(
                NotificationChannel(id, "Lumora", NotificationManager.IMPORTANCE_LOW)
            )
        }
        val abrir = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            Notification.Builder(this, id)
        else
            @Suppress("DEPRECATION") Notification.Builder(this)
        val notif = builder
            .setContentTitle("Lumora ativo")
            .setContentText("Toque para ajustar")
            .setSmallIcon(android.R.drawable.ic_menu_view)
            .setContentIntent(abrir)
            .setOngoing(true)
            .build()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(1, notif, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        } else {
            startForeground(1, notif)
        }
    }

    override fun onDestroy() {
        raiz?.let { wm?.removeView(it) }
        raiz = null
        super.onDestroy()
    }
}



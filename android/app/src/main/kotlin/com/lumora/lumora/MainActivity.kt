package com.lumora.lumora

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        // Android 13+: sem esta permissão a notificação (com o botão Pausar) não aparece.
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) !=
            android.content.pm.PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 1)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lumora/overlay")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "temPermissao" -> result.success(Settings.canDrawOverlays(this))
                    "pedirPermissao" -> {
                        pausarFiltro()
                        startActivity(
                            Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName")
                            )
                        )
                        result.success(null)
                    }
                    "abrirDetalhesApp" -> {
                        pausarFiltro()
                        startActivity(
                            Intent(
                                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                                Uri.parse("package:$packageName")
                            )
                        )
                        result.success(null)
                    }
                    "configurar" -> {
                        val old = Config.load(this)
                        val cfg = old.copy(
                            filter = call.argument<Int>("filtro") ?: old.filter,
                            dim = call.argument<Int>("escurecer") ?: old.dim,
                            manual = call.argument<Boolean>("manual") ?: old.manual,
                            auto = call.argument<Boolean>("auto") ?: old.auto,
                            startMin = call.argument<Int>("inicio") ?: old.startMin,
                            endMin = call.argument<Int>("fim") ?: old.endMin,
                            smart = call.argument<Boolean>("inteligente") ?: old.smart,
                            // mudar a agenda descarta ajuste manual anterior
                            override = -1,
                            lastInWindow = -1,
                            // mexer no app encerra qualquer pausa em andamento
                            pausedUntil = 0L,
                        )
                        cfg.save(this)
                        sincronizar(cfg)
                        result.success(estado())
                    }
                    "alternarAgora" -> {
                        val cfg = Config.load(this)
                        val dentro = cfg.inWindow(Config.nowMinutes())
                        val agora = cfg.shouldShow(dentro)
                        val novo = cfg.copy(
                            override = if (agora) 0 else 1,
                            lastInWindow = if (dentro) 1 else 0,
                        )
                        novo.save(this)
                        sincronizar(novo)
                        result.success(estado())
                    }
                    "ajustar" -> {
                        // Ajuste ao vivo enquanto o slider se move: sem reiniciar o servico.
                        val old = Config.load(this)
                        old.copy(
                            filter = call.argument<Int>("filtro") ?: old.filter,
                            dim = call.argument<Int>("escurecer") ?: old.dim,
                        ).save(this)
                        OverlayService.instance?.avaliar()
                        result.success(null)
                    }
                    "pausar" -> {
                        pausarFiltro(call.argument<Int>("ms")?.toLong() ?: PAUSA_PADRAO_MS)
                        result.success(estado())
                    }
                    "estado" -> result.success(estado())
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * Esconde o nosso filtro por alguns minutos. As telas de permissão do Android
     * recusam toques ("sobreposição detectada") se houver qualquer overlay por cima.
     */
    private fun pausarFiltro(ms: Long = PAUSA_PADRAO_MS) {
        Config.load(this).copy(pausedUntil = System.currentTimeMillis() + ms).save(this)
        OverlayService.instance?.avaliar()
    }

    /** Situação atual: se aparece e com que intensidade. */
    private fun estado(): Map<String, Any> {
        val cfg = Config.load(this)
        val agora = Config.nowMinutes()
        val (f, d) = cfg.levels(agora)
        return mapOf(
            "mostrando" to (cfg.shouldShow(cfg.inWindow(agora)) && !cfg.isPaused()),
            "filtro" to f,
            "escurecer" to d,
        )
    }

    private companion object {
        /** Tempo que o filtro some ao abrir uma tela de permissão do sistema. */
        const val PAUSA_PADRAO_MS = 3 * 60 * 1000L
    }

    private fun sincronizar(cfg: Config) {
        val intent = Intent(this, OverlayService::class.java)
        if (cfg.manual || cfg.auto) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent)
            } else {
                startService(intent)
            }
        } else {
            stopService(intent)
        }
    }
}

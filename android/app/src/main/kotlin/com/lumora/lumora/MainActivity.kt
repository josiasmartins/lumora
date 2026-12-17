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
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lumora/overlay")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "temPermissao" -> result.success(Settings.canDrawOverlays(this))
                    "pedirPermissao" -> {
                        startActivity(
                            Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName")
                            )
                        )
                        result.success(null)
                    }
                    "abrirDetalhesApp" -> {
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
                            // mudar a agenda descarta ajuste manual anterior
                            override = -1,
                            lastInWindow = -1,
                        )
                        cfg.save(this)
                        sincronizar(cfg)
                        result.success(mostrandoAgora())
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
                        result.success(mostrandoAgora())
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
                    "estado" -> result.success(mostrandoAgora())
                    else -> result.notImplemented()
                }
            }
    }

    private fun mostrandoAgora(): Boolean {
        val cfg = Config.load(this)
        return cfg.shouldShow(cfg.inWindow(Config.nowMinutes()))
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

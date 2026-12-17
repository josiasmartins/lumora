package com.lumora.lumora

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
                    "abrirDetalhesApp" -> {
                        startActivity(
                            Intent(
                                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                                Uri.parse("package:$packageName")
                            )
                        )
                        result.success(null)
                    }
                    "pedirPermissao" -> {
                        startActivity(
                            Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName")
                            )
                        )
                        result.success(null)
                    }
                    "aplicar" -> {
                        val intent = Intent(this, OverlayService::class.java).apply {
                            putExtra("filtro", call.argument<Int>("filtro") ?: 50)
                            putExtra("escurecer", call.argument<Int>("escurecer") ?: 0)
                        }
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            startForegroundService(intent)
                        } else {
                            startService(intent)
                        }
                        result.success(null)
                    }
                    "parar" -> {
                        stopService(Intent(this, OverlayService::class.java))
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}



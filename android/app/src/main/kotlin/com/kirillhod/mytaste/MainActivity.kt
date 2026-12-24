package com.kirillhod.mytaste

import android.os.Process
import android.os.SystemClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Phase 0 benchmark instrumentation: how long it took from Android process
        // start (not just Dart main()) to the moment the camera reported "running".
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, STARTUP_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "warmupLatencyMs" -> result.success(
                        SystemClock.elapsedRealtime() - Process.getStartElapsedRealtime()
                    )
                    else -> result.notImplemented()
                }
            }
    }

    private companion object {
        const val STARTUP_CHANNEL = "com.kirillhod.mytaste/startup"
    }
}

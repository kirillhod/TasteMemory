package com.kirillhod.tastememory

import android.os.Process
import android.os.SystemClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Small native helpers for the Flutter layer:
        // * warmupLatencyMs — Phase 0 benchmark instrumentation (process start → now);
        // * timeZoneName — IANA zone id for local-time reminder scheduling.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, STARTUP_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "warmupLatencyMs" -> result.success(
                        SystemClock.elapsedRealtime() - Process.getStartElapsedRealtime()
                    )
                    "timeZoneName" -> result.success(TimeZone.getDefault().id)
                    else -> result.notImplemented()
                }
            }
    }

    private companion object {
        const val STARTUP_CHANNEL = "com.kirillhod.tastememory/startup"
    }
}

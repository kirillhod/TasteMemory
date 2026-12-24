package com.kirillhod.tastememory

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.os.SystemClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

class MainActivity : FlutterActivity() {
    private var hotspotReservation: WifiManager.LocalOnlyHotspotReservation? = null
    private var hotspotInfo: Map<String, String>? = null
    private var pendingHotspotResult: MethodChannel.Result? = null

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

        // LAN sync hotspot fallback (SPEC §7): LocalOnlyHotspot, no internet
        // sharing and no location data usage.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, HOTSPOT_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startHotspot" -> startHotspot(result)
                    "stopHotspot" -> stopHotspot(result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun startHotspot(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            result.error("unsupported", "LocalOnlyHotspot requires Android 8.0+", null)
            return
        }
        val existing = hotspotInfo
        if (existing != null) {
            result.success(existing)
            return
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.NEARBY_WIFI_DEVICES) != PackageManager.PERMISSION_GRANTED
        ) {
            if (pendingHotspotResult != null) {
                result.error("busy", "Hotspot start is already in progress", null)
                return
            }
            pendingHotspotResult = result
            requestPermissions(
                arrayOf(Manifest.permission.NEARBY_WIFI_DEVICES),
                HOTSPOT_PERMISSION_REQUEST,
            )
            return
        }
        beginHotspot(result)
    }

    private fun beginHotspot(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            result.error("unsupported", "LocalOnlyHotspot requires Android 8.0+", null)
            return
        }
        @Suppress("DEPRECATION")
        val wifiManager = applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
        try {
            wifiManager.startLocalOnlyHotspot(
                object : WifiManager.LocalOnlyHotspotCallback() {
                    override fun onStarted(reservation: WifiManager.LocalOnlyHotspotReservation) {
                        hotspotReservation = reservation
                        val ssid: String?
                        val password: String?
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                            val config = reservation.softApConfiguration
                            ssid = config.ssid
                            password = config.passphrase
                        } else {
                            @Suppress("DEPRECATION")
                            val config = reservation.wifiConfiguration
                            @Suppress("DEPRECATION")
                            ssid = config?.SSID
                            @Suppress("DEPRECATION")
                            password = config?.preSharedKey
                        }
                        val info = mapOf(
                            "ssid" to (ssid ?: ""),
                            "password" to (password ?: ""),
                        )
                        hotspotInfo = info
                        result.success(info)
                    }

                    override fun onStopped() {
                        hotspotReservation = null
                        hotspotInfo = null
                    }

                    override fun onFailed(reason: Int) {
                        hotspotReservation = null
                        hotspotInfo = null
                        result.error("failed", hotspotFailureMessage(reason), reason)
                    }
                },
                Handler(Looper.getMainLooper()),
            )
        } catch (error: SecurityException) {
            result.error("permissionDenied", "Nearby Wi-Fi permission is required for the hotspot", null)
        } catch (error: Exception) {
            result.error("failed", error.message ?: "Hotspot failed", null)
        }
    }

    private fun hotspotFailureMessage(reason: Int): String = when (reason) {
        // LocalOnlyHotspotCallback error codes (constants are @hide in the SDK).
        1 -> "No Wi-Fi channel is available"
        4 -> "Tethering is not allowed on this device"
        3 -> "Wi-Fi is in an incompatible mode"
        else -> "Could not start the local hotspot"
    }

    private fun stopHotspot(result: MethodChannel.Result) {
        hotspotReservation?.close()
        hotspotReservation = null
        hotspotInfo = null
        result.success(null)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != HOTSPOT_PERMISSION_REQUEST) {
            return
        }
        val pending = pendingHotspotResult
        pendingHotspotResult = null
        if (pending == null) {
            return
        }
        if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
            beginHotspot(pending)
        } else {
            pending.error("permissionDenied", "Nearby Wi-Fi permission was denied", null)
        }
    }

    override fun onDestroy() {
        hotspotReservation?.close()
        hotspotReservation = null
        hotspotInfo = null
        super.onDestroy()
    }

    private companion object {
        const val STARTUP_CHANNEL = "com.kirillhod.tastememory/startup"
        const val HOTSPOT_CHANNEL = "com.kirillhod.tastememory/hotspot"
        const val HOTSPOT_PERMISSION_REQUEST = 4107
    }
}

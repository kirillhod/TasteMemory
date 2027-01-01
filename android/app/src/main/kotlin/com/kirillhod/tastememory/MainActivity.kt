package com.kirillhod.tastememory

import android.Manifest
import android.content.ClipData
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.TimeZone

class MainActivity : FlutterActivity() {
    private var hotspotReservation: WifiManager.LocalOnlyHotspotReservation? = null
    private var hotspotInfo: Map<String, String>? = null
    private var pendingHotspotResult: MethodChannel.Result? = null
    private var pendingOpenUri: Uri? = null
    private var openFileChannel: MethodChannel? = null
    private var pendingInviteUri: String? = null
    private var inviteChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Only the original launch intent may start an import/join; a restored
        // activity after rotation/process recreation must not re-run it.
        if (savedInstanceState == null) {
            captureOpenIntent(intent)
            captureInviteIntent(intent)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (captureOpenIntent(intent)) {
            openFileChannel?.invokeMethod("openedFileAvailable", null)
        }
        if (captureInviteIntent(intent)) {
            inviteChannel?.invokeMethod("inviteLinkAvailable", null)
        }
    }

    private fun captureOpenIntent(intent: Intent?): Boolean {
        if (intent == null || intent.action != Intent.ACTION_VIEW) {
            return false
        }
        val data = intent.data ?: return false
        // Export files come via content:// or file://; tastememory:// is an invite link.
        val scheme = data.scheme ?: return false
        if (scheme != "content" && scheme != "file") {
            return false
        }
        pendingOpenUri = data
        return true
    }

    private fun captureInviteIntent(intent: Intent?): Boolean {
        if (intent == null || intent.action != Intent.ACTION_VIEW) {
            return false
        }
        val data = intent.data ?: return false
        val legacy = data.scheme == "tastememory" && data.host == "invite"
        val web = data.scheme == "https" &&
            data.host == "kirillhod.github.io" &&
            (data.path == "/TasteMemory" || data.path?.startsWith("/TasteMemory/") == true)
        if (!legacy && !web) {
            return false
        }
        pendingInviteUri = data.toString()
        return true
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Native helper for the Flutter layer: IANA zone id for local-time
        // reminder scheduling.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, STARTUP_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "timeZoneName" -> result.success(TimeZone.getDefault().id)
                    else -> result.notImplemented()
                }
            }

        // Stable device identity seed (ADR-048): hashed in Dart, never
        // exported or stored raw.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "androidId" -> result.success(
                        Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID),
                    )
                    else -> result.notImplemented()
                }
            }

        // "Open with" for shared export files (ZIP/JSON).
        val fileChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, OPEN_FILE_CHANNEL)
        openFileChannel = fileChannel
        fileChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "takeOpenedFile" -> takeOpenedFile(result)
                else -> result.notImplemented()
            }
        }

        // System share sheet for the invite link and group ZIP exports.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SHARE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "shareText" -> shareText(
                        call.argument<String>("text"),
                        call.argument<String>("subject"),
                        result,
                    )
                    "shareFile" -> shareFile(
                        call.argument<String>("path"),
                        call.argument<String>("mimeType"),
                        call.argument<String>("subject"),
                        result,
                    )
                    else -> result.notImplemented()
                }
            }

        // External http(s) links (repository) in the system browser.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LINK_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openUrl" -> openUrl(call.argument<String>("url"), result)
                    else -> result.notImplemented()
                }
            }

        // Deep link receiver for tastememory://invite?... links.
        val linkChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, INVITE_CHANNEL)
        inviteChannel = linkChannel
        linkChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "takeInviteLink" -> {
                    val uri = pendingInviteUri
                    pendingInviteUri = null
                    result.success(uri)
                }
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

    private fun shareText(text: String?, subject: String?, result: MethodChannel.Result) {
        if (text.isNullOrBlank()) {
            result.error("invalidArgs", "Text to share is empty", null)
            return
        }
        try {
            val send = Intent(Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(Intent.EXTRA_TEXT, text)
                if (!subject.isNullOrBlank()) {
                    putExtra(Intent.EXTRA_SUBJECT, subject)
                }
            }
            startActivity(Intent.createChooser(send, null))
            result.success(true)
        } catch (error: Exception) {
            result.error("shareFailed", error.message ?: "Cannot open share sheet", null)
        }
    }

    private fun shareFile(
        path: String?,
        mimeType: String?,
        subject: String?,
        result: MethodChannel.Result,
    ) {
        if (path.isNullOrBlank() || mimeType.isNullOrBlank()) {
            result.error("invalidArgs", "File path and MIME type are required", null)
            return
        }
        try {
            // Only cache/shared_exports (ADR-086) may be exposed; never app data
            // or photos from the documents directory.
            val root = File(cacheDir, "shared_exports").canonicalFile
            val file = File(path).canonicalFile
            if (!file.isFile || !file.path.startsWith(root.path + File.separator)) {
                result.error("invalidArgs", "File is outside the shared exports cache", null)
                return
            }
            val uri = FileProvider.getUriForFile(this, "$packageName.fileprovider", file)
            val send = Intent(Intent.ACTION_SEND).apply {
                type = mimeType
                putExtra(Intent.EXTRA_STREAM, uri)
                if (!subject.isNullOrBlank()) {
                    putExtra(Intent.EXTRA_SUBJECT, subject)
                }
                clipData = ClipData.newUri(contentResolver, file.name, uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            val chooser = Intent.createChooser(send, null).apply {
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            startActivity(chooser)
            result.success(true)
        } catch (error: Exception) {
            result.error("shareFailed", error.message ?: "Cannot share file", null)
        }
    }

    private fun openUrl(url: String?, result: MethodChannel.Result) {
        if (url.isNullOrBlank()) {
            result.error("invalidArgs", "URL is empty", null)
            return
        }
        val uri = Uri.parse(url)
        val scheme = uri.scheme?.lowercase()
        if (scheme != "http" && scheme != "https") {
            result.error("invalidArgs", "Only http(s) links can be opened", null)
            return
        }
        try {
            startActivity(Intent(Intent.ACTION_VIEW, uri))
            result.success(true)
        } catch (error: Exception) {
            result.error("linkFailed", error.message ?: "Cannot open link", null)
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

    private fun takeOpenedFile(result: MethodChannel.Result) {
        val uri = pendingOpenUri
        pendingOpenUri = null
        if (uri == null) {
            result.success(null)
            return
        }
        val mainHandler = Handler(Looper.getMainLooper())
        // Reading a multi-photo ZIP must never block the Android UI thread
        // (ANR): resolve the name and stream the bytes on a worker thread, and
        // cap the size so a malformed/oversized file cannot exhaust memory.
        Thread {
            var payload: Any? = null
            var errorCode: String? = null
            var errorMessage: String? = null
            try {
                val name = resolveDisplayName(uri) ?: ""
                // Protection by file naming structure: only our exported
                // ZIP/JSON backups are read; foreign files are refused before
                // any bytes are loaded.
                if (!isTasteMemoryExportName(name)) {
                    payload = mapOf("status" to "unsupportedName", "name" to name)
                } else {
                    val input = contentResolver.openInputStream(uri)
                    if (input == null) {
                        errorCode = "unreadable"
                        errorMessage = "Cannot open the file"
                    } else {
                        input.use { stream ->
                            val out = ByteArrayOutputStream()
                            val buffer = ByteArray(64 * 1024)
                            var total = 0
                            while (true) {
                                val read = stream.read(buffer)
                                if (read < 0) break
                                total += read
                                if (total > MAX_OPENED_FILE_BYTES) {
                                    errorCode = "tooLarge"
                                    errorMessage = "File is too large"
                                    break
                                }
                                out.write(buffer, 0, read)
                            }
                            if (errorCode == null) {
                                payload = mapOf(
                                    "status" to "ok",
                                    "name" to name,
                                    "bytes" to out.toByteArray(),
                                )
                            }
                        }
                    }
                }
            } catch (error: SecurityException) {
                errorCode = "permissionDenied"
                errorMessage = error.message ?: "Permission denied"
            } catch (error: Exception) {
                errorCode = "readFailed"
                errorMessage = error.message ?: "Cannot read the file"
            }
            val finalErrorCode = errorCode
            val finalErrorMessage = errorMessage
            val finalPayload = payload
            mainHandler.post {
                if (finalErrorCode != null) {
                    result.error(finalErrorCode, finalErrorMessage, null)
                } else {
                    result.success(finalPayload)
                }
            }
        }.start()
    }

    private fun resolveDisplayName(uri: Uri): String? {
        if (uri.scheme == "content") {
            contentResolver.query(
                uri,
                arrayOf(OpenableColumns.DISPLAY_NAME),
                null,
                null,
                null,
            )?.use { cursor ->
                if (cursor.moveToFirst()) {
                    val index = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    if (index >= 0) {
                        val value = cursor.getString(index)
                        if (!value.isNullOrBlank()) return value
                    }
                }
            }
        }
        return uri.lastPathSegment?.substringAfterLast('/')
    }

    private fun isTasteMemoryExportName(name: String): Boolean =
        EXPORT_FILE_NAME_REGEX.matches(name.trim())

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
        const val DEVICE_CHANNEL = "com.kirillhod.tastememory/device"
        const val HOTSPOT_CHANNEL = "com.kirillhod.tastememory/hotspot"
        const val OPEN_FILE_CHANNEL = "com.kirillhod.tastememory/open_file"
        const val SHARE_CHANNEL = "com.kirillhod.tastememory/share"
        const val LINK_CHANNEL = "com.kirillhod.tastememory/links"
        const val INVITE_CHANNEL = "com.kirillhod.tastememory/invite"
        const val HOTSPOT_PERMISSION_REQUEST = 4107

        // Upper bound for an "Open with" import file (a photo ZIP can still be
        // large, but this prevents unbounded memory growth on a bad file).
        const val MAX_OPENED_FILE_BYTES = 256 * 1024 * 1024

        // Must stay in sync with Dart exportFileName regex
        // (lib/core/files/export_file_name.dart, ADR-045).
        val EXPORT_FILE_NAME_REGEX = Regex(
            "^tastememory-(?:group-(?:[A-Za-z0-9\\u0400-\\u04FF_-]{1,32}-)?\\d{8}-\\d{4}-with-photos(?: \\(\\d+\\))?\\.zip|group-(?:[A-Za-z0-9\\u0400-\\u04FF_-]{1,32}-)?\\d{8}-\\d{4}(?: \\(\\d+\\))?\\.json|personal-backup-\\d{8}-\\d{4}-with-photos(?: \\(\\d+\\))?\\.zip|personal-backup-\\d{8}-\\d{4}(?: \\(\\d+\\))?\\.json|invite-\\d{8}-\\d{4}(?: \\(\\d+\\))?\\.json)$",
            RegexOption.IGNORE_CASE,
        )
    }
}

package dev.nyawtat.app

import android.app.UiModeManager
import android.content.Intent
import android.net.ConnectivityManager
import android.content.pm.ApplicationInfo
import android.graphics.Bitmap
import android.graphics.ImageDecoder
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import androidx.core.content.FileProvider
import java.io.File
import kotlin.concurrent.thread
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FragmentActivity dibutuhkan package local_auth untuk dialog biometrik.
class MainActivity : FlutterFragmentActivity() {
    private var receiptChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Build rilis: isi jurnal & keuangan tidak terlihat di daftar app
        // terbaru dan tidak bisa di-screenshot/direkam. Build debug dibiarkan
        // supaya tetap mudah dites (screenshot lewat adb).
        val debuggable = (applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
        if (!debuggable) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Pengaturan › Tampilan. Android 12+ menyimpan pilihan ini per app,
        // jadi splash bawaan saat app dibuka berikutnya ikut terang/gelap.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nyawtat/theme")
            .setMethodCallHandler { call, result ->
                if (call.method != "setNightMode") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    val mode = when (call.arguments as? String) {
                        "light" -> UiModeManager.MODE_NIGHT_NO
                        "dark" -> UiModeManager.MODE_NIGHT_YES
                        else -> UiModeManager.MODE_NIGHT_AUTO
                    }
                    getSystemService(UiModeManager::class.java)?.setApplicationNightMode(mode)
                }
                result.success(null)
            }

        // Pengaturan › Tentang › Kirim masukan: versi Android dan tipe HP,
        // hanya dipakai kalau user menyertakannya di laporan bug.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nyawtat/device")
            .setMethodCallHandler { call, result ->
                if (call.method == "info") {
                    val model = if (Build.MODEL.startsWith(Build.MANUFACTURER, ignoreCase = true)) {
                        Build.MODEL
                    } else {
                        "${Build.MANUFACTURER} ${Build.MODEL}"
                    }
                    result.success("Android ${Build.VERSION.RELEASE} · $model")
                } else if (call.method == "isMetered") {
                    val network = getSystemService(ConnectivityManager::class.java)
                    result.success(network?.isActiveNetworkMetered ?: false)
                } else {
                    result.notImplemented()
                }
            }

        // Scan struk: gambar dari Bagikan, dan memperkecil foto yang disimpan.
        receiptChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nyawtat/receipt")
        receiptChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "takeShared" -> result.success(ShareReceiptActivity.take(this))
                "shrink" -> {
                    val path = call.arguments as? String
                    thread {
                        val small = shrinkImage(path)
                        runOnUiThread { result.success(small) }
                    }
                }
                else -> result.notImplemented()
            }
        }

        // Cek update di dalam app: ABI untuk memilih APK, lalu buka installer.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nyawtat/update")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "abi" -> result.success(Build.SUPPORTED_ABIS.firstOrNull())
                    "installApk" -> result.success(installApk(call.argument<String>("path")))
                    else -> result.notImplemented()
                }
            }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (intent.action == ShareReceiptActivity.ACTION_SHARED) {
            receiptChannel?.invokeMethod("shared", null)
        }
    }

    /// Perkecil foto struk setelah dibaca: sisi pendek maks. 1080 px, supaya
    /// struk panjang tetap terbaca. Null = pakai gambar asli.
    private fun shrinkImage(path: String?): String? {
        if (path == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return null
        val source = File(path)
        if (!source.canonicalPath.startsWith(cacheDir.canonicalPath + File.separator)) return null
        return try {
            val bitmap = ImageDecoder.decodeBitmap(ImageDecoder.createSource(source)) { decoder, info, _ ->
                decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
                val scale = 1080f / minOf(info.size.width, info.size.height)
                if (scale < 1f) {
                    decoder.setTargetSize(
                        (info.size.width * scale).toInt().coerceAtLeast(1),
                        (info.size.height * scale).toInt().coerceAtLeast(1),
                    )
                }
            }
            val out = File(cacheDir, "receipt_${System.nanoTime()}.jpg")
            out.outputStream().use { bitmap.compress(Bitmap.CompressFormat.JPEG, 80, it) }
            bitmap.recycle()
            out.path
        } catch (_: java.io.IOException) {
            null
        }
    }

    /// Hasil "permission" = user perlu mengizinkan "Instal aplikasi tak
    /// dikenal" dulu (layar izinnya dibuka); "started" = installer dibuka.
    private fun installApk(path: String?): String {
        val file = File(path ?: return "missing")
        // Hanya file di folder unduhan update milik app ini.
        val updatesDir = File(cacheDir, "updates").canonicalPath
        if (!file.canonicalPath.startsWith(updatesDir + File.separator) || !file.exists()) {
            return "missing"
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            !packageManager.canRequestPackageInstalls()
        ) {
            startActivity(
                Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:$packageName"),
                ),
            )
            return "permission"
        }
        val uri = FileProvider.getUriForFile(this, "$packageName.updates", file)
        startActivity(
            Intent(Intent.ACTION_VIEW)
                .setDataAndType(uri, "application/vnd.android.package-archive")
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION),
        )
        return "started"
    }
}

package dev.nyawtat.app

import android.app.Activity
import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.widget.Toast
import androidx.core.content.IntentCompat
import java.io.File
import java.io.IOException
import kotlin.concurrent.thread

/// Tujuan "Bagikan" dari app lain. Menyalin gambarnya ke cache, lalu membuka
/// MainActivity yang sudah ada supaya tidak ada dua Nyawtat yang berjalan
/// (dua-duanya akan membuka database yang sama).
class ShareReceiptActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val uri = IntentCompat.getParcelableExtra(intent, Intent.EXTRA_STREAM, Uri::class.java)
        if (savedInstanceState != null || intent.action != Intent.ACTION_SEND) {
            finish()
            return
        }
        if (!isForeignImage(uri)) {
            fail()
            return
        }
        thread {
            val saved = copy(uri!!)
            runOnUiThread {
                if (saved) {
                    startActivity(
                        Intent(this, MainActivity::class.java)
                            .setAction(ACTION_SHARED)
                            .addFlags(
                                Intent.FLAG_ACTIVITY_NEW_TASK or
                                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                                    Intent.FLAG_ACTIVITY_SINGLE_TOP,
                            ),
                    )
                    finish()
                } else {
                    fail()
                }
            }
        }
    }

    private fun fail() {
        Toast.makeText(applicationContext, R.string.share_receipt_failed, Toast.LENGTH_LONG).show()
        finish()
    }

    /// Hanya gambar dari app lain lewat content://. File milik Nyawtat sendiri
    /// ditolak, supaya app lain tidak bisa menyuruh app membukanya.
    private fun isForeignImage(uri: Uri?): Boolean =
        uri != null &&
            uri.scheme == ContentResolver.SCHEME_CONTENT &&
            uri.authority?.contains(packageName) != true &&
            contentResolver.getType(uri)?.startsWith("image/") == true

    private fun copy(uri: Uri): Boolean {
        // Ditulis ke file lain dulu: app yang sedang terbuka tidak boleh
        // mengambil gambar yang baru tersalin separuh.
        val target = File(cacheDir, "shared/incoming")
        target.parentFile?.mkdirs()
        return try {
            contentResolver.openInputStream(uri)?.use { input ->
                target.outputStream().use { output ->
                    val buffer = ByteArray(64 * 1024)
                    var total = 0L
                    while (true) {
                        val n = input.read(buffer)
                        if (n < 0) break
                        total += n
                        if (total > MAX_BYTES) throw IOException("terlalu besar")
                        output.write(buffer, 0, n)
                    }
                }
                target.renameTo(pending(this))
            } ?: false
        } catch (_: IOException) {
            target.delete()
            false
        } catch (_: SecurityException) {
            target.delete()
            false
        }
    }

    companion object {
        const val ACTION_SHARED = "dev.nyawtat.app.RECEIPT_SHARED"
        private const val MAX_BYTES = 25L * 1024 * 1024

        private fun pending(context: Context) = File(context.cacheDir, "shared/receipt")

        /// Path gambar yang menunggu dibaca, atau null. Sekali ambil.
        fun take(context: Context): String? {
            val file = pending(context)
            if (!file.exists()) return null
            val taken = File(file.parentFile, "receipt_${System.nanoTime()}.jpg")
            return if (file.renameTo(taken)) taken.path else null
        }
    }
}

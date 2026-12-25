package vn.travelconnect.app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    private class PendingSave(val fileName: String, val bytes: ByteArray, val result: MethodChannel.Result)

    /** Lượt lưu đang chờ người dùng chọn nơi hoặc đang ghi; mỗi lúc một lượt. */
    private var pendingSave: PendingSave? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vn.travelconnect.app/legal")
            .setMethodCallHandler { call, result ->
                if (call.method == "open") {
                    result.success(openLegalDocument(call.arguments as? String))
                } else {
                    result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vn.travelconnect.app/files")
            .setMethodCallHandler { call, result ->
                if (call.method == "save") {
                    val fileName = call.argument<String>("fileName")
                    val bytes = call.argument<ByteArray>("bytes")
                    val mimeType = call.argument<String>("mimeType")
                    if (fileName == null || bytes == null || mimeType == null) {
                        result.error("bad_args", null, null)
                    } else {
                        openSaveDialog(PendingSave(fileName, bytes, result), mimeType)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun openSaveDialog(save: PendingSave, mimeType: String) {
        if (pendingSave != null) {
            save.result.error("busy", null, null)
            return
        }
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = mimeType
            putExtra(Intent.EXTRA_TITLE, save.fileName)
        }
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, SAVE_REQUEST)
            pendingSave = save
        } catch (_: ActivityNotFoundException) {
            save.result.error("no_app", null, null)
        } catch (_: SecurityException) {
            save.result.error("no_app", null, null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != SAVE_REQUEST) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        // Hệ thống dựng lại Activity khi hộp thoại đang mở thì không còn lượt chờ: bỏ qua.
        val save = pendingSave ?: return
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pendingSave = null
            save.result.success(null)
            return
        }
        thread {
            val savedName = writeDocument(uri, save)
            runOnUiThread {
                pendingSave = null
                if (savedName != null) save.result.success(savedName) else save.result.error("write_failed", null, null)
            }
        }
    }

    /** Ghi xong trả tên thật của tệp; lỗi thì xoá tệp dở nếu được và trả null. */
    private fun writeDocument(uri: Uri, save: PendingSave): String? {
        var opened = false
        return try {
            // "wt": ghi đè tệp cũ dài hơn thì không còn phần đuôi thừa.
            val stream = contentResolver.openOutputStream(uri, "wt") ?: throw IOException()
            opened = true
            stream.use { it.write(save.bytes) }
            displayName(uri) ?: save.fileName
        } catch (_: Exception) {
            if (opened) {
                try {
                    DocumentsContract.deleteDocument(contentResolver, uri)
                } catch (_: Exception) {
                }
            }
            null
        }
    }

    private fun displayName(uri: Uri): String? = try {
        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
            if (it.moveToFirst()) it.getString(0) else null
        }
    } catch (_: Exception) {
        null
    }

    private fun openLegalDocument(url: String?): Boolean {
        val uri = url?.let { Uri.parse(it) } ?: return false
        if (uri.scheme != "https" || uri.host.isNullOrEmpty() || uri.userInfo != null) {
            return false
        }

        val intent = Intent(Intent.ACTION_VIEW, uri).apply {
            addCategory(Intent.CATEGORY_BROWSABLE)
            putExtras(Bundle().apply { putBinder("android.support.customtabs.extra.SESSION", null) })
            putExtra("android.support.customtabs.extra.TITLE_VISIBILITY", 1)
        }
        return try {
            startActivity(intent)
            true
        } catch (_: ActivityNotFoundException) {
            false
        } catch (_: SecurityException) {
            false
        }
    }

    private companion object {
        const val SAVE_REQUEST = 4101
    }
}

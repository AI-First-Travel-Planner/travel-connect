package vn.travelconnect.app

import android.Manifest
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Bundle
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.io.OutputStream
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    private class PendingSave(val fileName: String, val bytes: ByteArray, val result: MethodChannel.Result)

    /** Lượt lưu đang chờ người dùng chọn nơi hoặc đang ghi; mỗi lúc một lượt. */
    private var pendingSave: PendingSave? = null
    private val videoExport = VideoExportBridge(this)

    private var linksChannel: MethodChannel? = null

    /** Đường dẫn mở app gần nhất mà Dart chưa lấy. Có token xem chuyến: không ghi nhật ký (TASK-195). */
    private var pendingLink: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Dựng lại app, hoặc mở lại từ danh sách gần đây, thì hệ thống đưa lại đường dẫn cũ: bỏ qua.
        val fromHistory = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (savedInstanceState == null && !fromHistory) keepLink(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        keepLink(intent)
    }

    private fun keepLink(intent: Intent) {
        if (intent.action != Intent.ACTION_VIEW) return
        pendingLink = intent.dataString ?: return
        linksChannel?.invokeMethod("arrived", null)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        DebugToolsBridge.attach(flutterEngine, this)
        videoExport.attach(flutterEngine)
        // Dart tự kiểm dạng đường dẫn (lib/core/links/incoming_link_source.dart). Mỗi đường dẫn chỉ trả một lần.
        linksChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vn.travelconnect.app/links").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "take") {
                    val link = pendingLink
                    pendingLink = null
                    result.success(link)
                } else {
                    result.notImplemented()
                }
            }
        }
        // Phiên bản app gửi kèm khi đăng ký máy nhận đẩy (TASK-153); có ở mọi flavor.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vn.travelconnect.app/app_info")
            .setMethodCallHandler { call, result ->
                if (call.method == "versionName") {
                    @Suppress("DEPRECATION")
                    val info = packageManager.getPackageInfo(packageName, 0)
                    result.success(info.versionName)
                } else {
                    result.notImplemented()
                }
            }
        // Chỉ đọc quyền; hộp xin quyền do image_picker mở khi chụp (TASK-177).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vn.travelconnect.app/camera_permission")
            .setMethodCallHandler { call, result ->
                if (call.method == "isGranted") {
                    result.success(checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED)
                } else {
                    result.notImplemented()
                }
            }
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

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        DebugToolsBridge.detach(flutterEngine)
        videoExport.detach()
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        if (videoExport.onPermissionResult(requestCode)) return
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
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
            val stream = openForWrite(uri)
            opened = true
            stream.use { it.write(save.bytes) }
            query(uri, OpenableColumns.DISPLAY_NAME) ?: save.fileName
        } catch (_: Exception) {
            // Chưa ghi gì thì chỉ xoá tệp rỗng hệ thống vừa tạo, không đụng tệp cũ người dùng chọn ghi đè.
            if (opened || query(uri, OpenableColumns.SIZE) == "0") {
                try {
                    DocumentsContract.deleteDocument(contentResolver, uri)
                } catch (_: Exception) {
                }
            }
            null
        }
    }

    /**
     * "wt" để ghi đè tệp cũ dài hơn không còn phần đuôi thừa. Nơi lưu không nhận "wt" thì chỉ dùng "w"
     * cho tệp đang rỗng, vì "w" có thể giữ lại phần đuôi của tệp cũ và làm hỏng PDF.
     */
    private fun openForWrite(uri: Uri): OutputStream {
        val truncating = try {
            contentResolver.openOutputStream(uri, "wt")
        } catch (_: Exception) {
            null
        }
        if (truncating != null) return truncating
        if (query(uri, OpenableColumns.SIZE) != "0") throw IOException()
        return contentResolver.openOutputStream(uri, "w") ?: throw IOException()
    }

    private fun query(uri: Uri, column: String): String? = try {
        contentResolver.query(uri, arrayOf(column), null, null, null)?.use {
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

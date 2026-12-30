package vn.travelconnect.app

import android.Manifest
import android.app.Activity
import android.content.ContentValues
import android.content.pm.PackageManager
import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaFormat
import android.media.MediaMuxer
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.view.WindowManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Ghép các khung hình của phim nhìn lại (RD-15, TASK-044) thành MP4 trên máy rồi lưu vào Thư viện ảnh.
 * Mã hoá chạy ở một luồng riêng. Không ghi log đường dẫn hay tên tệp. Phía Dart: `lib/core/video/video_exporter.dart`.
 */
class VideoExportBridge(private val activity: Activity) : MethodChannel.MethodCallHandler {
    private val worker: ExecutorService = Executors.newSingleThreadExecutor()
    private var encoder: Mp4Encoder? = null
    private var pendingPermission: MethodChannel.Result? = null
    private var channel: MethodChannel? = null

    fun attach(engine: FlutterEngine) {
        channel = MethodChannel(engine.dartExecutor.binaryMessenger, "vn.travelconnect.app/video")
            .also { it.setMethodCallHandler(this) }
    }

    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
        worker.execute(::discard)
        worker.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "canSave" -> result.success(canSave())
            "requestSavePermission" -> requestSavePermission(result)
            "start" -> run(result) {
                discard()
                keepScreenOn(true)
                encoder = Mp4Encoder(
                    File(folder().apply { mkdirs() }, "encoding.mp4"),
                    call.argument<Int>("width")!!,
                    call.argument<Int>("height")!!,
                    call.argument<Int>("fps")!!,
                )
                null
            }
            "addFrame" -> run(result) {
                (encoder ?: throw IOException()).add(call.arguments as ByteArray)
                null
            }
            "finish" -> run(result) {
                val done = encoder ?: throw IOException()
                val fileName = call.arguments as String
                done.finish()
                encoder = null
                val file = File(folder(), fileName)
                if (!done.file.renameTo(file)) throw IOException()
                saveToGallery(file)
                keepScreenOn(false)
                file.path
            }
            "cancel" -> run(result) {
                discard()
                null
            }
            else -> result.notImplemented()
        }
    }

    private fun run(result: MethodChannel.Result, work: () -> Any?) {
        worker.execute {
            // Bộ mã hoá từng hãng ném nhiều kiểu lỗi khác nhau; phía Dart chỉ cần biết là hỏng.
            val outcome = runCatching(work)
            if (outcome.isFailure) discard()
            activity.runOnUiThread {
                outcome.fold({ result.success(it) }, { result.error("video_failed", null, null) })
            }
        }
    }

    private fun folder() = File(activity.cacheDir, "recap")

    /** Dừng lượt đang dở và xoá mọi tệp tạm, kể cả tệp sót của lượt trước. */
    private fun discard() {
        encoder?.release()
        encoder = null
        folder().deleteRecursively()
        keepScreenOn(false)
    }

    /** Màn hình tự tắt thì Flutter và bản đồ ngừng vẽ, lượt dựng đứng lại. */
    private fun keepScreenOn(on: Boolean) = activity.runOnUiThread {
        val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        if (on) activity.window.addFlags(flag) else activity.window.clearFlags(flag)
    }

    // ---- Quyền: chỉ Android 8, 9 cần; từ Android 10 app ghi tệp của mình vào MediaStore không cần quyền ----

    private fun canSave() = Build.VERSION.SDK_INT > Build.VERSION_CODES.P ||
        activity.checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) == PackageManager.PERMISSION_GRANTED

    private fun requestSavePermission(result: MethodChannel.Result) {
        if (canSave()) {
            result.success(true)
        } else if (pendingPermission != null) {
            result.error("busy", null, null)
        } else {
            pendingPermission = result
            activity.requestPermissions(arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE), PERMISSION_REQUEST)
        }
    }

    /** Trả `true` khi kết quả thuộc về lượt xin của lớp này. */
    fun onPermissionResult(requestCode: Int): Boolean {
        if (requestCode != PERMISSION_REQUEST) return false
        pendingPermission?.success(canSave())
        pendingPermission = null
        return true
    }

    // ---- Lưu ----

    private fun saveToGallery(file: File) {
        if (Build.VERSION.SDK_INT > Build.VERSION_CODES.P) saveToMediaStore(file) else saveToMovies(file)
    }

    private fun saveToMediaStore(file: File) {
        val resolver = activity.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Video.Media.DISPLAY_NAME, file.name)
            put(MediaStore.Video.Media.MIME_TYPE, MIME_MP4)
            put(MediaStore.Video.Media.RELATIVE_PATH, Environment.DIRECTORY_MOVIES)
            put(MediaStore.Video.Media.IS_PENDING, 1)
        }
        val videos = MediaStore.Video.Media.EXTERNAL_CONTENT_URI
        // Hệ thống tự thêm hậu tố khi trùng tên nhưng chỉ tới một số lần: hết thì lưu kèm thời điểm.
        val uri = runCatching { resolver.insert(videos, values) }.getOrNull() ?: run {
            values.put(
                MediaStore.Video.Media.DISPLAY_NAME,
                "${file.nameWithoutExtension}-${System.currentTimeMillis()}.${file.extension}",
            )
            resolver.insert(videos, values) ?: throw IOException()
        }
        try {
            (resolver.openOutputStream(uri) ?: throw IOException()).use { out ->
                file.inputStream().use { it.copyTo(out) }
            }
            resolver.update(uri, ContentValues().apply { put(MediaStore.Video.Media.IS_PENDING, 0) }, null, null)
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
    }

    private fun saveToMovies(file: File) {
        @Suppress("DEPRECATION")
        val movies = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_MOVIES)
        movies.mkdirs()
        val target = generateSequence(0) { it + 1 }
            .map { n -> File(movies, if (n == 0) file.name else "${file.nameWithoutExtension} ($n).${file.extension}") }
            .first { !it.exists() }
        try {
            file.copyTo(target)
        } catch (e: IOException) {
            target.delete()
            throw e
        }
        MediaScannerConnection.scanFile(activity, arrayOf(target.path), arrayOf(MIME_MP4), null)
    }

    private companion object {
        const val PERMISSION_REQUEST = 4102
        const val MIME_MP4 = "video/mp4"
    }
}

/** H.264 trong MP4, nhận từng khung RGBA. Mốc thời gian tính theo số khung nên độ dài video không phụ thuộc tốc độ dựng. */
private class Mp4Encoder(val file: File, private val width: Int, private val height: Int, private val fps: Int) {
    private val codec = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_VIDEO_AVC)
    private val muxer: MediaMuxer
    private val info = MediaCodec.BufferInfo()
    private val row = ByteArray(width)
    private var track = -1
    private var frames = 0L
    private var released = false

    init {
        val format = MediaFormat.createVideoFormat(MediaFormat.MIMETYPE_VIDEO_AVC, width, height).apply {
            setInteger(MediaFormat.KEY_COLOR_FORMAT, MediaCodecInfo.CodecCapabilities.COLOR_FormatYUV420Flexible)
            setInteger(MediaFormat.KEY_BIT_RATE, BIT_RATE)
            setInteger(MediaFormat.KEY_FRAME_RATE, fps)
            setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 1)
            setInteger(MediaFormat.KEY_COLOR_STANDARD, MediaFormat.COLOR_STANDARD_BT709)
            setInteger(MediaFormat.KEY_COLOR_RANGE, MediaFormat.COLOR_RANGE_LIMITED)
            setInteger(MediaFormat.KEY_COLOR_TRANSFER, MediaFormat.COLOR_TRANSFER_SDR_VIDEO)
        }
        try {
            codec.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
            codec.start()
            muxer = MediaMuxer(file.path, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
        } catch (e: Exception) {
            codec.release()
            throw e
        }
    }

    fun add(rgba: ByteArray) {
        require(rgba.size == width * height * 4)
        val index = nextInput()
        fill(index, rgba)
        codec.queueInputBuffer(index, 0, width * height * 3 / 2, timeOf(frames), 0)
        frames++
        drain(untilEnd = false)
    }

    fun finish() {
        codec.queueInputBuffer(nextInput(), 0, 0, timeOf(frames), MediaCodec.BUFFER_FLAG_END_OF_STREAM)
        drain(untilEnd = true)
        muxer.stop()
        release()
    }

    fun release() {
        if (released) return
        released = true
        runCatching { codec.stop() }
        runCatching { codec.release() }
        runCatching { muxer.release() }
    }

    private fun timeOf(frame: Long) = frame * 1_000_000 / fps

    private fun nextInput(): Int {
        val deadline = System.nanoTime() + STALL_NANOS
        while (System.nanoTime() < deadline) {
            val index = codec.dequeueInputBuffer(WAIT_MICROS)
            if (index >= 0) return index
            drain(untilEnd = false)
        }
        throw IOException()
    }

    private fun drain(untilEnd: Boolean) {
        val deadline = System.nanoTime() + STALL_NANOS
        while (true) {
            val index = codec.dequeueOutputBuffer(info, if (untilEnd) WAIT_MICROS else 0)
            if (index == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                track = muxer.addTrack(codec.outputFormat)
                muxer.start()
            } else if (index >= 0) {
                val config = info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG != 0
                if (!config && info.size > 0) muxer.writeSampleData(track, codec.getOutputBuffer(index)!!, info)
                codec.releaseOutputBuffer(index, false)
                if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) return
            } else if (!untilEnd) {
                return
            } else if (System.nanoTime() > deadline) {
                throw IOException()
            }
        }
    }

    /** RGBA sang YUV 4:2:0, hệ số BT.709 dải hẹp. Mỗi ô màu lấy điểm ảnh góc trên bên trái của ô 2×2. */
    private fun fill(index: Int, rgba: ByteArray) {
        val planes = codec.getInputImage(index)!!.planes
        val luma = planes[0]
        for (y in 0 until height) {
            var p = y * width * 4
            for (x in 0 until width) {
                val r = rgba[p].toInt() and 0xff
                val g = rgba[p + 1].toInt() and 0xff
                val b = rgba[p + 2].toInt() and 0xff
                row[x] = (((47 * r + 157 * g + 16 * b + 128) shr 8) + 16).toByte()
                p += 4
            }
            luma.buffer.position(y * luma.rowStride)
            luma.buffer.put(row)
        }
        val u = planes[1]
        val v = planes[2]
        for (y in 0 until height / 2) {
            var p = y * 2 * width * 4
            for (x in 0 until width / 2) {
                val r = rgba[p].toInt() and 0xff
                val g = rgba[p + 1].toInt() and 0xff
                val b = rgba[p + 2].toInt() and 0xff
                u.buffer.put(y * u.rowStride + x * u.pixelStride, (((-26 * r - 87 * g + 112 * b + 128) shr 8) + 128).toByte())
                v.buffer.put(y * v.rowStride + x * v.pixelStride, (((112 * r - 102 * g - 10 * b + 128) shr 8) + 128).toByte())
                p += 8
            }
        }
    }

    private companion object {
        const val BIT_RATE = 6_000_000
        const val WAIT_MICROS = 10_000L
        const val STALL_NANOS = 5_000_000_000L
    }
}

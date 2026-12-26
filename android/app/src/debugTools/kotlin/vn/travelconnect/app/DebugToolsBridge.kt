package vn.travelconnect.app

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Cầu nối của màn log lắc máy, chỉ có ở bản dev và staging; prod dùng bản rỗng ở `src/noDebugTools`.
 *
 * Kênh `shake` gửi mẫu gia tốc thô `[x, y, z, epochMs]`, ngưỡng tính ở Dart (`ShakeDetector`). Cảm biến chỉ chạy khi
 * Dart đang nghe, Dart huỷ khi app rời màn hình. Không cần xin quyền.
 */
object DebugToolsBridge {
    private var attached: FlutterEngine? = null
    private var shake: EventChannel? = null
    private var device: MethodChannel? = null

    fun attach(engine: FlutterEngine, context: Context) {
        attached = engine
        val messenger = engine.dartExecutor.binaryMessenger
        val appContext = context.applicationContext
        shake = EventChannel(messenger, "vn.travelconnect.app/debug_tools/shake").apply {
            setStreamHandler(AccelerometerStream(appContext))
        }
        device = MethodChannel(messenger, "vn.travelconnect.app/debug_tools/device").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "info" -> result.success(
                        mapOf(
                            "model" to "${Build.MANUFACTURER} ${Build.MODEL}",
                            "osVersion" to
                                "Android ${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})",
                            "appVersion" to appVersion(appContext),
                        ),
                    )

                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun appVersion(context: Context): String {
        val info = context.packageManager.getPackageInfo(context.packageName, 0)
        val code = if (Build.VERSION.SDK_INT >= 28) info.longVersionCode else @Suppress("DEPRECATION") info.versionCode.toLong()
        return "${info.versionName}+$code"
    }

    /** Activity cũ dọn muộn thì bỏ qua, không gỡ kênh của activity mới. */
    fun detach(engine: FlutterEngine) {
        if (attached !== engine) return
        attached = null
        shake?.setStreamHandler(null)
        device?.setMethodCallHandler(null)
        shake = null
        device = null
    }
}

private class AccelerometerStream(context: Context) :
    EventChannel.StreamHandler, SensorEventListener {
    private val manager = context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
    private var sink: EventChannel.EventSink? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        val sensor = manager?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
        if (sensor == null) {
            // Dart bỏ qua lỗi này; vẫn mở được bằng cách giữ góc trên bên phải.
            events.error("UNAVAILABLE", "No accelerometer", null)
            return
        }
        sink = events
        manager.registerListener(this, sensor, SensorManager.SENSOR_DELAY_UI)
    }

    override fun onCancel(arguments: Any?) {
        manager?.unregisterListener(this)
        sink = null
    }

    override fun onSensorChanged(event: SensorEvent) {
        sink?.success(
            listOf(
                event.values[0].toDouble(),
                event.values[1].toDouble(),
                event.values[2].toDouble(),
                System.currentTimeMillis().toDouble(),
            ),
        )
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
}

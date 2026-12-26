package vn.travelconnect.app

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine

/** Bản rỗng cho prod, cùng tên lớp với `src/debugTools` để `MainActivity` biên dịch được ở mọi flavor. */
object DebugToolsBridge {
    @Suppress("UNUSED_PARAMETER")
    fun attach(engine: FlutterEngine, context: Context) = Unit

    @Suppress("UNUSED_PARAMETER")
    fun detach(engine: FlutterEngine) = Unit
}

# OkHttp 4.10 đi kèm SDK Vietmap tham chiếu các thư viện TLS tuỳ chọn mà app không dùng.
# Thiếu ba dòng này R8 báo "Missing classes" và bản release không build được (TASK-031).
-dontwarn org.bouncycastle.jsse.**
-dontwarn org.conscrypt.**
-dontwarn org.openjsse.**

# SDK Vietmap ghi URL tải ô kèm khoá bản đồ (`apikey=`) qua Log.v/Log.d. Bỏ hai hàm này khỏi bản release
# để khoá không ra logcat. Chỉ có tác dụng khi R8 chạy bước tối ưu; K2 (b) của TASK-031 là phép thử.
-assumenosideeffects class android.util.Log {
    public static int v(...);
    public static int d(...);
}

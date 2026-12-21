import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Bộ khởi tạo Firebase; test thay bằng bản giả.
typedef FirebaseInitializer = Future<void> Function();

/// Seam duy nhất import `firebase_core` (rule 03 luật 4).
///
/// Android đọc cấu hình từ `google-services.json` qua plugin Gradle, nên không cần `FirebaseOptions` ở đây.
/// Trả `false` thay vì ném lỗi khi thiếu cấu hình: app vẫn chạy, đăng nhập Firebase báo "chưa cấu hình"
/// qua seam dự phòng. Chỉ ghi loại lỗi, không ghi nội dung (rule 04: không log token, email, vị trí).
Future<bool> initFirebase({FirebaseInitializer? initializer}) async {
  try {
    await (initializer ?? _initializeDefaultApp)();
    return true;
  } catch (error) {
    debugPrint('Firebase chưa khởi tạo được (${error.runtimeType}).');
    return false;
  }
}

Future<void> _initializeDefaultApp() async {
  await Firebase.initializeApp();
}

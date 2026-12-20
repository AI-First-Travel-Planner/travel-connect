# 2026-12-20 — Plugin Gradle google-services

- Ghi nhận: Sang chốt "thêm plugin google-services vào gradle" → thêm plugin, treo hard rule #5 (no-new-deps), theo `00-authority` §C.
- Câu chốt nguyên văn: "thêm plugin google-services vào gradle".
- Làm:
  - `android/settings.gradle.kts`: khai báo `com.google.gms.google-services` `4.6.0` `apply false`.
  - `android/app/build.gradle.kts`: áp plugin chỉ khi `android/app/google-services.json` tồn tại (file không commit, `android/.gitignore`), để build ở CI và máy khác không lỗi.
  - `.claude/rules/02-tech-stack.md`: thêm dòng bảng "Dependency đã duyệt" (version, Apache-2.0, bảo trì Google).
- Cùng ngày, Sang chốt thêm cả ba gói (chọn "Cả ba: Auth + Google + Crashlytics") → `pubspec.yaml` ghim đúng version: `firebase_core` 5.3.0 · `firebase_auth` 7.2.0 · `google_sign_in` 7.2.0 · `firebase_crashlytics` 6.2.0; `firebase_core` là phụ thuộc bắt buộc, thêm dòng ở rule 02. Treo hard rule #5, theo `00-authority` §C.
- Câu chốt tiếp: "9. Khởi tạo Firebase trong main.dart" → `lib/core/firebase/firebase_bootstrap.dart` (seam duy nhất import `firebase_core`, rule 03 luật 4; lỗi thì trả `false`, không chặn app) + `lib/main.dart` gọi `initFirebase()` trước `bootstrap`. `main_dev.dart` (dữ liệu giả) không khởi tạo Firebase. Test: `test/core/firebase/firebase_bootstrap_test.dart` (đỏ trước, xanh sau).
- Còn lại: chưa viết mã dùng các gói (khởi tạo Firebase, đăng nhập Google, Crashlytics); chờ task riêng (đăng nhập Google chờ ADR-E06, Crashlytics theo ADR-E09). Crashlytics cần thêm plugin Gradle `com.google.firebase.crashlytics` và khai Data safety trước khi phát hành. Chưa có SHA cho app prod (chờ Play App Signing).
- Người làm: Sang.

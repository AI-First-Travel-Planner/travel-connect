# 05-commands.md — Lệnh chuẩn afp-app

> Đúng với `.github/workflows/`. Agent dùng **đúng** các lệnh dưới đây; lệnh chưa có ⇒ hỏi, không tự đoán.
> Phiên bản Flutter ghim ở `.fvmrc`. `gradlew` cần `JAVA_HOME` trỏ JDK 17 trở lên.

| Việc | Lệnh |
|---|---|
| Cài đặt | `flutter pub get --enforce-lockfile` |
| Chạy trên máy thật / giả lập | Đăng nhập luôn qua Firebase + backend staging (Sang chốt 21/12): `flutter run --flavor staging --dart-define-from-file=config/staging.json` · chuyến đi đọc fixture: `flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/staging.json` |
| Test toàn bộ | `flutter test --coverage && bash scripts/ci/check-coverage.sh` |
| Test một feature (vòng sửa nhanh) | `flutter test test/features/<feature>` |
| Test gọi backend staging thật | `flutter test test/staging --dart-define-from-file=config/staging.json` (không truyền URL thì tự bỏ qua) |
| Lint · phân tích tĩnh | `flutter analyze` |
| Build debug | `flutter build apk --flavor dev --debug` |
| Kiểm manifest và phụ thuộc cấm | `bash scripts/ci/check-android.sh devDebug` (sau khi build) |
| Build release AAB | `flutter build appbundle --flavor prod --release --obfuscate --split-debug-info=build/symbols` |
| Chụp ảnh màn hình máy thật | `adb exec-out screencap -p > screen.png` |
| Va chạm file giữa task | `bash .claude/skills/_shared/task-collision.sh <NHOM_VIEC> [TASK-NNN]` |

# 05-commands.md — Lệnh chuẩn afp-app

> Đúng với `.github/workflows/`. Agent dùng **đúng** các lệnh dưới đây; lệnh chưa có ⇒ hỏi, không tự đoán.
> Phiên bản Flutter ghim ở `.fvmrc`. `gradlew` cần `JAVA_HOME` trỏ JDK 17 trở lên.

| Việc | Lệnh |
|---|---|
| Cài đặt | `flutter pub get --enforce-lockfile` |
| Chạy trên máy thật / giả lập | Bản dữ liệu giả: `flutter run --flavor dev -t lib/main_dev.dart` (Sang chốt 20/12, TASK-002) · bản thật: `flutter run --flavor dev` · `flutter run --flavor staging` |
| Test toàn bộ | `flutter test --coverage && bash scripts/ci/check-coverage.sh` |
| Test một feature (vòng sửa nhanh) | `flutter test test/features/<feature>` |
| Lint · phân tích tĩnh | `flutter analyze` |
| Build debug | `flutter build apk --flavor dev --debug` |
| Kiểm manifest và phụ thuộc cấm | `bash scripts/ci/check-android.sh devDebug` (sau khi build) |
| Build release AAB | `flutter build appbundle --flavor prod --release --obfuscate --split-debug-info=build/symbols` |
| Chụp ảnh màn hình máy thật | `adb exec-out screencap -p > screen.png` |
| Va chạm file giữa task | `bash .claude/skills/_shared/task-collision.sh <NHOM_VIEC> [TASK-NNN]` |

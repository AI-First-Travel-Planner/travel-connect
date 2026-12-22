# DEPLOYS — afp-app

> Ghi **trong lượt deploy** (ledger-first). Production cần gõ `CONFIRM PROD` (skill `deploy`).

| Ngày giờ | Môi trường | Version / SHA | Task / Bug | Người | Rollback về | Kết quả |
|---|---|---|---|---|---|---|
| 2026-12-20 22:00 | staging (Firebase App Distribution) | 1.0.0+2 · 0eeca24 + thay đổi chưa commit (nối backend staging, Firebase) | — | | APK staging+1 (versionCode 1, khoá debug) | Build xong, ký khoá staging (SHA-1 2d30f59a…, khớp Firebase). Chờ tải lên App Distribution |
| 2026-12-22 09:42 | staging (APK cài tay) | 1.0.0+3 · 8a8c977 (main sau #30) | TASK-016, TASK-014, TASK-027 | Sang | APK staging 1.0.0+2 (0eeca24) | Build xong, ký `staging.jks` qua `key.properties`. Chờ Sang chạy SP-09, SP-10, SP-12 trên máy thật |
| 2026-12-22 14:29 | staging (Firebase App Distribution) | 1.0.0+4 · f690b3b (main sau #33), working tree sạch | TASK-020, TASK-025, logo Google (#32) | Sang | APK staging 1.0.0+3 (8a8c977) | Build xong: `flutter build apk --flavor staging --release --build-number=4 --dart-define-from-file=config/staging.json`; ký `staging.jks` (SHA-1 2d30f59a…, khớp Firebase); `check-android.sh stagingRelease` đạt; analyze sạch, test 648 đạt, 13 bỏ qua. APK lưu ở `build/deploys/app-staging-1.0.0+4-f690b3b.apk` (máy build). Chưa tải lên App Distribution: máy build chưa `firebase login` |

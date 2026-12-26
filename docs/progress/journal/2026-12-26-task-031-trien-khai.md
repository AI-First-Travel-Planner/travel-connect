# 2026-12-26 · TASK-031 triển khai (Vietmap)

- Cỡ L (thêm package, manifest, Gradle/R8). Phiếu ghim `travel-spec` `fc917de`, `/task-review` PASS lần 2.
- Ghi nhận: Sang chốt "Làm trước, K2 sau" → làm FR-T031-2 đến FR-T031-6 khi chưa có máy Android thật, treo thứ tự bước ở FR-T031-1. K2 và AC-22 (logcat bản release không có `apikey=`) phải chạy trên máy thật trước khi merge; không có máy thì PR giữ ở nháp.
- Nhánh `app/feat/task-031-vietmap` từ `origin/main`. Worktree `tc-task-031` (nhánh `app/feat/task-031`, Mapbox, chưa push) là bản cũ, không dùng.
- Probe: kiểu bản đồ trả 401/403 coi là `unavailable` (đúng chữ phiếu: chỉ ô 401/403 mới là `keyRejected`). Chưa gặp thực tế; ghi lại nếu K2 cho thấy khác.

## Đã làm
- `test(TASK-031)` đỏ (`1c1a307`): TC-01, 16, 17, 46–54. `feat`: pubspec ghim `vietmap_flutter_gl` 4.1.3 (lock đúng phiếu, chỉ thêm 14 gói), manifest gỡ ba quyền, `proguard-rules.pro`, CD staging nhận `VIETMAP_TILE_KEY`, `.gitignore`, rule 02, 05, `docs/tech-stack-deps.md`, seam `lib/core/map/`, ba chuỗi ARB.
- Lệch có chủ ý nhỏ: ghim dùng `AppColors.surface` làm viền và `AppColors.onPrimary` làm màu số (test `no_hardcoded_style_test` cấm `Colors.`). Giữ cặp tương phản theo palette sáng và tối.

## K1 (làm trên máy dev, không có khoá)
- `flutter build apk --flavor dev --debug`: xong. `check-android.sh devDebug`: đạt.
- `flutter build apk --flavor staging --release --dart-define-from-file=config/staging.json` (101,6 MB, R8 chạy với ba luật `-dontwarn`): xong. `check-android.sh stagingRelease`: đạt.
- Manifest gộp stagingRelease, đọc cả thẻ nhiều dòng: `INTERNET`, `ACCESS_NETWORK_STATE`, `vn.travelconnect.app.staging.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`; `uses-feature` `glEsVersion 0x00020000` required, `android.hardware.wifi` required=false. Cần ghi cho Data safety.

## Chưa làm, phải có máy thật trước khi merge
- K2 (a)–(g), AC-22 (logcat bản release không có `apikey=`): luật `-assumenosideeffects` chỉ có hiệu lực nếu R8 tối ưu; chưa biết.
- K3 dung lượng (arm64 trước và sau): chưa đo. Bản staging release gộp mọi ABI là 101,6 MB, không so được với số của bản thử.
- `ensureVisible` hiện chỉ canh camera tới điểm, chưa bù vùng bị che; `isVisible` đổi toạ độ SDK (điểm ảnh) sang dp bằng `devicePixelRatio`. Cả hai chưa kiểm trên máy thật.

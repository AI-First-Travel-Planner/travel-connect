# TASK-178 — xin quyền xem ảnh, lưới ảnh trong app (RD-36)

- Cỡ L (package, `AndroidManifest.xml`, quyền máy, Data safety), spec ghim `b3bde0d`. Nhánh tạo từ `app/feat/task-177`; PR #259 merge trong lúc làm nên đã gộp lại `main`.
- Làm: ghim `photo_manager` 3.13.0 (Apache-2.0), chỉ import ở `lib/core/media/photo_library.dart`; tấm giải thích, lưới ảnh `photo_grid_sheet.dart`; lõi thêm `uploadFile` nhận tệp đã chọn; `check-android.sh` gộp dòng trước khi quét, cho ba quyền ảnh, bắt buộc `maxSdkVersion="32"`.
- Dọn cache qua `PhotoCache`: ai đang đọc ảnh nhỏ, lấy đường dẫn hay làm sạch thì giữ, người cuối thả mới dọn. Lệnh dọn của plugin xoá cả tệp đang chép dở nên không được chạy khi còn lượt khác đọc.
- Ghi nhận: Sang chốt 30/12/2026 "Chấp nhận, ghi vết" việc `photo_manager` ghi mã ảnh, có thể kèm đường dẫn, ra logcat bằng `Log.e` khi đọc ảnh nhỏ lỗi (`PhotoManager.kt:110`), kể cả bản release. Luật bị treo: phiếu §6 mục 4 cho riêng log này. Không sửa `proguard-rules.pro` vì luật R8 sẽ bỏ log lỗi của mọi thư viện. Mã của app không log.
- Kiểm: `flutter test` cho `test/features/profile`, `me_screen`, `settings_screen`, `test/core/{media,shared/media,l10n,di}`, `test/android`: 560 ca đạt; `flutter analyze` sạch.
- TC-T178-15: build APK dev debug đạt, Glide 4.16.0 và `exifinterface` 1.4.2 không đụng SDK bản đồ (A1); `check-android.sh devDebug` đạt. Ca âm đỏ đúng tên: `READ_MEDIA_VIDEO` nhiều dòng, `READ_EXTERNAL_STORAGE` nhiều dòng thiếu `maxSdkVersion`, `uses-permission-sdk-m`. Trên `5828439e`: build AAB prod release (`--obfuscate`) đạt, R8 không lỗi, 80,8 MB; `check-android.sh prodRelease` đạt. Build lần đầu hỏng do chạy `flutter test` cùng lúc trong một worktree (sinh lại `GeneratedPluginRegistrant` có `integration_test`).
- Đóng task, trên `8d9350ae` (đã gộp `main` `a6d9bd82`, `specs/` `d6605b7`): cùng các test trên 565 ca đạt, `flutter analyze` sạch, APK dev debug và `check-android.sh devDebug` đạt, dashboard `--check` mã 0. `android/`, `pubspec` không đổi từ bản release đã build.
- Review: lượt một REQUEST CHANGES (dọn cache, regex, log plugin, thiếu ca mất quyền khi màn khác đè). Lượt hai trên `5828439e`: phần mã đạt, thành APPROVE khi đủ câu chốt về log, bằng chứng kiểm và sửa journal; không cần review lại nếu không đổi mã.
- Còn lại: chạm ảnh đúng lúc lệnh dọn đang chạy trên Android 10 có thể báo "Ảnh này không dùng được ở đây", chọn lại là được. Chưa chạy SP-42 trên máy thật. Coverage chưa đo, `CI` đang tắt.

## Thử tay

- Ghi nhận: Sang báo 30/12/2026 "SP-42 đạt rồi" (các bước ở `TEST_PLAN.md`). SP-42 yêu cầu thử trên Android 8, 10, 13 và 14 trở lên; máy, phiên bản Android và bản app đã dùng chưa ghi lại.
- B-40 (khai quyền ảnh trên Play Console) vẫn mở, không phụ thuộc SP-42.

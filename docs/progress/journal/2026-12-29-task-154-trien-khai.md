# TASK-154 — bấm thông báo đẩy mở RD-05

- Ghi nhận: Sang chốt làm TASK-153 và TASK-154 trong một phiên → mỗi phiếu commit và journal riêng, treo hard rule #4. Nguyên văn: "/implement-task RD-05, 39 Thông báo đẩy notification/devices (PUT, DELETE) TASK-153, 154".
- Review lần một: CHANGES REQUESTED — RD-05 đang mở không tải lại khi bấm thông báo mới. Sửa: bấm thì tải lại hộp; thêm kiểm số lần tải (đỏ trước, xanh sau).
- Làm: nhận lần bấm (app ở nền hoặc đã tắt) qua seam FCM, gọi `markRead` rồi mở RD-05 trong tối đa 1 giây; chưa đăng nhập hoặc đang đóng phiên thì bỏ; không chồng thêm RD-05 do chính lần bấm mở.
- Test (sau cả bản sửa TASK-153): `test/core/shared/{push_device,community}`, `test/core/{di,l10n,debug_log}`, `test/android`, `test/app`, `test/features/{notifications,share,auth,trips,trip_create}`, `test/notifications_screen_test.dart` và 10 file test gốc dựng app; không còn ca đỏ.
- `flutter analyze`: sạch · `flutter build apk --flavor dev --debug` (thêm `--android-project-arg kotlin.incremental=false`): đạt · `check-android.sh devDebug`, `dashboard --check`: thoát 0.
- Chưa làm: TC-T154-8 (máy thật Android 13+, bấm thông báo từ staging).
- Sau khi gộp TASK-150: review CHANGES REQUESTED — bấm thông báo rồi quay lại, chuông giữ số cũ (trái AC-T150-3, chỉ gọi lại khi RD-05 mở từ chuông). Sửa ở `app.dart`: RD-05 do lần bấm mở đóng lại thì `refresh()` số chưa đọc, trừ khi phiên đang đóng; test đỏ trước (95ee73de). Test lại: `test/app` 122, thông báo + đẩy + `features/trip_create` 538, 7 file test gốc 58 ca đạt; analyze sạch.
- 30/12: SP-27 đạt trên máy thật (Sang báo), xem `2026-12-30-task-152-trien-khai.md`. TC-T154-8 còn bước kiểm trạng thái đã đọc bằng `GET /notification/notifications` chưa có kết quả riêng.

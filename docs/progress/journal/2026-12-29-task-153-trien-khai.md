# TASK-153 — đăng ký máy nhận đẩy

- Ghi nhận: Sang chốt làm TASK-153 và TASK-154 trong một phiên → mỗi phiếu commit và journal riêng, treo hard rule #4. Nguyên văn: "/implement-task RD-05, 39 Thông báo đẩy notification/devices (PUT, DELETE) TASK-153, 154".
- Làm: `PUT`/`DELETE /notification/devices/{deviceId}` theo vòng đời phiên, xin `POST_NOTIFICATIONS` ở RD-05e, ghim `firebase_messaging` 17.2.0 và `flutter_secure_storage` 11.2.0.
- Quyền mới đo trên manifest gộp: `POST_NOTIFICATIONS`, `WAKE_LOCK`, `c2dm.permission.RECEIVE`.
- Quyết định: giữ `getToken`/`onTokenRefresh` (đã deprecated) vì contract nhận `fcmToken`; API mới trả Firebase Installation ID, đổi là đổi contract. Cần báo Backend.
- Test: `test/app`, `test/core/{di,l10n,debug_log,shared}`, `test/features/{trips,trip_create,profile,map,itinerary,explore_map,auth,notifications}`, `test/android`, `test/notifications_screen_test.dart` và 8 file test gốc dựng app. Máy hết bộ nhớ giữa chừng, 4 file dang dở chạy lại 107/107; không còn ca đỏ.
- `flutter analyze`: sạch · `flutter build apk --flavor dev --debug` (thêm `--android-project-arg kotlin.incremental=false`, pub cache ổ C, dự án ổ D): đạt · `check-android.sh devDebug`, `dashboard --check`: thoát 0.
- Review lần một: CHANGES REQUESTED — `PUT` treo quá 5 giây lúc đăng xuất rồi đăng nhập lại thì `DELETE` cũ gỡ máy của phiên mới. Sửa: phiên mới tăng mã phiên, `PUT` đợi `DELETE` đã gửi; thêm 2 ca tái hiện (đỏ trước, xanh sau).
- Chưa làm: TC-T153-11 (staging, cần `STAGING_ID_TOKEN`), TC-T153-12 (máy thật Android 13+), khai Data safety trước track Play đầu tiên.
- Gộp `main` (có TASK-113, TASK-150) để gỡ xung đột PR #227: `app.dart`, `sign_out_test.dart` giữ cả hai bên, không đổi giá trị test; checklist, `data.mjs` cập nhật theo trạng thái sau gộp. Test phần gộp: `test/app` 121, thông báo + đẩy + `features/trip_create` 538, 7 file test gốc 58, `core/{di,l10n}` + `android` 38 ca, đạt; analyze, build debug, `check-android.sh`, `dashboard --check` đạt.
- 30/12: SP-27 đạt trên máy thật (Sang báo), xem `2026-12-30-task-152-trien-khai.md`. TC-T153-12 còn bước gửi lặp và gỡ app rồi gửi chưa có kết quả riêng; TC-T153-11 vẫn cần token.

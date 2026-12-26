# TASK-086 · RD-56 Bản đồ chuyến đi đọc staging (26/12/2026)

- Ghi nhận: Sang chốt "màn nào thể hiện bản đồ, code trước sau đó mới build" → làm TASK-086 (cỡ M theo phiếu, test đỏ trước theo §10), treo luật #4 (thêm một task ngoài TASK-031 ở phiên này). Nhánh `app/feat/task-086` chồng lên nhánh TASK-031 (PR #114); spec ghim `f7945f2`.
- Làm: feature `lib/features/map/` (domain, DTO riêng, mapper ghép theo `activityId`/`legId`, repository nối hai endpoint, controller tự tải lại đúng một lần khi lệch phiên bản, màn `TripMapScreen`, tấm dưới `TripMapSheet`); lối vào ở `DayPlanView._openMap`; gắn `RemoteTripMapRepository` ở `data_overrides.dart` cho cả hai bản.
- Test: `test/features/map/{trip_map_data_test,trip_map_screen_test}.dart` (51 ca), `test/staging/trip_map_staging_test.dart` (TC-29, tự bỏ qua khi thiếu biến). Bản giả và mẫu dữ liệu nằm ở `test/support/`, không có bản giả trong `lib/`.
- Quyết định: ngày mở sẵn theo `initialActivityId` rồi `initialDate`, vắng thì ngày đầu có nơi; "Tất cả" đếm `k/n` trên mọi ngày; trạng thái lỗi cao 380dp để nút "Thử lại" nằm trong tấm.
- Handoff Backend: `docs/progress/cr-drafts/HANDOFF-backend-ban-do-chuyen-di.md` (chờ Sang duyệt).
- Chưa kiểm được (cần máy thật): chụp RD-56, 56b, 56d đặt cạnh export; logo Vietmap và nút ghi công không bị tấm dưới che; `ensureVisible` bù vùng bị che; SP-05 với staging; TC-29 có token.
- Sửa test sau `fcd13d0`, không đổi giá trị kỳ vọng: chạm tab ngày qua `_tapDay` (cuộn hàng ngày trước khi chạm), nhóm "lối vào từ RD-63" dựng màn 2400×2400 như test RD-63 khác, mẫu dữ liệu gom đoạn vào `_segment`, gỡ một import thừa.
- Kiểm (26/12): `flutter analyze` sạch · `flutter test --coverage` 2110 đạt, 38 bỏ qua; `check-coverage.sh` toàn hệ 93,6%, tạo chuyến đi 96,5%, hồ sơ và xoá tài khoản 93,3%; `trip_map_mapper.dart` 100% · `flutter build apk --flavor dev --debug` đạt · `check-android.sh devDebug` đạt · `flutter gen-l10n` không đổi file sinh.

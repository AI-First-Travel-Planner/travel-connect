# 2026-12-29 — TASK-161: tab đầu Khám phá theo chuyến đang đi, nút "Bật vị trí"

- Làm theo phiếu PASS, bản ghim `specs/` `6afc6d6` (từ chối hẳn vẫn hiện tấm giải thích, snackbar có nút "Mở Cài đặt"): cổng `DayDestinationLookup` ở `core`, `nearbyTargetProvider`, bảng tin `for_you` kèm `destinationId`, bỏ chuỗi "Đà Nẵng".
- Cách hiểu phiếu: dòng "Đang xem bài ở…" cuộn cùng danh sách, vẫn hiện khi thành phố hết bài. Quyền chưa đọc xong thì chưa hiện dòng và nút.
- Lỗi tìm thấy khi test: máy 360×640, chữ 130% thì thanh đáy che nút "Bật vị trí" ở trạng thái không có chuyến. Đã chừa đáy, ca TC-T161-9.
- Type B theo phiếu §11 A2b: `explore_screen_test.dart` đổi "Đà Nẵng" thành "Hội An" của chuyến giả; thứ tự bài giữ nguyên vì bảng tin giả của thành phố trả đúng các bài đó.
- Kiểm: `flutter analyze` sạch; test phần thay đổi 822 ca đạt (`test/features/explore`, `test/features/itinerary`, `test/core/shared/community`, `test/core/shared/trip_list`, `test/core/di`, `test/app`, `test/trip_create_widget_test.dart`). Build APK dev debug và `check-android.sh devDebug` đạt.
- Review lượt một: APPROVE (`0272756..eceaa38`), 5 góp ý nhỏ. Đã làm ba: không mở tấm khi đã sang màn khác, thêm ca đóng tấm lúc chờ quyền, thêm ca bảng tin thành phố lỗi 5xx và mất mạng; `test/features/explore` chạy lại 53 ca đạt. Hai góp ý để nguyên: tấm thứ hai kẹt khi hộp quyền còn treo (hộp quyền che màn), thẻ J26 còn ở cột có phiếu (mô tả đã ghi chờ B-29).
- Review lượt hai: APPROVE (`eceaa38..91cd65a`), một góp ý về test: ca đóng tấm nay hoàn tất quyền lúc tấm còn trượt xuống, bỏ riêng `isCurrent` thì ca đỏ. Sau đó chỉ đổi test này; `test/features/explore` 53 ca đạt, build APK dev debug và `check-android.sh devDebug` chạy lại đạt.
- Cả bộ trước khi mở PR (CI đang tắt, rule 05), trên `a5e4c03`: 3.077 ca đạt, 62 ca bỏ qua, không ca nào đỏ; coverage toàn hệ 93,7%, tạo chuyến đi 96,5%, hồ sơ và xoá tài khoản 94,8%.
- Chưa chạy: TC-T161-10 (cần `STAGING_ID_TOKEN`), thử tay SP-30 trên máy thật.
- Bản này chưa lên production một mình (§11 A6): người đã cho vị trí mà không có chuyến đang đi còn thấy "Tính năng này sẽ có ở bản sau." tới TASK-162.

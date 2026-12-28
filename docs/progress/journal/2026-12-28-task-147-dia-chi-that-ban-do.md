# 2026-12-28 · TASK-147 · RD-56 địa chỉ thật của nơi

- Việc: dòng địa chỉ ở thẻ tấm dưới và thẻ nổi trên ghim đọc `Place.address` của lịch trình, thay cho tên điểm đến (TASK-143 ghi là tạm). Thiếu thì "Địa chỉ: chưa xác định" (dùng lại khoá `placeDetailAddressUnknown`, không thêm chuỗi, không sửa l10n).
- Cỡ M, phiếu PASS theo người chấm độc lập (ba lượt, TASK-147 sửa chữ sau lượt ba); Sang duyệt 28/12 Q1: được sửa hai test cũ kỳ vọng "Đà Nẵng" (`trip_map_screen_test.dart` thẻ tấm dưới và TASK-143 TC-06). Không sửa test nào khác.
- Quyết định khi làm: `tripMapCalloutAddress` (hai phần đầu địa chỉ, bỏ phần rỗng) là hàm công khai trong `trip_map_sheet.dart` để test thuần; bỏ tham số `city` của `TripMapStopPager`, `_StopCard`; `_firstTwoParts` ở màn bị thay. Thanh trên vẫn ghi tên điểm đến.
- Nơi không có toạ độ vẫn ghi "Không định vị được trên bản đồ", kể cả khi dữ liệu có địa chỉ (đúng page spec).
- TDD: viết test trước, cất mã `lib/` và chạy thấy đỏ (biên dịch lỗi vì `TripMapStop.address` chưa có), rồi mới viết mã. Lần chạy đỏ đầu bị lẫn do sửa mã giữa lúc chạy, nên chạy lại bản sạch.
- build_runner: `--build-filter` xoá 46 file sinh mã ngoài phạm vi; đã `git checkout` lại, chỉ giữ `trip_map_dto.freezed.dart` và `.g.dart`.
- Chưa kiểm được staging có trả `address` thật chưa (TC-T147-9 chỉ chạy khi có token và `STAGING_TRIP_ID`); phiếu §11 Q3.
- Review lần 1: APPROVE (2 MINOR, vài NIT; đã sửa: kiểm chiều cao một dòng ở TC-T147-8, thêm `tripMapCardAddress` để hai thẻ cùng quy tắc địa chỉ rỗng, bỏ nhánh chết ở test).
- Kiểm (trên commit đầu, trước các sửa review): `flutter analyze` không có vấn đề; `flutter test --coverage -j 3` +2636, bỏ qua 51, exit 0; coverage toàn hệ 93,4%, tạo chuyến đi 96,5%, hồ sơ và xoá tài khoản 93,3%; `flutter build apk --flavor dev --debug` và `check-android.sh devDebug` đạt. Sau sửa review: `flutter test test/features/map test/core/map` +135 đạt; `flutter analyze` phần map và test không có vấn đề. Chưa chạy lại toàn bộ test và build sau sửa review (chỉ đổi test, journal và thêm một hàm thuần ở `trip_map_sheet.dart`).

# 2026-12-30 — TASK-030: RD-58 xem chặng di chuyển, dữ liệu thật

- Làm theo phiếu bản 28/12 (travel-spec PR #195, `1c62f24`, `/task-review` PASS), cỡ M. Chạm phần chặng ở cột trái RD-63 của lịch đã lưu mở tấm "Di chuyển": hai mốc, báo trễ, ba ô số, dòng ước tính, phương tiện. Đọc từ `Day.legs[]` đã tải, không gọi thêm API.
- PR #195 ghi mã đã viết trước khi review phiếu, nhưng không tìm thấy mã, journal `2026-12-28-task-030-xem-chang.md`, B-31 hay mục F của handoff ở nhánh, stash, commit treo hoặc thư mục nào trên máy. Viết lại từ đầu theo phiếu; thêm B-31 và mục F.
- Ngoài mục 12 của phiếu: sửa thêm `timeline_row.dart`, vì từ 29/12 (`5c64019f`) phần vẽ chặng chuyển từ `day_plan_view.dart` sang file này. Tổng 12 file viết tay, vẫn cỡ M.
- Từ 29/12 quán gợi ý chen giữa hai nơi; số ở dòng sau quán là app ước tính từ quán ("~"), máy chủ không có chặng cho cặp đó, phiếu chưa nói tới. Ghi nhận: **Sang chốt** "Không chạm được (Recommended)" cho dòng này. Không treo luật nào. Giá: chặng có quán chen giữa chưa xem được chi tiết.
- Phiếu §11 A4 (dòng "Phương tiện" chỉ xem, chạm thẳng vào chặng) làm đúng phiếu; page RD-58 chưa sửa theo.
- Dashboard: gỡ J28 (TASK-163 đã vào `main`), gắn màn cho ba route mới của staging. Staging đã có route và field ảnh đại diện, contract ở `community-api` v0.2 (chưa ghim ở repo này): sửa B-22.
- Kiểm: `flutter analyze` sạch; `flutter test test/features/{itinerary,itinerary_options,trips,map,shared_trip} test/core/l10n test/app_itinerary_source_test.dart` 1020 ca đạt, không chạy cả bộ, chưa đo coverage (rule 05). `flutter build apk --flavor dev --debug` đạt (thêm `-P kotlin.incremental=false`), `check-android.sh devDebug` mã 0, `dashboard/build.mjs --check` mã 0.
- Còn lại: TC-30 chưa chạy, token staging đã hết hạn và chưa có `STAGING_TRIP_ID`; chưa thử trên máy thật.
- Review lượt một: APPROVE (`259b37b3..8091dc04`), năm góp ý nhỏ, đã sửa hết: ba ô số xếp dọc khi chữ hệ thống lớn hơn 110% (số tiền hàng triệu từng gãy giữa chữ số), thêm test vùng chạm khi nội dung thấp, mốc đi theo `fromActivityId`, nút chặng cho trình đọc màn hình. Bỏ từng ràng buộc thì đúng ca tương ứng đỏ.

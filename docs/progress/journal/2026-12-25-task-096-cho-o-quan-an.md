# 2026-12-25 · TASK-096 — RD-63 chỗ ở từng đêm và quán ăn gợi ý

- Việc: đọc `days[].diningOptions[]`, `lodgingOptions[]` của lịch đã lưu; thêm mục "Ăn uống trong ngày", dòng "Đêm" và hai tấm chỉ xem. Kiểu và mapper ở `core/shared/stay_choices` để TASK-097 dùng lại.
- Contract đã lên v0.13: `rank` đếm lại theo từng bữa nên có thể trùng. App xếp theo `rank`, trùng thì giữ thứ tự máy chủ gửi; chưa chia theo bữa (§1 ngoài phạm vi).
- Nhiều quán mang `isUsedForCost` thì nằm chung một thẻ, chạm chỗ nào cũng mở tấm.
- Còn thiếu: khoảng cách của quán ăn (B-18).
- Ghi nhận: Sang chốt 25/12 "Đổi theo TASK-096": test TC-08 của TASK-052 (`day_plan_artboard_test.dart`) đòi không có dòng "Đêm", nay đòi có một dòng ghi "Chỗ ở: chưa xác định"; vẫn kiểm không có "Mọi người hay đến", "Khách sạn trung tâm". Treo hard rule #3 cho đúng dòng này; tệp nằm ngoài §12.
- Kiểm 25/12 (chiều), sau khi sửa TC-08: `day_plan_artboard_test.dart` 13/13 xanh; `flutter analyze` sạch; test toàn bộ 140 tệp, 1.666 đạt, 0 đỏ, 29 bỏ qua (đều ở `test/staging`, chưa truyền URL). Chạy thành ba phần rồi gộp lcov vì máy thiếu RAM.
- Coverage: toàn hệ 94,0%, tạo chuyến đi 96,3%, hồ sơ và xoá tài khoản 93,7%. Build dev debug sạch, `check-android.sh devDebug` đạt.
- Chưa thử tay trên staging (SP-16, cần chuyến từ hai ngày).

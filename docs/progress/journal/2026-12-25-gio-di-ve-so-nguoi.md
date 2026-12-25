# 2026-12-25 · Phiếu "Giờ đi và về" và tấm hỏi số người (TASK-099, 100)

Việc: viết phiếu cho hai phần của RD-31 mà PR #89 để lại (spec, chưa code).

## Quyết định
Ghi nhận: Sang chốt 25/12/2026, không treo luật nào.
1. "Tách hai phiếu": 099 dòng "Giờ đi và về", 100 tấm hỏi số người RD-31m. 100 làm sau vì cùng sửa `trip_info_screen.dart`.
2. "Hai cột cuộn": bảng chọn giờ giống bản chạy thử và RD-57, nấc 5 phút; phần cuộn giờ của RD-57 chuyển lên `lib/core` dùng chung.
3. "Báo lỗi, giữ giờ": đổi thành chuyến trong ngày làm giờ về không sau giờ đi thì dòng báo "Đi trong ngày thì giờ về phải sau giờ đi.", nút lưu và lên lịch không bấm được tới khi sửa; không tự xoá giờ.
4. Ghi nhận: Sang duyệt hai phiếu 25/12/2026 ("duyệt, commit spec và mở PR cho cả hai repo"), gồm: ba test Type B của 099 (một ở `trip_patch_builder_test.dart`, hai ở `trip_info_create_remote_test.dart`), A1–A4 của 099, A1–A3 của 100.

## Căn cứ
- `trip-api.md` v0.2 đã có `departureTime`, `returnTime`, `travelerCount`. Không cần đổi contract.
- `travel-backend` `209f5b1` và Swagger staging: nhận và trả hai giờ, kiểm định dạng, không kiểm giờ về trước giờ đi. AI dùng hai giờ để cắt khung ngày đầu và ngày cuối.

## Task-review
- Lần 1 (25/12): cả hai NEEDS-FIX. Đã sửa: 100 thiếu một test cũ sẽ đỏ (`test/trip_create_widget_test.dart`) và ca chuyến trong phiên; 099 ghi 48dp cho cả dòng trong cột cuộn (đang cao 44dp), chưa tách nút lưu mờ với nút lưu ẩn, thiếu câu hỏi CQ-TR-04.
- Lần 2 (25/12): 099 PASS; 100 NEEDS-FIX vì danh sách test cũ sót ba test ở `home_compose_to_trip_test.dart`. Đã sửa.
- Lần 3 (25/12): soát các chỗ sửa sau lần 2 (tự soát, không chấm độc lập lần nữa), 100 PASS.

## Còn mở
- CQ-TR-04, CQ-TR-06 của `trip-api.md`.
- App còn chặn khi AI đang lên lịch chuyến khác, trái AC-AI-16.5 (Sang chốt 23/12): cần phiếu riêng.

## Triển khai TASK-099 (25/12, nhánh `app/feat/task-099`)
- Dòng và tấm "Giờ đi và về" ở RD-31 (`trip_time_sheet.dart`); bảng chọn giờ tách ra `lib/core/widgets/time_wheel_dialog.dart`, RD-57 dùng lại, test RD-57 không sửa.
- Luật giờ ngược nằm ở `trip_draft_mapper.dart` (`hasReversedTimes`), màn và tấm dùng chung.
- Ba test Type B sửa đúng bảng §10 của phiếu, không sửa giá trị nào khác.
- Kiểm: `flutter test --coverage` 1.692 xanh, 29 bỏ qua (chạy hai nửa rồi gộp coverage): toàn hệ 94,1%, luồng tạo chuyến 96,4%. `flutter analyze` sạch. `flutter build apk --flavor dev --debug` và `check-android.sh devDebug` đạt.
- Review: APPROVE, bốn góp ý nhỏ. Đã làm cả bốn: test nửa đêm của RD-57, test quay lại ở chuyến trên máy chủ, siết test gửi `null`, sửa một chú thích. Chạy lại ba tệp test đổi: 53 xanh.
- Chưa thử trên máy thật hoặc giả lập, chưa gọi backend staging bằng app.

## Triển khai TASK-100 (25/12, nhánh `app/feat/task-100`)
- Tấm hỏi RD-31m và tấm "Số người" dùng chung `trip_people_sheet.dart`; khung tấm có thêm chỗ cho nút phụ.
- Kiểm AI đang bận dời lên trước câu hỏi, dùng chung cho chuyến mới và chuyến trên máy chủ (A1). "Bỏ qua" chỉ nhớ trong lần mở màn (A2).
- Test cũ chỉ thêm bước "Bỏ qua" theo danh sách §10, không sửa giá trị kỳ vọng nào.
- Kiểm: `flutter test --coverage` 1.728 xanh, 29 bỏ qua (chạy hai nửa rồi gộp coverage): toàn hệ 94,1%, luồng tạo chuyến 96,5%. `flutter analyze` sạch. `flutter build apk --flavor dev --debug` và `check-android.sh devDebug` đạt.
- Review: APPROVE, bốn góp ý nhỏ. Đã làm ba: chặn mở tấm khi đang gửi, test mở lại chuyến thì hỏi lại, test "Thử lại" ở chuyến trên máy chủ. Không làm: kiểm lại AI đang bận sau khi tấm đóng, vì §6 của phiếu chốt thứ tự kiểm. Soát lại phần sửa: APPROVE.
- Chưa thử trên máy thật hoặc giả lập, chưa gọi backend staging bằng app.

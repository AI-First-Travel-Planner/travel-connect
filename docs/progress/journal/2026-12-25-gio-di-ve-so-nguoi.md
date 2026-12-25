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

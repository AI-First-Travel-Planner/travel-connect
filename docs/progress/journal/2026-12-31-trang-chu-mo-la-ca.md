# 2026-12-31 · "Lên lịch với AI" ở Trang chủ mở trò chuyện La Cà

- Yêu cầu: "ở màn trang chủ, chỗ lên lịch với AI hiện tại đang nối màn sai".
- Ghi nhận: Sang chốt "Trò chuyện La Cà, RD-28" → nút "Lên lịch với AI" ở RD-01 gửi câu kể vào RD-28, thôi mở RD-31. Thay câu chốt 24/12 "Mở Thông tin chuyến" (TASK-084 Q1). Treo #1 (theo `00-authority` §A: AC ghi ở đây, không phiếu) và #3 cho đúng các ca kiểm đích RD-31 của nút này, liệt kê ở mục Test.
- Đã nêu với Sang trước khi chốt: La Cà mới trả lời và gợi ý nơi, chưa tạo được chuyến từ trò chuyện. Tạo chuyến vẫn qua RD-31 (nút giữa thanh dưới, Chuyến đi của tôi).
- Staging 31/12 (`/v3/api-docs`): vẫn chưa có `from-narrative` (B-14); có `POST /assistant/messages`.

## AC

1. WHEN ô kể có chữ và người dùng bấm "Lên lịch với AI" THE SYSTEM SHALL mở RD-28 hỏi chung và gửi ngay một câu gồm câu kể rồi tới số ngày, số người, ngân sách đã chọn; không tạo chuyến, không tạo lượt lên lịch.
2. WHEN chưa chọn mục nào trong ba nút THE SYSTEM SHALL gửi đúng câu kể, không thêm chữ.
3. WHEN máy chủ nhận câu THE SYSTEM SHALL xoá trống ô kể và ba lựa chọn ở Trang chủ.
4. IF gửi không được THEN THE SYSTEM SHALL giữ câu trong ô nhập của RD-28 để sửa hoặc Thử lại, và giữ nguyên câu kể, ba lựa chọn ở Trang chủ.
5. WHEN bấm liên tiếp THE SYSTEM SHALL chỉ mở một RD-28, gửi một câu.
6. WHILE ô kể trống THE SYSTEM SHALL giữ nút mờ (không đổi, AC-AI-16.1).

## Test

- Mới: `test/features/trip_create/home_ask_la_ca_test.dart`, 8 ca. Trước khi sửa mã: 7 đỏ, 1 xanh (ca nút La Cà nổi).
- `home_compose_to_trip_test.dart`: bỏ các ca kiểm đích RD-31 của nút (TC-02 đến TC-06, "Một mình", TC-14, TC-21, câu báo khi có snackbar khác). Các ca tạo chuyến mở thẳng RD-31 với cùng nháp; bỏ phần kiểm ô kể trống hay còn chữ, vì ô kể không còn nối với việc tạo chuyến.
- `test/widget_test.dart`: "Gõ câu thì bật nút lên lịch" đổi đích từ RD-31 sang RD-28.
- Kiểm: `flutter test` `test/features/trip_create`, `test/features/assistant`, `widget_test`, `trip_create_widget_test`, `itinerary_flow_test`: 541 xanh; sau khi dọn import và hàm test thừa chạy lại ba file đã sửa: 35 xanh. `flutter analyze` sạch. Dashboard `--check` mã 0. Chưa đo coverage, chưa thử với staging hay máy thật.
- Ghi nhận: Sang chốt "merge 324 luon" → merge PR #324 khi chưa chạy test toàn bộ, chưa đo coverage, chưa review; treo đoạn tạm của rule 05 cho PR này.

## Bổ sung: câu gửi có lời nhờ lên lịch

- TASK-210 (PR #321) vào `main` cùng ngày: ở cuộc hỏi chung La Cà gom đủ thông tin thì app mở RD-31 điền sẵn. Contract `assistant-api.md` §3.8: chỉ gom khi người dùng nhờ lên lịch, mà câu từ Trang chủ chưa có lời nhờ đó.
- Ghi nhận: Sang chốt "Sửa câu gửi và vẫn làm thanh" → câu gửi từ Trang chủ thành "Lên lịch Đà Lạt, thích cà phê, 3 ngày, 2 người"; thanh Tạo chuyến ở RD-28 có phiếu riêng. Treo #3 cho giá trị câu gửi trong `home_ask_la_ca_test.dart`, #4 cho hai việc một phiên.
- AC 1, 2 đổi: WHEN gửi từ Trang chủ THE SYSTEM SHALL đặt "Lên lịch" trước câu kể; IF câu kể đã có "lên lịch" THEN THE SYSTEM SHALL không thêm lần nữa.
- Test: đỏ 4 ca trước khi sửa mã.
- Chưa thử với staging: chưa biết La Cà thật có vào việc gom thông tin với câu này không.

## Để lại

- Page spec RD-01, RD-28 ở travel-spec còn ghi đích RD-31, cần PR riêng bên đó.
- `TripDraft.fromPrompt` và `TripInfoScreen.initialDraft` không còn nơi gọi trong `lib/`, giữ lại vì chưa chốt cách từ trò chuyện sang tạo chuyến.

# TASK-194 · Bộ lọc, khung ảnh ở RD-50 (31/12/2026)

- Ghi nhận: Sang chốt "đồng ý, chạy test toàn bộ cho #334 rồi làm TASK-194" → làm TASK-194 cùng phiên với TASK-193, treo luật #4 (`00-authority` §C). Nhánh xếp trên #334.
- Xong: 14 bộ lọc trong bốn nhóm, bốn mẫu khung, dựng ảnh trên máy từng ảnh một rồi mới tải; bản xem trước và bản tải cùng gọi `paintPhotoLook`.
- Ảnh có khung in chữ chờ tới khi bài có nơi mới dựng; đổi nơi hoặc ngày thì dựng, tải lại ngay, chỉ với ảnh có khung đó.
- Ảnh nhỏ chỉ áp màu bộ lọc, không vẽ khung. Ghi nhận: Sang chốt "lam luon Biểu tượng trên nút bộ lọc" → "Gốc" và bốn bộ lọc Du lịch có biểu tượng như bản vẽ, nút khác chỉ có chữ.
- Test: một ca trong `test(TASK-194)` dàn cảnh thiếu (ảnh kia đã tải xong nên màn ghi "2/2"); sửa phần dàn cảnh, giữ nguyên giá trị kỳ vọng.
- Ngoài §12: `my_checkin_actions_test.dart` (khung lúc sửa bài), `checkin_form_controller_test.dart` (chặn đăng trùng), `integration_test/media_upload_test.dart` (thêm hàm để biên dịch).
- Sửa sau review, test đỏ trước: gửi bài mất trả lời rồi đổi nơi, ngày, bộ lọc thì mọi ảnh có mã mới và có thể đăng trùng; nay báo "Bài có thể đã được đăng" một lần, bấm lần nữa mới gửi. Nhớ riêng từng lần gửi, nên hai lần liền mất trả lời vẫn hỏi; máy chủ báo không còn ảnh thì không hỏi nhầm.
- Thời gian dựng ảnh 2.048 px (§8): chưa đo trên máy thật, hình các khung cũng chưa xem trên máy; Sang tự thử cùng SP-58. Ghi nhận: Sang chốt "push #343 xong thì merge #334 trước rồi #343", "cứ merge #343 đi, t tự đo trên máy thật sau" → merge khi chưa có số đo này.
- Cỡ chữ, góc bo của khung lấy từ token: góc ô ngày 8 thay vì 6, góc nền chữ 16 thay vì 18, lệch bản vẽ 2 px để đúng luật design system.

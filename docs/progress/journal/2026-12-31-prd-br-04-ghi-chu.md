# 31/12/2026 · PRD: BR-04 giữ tin nhắn riêng, ghi chú, khoản chi khi người viết xoá tài khoản

- Ghi nhận: Sang chốt "giữ ghi chú, bỏ tên người viết, ghi vào #209 đi" rồi "có, mở PR thêm ngoại lệ vào BR-04" → sửa BR-04 ở PRD Mục 7. Không treo luật nào.
- Lý do: ghi chú là thông tin chung của cả nhóm. Contract nháp `trip-manage.md` §3.3 và bảng lưu trữ đã ghi như vậy từ trước, chỉ PRD chưa có.
- Chuyến bị xoá theo tài khoản (không có Người sửa để giao) thì ghi chú, khoản chi mất cùng chuyến. Ảnh tải thẳng vào Kỷ niệm vẫn xoá theo BR-04.
- Backend: đã ghi ở travel-backend #209.
- Ghi nhận: Sang chốt "có, thêm khoản chi vào BR-04 trong #364" → thêm khoản chi vào cùng ngoại lệ. Staging đã chạy như vậy (`expense-api.md` v0.1 §3.2: `createdBy = null`), nên Backend không phải đổi gì.
- Ghi nhận: Sang chốt "duyệt, tạo issue và sửa BR-04, B-45 đi" → "tin trong nhóm" thành "tin nhắn riêng và tin trong nhóm". CQ-E21 đã chốt 17/12 và `chat-api.md` §3.5 đã ký như vậy, chỉ PRD chưa ghi: chữ còn ở phía người kia, bỏ người gửi; ảnh trong tin thì xoá; cả hai cùng xoá tài khoản thì mất cả cuộc.
- Chỉ sửa tài liệu, không chạy test app.

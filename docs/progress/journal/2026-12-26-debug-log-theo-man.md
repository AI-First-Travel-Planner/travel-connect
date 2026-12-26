# 2026-12-26 · Màn log chỉ hiện log của màn đang xem

- Việc: lắc máy ở màn nào thì thấy log của màn đó, không lẫn log của cả app.

## Ghi nhận

- Sang chốt 26/12: "màn chứ sao lại tất cả" → màn log mở ra mặc định lọc theo màn đang xem; vẫn chuyển được sang "Cả app".
- Luật bị treo: hard rule #1 theo `00-authority` §A (AC ở file này thay phiếu FRS). Không nới §D, #5, #8.

## AC (EARS, viết trước khi code)

1. WHEN mở màn log, THE SYSTEM SHALL chỉ hiện các mục phát sinh khi màn đang xem ở trên cùng; số đếm trên tiêu đề và các nút lọc tính theo phạm vi đó.
2. WHEN bấm "Cả app", THE SYSTEM SHALL hiện mọi mục; bấm "Màn này" thì quay lại.
3. WHILE tấm trượt, hộp thoại hoặc chính màn log đang mở, THE SYSTEM SHALL tính mục mới cho màn bên dưới.
4. THE SYSTEM SHALL gắn lượt gọi backend với màn lúc gửi đi, kể cả khi phản hồi về sau khi đã sang màn khác.
5. WHEN quay lại màn trước, THE SYSTEM SHALL hiện lại log của đúng màn đó; mở mới một màn cùng loại thì tính riêng.
6. WHEN màn đang xem chưa có mục nào, THE SYSTEM SHALL nói rõ và chỉ cách xem cả app.

## Kết quả

- Review lần 1: REQUEST CHANGES. Giới thiệu, đăng nhập và Trang chủ dùng chung route gốc nên bị tính là một màn. Đã sửa: đổi màn gốc thì cấp mã mới, có test. Đã thêm test mở log bằng bộ công cụ thật.
- Phiên hết hạn đưa về đăng nhập: lỗi 401 thuộc màn trước đó, bấm "Cả app" để xem.
- Để ngỏ (thấp): mục log tạo sau khi lấy xong token. Rời màn đúng lúc token đang làm mới thì lượt gọi có thể tính cho màn kế tiếp.
- Ghi nhận: Sang chốt 26/12 "ok merge rồi deploy staging +14 luôn".
- Ghi nhận: Sang chốt 27/12 "merge luôn rồi deploy +14" → merge và phát khi chưa chạy xong toàn bộ test. Đã chạy: 97 test màn log và app (xanh), 322 ca đầu của toàn bộ test (xanh, bị dừng vì máy quá tải), phân tích tĩnh sạch, review APPROVE.

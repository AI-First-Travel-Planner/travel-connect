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

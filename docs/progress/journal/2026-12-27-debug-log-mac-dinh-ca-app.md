# 2026-12-27 · Màn log mở ra mặc định "Cả app"

- Việc: lắc máy ở bản +14 chỉ thấy vài dòng (account/me, hồ sơ). Lượt gọi chạy ở màn trước, hoặc dữ liệu đã nạp sẵn nên màn này không gọi lại, đều bị lọc mất.

## Ghi nhận

- Sang chốt 27/12: "Mặc định Cả app đi" → mở màn log thì hiện mọi mục; nút "Màn này" vẫn còn để lọc. Đổi lại quyết định 26/12 "mặc định lọc theo màn" (`2026-12-26-debug-log-theo-man.md`) vì có dữ kiện mới: bản +14 hiện gần như trống khi lắc.
- Luật bị treo: hard rule #1 theo `00-authority` §A (AC ở file này). Không nới §D, #5, #8.

## AC (EARS, viết trước khi code)

1. WHEN mở màn log, THE SYSTEM SHALL hiện mọi mục (Cả app); số đếm trên tiêu đề và các nút lọc tính theo phạm vi đó.
2. WHEN bấm "Màn này", THE SYSTEM SHALL chỉ hiện mục của màn đang xem; bấm "Cả app" thì quay lại.
3. WHEN đang ở "Màn này" mà màn chưa có mục nào, THE SYSTEM SHALL nói rõ và chỉ cách xem cả app.
4. Giữ nguyên các AC 3–5 của journal 26/12 (gắn màn lúc gửi, tấm trượt tính cho màn dưới).

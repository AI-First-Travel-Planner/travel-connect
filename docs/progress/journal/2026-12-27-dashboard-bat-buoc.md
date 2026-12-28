# 27/12/2026 · Mọi việc phải lên dashboard nối API

Ghi nhận: Sang chốt "thống nhất lại tất cả các task hay việc gì làm thì phải cập nhật lên dashboard theo dõi nối api" → thêm rule 13, đồng bộ dữ liệu hiện có. Không treo luật nào.

## AC (EARS)

1. Khi sinh dashboard, trang "Phiếu và bug" hiện mọi phiếu trong `specs/` và mọi bug, kèm trạng thái đã vào main, đang làm hoặc mới có phiếu, lấy từ git.
2. Khi có phiếu hoặc blocker đang mở chưa được ghi, hoặc việc đã xong còn nằm trong bảng việc, lệnh `--check` in ra từng chỗ và thoát mã 1.
3. Khi mọi chỗ đã khớp, `--check` thoát mã 0.

## Đã đồng bộ

- Lần kiểm đầu báo 15 chỗ lệch: 10 phiếu chưa ghi, 4 blocker chưa ghi, 1 việc treo sai số phiếu.
- Sửa hoạt động đổi từ TASK-119 sang TASK-120; TASK-119 nay là loại quán ăn ở RD-06, đã vào main.
- Thêm TASK-121 đến 125, kế hoạch 5 màn chưa có phiếu (RD-25, 50, 42, 02, 03), B-24, B-25.
- Bỏ câu hỏi `assistant/quota`: Sang đã chốt 27/12 không hiện số lượt (journal TASK-121).
- `TONG-HOP-NOI-API.md` giữ làm bản chụp cũ, không cập nhật nữa.

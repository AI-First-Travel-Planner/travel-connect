# 2026-12-31 — TASK-221: bản đồ và video ở chuyến được chia sẻ, triển khai (cỡ L)

Ghi nhận: Sang chốt "đã merge PR #367, làm TASK-221 trước đi" → làm trước TASK-222, 223, 224. Không treo luật nào.

- Hai nút Video, Bản đồ ở RD-10 mở RD-15, RD-56 theo lịch đang xem; dữ liệu dựng từ `GET /community/shared-trips/{id}`, không gọi route bản đồ hay lịch của chuyến mình.
- RD-15 có lối vào riêng `SharedRecapScreen`, giữ `RecapScreen.trip` không đổi kiểu vì test của RD-11 đang đọc (ngoài §12).
- RD-56 chọn ngày theo `TripMapDay.key` (ngày tháng, ẩn ngày đi thì số ngày), để không tô sáng mọi tab khi ngày đi bị ẩn.
- Đồng hồ phim chạy theo giờ trong lịch chỉ khi `RecapFilm.clockFollowsSchedule`; phim của chuyến mình giữ như TASK-043.
- Ghi nhận: Sang chốt "Code và PR luôn cho anh khỏi test local, chỉ khi conflict thì mới sửa thôi, còn lại anh test trên staging" → treo phần kiểm trên máy trước PR (test phần thay đổi, `flutter analyze`, build debug) và review trước PR, chỉ cho phiếu này.
- Đã chạy trước khi có lời chốt, chưa gộp `main`: 18 ca RD-56 và 9 ca điều hướng (có đường đi thật từ RD-10, cả bài của mình) xanh; phim RD-15 xanh 12 trên 16 ca, còn TC-T221-21, 26, 27 chưa chạy tới. Chưa chạy: TC-T221-1, 2 (đọc dữ liệu), TC-T221-17 (test cũ), TC-T221-18 (cần token).
- Sau commit đỏ có đổi cách bấm quay lại ở TC-T221-9 (nút theo chữ tiếng Anh không có ở app tiếng Việt), giữ nguyên kỳ vọng.

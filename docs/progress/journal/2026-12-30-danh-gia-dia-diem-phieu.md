# 30/12/2026 — Đánh giá địa điểm ở RD-06: viết phiếu TASK-184, 185

Ghi nhận: Sang chốt bốn điểm khi viết phiếu cho F-60 (FR-KP-60), không treo luật nào.

| Điểm | Sang chọn |
|---|---|
| Điểm ở đầu trang RD-06 | Điểm người dùng app (`review-summary`), bỏ `Place.rating` ở đầu trang |
| Đánh giá của người khác | "Vẽ mockup trước rồi gộp vào chain" |
| "Có trong {n} lịch trình" (RD-06l) | "Viết luôn 2 phiếu trong một chain" |
| Xoá đánh giá | Có Hoàn tác |

- Căn cứ của điểm đầu: `data/places` của travel-backend không có trường `rating`, `PlaceStore` ghi `NULL` khi nạp, nên hiện nơi nào cũng ra "Đánh giá: chưa xác định".
- Chain `CH-184-danh-gia-dia-diem`: TASK-184 chấm sao · TASK-185 lịch trình công khai có ghé nơi này · TASK-186 đánh giá của mọi người, theo mockup `spikes/design/rd-06-danh-gia-moi-nguoi.html`.
- `POST /community/reports` chỉ nhận `account`, `post`, `comment` (`community-api.md` §3.7), chưa báo cáo được riêng một đánh giá. Mockup dùng báo cáo người viết, route đã có.
- Sang duyệt 30/12: "Duyệt hết, commit, mở PR rồi viết TASK-186", gồm hai phiếu, bảng đổi kỳ vọng test cũ ở TASK-184 §11 A1, mockup với nút báo cáo người viết.
- Còn lại: `/task-review` độc lập cho hai phiếu trước khi code; ghim `specs/` và cập nhật dashboard, checklist sau khi PR spec (travel-spec #259) merge, vì `build.mjs --check` cần phiếu có trong `specs/`.

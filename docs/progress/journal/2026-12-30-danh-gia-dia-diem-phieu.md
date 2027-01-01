# 30/12/2026 — Đánh giá địa điểm ở RD-06: viết phiếu TASK-184, 185

Ghi nhận: Sang chốt bốn điểm khi viết phiếu cho F-60 (FR-KP-60), không treo luật nào.

| Điểm | Sang chọn |
|---|---|
| Điểm ở đầu trang RD-06 | Điểm người dùng app (`review-summary`), bỏ `Place.rating` ở đầu trang |
| Đánh giá của người khác | "Vẽ mockup trước rồi gộp vào chain" |
| "Có trong {n} lịch trình" (RD-06l) | "Viết luôn 2 phiếu trong một chain" |
| Xoá đánh giá | Có Hoàn tác |

- Căn cứ của điểm đầu: `data/places` của travel-backend không có trường `rating`, `PlaceStore` ghi `NULL` khi nạp, nên hiện nơi nào cũng ra "Đánh giá: chưa xác định".
- Chain `CH-184-danh-gia-dia-diem`: TASK-184 chấm sao · TASK-185 lịch trình công khai có ghé nơi này · TASK-186 đánh giá của mọi người, theo mockup `spikes/design/rd-06-danh-gia-gg-maps.html`.
- `POST /community/reports` chỉ nhận `account`, `post`, `comment` (`community-api.md` §3.7), chưa báo cáo được riêng một đánh giá. Mockup dùng báo cáo người viết, route đã có.
- Sang duyệt 30/12: "Duyệt hết, commit, mở PR rồi viết TASK-186", gồm hai phiếu, bảng đổi kỳ vọng test cũ ở TASK-184 §11 A1, mockup với nút báo cáo người viết.
- Ghi nhận: Sang chốt "Duyệt TASK-186 theo đề xuất, commit rồi mở PR": đánh giá của mọi người mở ở cả ba bản như bình luận, thêm vào B-21 để chặn trước mọi track Google Play. Không treo luật nào.
- Ghi nhận: Sang yêu cầu "UI vẽ lại theo hướng gg maps", rồi chốt "Chọn phương án A, sửa phiếu rồi mở PR vào main". Có khối tổng điểm, viết và xem tất cả ở màn riêng, thời gian dạng "2 ngày trước". Phương án B (biểu đồ số sao, sắp xếp) không chọn vì cần đổi contract. Mockup trước đó bỏ, còn trong lịch sử git. Không treo luật nào.
- travel-spec #260 merge vào nhánh của #259 nên TASK-186 chưa vào `main`; đưa vào cùng PR sửa phiếu theo phương án A.
- Còn lại: `/task-review` độc lập cho ba phiếu trước khi code; ghim `specs/` và cập nhật dashboard, checklist sau khi PR sửa phiếu ở travel-spec merge, vì `build.mjs --check` cần phiếu có trong `specs/`.

## Sau `/task-review` độc lập

- Ghi nhận: Sang chốt "Đồng ý hai đề xuất, sửa TASK-184 rồi mở PR": lỗi khi gửi, sửa, xoá vẫn báo dù đã đóng màn viết; Hoàn tác xoá vẫn gửi dù đã rời RD-06 (travel-spec #266).
- Ghi nhận: Sang chốt "sửa TASK-185 theo đề xuất rồi mở PR": ẩn, chặn thì đọc lại danh sách lịch trình; tự dựng danh sách trong tấm, tải tiếp khi cuộn (travel-spec #269).
- Căn cứ của quyết định điểm đầu trang nêu lúc đầu là sai: staging có nơi mang điểm nguồn, nạp ngoài git từ 28/12. Hỏi lại, Sang chốt "nếu không có để không có", rồi "để là "Đánh giá: Không có"": chưa ai chấm thì đầu trang RD-06 ghi đúng chữ đó, không lấy điểm nguồn thay vào. Các màn khác thiếu `Place.rating` vẫn ghi "Đánh giá: chưa xác định".
- Luật bị treo: rule 00 §A (đổi giá trị kỳ vọng theo lời Sang) cho nhãn này; sửa PRD AC-KP-60.1. Câu ghi chú ở `community-api.md` §3.11 còn chữ cũ, sửa contract phải qua PR ecosystem.
- Ghi nhận: Sang chốt "Đồng ý hai đề xuất, sửa TASK-186 rồi mở PR": lúc đọc lại thì khối "Đánh giá" trên trang giữ nguyên, người vừa chặn bỏ dòng ngay; màn "Đánh giá" giữ tổng điểm và "Đánh giá của bạn", vòng xoay chỉ ở phần danh sách (travel-spec #272). Không treo luật nào.
- `/task-review` độc lập: TASK-185 PASS ở lượt ba. TASK-184, 186: lượt hai ghi sửa đúng các điểm còn lại thì đủ PASS, đã sửa; nhãn "Không có" và góp ý nhỏ của 184 chưa có người soát lại.
- Tiếp theo: `/implement-task` lần lượt TASK-184, 185, 186. TASK-184 và 186 đúng trần 24 file, phát sinh thêm file thì dừng để tách. Lúc code 185, kiểm `place_review_test.dart` (do 184 tạo) có cần gắn `communityOverrides` không.

# 30/12/2026 — Phiếu check-in RD-50 (TASK-188 → 194)

Sang yêu cầu viết phiếu cho màn check-in RD-50 sau khi staging có đủ route (`community-api.md` v0.3, travel-backend #186). Nguồn: J19, FR-KP-62, `rd-50-check-in.md`.

## Lời chốt
Ghi nhận: Sang chốt 30/12/2026 qua bảng hỏi trong phiên:
1. **Tách bảy phiếu**, chuỗi `CH-188-check-in`: 188 bài check-in ở Khám phá, RD-09, lưu bài; 189 thẻ Check-in ở RD-08, RD-36; 190 chụp, chọn, tải ảnh; 191 chọn nơi; 192 viết, đăng, mở mục Check-in ở menu nút giữa; 193 sửa, xoá, đổi người xem; 194 bộ lọc, khung ảnh. Lý do: gộp thì vượt trần `/task-write` về giờ, file, endpoint và màn.
2. **Xin vị trí chính xác**: thêm quyền `ACCESS_FINE_LOCATION`, sửa ADR-AP-04, khai lại Data safety ở TASK-191. Lý do: mức gần đúng lệch tới vài km, không đủ để xét trong 1 km (R-09.6). Người dùng vẫn chọn được vị trí gần đúng.
3. **Mức "Công khai"** mở ở dev, staging; ẩn ở prod tới khi đủ `community-api.md` §1.3, dùng cờ `SHARE_LEVELS_ENABLED` như TASK-049, 050.

Không treo luật nào.

## Ngoài chuỗi
- Gắn chuyến, ảnh vào Kỷ niệm, tiền vào Chi tiêu (AC-KP-62.5): Backend chưa có, `BLOCKERS.md` B-43.
- Ghim bản đồ, nơi tự gõ tên: API chỉ nhận nơi có trong dữ liệu địa điểm.
- Khung ngắm trong app: Sang chốt 27/12 dùng máy ảnh của điện thoại.
- Nút "Check-in tại đây" ở RD-06, RD-57; tab Bài viết ở Đã lưu: việc riêng sau TASK-192.

## Duyệt phiếu
Ghi nhận: Sang duyệt 31/12/2026, nguyên văn "duyệt, commit rồi mở PR đi cái nào chưa có thì handoff backend". Lời duyệt gồm bảy phiếu và năm điểm đã trình:
1. Đổi kỳ vọng 18 ca test cũ ở 188 (2), 189 (8), 191 (1), 192 (5), 193 (2), giá trị cũ và mới ghi ở §11 từng phiếu (hard rule #3).
2. Người xem mặc định là "Bạn bè", mô tả "Người đang theo dõi bạn xem được".
3. Bỏ khỏi design vì máy chủ chưa hỗ trợ: ghim bản đồ, nơi tự gõ tên, gắn chuyến, "Ghi vào Chi tiêu", Hoàn tác sau khi đăng hoặc xoá.
4. Bỏ khỏi design cho gọn: tìm kiếm gần đây, danh sách đánh số, "Mở rộng", công tắc "Hiện trong bài".
5. Khác hình đã vẽ: ảnh lớn và hai nút thay khung ngắm, icon thay ảnh ở thẻ nơi, khối xác thực, ngày, chi phí, người xem ở RD-09.

TASK-194 làm sau TASK-192, khác bảng tách lúc đầu, vì khung ảnh cần nơi và ngày của bài.

## Handoff Backend
`docs/progress/cr-drafts/HANDOFF-backend-check-in.md`, travel-backend issue #191: gắn chuyến kèm Kỷ niệm, Chi tiêu (cần trước), ảnh của nơi khi gợi ý. Nơi ghim hoặc tự gõ tên và Hoàn tác xoá chỉ có ở design.

Ghi nhận: Sang chốt 31/12/2026, nguyên văn "van handoff backend lam": Backend làm cả hai phần đó. Cần CR bổ sung PRD, `community-api.md` trước khi code. TASK-191, 193 giữ nguyên phạm vi; app thêm hai phần này bằng phiếu mới khi có route. Không treo luật nào.

Ghi nhận: Sang chốt 31/12/2026, nguyên văn "đồng ý cả năm đề xuất, commit rồi mở PR đi", cho CR-025 (travel-spec): nơi tự thêm luôn chưa xác thực; không hỏi loại nơi nên không chấm mặt đồ ăn; không lưu toạ độ ghim, chỉ dùng để biết thành phố; tên tối đa 100 ký tự; bài đã xoá giữ 5 phút để hoàn tác. Còn chờ Bình xem phần contract. Khi ký, `CheckIn.place` có bốn field có thể `null`, TASK-188 và 189 cần đọc được.

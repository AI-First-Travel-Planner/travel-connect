# 2026-12-26 — TASK-033, TASK-107 · Nhập thủ công và ghim vị trí ở RD-18 (viết phiếu, cỡ L)

- Ghi nhận: Sang chốt tách hai phiếu theo màn: TASK-033 nhập thủ công (RD-18g), TASK-107 ghim vị trí (RD-18h).
- Ghi nhận: Sang chốt "cứ làm cái nào chưa có thì handoff cho backend" → viết đủ hai phiếu theo đặc tả RD `itinerary.md` §2.3, phần thiếu ghi vào `cr-drafts/HANDOFF-backend-lich-trinh-rd.md` (H1 → H5).
- Vì sao tách: nối backend thật cần khoảng 26 file, 10–11h (ước tính), vượt trần 24 file và 8h.
- Kiểm staging 26/12: `…/itinerary/activities` chỉ có `PUT`, `placeId` bắt buộc; `GET /trip/destinations` không có toạ độ.
- `lib/core/map/` chưa có mã (nhánh `app/feat/task-031` mới có journal), nên TASK-107 chờ TASK-031.
- Bản 22/12 dựa vào bản giả trong `lib/`: TC-01, 02, 07, 08, 09 thay theo Type B, nguyên văn còn giữ trong phiếu.

## Chấm phiếu

- Chấm độc lập lần 1: BLOCKED cả hai ở mục J vì route chưa ký; bảy điểm cần sửa trong phiếu. Đã sửa: khoá nhận dạng nơi tự nhập, so tên, bố cục tấm, mất ghim khi thêm lại, file thiếu ở §12, phiên bản nguồn. 
- Chấm lần 2: nội dung TASK-033 đạt; TASK-107 còn hai điểm (câu báo ở RD-63, lần đối chiếu đóng nhầm màn ghim). Đã sửa, chấm lần 3: nội dung cả hai PASS, một điểm nhẹ ở TASK-107 (đọc lại lỗi khi màn ghim đang mở) đã bổ sung sau đó.
- Mục J vẫn BLOCKED vì route chưa ký. Sang chốt viết mã trước nên mã chỉ nằm trên nhánh, không merge tới khi route được ký và ca staging xanh.
- Handoff đã gửi: https://github.com/AI-First-Travel-Planner/travel-backend/issues/117#issuecomment-8082677865

## Sang chốt 26/12

Ghi nhận: Sang chốt "theo đề xuất" cho cả sáu câu:

- Viết mã TASK-033, TASK-107 trước, test bằng máy chủ giả trong `test/`; chỉ merge khi staging có route và ca staging xanh. Không treo hard rule #6: contract vẫn do backend ký, khác đặc tả thì sửa phiếu.
- Hard rule #3: duyệt đổi AC, test cũ theo bảng §10.1 của hai phiếu.
- Loại của nơi tự nhập lấy theo chip đang chọn; Tour tính là nơi tham quan.
- Điểm đến không có toạ độ: mở bản đồ cả nước, kéo rồi mới ghim được.
- Dùng câu "Vị trí vừa ghim chưa được lưu."
- Gửi handoff vào travel-backend #117.

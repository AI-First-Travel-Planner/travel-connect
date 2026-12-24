# 2026-12-25 · RD-61 thiết kế lại màn chờ AI

## Quyết định
- Ghi nhận: Sang chốt hướng A "ảnh tràn màn" (24/12) → phần trên là ảnh nơi đến, phần dưới là tờ trắng.
- Ghi nhận: Sang chốt "chọn cung đường" (24/12) → tiến trình là cung đường bốn trạm, bỏ kiểu dải sáng.
- Ghi nhận: Sang chốt "giữ câu mới, chốt nút tròn ở góc ảnh" (25/12) → tiêu đề "Đợi mình xếp lịch nhé"; bỏ nút chữ "Thu nhỏ, AI vẫn làm tiếp", thay bằng nút tròn góc trên trái.
- Bốn bước theo `PlanJob.stage`, thay bốn câu cố định. Đã nêu trước khi chốt, không có ý kiến khác.
- Thay thiết kế cảnh trời xanh ở `2026-12-23-rd-61-man-cho-theo-artboard.md` (nhánh `app/tweak/rd-61-man-cho`, phiếu nháp TASK-082). Giữ hai điều đã chốt ở đó: thêm phông Phudu, tự mở RD-62 sau 2,6 giây.
- Ghi nhận: Sang chốt "commit và mở PR design spec, duyệt luôn bản nháp backend" (25/12) → PR travel-spec #134, issue travel-backend #119.
- Không treo hard rule nào: mới sửa design, chưa có mã.

## Căn cứ
- Staging trả `stage` thật, job khoảng 11 giây, hai giai đoạn đầu thường qua trước lần hỏi đầu (`2026-12-22-staging-luong-ai.md`).
- Staging `/v3/api-docs` kiểm 24/12: không có field ảnh cho điểm đến, địa điểm.
- `lib/core/widgets/place_image.dart`: chín nơi có ảnh riêng, nơi khác dùng chung `palms.jpg` (biển Mỹ Khê). RD-61 mới không dùng ảnh chung này, thay bằng cảnh vẽ.

## Kết quả
- Mockup: `spikes/design/rd-61-a-phat-trien.html` (bản chốt), `rd-61-huong-moi.html` (ba hướng ban đầu).
- Spec: worktree `../ts-rd-61`, nhánh `app/design/rd-61-man-cho`: page spec, bản chạy thử `prototype/rd-61.html`, hai ảnh xuất. Commit `71832af`, PR travel-spec #134.
- Handoff ảnh: `docs/progress/cr-drafts/HANDOFF-backend-anh-diem-den.md`, đã gửi thành travel-backend #119.

## Việc tiếp
- Câu "Đã có phương án cho bạn" (khi `optionCount` trống) chưa chốt, hỏi trong PR #134.
- Viết lại phiếu TASK-082 theo page spec mới. Cỡ L: thuộc luồng tạo chuyến đi.

# 2026-12-24 · Gửi handoff cho Backend thành issue

Ghi nhận: Sang chốt "tạo issues sang backend" → gửi các mục đang chờ duyệt trong `cr-drafts/HANDOFF-backend-lich-trinh-rd.md` và B-08. Không treo luật nào.

| Issue `travel-backend` | Nội dung | Nguồn |
|---|---|---|
| #115 | Thời gian từng chặng ở `destination-order` | Mục C, TASK-083 |
| #116 | Tạo chuyến từ câu kể | Mục D, TASK-084, B-14 |
| #117 | Nơi chưa có giờ, nơi tự nhập, chỗ ở, tour, ảnh và địa chỉ, thời lượng | TASK-032, B-06 |
| #118 | `WalletTrip.spendingBudgetVnd` | B-08, TASK-048 |

Mục A, B đã gửi 23/12 ở #114.

## Đối chiếu trước khi gửi

Kiểm `/v3/api-docs` staging ngày 24/12 và `travel-backend` `main` `47385e4`.

- Không gửi mục "danh sách lịch chia sẻ cho Trang chủ": `GET /community/feed?tab=for_you` trả mọi chuyến `public` (`CommunityFeedService.java`). Response chưa có tên chuyến, ảnh bìa.
- Đổi chỗ ở: PR #113 (chưa merge) đã thêm `lodgingOptions` vào `PUT …/itinerary/activities`, nên #117 chỉ xin xác nhận cách dùng.
- Huỷ lượt AI: contract đã gỡ route ở v0.10 (DX-03), PRD bộ RD vẫn có nút Huỷ.
- Staging chưa có route `expense` nào; #118 là bổ sung đặc tả trước khi Backend làm.

## Nút Huỷ lượt AI

Ghi nhận: Sang chốt "không" mở lại nút Huỷ → bỏ phần huỷ khỏi #116, đóng B-15. Không treo luật nào.

Còn lại: PRD AC-AI-19.6 và `api-contracts/plan.md` §2.3, `README.md` vẫn ghi có huỷ; cần sửa ở PR riêng cho khớp quyết định.

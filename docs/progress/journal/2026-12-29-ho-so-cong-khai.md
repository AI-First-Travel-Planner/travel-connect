# 2026-12-29 — Hồ sơ công khai

- Ghi nhận: **Sang chốt** "mở công khai hết cho anh", sau đó hỏi cách không cần backend và chốt "vẽ mockup công tắc hồ sơ công khai cho anh" ⇒ đi theo công tắc ở Sửa hồ sơ (RD-36f), người dùng tự bật. Không treo luật nào.
- Đọc contract và mã travel-backend `bd9ec40`: `PUT /community/me/profile` đã nhận `profileVisibility` (`private`, `public`); app chưa gửi (TASK-016 để ngoài phạm vi). Chưa gọi thử staging.
- Mặc định vẫn riêng tư (R-12.4, AC-KP-68.4), nên không cần CR.
- Mockup: `spikes/design/rd-36-cong-tac-cong-khai.html`. Ghi nhận: **Sang chốt** "duyệt mockup, viết phiếu cho anh" (29/12).
- Mở mọi tài khoản một lượt thì vẫn cần backend: nháp `cr-drafts/HANDOFF-backend-ho-so-cong-khai.md`, tạm gác.
- Phiếu: TASK-167 (cỡ M), kèm sửa page spec RD-36, TEST_PLAN SP-33, con trỏ ở TASK-016. Ghi nhận: **Sang chốt** "duyệt phiếu, chạy task-review rồi mở PR cho anh" (29/12). Review: PASS lượt hai; travel-spec PR #216. SP-32 để cho phiếu bản đồ RD-08 đang viết. Chưa đổi mã. BLOCKERS B-37.

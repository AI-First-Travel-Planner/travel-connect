# TASK-170 — ảnh đại diện ở Trang chủ, bài đăng, bình luận, trang người khác

- Ghi nhận: Sang chốt 30/12/2026 "merge PR 237, 239 rồi làm TASK-170". Cỡ L, phiếu đã PASS `/task-review`. Hai PR gỡ xung đột ở `scripts/dashboard/data.mjs` (TASK-166 vào trước) rồi mới merge.
- Làm: đọc `avatar` ở `ProfileSummary`, `Profile`; `accountAvatarProvider` nối ảnh của mình ra Trang chủ và ô viết bình luận như tên chào; ảnh lỗi thì hiện chữ tắt của tên.
- Tự chọn (phiếu im lặng): chưa có tên mà ảnh lỗi thì hiện icon người, không để vòng tròn trống.

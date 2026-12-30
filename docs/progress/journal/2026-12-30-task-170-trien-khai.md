# TASK-170 — ảnh đại diện ở Trang chủ, bài đăng, bình luận, trang người khác

- Ghi nhận: Sang chốt 30/12/2026 "merge PR 237, 239 rồi làm TASK-170". Cỡ L, phiếu đã PASS `/task-review`. Hai PR gỡ xung đột ở `scripts/dashboard/data.mjs` (TASK-166 vào trước) rồi mới merge.
- Làm: đọc `avatar` ở `ProfileSummary`, `Profile`; `accountAvatarProvider` nối ảnh của mình ra Trang chủ và ô viết bình luận như tên chào; ảnh lỗi thì hiện chữ tắt của tên.
- Tự chọn (phiếu im lặng): chưa có tên mà ảnh lỗi thì hiện icon người, không để vòng tròn trống.
- Kiểm ở `00177052`: `flutter test` cho `test/core/{shared,di}`, `test/app`, `test/features/{trip_create,people,post,explore,shared_trip,chat,search,share,profile}`, dải gợi ý RD-63 và các test gốc dựng app: 1649 ca đạt, 2 ca staging bỏ qua. `flutter analyze` sạch; build APK dev debug và `check-android.sh devDebug` đạt. Coverage chưa đo (CI tắt).
- Review: APPROVE, bốn góp ý nhỏ. Thêm ba khẳng định vào test (icon hiện lại khi bỏ ảnh, dòng bình luận có ảnh, cả hai bản đều nối ảnh). Còn lại: vừa bấm Chặn thì khối "Bạn đã chặn" ở RD-08 vẫn hiện ảnh tới khi mở lại trang; file ngoài §12, chờ Sang chọn.
- Chưa làm: TC-T170-8 (staging, token hết hạn), SP-36 trên máy thật với hai tài khoản.

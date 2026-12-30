# 30/12/2026 · B-39: đổi email liên hệ làm mất phiên

- Sang bật Phone, thêm số thử ở Firebase và giao "chạy lại B-39 đi". Thử trên staging bằng API, chạy hai lượt; tài khoản tạo để thử đã xoá sau mỗi lượt.
- Kết quả: Firebase huỷ phiên khi thêm và khi gỡ email (`TOKEN_EXPIRED` ở lần làm mới phiên). Phiếu Backend TASK-045 ghi đổi email không thu hồi phiên là sai.
- Phát hiện thêm: `PUT /account/me/contact-email` trả `503 ACCOUNT_EMAIL_SEND_FAILED` dù email đã lưu, vì Backend gửi thư bằng token vừa bị huỷ. Đăng nhập lại rồi gửi lại thư thì được `202`.
- Ghi nhận: Sang chốt "duyệt đường trả customToken, tạo issue travel-backend đi" → `cr-drafts/HANDOFF-backend-email-lien-he.md` đường A, travel-backend issue #172. Không treo luật nào; contract §2.14 vẫn qua CR và CASC-E.
- TASK-175 viết sau khi contract §2.14 mới được ký.
- B-38: Phone đã bật, số thử nhận mã, đăng ký và đăng nhập lại bằng số qua API staging đều được. Chưa thử SMS thật và chưa thử trên máy (SP-38, SP-39).
- Chưa thử: thư có tới hộp thư thật không, phiên ở máy thứ hai, phiên sau khi bấm liên kết xác minh.

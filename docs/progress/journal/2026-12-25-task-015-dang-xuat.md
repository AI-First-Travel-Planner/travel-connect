# 2026-12-25 — TASK-015 · Đăng xuất thật (cỡ L: chạm phiên, token)

- Ghi nhận: Sang chốt làm TASK-015 trước TASK-102; duyệt Q1 (báo thay đổi chưa gửi để F-13), Q2 (bản dev đăng xuất thật), Q3 (hết phiên thì giữ dữ liệu nếu đăng nhập lại cùng email) và hai câu mới ở hộp chờ. Không treo luật nào.
- Đăng xuất gọi `POST /account/sign-out` tối đa 5 giây, đóng Firebase rồi mới dọn máy. Máy chủ không trả lời vẫn đăng xuất trên máy; Firebase không đóng được thì ở lại Cài đặt.
- Đăng xuất, xoá tài khoản và hết phiên dùng chung một cờ: yêu cầu cũ về 401 không còn gây câu "hết hạn" nhầm.
- Đổi tài khoản thì thay `AppState`, bỏ lượt AI đang chạy và các lần lưu chưa rõ của tài khoản cũ.
- Màn Xoá tài khoản: đang thử lại thì không rời màn được, vì rời đi là mất kết quả xoá.

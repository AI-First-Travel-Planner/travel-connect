# TASK-171 — ảnh người gửi trong Thông báo, dọn ảnh đại diện mẫu

- Ghi nhận: Sang chốt 30/12/2026 "merge PR TASK-170 rồi làm TASK-171". Cỡ L, phiếu đã PASS `/task-review`. PR #242 đã merge trước khi bắt đầu.
- Làm: đọc `actor.avatar` bằng DTO riêng chỉ có ảnh; dòng thông báo hiện ảnh thay icon, đang tải hoặc lỗi thì còn icon theo loại; thẻ check-in của mình hiện ảnh thật; gỡ `MeProfile.photo`, `AppState.changeMePhoto`.
- Test cũ sửa theo lời chốt (Type B): hai dòng `me.photo` ở `test/app/sign_out_test.dart` thay bằng TC-T171-5.
- Còn lại: `mePhotoDefault`, `mePhotoN` trong `lib/core/l10n/strings.dart` không ai dùng nữa; file ngoài §12 nên chưa gỡ.

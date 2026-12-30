# TASK-169 — đổi, bỏ ảnh đại diện (RD-36)

- Ghi nhận: Sang chốt 30/12/2026 "đồng ý sửa test cũ, merge PR 235 rồi làm TASK-169". Cỡ L, phiếu PASS `/task-review` lượt hai.
- Làm: `avatar_controller.dart` xếp thứ tự chọn, tải, gắn, bỏ, hoàn tác; `MyProfileController.setAvatar` gọi `PUT`, `DELETE …/me/profile/avatar`; tấm RD-36h ba dòng; ảnh thật ở RD-36, RD-36f, thẻ tài khoản RD-39. Bỏ lưới 12 ảnh mẫu.
- Test cũ sửa theo lời chốt (Type B): ca chọn ảnh mẫu ở `test/me_screen_test.dart` thay bằng TC-T169-11 → 17, 22; câu công tắc ở `edit_sheet_test.dart`.
- Thẻ check-in của mình còn đọc `me.photo` (nay luôn trống nên hiện chữ tắt) tới TASK-171. `mePhotoN`, `mePhotoDefault` trong `strings.dart` không còn ai dùng, dọn ở TASK-171.

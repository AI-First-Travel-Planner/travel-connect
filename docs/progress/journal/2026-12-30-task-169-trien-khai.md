# TASK-169 — đổi, bỏ ảnh đại diện (RD-36)

- Ghi nhận: Sang chốt 30/12/2026 "đồng ý sửa test cũ, merge PR 235 rồi làm TASK-169". Cỡ L, phiếu PASS `/task-review` lượt hai.
- Làm: `avatar_controller.dart` xếp thứ tự chọn, tải, gắn, bỏ, hoàn tác; `MyProfileController.setAvatar` gọi `PUT`, `DELETE …/me/profile/avatar`; tấm RD-36h ba dòng; ảnh thật ở RD-36, RD-36f, thẻ tài khoản RD-39. Bỏ lưới 12 ảnh mẫu.
- Test cũ sửa theo lời chốt (Type B): ca chọn ảnh mẫu ở `test/me_screen_test.dart` thay bằng TC-T169-11 → 17, 22; câu công tắc ở `edit_sheet_test.dart`.
- Thẻ check-in của mình còn đọc `me.photo` (nay luôn trống nên hiện chữ tắt) tới TASK-171. `mePhotoN`, `mePhotoDefault` trong `strings.dart` không còn ai dùng, dọn ở TASK-171.
- Kiểm ở `030d7c61`: `flutter test` cho `test/features/profile`, `test/app`, `test/core/{shared/media,l10n}`, `test/me_screen_test.dart`, các test Cài đặt, hồ sơ, xoá tài khoản, luồng app: 587 ca đạt, 5 ca bỏ qua (staging). `flutter analyze` sạch; build APK dev debug và `check-android.sh devDebug` đạt. Coverage chưa đo (CI tắt).
- Review: lượt một nêu 6 điểm (thông báo xếp hàng làm hỏng Hoàn tác, tấm Sửa hồ sơ kẹt khi vừa lưu vừa mở tấm ảnh…), đã sửa, mỗi lỗi có ca tái hiện. Lượt hai còn một: `keepAlive` thêm vào lúc sửa làm tài khoản sau thấy hồ sơ tài khoản trước; đã bỏ, thêm ca canh. Reviewer ghi bỏ xong và test, analyze xanh là APPROVE.
- Chưa làm: TC-T169-18 (staging, `STAGING_ID_TOKEN` hết hạn), SP-35 trên máy thật, đối chiếu hình thật với mockup trên máy. B-22 mở tới khi hai ca này đạt.

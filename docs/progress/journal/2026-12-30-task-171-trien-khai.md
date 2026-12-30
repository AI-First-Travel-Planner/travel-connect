# TASK-171 — ảnh người gửi trong Thông báo, dọn ảnh đại diện mẫu

- Ghi nhận: Sang chốt 30/12/2026 "merge PR TASK-170 rồi làm TASK-171". Cỡ L, phiếu đã PASS `/task-review`. PR #242 đã merge trước khi bắt đầu.
- Làm: đọc `actor.avatar` bằng DTO riêng chỉ có ảnh; dòng thông báo hiện ảnh thay icon, đang tải hoặc lỗi thì còn icon theo loại; thẻ check-in của mình hiện ảnh thật; gỡ `MeProfile.photo`, `AppState.changeMePhoto`.
- Test cũ sửa theo lời chốt (Type B): hai dòng `me.photo` ở `test/app/sign_out_test.dart` thay bằng TC-T171-5.
- Còn lại: `mePhotoDefault`, `mePhotoN` trong `lib/core/l10n/strings.dart` không ai dùng nữa; file ngoài §12 nên chưa gỡ.
- Kiểm ở `cb2948bd`: `flutter test` cho `test/core/{shared,di}`, `test/app`, `test/features/{notifications,profile}` và các test gốc dựng app, Cài đặt, thông báo, xoá tài khoản: 983 ca đạt. `flutter analyze` sạch; build APK dev debug và `check-android.sh devDebug` đạt. Coverage chưa đo (CI tắt).
- Review: lượt một nêu hai điểm nên sửa (chưa có test thấy ảnh hiện thật; `actor` sai kiểu làm hỏng cả hộp thông báo), đã sửa kèm ca đỏ trước. Lượt hai APPROVE.
- Chưa làm: SP-34 (bước nhìn ảnh người gửi) trên staging với hai tài khoản.

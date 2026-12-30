# TASK-183 — người theo dõi, đang theo dõi ở Trang cá nhân (RD-36)

- Ghi nhận: Sang duyệt phiếu 30/12/2026 ("Duyệt, làm luôn") và cho đổi ba ca test cũ ("Cho đổi cả ba"), treo hard rule #3 cho đúng ba ca ở §11 A1: một ca ở `me_screen_profile_test.dart` đổi kỳ vọng, hai ca ở `me_screen_test.dart` bỏ, thay bằng TC-T183-5, 6.
- Cỡ L, phiếu PASS `/task-review` lượt hai, spec ghim ở `c2999f4` (travel-spec PR #250).
- Làm: chạm hai số mở tấm đọc `GET …/followers`, `…/following`; theo dõi, bỏ theo dõi trong tấm; chạm người thì đóng tấm rồi mở RD-08; máy chủ nhận lệnh thì đọc lại hồ sơ và chỉ thay hai số.
- "Đang theo dõi" phân trang theo số người còn theo dõi, chờ lệnh đang gửi, có lệnh mới lúc đang tải thì tải lại (§6 mục 3).
- Nút trong dòng rộng tối đa nửa màn, hàng cao tối thiểu 68: cỡ chữ lớn thì nhãn xuống dòng, không tràn.
- Kho giả `test/support/fake_follow_repository.dart` dùng chung cho ba file test, đã bổ sung vào §12.
- Chưa làm: TC-T183-20 (cần token tài khoản thử), SP-46 trên máy thật với hai tài khoản. Coverage chưa đo (CI tắt).

# TASK-183 — người theo dõi, đang theo dõi ở Trang cá nhân (RD-36)

- Ghi nhận: Sang duyệt phiếu 30/12/2026 ("Duyệt, làm luôn") và cho đổi ba ca test cũ ("Cho đổi cả ba"), treo hard rule #3 cho đúng ba ca ở §11 A1: một ca ở `me_screen_profile_test.dart` đổi kỳ vọng, hai ca ở `me_screen_test.dart` bỏ, thay bằng TC-T183-5, 6.
- Cỡ L, phiếu PASS `/task-review` lượt hai (travel-spec PR #250 đã merge), spec ghim ở `d68b42c` theo `main`.
- Làm: chạm hai số mở tấm đọc `GET …/followers`, `…/following`; theo dõi, bỏ theo dõi trong tấm; chạm người thì đóng tấm rồi mở RD-08; máy chủ nhận lệnh thì đọc lại hồ sơ và chỉ thay hai số.
- "Đang theo dõi" phân trang theo số người còn theo dõi, chờ lệnh đang gửi, có lệnh mới lúc đang tải thì tải lại (§6 mục 3).
- Nút trong dòng rộng tối đa nửa màn, hàng cao tối thiểu 68: cỡ chữ lớn thì nhãn xuống dòng, không tràn.
- Kho giả `test/support/fake_follow_repository.dart` dùng chung cho ba file test, đã bổ sung vào §12.
- Chưa làm: TC-T183-20 (cần token tài khoản thử), SP-46 trên máy thật với hai tài khoản. Coverage chưa đo (CI tắt).
- Review độc lập hai lượt: `bf8af80c` APPROVE với năm điểm nhẹ; `3a0705c8` (sau sửa) APPROVE. Đã sửa: lệnh bỏ theo dõi mất phản hồi làm sót người ở trang sau; thêm test mở lại tấm và test hết phiên. Hai test này xanh ngay từ đầu vì mã vốn đúng, chữ "(đỏ)" ở commit `b8c67c85` chỉ đúng với ca mất phản hồi.
- Để nguyên: câu báo che dòng cuối tấm ngắn trong 4 giây; hết phiên lúc tấm đang trượt ra thì đọc thêm một lần (cùng cách với RD-08); sót một người khi cả 20 người đầu đều có lệnh hỏng rồi một lệnh nữa thành công lúc đang tải; lệnh mất phản hồi thì hai số giữ số cũ tới lần đọc hồ sơ sau.
- Kiểm trên `26e6d6b5` (đã gộp `main` có TASK-178, TASK-180, BUG-044): `flutter test test/features/profile test/core/shared/community test/features/people test/me_screen_test.dart test/app` 827 ca đạt; `test/staging/community_people_staging_test.dart` với staging 3 đạt, 3 bỏ qua (thiếu token); `flutter analyze` sạch; dashboard `--check` mã 0.
- Chạy nhiều tiến trình `flutter test` cùng lúc trong một thư mục thì đụng tệp ở `build/test_cache` và treo; gộp các thư mục vào một lệnh `flutter test -j 6`.
- APK dev debug trên `26e6d6b5` đạt, `check-android.sh devDebug` đạt. Lần đầu hỏng vì máy hết bộ nhớ, chạy lại với `GRADLE_OPTS="-Dorg.gradle.jvmargs=-Xmx3g -Dorg.gradle.workers.max=2"` và `--android-project-arg=kotlin.incremental=false`.

## Thử tay

- Ghi nhận: Sang báo 30/12/2026 "SP-46 đạt rồi" (các bước ở `TEST_PLAN.md`). Máy, phiên bản Android và bản app đã dùng chưa ghi lại. TC-T183-20 (cần token) vẫn chưa chạy.

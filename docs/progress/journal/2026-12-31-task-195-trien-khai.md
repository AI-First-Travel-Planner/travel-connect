# TASK-195 — mở chuyến bằng nút "Mở app" của link chia sẻ (RD-10)

- Cỡ L. Spec ghim `dc126ef`. App nhận `travelconnect://s/{linkToken}`, giữ link qua đăng nhập và hết phiên; tắt đường dẫn sâu mặc định của Flutter nên token không thành tên route.
- Lỗi tự tìm ra khi phá thử mã: `by-link` trả 401 muộn, sau khi màn đã đóng, vẫn đọc lại tài khoản và có thể đóng nhầm phiên vừa đăng nhập. Đã sửa, kèm hai ca test tái hiện.
- Kiểm: `flutter test test/app test/features/shared_trip` 283 ca đạt; `flutter test test/core/links test/core/shared/community test/core/debug_log test/core/widgets test/core/l10n` 388 ca đạt; `flutter analyze` sạch.
- APK dev debug và `check-android.sh devDebug` đạt; phải thêm `--android-project-arg kotlin.incremental=false` (pub cache ổ C, dự án ổ D).
- TC-T195-17 với staging: ca không token đạt; ca có token chưa chạy (token thử đã hết hạn).
- Máy ảo Android 17, bản thử chỉ in token (dùng `MainActivity` và lớp nhận link thật, không có đăng nhập, không gọi máy chủ): mở bằng `adb` và bằng `intent://` trong Chrome, lúc app tắt, đang mở, ở nền, bị thu hồi. Mỗi lần bấm nhận token đúng một lần, mở lại từ gần đây không nhận lại, luôn một bản app, kể cả khi xen mở bằng biểu tượng. Rủi ro A2 không xảy ra ở đây, `launchMode` giữ nguyên.
- Chưa làm: SP-53, chờ trang chờ của Backend (B-42).
- Review độc lập `8807f594..64353a51`: APPROVE, năm góp ý nhẹ. Đã thêm ca test cho lần xoá tài khoản gặp lỗi (phá thử thì đỏ), kiểm mã chuyến ở TC-T195-11, ghi "chưa thử máy thật" ở checklist và dashboard.
- Ghi nhận: Sang chốt 31/12/2026 "sửa giới hạn mở nhầm link cũ trong PR này". Trước đó link cũ đang ở Lỗi, link mới đã ra chuyến rồi hết phiên thì đăng nhập lại mở link cũ. Nay chỉ xét link mới nhất còn mở; kèm hai ca test, ca tái hiện đỏ trước khi sửa.
- Ghi nhận: Sang chốt 31/12/2026 "chấp nhận giới hạn đó": máy chủ đã trả mã chuyến nhưng RD-10 chưa tải xong mà phiên hết hạn thì link không được giữ, người dùng bấm lại link. Giữ nguyên mã.
- Ghi nhận: Sang chốt 31/12/2026 chạy test toàn bộ và gửi bản thử cho nhóm `test-app`. `flutter test --coverage --concurrency=4` trên `33ac689e`: 4457 đạt, 90 bỏ qua; coverage toàn hệ 94,7%, tạo chuyến đi 96,6%, hồ sơ và xoá tài khoản 96,1%. Bản staging 1.0.0+28 đã gửi (`DEPLOYS.md`).
- Gộp `main` (`430dd37e`, có TASK-136 #305) ở `719303e8`: xung đột ở checklist, `data.mjs` (giữ dòng RD-10 của nhánh, còn lại theo `main`) và `specs` (lấy `9f01436`, đã chứa `dc126ef`, phiếu TASK-195 không đổi). `flutter test test/app test/features/shared_trip test/features/chat test/core/links test/core/shared/community test/core/debug_log test/core/widgets test/core/l10n` 812 ca đạt, `flutter analyze` sạch, dashboard `--check` mã 0.
- Ghi nhận: Sang chốt 31/12/2026 "TC-T195-18 và 24 đạt rồi, merge PR #304". Máy và phiên bản Android đã dùng chưa ghi lại. Rủi ro A2 đóng, `launchMode` giữ nguyên.

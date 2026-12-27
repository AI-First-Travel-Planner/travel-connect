# 27/12/2026 · TASK-110 · bình luận nối staging (RD-60, 09, 10)

- Cỡ M. Thêm `CommentDto`, `CommentApi`, `RemoteCommentRepository`; `data_overrides` đổi cổng `commentRepositoryProvider` sang backend ở mọi bản (Sang chốt "MỞ CẢ 3" 26/12). B-21 vẫn chặn mọi track Google Play.
- Với bài thật, bình luận chỉ mở được từ RD-60. RD-09 đầy đủ hiện chỉ mở với bài check-in, RD-10 còn chuyến mẫu tới TASK-113.
- Ghi nhận: Sang chốt "không cần" (27/12) che nội dung bình luận và tên người trong log lắc máy ở bản dev, staging → giữ nguyên bộ log, chấp nhận lệch với phiếu §6.5 ở hai bản đó. Mã mới không tự ghi log; bản prod không có màn log.
- Đỏ trước: `remote_comment_repository_test.dart` không nạp được vì thiếu lớp. TC-T110-6 ở `comment_thread_test.dart` xanh ngay, chốt hành vi có từ TASK-091.
- Biên đã biết: câu gốc có hơn 50 câu trả lời thì số bình luận trên thẻ có thể thấp hơn thật (§2.8 giới hạn `replies`), gần với §11 A3.
- Kiểm: `flutter test` chạy theo nhóm: 2240 ca xanh; `flutter analyze` sạch; coverage toàn hệ 93,9%, tạo chuyến đi 96,5%, hồ sơ và xoá tài khoản 93,3%; build APK dev debug và `check-android.sh devDebug` đạt; ca staging không token xanh; `build.mjs --check` mã 0. CI đang tắt (BUG-024) nên kiểm hết tại máy; số liệu gồm cả mã TASK-109.
- Build APK ở máy có pub cache khác ổ với dự án: cần `-P kotlin.incremental=false`, nếu không Kotlin báo "Could not close incremental caches".
- Chưa làm: ca staging có token (thiếu `STAGING_ID_TOKEN`), smoke trên máy thật (viết, trả lời, xoá, thích một bình luận từ RD-60).

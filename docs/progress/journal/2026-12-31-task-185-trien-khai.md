# TASK-185 — "Có trong {n} lịch trình" và tấm Lịch trình công khai ở RD-06

- Quy trình cỡ L, phiếu PASS `/task-review`. Gọi backend thật, không thêm route, package. Sang gọi `/implement-task TASK-185` trong cùng phiên sau khi TASK-184 merge (treo hard rule #4, rule 00 §C).
- Làm: dòng gạch chân ở đầu trang theo `pagination.total`; tấm RD-06l tải tiếp khi còn cách cuối dưới 400dp; chạm một chuyến thì đóng tấm, mở RD-10; ẩn, chặn, đổi bài của mình thì đọc lại từ đầu.
- Khác mẫu `SavedTripsController`: dùng `Notifier` tự giữ trạng thái, vì `AsyncNotifier` giữ số cũ khi đổi tài khoản (trái §6 luật 4). Đổi tài khoản đưa `hideRevision` về 0, không để việc đó gây thêm một lần đọc.
- Tấm dùng `showAppSheet`, không cần `ScaffoldMessenger` riêng như tấm người theo dõi vì tấm không báo snackbar.
- Ngoài §12: `place_review_test.dart` (tạo ở TASK-184) cũng mở RD-06 nên phải gắn bản giả.
- Kiểm (đã gộp `main` `de73297d`): `flutter analyze` sạch; `flutter test test/features/place test/core/shared/community test/core/di test/core/l10n` và 7 file test của màn mở RD-06: 564 ca đạt; `flutter build apk --flavor dev --debug`, `check-android.sh devDebug` đạt; dashboard `--check` mã 0.
- Chưa làm: TC-T185-13 với token staging, SP-48 trên máy thật, coverage.
- Review lần 1 (`a561e3da`): REQUEST CHANGES, không có lỗi chặn. Đã sửa: dòng ở đầu trang màu xanh chính, mỗi dòng trong tấm có mũi tên (theo export); trang sau toàn chuyến trùng, trả lời trước khi vòng xoay kịp vẽ thì tấm tự kiểm lại và tải tiếp, trả test về bản trả lời ngay; cả trang sai hình dạng thì coi là lỗi, không mở tấm trống.
- Để lại, không chặn: ẩn và đổi bài cùng lúc khi RD-06 bị che thì đọc lại hai lần, kết quả vẫn đúng.
- Kiểm lại trên `c4e24f1c` (đã gộp `main` có TASK-210): cùng lệnh, 565 ca đạt; analyze sạch, build debug, `check-android.sh`, dashboard `--check` đạt.
- Review: APPROVE (lần 2, `c4e24f1c`).

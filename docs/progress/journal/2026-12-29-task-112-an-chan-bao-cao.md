# 29/12/2026 · TASK-112 · ẩn, chặn, báo cáo nối staging

- Ghi nhận: Sang chốt "thực hiện code UI và nối API backend" cho RD-08 (TASK-112, TASK-168). Mỗi phiếu một nhánh, một commit riêng (rule 11 §C).
- Làm: `SafetyApi`, `RemoteSafetyRepository`, đổi cổng `safetyRepositoryProvider` ở `data_overrides.dart`. Bốn route `community-api` v0.1.3 §2.3, §2.4. Không đổi giao diện, không thêm package, không log.
- Kiểm: `flutter analyze` không cảnh báo; `flutter test test/core/shared/community test/features/{people,post,shared_trip,explore,profile}` 467 ca xanh. Coverage đo ở CI (đang tắt).
- Chưa làm: smoke trên máy thật (ẩn một bài rồi Hoàn tác, báo cáo một bài); ca staging TC-T112-11 bỏ qua vì không có `STAGING_ID_TOKEN`.
- Review: NEEDS-FIX. Bốn route, body, khoá, gắn provider đúng contract. Ba điểm ở mã sẵn có, ngoài Files của phiếu, chưa sửa:
  1. RD-10 còn đọc kho mẫu tới khi TASK-113 (PR #222) vào `main`; mở chuyến mẫu từ Tìm (dev, staging) rồi ẩn, báo cáo sẽ gửi id mẫu lên staging. Merge sau PR #222.
  2. Rời màn lúc đang gửi ẩn, chặn, báo cáo mà gửi hỏng thì không có snackbar (`person_screen.dart`, `shared_trip_screen.dart`, `post_sheets.dart`). Trái §4, §7.
  3. Chặn ở RD-08 rồi bỏ chặn ở RD-47: trạng thái trong phiên vẫn ghi đã chặn tới khi đăng nhập lại (`blocked_people_controller.dart`).

# 29/12/2026 · TASK-112 · ẩn, chặn, báo cáo nối staging

- Ghi nhận: Sang chốt "thực hiện code UI và nối API backend" cho RD-08 (TASK-112, TASK-168). Mỗi phiếu một nhánh, một commit riêng (rule 11 §C).
- Làm: `SafetyApi`, `RemoteSafetyRepository`, đổi cổng `safetyRepositoryProvider` ở `data_overrides.dart`. Bốn route `community-api` v0.1.3 §2.3, §2.4. Không đổi giao diện, không thêm package, không log.
- Kiểm: `flutter analyze` không cảnh báo; `flutter test test/core/shared/community test/features/{people,post,shared_trip,explore,profile}` 467 ca xanh. Coverage đo ở CI (đang tắt).
- Chưa làm: smoke trên máy thật (ẩn một bài rồi Hoàn tác, báo cáo một bài); ca staging TC-T112-11 bỏ qua vì không có `STAGING_ID_TOKEN`.

# 2026-12-24 · Cộng đồng: RD-60, RD-09, RD-08, RD-10 (TASK-089 đến 093)

Ghi nhận: Sang chốt "RD-60 → RD-09 → RD-08 → RD-10 LÊN TASKS VÀ CODE UI cho các màn sau, có thể mock data với mục tiêu chỉ cần dễ dàng nối backend sau này, mỗi màn một subagent".
Treo: quy ước không giả/mock trong `lib/` (Sang chốt 22/12), chỉ cho bốn màn này · hard rule #4 (nhiều phiếu một phiên, §C). Mỗi phiếu vẫn một commit và một mục ở đây.

## TASK-089 nền
- Model theo schema staging `/v3/api-docs` đọc ngày 24/12; ba cổng dữ liệu, `MockCommunityRepository`, trạng thái dùng chung, `CommunityNavigator`. Đổi sang backend ở `_communityOverrides` trong `data_overrides.dart`.
- Test viết cùng lúc với mã, không có bước đỏ trước (Sang cho gộp ở cỡ M, nhưng bước thấy đỏ bị thiếu).
- Kiểm: `flutter analyze` sạch; `flutter test --no-pub test/core/shared/community test/trip_create_widget_test.dart` 49 qua.
- Dữ liệu mẫu đang chạy ở mọi bản: BLOCKERS B-16. Phần staging thiếu: `cr-drafts/HANDOFF-backend-cong-dong.md`.

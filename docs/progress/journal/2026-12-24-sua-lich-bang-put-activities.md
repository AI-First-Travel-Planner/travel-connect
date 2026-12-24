# 2026-12-24 · Sửa lịch cơ bản bằng PUT activities, làm TASK-026 trước

Ghi nhận: Sang chốt "ok dùng PUT activities ngay, làm TASK-026 trước tách thành 1 worktree" → không chờ route sửa riêng ở B-13; TASK-026 làm trước ở nhánh `app/feat/task-026`. Không treo hard rule nào.

- Căn cứ: `GET /v3/api-docs` của staging ngày 24/12 có `PUT /itinerary/trips/{tripId}/itinerary/activities` (thân `version`, `days`; ngày gồm `date`, `activities`; hoạt động gồm `id`, `placeId`, `startTime`, `endTime`, `isPinned`, `isManuallyEdited`) và `PATCH …/activities/{activityId}` (`version`, `isPinned`).
- Sẽ làm được: thêm, xoá, đổi giờ, chuyển ngày, đổi thứ tự, cố định. Cần phiếu riêng sau TASK-026 (cỡ L, luồng tạo chuyến).
- Vẫn chờ B-13: ghi chú, ngân sách riêng, nơi dự phòng, hoàn tác trên máy chủ.
- Đánh đổi: khi backend có route sửa từng thao tác thì phải viết lại phần gọi API của tầng data.

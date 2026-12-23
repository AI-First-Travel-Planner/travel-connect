# 2026-12-22 · Chạy thật luồng AI tạo lịch trình trên backend staging

Ghi nhận: Sang chốt "Đăng ký tài khoản thử mới" → tạo một tài khoản email mới trên Firebase staging + tài khoản backend (`displayName` "Thu AI") để gọi planner có token. Không treo hard rule nào; không đổi mã.

## Kết quả (22/12 22:19, Đà Nẵng 2 ngày, ngân sách 5.000.000 đ, 2 người)

| Bước | Staging trả | Khớp `itinerary-api.md` v0.11 |
|---|---|---|
| `POST plan-jobs` | `202` `queued` | ✔ §2.1 |
| Gửi lại cùng `Idempotency-Key` | `202` cùng `id` | ✔ |
| Key khác khi job đang chạy | `409 PLANNER_JOB_ALREADY_RUNNING` + `details.activeJobId` | ✔ |
| Thiếu `Idempotency-Key` | `400 COMMON_IDEMPOTENCY_KEY_REQUIRED` | ✔ |
| `Trip.planning` khi chạy | `{jobId, jobStatus: running, optionsPending: false}` | ✔ trip-api §3.4 |
| `GET options` khi chưa xong | `409 PLANNER_JOB_NOT_COMPLETED` | ✔ |
| `GET job` mỗi 2 giây | `running/generating_candidates` → `running/validating_and_costing` → `succeeded`, `optionCount 3`; job chạy ~11 giây | ✔ (2 stage đầu qua trước lần hỏi đầu) |
| `GET options` | `200`, 3 phương án `valid`, `pagination.total 3` | ✔ §2.4 |
| `POST selection` | `201`, `Itinerary` `version 1` | ✔ §2.6 |
| `GET options` sau khi chọn | `410 PLANNER_OPTIONS_DISCARDED` | ✔ |
| `GET itinerary` | `200` | ✔ |

- Không có route huỷ job, khớp contract v0.10 (DX-03).
- `PlanOptionDto` của TASK-022 đọc đủ: mọi trường bắt buộc đều có trong dữ liệu thật.
- Dữ liệu staging còn mỏng: cả 3 phương án `isIncomplete = true`, chưa gồm lưu trú, ăn uống, vé, di chuyển; tổng 330.000 / 242.000 / 88.000 đ. Chặng `routeStatus = unavailable`, ước theo đường chim bay. Màn RD-62 sẽ hiện nhãn "ước tính chưa đủ" và "chưa gồm" cho mọi phương án.
- Chuyến thử đã xoá (`DELETE` `200`). Tài khoản thử còn lại trên staging, dùng được cho ca có token của TASK-021 Q10.

# 2026-12-21 — Kế hoạch nối backend staging theo thứ tự backend đã có và luồng lõi trước

Ghi nhận: Sang yêu cầu "lên danh sách theo thứ tự backend đã có và luồng lõi trước" rồi "ghi plan này để làm". Tiếp nối "không mock data nữa mà kết nối staging" (`2026-12-21-bo-tai-khoan-gia.md`). Auth đã nối; các domain dưới đây còn đọc fixture hoặc `mock_planner`.

Nguồn: danh sách route `travel-backend` (staging, `44a1f89`), `specs/afp-ecosystem/api-contracts/trip-api.md` v0.2 và `registry.md`. Chưa chạy thử endpoint nào; phiếu nào cũng phải kiểm lại contract và gọi staging trước khi chốt AC.

Số phiếu là đề xuất, tiếp sau TASK-018. Mỗi phiếu: `/task-write` → `/task-review` → duyệt → `/implement-task`, tuần tự (Sang chốt 20/12). Khuôn: `remote_<x>_repository.dart` dùng cùng dto, sửa một dòng ở `lib/core/di/data_overrides.dart`.

## A. Luồng lõi (tuần tự, mỗi bước cần bước trước)

| Thứ tự | Phiếu | Tính năng | Endpoint | Cần trước |
|---|---|---|---|---|
| 1 | TASK-019 | Danh sách và xoá chuyến (RD-11, thẻ chuyến RD-01) | `GET /trip/trips`, `DELETE /trip/trips/{id}` | Auth đã nối |
| 2 | TASK-020 | Tạo chuyến (RD-31) | `GET /trip/destinations`, `POST /trip/trips`, `PATCH /trip/trips/{id}` | 1 |
| 3 | TASK-021 | AI lên lịch (RD-61) + `core/jobs/job_poller.dart` | `POST /planner/trips/{id}/plan-jobs`, `GET /planner/plan-jobs/{id}` | 2 |
| 4 | TASK-022 | So sánh phương án, báo cáo, chọn (RD-62) | `GET .../plan-jobs/{id}/options`, `POST .../options/{id}/report`, `POST /itinerary/trips/{id}/itinerary/selection` | 3 |
| 5 | TASK-023 | Xem lịch từng ngày (RD-63) | `GET /itinerary/trips/{id}/itinerary` | 4 |
| 6 | TASK-024 | Sửa lịch: thêm, đổi giờ, xoá, ghim | `PUT .../itinerary/activities`, `PATCH .../activities/{id}` | 5 |

## B. Sau luồng lõi (backend đã có)

| Thứ tự | Tính năng | Endpoint | Cần trước |
|---|---|---|---|
| 7 | Hồ sơ du lịch (RD-73) | `GET/PUT /account/travel-profile` | Không |
| 8 | Bản đồ chuyến đi (RD-56) | `GET /routing/trips/{id}/itinerary/map` | 5 + seam `mapbox_maps_flutter` |
| 9 | Thứ tự điểm đến ở RD-31 | `GET /routing/destination-order` | 2 |
| 10 | Gợi ý địa điểm để thêm vào lịch | `GET /place/destinations/{id}/places` | 6 |
| 11 | Chia sẻ chuyến, mở bài chia sẻ (RD-14, RD-10), sao chép chuyến | `community/trips/{id}/share`, `shared-trips/*`, `.../copies` | 5 |
| 12 | Trang cá nhân, theo dõi, chặn, ẩn (RD-36) | `community/me/profile`, `profiles/*`, `block`, `hidden-*` | Không |
| 13 | Bảng tin, thích, bình luận, báo cáo | `community/feed`, `posts/*`, `reports` | 12 |
| 14 | Đánh giá và lưu địa điểm | `places/{id}/reviews`, `me/saved/*` | 10 |
| 15 | Email liên hệ | `PUT/DELETE /account/contact-email` | Không |

## C. Chưa có endpoint — chờ Backend (không viết phiếu)

- Xoá tài khoản (RD-74): không có `DELETE /account/me`; Google Play bắt buộc xoá trong app.
- Đồng bộ cài đặt (RD-39): không có `GET/PATCH settings`.
- `deletion-preview` chuyến đi: không có.
- Huỷ job AI: không có endpoint huỷ; nút Huỷ ở RD-61 chỉ dừng hỏi trạng thái ở máy.

## D. Câu hỏi mở trước khi viết TASK-019 (đề xuất, Sang chưa chốt)

Staging `TripSummary` chỉ có `id, destinations, startDate, endDate, calendarDays, budgetVnd, hasItinerary, itineraryMismatch, planning, updatedAt`. App đang cần thêm `phase, scheduleStatus (6 giá trị), cover, memberCount, myRole, nextActivity, counts` và `deletion-preview`.

1. Phạm vi TASK-019: chỉ danh sách + xoá (đề xuất; ngân sách ≤3 endpoint/phiếu) hay gộp tạo chuyến.
2. Field thiếu: suy ra ở app (`phase` từ ngày theo `Asia/Ho_Chi_Minh`, `scheduleStatus` từ `hasItinerary`/`planning`/`itineraryMismatch`, `counts` từ danh sách đã tải, cover/memberCount/nextActivity null hiện nhãn "chưa xác định" hoặc ẩn, xác nhận xoá dùng câu chung) — đề xuất; hoặc mở ESCALATION xin Backend thêm field. Không tự chế field (rule 09).
3. Bản dev (`main_dev.dart`): cũng gọi staging (đề xuất, khớp quyết định 21/12) hay giữ fixture.

## Quyết định mục D

Ghi nhận: Sang chốt "làm theo đề xuất, viết task-write TASK-019" → cả ba câu lấy phương án đề xuất: (1) TASK-019 chỉ danh sách + xoá; (2) field thiếu suy ra ở app, không đổi contract, không ESCALATION; (3) `main_dev.dart` cũng gọi staging. Treo hard rule #1 (mô tả miệng, phiếu viết trước khi code).

## Duyệt phiếu TASK-019

Ghi nhận: Sang chốt "duyệt A1–A5, commit spec(TASK-019)" → phiếu TASK-019 đã duyệt, commit `spec(TASK-019)` ở repo spec (`travel-spec-task-002`, nhánh `app/spec/master-plan-ui-mock`). Treo hard rule #1 (nay đã có phiếu) và #3 cho phần dưới.
- A1: tên chuyến ghép từ điểm đến (design RD-11).
- A2: không gộp chuyến cục bộ vào danh sách RD-11; chuyến tạo ở app chưa lên máy chủ không hiện cho đến TASK-020.
- A3: kỳ vọng "dev đọc fixture" ở `test/core/di/data_overrides_test.dart` và `test/core/di/remote_overrides_identity_test.dart` là Type B, được sửa theo Q3. Chỉ hai file này.
- A4: ẩn dòng việc kế tiếp khi chưa biết; thứ tự trong nhóm giữ theo TASK-004.
- A5: thêm một SP vào `TEST_PLAN.md` cho "Chuyến đi của tôi → xoá chuyến" (việc riêng, chưa làm).

Ghi nhận: Sang chốt "vào TASK-019 ngay" → implement TASK-019 trước TASK-018, treo thứ tự "TASK-018 trước" ở phần Dependencies của phiếu. Hệ quả: TASK-018 sau này gộp Bước 0 và giải xung đột `trips_screen.dart` với phần TASK-019.

## Cách làm tiếp

`/task-write TASK-019` → `/task-review` → duyệt → `/implement-task`. Phiếu 020 trở đi chờ 019 xong.

# 2026-12-23 · Plan nối backend và làm UI còn thiếu, luồng chuyến đi

Ghi nhận: Sang chốt "ok ghi plan vào journal rồi task-write phiếu nối lịch trình" → plan dưới đây là thứ tự làm việc đã duyệt; việc đầu tiên là viết phiếu 1.1. Không treo hard rule nào.

Căn cứ: `travel-backend` `origin/main` `47385e4` (21/12), `ApiPaths.java`; `data_overrides.dart`; `_MASTER-PLAN.md`; trạng thái phiếu trong `specs/afp-app/docs/specs/tasks/`.

## Hiện trạng (23/12)

Đã nối backend ở mọi bản: RD-31 danh mục điểm đến, tạo chuyến (TASK-020, 025) · RD-61 lượt AI `plan-jobs` (TASK-021) · RD-62 đọc, báo, chọn phương án (TASK-022) · RD-11 danh sách, mở, xoá chuyến (TASK-019). Chạy thật trên staging 22/12: `2026-12-22-staging-luong-ai.md`.

Chưa nối: lịch trình sau khi chọn phương án (RD-63, RD-57) chạy `FakeItineraryRepository` trong bộ nhớ; mock B-12 (`MockPlanner` ở RD-31, RD-62, nhánh giả màn chờ).

## Giai đoạn 1 · Nối luồng lõi (làm trước)

| # | Việc | Endpoint backend | Phiếu | Cỡ |
|---|---|---|---|---|
| 1.1 | RD-63, RD-57 đọc lịch trình từ máy chủ, bỏ `FakeItineraryRepository` | `GET /itinerary/trips/{tripId}/itinerary` | mới | L (luồng tạo chuyến) |
| 1.2 | Thêm, sửa, xoá hoạt động | `POST /…/activities` · `PATCH`, `DELETE /…/activities/{activityId}` | mới, sau 1.1 | L |
| 1.3 | Sửa chuyến RD-31 | `GET`, `PATCH /trip/trips/{tripId}` | TASK-026 (PASS) | M |
| 1.4 | B-12: thứ tự điểm đến, thời gian đi RD-31 | `/routing/destination-order` | phiếu B-12 | M |
| 1.5 | B-12: mong muốn khi lên lịch lại RD-62, nhánh giả màn chờ | kiểm `POST plan-jobs` có nhận mong muốn | phiếu B-12 | M/L |

## Giai đoạn 2 · UI còn thiếu, backend đã có

| # | Màn | Endpoint | Phiếu |
|---|---|---|---|
| 2.1 | RD-56 bản đồ chuyến + seam `lib/core/map/` | `GET /routing/trips/{tripId}/itinerary/map` | TASK-031 |
| 2.2 | RD-58 di chuyển giữa hai nơi | routing, cần kiểm | TASK-030 |
| 2.3 | RD-18 thêm nơi; RD-18g, h | `GET /place/destinations/{destinationId}/places` | TASK-032, 033 |
| 2.4 | RD-65 tối ưu lịch trình | `/…/itinerary/optimizations` | chưa có |
| 2.5 | RD-64 chi phí ước tính | cần kiểm | chưa có |
| 2.6 | RD-14 chia sẻ, đăng Khám phá | `/community/trips/{tripId}/share` … | TASK-049, 050 |

## Giai đoạn 3 · Backend chưa có endpoint (chờ)

RD-22 chi tiêu (TASK-045–048, B-08–B-10) · RD-13 đi cùng nhau (TASK-037–039, B-11) · RD-66 hôm nay trên đường (TASK-035, 036) · RD-54 (TASK-040) · RD-16, RD-15, RD-19 (TASK-041–044, 034).

## Thứ tự

1. TASK-026 song song với viết phiếu 1.1 → 2. 1.1 → 1.2 → B-12 → 3. TASK-031 → TASK-032 → RD-65, RD-64 → 4. Giai đoạn 3 theo backend.

## Quyết định khi viết TASK-051 (Bước 0)

Dữ kiện: backend `47385e4` trả lịch trình theo `itinerary-api.md` v0.11. `Activity` không có `version`, `position`, `kind`, `durationMinutes`, `backup`, `note`, `budgetVnd`. Route sửa chỉ có `PUT …/activities` (cả danh sách) và `PATCH` cố định. Trong khi đó app (TASK-028, 029) dựng theo RD `itinerary.md` v0.1-draft, có các route sửa từng thao tác. RD-63 còn đọc chuyến từ `AppState`, không qua repository.

- Ghi nhận: Sang chốt "làm handoff cho backend thêm" (field ghi chú, ngân sách, dự phòng) → handoff `docs/progress/cr-drafts/HANDOFF-backend-lich-trinh-rd.md`, BLOCKERS B-13. Không treo luật.
- Ghi nhận: Sang chốt "handoff cho backend thêm" (route sửa, xoá, hoàn tác, đổi dự phòng) → cùng handoff, mục B. Trong lúc chờ, TASK-051 cho hàm sửa trả lỗi "chưa hỗ trợ" (giả định, ghi ở TASK-051 §11).
- Ghi nhận: Sang chốt "Một phiếu 051, chuỗi 1/2" → TASK-051 = RD-63 + RD-57 đọc `GET` thật; phiếu 2/2 = sửa, viết khi backend có route.

- Task-review TASK-051: lần 1 NEEDS-FIX (thiếu map SP, AC-07 chưa kiểm được, nhánh RD-11 mơ hồ), sửa cả ba; lần 2 PASS.
- Ghi nhận: Sang chốt "ok duyệt, commit spec và mở PR" → travel-spec nhánh `app/spec/task-051`: `b6c5d58` spec(TASK-051) + master plan, `e0de5ef` ESC-005, `dd2c5dc` DECISIONS 23/12; PR #125. Chưa bump gitlink `specs/` ở travel-connect (chờ PR merge).
- Ghi nhận: Sang chốt gửi handoff qua issue travel-backend → issue #114 (tóm tắt mục A, B, link handoff, ESC-005). Ledger ở travel-connect PR #64.

- Ghi nhận: Sang chốt "Hạn mức lượt AI: GET /planner/quota và PLANNER_QUOTA_EXCEEDED, tính theo người dùng bỏ" → gạch khỏi việc cần backend làm: endpoint `GET /planner/quota`, mã `429 PLANNER_QUOTA_EXCEEDED`, giới hạn một lượt chạy theo người dùng (`api-contracts/README.md` nhóm B; `plan.md` §2.1, §2.7). Backend giữ giới hạn theo chuyến như `47385e4`. App không gọi `/planner/quota`; mã chỉ còn trong `lib/core/mock/mock_scenario.dart` (B-12). Không treo luật.

- Ghi nhận: Sang chốt "Bỏ khỏi phạm vi" + "Bỏ cả ba loại" + "Về theo chuyến" → bỏ hẳn hạn mức AI theo ngày cho cả ba loại: lên lịch (`/planner/quota`), trợ lý (`/assistant/quota`), quét hoá đơn. Bỏ luôn FR-LT-39, NFR-17, F-39 và phần hạn mức ở AD-08. Giới hạn một lượt chạy quay về **theo chuyến** (R-03.1), khớp backend `47385e4`. Sửa PRD, FL, USERFLOW, `api-contracts/`, design RD-28; thêm dòng DECISIONS ecosystem. Không treo luật.

## Còn mở

- Phiếu TASK-030–048 ghi "UI dữ liệu giả", vênh với quy ước 22/12 "lib/ không thêm giả, giả chỉ ở test/". Đề xuất: màn có backend thì nối thật; màn chưa có backend thì chờ. Chờ Sang chốt.

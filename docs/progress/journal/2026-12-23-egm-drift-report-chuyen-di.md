# 2026-12-23 · Thử EGM drift report cho luồng chuyến đi

Ghi nhận: Sang chốt "cài thử và chạy drift report luồng chuyến đi" → cài plugin `egm@egm` 0.2.0 (Apache-2.0, `google/elephant-goldfish-model`, phạm vi user, không phải package của app) và chạy `egm-drift-report` theo định dạng classic. Không treo hard rule nào; plugin là công cụ phát triển, không vào `pubspec.yaml`.

- Phạm vi: `docs/rd-spec/api-contracts/{trip,plan,itinerary}.md` so với `lib/` ở nhánh `app/feat/task-018` (affaa67).
- Cách chạy: làm tuần tự từng tài liệu theo `skills/egm-drift-report/SKILL.md`; không sửa code, không sửa spec. Báo cáo này chỉ đề xuất; việc sửa chờ người duyệt.
- Giới hạn: đối chiếu với contract nháp, không gọi backend staging. Mục nào ghi "backend chưa có" lấy theo dòng "Hiện trạng Backend" trong contract, chưa kiểm lại trên staging.
- Liên quan: kế hoạch nối backend `2026-12-23-plan-noi-backend-luong-chuyen.md`.

## Đối chiếu backend staging (23/12, Sang chốt "ok gọi staging kiểm from-narrative và huỷ lượt")

Gọi không kèm token thì mọi đường dẫn, kể cả đường dẫn bịa, đều trả `401 AUTH_TOKEN_MISSING`, nên không dùng mã HTTP để biết route có hay không. Danh sách route lấy từ `GET /v3/api-docs` của staging (công khai, 66 route). Không tạo hay đổi dữ liệu nào.

| Endpoint trong contract | Staging |
|---|---|
| `POST /trip/trips/from-narrative` (trip §2.3) | **Không có** |
| `POST /planner/plan-jobs/{jobId}/cancel` (plan §2.3) | **Không có** |
| `GET /planner/quota` (plan §2.7) | Không có |
| `PATCH /trip/trips/{tripId}` (trip §2.5) | Có |
| `GET /routing/destination-order` (trip §2.6) | Có |
| `GET /itinerary/trips/{tripId}/itinerary` (itinerary §2.1) | Có |
| `PATCH …/itinerary/activities/{activityId}` (itinerary §2.4) | Có |
| Thêm hoạt động (itinerary §2.3) | Staging khai `PUT …/itinerary/activities`, contract ghi `POST` |
| `PlanJobResponse` | Có `createdAt`, `startedAt`, `finishedAt`; không có `quotaCharged`, `quotaRefunded`, `source` |

Ghi nhận: Sang chốt "ok thêm blocker" → BLOCKERS B-14 (`from-narrative`), B-15 (`/cancel`), nhãn EXT. Không treo luật.

## docs/rd-spec/api-contracts/plan.md

*   **[High] Missing implementation**: tạo lượt không xử lý riêng `409 PLANNER_JOB_ALREADY_RUNNING` (mở lượt đang chạy, câu "AI đang lên lịch một chuyến khác…") và `429 PLANNER_QUOTA_EXCEEDED` (mở RD-01u, RD-62f).
    *   Design: `docs/rd-spec/api-contracts/plan.md:127-128` (§2.1, bảng lỗi)
    *   Code: hai mã chỉ có trong `lib/core/mock/mock_scenario.dart:28`; `lib/features/itinerary_options/state/plan_job_controller.dart` chỉ xử lý riêng `PLANNER_JOB_NOT_FOUND` (dòng 277) và `COMMON_IDEMPOTENCY_IN_PROGRESS`; grep `activeJobId`, `resetsAt` trong `lib/` không ra kết quả
    *   Priority: backend đã chặn một lượt chạy mỗi chuyến, nên người dùng bấm lại sẽ gặp lỗi chung thay vì được dẫn tới lượt đang chạy.
    *   Proposed action: Code change
*   **[Medium] Missing implementation**: chưa có nút Huỷ ở màn chờ và chưa gọi `POST /planner/plan-jobs/{jobId}/cancel`. Rule 04 cũng yêu cầu màn chờ AI "cho huỷ".
    *   Design: `docs/rd-spec/api-contracts/plan.md:187-210` (§2.3)
    *   Code: `PlannerApiPaths` ở `lib/features/itinerary_options/data/planner_api.dart:7-13` không có đường dẫn `/cancel`; `planning_screen.dart` chỉ hiện `PlanCancelled` (dòng 347), `cancel` ở dòng 132, 185 là huỷ hẹn giờ
    *   Priority: contract ghi backend (24ed059) chưa làm đường huỷ, nên app chưa thể dựng nút; hạ xuống Medium vì đang chờ bên kia. Staging 23/12 xác nhận chưa có route `/cancel`.
    *   Proposed action: Code change (sau khi staging có endpoint huỷ)
*   **[Medium] Missing implementation**: chưa gọi `GET /planner/quota` (§2.7), chưa sửa phương án chờ chọn (§2.8), và body tạo lượt luôn là `{}`, chưa gửi `adjustments` hay `extraNarrative` khi lên lịch lại.
    *   Design: `docs/rd-spec/api-contracts/plan.md:348-416`, §2.1 bảng request (dòng 88-89)
    *   Code: `planner_api.dart:20-25` gửi `body: const <String, dynamic>{}`; grep `quota` trong `lib/` chỉ thấy `mock_scenario.dart`
    *   Priority: thân `{}` vẫn chạy, nhưng màn "Bạn muốn đổi gì?" khi lên lịch lại không gửi được gì tới AI; journal kế hoạch 23/12 mục 1.5 đã xếp phần này vào phiếu B-12.
    *   Proposed action: Code change
*   **[Low] Missing implementation**: `PlanJobDto` thiếu `quotaCharged`, `quotaRefunded`, `source`, `createdAt`, `startedAt`, `finishedAt`; app chưa hiện "Lượt này không bị tính".
    *   Design: `docs/rd-spec/api-contracts/plan.md:420-436` (§3.1), quy tắc 2 của §2.2
    *   Code: `lib/features/itinerary_options/data/dto/plan_job_dto.dart:17-27`
    *   Priority: contract ghi backend chưa trả hai field quota, nên lúc này chưa có gì để đọc.
    *   Proposed action: Code change (khi backend có field)
*   **[Low] Intentional deviation**: app chờ tối đa 90 giây, contract chốt ngưỡng dừng 60 giây (backend 55 giây).
    *   Design: `docs/rd-spec/api-contracts/plan.md` §2.2 dòng "Khác GĐ1" (khoảng dòng 183)
    *   Code: `lib/features/itinerary_options/state/plan_job_controller.dart:22-24`
    *   Record: comment ở `plan_job_controller.dart:23` ("cộng dư cho mạng chậm. Suy luận, chưa đo (A2)")
    *   Priority: app chờ lâu hơn máy chủ nên không cắt sớm lượt thật; chỉ cần đo lại.
    *   Proposed action: Accept deviation
*   **[Low] Intentional deviation** (chiều ngược: code có, contract không): `MockPlanner` và nhánh dữ liệu giả của màn chờ vẫn nằm trong `lib/`.
    *   Design: plan.md không mô tả nguồn phương án giả
    *   Code: `lib/features/itinerary_options/data/mock_planner.dart`, `lib/core/mock/mock_scenario.dart`
    *   Record: BLOCKERS B-12 (Sang chốt 22/12 gỡ bằng phiếu riêng)
    *   Priority: đã có blocker theo dõi.
    *   Proposed action: Accept deviation

## docs/rd-spec/api-contracts/trip.md

*   **[High] Missing implementation**: chưa có `POST /trip/trips/from-narrative` (kể một câu ở RD-01), nên app cũng chưa đọc `narrative`, `destinationsPending`, `dataCoverage` của `Trip`.
    *   Design: `docs/rd-spec/api-contracts/trip.md:220-283` (§2.3), `trip.md:450-470` (§3.4)
    *   Code: grep `from-narrative`, `destinationsPending`, `dataCoverage`, `narrative` trong `lib/` đều không ra kết quả; `TripCreatedDto` chỉ đọc `id`, `version` (`lib/features/trip_create/data/dto/trip_input_dto.dart:46-50`)
    *   Priority: đây là lối vào chính ở Trang chủ theo luồng UF-03; journal kế hoạch 23/12 chưa xếp phiếu cho nó.
    *   Staging 23/12: không có route này, nên app chưa nối được; cần backend làm trước.
    *   Proposed action: Code change (sau khi backend có endpoint; trước đó báo Backend)
*   **[Medium] Missing implementation**: chưa sửa chuyến bằng `PATCH /trip/trips/{tripId}` kèm `version`, và chưa hỏi "Bỏ phương án đang có?" khi `planning` khác null.
    *   Design: `docs/rd-spec/api-contracts/trip.md:329-371` (§2.5)
    *   Code: `lib/core/shared/trip_list/data/trip_manage_api.dart` chỉ có `listTrips`, `getTrip` và xoá; grep `patch(` trong `lib/` chỉ ra `auth_api.dart` và `activity_detail_screen.dart`
    *   Priority: journal kế hoạch 23/12 mục 1.3 đã giao TASK-026 (PASS).
    *   Proposed action: Code change
*   **[Medium] Missing implementation**: chưa gọi `GET /routing/destination-order` khi có từ 2 điểm đến.
    *   Design: `docs/rd-spec/api-contracts/trip.md:372-416` (§2.6), luồng ở dòng 71
    *   Code: grep `destination-order` trong `lib/` không ra kết quả
    *   Priority: đã xếp ở mục 1.4 của journal kế hoạch (phiếu B-12).
    *   Proposed action: Code change
*   **[Low] Unexplained deviation**: comment trong code dẫn contract GĐ1 (`trip-api v0.2`, `itinerary-api.md v0.11`), trong khi CLAUDE.md lấy `docs/rd-spec/` làm nền.
    *   Design: `docs/rd-spec/api-contracts/trip.md:13` (kế thừa GĐ1 nhưng mỗi endpoint có dòng "Khác GĐ1")
    *   Code: `lib/features/trip_create/data/trip_create_api.dart:10`, `lib/features/itinerary_options/data/planner_api.dart:6`, `lib/features/itinerary_options/data/dto/plan_job_dto.dart:8`, `lib/core/shared/trip_list/data/trip_manage_api.dart:20`
    *   Priority: chỉ là chỗ dẫn nguồn, nhưng người đọc dễ tra nhầm bản cũ.
    *   Proposed action: Code change (sửa comment khi chạm file)

## docs/rd-spec/api-contracts/itinerary.md

*   **[High] Intentional deviation**: cả contract (19 endpoint) chưa nối backend; mọi bản build dùng `FakeItineraryRepository` trong bộ nhớ.
    *   Design: `docs/rd-spec/api-contracts/itinerary.md:74-500` (§2.1 → §2.19)
    *   Code: `lib/core/di/data_overrides.dart:126-133`; `planner_api.dart` gọi `itinerary/selection` nhưng bỏ thân `Itinerary` trả về (`_ignore`)
    *   Record: comment `data_overrides.dart:126-128` ("chưa có backend"); journal kế hoạch 23/12 mục 1.1, 1.2
    *   Priority: người dùng chọn phương án thật xong lại thấy lịch giả, và điều này trái quy ước "lib/ không giả" ngày 22/12. Staging 23/12 đã có `GET` lịch trình và `PATCH` hoạt động, nên câu "chưa có backend" ở `data_overrides.dart:126` đã cũ; thêm hoạt động trên staging là `PUT`, contract ghi `POST`.
    *   Proposed action: Accept deviation (tạm, tới khi phiếu 1.1 xong)

## Nhận xét về công cụ

- Đúng ý: báo cáo chỉ liệt kê chỗ lệch, có dẫn nguồn hai phía, và tách được chỗ đã có vết với chỗ chưa ai ghi.
- Chỗ mới so với journal kế hoạch 23/12: §2.3 `from-narrative`, xử lý `409`/`429` khi tạo lượt, comment còn dẫn contract GĐ1.
- Hạn chế: chỉ so với contract nháp. Memory dự án yêu cầu đối chiếu backend staging, nên mục "backend chưa có" cần gọi staging để xác nhận.

# 2026-12-22 — TASK-022: phương án AI thật ở RD-62

Ghi nhận: Sang chốt "nối AI tạo lịch trình với backend staging", phạm vi "Chỉ TASK-022", nơi làm "Worktree mới từ main" → làm TASK-022 cỡ M (rule 11) trên nhánh `app/feat/task-022` tách từ `origin/main` d6b8dca, worktree `../travel-connect-task-022`. Treo hard rule #1 theo rule 11 (phiếu gọn, tự soát 5 cổng, không `/task-review` riêng).

## Bối cảnh

- Trên `main` đã có TASK-020 (danh mục điểm đến), TASK-025 (`POST /trip/trips`), TASK-021 (`POST plan-jobs` + hỏi trạng thái 2 giây).
- Lượt AI `succeeded` vẫn mở RD-62 với phương án giả `MockPlanner`, cắt theo `optionCount` (TASK-021 Q3 (a)); `jobId` đã giữ.
- TASK-022 theo kế hoạch 21/12: `GET /planner/plan-jobs/{id}/options`, `POST .../options/{optionId}/report`, `POST /itinerary/trips/{id}/itinerary/selection`.
- TASK-023 (đọc lịch từng ngày từ máy chủ) ngoài phạm vi; đụng TASK-028.

## Quyết định sau phiếu nháp gọn (22/12)

Phiếu nháp gọn tự soát 5 cổng: 4 PASS, cổng ngưỡng M FAIL (13 file viết tay + 2 file sinh, ngưỡng M ≤12).

- Q1 Ghi nhận: Sang chốt "Phương án 1/2/3" → tên thẻ đánh số theo `rank`, không xin field (backend `PlanOptionService.toPlanOption` và `itinerary-api.md` §3.2 không có tên).
- Q2 Ghi nhận: Sang chốt "Hiện chữ theo PRD" → `kind = alternative` hiện nhãn và từng vi phạm theo AC-AI-20.7, 20.8 bằng component có sẵn. Treo rule 08 §1 (chưa có mockup) cho riêng trạng thái này.
- Q3 Ghi nhận: Sang chốt "Chép vào máy" → sau `201`/`200` selection vẫn gọi `savePlan` với phương án đã map để RD-63 có lịch; bỏ khi làm TASK-023.
- Q4 Ghi nhận: Sang chốt "Nâng L" → viết lại FRS 12 mục, chạy `/task-review` riêng, chỉ code khi PASS. Không còn treo hard rule #1 theo rule 11 cho phiếu này.

## Task-review lần 1 (22/12): NEEDS-FIX

Không có BLOCKER (J, K, L, M, N đạt). Cần sửa:
1. C/E: AC-AI-20.5 (`PRD.md:371`) ghi chọn xong "mở RD-63"; design RD-62 "Đi vào và đi ra" và code hiện tại về Trang chủ. Phiếu theo design mà không ghi xung đột (CLAUDE.md: vênh thì theo PRD). Cần Sang chốt.
2. G/K: 410 — design §Trạng thái ghi hành động "Mở lại chuyến"; phiếu ghi "Về Trang chủ", không nêu lý do.
3. C: `isIncomplete` có trong bảng field nhưng không nói nhãn "Ước tính chưa đủ" (MASTER bảng nhãn) hiện ở đâu.
4. C: thiếu bảng `CostCategory` → chữ (MASTER `CostSummary`: di chuyển, nơi ở, ăn uống, vé tham quan, gửi xe, dự phòng).
5. H: `TRIP_NOT_FOUND` ghi messageVi "theo `trip-api.md`" nhưng chưa trích chữ.

## Chốt sau review lần 1 (22/12)

- Q5 Ghi nhận: Sang chốt "Mở RD-63 theo PRD" → chọn xong mở RD-63 (AC-AI-20.5). Design RD-62 "Đi vào và đi ra" cần sửa bằng commit `design(rd-62)` riêng.
- Q6 Ghi nhận: Sang chốt "Mở lại chuyến" → 410 và `PLANNER_JOB_NOT_FOUND` mở RD-11 theo design.
- Đã sửa 5 điểm review lần 1 trong phiếu (§3, §4, §6, §7, §9, §10, §11).

## Task-review lần 2 (22/12): PASS

A–N đạt. Ghi chú: A4 thêm cạnh import `itinerary_options → trips` (mở RD-11), trái rule 03 luật 3 như các cạnh đã có (`itinerary_options → itinerary`, `trip_create → trips`); không đổi cấu trúc. Review do cùng phiên viết phiếu chạy, chưa phải phiên độc lập như CLAUDE.md đề xuất.

## Duyệt phiếu, PR spec (22/12)

Ghi nhận: Sang chốt "duyệt, commit spec rồi mở PR" → phiếu TASK-022 đã duyệt. Repo travel-spec, nhánh `app/spec/task-022` từ `origin/main` e6d4bb9: `66bf4f7 design(rd-62)` (chọn xong mở RD-63, theo Q5, rule 08 "đổi luồng sửa design trước"), `71ccc73 spec(TASK-022)`. PR travel-spec #121. Gitlink `specs/` ghim sau khi PR spec merge.

## Thi công — chốt giữa chừng (22/12)

- Ghi nhận: Sang chốt "Đổi thành options rỗng" → Type B `test/features/itinerary_options/plan_job_controller_test.dart:176`: sau `succeeded` của lượt máy chủ, `job.options` rỗng (RD-62 tự tải phương án thật, FR-T022-1). Treo hard rule #3 cho riêng dòng này.
- Ghi nhận: Sang chốt "Chỉ thêm override" → test cũ mở RD-62 với lượt có `jobId` chỉ được thêm override `planOptionsRepositoryProvider` giả, không đổi giá trị kỳ vọng. File chạm thêm ghi vào §12 bằng commit spec bổ sung.
- Ghi nhận: Sang chốt "Dùng money() có sẵn" → RD-62 hiện tiền bằng `money()` (hậu tố ₫); lệch với MASTER §8 ("đ") là BUG-020, đã sửa ở PR app #43 (787f507); nhánh dựng lại trên `main` đó nên RD-62 hiện "đ". Ledger BUG-020 trùng soạn trong phiên này đã bỏ.

## Thi công — kết quả (22/12)

- RD-62 đọc `GET .../options` qua `planOptionsControllerProvider(jobId)`; chọn gọi `POST .../itinerary/selection` (giữ key theo phương án), Ok thì `savePlan` rồi mở RD-63; báo gọi `POST .../report` (key mới mỗi lần, lý do trống gửi null). 410/`PLANNER_JOB_NOT_FOUND` hiện messageVi + "Mở lại chuyến" (RD-11).
- Provider tắt tự thử lại (`retry: null`) như `bootstrap.dart`; danh sách rỗng hiện như lỗi có Thử lại. Snackbar mới gỡ snackbar đang hiện để "Đã lưu lịch trình." không phải chờ.
- Test cũ chạm thêm: `test/features/itinerary_options/planning_screen_remote_test.dart` chỉ thêm `_FakeOptions` + override (chốt "Chỉ thêm override"); ghi vào §12 bằng commit spec bổ sung.
- Kiểm: `flutter analyze` No issues · `flutter test` +824 ~18 All passed · `check-coverage.sh` toàn hệ 91.9%, tạo chuyến 96.4%, hồ sơ và xoá tài khoản 93.7%.

## Review lần 1 (22/12): NEEDS-FIX → đã sửa

- Thêm test: TC-05/06 trên màn (vượt ngân sách kèm số tiền, ước tính chưa đủ, liên tỉnh, chưa gồm, tạm tính 1 người); TC-12 (b) tải gặp `PLANNER_JOB_NOT_FOUND`; TC-12 (c) báo gặp 410.
- Sửa: đang gửi Chọn thì khoá X và "Lên lịch lại" (bấm X giữa chừng: máy chủ đã chọn mà máy không chép). Test đỏ trước rồi sửa.
- Giới hạn đã biết, không sửa trong phiếu: khung xương dùng `Skeleton` chung, chưa vẽ ba thẻ; chuỗi "Phương án N", "Tạm tính 1 người", "cho N người", "Ngày N" viết trong mapper/màn, chưa qua L10n; "Còn N ngày nữa" tính từ `days.length` (contract bảo đảm bằng `calendarDays`); 422 `PLANNER_REPORT_REASON_TOO_LONG` hiện câu chung của lỗi, chưa đọc fieldError; `PLANNER_OPTION_NOT_FOUND` khi báo hiện trong tấm, không phải snackbar.

## Review lần 2 (22/12): APPROVE

`git diff 3c857ba..9e0ac37`. Ghi chú nhỏ, chưa sửa: nút back Android/cử chỉ vuốt vẫn rời RD-62 khi đang gửi Chọn (chưa có `PopScope`), rơi vào ca máy chủ đã chọn mà máy chưa chép. Test TC-05/06 trên màn dựng `PlanOption` tay, chưa nối DTO → màn. Suite cuối: +828 ~18 All passed.

## Quy ước không giả/mock (22/12)

- Lời người dùng: "không thêm cái gì giả hay mock cho toàn dự án cái nào conflict thì hỏi Sang".
- Ghi nhận: Sang chốt "Giữ fake chỉ trong test/" → `lib/` không thêm dữ liệu giả/chế độ mock; repository/adapter giả trong `test/` của TASK-022 giữ nguyên.
- Ghi nhận: Sang chốt "Mở phiếu riêng gỡ mock" → `MockPlanner` và luồng `!_remote` ở RD-62 giữ nguyên trong TASK-022, ghi BLOCKERS B-12.
- Ghi nhận: Sang chốt "Commit và đẩy lên PR #121" → commit spec bổ sung §12 (`test/features/itinerary_options/planning_screen_remote_test.dart`) trên `app/spec/task-022`.

- PR #121 đã merge trước khi đẩy bổ sung §12 (92499d7). Ghi nhận: Sang chốt "Mở PR spec mới" → PR travel-spec #124. Gitlink `specs/` ghim sau khi #124 merge.
- Nhánh app dựng lại trên `origin/main` 787f507 (có BUG-020 đã sửa ở PR #43), bỏ ledger BUG-020 trùng của phiên này.

## Còn mở

- Chưa có tài khoản thử staging để gọi có token (giống TASK-021 Q10). Shape thật của options/selection chỉ kiểm được khi có token.

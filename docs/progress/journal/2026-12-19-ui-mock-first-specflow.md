# 2026-12-19 · app/feat/ui-nen-mock · Dựng UI từ prototype RD, mock trước, theo SpecFlow

- Ghi nhận: **Sang chốt** dựng UI Flutter từ prototype RD, chạy bằng mock trước, đổi sang backend bằng một công tắc; đi đúng quy trình SpecFlow ("theo specflow").
- Câu chốt nguyên văn (19/12):
  - Phạm vi đợt đầu: "Khung + luồng lõi" ⇒ khung app, thanh điều hướng đáy, RD-01 → RD-31 → RD-61 → RD-62 → RD-63.
  - Icon: "Thêm phosphor_flutter" ⇒ **treo hard rule #5 cho đúng package này** (00-authority §C). Cùng lượt TASK-002: ghim version, thêm dòng `02-tech-stack.md`, nêu license và tình trạng bảo trì.
  - Mock: "Repository giả đọc JSON fixture" ⇒ domain có interface repository; bản giả đọc JSON theo contract đã ghim, parse bằng cùng DTO với bản thật; đổi bằng `--dart-define=API_MODE=mock|remote` ở một provider gốc (ADR-E07).
  - Nơi viết phiếu: "Worktree travel-spec riêng" ⇒ phiếu ở `afp-app/docs/specs/tasks/` của `travel-spec`, nhánh `app/spec/task-NNN-<slug>`, `/task-review` PASS, PR `(app)`; merge xong mới ghim commit `specs/` ở repo này rồi `/implement-task`.
  - Thứ tự: "Nền trước, màn sau" ⇒ TASK-002 nền kiến trúc dữ liệu (foundation, chạy trước cổng theo WORKFLOW §5) + CH-001 2/6→6/6 component; sau đó một phiếu cho mỗi màn RD-01, RD-31, RD-61+62, RD-63.
  - Việc dở của đợt setup frontend (`lib/main.dart`, `test/widget_test.dart`, `lib/core/app/`, `lib/features/`, journal `2026-12-19-setup-frontend.md`): "Để nguyên, không đụng". **Đã thay** cùng ngày bằng "Bỏ file dở, lấy bản ui-v2", xem `2026-12-20-master-plan-ui-mock.md`.
- Luật bị treo: hard rule #5 chỉ cho `phosphor_flutter`. Không treo #1 (vẫn chờ phiếu TASK), #2, #4, #6.
- Sang chốt nguồn phiếu: "sửa tài liệu mới nhất lấy ở rd-spec" ⇒ mọi phiếu lấy căn cứ ở `docs/rd-spec/` bản mới nhất: PRD v0.8 (FR, NFR-01 → 17), FEATURE-LIST v1.6, USERFLOW v1.1, TECH-ARCHITECTURE v0.3, contract nháp `api-contracts/` (`trip.md`, `plan.md`, `itinerary.md` v0.1-draft). Bản mới nhất đang ở nhánh `spike/rd-01-ngan-sach-so-tien` (commit `1b49379`), chưa merge `main`; phiếu ghim commit đó. Không dùng `afp-app/docs/specs/PRD.md` và contract GĐ1 (`trip-api.md`, `itinerary-api.md`) làm nguồn, chỉ tra lịch sử.
- Sửa so với plan ban đầu: ADR-E07 Decision 5 đòi repository giả chỉ nằm ở bản `dev`, không vào `staging`/`prod` ⇒ không đổi bằng `--dart-define=API_MODE`; đổi bằng entrypoint: `lib/main_dev.dart` gắn bản giả + fixture chỉ khai cho flavor `dev`, `lib/main.dart` gắn bản thật.
- Sang duyệt tách phần nền thành chain `CH-002-nen-du-lieu` (3 phiếu): TASK-002 nền gọi dữ liệu · TASK-003 JobPoller · TASK-004 khung điều hướng (ghim `go_router`, `flutter_localizations`, `phosphor_flutter`).
- Còn lại: viết TASK-002 → 004 bằng `/task-write`, chạy `/task-review`. Rủi ro: cổng §5 điều kiện 3 cần PRD đã merge `main`; contract RD còn `draft`, chưa vào `registry.md` ⇒ `/task-review` có thể chặn phiếu màn (không chặn phiếu nền `foundation`).

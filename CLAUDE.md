# afp-app — Claude Code context

## Project
- AI Travel Planner — ứng dụng Android cho du khách lập lịch trình trong nước, điểm đến là mọi nơi ở Việt Nam, dữ liệu nạp dần (R-11.1) · bắt buộc phát hành Google Play
- Phạm vi (chốt 17/12/2026): `docs/rd-spec/` là nền — `FEATURE-LIST.md` (FL v1.6, 90 mã F) · `USERFLOW.md` (v1.2) · `PRD.md` (v0.9, 88 FR); khi vênh nhau theo PRD. Không chia giai đoạn, mỗi yêu cầu một mức MoSCoW. GĐ1/GĐ2/GĐ3 và `PRD-GDn` cũ trong `specs/` chỉ để tra lịch sử. Phát hành Google Play vẫn bắt buộc
- Specs: `docs/rd-spec/{FEATURE-LIST,USERFLOW,PRD}.md` + `api-contracts/` (nháp) · cũ: `specs/afp-app/docs/specs/PRD.md` · `architecture.md` · `TEST_PLAN.md` · `RELEASE-GOOGLE-PLAY.md` · `tasks/` · design: `specs/afp-design/app/`
- Vẽ hoặc soát mockup (`spikes/design`): đọc `DESIGN.md` ở gốc trước — màu, chữ, component, nhãn. Giá trị màu/phông là đề xuất; mã app lấy token theo MASTER (rule 08)
- Nguyên tắc: AI đề xuất, người dùng quyết định · hiện rõ dữ liệu thiếu ("chưa xác định", "chưa gồm", "ước tính chưa đủ") · không tự đổi lịch trình

## Ecosystem
- Thuộc `specs/afp-ecosystem` — toàn cảnh `prd/ECOSYSTEM-PRD.md`, PRD giai đoạn `prd/PRD-GDn.md`, nghiệp vụ gốc `specs/Docs-BA/`
- CONSUMER contract trong `specs/afp-ecosystem/api-contracts/` — không parse field ngoài contract, thiếu field ⇒ ESCALATION, không tự chế
- Không gọi thẳng dịch vụ AI, dữ liệu địa điểm, email — chỉ qua Backend (ngoại lệ chốt ở ADR-E05/E06: bản đồ hiển thị, đăng nhập Google)

## Rules — tự nạp từ `.claude/rules/`, KHÔNG `@import`
- 🔴 `00-authority.md` thắng khi xung đột — chủ dự án chốt tại chỗ = đã duyệt, agent ghi vết rồi làm tiếp
- `01` hard rules · `02` stack (✅ E01, E05, E06 — đăng nhập phương án A) · `03` cấu trúc · `04` quy ước · `05` lệnh · `06` commit · `08` design · `09` ecosystem · `10` không ghi AI/agent là người làm · `11` quy trình theo cỡ S/M/L · `12` báo tiến độ kanban cục bộ · `13` mọi việc cập nhật lên dashboard nối API

## Quy trình — chọn cỡ trước (rule 11)
- Ngưỡng từng cỡ và dấu hiệu L: chỉ xem rule 11
- **S**: AC trong journal → TDD → kiểm → PR
- **M**: `/task-write` → `/task-review` (PASS) → `/implement-task` → agent `reviewer` → `/finish-task`
- **L**: `/task-write` → `/task-review` (PASS) → `/implement-task` → agent `reviewer` → `/finish-task`
- bug: `/fix-bug` · bản build: `/deploy` · skill superpowers gắn vào từng bước, xem rule 11
- Quy trình đầy đủ: `specs/docs/specflow/WORKFLOW.md` · thay đổi: `specs/docs/specflow/NEW-FEATURE-WORKFLOW.md`

## Phân công model

- **GPT-6.2 Sol** (ưu tiên High nếu có) phụ trách `/task-write` và `/task-review`. Đối chiếu PRD, luồng người dùng và API contract. Ghi rõ phạm vi, phụ thuộc, tiêu chí nghiệm thu, trường hợp biên và cách kiểm thử.
- **GPT-6.3 Astra** (ưu tiên Pro, sau đó Medium) phụ trách `/implement-task`, `/fix-bug`, refactor phức tạp và `/finish-task`. Có thể dùng Astra để phân tích các quyết định kiến trúc phức tạp.
- Cỡ M, L chỉ triển khai sau khi task đạt PASS ở `/task-review`. Cỡ M, L ưu tiên một phiên riêng cho mỗi task. Giữ nguyên nghiệp vụ đã duyệt, báo blocker nếu thiếu trường trong API contract.
- Sau khi chạy phân tích tĩnh và kiểm thử, ưu tiên **Sol** cho vai trò `reviewer` trong phiên độc lập. Nếu review chưa đạt, Astra sửa lỗi và kiểm thử lại trước khi gửi review tiếp. Chỉ chạy `/finish-task` khi review đạt PASS.

## Tham khảo mã nguồn mở
- For unfamiliar or complex features, research existing open-source projects on GitHub before implementing. Compare their approaches, architecture, licenses, and trade-offs. Choose the most suitable solution for the current project instead of reinventing the wheel.

## Nhóm việc hiện tại
- Nền (GĐ1): ADR-E01/E05/E08 · khung app đăng nhập + tạo chuyến đi · bản APK thử (staging) · audit harness
- Blockers: `docs/progress/BLOCKERS.md`

## Nối với spec (ESC-002)
- Mã ở repo này; spec ở `specs/` = submodule `travel-spec`, **chỉ đọc**, mỗi TASK ghim một commit spec
- Đã gắn submodule `specs/` (trỏ `travel-spec`, chỉ đọc). Cập nhật spec: `git submodule update --remote specs`, rồi commit gitlink để ghim commit spec cho TASK

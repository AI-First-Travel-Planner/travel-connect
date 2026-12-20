# 2026-12-20 · app/feat/ui-nen-mock · Master plan task theo tính năng, giữ UI ui-v2, mock trước

Người chốt: Sang (chủ dự án).

## Câu chốt nguyên văn (20/12)

> "thực hiện từ 2 và 3 ghi vết và chia task, yêu cầu dựa trên travel-connect và thư mục rd-spec làm gốc không lấy travel-spec làm nguồn không lấy mấy cái ADR tôi sẽ đọc backend để update sau. ghi task vào afp-app/docs/specs/tasks trước đó xóa các file trong này.
> 1. Lên Master plan các task theo tính năng để code màn. Yêu cầu hiện tại mock data và chỉ cần đổi provider sang backend dễ dàng
> 2. Task phải theo quy trình specflow và với lên task thì sử dụng opus medium, còn code thì sonet high
> 3. Sử dụng các skill và agent để code về chức năng hay nghiệp vụ đó chuẩn, có comment không bị AI"

Trả lời câu hỏi cùng lượt: nơi ghi phiếu "Worktree travel-spec"; xoá file "Giữ _TEMPLATE.md, xoá còn lại".

## Ghi nhận và việc làm

- Ghi nhận: Sang chốt **giữ code ui-v2 (merge `b819858`) làm nền giao diện**, không viết lại; việc tiếp theo là tách tầng data/state/domain theo từng feature và dựng các màn còn thiếu, chạy bằng dữ liệu giả.
- Nguồn căn cứ của phiếu: **chỉ `docs/rd-spec/`** (PRD v0.8, FEATURE-LIST v1.6, USERFLOW v1.1, TECH-ARCHITECTURE v0.3, `api-contracts/` v0.1-draft) và mã hiện có ở repo `travel-connect`. Không lấy PRD, contract, registry của `travel-spec` làm nguồn.
- **Không căn cứ ADR** trong phiếu. Sang sẽ đọc backend rồi cập nhật sau. Cột ADR ở §2 phiếu ghi "không căn cứ (Sang chốt 20/12)".
- Nơi ghi phiếu: worktree `C:\Users\SF\project\travel-spec-task-002\afp-app\docs\specs\tasks\` (repo travel-spec, nhánh riêng, chưa push). Xoá `TASK-001.md` (phiếu nền design system đã làm xong, còn trong lịch sử git) và bản nháp `TASK-002.md`; giữ `_TEMPLATE.md`.
- Đánh số phiếu mới từ **TASK-002**, không dùng lại TASK-001 vì commit `feat(TASK-001)` đã có trong lịch sử repo này.
- Viết phiếu: model Opus, effort medium. Code: model Sonnet, effort high. Mỗi phiếu qua `/task-write` → `/task-review` PASS → `/implement-task` → agent `reviewer` + `ecc:flutter-reviewer` → `/finish-task`.
- Comment trong mã viết như người trong team viết: ngắn, nói vì sao, tiếng Việt có dấu; không ghi công AI (rule 10).

## Luật và cổng bị treo

- Cổng WORKFLOW §5 "ADR liên quan phải `Accepted`": **treo** cho các phiếu của master plan này.
- Cổng `/task-review` mục B, D, J đối chiếu `specs/afp-ecosystem/api-contracts/` + `registry.md`: **đổi nguồn đối chiếu** sang `docs/rd-spec/api-contracts/` (bản nháp). Field màn cần mà contract nháp chưa có vẫn ghi §11, không tự chế (rule 09 giữ).
- Không treo: hard rule #1 (vẫn code theo phiếu), #2, #3, #6, #7, #8; rule 08 (ảnh máy thật). Hard rule #5 vẫn chỉ nới cho `phosphor_flutter` (journal 19/12); package trong danh sách rule 02 ghim ở phiếu nền.

## Thay quyết định cũ

- Journal `2026-12-19-ui-mock-first-specflow.md` dòng "Việc dở … Để nguyên, không đụng" đã bị thay bằng câu Sang chốt 19/12 "Bỏ file dở, lấy bản ui-v2": đã `git restore lib/main.dart test/widget_test.dart`, xoá `lib/core/app/travel_connect_app.dart`, `lib/features/home/presentation/home_page.dart`; merge `origin/app/feature/ui-v2` (`b819858`) và `origin/spike/rd-01-ngan-sach-so-tien` (`9c3e46d`).
- Sau merge: `flutter analyze` sạch, `flutter test` 248 qua, `flutter build apk --flavor dev --debug` thành công, `check-android.sh devDebug` đạt. Chưa chạy trên máy thật (giả lập không boot, chờ điện thoại USB).
- Chain `CH-002-nen-du-lieu` (TASK-002 → 004) của journal 19/12 thay bằng master plan `_MASTER-PLAN.md` trong thư mục phiếu.

## Đổi cách chạy (20/12, cùng ngày)

- Sang chốt: "ngưng tôi muốn viết phiếu này xong, làm xong mới viết phiếu tiếp theo và làm" ⇒ làm **tuần tự từng phiếu**: viết TASK-002 → `/task-review` PASS → duyệt → code → review → đóng, rồi mới viết phiếu kế tiếp theo thứ tự master plan. Đã dừng các agent viết TASK-003 → 017 (chưa ghi file nào). Bảng phiếu trong `_MASTER-PLAN.md` giữ làm lộ trình, viết dần.

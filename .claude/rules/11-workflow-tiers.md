# 11 — Quy trình theo cỡ S/M/L

> Sang chốt 22/12/2026 theo `00-authority` §A–§C; vết ở `docs/progress/journal/2026-12-22-quy-trinh-theo-co.md`.
> 22/12: bỏ phiếu gọn cho cỡ M, `/task-write` trả về bản cũ; M viết phiếu FRS và qua `/task-review` như L (phần `/task-review` cho M chờ Sang xác nhận ở PR #42).
> Đây là quyết định đứng, không phải code "trái rule": đừng sửa ngược: S không phiếu; M, L phiếu FRS + `/task-review`.
> Ngưỡng cỡ chỉ ghi ở file này; file khác dẫn chiếu, không chép lại.

## Chọn cỡ trước khi làm (nói một câu: "Cỡ M vì …")

| Cỡ | Khi nào | Phiếu | Review |
|---|---|---|---|
| **S** | Sang hoặc Nhi nêu việc tại chỗ: bug nhỏ, đổi chữ/màu/khoảng cách; ≤3 file; không màn mới; không chạm contract; không có dấu hiệu L | Không. 3–6 dòng AC (EARS) ghi journal hoặc `BUG-NNN.md` **trước khi code** | Trên PR |
| **M** | Tính năng thường: ≤1 màn, ≤3 endpoint, ≤12 file, không chạm contract, không có dấu hiệu L | Phiếu FRS đầy đủ (`/task-write`) + `/task-review` PASS | Agent `reviewer` 1 lần, đọc diff + AC |
| **L** | Có ít nhất một dấu hiệu L (dưới) | Phiếu FRS đầy đủ (`/task-write`) + `/task-review` PASS | Agent `reviewer` + PR |

**Chạm contract** = cần thêm, đổi, hoặc thiếu field/endpoint/mã lỗi so với contract đang ghim. Gọi endpoint có sẵn với field có sẵn không tính là chạm.

**Dấu hiệu L** (một cái là đủ):
- chạm contract · kiến trúc/ADR · nhiều hệ
- đăng nhập, phiên, token, kho bảo mật · xoá tài khoản · luồng tạo chuyến đi (ngưỡng coverage 85%)
- `AndroidManifest.xml`, Data safety, Gradle, ký app, flavor · thêm hoặc ghim package
- lưu cục bộ · quyền máy (camera, vị trí, thông báo) · chỗ ghi log có thể chứa email, token, vị trí

Không chắc ⇒ chọn cỡ lớn hơn. Đang làm mà lộ ra dấu hiệu L ⇒ dừng, nâng cỡ.

## Từng cỡ chạy gì (kèm skill superpowers)

- **S**: `superpowers:systematic-debugging` (nếu là bug) → `superpowers:test-driven-development` → `superpowers:verification-before-completion` → commit → PR.
- **M**: `superpowers:brainstorming` chỉ khi yêu cầu mơ hồ → `/task-write` → `/task-review` (PASS) → `/implement-task` dùng `superpowers:test-driven-development` → `superpowers:requesting-code-review` (agent `reviewer`) → `superpowers:receiving-code-review` → `/finish-task` dùng `superpowers:finishing-a-development-branch`.
- **L**: như M, thêm `superpowers:writing-plans` + `superpowers:subagent-driven-development` khi task nhiều phần, `superpowers:using-git-worktrees` khi chạy song song.

## Luật được treo cho S và M
- #1 (§A): S không phiếu **chỉ khi Sang hoặc Nhi nêu việc**; agent tự phát hiện việc ⇒ hỏi người quyết hoặc đi cỡ M. M, L giữ nguyên (phiếu FRS + `/task-review`).
- #2 (§B): S, M được gộp test và code vào một commit `feat(`/`fix(`, **vẫn viết test trước và thấy đỏ trước khi code**. Fix bug vẫn kèm test tái hiện.
- #4 (§C): S được làm nhiều việc trong một phiên; mỗi việc một commit + một ledger.
- Cỡ L: #1, #2, #4 giữ nguyên văn.

## Không đổi (§D)
#3 giá trị test · #5 dependency · #6 kiến trúc/contract · #7 ledger · #8 chỉ qua PR · quyền riêng tư · Google Play.
Superpowers khác rule dự án ⇒ rule dự án thắng (ví dụ: brainstorming muốn ghi file design ⇒ ghi vào journal, không tạo thư mục mới).

## Tiết kiệm token
- Đọc phần cần đọc của contract/design (grep theo endpoint, mục), không đọc nguyên file.
- Phiếu M, L: mục 5 chỉ trích endpoint/field dùng tới (task-write mục 5), không chép nguyên contract.
- Reviewer đọc `git diff` + AC của phiếu, không đọc lại toàn bộ nguồn.

# 11 — Quy trình theo cỡ S/M/L

> Sang chốt 22/12/2026 theo `00-authority` §A–§C; vết ở `docs/progress/journal/2026-12-22-quy-trinh-theo-co.md`.
> Đây là quyết định đứng, không phải code "trái rule": đừng sửa ngược về quy trình 5 bước.

## Chọn cỡ trước khi làm (nói một câu: "Cỡ M vì …")

| Cỡ | Khi nào | Phiếu | Review |
|---|---|---|---|
| **S** | Bug nhỏ, đổi chữ/màu/khoảng cách, ≤3 file, không chạm contract, không màn mới | Không. 3–6 dòng AC (EARS) trong journal hoặc `BUG-NNN.md` | Trên PR |
| **M** | Tính năng thường: ≤1 màn, ≤3 endpoint đã có trong contract, ≤12 file | Phiếu gọn ≤6 KB (`/task-write` chế độ gọn), tự soát ngay trong bước viết | Agent `reviewer` 1 lần, đọc diff + AC |
| **L** | Chạm hoặc thiếu field contract, kiến trúc/ADR, nhiều hệ, lưu cục bộ, quyền máy, xoá tài khoản | Phiếu FRS 12 mục + `/task-review` riêng | Agent `reviewer` + PR |

Không chắc ⇒ chọn cỡ lớn hơn. Đang làm mà lộ ra dấu hiệu cỡ L ⇒ dừng, nâng cỡ.

## Từng cỡ chạy gì (kèm skill superpowers)

- **S**: `superpowers:systematic-debugging` (nếu là bug) → `superpowers:test-driven-development` → `superpowers:verification-before-completion` → commit → PR.
- **M**: `superpowers:brainstorming` chỉ khi yêu cầu mơ hồ → `/task-write` (gọn) → `/implement-task` dùng `superpowers:test-driven-development` → `superpowers:requesting-code-review` (agent `reviewer`) → `superpowers:receiving-code-review` → `/finish-task` dùng `superpowers:finishing-a-development-branch`.
- **L**: như M, thêm `/task-review` trước khi code, `superpowers:writing-plans` + `superpowers:subagent-driven-development` khi task nhiều phần, `superpowers:using-git-worktrees` khi chạy song song.

## Luật được treo cho S và M
- #1: S không cần phiếu; M dùng phiếu gọn. L giữ nguyên.
- #2: S, M được gộp test và code vào một commit `feat(`/`fix(`, **vẫn viết test trước và thấy đỏ trước khi code**. Fix bug vẫn kèm test tái hiện.
- #4: S được làm nhiều việc trong một phiên; mỗi việc một commit + một ledger.

## Không đổi (§D)
#3 giá trị test · #5 dependency · #6 kiến trúc/contract · #7 ledger · #8 chỉ qua PR · quyền riêng tư · Google Play.
Superpowers khác rule dự án ⇒ rule dự án thắng (ví dụ: brainstorming muốn ghi file design ⇒ ghi vào journal, không tạo thư mục mới).

## Tiết kiệm token
- Đọc phần cần đọc của contract/design (grep theo endpoint, mục), không đọc nguyên file.
- Phiếu M **dẫn chiếu** contract/design page (`file §mục`), không chép lại field.
- Reviewer đọc `git diff` + AC của phiếu, không đọc lại toàn bộ nguồn.

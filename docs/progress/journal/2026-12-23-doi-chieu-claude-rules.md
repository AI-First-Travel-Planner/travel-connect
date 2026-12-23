# 2026-12-23 · Đối chiếu thay đổi chưa commit ở `.claude/` và rule

Ghi nhận: Sang chốt "commit .claude và rule thành PR riêng", sau đó "kiểm tra ai làm, ghi journal theo specflow" → đối chiếu từng file với `origin/main` (`11ab65a`) trước khi commit. Không treo luật nào. Cỡ S: chỉ chạm rule và hướng dẫn công cụ, không chạm code app hay contract; 3 file nội dung (rule 12, AGENTS.md, CLAUDE.md), không tính journal này vì là ledger.

## AC (EARS)

- Khi một phiên làm TASK-NNN hoặc BUG-NNN và repo có `scripts/kanban/server.mjs`, phiên đó phải báo bước bằng `report` ở đầu phiên, khi đổi bước, sau kiểm thử/review và khi dừng.
- Trước mỗi bước và trước khi ghi tệp, phiên phải chạy `check`; nếu kết quả là PAUSE (mã 3) thì phải dừng ở điểm an toàn cho tới khi `check` trả CONTINUE.
- Nếu không có `server.mjs` hoặc không có Node, phiên phải bỏ qua rule 12 và làm việc như bình thường.
- Bản báo không được chứa thông tin nhạy cảm hay nội dung hội thoại.
- `AGENTS.md` phải trỏ phiên Codex tới rule 12, vì Codex không tự nạp `.claude/rules/`.

## Nguồn gốc

Thư mục `travel-connect` dùng chung cho nhiều phiên, cùng git user `Sang-Dev-IT`, nên git không cho biết phiên nào sửa file. Căn cứ dưới đây lấy từ giờ sửa file, journal đã ghi và mã blob trong lịch sử git.

| Nhóm | File | Nguồn | Xử lý |
|---|---|---|---|
| A · Bảng tiến độ kanban | `.claude/rules/12-kanban.md` (22/12 15:58), một dòng ở `AGENTS.md` (17:01) | Việc kanban 22/12, Sang chốt "làm hết" và "ok làm hết" (`2026-12-22-kanban-control.md`, `2026-12-22-kanban-mission.md`, hai file này nằm ở PR #49). Chưa commit ở nhánh nào | Đưa vào PR này |
| B · Bỏ phiếu gọn cho cỡ M | `rules/11-workflow-tiers.md`, `CLAUDE.md`, `skills/{implement-task,task-review,task-write}/SKILL.md` (18:23) | Việc "quy trình theo cỡ", Sang chốt "trả task-write lại như cũ" (`2026-12-22-quy-trinh-theo-co.md`). Đã có ở PR #42; bản trên PR #42 mới hơn vì đã sửa theo review | Không đưa vào, để PR #42 |
| C · Bản cũ hơn main | `rules/02-tech-stack.md`, `rules/04-conventions.md`, `rules/06-commit-style.md`, `skills/fix-bug/SKILL.md`, `agents/flutter-expert.md`, 3 lệnh grill còn ở `.claude/commands/` (main đã chuyển vào `_archive/commands/`) | Nội dung bằng bản trước `b2bc119` (PR #36) và `1f2a329`. Main đã sửa sau đó; thư mục làm việc chưa cập nhật | Không đưa vào; commit sẽ kéo lùi main |

Các file `D .claude/agents/*` và `D .claude/skills/*` trong `git status` của `travel-connect` không phải việc mới: main đã chuyển chúng vào `.claude/_archive/`, chỉ nhánh `app/tweak/bo-goc-master` còn giữ bản cũ.

## Sau review PR #48 (REQUEST CHANGES)

Thêm AC ở trên; rule 12 có tiêu đề `# 12 — …` và dòng nguồn quyết định; ghi rõ hai journal kanban nằm ở PR #49; sửa vị trí file grill; `CLAUDE.md` thêm `12` vào mục lục rule.

## Còn mở

- Ghi nhận: Sang chốt "PR riêng" cho `scripts/kanban/` và 4 journal kanban 22/12 → PR #49. Rule 12 chỉ áp dụng khi có `scripts/kanban/server.mjs`, nên PR này merge trước được.
- Thư mục làm việc của `travel-connect` vẫn giữ nhóm B và C. Dọn sau khi PR #42 merge.

## 23/12 · Sau review lần 2 (APPROVE, 3 điểm nhỏ)

- Rule 12: "lệnh lỗi" ghi rõ là mã khác 0 và khác 3, để PAUSE (mã 3) không bị hiểu là lỗi rồi chạy tiếp.
- Rule 12: phiên do bảng mở nhận ra qua câu "Bảng đang theo dõi phiên này." trong lời nhắc (`scripts/kanban/control.mjs:91`, PR #49).
- Ghi rõ cách đếm file cho cỡ S ở đầu journal.
- Nếu PR #49 bị đóng mà không merge: sửa dòng nguồn của rule 12.

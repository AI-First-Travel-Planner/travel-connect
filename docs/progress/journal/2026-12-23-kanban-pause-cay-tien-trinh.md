# 2026-12-23 · Kanban: Pause dừng cả cây tiến trình, số liệu sai thoát mã 2

Cỡ S: 4 file trong `scripts/kanban/`, không chạm mã app.

Nguồn: thay đổi chưa commit ở worktree `tc-kanban` (sau PR #49), Sang chốt 23/12 đưa lên PR.

## AC (EARS)
- Khi bấm Pause một lượt chạy trên Windows, bảng phải dừng cả tiến trình con (`taskkill /T /F`) để không còn tiến trình ghi vào worktree.
- Khi `report` nhận `--tokens` hoặc `--usd` không hợp lệ, CLI phải in cách dùng và thoát mã 2, không ném lỗi thô.
- `killTree` chỉ có một bản ở `control.mjs`, `server.mjs` dùng lại; `Controls` nhận `kill` để test thay được.

## Kết quả
- `node --test scripts/kanban/*.test.mjs`: 41 đạt, 0 đỏ.

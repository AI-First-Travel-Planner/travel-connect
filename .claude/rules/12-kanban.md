# 12 — Báo tiến độ cục bộ

> Sang chốt 22/12/2026 khi làm bảng kanban; vết ở `docs/progress/journal/2026-12-22-kanban-control.md` và `2026-12-22-kanban-mission.md` (PR #49), đối chiếu ở `docs/progress/journal/2026-12-23-doi-chieu-claude-rules.md`.

Khi làm TASK-NNN hoặc BUG-NNN và có scripts/kanban/server.mjs, báo ở đầu phiên, khi đổi bước, sau kiểm thử/review và khi dừng. Nếu một bước kéo dài, báo lại sau khoảng 10 phút. Đây là dữ liệu hiển thị cục bộ, không phải cổng duyệt. Bỏ qua nếu không có Node hoặc lệnh lỗi (mã khác 0 và khác 3). Mã 3 là PAUSE, không phải lỗi.

`node scripts/kanban/server.mjs report TASK-021 code Codex "—" phien-1 "Đang triển khai"`

Thay mã, bước, tên công cụ, model thực tế (không rõ để "—"), mã phiên riêng và ghi chú ngắn. Giữ cùng mã phiên (chữ Latin, số, gạch ngang) trong mọi lần báo. Bước gồm backlog, write, spec, code, test, review, pr, stop. Ghi kết quả test, review hoặc quyết định cần chốt nếu có. Dùng stop khi kết thúc. Không ghi thông tin nhạy cảm hoặc nội dung hội thoại.

Nếu biết tổng sử dụng của phiên đến hiện tại, thêm `--tokens=1200 --usd=0.02` cuối lệnh với số thực tế. Thiếu số liệu thì bỏ cờ tương ứng. Không ước lượng. Không tái sử dụng mã của phiên khác.

Trước mỗi bước và trước khi ghi tệp, kiểm tra bằng `node scripts/kanban/server.mjs check TASK-021 code Codex "—" phien-1`, thay đúng mã và công cụ như khi báo. Nếu check hoặc report trả PAUSE (mã 3), dừng ở điểm an toàn, chỉ tiếp tục sau khi check trả CONTINUE. Phiên do chính bảng mở (lời nhắc đầu phiên có câu "Bảng đang theo dõi phiên này.") đã có giám sát riêng, không chạy report/check.

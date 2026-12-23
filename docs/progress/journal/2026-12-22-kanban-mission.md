# Kanban điều phối · 22/12/2026

Sang chốt “ok làm hết” cho mười mục sau khi trao đổi Kanban. Công cụ phụ trợ cỡ L. Không đổi hợp đồng ứng dụng hay ghi vào specs/. Chỉ dùng công cụ có sẵn.

1. Autopilot nhận nhóm mã, ngưỡng song song và giới hạn sửa. Khi đã xác nhận thì chỉ chạy mã đã chọn, không đụng worktree người dùng, tôn trọng review và phụ thuộc, chặn trùng file, không tự merge.
2. Có tổng hợp hằng ngày và hỏi đáp dựa trên bằng chứng, dẫn tới thẻ. Không tự gọi model tính phí khi mở trang.
3. Phiên quản lý có theo dõi thao tác và tệp nếu CLI cung cấp, không lưu nguyên lệnh hay hội thoại.
4. Lỗi kiểm thử hoặc review yêu cầu sửa được chuyển tiếp có giới hạn, không lặp vô hạn.
5. QA trực quan so ảnh mẫu với ảnh tải lên hoặc màn ứng dụng Android, hiện vùng khác và không mặc định duyệt.
6. Hiện sức khỏe dự án theo coverage, lỗi, nợ kỹ thuật, tiến độ và module. Không tự gán giá trị thiếu.
7. Bản đồ màn hình có thiết kế, dấu hiệu triển khai, API, test, lỗi và ảnh liên quan.
8. Quản lý ngân sách ngày, task, công cụ, cảnh báo và chặn lượt mới theo dữ liệu biết được.
9. Xem lịch sử theo mốc, quyết định và thay đổi, chỉ đọc.
10. Xác minh logic, UI, HTTP, chạy giả lập trong repo tạm. Bảo vệ thao tác bằng token và nguồn nội bộ.

Đối chiếu phạm vi công cụ, quy trình, nguồn dữ liệu, ranh giới lệnh, kiểm thử đạt PASS cho triển khai nội bộ. Tách các phần độc lập theo rule 11. Không dùng phiên trả phí hay phát hành thật để kiểm thử.

## Nối vào máy chủ (phiên tiếp, 22/12)

Phiên trước dừng khi đã có `mission.mjs`, `project.mjs`, `visual.mjs` và ba view, nhưng `server.mjs` chưa nối nên mười mục chưa có dữ liệu.

- `server.mjs`: phục vụ `mission.js`, `project.js`, `visual.js`; `POST /mission` (token như `/action`) cho hạn mức, launch, hold, continue, cancel, ask; `GET /project/snapshot`; `/visual/*`, chụp màn ADB cần token. Snapshot có thêm `mission`, `project`, `visual`; Autopilot `tick` chạy trong mỗi lần làm mới.
- Hỏi AI (`ask`): một lượt chỉ đọc, Codex Sol `--sandbox read-only` hoặc Claude `plan` + Read/Grep/Glob; từ chối khi hết ngân sách ngày. Chi phí lượt này không gắn vào thẻ.
- `control.mjs`: `act(c,b,ctx)` cho Autopilot trả mã phiên, từ chối khi worktree khác kế hoạch, chuyển mục tiêu và lỗi review sang lượt sửa; luồng CLI ghi `activity` (loại thao tác + đường dẫn dự án).
- `index.html`: danh sách thao tác lấy 8 mục mới nhất (trước lấy nhầm 8 mục cũ nhất).
- Review lần 1 REQUEST CHANGES (10 điểm), lần 2 REQUEST CHANGES (ngân sách), lần 3 APPROVE. Đã sửa: Hold/Cancel áp trước `tick` (`collect({tick:false})`); huỷ và đổi phiếu giải phóng slot kiểm thử; lượt sửa nhận đúng lỗi kiểm thử (`i.feedback`); `ask` một lượt, tính vào ngân sách ngày ngay, strict chặn chéo với phiên; `ask` kết thúc khi `exit`, `taskkill /T` khi quá giờ hoặc trình duyệt rời đi; `verifyFlutter` chỉ nhận env cần thiết (gồm proxy); goal/feedback chỉ gửi CLI, không vào nhật ký, giữ trong bộ nhớ để tiếp tục phiên; đọc tệp tĩnh có try/catch.
- Còn lại: chưa chạy thử `ask` với CLI thật (timeout, kill cây tiến trình) và `verifyFlutter` trên worktree thật; sau khi khởi động lại máy chủ, tiếp tục phiên Autopilot sẽ không còn goal/feedback (chỉ giới hạn theo phiếu).
- Kiểm: `node --test scripts/kanban/*.test.mjs` 40/40. Máy chủ thật: 64 thẻ, 41 màn RD, coverage 91,5%, ADB có. Chưa xem giao diện bằng trình duyệt (MCP trình duyệt lỗi kết nối). Chưa chạy CLI thật.

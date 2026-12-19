# 2026-12-17 — Rà backend, cập nhật TECH-ARCHITECTURE.md lên v0.3

Người làm: (để trống)

## Yêu cầu (nguyên văn, chủ dự án)

"tôi mong muốn từ bản prototype PRD của tôi là mong muốn phát triển app, hiện tại backend chưa đáp ứng đủ nên tôi cần m rà
backend và đề xuất tech-stack kiến trúc để làm tiếp backend theo design"

## Việc đã làm

- Rà `travel-backend` nhánh `main` commit `24ed059` (chỉ đọc), lệch 56 commit so với bản v0.2 của tài liệu (đọc ở `25b341f`).
- Sửa `docs/rd-spec/TECH-ARCHITECTURE.md` v0.2 → v0.3 (nháp, chưa duyệt, tệp chưa được git theo dõi): số liệu (V1–V18, prompt v9,
  32 endpoint, khoảng 926 test), PRD v0.8, Mục 1.3 khoảng cách mã so với design, thêm hàng ở 1.1, 4.1, 4.4, 8, 9, 10, 12.
- Không sửa `travel-backend`, `specs/`, PRD, contract.

## Điểm lệch tìm thấy

- Tài khoản số điện thoại (TASK-044, 045) có trong mã và test xanh, nhưng prototype RD, PRD v0.8, contract `account.md` không có.
  Chưa quyết; ghi ở Mục 12 câu hỏi mở 3, đề xuất giữ mã không dùng ở app.
- Đường custom token của số điện thoại dùng lại được cho A' của email (4.4).
- `displayName` chưa có ở backend; cần V19, CR `account-api`.
- Việc nền còn thiếu: cấu hình theo môi trường, giới hạn tốc độ công khai, Actuator chỉ mở `health`, staging Railway gói Trial
  và chưa sao lưu, `docs/db/MIGRATIONS.md` lỗi thời, BOM Spring AI và `spring.mail` không dùng, EVAL-01 chưa chạy lại với
  prompt v9.
- TASK-013, 014 có spec nhưng chưa thấy journal; không có TASK-043.

## Chưa làm

- Chưa có ADR nào được mở (kho ảnh, web quản trị, quyền thành viên); chưa mở CR nào.
- Chưa thêm dependency nào; giới hạn tốc độ cần Sang chốt thư viện (rule 00 §C).

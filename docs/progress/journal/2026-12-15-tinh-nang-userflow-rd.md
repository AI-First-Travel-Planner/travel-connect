# 2026-12-15 · spike/design-system-rd · Tính năng và userflow theo bộ RD

- Ghi nhận: **Sang chốt** "từ bản design prototype hãy viết toàn bộ tính năng, thao tác, userflow" qua 8 câu hỏi (grilling) → viết `spikes/design/TINH-NANG.md` và `spikes/design/USERFLOW.md`. Treo: không (spike tài liệu, đi bằng PR; không chạm `specs/`).
- Các điểm đã chốt:
  1. Phạm vi: đủ 41 màn RD, mỗi màn gắn nhãn GĐ1 / GĐ2 / GĐ3 / Ngoài phạm vi (cần CR).
  2. Mỗi màn có ba góc nhìn: PO (story, AC EARS, ưu tiên) · Backend (dữ liệu, API, đối chiếu contract, chỗ thiếu) · Frontend-design (khung, 4 trạng thái, component, nhãn dữ liệu thiếu). Ba agent viết song song rồi gộp.
  3. Userflow bằng Mermaid trong markdown: bản đồ tổng, 4 flow theo nhóm, luồng chính.
  4. Mỗi màn có khối "Prompt giao việc" theo kiểu prompt-optimizer, đi qua `/task-write` → `/implement-task`.
  5. Chỉ markdown; trang HTML userflow làm sau khi nội dung được duyệt.
  6. Đơn vị: một mục một màn RD, liệt kê đủ từng khung. Quét lại prototype: 41 màn, 350 khung (danh mục cũ chỉ đếm màn).
  7. Prototype RD là chuẩn; lệch với page spec hoặc contract ghi ở mục "Lệch cần xử lý", không sửa `specs/`.
- AC:
  1. Khi mở `TINH-NANG.md`, mỗi màn trong 41 màn có nhãn giai đoạn, mã FL/OFL, bảng đủ các khung của màn đó và ba phần PO, Backend, Frontend-design.
  2. Khi một khung cần dữ liệu mà contract chưa có, mục "Lệch cần xử lý" của màn đó ghi tên field và contract liên quan.
  3. Khi mở `USERFLOW.md` trên GitHub, các sơ đồ Mermaid hiện được, gồm bản đồ tổng, 4 nhóm và luồng chính.
  4. Mỗi màn kết thúc bằng một prompt giao việc dán dùng được ngay.

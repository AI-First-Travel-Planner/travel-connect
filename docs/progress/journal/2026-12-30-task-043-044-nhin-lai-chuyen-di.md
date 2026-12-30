# 2026-12-30 · TASK-043, TASK-044 · Nhìn lại chuyến đi (RD-15)

Ghi nhận: Sang chốt "Nhìn lại chuyến đi RD-15 · TASK-043 Phim trên bản đồ · TASK-044 Xuất video · Staging có dữ liệu bản đồ để dựng. App chưa làm, làm cho anh" → làm cả hai phiếu, đọc staging thật; treo hard rule #4 (một phiên một task, `00-authority` §C), mỗi phiếu một nhánh, một commit, một PR.

- TASK-043 viết lại từ phiếu dữ liệu giả sang hai GET của RD-56; lối vào ở RD-11d. Chỗ đổi AC, TC: bảng ở §11 của phiếu.
- Cỡ L vì hơn 12 file.
- `/task-review` TASK-043: lượt một NEEDS-FIX (B, D, E, F, I), đã sửa; lượt hai PASS (`55c26c1`). PR spec: travel-spec #258.

Ghi nhận: Sang chốt "Duyệt cả bảng" cho bảng đổi AC, TC ở TASK-043 §11, kèm thêm `trip_recap` vào bảng thư mục rule 03 → code theo phiếu.
Ghi nhận: Sang chốt "Cho sửa" test TASK-163 → RD-11d 4 thành 5 dòng, "Nhìn lại chuyến đi" ra khỏi danh sách chữ ẩn; treo hard rule #3 cho đúng hai giá trị này.
Còn mở: cách dựng video của TASK-044 (Sang hỏi thêm về công nghệ 2D, chưa chọn).

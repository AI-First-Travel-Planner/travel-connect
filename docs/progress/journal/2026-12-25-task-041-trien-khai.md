# 25/12/2026 · Triển khai TASK-041 xuất bảng lịch trình

- Ghi nhận: Sang chốt "Thêm token giấy, 25 tệp" ⇒ thêm `paper`, `paperInk`, `paperRule` vào `app_overlay.dart`; treo trần 24 tệp của phiếu cho lượt này. Lý do: `no_hardcoded_style_test` cấm màu ngoài thư mục token.
- Hàng tiêu đề cột nằm ở đầu trang PDF nên tự lặp khi sang trang; dòng ngày đi liền điểm dừng đầu của ngày. PDF dựng ở isolate riêng.
- Icon bảng và PDF dùng Material vì bộ Phosphor của app chưa có, tránh sửa thêm tệp token.

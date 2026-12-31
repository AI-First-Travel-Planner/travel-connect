# 31/12/2026 · TASK-228 RD-22 đặt ngân sách chi tiêu, ẩn nút theo vai trò

- Ghi nhận: Sang chốt "merge 382 rồi code TASK-228 luôn đi", theo cách chốt cùng ngày: mở PR ngay, không chạy test trên máy, Sang thử trên staging → treo thứ tự TDD, phần kiểm trên máy của rule 05 và DoD rule 04. Test viết kèm.
- Khác phiếu, vì PR #369 (Đi cùng nhau) vào `main` sau khi viết phiếu: vai trò lấy từ RD-63 và `trip_access.dart` dùng chung, không thêm `expense_access_provider.dart`, không đọc riêng khi mở tab.
- Khác phiếu §4, AC-T228-6: chưa biết vai trò thì chỉ được xem (không có "+", không mở màn Sửa), theo luật chung của `trip_access.dart` và cho khớp tab Lịch trình. Phiếu ghi vẫn hiện "+". Chờ Sang xác nhận trên PR.
- Ngoài §12: RD-57 ẩn nút ghi khoản chi với Người xem (một điều kiện), vì #369 làm lúc nút này chưa chạy.
- Đóng B-09.

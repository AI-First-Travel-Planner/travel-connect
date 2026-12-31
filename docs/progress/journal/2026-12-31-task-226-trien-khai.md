# 31/12/2026 · TASK-226 RD-22 xem tab Chi tiêu, ghi khoản chi

- Ghi nhận: Sang chốt "merge 366 rồi code TASK-226 đi". Cỡ L: commit `test(` trước, đỏ vì chưa có lớp tổng hợp, tab, biểu mẫu.
- Kho `trip_expense` nối `expense-api` v0.1 ở mọi bản, nên mục Chi tiêu và nút ghi khoản chi ở RD-57 (TASK-029, ẩn từ 23/12) chạy thật từ bản này.
- Màn Thêm chi tiêu chuyển từ `itinerary` sang `lib/features/expense/`, nhận sẵn nhóm chi phí; ô tiền và biểu tượng nhóm ở `core/shared/trip_expense/presentation/`.
- Ca cũ đổi theo phiếu §10: TC-14 của TASK-029 (nay kiểm kho nối máy chủ), hai ca "Bốn tab" ở RD-63 bỏ tab Chi tiêu khỏi phần "Sắp có".
- Ngoài §12: bộ sinh dashboard quét thêm `*_repository.dart`, vì repository gọi thẳng `ApiClient` đang bị coi là chưa gọi route.
- Ngoài §12: bộ che của màn log dev, staging thêm mô tả và số tiền khoản chi (§6 luật 10). Mã chuyến vẫn nằm trong đường dẫn của log như mọi route chuyến khác.
- Gộp PR #359 (ghi chú, ngân sách, dự phòng ở RD-57): khối ngân sách lấy bản của #359, luôn hiện "Đã chi"; `ThousandsFormatter` bắt buộc `maxValue` ở chỗ mới.
- Soát mã hai góc rồi kiểm chứng ngược: 5 phát hiện, đã sửa hết, mỗi lỗi một ca tái hiện (log lộ khoản chi; tab cũ khi ghi từ RD-57 mở qua bản đồ; biểu mẫu chờ đọc lại danh sách; hai dòng dashboard; thiếu ca đúng 80%).
- Ghi nhận: Sang chốt "CODE va PR luon cho anh khoi test local chi khi conflict thi moi sua thoi con lai anh test tren staging" → mở PR ngay, không chạy lại test, phân tích tĩnh, build trên máy sau lần sửa cuối; treo phần kiểm trên máy của rule 05 và DoD rule 04.

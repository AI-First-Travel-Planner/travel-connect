# 2026-12-24 · Gỡ MockPlanner (B-12)

Ghi nhận: Sang chốt "Gỡ MockPlanner (B-12). Thêm địa điểm, rồi bản đồ. mỗi cái 1 worktree riêng" → ba việc ở ba nhánh, treo #4 (một phiên một task) theo `00-authority` §C; mỗi việc giữ commit và ledger riêng.

- Ghi nhận: Sang chốt "3 phiếu" → chuỗi CH-083-go-mock-planner: TASK-083 (RD-31, sau TASK-026), TASK-084 (RD-01, RD-61, sau TASK-082), TASK-085 (RD-62, xoá `MockPlanner`). Không treo luật.
- Ghi nhận: Sang chốt "Mặc định ô tô riêng" → chưa chọn phương tiện thì gọi `destination-order` với `private_car`, ghi là ước tính theo đường bộ; không có dữ liệu thì "chưa xác định". Không treo luật.
- Ghi nhận: Sang chốt "Ẩn, ghi handoff" → bỏ số phút từng chặng ở màn Thứ tự, vì API chỉ trả tổng. Không treo luật.
- Ghi nhận: Sang chốt "Bug riêng, làm ngay" cho nút "Chọn lịch này" ở RD-63e không gửi máy chủ → BUG-024, nhánh `app/fix/bug-024`.
- Ghi nhận: Sang chốt "Duyệt câu đề xuất" → máy bay "…ước tính theo máy bay.", tàu "…ước tính theo tàu hoả.", đang chờ số "đang tính"; ô tô riêng, xe khách, chưa chọn giữ câu "đường bộ". Duyệt phiếu để commit spec khi chấm độc lập đạt. Không treo luật.
- Chấm độc lập TASK-083 24/12: NEEDS-FIX (thiếu luật không ghi phương tiện mặc định vào chuyến, TC-18, dòng 401).
- Chấm độc lập TASK-083 lần 2: PASS. Code trên nền `app/feat/task-026` (PR #74); A3, A4 duyệt cùng phiếu.

## Thi công TASK-083 (24/12)

- RD-31 và màn Thứ tự đọc `GET /routing/destination-order`; `trip_info_screen.dart` hết `MockPlanner`; bỏ thời gian từng chặng.
- Đỏ trước: 30 test widget mới fail trên màn cũ (59 test cũ cùng file xanh); test repository và DI chưa biên dịch được.
- Kiểm: `analyze` sạch; 1152 xanh, 25 bỏ qua; coverage toàn hệ 92.5%, tạo chuyến đi 95.7%; `check-android.sh devDebug` đạt.
- Repository giả trả đồng bộ để test cũ "thiếu toạ độ" (kiểm ngay khung hình đầu) giữ nguyên kỳ vọng.
- TC-22: staging không token trả chưa đăng nhập. Ca có token chưa chạy nên chưa biết bao nhiêu cặp nơi có số với `private_car`.
- Chưa chạy: smoke SP-15 trên máy. Handoff §13 (mục C) chờ Sang duyệt.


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
- Đỏ trước: số "30 fail, 59 xanh" đo trên ba file test widget của `721a06f` cộng phần tạm chưa commit trong `lib/` (kiểu domain, provider nền, chuỗi mới, tham số `intercityTransport` chưa dùng); riêng `721a06f` thì test không biên dịch được nên không tái lập số này. Test repository và DI lúc đó chưa biên dịch được.
- Kiểm: `analyze` sạch; 1152 xanh, 25 bỏ qua; coverage toàn hệ 92.5%, tạo chuyến đi 95.7%; `check-android.sh devDebug` đạt.
- Repository giả trả đồng bộ để test cũ "thiếu toạ độ" (kiểm ngay khung hình đầu) giữ nguyên kỳ vọng.
- TC-22: staging không token trả chưa đăng nhập. Ca có token chưa chạy nên chưa biết bao nhiêu cặp nơi có số với `private_car`.
- Chưa chạy: smoke SP-15 trên máy. Handoff §13 (mục C) chờ Sang duyệt.

- Ghi nhận: Sang chốt "Mở Thông tin chuyến" (TASK-084 Q1) → "Lên lịch với AI" ở Trang chủ mở RD-31 điền sẵn nơi đến, số người, báo phần kể thêm chưa gửi được cho AI; hai câu chữ ở FR-T084-3 dùng được. Không treo luật.
- Ghi nhận: Sang chốt "Thay bằng hộp hỏi lại" (TASK-085 Q1) → tạm bỏ AC-AI-22.1 tới khi máy chủ nhận mong muốn; chữ hộp theo FR-T085-3. Không treo luật.
- Ghi nhận: Sang chốt "Duyệt cả 11 test" (Type B) → TASK-084 B1 đến B4, TASK-085 B1 đến B4 đổi theo bảng trong phiếu, ẩn mục "Lịch trình mọi người đã đi"; treo #3 theo `00-authority` §A cho đúng 11 test này.
- Ghi nhận: Sang chốt "Làm 084 trước" → đổi thứ tự cũ (084 sau TASK-082); TASK-082 làm sau, đọc lại `planning_screen.dart` rồi gộp.
- Review TASK-083 lần 1 (9b8b51d): REQUEST-CHANGES, danh mục điểm đến giữ lỗi mất mạng cũ nên lần lưu đầu sau khi có mạng lại vẫn báo mất mạng. Đang sửa.
- Chấm phiếu lần 1 24/12: TASK-085 PASS; TASK-084 NEEDS-FIX (quay lại từ RD-62 tạo được chuyến trùng, lỗi có sẵn; thiếu ca AI đang bận).
- Ghi nhận: Sang chốt "Vẫn mở Thông tin chuyến" → AI đang bận chuyến khác thì "Lên lịch với AI" vẫn mở RD-31, sửa page spec RD-01. Không treo luật.
- Ghi nhận: Sang chốt "Push và mở 3 PR" → PR travel-spec riêng cho gỡ MockPlanner, thêm địa điểm, bản đồ.

- Sửa theo review lần 1: dòng thứ tự giữ danh mục `autoDispose` sống cùng lỗi cũ; nay tải lại danh mục đang lỗi trước khi gửi chuyến và trước khi mở "Chọn điểm đến". "0 phút" đưa vào l10n. Đỏ ở `339403a`: 3 test (lưu, lên lịch, chọn điểm đến).
- Kiểm sau sửa: `analyze` sạch; 1156 xanh, 25 bỏ qua; coverage toàn hệ 92.5%, tạo chuyến đi 95.7%; `check-android.sh devDebug` đạt.
- Review TASK-083 lần 2 (1af5073, đã gộp main): APPROVE. 1177 test đạt, 25 bỏ qua; độ phủ toàn hệ 92,7%, tạo chuyến đi 95,7%, hồ sơ và xoá tài khoản 93,7%. Chưa thử máy thật, chưa có ca staging có token.
- Việc còn: "Hồ Chí Minh", "TP.HCM" từ câu kể không khớp danh mục, cần BUG riêng.
- Ghi nhận: Sang chốt "ok cả 3, bạn merge spec" → merge PR spec #130, #131, #132; push và mở PR app TASK-083; mở BUG riêng cho "Hồ Chí Minh"/"TP.HCM".

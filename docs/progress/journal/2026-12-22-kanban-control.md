# Điều phối Kanban cục bộ · 22/12/2026

Sang chốt “làm hết” cho 9 tính năng và 5 nút điều phối. Cỡ L cho công cụ cục bộ, không đụng hợp đồng Flutter hay sửa specs/.

1. Khi có vướng mắc, hiển thị danh sách cần quyết định, lý do và liên kết thẻ. Xác nhận lưu nội dung theo đúng câu hỏi, không tự thông qua review.
2. Khi phiếu đủ căn cứ, đề xuất việc kế tiếp theo trạng thái, phụ thuộc, xung đột. Hiện sơ đồ, cảnh báo theo file và bằng chứng. Không coi thiếu dữ liệu là PASS.
3. Khi có tín hiệu, hiện phiên, bước, model, thời gian, tín hiệu trễ, lịch sử và chi phí ghi nhận. Không tự đoán đơn giá.
4. Khi chọn Start Task, Review, Fix, đề xuất model theo CLAUDE.md, hiển thị phạm vi và yêu cầu xác nhận trước khi chạy. Pause áp dụng phiên được quản lý. Phiên ngoài nhận yêu cầu qua giao thức cục bộ. Không ép dừng tiến trình khác.
5. Chỉ cho phép lệnh trong danh sách trên loopback, kiểm tra nguồn và dữ liệu, không nhận shell từ trình duyệt. Không tự gửi tin, push hay merge.
6. Kiểm thử logic, API, vòng đời với tiến trình giả, hồi quy UI và ảnh desktop/mobile. Dữ liệu riêng để trong Git common dir, không ghi hội thoại hay khóa.

Đối chiếu phạm vi với yêu cầu, nguồn Git, phiếu hiện có, gh, CLI cục bộ và 6 tiêu chí trên đạt PASS cho công cụ nội bộ. Không thêm package.

## Sử dụng

- Mở `scripts/kanban/open.cmd`. Dữ liệu riêng nằm trong `travel-kanban/events.ndjson` dưới Git common dir. Giữ mã phiên duy nhất. Tổng token và USD của cùng một phiên ngoài được thay thế khi báo lại. Thiếu số liệu hiển thị chưa rõ. Tín hiệu cũ từ tệp JSON vẫn đọc được.
- Chọn Việc tiếp theo để xem những phiếu không còn điều kiện chặn đã biết. Mục Trùng tệp gồm giao nhau theo danh sách file và thay đổi ở worktree có mã. Có hoạt động nghĩa là có tín hiệu phiên hoặc tệp thay đổi, không khẳng định hai người cùng sửa một dòng.
- Bấm thẻ, chọn công cụ và xác nhận trước mỗi lượt. Bắt đầu tạo worktree cạnh repo từ origin/main. Sửa lỗi dùng worktree tương ứng nếu có. Review chạy với quyền chỉ đọc. Phiếu nguồn được chuyển cho CLI dưới dạng dữ liệu. Claude dùng cấu hình mặc định của CLI, Codex dùng Sol high hoặc Astra medium. Cần tài khoản đã đăng nhập, chi phí theo dịch vụ. Không tự push hay merge.
- Tạm dừng phiên do bảng mở kết thúc lượt CLI. Tiếp tục tạo lượt mới, đọc lại file trên đĩa. Không bảo đảm giữ ngữ cảnh hội thoại hay dừng lệnh con đã chạy riêng. Với phiên ngoài, cần áp dụng check trong rule 12. Mốc chậm tín hiệu là 15 phút. Giữ máy chủ mở khi điều phối.
- Chốt quyết định chỉ lưu phản hồi cục bộ, được chuyển cho lượt chạy tiếp theo. Cần cập nhật blocker và phiếu theo quy trình bình thường. Review spec có hiệu lực theo nội dung đã soát, thay đổi cần review lại. Không đưa bí mật vào ghi chú hay quyết định.

## Xác minh

Review độc lập APPROVE sau sửa ràng buộc phiên bản phiếu, chuyển nhận xét sang lượt sửa và kiểm tra phạm vi đã xác nhận. Kiểm tra ảnh 1440×900 và khung 390×844, kết nối GitHub và hai CLI. Vòng đời model dùng tiến trình giả, HTTP dùng repo tạm. Không phát lệnh tính phí.

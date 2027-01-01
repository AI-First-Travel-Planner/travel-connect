# TASK-239: tắt, bật lại thông báo của một cuộc trò chuyện (RD-03)

Ghi nhận: Sang giao việc ngày 01/01/2027: "mỗi cái 1 session, làm nhanh, test ít thôi". Cỡ M: một màn, một route có sẵn trong `chat-api.md` v0.3 §2.9, không chạm contract.

Ghi nhận: Sang chốt ngày 01/01/2027 (chuyển lời từ phiên điều phối): "bo phieu het, code luon cho nhanh". Không viết phiếu FRS, không `/task-review`; treo hard rule #1 theo `00-authority` §A, thay bằng AC dưới đây.

## AC

- AC1: WHEN người dùng chạm ảnh, tên hoặc nút "Thông tin" ở thanh trên của cuộc trò chuyện THE SYSTEM SHALL mở tấm "Thông tin" có công tắc "Tắt thông báo" · "Tin mới vẫn vào, không rung máy", đúng trạng thái `isMuted` của máy chủ (page spec RD-03).
- AC2: WHEN người dùng đổi công tắc THE SYSTEM SHALL đổi ngay trên màn và gọi `PUT chat/conversations/{conversationId}/mute` với `isMuted` mới.
- AC3: IF lời gọi hỏng THEN THE SYSTEM SHALL trả công tắc về trạng thái máy chủ đang giữ và hiện câu lỗi trong tấm.
- AC4: WHILE một lời gọi đang chạy, WHEN người dùng đổi công tắc lần nữa THE SYSTEM SHALL chờ lời gọi đó xong rồi gửi ý mới nhất, không gọi chồng.
- AC5: WHEN người dùng quay lại danh sách THE SYSTEM SHALL hiện hoặc bỏ icon trăng theo trạng thái mới (danh sách vốn tự lấy lại khi màn trên đóng).
- AC6: IF chưa biết `isMuted` (cuộc mở từ tin tìm được mà danh sách chưa tải tới) THEN THE SYSTEM SHALL không hiện lối vào tấm "Thông tin", không đoán là đang bật.

## Đã làm

- Tấm "Thông tin" mới chỉ có công tắc. Xem trang cá nhân, Chặn, Mở lịch trình, Thành viên và tiêu đề "Nhóm {thành phố}" của page spec để lại ở J52.
- Câu lỗi hiện trong tấm, vì snackbar của màn nằm khuất phía sau.
- Rời màn khi lời gọi đang chạy thì ý mới nhất vẫn được gửi.
- Biết trước: quay về danh sách trước khi lời gọi xong thì icon trăng có thể còn cũ tới lần danh sách lấy lại kế tiếp.

## Kiểm

- `flutter analyze` cả dự án ở `f2dc7afc`: No issues found. Sau phần sửa theo review (`f242d339`): chưa có kết quả lúc mở PR.
- `flutter build apk --flavor dev --debug`: chưa có kết quả lúc mở PR (máy kín tải). Sang chốt ngày 01/01/2027: "mở PR luôn đi, khỏi chờ build lại".
- `node scripts/dashboard/build.mjs --check`: thoát mã 0, sau khi gộp `main`.
- `flutter test`: chưa chạy (rule 05). Coverage: chưa đo. Ba ca ở `test/features/chat/chat_mute_test.dart`; AC4 chưa có ca.
- Review: lượt một REQUEST CHANGES, bốn điểm đã sửa; lượt hai APPROVE ở `f242d339`.

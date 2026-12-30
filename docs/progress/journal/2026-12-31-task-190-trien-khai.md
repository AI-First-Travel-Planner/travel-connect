# TASK-190 — chụp, chọn và tải ảnh check-in (RD-50 bước 1)

- Cỡ L (quyền máy ảnh, quyền xem ảnh, chỗ ghi log), phiếu PASS `/task-review` 31/12, ghim từ spec `9f01436`. Sang chốt 31/12: merge PR #303 rồi làm phiếu này.
- Làm: màn ảnh nền tối, chụp hoặc chọn tối đa 6 ảnh, xoá và hoàn tác, tải hai ảnh một lúc, thử lại từng ảnh; lưới ảnh có chế độ chọn nhiều; nhật ký dev, staging che `story`, `costVnd`, `distanceMeters`. Màn chưa có lối vào tới TASK-192.
- Mỗi lần mở luồng tạo một `CheckinPhotoSession`; các bước 1, 2, 3 đọc chung danh sách ảnh qua đối tượng này, đóng hết màn thì ngừng tải.
- Quyết định nhỏ ngoài chữ của phiếu: nút "Tiếp" chờ khi còn ảnh đang chuẩn bị, vì ảnh hỏng bị loại có thể làm bài còn 0 ảnh; hoàn tác khi đã đủ 6 ảnh thì báo "Mỗi bài tối đa 6 ảnh."; bấm "Tiếp" thử lại luôn ảnh lỗi còn thử lại được; ô "+" mở tấm hai nút chụp, chọn; máy không có ảnh thì lưới vẫn có nút "Chụp ảnh" như TASK-178.
- Kiểm: `flutter analyze` sạch; `flutter test` cho `test/features/{checkin,profile}`, `test/core/{media,shared/media,debug_log}`: 633 ca đạt. Coverage chưa đo.
- Chưa làm: TC-T190-18 trên staging (cần token tài khoản thử); SP-56 trên máy thật, chạy khi TASK-192 mở lối vào.

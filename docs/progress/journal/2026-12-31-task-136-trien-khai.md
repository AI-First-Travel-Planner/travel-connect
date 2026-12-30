# 31/12/2026 · TASK-136 Cuộc trò chuyện riêng (RD-03)

- Ghi nhận: Sang chốt "merge PR #298 cho anh, rồi làm TASK-136 luôn" → làm mã theo phiếu (travel-spec `4eee1be`), cỡ L.
- Nhắn tin ở RD-08 mở cuộc thật ở dev, staging; prod giữ màn chờ. Tin mới hỏi lại 2 giây một lần, tạm tới khi có WebSocket (TASK-199).
- Bảng log che thêm `text`, `preview` của tin nhắn.
- Test màn bắt được ba lỗi, đã sửa trong mã: tin mới đầu tiên không được đọc lên khi tin cuối lúc mở là của mình; dòng Thử lại của tin cũ bị khuất dưới thanh trên; câu báo bỏ chặn hỏng che nút Bỏ chặn.
- Sau commit đỏ có sửa cách viết test, giữ nguyên giá trị kỳ vọng: tách phép so theo cặp ở test controller, đổi cách tìm bong bóng và nút Gửi, kéo tiếp tới đầu danh sách ở TC-T136-19, bỏ gắn trùng provider ở TC-T136-27.
- Review mã độc lập lượt một: REQUEST CHANGES. Đã viết ca tái hiện thấy đỏ rồi sửa: tin mới đẩy chỗ đang đọc khi dưới cùng có tin chưa gửi được; tin đầu của cuộc trống và tin về cùng lượt không được đọc lên; báo đã đọc hỏng thì gọi lại liền.
- Lượt hai: REQUEST CHANGES, một lỗi do phần sửa lượt một. Đã sửa kèm ca tái hiện: tải lại cả trang khi còn tin chưa gửi được thì tin đó nằm sai chỗ và app tải dồn tin cũ; đọc gần cuối thì tin mới đẩy chỗ đọc 8 px.
- Lượt ba (`fccc45bf`): APPROVE.
- Để thử ở SP-54: trình đọc màn hình có đọc lặp tin khi cuộn đi rồi quay lại không.
- Khác prototype: cuộc ít tin thì tin nằm sát ô nhập, không nằm trên cùng.
- Kiểm: `flutter test` phần đổi (chat, people, `sample_overrides_test`, `core/debug_log`), `flutter analyze lib test`, build dev, `check-android.sh devDebug`; TC-T136-32 đạt trên staging. TC-T136-33 cần token, SP-54 cần hai máy: chưa chạy.

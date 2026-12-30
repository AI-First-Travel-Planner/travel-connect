# TASK-189 — thẻ Check-in ở RD-08 và RD-36

- Quy trình cỡ L (hơn 12 file, đổi kỳ vọng test cũ), phiếu PASS `/task-review` 31/12, Sang duyệt phiếu và §11 A1. Ghi nhận: Sang chốt 31/12 "đồng ý câu đó, làm tiếp TASK-189 đi" và "làm tiếp đi, push #323 rồi làm TASK-189": treo luật #4 (`00-authority` §C), mỗi phiếu một nhánh, một journal.
- Nhánh xếp trên TASK-192 (PR #323). TASK-192 làm trước nên thẻ Check-in trống ở RD-36 giữ nút "Check-in", không còn "Sắp có" như chữ trong phiếu (design rd-36 dòng 67).
- Test cũ chỉ đổi đúng bảng §11 A1 của phiếu.
- Đã làm: `fetchCheckins` đọc 50 bài đầu kèm `total`; RD-08 ba thẻ Tất cả, Check-in, Chuyến đi; RD-36 dùng bài thật với `PostCard` chung; thành phố của bài check-in vào bản đồ và tấm thành phố ở cả hai màn. Hai phần chuyến, check-in lỗi riêng, thử lại riêng. Bỏ `Checkin`, `CheckinCard`, `AppState.checkins`.
- Quyết định nhỏ: RD-36 đang chờ hoặc lỗi hồ sơ thì thẻ Tất cả không lặp lại câu lỗi; danh sách RD-36 dựng lười vì có thể tới 50 thẻ ảnh; RD-36 không trừ bài ẩn (bài của mình không ẩn được).
- Kiểm: ghi ở PR. Chưa chạy: ca staging cần token (TC-T189-16), SP-55 trên máy thật, coverage.
- Sau review: hết phiên khi trang cá nhân còn đang đóng thì `personCheckinsProvider` gọi máy chủ thêm một lần (cùng loại BUG-041, tái hiện ở 8 ca), đổi `watch` sang `read`; tổng lượt thích ở RD-08 chỉ cộng bài công khai theo `community-api` §3.1 (phiếu §6.5 không nói mức xem).
- Còn lại, ngoài §12: chạm tên mình trên thẻ bài ở RD-36 mở chồng một RD-36 nữa, cần sửa ở `post_card.dart` (TASK-193 sở hữu); RD-08 vốn đã vậy với thẻ chuyến.

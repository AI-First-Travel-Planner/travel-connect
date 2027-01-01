# 01/01/2027 · TASK-237: gắn, gỡ chuyến cho bài check-in (F-62, RD-50, RD-09, J60)

- Ghi nhận: Sang chốt 01/01/2027 "mỗi cái 1 session, làm nhanh, test ít thôi" → ít ca test, viết cùng mã.
- Ghi nhận: Sang chốt 01/01/2027 công tắc "Ghi vào Chi tiêu" ở RD-50m: "Bỏ công tắc, ghi rõ". Máy chủ luôn tạo khoản chi khi bài gắn chuyến có chi phí (`community-api` v0.6 §2.12), nên tấm chi phí và chỗ gắn chuyến nói rõ điều đó.
- Ghi nhận: Sang chốt 01/01/2027 "bo phieu het, code luon cho nhanh" (nhận qua phiên điều phối) → không viết phiếu, không `/task-review`; treo hard rule #1 theo `00-authority` §A, AC ở dưới thay phiếu.
- Ghi nhận: Sang chốt 01/01/2027 "Sửa 3 thành 4" → hai ca của TASK-193 đếm số mục trong menu bài của mình (`post_screen_test.dart`, `post_card_test.dart`) đổi theo mục mới, hard rule #3 theo `00-authority` §A.
- Cỡ M: route và field đã có trong contract đang ghim (`specs/` 8c56277), không thêm package, không chạm luồng tạo chuyến đi.

## AC

1. Khi viết bài mới, form phải có chip chuyến; bấm vào thì hiện các chuyến đã bắt đầu mà người dùng là Trưởng nhóm hoặc Người sửa, và "Không gắn chuyến". Đăng thì gửi `tripId` của chuyến đang chọn.
2. Khi máy chủ gợi ý chuyến và nơi đã chọn nằm trong lịch hôm nay hoặc ở điểm đến của chuyến đó, app phải gắn sẵn chuyến; người dùng đã tự chọn hoặc bỏ thì app không gắn lại (AC-KP-62.5).
3. Ở mọi chỗ gắn chuyến, app phải nói rõ cả nhóm xem được ảnh, kể cả bài riêng tư; bài có chi phí thì nói rõ số tiền cũng ghi vào Chi tiêu của chuyến.
4. Bài của mình chưa gắn chuyến thì menu có "Gắn vào chuyến" (`PUT …/trip`); đang gắn thì có "Gỡ khỏi chuyến" (`DELETE …/trip`), hỏi lại trước khi gỡ vì khoản chi bị xoá kể cả khi đã sửa tay. Xong thì báo và các danh sách đang mở đọc lại.
5. Nếu máy chủ từ chối chuyến (`TRIP_NOT_FOUND`, `TRIP_NOT_EDITOR`, `COMMUNITY_TRIP_NOT_STARTED`), app phải giữ nguyên bài đang viết, hiện câu của máy chủ và cho chọn chuyến khác.

## Kết quả

- Review lượt 1: REQUEST CHANGES, ba điểm mức trung bình, đã sửa ở `335f0a56`: tấm chọn chuyến đánh dấu "Không gắn chuyến" khi form vừa gắn sẵn; gắn sẵn không xét ngày của bài (nay chỉ gắn sẵn khi ngày của bài nằm trong chuyến); tấm "Ai xem được" của bài đang gắn chuyến không nói cả nhóm xem được ảnh. Chưa review lại.
- `flutter analyze` chạy trước lần sửa này: một import thừa ở test, đã gỡ. Bản cuối **chưa chạy analyze**, build debug **chưa có kết quả**, test **chưa chạy**, chưa thử trên staging.
- Ghi nhận: Sang chốt 01/01/2027 "ko can merge di" → merge không chờ các bước kiểm trên.
- RD-50, RD-09 ở `specs/afp-design` còn ghi chưa có gắn chuyến; chưa sửa vì không mở PR spec.

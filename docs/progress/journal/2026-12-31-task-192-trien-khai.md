# TASK-192 — viết và đăng check-in (RD-50 bước 3)

- Cỡ L (hơn 12 file, đổi kỳ vọng test cũ), phiếu PASS `/task-review` 31/12. Ghi nhận: Sang chốt 31/12 "đồng ý, làm TASK-188 trước rồi làm TASK-192 đi" và "làm nốt TASK-191 rồi mở PR, xong làm TASK-192": treo luật #4 (`00-authority` §C), mỗi phiếu một nhánh, một journal.
- Nhánh xếp trên TASK-188 (PR #319) và TASK-191 (PR #320), đã gộp `main`.

## Đã làm

- Bước 3 của RD-50: chấm sao và ba mặt chấm theo loại nơi, lời kể có in đậm, in nghiêng, danh sách, ngày đi, chi phí, ai xem được; đăng bằng `POST community/posts`, chỉ đọc `id`.
- Bấm đăng khi ảnh còn tải thì chờ xong mới gửi. Mất mạng rồi bấm lại giữ nguyên `Idempotency-Key`; đổi nội dung thì khoá mới.
- Lối vào: mục Check-in ở menu nút giữa, nút Check-in ở thẻ trống RD-36. B-32 còn hai mục chưa có màn.
- Test cũ chỉ đổi đúng bảng §11 A1 của phiếu (bốn file menu và RD-36).

## Quyết định nhỏ

- Hôm nay, có vị trí nhưng chưa biết khoảng cách tới nơi (`null`): dùng câu "Chưa biết bạn cách địa điểm này bao xa. Bài có thể ghi “Chưa xác thực vị trí”." Design chưa có câu này, chờ Sang chốt chữ.
- Lời kể đếm 2.000 ký tự theo UTF-16, chặt hơn hoặc bằng cách đếm của máy chủ.
- Tấm chọn ở màn này gọi thẳng `showModalBottomSheet`: `showAppSheet` không nhấc tấm khi bàn phím bật sau lúc mở. Hàm chung nằm ngoài §12, chưa sửa.
- Nhãn mặt chấm không có icon: Không gian và Dịch vụ chưa có icon trong `app_icons.dart` (ngoài §12), nên cả bốn để chữ.

## Kiểm tra (trên máy, phần thay đổi)

- `flutter test --no-pub -j 2 test/features/checkin test/app test/core/di`: 446 ca đạt.
- `flutter test --no-pub -j 2 test/features/profile test/me_screen_test.dart`: 406 ca đạt.
- `flutter analyze`: sạch, toàn dự án.
- Coverage: chưa đo (CI đang tắt).

## Chưa làm

- TC-T192-22 (đăng thật trên staging): cần token tài khoản thử.
- SP-56 trên máy thật.
- Sau khi đăng, thẻ Check-in ở RD-36 chưa hiện bài mới tới TASK-189.
- Trước khi lên Google Play: khai vị trí chính xác, ảnh, nội dung bài ở Data safety; xét B-21.

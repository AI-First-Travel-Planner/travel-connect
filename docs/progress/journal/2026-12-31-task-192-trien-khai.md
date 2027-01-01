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

- `flutter test --no-pub -j 2 test/features/checkin test/app test/core/di`: 450 ca đạt.
- `flutter test --no-pub -j 2 test/features/profile test/me_screen_test.dart`: 406 ca đạt.
- `flutter analyze`: sạch, toàn dự án.
- `flutter build apk --flavor dev --debug` và `scripts/ci/check-android.sh devDebug`: đạt, chạy ở `c0d8f0d6`, trước khi sửa theo review; phần sửa không đụng Android.
- Coverage: chưa đo (CI đang tắt).

## Chưa làm

- TC-T192-22 (đăng thật trên staging): cần token tài khoản thử.
- SP-56 trên máy thật.
- Phiếu đặt TASK-189 trước, nhưng Sang chốt làm TASK-192 trước. Tới khi có TASK-189, thẻ Check-in ở RD-36 chưa hiện bài mới. Nút "Xem" ở câu "Bài có thể đã được đăng" vì vậy mở ra thẻ trống, người dùng dễ đăng lại thành hai bài. Không đưa bản có TASK-192 tới người dùng trước khi xong TASK-189.
- Trước khi lên Google Play: khai vị trí chính xác, ảnh, nội dung bài ở Data safety; xét B-21.

## Review

Lần 1 ở `c0d8f0d6`: REQUEST CHANGES, không có lỗi chặn. Đã sửa, mỗi ca có test đỏ trước:

- Bấm In đậm khi chưa chạm ô lời kể rồi gõ thì mất định dạng.
- Bấm "Ngừng dùng vị trí" khi đang viết mà bài vẫn gửi toạ độ cũ. Giờ bỏ hẳn toạ độ; cho phép lại thì phải chọn lại nơi.
- Chọn lại đúng nơi đó, GPS lệch vài mét thì sinh khoá mới. Giờ so toạ độ theo 4 chữ số gửi đi.
- Ô tiền không có nhãn cho trình đọc màn hình, con trỏ nhảy về cuối khi sửa ở giữa.

Giữ nguyên:

- Dấu `*` người dùng tự gõ có thể hiện thành chữ nghiêng ở RD-09: contract không có cách thoát dấu, câu hỏi đang ở PR #319.
- `test/features/checkin/checkin_place_screen_test.dart` ngoài §12, chỉ thêm `createPost` vào lớp giả vì interface có hàm mới.

Lần 2 ở `bae1a467`: Review: APPROVE phần mã. Còn chờ Sang chốt câu vị trí khi chưa biết khoảng cách; chốt xong thì bổ sung phiếu §6.3 và `rd-50-check-in.md` ở travel-spec.

Ghi nhận: Sang chốt 31/12 "đồng ý câu đó": hôm nay, có vị trí nhưng chưa biết khoảng cách thì dùng "Chưa biết bạn cách địa điểm này bao xa. Bài có thể ghi “Chưa xác thực vị trí”." Mã đã đúng chữ này. Còn bổ sung phiếu §6.3 và `rd-50-check-in.md` ở travel-spec.

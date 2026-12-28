# 29/12/2026 · TASK-050 RD-14 Đăng lên Khám phá, sửa bài, gỡ bài

- Sang giao "màn RD-14 chưa code UI và nối api làm đi" → làm TASK-050 (cỡ M) theo phiếu đã sửa sau `/task-review` 28/12 (travel-spec 0f55fab, ghim 6b1ad45). Phiếu chưa có lượt `/task-review` PASS sau khi sửa; 29/12 **Sang chốt "xác nhận phiếu đạt, push và mở PR đi"** → coi phiếu là đạt, treo bước chạy lại `/task-review` của rule 11 cho riêng TASK-050.
- Đã làm: màn Đăng / Sửa bài đăng; controller thêm `publish`, `restorePost`; tấm Chia sẻ mở khoá Công khai, gỡ bài qua Chỉ link, dòng "Sửa bài đăng".
- Lệch phiếu có chủ ý: đăng và lưu cùng một request nên dùng chung `publish`, không tách `savePost`; gỡ bài dùng `setLevel(link)` sẵn có, không thêm `unpublish`.
- Hết thời gian chờ (`NetworkFailure`) khi ghi nay báo câu mất mạng ở cả tấm Chia sẻ, đúng §7 của TASK-049 và TASK-050; trước đó hiện câu lỗi chung.
- TC-09 của TASK-049: đổi hai assert khoá theo AC-10 (đổi spec cùng chuỗi). Test viết trước, đã thấy đỏ.
- Ca staging TC-11 chỉ chọn chuyến đang Riêng tư, để việc dọn không làm hỏng link hoặc bài đang có. Chưa chạy với tài khoản thử (thiếu `STAGING_ID_TOKEN`).

## Review: lần 1 REQUEST CHANGES (đã sửa), lần 2 APPROVE

- Major: thêm assert hai công tắc gửi đi từ màn Đăng (TC-08, TC-09).
- Đóng màn giữa lúc đang lưu: tấm Chia sẻ nay báo kết quả (đã đăng kèm Hoàn tác, lỗi, chuyến không còn); trước đó im lặng.
- Hoàn tác nhận `404 TRIP_NOT_FOUND`: đóng tấm, báo, làm mới RD-11.
- Ô kể gần đủ 300 mà chèn vào giữa: chỉ cắt phần vừa chèn, giữ chữ phía sau và con trỏ.

## Còn lại

- Hết thời gian chờ khi Đăng mà máy chủ đã ghi xong: tấm vẫn hiện mức cũ tới khi mở lại. Cần phiếu sau: đọc lại trạng thái khi gặp `NetworkFailure`.
- Menu RD-63 còn mở màn chờ RD-14: cần Sang phán Type B cho ca ở `itinerary_server_screen_test.dart`.
- Ba mức xem: đã đổi thành ba ô ngang, journal `2026-12-29-rd-14-ba-o-ngang.md`.
- Ô kể ở 300/300: gõ phím dấu kiểu Telex cho từ cuối có thể bị chặn (suy luận, chưa kiểm). Thử trên máy thật với Gboard tiếng Việt.

## Kiểm (29/12, nền 958eba0; bản main sau đó chỉ đổi tài liệu, dashboard, ghim spec)

- `flutter test --coverage` chia 2 phần: 1572 + 1467 đạt, 62 bỏ qua, 0 lỗi. Coverage gộp: toàn hệ 93,7%, tạo chuyến đi 96,5%, hồ sơ và xoá tài khoản 94,8%.
- `flutter analyze`: không lỗi. `flutter build apk --flavor dev --debug`: đạt. `check-android.sh devDebug`: đạt.
- `dashboard --check` trên nền 4109ddb: mã 1, chỉ còn 4 cảnh báo J21 (TASK-133, 134, 164, 165) có sẵn trên `main` vì chưa ghim travel-spec mới; không do TASK-050.
- Nền 4109ddb: chạy lại `flutter analyze` không lỗi, test phần chia sẻ 92/92 đạt.

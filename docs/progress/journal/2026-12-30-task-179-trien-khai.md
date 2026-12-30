# TASK-179 — mở bài đã đăng từ tấm Chia sẻ, menu trên bài của mình (RD-14, RD-60)

- Cỡ L (24 file), phiếu PASS `/task-review` lượt hai, phiếu ghim từ spec `7ed4187`.
- Làm: dòng "Xem bài đăng" mở RD-10 đúng bài; ba chấm trên bài của mình ở Khám phá có "Sửa bài đăng", "Ai xem được"; tra mã chuyến theo mã bài qua `GET community/me/shares`; bảng tin đang mở tự đọc lại khi bài của mình đổi.
- Bộ đếm `sharedPostRevisionProvider` tăng ngay khi máy chủ ghi xong, trước khi xét tấm còn mở hay không, nên đóng tấm giữa chừng bảng tin vẫn đọc lại.
- Màn sửa mở từ bảng tin không có tấm ở dưới: `openMyPostEditor` giữ `tripShareControllerProvider` tới khi snackbar đóng và Hoàn tác xong.
- Khung đang đóng đứng yên ở nội dung cuối: hết phiên lúc đang tra thì không hiện gì, không gọi máy chủ thêm (cùng kiểu BUG-041).
- `build_runner` phải thêm `--force-jit`; trả lại 56 file sinh ngoài phiếu.
- Review lượt một: REQUEST CHANGES. Đã sửa, kèm 5 ca đỏ trước: đóng tấm khi đang ghi rồi nhận 404 thì bảng tin không đọc lại; 404 về lúc tấm còn trượt ra thì đóng nhầm màn dưới (lỗi có từ TASK-049).
- Kiểm trên máy: `flutter test` cho `test/core/shared/community`, `test/features/{people,post,shared_trip}`, `test/app`, `me_screen_trips_test`, `share_trip_sheet_public_test`: 539 ca đạt; `flutter build apk --flavor dev --debug` và `check-android.sh devDebug` đạt (trước lần sửa sau review).
- Chưa làm: TC-T179-15 trên staging (cần tài khoản thử đang chia sẻ chuyến), SP-43 trên máy thật. Coverage chưa đo.

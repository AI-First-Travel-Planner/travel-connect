# TASK-179 — mở bài đã đăng từ tấm Chia sẻ, menu trên bài của mình (RD-14, RD-60)

- Cỡ L (24 file), phiếu PASS `/task-review` lượt hai, phiếu ghim từ spec `7ed4187`.
- Làm: dòng "Xem bài đăng" mở RD-10 đúng bài; ba chấm trên bài của mình ở Khám phá có "Sửa bài đăng", "Ai xem được"; tra mã chuyến theo mã bài qua `GET community/me/shares`; bảng tin đang mở tự đọc lại khi bài của mình đổi.
- Bộ đếm `sharedPostRevisionProvider` tăng ngay khi máy chủ ghi xong, trước khi xét tấm còn mở hay không, nên đóng tấm giữa chừng bảng tin vẫn đọc lại.
- Màn sửa mở từ bảng tin không có tấm ở dưới: `openMyPostEditor` giữ `tripShareControllerProvider` tới khi snackbar đóng và Hoàn tác xong.
- Khung đang đóng đứng yên ở nội dung cuối: hết phiên lúc đang tra thì không hiện gì, không gọi máy chủ thêm (cùng kiểu BUG-041).
- `build_runner` phải thêm `--force-jit`; trả lại 56 file sinh ngoài phiếu.
- Review lượt một: REQUEST CHANGES. Đã sửa, kèm 5 ca đỏ trước: đóng tấm khi đang ghi rồi nhận 404 thì bảng tin không đọc lại; 404 về lúc tấm còn trượt ra thì đóng nhầm màn dưới (lỗi có từ TASK-049).
- Kiểm trên máy: `flutter test` cho `test/core/shared/community`, `test/features/{people,post,shared_trip}`, `test/app`, `me_screen_trips_test`, `share_trip_sheet_public_test`: 539 ca đạt; `flutter build apk --flavor dev --debug` và `check-android.sh devDebug` đạt (trước lần sửa sau review).
- Kiểm sau lần sửa: `flutter test -j 3` cho `test/features/share`, `test/features/explore`, `community_navigator_test`, `post_card_test`, `me_screen_trips_test`: 273 ca đạt. APK chưa dựng lại sau lần sửa này.
- Review lượt hai: APPROVE. Còn hai ca hiếm có từ TASK-049 ở tấm con "Người xem thấy gì" (`toggle` trong `_ViewerSheet`), cần phiếu bug riêng: 404 về sau khi tấm con đã đóng thì không báo; 404 về lúc tấm con còn trượt ra thì đóng luôn tấm Chia sẻ mà không báo.
- Chưa làm: TC-T179-15 trên staging (cần tài khoản thử đang chia sẻ chuyến), SP-43 trên máy thật. Coverage chưa đo.
- Ghi nhận: Sang báo "SP-43 đạt rồi" (30/12/2026) → checklist F-48, RD-14, dashboard và trang checklist HTML ghi theo. Máy, phiên bản Android và bản app dùng để thử chưa được nêu. TC-T179-15 vẫn chưa chạy, cần token staging.

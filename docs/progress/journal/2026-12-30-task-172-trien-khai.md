# 30/12/2026 · TASK-172 triển khai: Trang cá nhân đọc chuyến đi thật

- Nhánh `app/feat/task-172` từ `main` (`f2858f97`, spec `1417273`), cỡ L: `d1777a1f` test đỏ, rồi `feat(`. Lời chốt của Sang và phần viết phiếu: `2026-12-30-phieu-task-172.md`.
- Làm: thẻ Chuyến đi, Tất cả và bản đồ đọc `tripListControllerProvider`; mức ai xem được đọc `GET /community/me/shares`; nút mức mở tấm RD-14; thẻ Check-in ghi "Sắp có". Gỡ `PrivacySheet`, `TripPrivacy`, `Trip.see`, `AppState.setTripPrivacy`.
- Trong lúc đọc lại mức xem (sau khi đóng tấm, quay về từ chuyến) thì ẩn mức và nút, không hiện mức cũ có thể đã sai. Đầu thẻ giữ chiều cao nên bố cục không nhảy.
- Quay về từ một chuyến thì đọc lại cả mức xem, vì tấm RD-14 cũng mở được từ lịch trình.
- Test cũ: đổi 3 ca, xoá 2 ca ở `test/me_screen_test.dart` theo phiếu §10.1. `bug_036_saved_open_explore_test.dart` có trong §12 nhưng đã gắn sẵn nguồn chuyến giả nên không sửa.
- Còn lại: số chuyến ở màn Xoá tài khoản vẫn đọc danh sách trong bộ nhớ, cần việc riêng (phiếu §11 A6). `meEmptyCheckinBody`, `meCheckin` trong `strings.dart` tạm không ai dùng, giữ cho F-62.

## Kiểm

- Trước review (`7304f98e`): `flutter test` cho `me_screen`, `settings_screen`, `test/features/{profile,share,trips}`, `test/app`, `test/core/di`, `test/core/shared/{community,trip_list}` và các test luồng liên quan: 913 đạt, 4 bỏ qua. `flutter analyze` sạch; build APK `dev` debug và `check-android.sh devDebug` đạt.
- Staging thật: 2 ca không cần token đạt, 2 ca cần token bỏ qua, nên TC-T172-14 phần có token chưa chạy. SP-37 (thử tay máy thật) chưa làm. Coverage chưa đo, `CI` đang tắt.
- Sau khi sửa theo review: `flutter test -j 2 test/me_screen_test.dart test/settings_screen_test.dart test/features/profile test/features/share test/app`: 596 đạt. `flutter analyze` sạch. Chạy test cùng lúc với `flutter analyze` thì tiến trình test sập vì hết bộ nhớ ("did not complete"), chạy riêng thì đạt.

## Review lần 1: REQUEST CHANGES

- Đã sửa: đọc lỗi rồi bấm Thử lại thì `trips` lấy lại danh sách cũ, kể cả của tài khoản trước (AC-11). Giờ còn lỗi thì không dùng danh sách cũ, màn hiện đang tải.
- Đã thêm test: B đọc lỗi rồi Thử lại; ẩn mức cũ trong lúc đọc lại; quay về từ chuyến thì hiện mức mới; đang tải ở cả hai thẻ; B có chuyến mà mức còn chờ thì không mượn mức của A.
- Để lại: đăng xuất khi Trang cá nhân còn mở thì gọi thừa một `GET me/shares`; bản đồ lớn giữ danh sách lúc mở, xoá chuyến từ đó thì ghim còn tới khi đóng bản đồ.
- Chờ Sang chốt: trang rỗng khi chưa đủ `total` thì dừng và trả danh sách thiếu (phiếu §6 luật 4, TC-T172-1), nên chuyến bị sót ghi "Riêng tư" dù có thể đang công khai. Chỉ gặp khi có trên 50 chuyến đang chia sẻ. Đề xuất: coi là lỗi đọc để ẩn mức; phải sửa phiếu trước.

## Review lần 2: APPROVE

- Phạm vi `f2858f97..61abce0a`, đủ 10 mục đạt, không có điểm chặn. Sau `61abce0a` không đổi mã.
- Kiểm lại trên `61abce0a`: build APK `dev` debug đạt, `check-android.sh devDebug` đạt, `node scripts/dashboard/build.mjs --check` mã 0.
- Trang rỗng khi chưa đủ `total`: nên chốt trước khi bật `SHARE_LEVELS_ENABLED` ở bản prod.

## Mức xem đọc thiếu thì ẩn (Q4)

- Ghi nhận: Sang chốt "đồng ý, sửa phiếu TASK-172 rồi sửa mã theo" (30/12/2026): danh sách mức xem đổi trong lúc đọc thì ẩn mức, không ghi "Riêng tư". Phiếu sửa ở travel-spec `5184b4e` (§3, §5, §6 luật 4, AC-04, AC-05, TC-T172-1).
- Chỉ xét trang rỗng là chưa đủ: Backend đếm lại `total` ở mỗi trang (`SharedTripRepository.pageShared`), nên khi một chuyến về riêng tư giữa hai trang thì `total` cũng giảm theo và app vẫn tưởng đã đọc đủ. Mã so `total` giữa các trang và so số chuyến khác nhau với `total`.
- Hai ca đã có ở TC-T172-1 (dòng trùng, trang rỗng) đổi giá trị mong đợi theo phiếu mới, thêm hai ca `total` giảm và tăng. Đỏ ở `c4b7e532`, xanh sau khi sửa.
- App không tự đọc lại; mở lại màn, quay về từ chuyến hoặc đóng tấm RD-14 thì đọc lại.
- Kiểm trên `4275991b`: `flutter test -j 2 test/me_screen_test.dart test/features/share test/features/profile` 401 đạt; `flutter analyze` sạch; build APK `dev` debug, `check-android.sh devDebug` và dashboard `--check` đạt.
- Review: phiếu PASS, mã APPROVE (`da545b15..4275991b`). Còn một trường hợp không bắt được, không chặn: giữa hai trang vừa có chuyến về riêng tư vừa có chuyến khác được chia sẻ thì mức chỉ cũ đi tới lần đọc sau.
- Phải merge PR phiếu travel-spec #240 và ghim lại `specs/` trước khi merge PR #249.
- Đã merge travel-spec #240 (`2c9bf3b`) theo lời Sang, ghim lại `specs/` vào commit đó.

## Sau khi merge (#249, `b8b4fee0`)

- Chạy lại `test/staging/community_share_staging_test.dart` với staging: 2 ca không token đạt, 2 ca cần token bỏ qua.
- Ghi checklist, dashboard: RD-36 còn thiếu bước thử nào; màn Xoá tài khoản (RD-74) không hiện sai số, chỉ ghi câu dự phòng "Mọi chuyến đi" vì danh sách trong bộ nhớ luôn rỗng, thêm việc J41.
- Ghi nhận: Sang báo 30/12/2026 "SP-37 đạt rồi" (các bước ở `TEST_PLAN.md`). Máy, phiên bản Android và bản app đã dùng chưa ghi lại. Phần cần token của TC-T172-14 vẫn chưa chạy.

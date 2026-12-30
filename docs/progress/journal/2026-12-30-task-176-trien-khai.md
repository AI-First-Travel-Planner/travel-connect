# 30/12/2026 · TASK-176 triển khai: số chuyến ở màn Xoá tài khoản

- Nhánh `app/feat/task-176` từ `main` (`0a8036b5`, spec `d05db75`), cỡ L: `eb8737d8`, `8f091315` test đỏ, rồi `feat(`.
- Làm: `accountTripCountProvider` đọc `pagination.total` của `GET /trip/trips` (`limit=1`), một lần mỗi lần mở màn. Màn không đọc `AppState.trips` nữa; chưa có số hoặc bằng 0 thì ghi "Mọi chuyến đi".
- Provider dùng `ref.read` với repository: lúc đóng phiên `app.dart` làm mới repository, `watch` thì gọi thừa một lần. Thử đổi sang `watch` hoặc bỏ `autoDispose` thì TC-T176-8, TC-T176-6 đỏ đúng chỗ.
- Mở B-40: chuyển chuyến cho người đi cùng (AC-TK-08.1) và nguồn đếm mới khi Backend có chuyến đi nhóm (phiếu §11 A3).
- Kiểm: `flutter test test/features/profile test/privacy_delete_test.dart test/settings_screen_test.dart test/app/sign_out_test.dart` 405 đạt; `flutter analyze` sạch; `flutter build apk --flavor dev --debug -P kotlin.incremental=false` và `check-android.sh devDebug` đạt; `node scripts/dashboard/build.mjs --check` mã 0.
- Chưa làm: SP-40 (thử tay trên staging). Coverage chưa đo, `CI` đang tắt.

# 30/12/2026 · TASK-176 triển khai: số chuyến ở màn Xoá tài khoản

- Nhánh `app/feat/task-176` từ `main` (`0a8036b5`, spec `d05db75`), cỡ L: `eb8737d8`, `8f091315` test đỏ, rồi `feat(`.
- Làm: `accountTripCountProvider` đọc `pagination.total` của `GET /trip/trips` (`limit=1`), một lần mỗi lần mở màn. Màn không đọc `AppState.trips` nữa; chưa có số hoặc bằng 0 thì ghi "Mọi chuyến đi".
- Provider dùng `ref.read` với repository: lúc đóng phiên `app.dart` làm mới repository, `watch` thì gọi thừa một lần. Thử đổi sang `watch` hoặc bỏ `autoDispose` thì TC-T176-8, TC-T176-6 đỏ đúng chỗ.
- Mở B-41: chuyển chuyến cho người đi cùng (AC-TK-08.1) và nguồn đếm mới khi Backend có chuyến đi nhóm (phiếu §11 A3).
- Kiểm: `flutter test test/features/profile test/privacy_delete_test.dart test/settings_screen_test.dart test/app/sign_out_test.dart` 405 đạt; `flutter analyze` sạch; `flutter build apk --flavor dev --debug -P kotlin.incremental=false` và `check-android.sh devDebug` đạt; `node scripts/dashboard/build.mjs --check` mã 0.
- Chưa làm: SP-40 (thử tay trên staging). Coverage chưa đo, `CI` đang tắt.

## Review lần 1: REQUEST CHANGES

- Phạm vi `0a8036b5..a710a5c6`. Mã đúng AC-01 → 07 và §6, hai điểm phải sửa.
- Đã sửa: B-40 trùng số với `main` (quyền xem ảnh), đổi mục của phiếu này sang B-41.
- Đã thêm test: đóng phiên thay `AppState` khi màn còn trong cây thì vẫn một lời gọi. Đổi `late final` thành đọc `AppScope.of` thì ca này đỏ. Mã trong `lib/` không đổi.
- Ghi nhận ngoài phạm vi: dựng app thật, xoá tài khoản xong còn 2 lời gọi danh sách chuyến không từ RD-74. Chưa rõ nguồn, chưa đo trên `main`.

## Review lần 2: APPROVE

- Phạm vi `e8107553..cb97726f`, đủ 10 mục đạt, không có điểm chặn hay nên sửa. Sau `cb97726f` chỉ thêm mục này vào journal.
- Kiểm lại trên `cb97726f` (đã gộp `main`): cùng bộ test ở trên, 406 đạt; `flutter analyze` sạch; dashboard `--check` mã 0. `lib/`, `android/` không đổi so với `a710a5c6` nên không build lại.

## Thử tay

- Ghi nhận: Sang báo "SP-40 đạt rồi" (30/12/2026) → checklist F-08, RD-74 và dashboard ghi SP-40 đạt. Máy, phiên bản Android và bản app dùng để thử chưa được nêu. SP-40 dừng ở "Giữ tài khoản", không gồm bước xác nhận xoá.

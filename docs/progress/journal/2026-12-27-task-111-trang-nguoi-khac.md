# 27/12/2026 · TASK-111 · RD-08 trang người khác, theo dõi nối staging

- Cỡ L. Thêm `PersonProfileDto`, `PeopleApi`, `RemotePeopleRepository`; `data_overrides` đổi cổng `peopleRepositoryProvider` sang backend ở mọi bản. Thành phố đã tới, chuyến đi cùng, mời trả `UnsupportedFailure`, không gọi mạng.
- Ghi nhận: Sang phán Type B 26/12 (TASK-111 §11 A7) → ẩn thẻ Check-in ở RD-08, đổi đúng 3 dòng kỳ vọng (`person_screen_test.dart` ×2, `person_sheets_test.dart` ×1), treo hard rule #3 cho đúng các dòng đó. Lệch page spec RD-08 dòng 26 (ba thẻ) có chủ ý; khoá `personTabCheckins`, `personNoCheckins` để lại trong ARB.
- Đỏ trước (`4d67244`): `remote_people_repository_test.dart` không nạp được vì thiếu lớp; 3 ca widget đỏ (FR-T092-3, ẩn bài, TC-T111-14). TC-T111-13 xanh ngay, chốt hành vi riêng tư có từ TASK-092.
- `build_runner` sinh lại cả các file `.g.dart`/`.freezed.dart` khác (chỉ khác xuống dòng; riêng `place_dto.g.dart` lệch nội dung so với bản đã commit): đã trả về, chỉ giữ 3 file của phiếu.
- Kiểm: `flutter test --coverage` 2444 ca xanh, 47 bỏ qua; `flutter analyze` sạch; coverage toàn hệ 93,4%, tạo chuyến đi 96,5%, hồ sơ và xoá tài khoản 93,3%; build APK dev debug (`-P kotlin.incremental=false`, JDK 21) và `check-android.sh devDebug` đạt; ca staging không token xanh; `build.mjs --check` mã 0.
- Chưa làm: ca staging có token (thiếu `STAGING_ID_TOKEN`), smoke trên máy thật (mở trang một người từ bảng tin, theo dõi, bỏ theo dõi). Bỏ chặn vẫn chạy bản mẫu tới TASK-112 (§11 A8).

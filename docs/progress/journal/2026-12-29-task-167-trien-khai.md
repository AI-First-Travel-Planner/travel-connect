# 2026-12-29 — TASK-167 công tắc Hồ sơ công khai (RD-36f)

- Làm: công tắc ở tấm Sửa hồ sơ; bấm Lưu thì `PUT /community/me/profile` gửi `profileVisibility` theo vị trí đang hiện. 3 khoá ARB. Không đổi contract, không thêm package.
- Test đỏ trước (chưa có `visibility`), rồi xanh: `flutter test -j 1 test/features/profile test/core/l10n` 209 ca. Không chạy cả bộ; coverage chưa đo (workflow CI đang tắt).
- `flutter analyze` sạch. `flutter build apk --flavor dev --debug --android-project-arg=kotlin.incremental=false` đạt (pub cache khác ổ với dự án). `check-android.sh devDebug` đạt (JDK 21).
- Review lượt một NEEDS-FIX: TC-T167-8 chạm hai lần nên không bắt được việc mất chốt "đang lưu". Đã sửa test (bỏ chốt thì đỏ, có chốt 26 ca xanh), thêm kiểm bước trả lại giá trị ở test staging, trả dẫn chiếu journal cho B-37.
- Kiểm lại trước PR trên `8da0e2b7`: `flutter test -j 1 test/features/profile test/core/l10n test/me_screen_test.dart` 231 ca đạt (hai lượt trước dừng vì máy hết bộ nhớ); `flutter analyze` sạch; build debug, `check-android.sh devDebug`, build appbundle prod release đạt (heap Gradle 2 GB cho lần chạy này); `dashboard --check` mã 0. Review lượt hai: APPROVE.
- Chưa chạy: TC-T167-13 (staging, cần token tài khoản thử) và SP-33. B-37 còn mở tới khi chạy hai ca này.

## Đóng B-37 (30/12/2026)

- Ghi nhận: Sang chốt "SP-33 đạt rồi, đóng B-37 đi". TC-T167-13 đã đạt trên staging cùng ngày. Máy, phiên bản Android và bản app đã dùng chưa ghi lại.

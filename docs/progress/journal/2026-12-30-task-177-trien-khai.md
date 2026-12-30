# TASK-177 — xin quyền máy ảnh trước khi chụp (RD-36)

- Cỡ L (quyền máy, `AndroidManifest.xml`), phiếu PASS `/task-review` lượt hai, spec ghim `b3bde0d` (sau khi gộp `main`; phiếu 177 không đổi so với `bd883f8`).
- Làm: khai `CAMERA` kèm hai `uses-feature` không bắt buộc; kênh `vn.travelconnect.app/camera_permission` đọc quyền; `media_permission_sheet.dart` giải thích trước hộp của Android; từ chối thì câu dưới ảnh và nút "Mở Cài đặt", cho quyền rồi quay lại thì câu tự mất.
- Đọc quyền ngay trong tấm "Ảnh đại diện" (tấm chưa đóng), nên chạm đúp không mở hai tấm và đóng tấm giữa chừng thì dừng.
- Dòng dưới ảnh đọc lại quyền cả khi được dựng lại, vì cuộn xa thì `ListView` gỡ dòng này và lỡ lúc app trở lại.
- Kiểm ở `d361db2e`: `flutter test -j 2` cho `test/features/profile`, `test/core/{media,shared/media,l10n,di}`, `test/android`, `me_screen`, `settings_screen`, `privacy_delete`: 495 ca đạt. `flutter analyze` sạch; build APK dev debug và `check-android.sh devDebug` đạt; manifest gộp chỉ thêm `CAMERA`, hai `uses-feature` máy ảnh giữ `required="false"` (TC-T177-11).
- Review: APPROVE cả hai lượt. Lượt một nêu hai điểm nhẹ, đã sửa kèm ca test: màn khác đè lên lúc đọc quyền làm dòng "Chụp ảnh" không bấm lại được; thiếu ca cuộn xa. Lượt hai xem `1b58de9f..d361db2e`.
- Chưa làm: SP-41 trên máy thật (Android 8 và 15 hoặc 16), đối chiếu hình thật với mockup. Coverage chưa đo, `CI` đang tắt.

## Thử tay

- Ghi nhận: Sang báo 30/12/2026 "SP-41 đạt rồi" (các bước ở `TEST_PLAN.md`). SP-41 yêu cầu thử cả Android 8 và Android 15 hoặc 16; máy, phiên bản Android và bản app đã dùng chưa ghi lại.

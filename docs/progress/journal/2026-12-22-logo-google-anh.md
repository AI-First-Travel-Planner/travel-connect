# 2026-12-22 · Lấy lại logo Google bằng ảnh từ ui-v2

Ghi nhận: Sang chốt "đọc nhánh ui-v2 commit fix logo google để merge vào nhánh này" → khôi phục logo ảnh của `5111439`, bỏ một phần của `42552b6` (giữ bản gốc ui-nen-mock); chỉ đổi phần logo Google, không đụng phần còn lại của `42552b6`.

## Bối cảnh
- `5111439 fix(auth): use image asset for Google logo` (nhánh `app/feature/ui-v2`) đã vào lịch sử nhánh này qua lần gộp ui-v2.
- `42552b6` (22/12, ghi ở `2026-12-22-gop-ui-v2.md`) đưa nút Google về bản vẽ `_GoogleLogoPainter`, gỡ `gg_logo.png`, dòng `assets/images/` trong pubspec và nhóm test Google.

## Thay đổi
- Đảo ngược đúng 4 file của `42552b6`: `assets/images/gg_logo.png`, `google_button.dart` (`Image.asset` 20×20), `pubspec.yaml` (`assets/images/`), nhóm test `RD-71 artboard g, h: Google` trong `auth_screen_form_test.dart`.

## Kiểm chứng
- `flutter test test/features/auth`: 73 test đạt.
- `flutter analyze lib/features/auth test/features/auth`: không có lỗi.

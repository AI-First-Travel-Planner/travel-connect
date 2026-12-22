# 2026-12-22 · Lấy lại logo Google bằng ảnh từ ui-v2

Ghi nhận: Sang chốt "đọc nhánh ui-v2 commit fix logo google để merge vào nhánh này" → khôi phục logo ảnh của `5111439`, bỏ một phần của `42552b6` (giữ bản gốc ui-nen-mock); chỉ đổi phần logo Google, không đụng phần còn lại của `42552b6`. Treo hard rule #1 (không có TASK, chốt miệng thay spec, theo `00-authority` §A).

Ghi nhận: Sang chốt "tải logo chính thức của Google rồi sửa tiếp" (sau review PR #32 REQUEST CHANGES) → thay `gg_logo.png` bằng file chính thức của Google, sửa test và các điểm review. Không treo thêm luật.

## AC (EARS)
- Khi hiện nút Google, hệ thống hiển thị logo chữ G bằng ảnh `assets/images/gg_logo.png`, cỡ 20dp, không vẽ bằng `CustomPaint`.
- Ảnh logo có nền trong suốt (PNG có kênh alpha), để ở giao diện tối không thành ô trắng trên nền `surface` tối.
- Khi giao diện tối bật, nút Google dùng màu `surface` của bảng màu tối.
- Ảnh logo được khai trong `pubspec.yaml` và nạp được từ gói app.
- Logo không vào cây đọc màn hình; trình đọc màn hình chỉ đọc chữ của nút.
- Với chữ hệ thống 130% trên 4 khổ màn 360–430dp, nút Google không tràn.

## Bối cảnh
- `5111439 fix(auth): use image asset for Google logo` (nhánh `app/feature/ui-v2`) đã vào lịch sử nhánh này qua lần gộp ui-v2.
- `42552b6` (22/12, ghi ở `2026-12-22-gop-ui-v2.md`) đưa nút Google về bản vẽ `_GoogleLogoPainter`, gỡ `gg_logo.png`, dòng `assets/images/` trong pubspec và nhóm test Google.

## Thay đổi
- Lượt 1 (`eb60b56`): đảo ngược đúng 4 file của `42552b6`: `assets/images/gg_logo.png`, `google_button.dart` (`Image.asset` 20×20), `pubspec.yaml` (`assets/images/`), nhóm test `RD-71 artboard g, h: Google` trong `auth_screen_form_test.dart`.
- Review PR #32 lượt 1: REQUEST CHANGES. `gg_logo.png` cũ là PNG bảng màu, không có `tRNS`, nền trắng đặc; test giao diện tối không gọi `AppColors.apply(Brightness.dark)`.
- Lượt 2: `gg_logo.png` thay bằng file chính thức của Google (nguồn, điều khoản: `assets/images/CREDITS.md`); logo `excludeFromSemantics`; bỏ 4 màu `AppIllustration.google*` không còn dùng; test kiểm nền trong suốt, nạp được từ gói app, giao diện tối chạy bảng màu tối thật.

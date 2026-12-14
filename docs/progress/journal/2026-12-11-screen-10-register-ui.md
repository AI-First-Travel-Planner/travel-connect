# 2026-12-11 · Screen 10 · Tạo tài khoản (Đăng ký) (UI + kiểm tra cục bộ)

- Chủ dự án chuyển ưu tiên sang Luồng 1 – Mở ứng dụng & Xác thực; phần tạo chuyến đi giữ ở màn 04 để làm tiếp sau.
- Repo trước lượt này chỉ có màn 01, 02, 03, 04, 05; các màn 10, 17, 41, 20, 21 chưa có gì. `specs/`/TASK chưa gắn (BLOCKERS B-06) nên bám frame Figma + yêu cầu chủ dự án.
- Figma (trang App Screens, section "Tài khoản & Chuyến đi"): Screen 10 · Đăng ký = frame 29:3073 (393x852). Prototype: nút "Đăng ký" -> 41:4617 (màn xác thực, chưa làm); "Đăng nhập" -> 13:107 (màn 01).
- Frame: Top App Bar 393x56 "Tạo tài khoản" (Inter SemiBold 18/24 `#0F172A`) + back 48dp; Content padding 16, gap 16:
  - 4 Text Field (label Medium 14/20 `#0F172A`, ô 52dp trắng viền `#E2E8F0` bo 12, icon dẫn 20dp, placeholder muted `#64748B` 14/20): "Họ và tên"/"Nhập họ và tên", "Email"/"Nhập địa chỉ email", "Mật khẩu"/"Tối thiểu 8 ký tự" (trailing icon hiện/ẩn), "Xác nhận mật khẩu"/"Nhập lại mật khẩu".
  - Button chính `#0F766E` 48dp bo 12 chữ trắng "Đăng ký".
  - Or divider: đường `#F1F5F9` + "hoặc" 12/16 muted.
  - Google sign-in: 48dp trắng viền `#CBD5E1` bo 12, "G" 18/24 + "Tiếp tục với Google" 14/20 SemiBold.
  - Sign in row: "Đã có tài khoản?" (14/20 `#475569`) + "Đăng nhập" (`#0F766E` Medium) -> màn 01.
- Việc đã làm: `lib/features/auth/presentation/register_screen.dart` (màn 10, form mở trống, lỗi ngay dưới ô: thiếu họ tên/email/mật khẩu/xác nhận, email sai định dạng, mật khẩu < 8, xác nhận không khớp; nút quay lại về màn 01); nối chữ "Đăng ký" ở màn 01; luồng Đăng nhập → Trang chủ giữ nguyên.
- Asset/chi tiết còn thiếu: icon SVG gốc Figma chưa tải (dùng Material gần nhất); font Inter chưa bundle; logo Google dùng `assets/google_logo.png` (đã thay chữ "G" 11/12); màn xác thực 41:4617 chưa làm (nút Đăng ký khi hợp lệ chỉ hiện SnackBar mock, chưa gửi email).
- Kiểm chứng: `flutter analyze` = No issues found!; `flutter test test/app_flow_test.dart` = 12/12 pass (thêm: mở màn 10 trống từ màn 01 + quay lại; báo lỗi dưới ô khi dữ liệu sai); ảnh thật `test/goldens/screen10-393x852.png`, `screen10-400x626.png`. Preview: http://127.0.0.1:8766/ (màn 01 → Đăng ký).
- Chưa commit; dừng ở màn 10 chờ duyệt.
- 11/12/2026 (sửa): nút "Tiếp tục với Google" thay chữ "G" bằng `assets/google_logo.png` (24x24, BoxFit.contain) dùng lại cách hiển thị của màn 01; cụm logo + chữ 12dp căn giữa theo Figma. `flutter analyze` sạch; `flutter test test/app_flow_test.dart` 12/12 pass; golden `test/goldens/screen10-*.png` đã cập nhật; preview 8766 đã restart. Chưa commit.

# 2026-12-11 · Screen 17 · Xác minh email (UI + trạng thái giả lập)

- Chủ dự án yêu cầu triển khai màn 17, nối từ nút Đăng ký ở màn 10; chỉ frontend, email giả lập cục bộ; dừng ở màn 17 chờ duyệt.
- Figma App Screens (section "Xác thực & Khôi phục"): Screen 17 · Xác minh email = frame 41:4617 (393x852). Prototype: nút "Gửi lại email xác minh" (41:4635) -> 63:6425 (Screen 41 · Email đã xác minh, chưa làm).
- Frame: Content căn giữa, padding 16, gap 24:
  - Icon circle 96dp nền `#EFF6FF` bo tròn, icon phong bì 40dp (chưa có SVG gốc -> Material `mail_outline`).
  - Tiêu đề "Xác minh email của bạn" H2 22/28 SemiBold `#0F172A`, letter-spacing -0.25.
  - Mô tả 14/20 `#475569`: "Chúng tôi đã gửi liên kết xác minh tới email bạn đăng ký. Bạn cần xác minh email trước khi sử dụng tài khoản."
  - Email chip: trắng, viền `#E2E8F0`, bo 12, padding 16/12, icon mail 20dp + email 14/20 Medium.
  - Helper 12/16 muted: "Chưa nhận được? Kiểm tra thư mục spam hoặc gửi lại email."
  - Actions: Button chính `#0F766E` "Gửi lại email xác minh" 48dp; Button Ghost "Dùng email khác" 48dp.
- Việc đã làm: `lib/features/auth/presentation/verify_email_screen.dart`; màn 10 khi form hợp lệ chuyển sang màn 17 với email đã trim (bỏ khoảng trắng đầu/cuối), form lỗi thì ở lại màn 10; "Gửi lại email xác minh" và "Dùng email khác" là mô phỏng cục bộ (SnackBar / quay lại màn 10), chưa gọi API hay gửi thư thật.
- Kèm theo: dọn `test/widget_test.dart` (template cũ tham chiếu `MyApp` không còn tồn tại) thành smoke test khởi động `TravelConnectApp`.
- Asset/chi tiết còn thiếu: icon SVG gốc Figma chưa tải (dùng Material gần nhất); font Inter chưa bundle; màn 41 (Email đã xác minh) chưa làm.
- Kiểm chứng: `flutter analyze lib/ test/` = No issues found!; `flutter test` = 17/17 pass (thêm: màn 10 hợp lệ -> màn 17 hiện email đã trim; email sai -> lỗi tại màn 10); golden `test/goldens/screen17-393x852.png`. Preview: http://127.0.0.1:8766/ (Đăng ký -> màn 10 -> Đăng ký -> màn 17).
- Chưa commit; dừng ở màn 17 chờ duyệt.

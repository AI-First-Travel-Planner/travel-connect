# 2026-12-11 · Screen 04 · Tạo chuyến đi (2/2) (UI mock, chưa nối API)

- Chủ dự án yêu cầu triển khai màn 04 theo frame Figma 13:310, tái sử dụng luồng điều hướng bước 2, giữ dữ liệu bước 1 và lựa chọn bước 2 trong suốt lượt tạo; dừng ở màn 04, chưa commit.
- Đối chiếu frame 13:310 (get_screenshot + get_design_context + get_interaction_context):
  - Top App Bar 393x56 "Tuỳ chọn thêm" (Inter SemiBold 18/24, `#0F172A`), nút back 48dp.
  - Step: "Bước 2/2 · Tuỳ chọn" (`#0F766E`, Medium 14/20) + badge "Có thể bỏ qua" (nền `#F1F5F9`, chữ `#475569` 12/16 Medium) + progress 2/2 đoạn đều `#0F766E` 4dp bo tròn.
  - Card "Số người đi" (nền trắng, viền `#E2E8F0`, bo 12, padding 16/12) + helper 12/16 `#64748B` + stepper tròn 40dp viền `#CBD5E1`, số 18/24 SemiBold, mặc định 2.
  - "Giờ khởi hành" / "Giờ kết thúc": label 14/20 Medium, ô 52dp trắng viền `#E2E8F0` bo 12, icon 20dp, giá trị `--:--` muted `#64748B`, helper "Tuỳ chọn".
  - Chip group "Sở thích" (Ẩm thực*, Thiên nhiên, Văn hoá, Mua sắm*, Nghỉ dưỡng), "Loại chuyến đi" (Một mình, Cặp đôi, Gia đình*, Bạn bè), "Phương tiện mong muốn" (Xe máy*, Ô tô, Máy bay, Tàu, Xe khách) — chip 36dp bo tròn 999; chọn: nền `#F0FDFA`, viền `#0F766E`, chữ `#0F766E` + icon check 16dp; chưa chọn: nền trắng, viền `#E2E8F0`, chữ `#0F172A`.
  - Bottom action bar 393x73 trắng viền trên `#F1F5F9`: "Quay lại" (Secondary: trắng, viền `#0F766E`, chữ `#0F766E`) 48dp + nút chính `#0F766E` chữ trắng "Tạo lịch trình".
  - Prototype: "Quay lại" -> 13:234 (màn 03); nút chính -> 13:420.
- Asset/chi tiết còn thiếu: icon SVG gốc từ Figma (check/plus/back/edit/schedule) chưa tải về repo — dùng icon Material gần nhất; font Inter chưa bundle.
- Việc đã làm: `lib/features/trip_create/presentation/trip_options_screen.dart` (màn 04 thật, thay `_Step2Placeholder`); `TripOptionsDraft` giữ lựa chọn bước 2 tại màn 03 để sửa bước 1 rồi Tiếp tục vẫn còn lựa chọn; màn 03 truyền danh sách điểm đến theo thứ tự (bỏ ô trống), ngày đi, ngày về, ngân sách; date picker ngày về không sớm hơn ngày đi; preview `?screen=options` trong `main.dart` (mock).
- Kiểm chứng: `flutter analyze` = No issues found!; `flutter test test/app_flow_test.dart` = 8/8 pass (thêm: sang Bước 2/2 rồi quay lại giữ dữ liệu; màn 04 đủ mục + trạng thái chọn ban đầu; sửa bước 1 rồi Tiếp tục lần nữa vẫn giữ lựa chọn); ảnh `screen04-393x852.png`, `screen04-400x574.png` trên phiên 8766.
- Chưa commit; dừng ở màn 04 chờ duyệt.

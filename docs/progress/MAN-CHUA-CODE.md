# Màn chưa code UI

> Đối chiếu ngày 22/12/2026, nhánh `app/fix/bug-009-016`. Ngày 24/12 chỉ cập nhật lại bốn màn RD-60, 09, 08, 10.
> Nguồn: danh mục 41 màn ở [`spikes/design/DANH-MUC.md`](../../spikes/design/DANH-MUC.md), so với màn có trong `lib/features/*/presentation/` và các màn chờ, thông báo "sẽ làm sau" đang có trong app.
> Chưa so từng trạng thái con (a, b, c…) của các màn đã code với artboard, nên màn đã code vẫn có thể còn trạng thái chưa làm.

## Tổng

| Tình trạng | Số màn |
|---|---|
| Chưa code UI | 20 |
| Mới làm một phần | 2 |
| Đã code UI | 19 |
| **Tổng** | **41** |

## Chưa code UI (20 màn)

### Lên lịch bằng AI

| Màn | Tên | Trong app hiện giờ |
|---|---|---|
| RD-64 | Chi phí ước tính | Chạm vào chỉ hiện thông báo "sẽ làm sau" (`lib/features/itinerary/presentation/detail_screen.dart:49`) |
| RD-65 | Tối ưu lịch trình | Chạm vào chỉ hiện thông báo "sẽ làm sau" (`lib/features/itinerary/presentation/day_plan_view.dart:482`) |
| RD-28 | Trợ lý AI | Chưa có |

### Chuyến đi

| Màn | Tên | Trong app hiện giờ |
|---|---|---|
| RD-57 | Chi tiết hoạt động | Chưa có |
| RD-58 | Di chuyển giữa hai nơi | Chưa có |
| RD-18 | Thêm vào lịch | Chưa có |
| RD-19 | Tour | Chưa có |
| RD-56 | Bản đồ chuyến đi | Chạm vào chỉ hiện thông báo "sẽ làm sau" (`lib/features/itinerary/presentation/day_plan_view.dart:354`) |
| RD-66 | Hôm nay trên đường đi | Chưa có |
| RD-13 | Đi cùng nhau | Nút Rời chuyến và Xin vào bằng mã ở RD-11 đang báo "sẽ làm ở RD-13" |
| RD-54 | Quét hoá đơn | Chưa có |
| RD-16 | Xuất lịch trình | Chưa có |
| RD-15 | Nhìn lại chuyến đi | Chưa có |

### Khám phá và cộng đồng

| Màn | Tên | Trong app hiện giờ |
|---|---|---|
| RD-03 | Cộng đồng, trò chuyện | Tab dưới đang dùng màn chờ (`lib/features/trip_create/presentation/home_screen.dart:119`) |
| RD-04 | Tìm | Chưa có |
| RD-02 | Bản đồ khám phá | Chưa có |
| RD-06 | Chi tiết địa điểm | Chưa có |
| RD-25 | Sự kiện | Chưa có |
| RD-50 | Check-in | Chỉ có thẻ hiện bài check-in ở Trang cá nhân, chưa có màn tạo bài |
| RD-42 | Đóng góp địa điểm | Chưa có |

## Mới làm một phần (2 màn)

| Màn | Tên | Đã có | Còn thiếu |
|---|---|---|---|
| RD-22 | Chi tiêu | Bản rút gọn trong tab chuyến: đã chi trên ngân sách, còn lại, cảnh báo 80% và 100% (`lib/features/itinerary/presentation/itinerary_screen.dart:106`) | Ghi, sửa, xoá khoản chi; chia tiền giữa các thành viên; Ví gom mọi chuyến |
| RD-14 | Chia sẻ chuyến đi | Ba mức xem, chép, gửi, đổi link, chọn phần người xem thấy, đăng, sửa, gỡ bài (`lib/features/share/`, TASK-049, 050) | Mở từ menu lịch trình RD-63; dòng Xem bài đăng; menu trên bài của mình ở RD-60 |

## Đã code UI (19 màn)

| Nhóm | Màn |
|---|---|
| Lên lịch bằng AI | RD-01 Trang chủ · RD-31 Thông tin chuyến · RD-61 AI đang lên lịch trình · RD-62 So sánh 3 phương án · RD-63 Lịch từng ngày, tùy chỉnh |
| Chuyến đi | RD-11 Chuyến đi của tôi |
| Khám phá và cộng đồng | RD-60 Khám phá · RD-09 Bài đăng và bình luận · RD-08 Trang người khác · RD-10 Chuyến được chia sẻ (dữ liệu mẫu, TASK-089 đến 093, BLOCKERS B-17) |
| Tài khoản (đủ cả nhóm) | RD-70 Hướng dẫn lần đầu · RD-71 Đăng ký, đăng nhập · RD-72 Xác minh email, đặt lại mật khẩu · RD-36 Trang cá nhân · RD-73 Hồ sơ du lịch · RD-05 Thông báo · RD-39 Cài đặt · RD-47 Quyền riêng tư · RD-74 Xoá tài khoản |

Ghi chú: RD-05 Thông báo đã có giao diện nhưng đang hiện thông báo mẫu, vì API contract chưa có phần thông báo (`lib/app/app_state.dart:15`).

# Trang chủ RD-01: mở mục "Lịch trình mọi người đã đi"

- Người yêu cầu: Sang, 31/12: "ở trang chủ mở section lịch trình tham khảo".
- Ghi nhận: Sang chốt (31/12) thẻ "Ghép từ dữ liệu có" và "Chốt tại chỗ, code luôn" → mở mục theo dữ liệu staging đang trả, không viết phiếu; treo rule 11 (cỡ M cần phiếu + `/task-review`) theo `00-authority` §A.
- Thay chốt 24/12 (ẩn mục vì chưa có danh sách) và AC-7 của TASK-084: staging có `GET /community/feed?tab=for_you` trả mọi chuyến công khai.

## AC

1. WHEN Trang chủ hiện, THE SYSTEM SHALL đọc `GET /community/feed?tab=for_you` (10 bài) và hiện mục sau "Thử một ý tưởng", bỏ chuyến của mình, bài và người đã ẩn, chặn.
2. Mỗi thẻ: ảnh theo điểm đến đầu (chưa có ảnh riêng thì ảnh chung), tên ghép từ điểm đến, "{n} ngày · {k} điểm dừng", người đăng, nút "Dùng lịch này".
3. WHEN chạm thẻ, THE SYSTEM SHALL mở RD-10; WHEN bấm "Dùng lịch này", mở RD-10 kèm tấm dùng lịch.
4. IF không còn chuyến nào của người khác, THE SYSTEM SHALL ẩn cả mục; đang tải, lỗi, mất mạng báo ngay ở mục, có "Thử lại".

## Khác design RD-01

Staging chưa trả tên lịch và ảnh bìa (`SharedTripSummary`), nên tên và ảnh ghép từ điểm đến.

## Test đổi kỳ vọng (theo câu chốt trên)

Hai ca đang đòi mục này phải ẩn: `test/trip_create_widget_test.dart` và `test/features/trip_create/home_compose_to_trip_test.dart`.

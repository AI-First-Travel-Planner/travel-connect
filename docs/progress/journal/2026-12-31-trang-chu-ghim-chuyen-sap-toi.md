# Trang chủ RD-01: ghim chuyến sắp tới

- Người yêu cầu: Sang, 31/12: "ở trang chủ tôi muốn nếu sắp tới có lịch trình thì ghim lịch trình đó trong trang chủ".
- Ghi nhận: Sang chốt (31/12) "làm kiểu ảnh lớn đi" → làm kiểu A trong `spikes/design/rd-01-ghim-chuyen-sap-toi.html` cùng cách ghim đã trình. Cỡ S, không phiếu; treo hard rule #1 theo `00-authority` §A.
- Trước đó: mục "Chuyến của bạn" chỉ lấy hai chuyến cập nhật gần nhất, không ghi ngày, nên chuyến sắp đi có thể bị ẩn.

## AC

1. WHEN có chuyến đã có lịch trình và chưa qua hết ngày về, THE SYSTEM SHALL ghim đúng một chuyến có ngày đi sớm nhất ở đầu mục "Chuyến của bạn", không giới hạn còn bao xa.
2. Thẻ ghim SHALL có ảnh theo điểm đến đầu (chưa có ảnh riêng thì ảnh chung), "{điểm đến}, {số ngày}", khoảng ngày và nhãn: "Còn {n} ngày", hôm trước ngày đi là "Ngày mai đi", từ ngày đi tới hết ngày về là "Đang đi · Ngày {x}/{y}". Ngày tính theo giờ Việt Nam.
3. IF trạng thái lịch khác "Đã lưu lịch trình", THE SYSTEM SHALL ghi thêm trạng thái đó trên thẻ.
4. WHEN chạm thẻ, THE SYSTEM SHALL mở lịch trình của chuyến.
5. Dưới thẻ ghim vẫn tối đa hai chuyến cập nhật gần nhất, không lặp chuyến đã ghim. Dòng lượt AI trong phiên giữ nguyên, kể cả khi là lượt lên lịch lại của chuyến đang ghim.
6. IF không có chuyến đủ điều kiện, THE SYSTEM SHALL giữ Trang chủ như cũ. WHEN app trở lại màn hình sang ngày mới, THE SYSTEM SHALL tính lại nhãn.

## Chưa làm

- Việc kế tiếp trong hôm nay trên thẻ (AC-CD-40.2): cần đọc thêm lịch của chuyến, Sang chưa yêu cầu.
- Page spec `rd-01-trang-chu.md` mới có thẻ ảnh lớn cho chuyến đang đi, chưa có cho chuyến sắp đi; `specs/` chỉ đọc, cần PR riêng ở travel-spec. PRD AC-CD-40.5 đã sửa.

## Test cũ đổi dữ liệu đầu vào

Năm ca ở `home_trips_remote_test.dart` (BUG-028) kiểm dòng chuyến thường, nhưng dữ liệu mẫu chỉ có chuyến đã lưu nên nay lên thẻ ghim. Đổi đầu vào (thêm một chuyến đi sớm hơn, hoặc để chuyến chưa có lịch), giữ nguyên mọi giá trị mong đợi.

## Dashboard

28 route mới trên staging đã được PR #353 gắn màn trước; khi gộp `main` giữ bản đó, PR này chỉ còn dòng RD-01.

## Kiểm

- 17 file test có dựng Trang chủ: 298 ca xanh trên máy (`flutter test` cho `test/features/trip_create/home_*_test.dart` và 6 file liên quan, gộp lượt để chỉ biên dịch một lần) · `flutter analyze` không có lỗi · `node scripts/dashboard/build.mjs --check` mã 0.
- Chưa build debug, chưa xem trên máy thật.
- Ghi nhận: Sang chốt (31/12) "test xong thì mở PR luôn đi".

## Merge PR #354

- Ghi nhận: Sang chốt (31/12) "merge PR #354 luôn đi" → merge khi chưa build debug, chưa xem trên máy thật, chưa có kết luận review.

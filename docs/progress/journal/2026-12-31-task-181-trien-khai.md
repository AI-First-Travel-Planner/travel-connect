# 31/12/2026 · TASK-181 ảnh điểm đến từ máy chủ ở RD-62, RD-63

- Ghi nhận: Sang chốt "đồng ý, em làm TASK-181 và TASK-182 đi", theo cách chốt cùng ngày: không chạy test, không build trên máy, Sang thử trên staging → treo thứ tự TDD (test đỏ trước), phần kiểm trên máy của rule 05 và DoD rule 04 cho phiếu này. Test vẫn viết kèm.
- RD-62: một bộ tải cho cả danh sách, ba thẻ dùng chung ảnh đầu của điểm đến đầu. RD-63: bộ tải nằm ngoài ảnh bìa ghim nên cuộn không chạy lại bộ tải.
- Nút ⓘ ở RD-63 gỡ hẳn khỏi cây từ 36dp cuộn, không chỉ làm trong suốt: không nhận chạm, trình đọc màn hình cũng không đọc.
- Ngoài §12 của phiếu:
  - `destination_photo_loader.dart`: thêm `provider` vào `LoadedDestinationPhoto`, vì `PlaceImage` nhận `ImageProvider` để giữ góc cắt và lớp tối.
  - `test/support/legacy_trip_overrides.dart`: gắn danh sách ảnh rỗng. `itinerary_flow_test.dart` dựng RD-63 với bộ provider thật nên sẽ gọi mạng, cùng nguyên nhân ghi ở TASK-180 §6.4. Không đổi giá trị kỳ vọng.
- Review độc lập (đọc diff, đối chiếu AC): APPROVE, 2 góp ý nhỏ đã sửa, chưa review lại sau khi sửa: nút ⓘ của RD-63 đặt cuối `Stack` để lúc gỡ không dựng lại hàng tab; bỏ hằng lề riêng ở RD-62, dùng `AppSize.layoutGutter`.
- Kiểm trên máy: chỉ `dart analyze` phần đổi (sạch). Chưa chạy test nào, chưa build, chưa đo coverage.

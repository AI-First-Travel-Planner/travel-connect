# 2026-12-28 · Phiếu địa chỉ thật và ảnh của nơi ở bản đồ (RD-56), TASK-147 và TASK-145

- Việc: bỏ hai điều tạm ở màn Bản đồ (TASK-143 §11 Q2): dòng địa chỉ đang ghi tên điểm đến, và dải ảnh ló chưa có. Contract đã có `Place.address` (place-api v0.2) và `Place.coverPhoto`, `PlaceDetail.photos` (v0.4).
- Sang chốt 28/12 (ba điểm), luật bị treo: không có.
  1. Ảnh lấy **nhiều ảnh từ chi tiết địa điểm** (`GET /place/places/{placeId}`, tối đa 5 ảnh), không chỉ ảnh bìa.
  2. **Không ghi công ảnh ở màn Bản đồ.** Contract §3.7 buộc hiện tác giả, giấy phép ở trang chi tiết; màn Bản đồ không phải trang chi tiết. Rủi ro giấy phép CC: nếu bị phản ánh thì thêm dòng ghi công (phải sửa spec RD-56 trước).
  3. **Tách hai phiếu** cùng chuỗi CH-147: TASK-147 địa chỉ thật (cỡ M); TASK-145 dải ảnh (cỡ M, `blocks` bởi 147 vì cùng sửa tấm dưới). Phiếu 145 không dùng `url_launcher`, không phụ thuộc TASK-138.
- Phát sinh khi chấm phiếu 145 (28/12): bản dev, staging ghi body phản hồi vào nhật ký gỡ lỗi, bộ che chỉ che `token`, `password`, `secret`, `apikey`, `address`, `lat`, `lng`, … nên `photos[].url` (URL ký, CDN giữ tới 30 ngày) sẽ nằm nguyên trong nhật ký. Tách **TASK-146** (thêm khoá `url` vào bộ che, 2 file, quy trình L vì chạm chỗ ghi log), làm trước TASK-145. Chuỗi làm: TASK-147 → TASK-146 → TASK-145.
- Dải ảnh trên máy nhỏ: 360×640 ở cỡ chữ 100% chỉ còn ≈132dp bản đồ nếu thêm dải ảnh 138dp, nên phiếu 145 ẩn dải (không gọi mạng) khi vùng bản đồ thấy được < 160dp. Con số 160 do tôi chọn (một ghim cộng thẻ nổi 70dp, FR-T143-6), chờ Sang xem.
- Vì sao tách: gộp lại hơn 25 file, vượt trần 24 của `task-write`.
- Chưa kiểm được: staging có trả `address`, `coverPhoto`, `photos` thật chưa (token staging hết hạn lúc kiểm; OpenAPI staging có `PlaceResponse.address`, `coverPhoto` nhưng schema `Activity` chỉ hiện `placeId`, trong khi app đang đọc `place` nhúng trong lịch trình và chạy được). Ghi ở §11 của cả hai phiếu; kiểm bằng test staging khi làm.
- Sang duyệt 28/12 sau khi xem PR spec #183: **Q1** của TASK-147 (được sửa hai test cũ đang kỳ vọng địa chỉ là tên điểm đến, `trip_map_screen_test.dart` dòng 204 và TASK-143 TC-06 dòng 725; Type B, hard rule #3 nới theo lời Sang, `00-authority` §A) và **Q7** của TASK-145 (cỡ M, 24 file). Con số ngưỡng 160dp: chưa thấy Sang nói gì, giữ như phiếu. Duyệt cả hai PR, cho merge.

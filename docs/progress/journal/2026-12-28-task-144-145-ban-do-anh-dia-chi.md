# 2026-12-28 · Phiếu địa chỉ thật và ảnh của nơi ở bản đồ (RD-56), TASK-144 và TASK-145

- Việc: bỏ hai điều tạm ở màn Bản đồ (TASK-143 §11 Q2): dòng địa chỉ đang ghi tên điểm đến, và dải ảnh ló chưa có. Contract đã có `Place.address` (place-api v0.2) và `Place.coverPhoto`, `PlaceDetail.photos` (v0.4).
- Sang chốt 28/12 (ba điểm), luật bị treo: không có.
  1. Ảnh lấy **nhiều ảnh từ chi tiết địa điểm** (`GET /place/places/{placeId}`, tối đa 5 ảnh), không chỉ ảnh bìa.
  2. **Không ghi công ảnh ở màn Bản đồ.** Contract §3.7 buộc hiện tác giả, giấy phép ở trang chi tiết; màn Bản đồ không phải trang chi tiết. Rủi ro giấy phép CC: nếu bị phản ánh thì thêm dòng ghi công (phải sửa spec RD-56 trước).
  3. **Tách hai phiếu** cùng chuỗi CH-144: TASK-144 địa chỉ thật (cỡ M); TASK-145 dải ảnh (cỡ M, `blocks` bởi 144 vì cùng sửa tấm dưới). Phiếu 145 không dùng `url_launcher`, không phụ thuộc TASK-138.
- Vì sao tách: gộp lại hơn 25 file, vượt trần 24 của `task-write`.
- Chưa kiểm được: staging có trả `address`, `coverPhoto`, `photos` thật chưa (token staging hết hạn lúc kiểm; OpenAPI staging có `PlaceResponse.address`, `coverPhoto` nhưng schema `Activity` chỉ hiện `placeId`, trong khi app đang đọc `place` nhúng trong lịch trình và chạy được). Ghi ở §11 của cả hai phiếu; kiểm bằng test staging khi làm.

# 01/01/2027 · TASK-192 · RD-50 hiện ảnh của nơi khi check-in

- Ghi nhận: Sang chốt 31/12/2026 "kiem tra nhanh main travel-backend lai lan nua, backend da them nhieu roi, co cai nao thi noi api cai do cho anh" → nối field Backend vừa thêm, không viết phiếu mới, treo luật #1 (`00-authority` §A). Ngày 01/01/2027 Sang giao "Phiên này chỉ làm một việc: hiện ảnh của nơi khi check-in (RD-50, mã TASK-192) rồi mở PR vào main", lấy AC 8 đến 11 dưới đây, không kèm phần tìm bạn bè (TASK-187).
- Hiểu lời giao trên là được làm trước khi sửa page spec (rule 08): `rd-50-check-in.md` còn ghi icon vì lúc viết máy chủ chưa có ảnh; ảnh export có ảnh ở thẻ nơi, prototype có ảnh ở cả dòng nơi và thẻ nơi.
- Cỡ M: hai màn đã có, một endpoint đã gọi, không thêm field hay mã lỗi ngoài contract đã ký, không đổi quyền hay manifest.
- Nguồn: `community-api.md` §2.12, §3.16 `PlaceSuggestion.coverPhoto` (từ v0.5; `specs` ghim `b6ea455`, v0.6); `place-api.md` §3.7 `Photo`; `rd-50-check-in.md` bước 2, bước 3; prototype `spikes/design/man-50.js` (`pk50`, `tk50`: có ảnh thì ảnh, thiếu thì icon loại nơi); travel-backend issue #191 mục 2.

## AC

Giữ số 8 đến 11 của lần viết đầu ngày 31/12 (1 đến 7 là phần tìm bạn bè, ở journal TASK-187).

8. WHEN `coverPhoto` dùng được, THE app SHALL hiện ảnh vuông thay icon loại nơi ở dòng nơi (bước 2) và thẻ nơi đã chọn (bước 3).
9. IF `coverPhoto` là `null`, thiếu, sai hình dạng, không ghi công được hoặc tải lỗi, THEN THE app SHALL hiện icon loại nơi trong khung cùng cỡ; nơi đó vẫn chọn được.
10. WHILE ảnh đang hiện ở bước 2, THE app SHALL có nút "Thông tin ảnh {nơi}" ở cuối dòng, mở tác giả, giấy phép, ảnh gốc; bấm nút này không chọn nơi.
11. THE app SHALL che URL ảnh ký trong nhật ký gỡ lỗi.

## Chọn cách làm

- Ghi công ở bước 2 bằng nút ⓘ dùng chung (`PhotoInfoButton.plain`) như danh sách chọn điểm đến ở RD-31. Bước 3 chỉ có ảnh: cả thẻ đã là nút "Đổi nơi", ảnh vừa được ghi công ở bước 2 và ở RD-06 (contract chỉ buộc ở trang chi tiết).
- Dòng nơi có `coverPhoto` chừa sẵn chỗ nút ⓘ từ lúc ảnh chưa về, để dòng không nhảy khi đang bấm (góp ý của lần review đầu). Ảnh lỗi thì chỗ đó để trống.
- Đọc ảnh bằng luật có sẵn của ảnh điểm đến (`photoFromJson` ở `destination_dto.dart`). Không dùng `coverPhotoUrl` (BUG-064) vì hàm đó chỉ trả địa chỉ ảnh, thiếu phần ghi công.
- Phần tải ảnh máy chủ tách khỏi `DestinationPhotoLoader` thành `ServerPhotoLoader` để hai nơi dùng chung.
- AC 11 không cần sửa mã: nhật ký đã che mọi field `url`. Thêm một ca test giữ luật này.
- Màn Sửa bài (TASK-193) dùng chung thẻ nơi nhưng luôn hiện icon trong khung 56: `CheckIn.place` (§3.14) không có ảnh.

## Không làm

- Gắn chuyến (J60), nơi tự ghim, Hoàn tác xoá bài.

## Test

- Thêm TC-T192-23, 24 (tầng dữ liệu), 25 đến 28 (hai màn), 29 (nhật ký). Không đổi kỳ vọng của ca cũ.
- Chưa chạy test (Sang dặn không chạy `flutter test`). Đã chạy `flutter analyze`, build debug dev, `dashboard --check`; kết quả ở PR.

## Chốt sau khi merge

- Ghi nhận: Sang chốt 01/01/2027 "đồng ý, giữ thẻ nơi bước 3 không có nút ghi công" → giữ nguyên mã và `rd-50-check-in.md` (travel-spec #318). Ghi công ảnh nằm ở bước 2 và RD-06. Không treo luật nào.

## Còn lại

- Thử trên staging: dòng nơi có ảnh và không có ảnh, nút ⓘ, thẻ nơi ở bước 3, chữ 130%.
- Đã xong ở travel-spec #318 (merge 01/01/2027), chờ ghim `specs/`: `rd-50-check-in.md`: dòng Backend; bảng "Khác với ảnh export" bỏ dòng "Ảnh trên thẻ nơi"; bước 2 và bước 3 ghi ảnh, thiếu thì icon; bảng Dữ liệu thêm `coverPhoto`. `TASK-192.md`: §4 đoạn thẻ nơi và quyết định A4 "Thẻ nơi không có ảnh".
- Khi Backend bật ảnh ngoài (`place-api.md` §3.7, chỉ cho bản demo nội bộ), `coverPhoto` là link máy chủ ảnh Google và bước 2 tự tải ảnh các nơi quanh chỗ đứng, trong khi tấm xin quyền vị trí chỉ nêu Vietmap. Chưa kiểm cờ này trên staging; phải tắt ở bản phát hành.

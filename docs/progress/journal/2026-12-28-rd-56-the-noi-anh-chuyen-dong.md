# 2026-12-28 · RD-56 thẻ nổi nhỏ gọn, tấm dưới có ảnh, chuyển động

- Việc: màn Bản đồ chuyến đi. Sang gửi ảnh chụp, yêu cầu cải thiện giao diện; xem bốn bản vẽ rồi duyệt.
- Ghi nhận: Sang chốt "vẫn để như cũ nhưng nhỏ lại và nhìn đẹp hơn" → thẻ nổi giữ đủ tên, địa chỉ, ngày.
- Ghi nhận: Sang chốt "Thẻ nổi thêm viền vào giống màu nét vẽ", "có cả hình ảnh có nhiều hình thì có thể lướt ngang, kích thước vừa phải" → viền 2dp màu ngày; ảnh 156 × 104dp thay cho 128dp và 68% khung ở spec cũ.
- Ghi nhận: Sang chốt "ok duyệt animation, làm luôn đi" → làm ngay theo bản vẽ, treo hard rule #1 (thẻ nổi, chuyển động không có phiếu riêng) và #4 (TASK-146, TASK-145 làm cùng phiên; mỗi việc một commit) theo `00-authority` §A, §C.
- Giá trị test đổi theo bản vẽ Sang duyệt (hard rule #3, §A): tên nơi ở thẻ nổi từ hai dòng thành một dòng (TASK-143 TC-15). Các số của dải ảnh ở TASK-145 §10 đổi theo cỡ mới. Không sửa giá trị test nào khác.

## AC (EARS)
1. WHEN một ghim được chọn THE SYSTEM SHALL hiện thẻ nổi rộng tối đa 212dp (cỡ chữ 100%), ba dòng, mỗi dòng cắt bằng "…", viền 2dp cùng màu tuyến, mũi nhọn chỉ vào ghim.
2. WHEN bản đồ canh khung THE SYSTEM SHALL chừa sẵn chỗ cho thẻ nổi; WHEN nơi chọn đổi THE SYSTEM SHALL dời bản đồ nếu ghim hoặc thẻ nổi bị hàng ngày, tấm dưới che.
3. THE SYSTEM SHALL đặt hai nút cách đáy tấm 12dp và cho hàng ngày cuộn tràn tới mép màn.
4. WHEN chọn nơi khác THE SYSTEM SHALL phóng ghim mới, thu ghim cũ (500ms), bung thẻ nổi (220ms), trượt tấm dưới (220ms); WHEN đổi ngày THE SYSTEM SHALL cho ghim nảy ra lần lượt (420ms, cách nhau 50ms).
5. WHEN chiều cao tấm dưới đổi THE SYSTEM SHALL co giãn trong 220ms; WHEN nhấn nút THE SYSTEM SHALL thu nút còn 97%.
6. WHILE máy bật giảm chuyển động THE SYSTEM SHALL tắt mọi hiệu ứng trên, nội dung không đổi.

## Quyết định khi làm
- `MarkerLayer` của `vietmap_flutter_gl` gắn khoá ngẫu nhiên mỗi lần cập nhật nên ghim bị dựng lại, chuyển động chạy lại ở mọi lần màn vẽ lại. Thay bằng `lib/core/map/pin_layer.dart` trong cùng seam, khoá theo nơi. Không thêm package.
- "Thấy rõ" tính cả ghim (26dp quanh tâm), không chỉ tâm ghim. `ensureVisible` đưa ghim về giữa vùng không bị che; trước đây đưa về giữa màn, có thể nằm dưới tấm khi tấm cao.
- Tuyến hiện ngay, không hiện dần: chưa có máy Android để thử độ mượt. Bản vẽ đã báo trước khả năng này.
- Chạm ghim cách xa hơn một nơi thì tấm dưới đổi thẳng: trượt qua các trang giữa sẽ chọn lần lượt từng nơi.
- TASK-145: tên một dòng thì khoảng trống chia đều trên và dưới ảnh, để tấm không đổi chiều cao theo độ dài tên. Nơi vừa rời đi vẫn vẽ ảnh đã tải trong lúc trượt, không gọi mạng thêm.
- Spec: travel-spec nhánh `app/design/rd-56-the-noi-anh` (page spec RD-56, TASK-145). Chưa ghim submodule; ghim sau khi spec merge.

## Review lần 1: REQUEST CHANGES, đã sửa trong mã
- MAJOR: canh khung xong lại dời thêm lần nữa, có thể đẩy nơi khác xuống dưới tấm và chen ngang lần canh mới khi bấm nhanh. Sửa: đệm canh khung chừa sẵn chỗ thẻ nổi (`fitPadding`), bỏ lần dời sau đó. Test mới của phiên này đổi theo.
- MINOR: chuỗi tự do `url: …&Signature=…` còn sót đuôi (che tới khoảng trắng); chỗ thẻ nổi nở theo cỡ chữ; dải ảnh bật ngược ở màn rộng 435–515dp; "Tất cả" sang một ngày ghim không nảy; chạm lại ghim cũ khi tấm đang trượt. Đã sửa kèm test.
- Chấp nhận: `placeId` có trong đường dẫn lời gọi ở nhật ký gỡ lỗi, như mọi endpoint khác; TC-T145-13 tự bỏ `placeId` trong ca nên không sửa `trip_map_sample.dart`.
- Có từ trước, chưa sửa: `MapPinMarker` che thao tác chạm khỏi trình đọc màn hình (`excludeSemantics` không khai `onTap`).

## Review lần 2 và kiểm
- Review lần 2: APPROVE. Còn để nguyên: máy thấp kèm chữ lớn thì canh khung thu nhỏ hơn trước (đổi lại việc chừa chỗ thẻ nổi); màn ngang chữ rất lớn thì đệm canh khung có thể tính âm (bản trước còn tệ hơn).
- TC-T145-6: nhãn nút không khai phông nên trong khung test dùng phông giả, gập ba dòng làm nút phồng 84dp. Dòng kiểm đổi từ "đáy dải trên đỉnh nút" sang đo chỗ chừa dưới dải (80dp). Test viết trong phiên này, chưa từng commit.
- Thấy đỏ: 5/5 test màn của thẻ gọn trên mã cũ; TASK-146 5/6 trên bộ che cũ (ca giữ `sourceUrl` đạt đúng ý); ca tên hai dòng 78 < 80. Test TASK-145 còn lại viết trước khi áp mã nhưng chưa chạy ở trạng thái đỏ.
- `flutter test --coverage -j 2`: +2837, bỏ qua 56, đạt. Coverage toàn hệ 93,6%, tạo chuyến đi 96,5%, hồ sơ và xoá tài khoản 94,7%. `flutter analyze` không có vấn đề. `flutter build apk --flavor dev --debug` và `check-android.sh devDebug` đạt.
- Chưa thử trên máy Android thật (không có thiết bị). Chưa kiểm staging trả ảnh và `placeId` thật (không có token; TC-T145-16 tự bỏ qua).

## Đã merge (28/12)
- App PR #184 (`5cabf579`), spec travel-spec PR #197 (`b741705`). Ghim submodule `specs/` ở `b741705`.
- PR #184 thiếu phần dashboard theo rule 13; bù cùng PR ghim spec.
- Còn chờ kiểm: máy Android thật (ghim chuyển động trên nền Vietmap), staging trả ảnh và `placeId` (TASK-145 §11 Q2). GitHub không chạy check nào trên PR #184.


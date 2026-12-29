# TASK-151 — lõi tải ảnh dùng chung

- Ghi nhận: Sang chốt 30/12/2026 "merge PR 233 rồi làm TASK-151". Cỡ L, phiếu đã PASS `/task-review` 28/12. TASK-146, 153 đã vào `main`.
- Làm: `lib/core/media/` (chọn ảnh, bỏ EXIF), `lib/core/shared/media/` (ký, tải thẳng, báo xong, chờ kiểm). Ghim `image_picker` 1.2.4, `flutter_image_compress` 2.5.2. Chưa màn nào dùng.
- Photo Picker: `image_picker` chỉ tự dùng từ Android 16; bản thấp hơn phải bật cờ trong `image_picker_android`. Vì vậy khai thẳng hai gói thành phần `image_picker_android`, `image_picker_platform_interface` (đã có sẵn trong lockfile theo `image_picker`), không thêm mã mới vào app.
- Phiếu im lặng, tự chọn: không mở được máy ảnh, thư viện ⇒ lỗi trên máy `pickerFailed`; xin chữ ký mất mạng rồi thử lại ⇒ giữ nguyên `Idempotency-Key` (rule 04).
- Quyền trong manifest gộp không đổi so với trước phiếu.
- **Giả định sai của phiếu (FR-T151-2 "ảnh xuất ra không có `APP1`")**: đo trên máy ảo Android 16, 3/3 ảnh Ultra HDR mẫu của Google bị chặn `metadataNotRemoved`, vì bộ nén của Android tự ghi XMP `hdrgm` và nối thêm JPEG gainmap (không có GPS). Sửa: nhận ra `hdrgm` thì chỉ giữ ảnh chính và ICC, rồi vẫn quét lại `APP1`; ảnh còn `APP1` vì lý do khác vẫn bị từ chối. AC-T151-1, 2 giữ nguyên; câu trong phiếu cần sửa ở travel-spec.
- TC-T151-14, phần tự chạy (máy ảo Android 16 x86_64): 4/4 đạt: ảnh có GPS và hướng 6, PNG 3000×1000, Ultra HDR 12 MP, tệp hỏng. Sau khi sửa 3/3 ảnh Ultra HDR và 1 ảnh thường 12 MP đều nhận. Làm sạch ảnh 12 MP mất 1,3 đến 3,7 giây trên máy ảo; mốc ≤ 2 giây phải đo trên máy thật.
- TC-T151-15: `flutter build apk --flavor dev --debug`, `check-android.sh devDebug`: thoát 0.
- Test: `flutter test test/core/{di,debug_log,media,shared/media,jobs}` 191 ca đạt; sau khi sửa, `test/core/media test/core/shared/media` 48 ca đạt. Coverage đo ở CI.
- Chưa làm: TC-T151-13 (staging, `STAGING_ID_TOKEN` trên máy đã hết hạn); TC-T151-14 phần chọn, chụp ảnh thật và HEIC (cần máy thật và người bấm).
- Để lại cho phiếu màn đầu tiên: huỷ lúc đang tải thì ngừng luồng nhưng byte đang gửi vẫn đi tiếp tới kho (tối đa 60 giây), ảnh tự dọn sau 24 giờ.
- Review: lần một REQUEST CHANGES (ảnh Ultra HDR, thiếu bằng chứng); lần hai APPROVE ở `c39d834f`. Góp ý còn lại: ảnh HDR không theo Ultra HDR v1 có thể vẫn bị từ chối (hướng an toàn), thử cùng HEIC HDR trên máy thật.
- Gộp `main` `03efb818` (TASK-030, BUG-039), không xung đột. Trên bản đã gộp: `flutter analyze` sạch; `test/core/{media,shared/media,di,debug_log,jobs}` 196 ca đạt, 2 ca staging bỏ qua; `dashboard --check` thoát 0.
- Ghi nhận: Sang chốt 30/12/2026 khai thẳng `image_picker_android` 0.8.13+26 và `image_picker_platform_interface` 2.11.2 để bật Photo Picker trên Android 15 trở xuống. Nguyên văn: "đồng ý, merge PR 235 rồi viết phiếu ảnh đại diện". Treo hard rule #5 theo `00-authority` §C.

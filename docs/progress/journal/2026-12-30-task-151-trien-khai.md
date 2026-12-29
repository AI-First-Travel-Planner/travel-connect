# TASK-151 — lõi tải ảnh dùng chung

- Ghi nhận: Sang chốt 30/12/2026 "merge PR 233 rồi làm TASK-151". Cỡ L, phiếu đã PASS `/task-review` 28/12. TASK-146, 153 đã vào `main`.
- Làm: `lib/core/media/` (chọn ảnh, bỏ EXIF), `lib/core/shared/media/` (ký, tải thẳng, báo xong, chờ kiểm). Ghim `image_picker` 1.2.4, `flutter_image_compress` 2.5.2. Chưa màn nào dùng.
- Photo Picker: `image_picker` chỉ tự dùng từ Android 16; bản thấp hơn phải bật cờ trong `image_picker_android`. Vì vậy khai thẳng hai gói thành phần `image_picker_android`, `image_picker_platform_interface` (đã có sẵn trong lockfile theo `image_picker`), không thêm mã mới vào app.
- Phiếu im lặng, tự chọn: không mở được máy ảnh, thư viện ⇒ lỗi trên máy `pickerFailed`; xin chữ ký mất mạng rồi thử lại ⇒ giữ nguyên `Idempotency-Key` (rule 04).
- Quyền trong manifest gộp không đổi so với trước phiếu.

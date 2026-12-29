# 29/12/2026 · TASK-138 triển khai: RD-06 ảnh thật, ghi công ảnh, ba liên kết ngoài

Nhánh `app/feat/task-138` từ `main` (`4109ddb`, spec `6b1ad45`, sau ghim `8e73696`), cỡ L: `efa9e28` test đỏ (thiếu `PlaceImage`, `ExternalLinkOpener`), rồi `feat(`. Lời chốt và phần viết phiếu: `2026-12-27-task-138-anh-dia-diem.md`.

- Ảnh không có `url` https, thiếu `author` hoặc kích thước sai thì bỏ; tối đa 5 ảnh. `license` null vẫn hiện, dòng ghi công chỉ có tác giả. Lỗi tải ảnh hiện khung theo loại; bỏ `errorBuilder` thì TC-T138-12 đỏ vì lỗi kèm URL ký rơi ra lỗi chung (đã thử).
- Nút lưu trên thẻ nơi gần đó thêm nền trắng, lùi 4dp: dấu trang chìm trên ảnh tối. Dùng tham số `filled` có sẵn của `AppIconButton`, đúng prototype.
- Lệch §12: `app_icons.dart` không cần sửa, hai icon đã có từ TASK-143. Thêm sổ sách: BLOCKERS (B-23 còn bản đồ nhỏ, B-06), checklist, dashboard.
- Kiểm: `flutter analyze` sạch · `flutter test test/core/links test/features/place` 135 ca đạt, không sửa giá trị kỳ vọng cũ (chỉ chạy phần thay đổi; cả bộ và coverage: xem dòng cuối) · `flutter build apk --flavor dev --debug --android-project-arg=kotlin.incremental=false` và `check-android.sh devDebug` đạt.
- Thử trên máy ảo API 37 với dữ liệu mẫu: Chỉ đường mở Google Maps; giấy phép, ảnh gốc, nguồn bài, nhà cung cấp mở Chrome; ảnh 404 hiện khung theo loại, logcat không có URL ảnh.
- Chưa kiểm: máy thật với dữ liệu staging, TC-T138-24 (cần token).
- Review lượt 1 (`4109ddb..e578cc8`): REQUEST CHANGES. Đã sửa: dòng ghi công là nút riêng 48dp cho trình đọc màn hình (trước đó nhập vào nút trùm cả dải ảnh); thêm ca ảnh đang tải, ca chữ 130% đủ mục; TC-T138-9 kiểm đúng icon `bank`; viết lại B-06.
- Review lượt 2 (`4109ddb..f1eed59`): APPROVE. PR mở ở dạng nháp vì phiếu §10 đòi thử trên máy thật trước khi mở PR, việc này chưa làm.
- Ghi nhận: Sang chốt 29/12 "gộp main, chạy lại cả bộ test rồi merge đi" → PR #211 merge lúc 09:54 khi chưa thử trên máy thật, treo điều kiện kiểm tay ở phiếu §10. Còn phải làm: thử máy thật với dữ liệu staging, TC-T138-24.
- Cả bộ (CI đang tắt, rule 05), chạy xong 09:59 trên mã giống hệt `main` `fb63fff`: `flutter test --coverage -j 3` 3118 ca đạt, 62 bỏ qua; coverage toàn hệ 93,7%, tạo chuyến đi 96,5%, hồ sơ và xoá tài khoản 94,8%; `flutter analyze` sạch; build APK dev debug và `check-android.sh devDebug` đạt.
- TC-T138-24 chạy 29/12 trên staging bằng tài khoản thử mới, app ở `b823c846`: `flutter test test/staging/place_staging_test.dart` 2 ca đạt. Ca này vẫn xanh khi nơi không có ảnh, nên chưa chứng minh được ảnh thật hiện đúng.
- Staging chưa có ảnh nào: 0/682 điểm tham quan của 6 điểm đến có `coverPhoto`; 86 nơi trùng tên với danh sách ảnh ở travel-backend `data/places/photos/` cũng có `photos` rỗng. Nhiều khả năng chưa chạy `load-photos` (chưa xem log staging). Mở B-36.
- Còn phải làm: thử máy thật; ảnh và ghi công ảnh chờ B-36, có ảnh thì chạy lại TC-T138-24. Bản APK staging phải build khi có `android/app/google-services.json`, thiếu file này thì build vẫn xong nhưng không đăng nhập được.
- `.gitignore` thêm `config/staging.token.json` (chứa token đăng nhập staging).

# 28/12/2026 · TASK-148 triển khai: Đã lưu, lưu địa điểm (RD-36m, 36n, RD-06h)

Nhánh `app/feat/task-148` từ `main` (`e8bf937`, spec `6b152b5`). Cỡ L: commit `test(` đỏ (`f443331`) trước `feat(`. Phần viết phiếu: `2026-12-28-task-148-da-luu.md`.

- **Ghi nhận: Sang chốt 28/12 "Xoá 2 ca, thêm 1 ca lối vào".** Bỏ `AppState.saved` làm vỡ 2 ca ở `test/me_screen_test.dart` (ngoài §12): xoá ca "Đã lưu sự kiện…" và "Đã lưu có mục…", thêm ca nút Đã lưu ở Trang cá nhân mở màn đọc máy chủ. Thêm file thứ 25 ngoài §12, không treo hard rule. Ca "Đã lưu: bốn tab…" cùng file giữ nguyên kỳ vọng, chỉ thêm override repository vào `_scope`.
- `test(` thứ hai (`4468401`): ca sửa ghi chú ở RD-06h thiếu `pump()` trước khi chạm; chỉ thêm một dòng, không đổi giá trị kỳ vọng.
- Lỗi lộ ra khi chạy test, sửa ở mã: lưới Lịch trình tự gọi lại trang sau ngay sau lỗi (closure giữ trạng thái cũ); dòng hành động RD-06h lật sang "Đã lưu" lúc đang gửi; nút "+" không có nhãn cho trình đọc màn hình (bọc `Semantics`).
- Icon nơi ở Đã lưu chọn theo chữ `type`, `category`, `diningCategory` ngay trong `saved_screen.dart`: `core` không import enum của feature `place` (rule 03 luật 3).
- Kiểm: `flutter analyze` sạch · `flutter test --coverage` 2765 qua, 54 bỏ qua (sau review); toàn hệ 93.6%, tạo chuyến 96.5%, hồ sơ và xoá tài khoản 94.7% · `flutter build apk --flavor dev --debug` đạt (JDK 21, tắt Kotlin incremental qua `GRADLE_OPTS` vì lỗi cache trên Windows) · `check-android.sh devDebug` đạt · `build.mjs --check` mã 0.
- Review lần 1 (`e8bf937..cb57768`) REQUEST CHANGES. Sửa B1 (tấm RD-06h ghi đè chữ đã gõ khi trạng thái lưu tải muộn hoặc sau Thử lại), N1 (khoá dấu trang ở Đã lưu khi nơi đang gửi), nit lỗi 422 còn đọng sau khi sửa chữ; thêm ca chữ 130% cho lưới Lịch trình (N3). Test đỏ `b83a804` trước. Giữ nguyên: N2 (file sinh chỉ khác ký tự xuống dòng, `git diff` không thấy), số 56/96/52 (MASTER chưa có token), `catch` cả trang ở `saved_api` (khớp TC-T148-3). Review lần 2 (`cb57768..afc0abc`): APPROVE.

# 2026-12-30 · TASK-043, TASK-044 · Nhìn lại chuyến đi (RD-15)

Ghi nhận: Sang chốt "Nhìn lại chuyến đi RD-15 · TASK-043 Phim trên bản đồ · TASK-044 Xuất video · Staging có dữ liệu bản đồ để dựng. App chưa làm, làm cho anh" → làm cả hai phiếu, đọc staging thật; treo hard rule #4 (một phiên một task, `00-authority` §C), mỗi phiếu một nhánh, một commit, một PR.

- TASK-043 viết lại từ phiếu dữ liệu giả sang hai GET của RD-56; lối vào ở RD-11d. Chỗ đổi AC, TC: bảng ở §11 của phiếu.
- Cỡ L vì hơn 12 file.
- `/task-review` TASK-043: lượt một NEEDS-FIX (B, D, E, F, I), đã sửa; lượt hai PASS (`55c26c1`). PR spec: travel-spec #258.

Ghi nhận: Sang chốt "Duyệt cả bảng" cho bảng đổi AC, TC ở TASK-043 §11, lựa chọn ghi rõ "Kèm luôn việc thêm dòng trip_recap vào bảng thư mục ở rule 03." → code theo phiếu, thêm dòng đó ở PR ghim spec.
Ghi nhận: Sang chốt "Cho sửa" test TASK-163 → RD-11d 4 thành 5 dòng, "Nhìn lại chuyến đi" ra khỏi danh sách chữ ẩn; treo hard rule #3 cho đúng hai giá trị này.
Ghi nhận: Sang chốt "dùng MediaCodec cho TASK-044, làm tiếp luôn" → dựng MP4 bằng `MediaCodec` + `MediaMuxer` qua kênh Kotlin, lưu bằng `MediaStore`, không thêm package (đường 4 ở TASK-044 §11 Q1).

## TASK-043 · triển khai
- Ghim, tuyến, La Cà vẽ ở lớp Flutter trên nền Vietmap; `MapViewport` tự tính vị trí từ tâm và mức phóng. Đo trên máy ảo: lệch 0,00 dp so với SDK ở mức phóng 15; 12,3; 9.
- Xem trên máy ảo Android 16, bản đồ thật, dữ liệu dựng tay (chưa có tài khoản thử): tự phát, sang ngày 2, Xem lại đúng khung RD-15. Sửa ba lỗi test ban đầu không thấy: hàng thẻ ngày rơi xuống giữa khung, sai mã icon Phát và mặt trời, ba hàng nhãn che logo Vietmap (ADR-E05 S24).
- Máy ảo tắt khi dựng bản đồ nếu bật Vulkan; chạy với `-gpu host -feature -Vulkan`.
- Chưa kiểm: chuyến thật trên staging (SP-51), máy thật, số khung mỗi giây.

- Review lượt một: REQUEST CHANGES. Đã sửa: phim tự chạy đè lên thao tác của người dùng; chữ "Ngày {n}" che góc logo Vietmap (logo chuyển lên dưới hàng thẻ ngày); thiếu ghi công OpenStreetMap; test không bắt được khi camera hoặc lớp vẽ hỏng (đã phá thử mã, test mới đỏ); đổi giao diện tối giữa chừng; màn ngang.
- TC-12 đổi mốc bơm thời gian 3 thành 2,8 giây để không rơi đúng điểm giữa lúc sang ngày; giá trị kỳ vọng giữ nguyên.
- Review lượt hai: APPROVE (`6ce599c3`). Sửa thêm hai điểm nhỏ: cắt vùng logo khỏi lớp vẽ tuyến, ghim; màn ngang thẻ không che đồng hồ.
- `flutter test test/features/trip_recap/recap_screen_test.dart`: 30 ca đạt.

## TASK-044 · đo thử trước khi viết mã
- 319 khung 720×1280 (13,3 giây phim) thành MP4 8,3 MB, mở được, đúng màu, đúng độ dài, đã vào `Movies/`. Máy ảo, bản debug: 111 giây; trong đó dựng khung 44, mã hoá 44, chụp nền 20 (13 lần).
- Chụp nền thưa bằng một bản đồ riêng rộng gấp rưỡi khung rồi dịch, phóng ảnh theo camera, thay cho chụp từng khung.

Ghi nhận: Sang chốt "duyệt cả ba điểm, code TASK-044 luôn" → duyệt chữ ghi công, chữ xin quyền (A3, A4) và bảng đổi AC, TC ở TASK-044 §11; code ngay trên nhánh xếp sau TASK-043, không chờ PR spec merge. `/task-review` TASK-044: lượt ba PASS (`5f1660b`).

## TASK-044 · triển khai
- Tuỳ chọn phim, tấm xuất, tiến độ, huỷ, lưu, chia sẻ. Khung hình vẽ ngoài màn trên ảnh chụp từ một bản đồ riêng; `VideoExportBridge.kt` mã hoá H.264, lưu `MediaStore`.
- Test bắt được một lỗi khi viết: bộ mã hoá hỏng trước lúc tấm tiến độ kịp hiện thì tấm không tự đóng.
- Mở B-44: điều khoản Vietmap về hình bản đồ trong video.
- Review lượt một: REQUEST CHANGES. Đã sửa: rời app đúng lúc chụp nền thì bỏ ảnh, quay lại chụp lại; giữ màn hình sáng khi dựng; bỏ phương tiện, quãng đường khỏi video (AC-8); test điểm ảnh kiểm mốc trên nền, trước đó vẫn xanh khi nền không được vẽ; khoá "Huỷ" lúc đang lưu; chờ bản đồ đứng yên tính từ sau khi dời camera; trùng tên quá nhiều thì lưu kèm thời điểm.
- TC-12 tìm chữ tiền bằng số kèm " đ", vì " đ" khớp cả "Đã đến".
- Smoke của hai phiếu là SP-51, SP-52: số 47, 48 đã thuộc TASK-184, 185.
- `flutter test test/features/trip_recap/video_export_test.dart test/features/trip_recap/video_export_sheet_test.dart`: 33 ca đạt. `check-android.sh devDebug` đạt trên bản trước các sửa này.
- Chưa chạy "Xuất video" từ màn RD-15 trên máy (TC-14, SP-52): máy ảo không khởi động nổi vì thiếu RAM.
- Review lượt hai: REQUEST CHANGES, còn biểu tượng phương tiện dưới chân La Cà trong video. Đã thay bằng ghim; nút quay lại lúc đang lưu không tính là huỷ.

Ghi nhận: Sang chốt "ca 3 ban luon", chọn "Hiện ở cả 3 bản" → nút "Xuất video" hiện ở dev, staging, prod, không thêm cờ ẩn. B-44 vẫn mở, cần Vietmap trả lời trước khi nộp Play.
- `flutter analyze` toàn bộ bắt được bản giả `FileExportService` ở test TASK-041 thiếu `shareFile`: thêm hàm đó vào `test/features/trip_export/itinerary_table_screen_test.dart` (ngoài §12, do đổi giao diện seam). Build dev debug và `check-android.sh devDebug` đạt với phần Kotlin sau review.
- `flutter test test/features/trip_recap/video_export_test.dart test/features/trip_recap/video_export_sheet_test.dart`: 34 ca đạt.
- Review lượt ba: APPROVE (`95e38b8c`). #293 (TASK-043) đã vào `main` ở `bf01d68b`; test toàn bộ của nó 4473 ca đạt, 88 bỏ qua, coverage 94,5%.

Ghi nhận: Sang chốt "merge di khong can test" → merge #294 mà chưa chạy hết test toàn bộ và coverage; treo đoạn "Tạm, trong lúc workflow CI tắt" của rule 05 cho riêng PR này. Lúc dừng, trên `ea8caaad`: `flutter analyze` toàn bộ sạch, 720 ca đầu đạt, chưa hỏng ca nào. Kotlin sau khi gộp TASK-195 (`MainActivity.kt`) chưa build lại. "Xuất video" chưa chạy trọn trong app trên máy nào.

# 31/12/2026 · RD-15 · Phim nhìn lại chuyến theo video mẫu

Ghi nhận: Sang đưa một video mẫu ("anh muốn video phải như vậy"), chốt "có thể chỉnh tốc độ 0.5 1x 1.5x", rồi chốt "duyệt, làm theo bản xem thử này luôn" → làm phim trên màn và video xuất ở RD-15 theo bản xem thử, thành ba phiếu TASK-222, 223, 224; treo hard rule #4 (nhiều phiếu trong một phiên, `00-authority` §C), mỗi phiếu một nhánh, một PR.

Bản xem thử: `spikes/design/rd-15-video-theo-mau.html` và `.mp4` (dựng bằng trình duyệt, bản đồ Vietmap thật, dữ liệu mẫu; chưa commit).

Ghi nhận: Sang chốt "duyệt cả bảng, merge PR #309 luôn" → merge travel-spec #309; giá trị test cũ đổi đúng theo bảng "Đổi so với…" ở §11 của TASK-222, 223, 224, treo hard rule #3 cho các dòng đó.

Ghi nhận: Sang chốt "xong TASK-222 thì làm tiếp 223, 224 luôn" → làm liền ba phiếu, nhánh sau xếp trên nhánh trước, không chờ PR trước merge; vẫn treo hard rule #4 như trên.

Ghi nhận: Sang chốt "xong cả 3 PR thì merge rồi build staging luôn" → review đạt thì merge lần lượt PR của TASK-222, 223, 224, rồi build bản staging từ `main`.

Ghi nhận: Sang chốt "CODE va PR luon cho anh khoi test local chi khi conflict thi moi sua thoi con lai anh test tren staging" → từ lúc này không chạy test trên máy, không chờ review mới mở PR hay merge, chỉ sửa khi conflict hoặc bản build hỏng; treo rule 05 (test phần đổi, test toàn bộ khi build để giao), hard rule #2 và bước review của cỡ L cho TASK-222, 223, 224. Sang thử trên bản staging.

## Đổi so với điều đã chốt 30/12

| Mục | Đã chốt 30/12 (TASK-044) | Nay |
|---|---|---|
| Nội dung video (AC-8) | Chỉ bản đồ, tên nơi, giờ | Thêm địa chỉ, phương tiện, quãng đường, ảnh nơi, tên và ảnh đại diện của mình. Vẫn không có chi phí, người đi cùng |
| Tốc độ | Chậm 0,6 · Vừa 1 · Nhanh 1,6 | 0.5x · 1x · 1.5x |
| Camera | Nhìn thẳng xuống, hướng bắc | Nghiêng 60 độ, xoay theo hướng đi |
| Nền | Theo giao diện sáng, tối của app | Theo giờ trong phim |

## Khác video mẫu, Sang đã duyệt
- Không có nhà khối 3D. Đo bằng thư viện Vietmap cho web ngày 31/12: ô bản đồ có lớp nhà nhưng không kèm chiều cao; trong khung nhìn thử có 410 nhà ở Vũng Tàu, 264 ở Đà Lạt, 5.003 ở TP.HCM.
- Polaroid có tên tác giả và giấy phép ảnh.
- Thẻ kết không có số ảnh.

## Còn mở
- B-44: điều khoản Vietmap về hình bản đồ trong video người dùng chia sẻ.
- TASK-221 (phim của chuyến được chia sẻ, chưa có mã) sửa cùng các tệp phim.

## TASK-222 · triển khai

**Đã làm:** khung nhìn nghiêng, xoay (`MapViewport`, `MapCamera`, `AppMap.quiet`) · camera phim nghiêng 60 độ theo hướng đi · tuyến, ghim dẹt theo mặt đất, dải trời, La Cà đi xe máy · sáng tối theo giờ trong phim, hai bản đồ chồng nhau · video chụp nền 640×640 rồi vẽ lại bằng phối cảnh · tốc độ 0.5x, 1x, 1.5x.

**Chỗ phiếu không nói rõ, đã chọn:**
- Ghim bán kính 9,5 dp (cũ 13), đúng cỡ chấm ở bản xem thử.
- Đứng ở nơi mà chặng tới (nơi đầu ngày: chặng đi tiếp) là xe máy thì La Cà vẫn ngồi xe.
- Đồng hồ nhảy giờ giữa hai đoạn thì độ tối đổi dần trong 1 giây; chữ trên đồng hồ giữ cách tính của TASK-043.
- Hướng camera chặn ở 180 độ mỗi giây, để đường đèo ngoặt gấp không làm khung giật.
- Giữa lúc chạng vạng, chữ màu nhấn nhạt về màu chữ chính cho đọc được.
- Video vuông: thẻ nơi nằm đáy, thu gọn. Trước đó tên nơi ở khung vuông chỉ còn 16 dp (có từ TASK-044).

**Test cũ dời mốc lấy mẫu vì thời lượng mới:** `film_timeline_test` (2,4 → giữa đoạn đi; 4 → 6; sang ngày +0,7, +0,9) · `recap_screen_test` (2,4 → 3,69, 3,7; 4 → 6; 5,2 → 7,8; 7,4 → 11,2) · `video_export_test` (khung 38 → 84).

**Kiểm:**
- Test viết trước, đỏ vì chưa có API: `flutter test test/core/map test/features/trip_recap` 47 đạt, 7 tệp không biên dịch được. Hai ca khung vuông, chạng vạng đỏ trước khi sửa (16 dp; tương phản 1,75).
- `flutter test test/core/map test/core/design_system test/features/trip_recap test/features/map test/features/explore_map`: 468 đạt, 2 ca quét token đỏ; sửa rồi chạy lại `test/core/design_system test/features/trip_recap`: 174 đạt.
- Thêm ca chỗ nối hướng (đỏ 185,6 độ), sửa, chạy lại `test/core/map test/features/trip_recap`: 202 đạt. `flutter analyze` không lỗi. `flutter build apk --flavor dev --debug` và `check-android.sh devDebug` đạt (build trước lần sửa hướng này, lần sửa chỉ đổi mã Dart).
- Phim mẫu TC-T222-12: mỗi kiểu bản đồ chụp 1 tới 27 lần trên 338 tới 1.014 khung.
- Ảnh khung dựng bằng bản đồ vẽ giả, so mắt với bản xem thử.

**Chưa kiểm được (cần máy thật, SP-67):** lớp phim có khớp nền Vietmap ở nghiêng 60 độ không · độ trễ camera bản đồ so với lớp vẽ khi phim chạy · bản đồ tối chồng bằng `Opacity` trên view gốc · ẩn lớp `quiet` trên SDK Android · chụp bản đồ nghiêng 640×640 dp · thời gian dựng video · bộ nhớ khi có bốn bản đồ cùng lúc (xuất phim có chạng vạng).

## TASK-224 · triển khai

**Đã làm:** bìa 3 giây (ảnh điểm đến, tên chuyến, dòng ngày, ảnh đại diện và tên, La Cà đi xe vào) · thẻ kết 3,8 giây trên bản đồ tối nhìn thẳng xuống, ba số Ngày, Địa điểm, Km · ảnh đại diện cạnh La Cà · cả ba có trong video; ảnh bìa và ảnh đại diện tải chung lượt, chung hạn 15 giây với ảnh nơi · cổng `accountUsernameProvider` · câu ở RD-15f.

**Chỗ phiếu không nói rõ, đã chọn:**
- Phim chuyến được chia sẻ (`trip == null`): không có tên, ảnh đại diện. Tên trên bìa là tên điểm đến của các ngày, dòng ngày chỉ có số ngày, ảnh bìa theo điểm đến của ngày đầu.
- Bản đồ tối trên màn: phim có khung tối trước thẻ kết thì gắn từ đầu, không thì khi tới nơi cuối.
- Thẻ nơi ở nơi đầu trượt vào sau bìa, như bản xem thử.
- Đang dừng ở giây 0 thì bìa hiện đủ chữ. Khung đầu của video chữ chưa hiện, như bản xem thử.
- Thẻ kết thấp thì tên và "Tạo bằng Travel Connect" chung một hàng, thấp nữa mới bỏ hàng tên; La Cà vẫy chỉ có ở thẻ đầy đủ. Khung thấp dưới 300 dp thì bìa không có La Cà.
- "Địa điểm" đếm theo tên và toạ độ.

**Ngoài danh sách tệp của phiếu:** `photo_info_sheet.dart` (`onOpen` để bấm ⓘ thì phim dừng) · `film_place.dart` (cỡ giải mã ảnh bìa; ảnh bìa, đại diện trong `FilmPictures`) · `film_place_test`, `shared_trip_recap_test` (dời mốc) · dashboard, checklist.

**Kiểm:**
- Theo lời chốt 31/12 (code và PR luôn, khỏi test trên máy): không chạy test, không build. Chỉ `flutter analyze`.
- Đã viết, chưa chạy: TC-T224-1 đến 5 và 13. TC-T224-6 đến 12, 14 chưa viết.
- Test cũ của phim đã dời mốc 3 giây theo bảng ở phiếu §11, chưa chạy.

**Chưa kiểm được (SP-69):** bìa, thẻ kết trên máy thật và khung vuông · mọi ghim có nằm trên mép thẻ với bản đồ Vietmap không · đổi camera sang thẻ kết sau lớp tối.

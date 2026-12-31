# 2026-12-31 · tweak · Đầu trang cá nhân, trang người khác và thẻ vé

- Ghi nhận: Sang chốt 31/12/2026 "duyệt, làm luôn cả RD-08 cho giống" (mockup `spikes/design/rd-36-dau-trang.html`) → sửa đầu trang RD-36 và RD-08, treo hard rule #1 theo `00-authority` §A. Cỡ M: không chạm contract, không có dấu hiệu L. Sáu màn và hơn 12 file `lib` nên quá ngưỡng cỡ M, nhưng là cùng một mẫu giao diện và Sang chốt đổi mọi vé trong app một lượt.
- Ghi nhận: Sang chốt 31/12/2026 "duyệt mẫu vé, làm luôn đi đổi cho tất cả các vé trong app", rồi "giữ ảnh cho check-in" (mockup `spikes/design/rd-36-08-the-ve.html`) → một mẫu vé cho mọi thẻ chuyến đi, treo hard rule #1 như trên. Làm chung một PR với phần đầu trang vì cùng sửa hai màn.
- Page spec RD-36, RD-08, RD-11: travel-spec PR #308.

## AC
1. WHEN hồ sơ đọc xong, THE trang SHALL hiện "@tên người dùng" ở dòng trên cùng; tên hiển thị nằm cạnh ảnh đại diện. IF chưa đặt tên người dùng, THEN dòng trên cùng là tên hiển thị và không lặp lại cạnh ảnh.
2. IF "@tên người dùng" dài hơn một dòng, THEN THE app SHALL dùng cỡ chữ nhỏ hơn và xuống dòng, không cắt chữ.
3. THE hai số SHALL nằm dưới tên, số đậm ở trên, chữ ở dưới. Số chưa biết thì ẩn như trước, không hiện 0. Trình đọc màn hình vẫn đọc "{n} người theo dõi".
4. RD-36: WHEN chạm "@tên người dùng" hoặc bút, THE app SHALL mở tấm Sửa hồ sơ; không còn nút "Sửa hồ sơ" riêng một hàng.
5. Giới thiệu nằm dưới ảnh, rộng hết màn. RD-08: "Tài khoản riêng tư" thay chỗ hai số, nhãn "Đang theo dõi bạn" nằm dưới giới thiệu.
6. Rộng 360dp, chữ 130% không tràn; chỗ chạm từ 48dp.

### Thẻ vé
7. THE thẻ chuyến đi ở RD-36, RD-08, RD-11 (chuyến không phải đang đi), RD-01 (Lịch trình mọi người đã đi), Đã lưu và RD-63 SHALL dùng chung một mẫu vé. Trong cùng một danh sách, vé nào cũng cao bằng nhau, thiếu ảnh hay thiếu thông tin vẫn giữ hình.
8. IF nơi đến chưa có ảnh, THEN chỗ ảnh SHALL hiện icon, không mượn ảnh nơi khác. Thay "bố cục không ảnh" ở BUG-053 AC5 theo mockup đã duyệt. RD-08 giữ ảnh điểm đến từ máy chủ và nút thông tin ảnh của BUG-053, ở cả hai cách xem; các màn khác dùng ảnh đóng gói như trước.
9. RD-36, RD-08: WHEN chạm "Xem lưới" hoặc "Xem khung", THE danh sách SHALL đổi cách xem ngay; hai màn dùng chung lựa chọn, nhớ tới khi tắt app.
10. Xem khung: check-in giữ thẻ ảnh lớn có thích, bình luận. Xem lưới: check-in là ô ảnh kín, cao bằng vé.
11. RD-36 xem khung: mỗi chuyến có ảnh, tên mình và nút ai xem được. Xem lưới: ai xem được là icon ở góc ảnh, muốn đổi thì qua xem khung.
12. Vé của mình: tên khác nơi đến thì dòng dưới ghi nơi đến, trùng thì ghi khoảng ngày. Chưa lưu lịch thì ghi câu trạng thái như RD-11, không ghi đã đi hay sắp đi.

## Giữ nguyên
- Khám phá (RD-60), thẻ chuyến đang đi ở RD-11, và các dòng chuyến nhỏ trong tấm trượt, ở mục chuyến của mình (RD-01), ở Tải để dùng offline.

## Ghi chú
- Lệch quy trình: phần đầu trang và phần sửa sau review viết test trước, thấy đỏ rồi mới viết mã; riêng phần vé viết mã trước, thêm test sau. Không ai chốt cho nới, ghi lại để biết.
- RD-36 trước chỉ dùng ảnh đóng gói; vé nay ưu tiên ảnh bìa của chuyến như RD-11, không có mới dùng ảnh đóng gói.
- "Ngày đi" chỉ ghi năm khi cách hôm nay hơn 11 tháng.

## Review
- Lần 1: REQUEST CHANGES. Đã sửa: chạm icon ai xem được ở vé lưới không mở chuyến; hai test ghi "chạm thì mở" mà không chạm.
- Góp ý đã làm: câu trạng thái dài được xuống hai dòng; bỏ năm ở ngày đi gần; RD-08 đổi cách xem khi cuộn sâu thì về đầu danh sách; ai xem được đọc cùng vé; test nhớ cách xem; chuyển `profileGridProvider` sang `state/`; đổi tên ca test BUG-053.
- Lần 2, tại `e5db315a`: APPROVE. Thêm ca vé cao nhất ở chữ 100%, 130%, 200% theo góp ý.

## Kiểm
- Trên `4f143aa2` (đã gộp `main`): `flutter test test/core/widgets/ticket_test.dart test/core/shared/trip_list test/core/shared/community test/me_screen_test.dart test/settings_screen_test.dart test/app test/features/people test/features/profile/presentation test/features/trips test/features/trip_create test/features/itinerary/presentation/day_suggestions_test.dart` đạt 1537 ca. `flutter analyze` không có cảnh báo.
- Dựng hai trang bằng mã app với ảnh thật, khớp mockup ở cả hai cách xem.
- Chưa build APK, chưa xem trên máy thật.
- Sau khi merge: `test/itinerary_flow_test.dart` đỏ 2 ca vì không nằm trong lệnh trên. Sửa ở BUG-060: ngày trên vé ghi đủ hai chữ số, ô "Tình trạng" ở RD-11 giữ nguyên (Sang chốt 31/12/2026).

# 2026-12-23 · So sánh phương án RD-62 theo artboard (cỡ S)

## Quyết định
- Yêu cầu: "update UI RD-62".
- Cỡ **S**: chỉ chỉnh hình màn so sánh, không đổi luồng, dữ liệu hay contract. Hộp thoại chọn, tấm báo, tấm lên lịch lại giữ như cũ.
- Luật treo: hard rule #1 (không phiếu, AC dưới đây thay phiếu) và #2 (test và code chung một commit, vẫn viết test đỏ trước) theo rule 11 cỡ S.
- Nút cờ: page spec ghi "Góc ảnh có nút cờ", bản chạy thử ẩn cờ ở thẻ thu. Hỏi lại người quyết: "Anh có muốn tôi ẩn nút cờ ở thẻ thu theo bản chạy thử, và sửa expected của test TASK-022 đó không?" — Sang trả lời "ok" (23/12/2026).
  Ghi nhận: Sang chốt ẩn cờ ở thẻ thu → chỉ thẻ đang mở có nút cờ; sửa expected TC-10 trong `options_screen_remote_test.dart` ("phương án 2 vẫn báo được" → thẻ thu không có cờ), treo hard rule #3 theo `00-authority` §A.
- Cùng câu "ok": tách RD-62 sang nhánh riêng từ `origin/main`, commit riêng.

## Nguồn
- `specs/afp-design/app/pages/rd-62-so-sanh-3-phuong-an.md` · export `rd-62-so-sanh-3-phuong-an.png`, `@states.png`
- Kích thước: `specs/afp-design/app/prototype/app.css` (`.cmp62`, `.opt62`, `.ph`, `.more`, `.two`); ảnh: `man-62.js` dòng 22 (một ảnh điểm đến, ba góc cắt)
- Đối chiếu trước: `2026-12-22-doi-chieu-ui-artboard-rd.md` dòng RD-62

## AC (EARS)
1. Khi mở RD-62, đầu màn không còn thanh AppBar: tiêu đề "Bạn thích lịch nào?" chữ lớn, dòng phụ bên dưới, bên phải là nút đóng tròn nền trắng có bóng, vùng chạm 48dp, mô tả giữ nguyên.
2. Mỗi thẻ có phần ảnh là ảnh điểm đến của chuyến (chưa có ảnh riêng thì ảnh mặc định), mỗi thẻ cắt một góc ảnh khác nhau; tên phương án và dòng "Ước tính …" chữ trắng trên lớp tối.
3. Thẻ thu chỉ còn phần ảnh cao 104dp; thẻ đang mở có phần ảnh cao hơn và phần chi tiết nền trắng; thẻ bo 24dp, không còn viền xanh.
4. Nút cờ nằm góc trên phải phần ảnh của thẻ đang mở, nền tròn tối mờ, icon trắng; thẻ thu không có nút cờ; đã báo thì icon đậm và mờ, mô tả "Đã báo phương án này".
5. Phần mở: dòng "Ngày n" chữ xanh đậm, cột nhãn tối thiểu 66dp và giãn theo chữ, không bẻ dòng; hai nút "Xem và chỉnh" (nền xanh nhạt) và "Chọn" xếp ngang, cao ít nhất 48dp.
6. Hành vi khác của RD-62 không đổi (chọn, báo, lên lịch lại, đóng, 4 trạng thái, phương án không còn — test TASK-022).

## Kết quả
- Sửa: `lib/features/itinerary_options/presentation/options_screen.dart` (đầu màn, thẻ) · `lib/core/widgets/place_image.dart` (thêm `alignment`, mặc định ở giữa, nơi gọi cũ không đổi) · test mới `test/features/itinerary_options/options_artboard_test.dart`.
- 104dp là chiều cao tối thiểu như `min-height` của bản chạy thử, không cố định: chữ hệ thống 130% thì thẻ giãn, không tràn. Dòng giá giữ một dòng.
- Test đỏ trước (thiếu `alignment`, còn AppBar), sau khi sửa: 4/4 xanh · `flutter test` toàn bộ: 1001 xanh, 21 bỏ qua · `flutter analyze` sạch trên phần đã sửa.
- Ẩn cờ ở thẻ thu: test đỏ trước (AC4, TC-10), sau khi sửa: toàn bộ 1001 xanh, 21 bỏ qua · `flutter analyze` sạch.
- Chưa xem trên máy thật hay giả lập.

## Sửa theo review lần 1 (PR #70, REQUEST CHANGES, không lỗi chặn) — Sang đồng ý hướng sửa ("ok", 24/12)
- Nút đóng: màu đặt ở IconButton, không đặt cứng trên Icon, để khi đang gửi "Chọn" nút xám như đã khoá.
- Chữ 130%: thêm test không tràn. Cột "Ngày n" tối thiểu 66dp, giãn theo chữ thay vì bẻ "Ngày" / "1".
- Tên nơi trong ngày: tối đa 2 dòng (trước đó để 1 dòng, ngày nhiều nơi bị mất tên).
- Nhãn "Phương án thay thế": chip nền `warningContainer`, chữ `onWarningContainer`, để không mất phân biệt bằng màu trên ảnh.
- Nút "Xem và chỉnh" giữ nền xanh nhạt (tonal) theo artboard. Page spec ghi "nút viền"; artboard và export đều vẽ nền xanh nhạt, nên theo artboard.
- Bỏ AppBar thì không còn mũi tên quay lại tự động; màn chỉ có nút đóng như page spec vẽ, nút back hệ thống vẫn quay lại màn trước.
- Nit: thụt dòng khối nút cờ, gom hằng tĩnh của `_OptionCard` xuống sau các field.
- Kiểm thử vòng sửa: test mới (nút đóng, chữ 130%, chip phương án thay thế) đỏ trước khi sửa mã · `flutter test` toàn bộ: 999 xanh, 20 bỏ qua (nhánh tách từ `origin/main`, không có test RD-01) · `flutter analyze` sạch trên phần đã sửa.

## Review lần 2 (commit fda3502): APPROVE
- 4 điểm chính và 4 nit của lần 1 đã xử lý, không có lỗi mới. Ba nit còn lại nằm ở journal (kết quả kiểm thử vòng sửa, câu viết trung tính, câu AC5 khớp hành vi mới), đã sửa ngay trong file này.

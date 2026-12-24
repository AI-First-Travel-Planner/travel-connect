# 2026-12-25 · Thông tin chuyến RD-31 theo artboard (cỡ S)

## Quyết định
- Yêu cầu của Sang (24/12): "update màn RD-31 đẹp và hiện đại hiện tại trên app chỉ là mockup".
- Cách hiểu: dựng lại phần hình của RD-31 đúng artboard đã duyệt. Không đổi luồng, dữ liệu, lời gọi máy chủ.
- Cỡ **S** vì chỉ chỉnh hình, theo tiền lệ `2026-12-23-rd-01-trang-chu-theo-artboard.md`. Luồng tạo chuyến là dấu hiệu L ở rule 11; Sang xem lại cỡ này khi duyệt PR.
- Luật treo: hard rule #1 (AC dưới đây thay phiếu) và #2 (test và code chung một commit, vẫn viết test đỏ trước).

## Nguồn
- `specs/afp-design/app/pages/rd-31-thong-tin-chuyen.md` · export `rd-31-thong-tin-chuyen.png`, `rd-31-thong-tin-chuyen@states.png`
- Số đo: `specs/afp-design/app/prototype/app.css`, `man-31.js`

## AC (EARS)
1. Khi chưa chọn nơi nào, màn hiện một thẻ "Chọn điểm đến" cao 184dp, rộng hết lề. Khi có 1 nơi, thẻ ảnh rộng 236dp; từ 2 nơi, mỗi thẻ 148×184dp, có số thứ tự.
2. Hai hộp thông tin nền trắng, bo 24dp, có bóng, không viền; mỗi dòng cao ít nhất 68dp, icon màu primary.
3. Chân màn cùng màu nền màn, nút chính cao ít nhất 54dp.
4. Khi nhập ngân sách, số tiền hiện cỡ lớn ở giữa và tự chèn dấu chấm phân nghìn; giá trị trả về không đổi.
5. Danh sách Chọn điểm đến và Thứ tự điểm đến hiện ảnh của nơi; nơi chưa có ảnh thì hiện icon ghim. Chip nơi đã chọn có dấu ×.
6. Khi cỡ chữ hệ thống 130% trên máy 360×640, màn và các tấm trượt không tràn. Hành vi khác giữ nguyên.

## Vòng 2 · "clear hơn" (Sang, 25/12)
Ghi nhận: Sang yêu cầu RD-31 "clear hơn" → tách rõ phần cần điền và phần phụ, bớt nét trang trí; treo hard rule #1 như trên. Giữ nguyên nội dung và thứ tự của page spec. AC 7–9 khác artboard, khi chốt cần cập nhật page spec và export ở travel-spec.

7. Khi mục bắt buộc chưa điền, chữ gợi ý ("Chọn ngày", "Nhập số tiền") hiện màu primary. Mục không bắt buộc chưa chọn thì chữ mờ.
8. Mục không bắt buộc hiện gọn: nhãn bên trái, giá trị bên phải cùng hàng (giá trị dài thì xuống dưới nhãn, không cắt chữ), icon màu phụ, cao ít nhất 56dp. Hộp thông tin phẳng, không bóng (thay ý "có bóng" ở AC 2).
9. Nơi chưa có ảnh: thẻ nền xanh nhạt, chữ tối, không dùng mảng xanh đặc.

## Vòng 3 · nút lưu và lịch tháng (Sang, 25/12)
Ghi nhận: Sang chốt "ẩn nút lưu, làm lịch tháng rồi commit mở PR" → làm theo page spec RD-31, RD-31d; treo hard rule #3 cho các kỳ vọng "nút lưu có mặt và mờ" (đổi thành "không hiện"). Thao tác chọn ngày trong test cũ chuyển sang tấm lịch mới (`test/support/trip_dates.dart`).

10. Khi chưa đủ thông tin (chuyến mới) hoặc chưa sửa gì (chuyến chưa có lịch), nút lưu phụ ở chân màn không hiện. Đang gửi thì nút giữ nguyên chỗ, hiện vòng chờ.
11. Khi bấm "Ngày đi và về", app mở tấm lịch tháng: tiêu đề "Tháng {m}, {yyyy}", hàng T2…CN, chạm ngày đi rồi ngày về, câu phụ đổi theo bước, nút "Chọn {n} ngày". Chạm lại cùng ngày là đi trong ngày.
12. Ngày đã qua bị khoá. Khoảng quá 14 ngày thì báo ngay trong tấm và nút mờ. Chuyến đang đi vẫn mở được khoảng cũ.
13. Ô ngày cao ít nhất 48dp (rộng khoảng 47dp trên máy 360dp vì chia bảy cột); chữ 130% trên máy 360×640 không tràn.

## Review
- Lần 1: REQUEST CHANGES. Đã sửa: phím xoá kẹt ở dấu chấm ngân sách, giá trị dài bị cắt, dòng báo quá 14 ngày có thể khuất, khoảng cũ quá 14 ngày vẫn xác nhận được, bốn kỳ vọng nút lưu, độ phủ chữ 130%.
- Lần 2: APPROVE. Sau đó sửa thêm một điểm nhỏ do review nêu: dán đè cùng số tiền không còn mất chữ số (kèm test).
- Cỡ: thay đổi lớn hơn cỡ S (luồng tạo chuyến, hơn 3 file) và không có phiếu. Sang đã chốt, xem mục dưới.

## Chưa làm
- Dòng "Giờ đi và về" và tấm hỏi số người trước khi lên lịch (RD-31m): cần thêm dữ liệu và luồng, viết phiếu riêng.
- Cập nhật page spec và export RD-31 ở travel-spec theo AC 7–9.

## Chốt khi duyệt PR #89 (Sang, 25/12)
Ghi nhận: Sang chốt "chấp nhận không phiếu, giữ thiết kế mới, merge PR 89" → merge không viết phiếu dù vượt cỡ S, treo hard rule #1 cho riêng việc này. AC 7–9 là thiết kế được giữ; page spec và export RD-31 ở travel-spec cập nhật theo AC 7–9, không sửa ngược code.

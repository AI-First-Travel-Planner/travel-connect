# 2026-12-23 · Trang chủ RD-01 theo artboard (cỡ S)

## Quyết định
- Yêu cầu: "update UI trang chủ giống với artboard RD-01".
- Sang chốt: cỡ **S**, chỉ chỉnh hình. Thẻ "chuyến đang đi" (ảnh lớn, "Ngày x/y", việc kế tiếp) cần đọc dữ liệu chuyến và lịch trình, tách sang phiếu riêng (cỡ M).
- Sang chốt: nút "Hỏi La Cà" mở PlaceholderScreen RD-28, giống Khám phá và Cộng đồng, vì RD-28 chưa có.
- Luật treo: hard rule #1 (không phiếu, AC dưới đây thay phiếu) và #2 (test và code chung một commit, vẫn viết test đỏ trước) theo rule 11 cỡ S.

## Nguồn
- `specs/afp-design/app/pages/rd-01-trang-chu.md` · export `specs/afp-design/app/exports/screens/rd-01-trang-chu.png`
- Đối chiếu trước: `2026-12-22-doi-chieu-ui-artboard-rd.md` dòng RD-01

## AC (EARS)
1. Khi mở Trang chủ, đầu trang nền xanh hiện ảnh đại diện 44dp viền trắng kèm lời chào, chuông bên phải, tiêu đề hai dòng "Bạn muốn / đi đâu?" và nút "Hỏi La Cà" có hình La Cà xách vali.
2. Khi người dùng bấm "Hỏi La Cà", app mở màn chờ RD-28 "sẽ làm sau".
3. Khi có chuyến, bên phải tiêu đề "Chuyến của bạn" có nút mũi tên (mô tả "Chuyến đi của tôi"); bấm thì mở Chuyến đi của tôi RD-11.
4. Dòng chuyến đã tạo hiện ảnh điểm đến, tên "{điểm đến}, {số ngày} ngày" và dòng trạng thái: có lịch trình thì "Đã lưu lịch trình", chưa có thì "Chưa có lịch trình". Không hiện khoảng ngày nữa.
5. Ba nút chọn nhanh và nút "Lên lịch với AI" cao ít nhất 48dp, theo cỡ trong artboard; ô chữ trống thì nút "Lên lịch với AI" mờ như trước.
6. Hành vi khác của Trang chủ không đổi (chạm ô nhập BUG-010, thanh đáy BUG-023, lời chào BUG-012, dòng lượt AI TASK-021).

## Việc để sau
- Thẻ "chuyến đang đi": phiếu riêng, cấp số khi viết.
- "Lịch trình chưa khớp" ở dòng chuyến: `Trip` ở AppState chưa có `itineraryMismatch`.

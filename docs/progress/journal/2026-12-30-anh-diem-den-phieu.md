# 30/12/2026 — Ảnh điểm đến từ máy chủ: viết phiếu TASK-180, 181, 182

## Yêu cầu
Sang: xử lý dòng "Ảnh điểm đến" ở bảng nối API staging (RD-31, 62, 63: "App đang dùng ảnh gắn sẵn, chưa lấy từ máy chủ"). Trên dashboard là J34, cột "Cần viết phiếu".

## Hiện trạng
- Backend trả `photos`, `coverPhoto` ở `GET /trip/destinations` (`trip-api.md` v0.5, CASC-E-046, travel-backend #167). Journal của Backend ghi đã nạp 21/21 ảnh cho 6 nơi lên staging lúc 23:28 ngày 29/12. Chưa ai gọi route bằng tài khoản để xem.
- App (`main` `b5b02ea3`) chưa đọc hai field này. RD-31, 61, 62, 63 vẽ ảnh ở `assets/photos` cho chín nơi, nơi khác dùng ảnh chung.
- Contract §3.1 buộc màn nào hiện ảnh điểm đến phải cho thấy tác giả, giấy phép và mở được liên kết, trên màn hoặc sau một chạm. Design bốn màn chưa vẽ chỗ này.

## Lời chốt
Ghi nhận: Sang chốt 30/12/2026 qua bảng hỏi trong phiên:
- Tách ba phiếu, có RD-61: **"3 phiếu, gồm RD-61"**. Lý do tách: J34 chạm bốn màn, trần của một phiếu là hai màn.
- Chỗ ghi công: **"Nút ⓘ trên từng ảnh"**. Đề xuất là một dòng "Nguồn ảnh" mỗi màn; Sang chọn khác sau khi đã nêu việc nút 48dp che thẻ RD-31 và nằm sát nút cờ RD-62.

Luật bị treo: không có. Cỡ L (rule 11): chạm luồng tạo chuyến đi.

## Đã làm
- travel-spec, nhánh `app/spec/anh-diem-den`: ba phiếu, sửa design RD-31, 61, 62, 63, MASTER §3.5, smoke SP-44, ACK CASC-E-046.
- Dashboard: J34 thành ba dòng, mỗi phiếu một dòng, cột "Đã viết phiếu".
- `/task-review`: lần 1 NEEDS-FIX cả ba phiếu (tám lỗi), lần 2 PASS cả ba. Lần 2 chỉ đọc mã, không chạy test. Sau lần 2 sửa thêm năm góp ý không chặn, chưa chấm lại.
- Chạy thử ở lần 1: `test/trip_create_widget_test.dart` sẽ đỏ một ca nếu không sửa `_host`, đã ghi vào TASK-180. Test của RD-62, RD-63 chưa chạy hết vì máy hết bộ nhớ.

## Sang duyệt
Ghi nhận: Sang chốt 30/12/2026: **"duyệt cả ba phiếu, ACK luôn, mở PR đi"**. Gồm:
- Ba phiếu, sửa design RD-31, 61, 62, 63, ACK CASC-E-046.
- Ba chỗ nút ⓘ không nằm trên từng ảnh: thẻ xoè RD-61 dùng chung một nút; Chọn điểm đến đặt nút cuối dòng; Thứ tự điểm đến chạm vào ảnh nhỏ.

- Lúc Sang duyệt, ba phiếu mang số TASK-179, 180, 181. Số 179 đã được phiếu "Xem bài đăng" dùng (travel-spec #244) nên dời thành TASK-180, 181, 182; nội dung giữ nguyên.

## Còn lại
- PR spec đã merge (travel-spec #245), `specs/` ghim `d6605b7`. Tiếp theo: `/implement-task TASK-180` ở phiên riêng.
- Chưa ai gọi `GET /trip/destinations` trên staging bằng tài khoản để xem ảnh; kiểm ở TC-T180-17 và SP-44.

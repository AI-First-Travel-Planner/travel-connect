# 2026-12-17 · Contract nhóm D: quyết định vòng hai của Sang

Người chốt: Sang (chủ dự án), 17/12/2026, trả lời câu hỏi chốt cho các CQ-D còn mở.
Luật treo: không treo hard rule nào. Riêng CQ-D13 đảo quyết định đã ghi (OQ-23, `02-tech-stack.md`); việc sửa rule 02 và ADR chưa làm, xem dưới.

## Khác đề xuất của bản nháp

| Mã | Quyết định | Ảnh hưởng |
|---|---|---|
| CQ-D01 | Chuyến "đang đi" tới hết ngày về (giờ Việt Nam), sang ngày kế tiếp là "đã đi"; Trang chủ xếp theo ngày đi gần nhất | `trip-manage.md` §1.2, §2.1: bỏ ngoại lệ `createdAt`. PRD v0.8 AC-CD-40.5 ("chuyến vừa tạo nằm trên cùng") cần sửa. Cách hiểu đang dùng: "hết ngày về" là sau 23:59 ngày về; chờ Sang xác nhận nếu muốn tính chính ngày về là "đã đi" (sửa ở §1.2) |
| CQ-D05 | Tối đa **10** thành viên mỗi chuyến (đề xuất 20) | `collab.md` §1.2. `travelerCount` vẫn 1 đến 20 |
| CQ-D06 | Mã tham gia **hết hạn sau 7 ngày và tự đổi** (đề xuất không hết hạn) | `collab.md` §2.3: thêm `expiresAt`; mã cũ trả `410 TRIP_JOIN_CODE_REVOKED` |
| CQ-D13 | **Dùng App Links** (đề xuất đường riêng của app) | `share.md` §1.2, §2.5; `collab.md` §2.3. **Đảo OQ-23 (15/12/2026) và `02-tech-stack.md` ("GĐ1 không dùng App Links")**; cần ADR, sửa rule 02, tệp `/.well-known/assetlinks.json` ở Backend, kiểm Data safety |
| CQ-D14 | **Hai số ngân sách riêng**: `budgetVnd` (lịch, cho AI) và `spendingBudgetVnd` (chi tiêu thực) (đề xuất cùng một số) | `trip.md` §2.5, §3; `expense.md` §1.2, §2.1, §3. Thêm field mới vào `Trip` (additive); PRD FR-CD-54 cần ghi rõ |

## Chốt như bản nháp

| Mã | Quyết định |
|---|---|
| CQ-D02 (vòng trước), D03 | Ghi chú 1.000 ký tự, 200 mục, 100 ảnh kỷ niệm |
| CQ-D04 | Người xem không thêm ảnh kỷ niệm |
| CQ-D07 | Người chỉ có tên và tài khoản không gộp |
| CQ-D09 | Tối đa 10 bình chọn mở, không bỏ phiếu |
| CQ-D10 | Nhật ký giữ 90 ngày |
| CQ-D11, D12 | Người sửa và xem thấy `shareUrl`; 4 phần cho xem, gỡ bài giữ mức |
| CQ-D15, D16 | 6 nhóm chi cố định; mỗi khoản 1 đến 10 tỷ VND |
| CQ-D17 | Người sửa sửa, xoá mọi khoản chi, ghi "đã đưa giúp" |
| CQ-D18, D19 | Quét hoá đơn hạn 30 giây, giữ 24 giờ; hoá đơn ngoại tệ để trống số tiền |
| CQ-D20 | "Bỏ qua, đi thẳng nơi sau" chuyển hoạt động sang "gợi ý chưa xếp giờ" |
| CQ-D22 | Bổ sung `isIndoor` vào dữ liệu địa điểm (cần CR) |
| CQ-D24 | Giờ theo máy chủ, làm mới 5 phút, đệm dự báo 30 phút |

## Việc theo sau (chưa làm)

- ADR App Links; sửa `02-tech-stack.md` (dòng Routing) sau khi ADR được duyệt; sửa PRD OQ-23, AC-CD-48.6, F-48.
- Sửa PRD AC-CD-40.5 (Trang chủ) và FR-CD-54 (hai ngân sách).
- Phiếu CR: thêm `spendingBudgetVnd`, `isIndoor`, `expiresAt` mã tham gia.

Chưa quyết, vẫn mở: CQ-D25, OQ-15, OQ-27; nhóm B còn CQ-B02 đến B04, B06, B07; CQ-M04 đến M06.

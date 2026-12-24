# 2026-12-25 · Phiếu chi phí, chỗ ở, quán ăn (TASK-095, 096, 097)

Việc: viết phiếu để app đọc và hiện `costEstimate`, `lodgingOptions`, `diningOptions` (spec, chưa code).

## Quyết định
Ghi nhận: Sang chốt 24/12/2026, không treo luật nào.
1. "Tách 3 phiếu": 095 chi phí của lịch đã lưu, 096 chỗ ở và quán ăn của lịch đã lưu, 097 cả hai phần cho phương án đang xem.
2. "Theo staging, chỉ xem": quán ăn, chỗ ở viết theo `itinerary-api.md` v0.11. Chia theo bữa và đổi quán, chỗ ở để phiếu sau.
3. "Mở màn Thông tin chuyến": sửa ngân sách, số người từ RD-64 qua RD-31, không dựng tấm RD-64e, 64f.

Ghi nhận: Sang duyệt ba phiếu 25/12/2026 ("duyệt, chạy task-review cả ba rồi mở PR"), gồm: đổi dòng RD-64 của TASK-052 TC-13 (Type B), ẩn nút nhờ AI tới khi có RD-65, chi phí của phương án chỉ xem, các câu chữ mới.

## Task-review
- Lần 1 (25/12): cả ba NEEDS-FIX. Đã sửa: chuyển quy trình cỡ L, thêm AC và TC cho mở nhóm chi phí, tách "không có dòng Đêm" với "chưa xác định", chặn quán và chỗ ở lọt sang chuyến cục bộ, bỏ yêu cầu khoá nút chi phí khi đang gửi lựa chọn (lý do ban đầu không đúng với mã).
- Lần 2 (25/12): 096, 097 PASS; 095 NEEDS-FIX vì bỏ `notIncluded` khỏi DTO chung mà thẻ RD-62 (097) cần. Đã sửa.
- Lần 3 (25/12): soát các chỗ sửa sau lần 2, cả ba PASS. PR: travel-spec #135, chờ merge.

## Căn cứ
- Staging chạy `travel-backend` `47385e4` (deploy 21/12). Các trường khớp tài liệu `cac-truong-lich-trinh.md`; đối chiếu bằng mã, chưa đọc lịch thật vì không có token.
- travel-spec PR #110 (đang mở) đưa contract lên v0.13: quán theo bữa, tối đa 7 dòng mỗi ngày, `PUT` nhận đổi quán và chỗ ở.

## Còn mở
- Contract thiếu từng khoản và số khoản thiếu của `categories[]`: cần ESCALATION khi làm TASK-095. `DiningOption` thiếu khoảng cách: ESCALATION cùng lúc.
- Page spec RD-64 và RD-63 cần sửa theo quyết định 2, 3.

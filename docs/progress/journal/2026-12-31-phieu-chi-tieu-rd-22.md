# 31/12/2026 · Viết phiếu Chi tiêu (RD-22, F-54)

Sang giao: "merge 353 rồi viết phiếu Chi tiêu đi", làm từng việc một.

## Căn cứ

- Staging có đủ route chi tiêu từ 31/12: `expense-api.md` v0.1 (CR-029), `spendingBudgetVnd` ở `trip-api.md` v0.7.
- Contract v0.1 chưa có người trả, chia tiền, ảnh hoá đơn, Ví. Bốn phần đó không vào chuỗi này.
- TASK-045, 046 viết cho dữ liệu giả và có chia tiền: chuỗi mới thay hai phiếu này. TASK-047, 048 giữ, chờ backend.
- Trong app đã có: kho `lib/core/shared/trip_expense/` (provider đang `null`), màn Thêm chi tiêu rút gọn ở RD-57 đang ẩn.

## Ghi nhận (Sang chốt 31/12/2026)

| Việc | Chốt | Luật bị treo |
|---|---|---|
| Cách tách | 4 phiếu, viết lần lượt: 226 xem tab và ghi khoản chi · 227 sửa, xoá, gắn nơi trong lịch · 228 đặt ngân sách, ẩn nút với Người xem · 229 ghi nhanh từ menu nút giữa và nút cộng của lịch | Không |
| Thư mục mã | Thêm `lib/features/expense/` vào bảng rule 03 và ADR-AP-01, giữ chốt 22/12; chuyển màn Thêm chi tiêu từ `itinerary` sang đó | Không |
| Xoá khoản chi | Hỏi xác nhận rồi xoá, không có Hoàn tác. Khác design RD-22 (snackbar Hoàn tác 6 giây): sửa page spec cùng PR phiếu | Không |
| Nội dung bốn phiếu | Duyệt, gồm: chỉ Trưởng nhóm đặt ngân sách theo contract; đổi kỳ vọng các ca test nêu trong TASK-226, 229 | Không |

## Kết quả

- Bốn phiếu TASK-226 đến 229, chuỗi CH-226-chi-tieu. `/task-review`: PASS cả bốn sau ba lượt soát (19 điểm lượt đầu, 10 điểm lượt hai, lượt ba không còn điểm nào).
- Sửa kèm ở travel-spec: page spec RD-22, RD-57, MASTER §5 (xoá khoản chi dùng hộp thoại), ADR-AP-01, SP-71, SP-72. TASK-045, 046 ghi không triển khai.
- Hai chỗ theo contract, khác PRD hoặc design: chỉ Trưởng nhóm đặt được ngân sách (PRD cho cả Người sửa); chưa có người trả, chia tiền, ảnh hoá đơn, Ví.
- Khi làm TASK-226: ca TC-14 của TASK-029 và hai ca "Bốn tab" ở RD-63 đổi kỳ vọng theo phiếu, vì điều kiện cũ (backend chưa có chi tiêu) đã hết.

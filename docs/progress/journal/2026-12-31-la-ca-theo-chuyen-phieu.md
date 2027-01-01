# 31/12/2026 — La Cà theo chuyến: viết phiếu TASK-208, 209

Ghi nhận: Sang chốt ba điểm khi viết phiếu cho phần 2 của CR-024 (F-37, FR-LT-37), không treo luật nào.

| Điểm | Sang chọn |
|---|---|
| Cách tách | "Hai phiếu: 208 rồi 209": 208 mở lại tin cũ ở RD-28, 209 các dòng ở RD-03 |
| Đề xuất sửa lịch cũ | "Chỉ còn nút khi còn dùng được"; còn lại ghi "Đề xuất trước đó" |
| Số dòng ở RD-03 | "Ba chuyến gần nhất, có Xem thêm" |

- Ghi nhận: Sang duyệt 31/12 "duyệt hai phiếu, commit rồi mở hai PR". Dòng app xác nhận CASC-E-058 đi cùng PR travel-spec.
- `/task-review` độc lập: lượt một NEEDS-FIX, lượt hai PASS cho cả hai phiếu.
- Lỗi có sẵn tìm ra khi soát, sửa ở TASK-208: thanh "Hoàn tác" sống qua lúc rời RD-28, bấm vào thì gọi màn đã đóng.
- Từ RD-03, "Xem lịch trình" mở ngày mặc định của RD-63 (TASK-209 §11 A5), vì nhảy đúng ngày thì vượt trần 24 file.
- `tripDraft`, mở màn tạo chuyến điền sẵn (CR-024 phần 1, CASC-E-057) làm ở TASK-210, phiếu riêng.
- Ghi nhận: Sang chốt "thêm bốn điểm đó rồi soát lại": tự tải tin cũ khi tin chưa đầy màn, thêm ngày đi vào tên dòng, che lời chào trong log gỡ lỗi, ghi chỗ trùng tệp với TASK-210.
- Cần Sang quyết: sửa AC-LT-37.7 của PRD theo máy chủ (tin giữ tới khi xoá chuyến, chưa xoá riêng từng cuộc); thêm tin với La Cà vào chính sách quyền riêng tư và Data safety trước khi nộp Google Play (B-45).
- Ghim `specs/` sau khi PR travel-spec merge, vì `build.mjs --check` cần phiếu có trong `specs/`.
- Theo rule 13, ghi luôn TASK-199, 200, 201 (CR-026) và route `POST realtime/tickets` lên dashboard; chưa đụng B-27, cần kiểm lại phần đẩy tin và WebSocket trên staging.

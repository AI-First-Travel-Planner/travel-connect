# BLOCKERS — afp-app

> Hook SessionStart in 30 dòng đầu file này mỗi phiên — giữ mục **đang mở** ở trên. Một dòng ≤ 200 ký tự.
> Nhãn: **A** code · **B** spec sai/thiếu · **EXT** chờ bên ngoài · **DEC** chờ quyết định.

| ID | Nhãn | Ngày | Vấn đề | Chặn | Chủ | Trạng thái |
|---|---|---|---|---|---|---|
| B-12 | A | 22/12 | App còn mock trong `lib/`: `MockPlanner` (phương án, `wishes` ở RD-62), luồng dữ liệu giả khi job không có `jobId`. Sang chốt 22/12 gỡ bằng phiếu riêng; fake chỉ còn trong `test/` | Quy ước không giả/mock trong app | Sang | Mở · cần viết phiếu, cấp số lúc viết |
| B-02 | EXT | 23/10 | Tài khoản Play Console + ≥12 người thử (ADR-E08, OQ-02) | Mở closed testing (GĐ3) | Chủ dự án + Mobile TL | Mở · hạn chậm nhất 26/11/2026 (28/10: sang GĐ3) |
| B-03 | DEC | 23/10 | Đăng nhập Google chờ ADR-E06 (`Proposed`, chờ spike); bản đồ ADR-E05 đã Accepted 26/10 | FL-01 | Mobile TL | Mở · hạn trước khi dựng khung app |
| B-04 | DEC | 23/10 | Rule 02 đã điền (E01, E05); rule 03, 05 còn `<điền>` (cây `lib/`, lệnh Flutter) | Audit harness | Mobile TL | Mở · hạn trước khi dựng khung app |
| B-05 | DEC | 27/10 | Chưa thấy kết quả spike ADR-E01 (Flutter, bản release obfuscate trên Android 8 và 15/16, soi merged manifest) | Dựng khung app, bản APK thử | Mobile TL | Mở · hạn trước khi dựng khung app |
| B-06 | B | 11/12 | `place-api` chưa có field ảnh địa điểm; mockup SCR-16 (phương án A) cần ảnh từng nơi. Chưa có thì hiện ô biểu tượng | Ảnh trong lịch trình | Chủ dự án + Backend | Mở · cần CR contract |
| B-01 | DEC | 23/10 | Stack app chưa chốt (ADR-E01) | Mọi task code | Mobile TL | Đóng 26/10 · ADR-E01 `Accepted` (Sang duyệt) |

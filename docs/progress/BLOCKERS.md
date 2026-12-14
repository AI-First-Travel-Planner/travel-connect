# BLOCKERS — afp-app

> Hook SessionStart in 30 dòng đầu file này mỗi phiên — giữ mục **đang mở** ở trên. Một dòng ≤ 200 ký tự.
> Nhãn: **A** code · **B** spec sai/thiếu · **EXT** chờ bên ngoài · **DEC** chờ quyết định.

| ID | Nhãn | Ngày | Vấn đề | Chặn | Chủ | Trạng thái |
|---|---|---|---|---|---|---|
| B-02 | EXT | 23/10 | Tài khoản Play Console + ≥12 người thử (ADR-E08, OQ-02) | Mở closed testing | Chủ dự án + Mobile TL | Mở · hạn trước khi mở closed testing |
| B-03 | DEC | 23/10 | Đăng nhập Google chờ ADR-E06 (`Proposed`, chờ spike); bản đồ ADR-E05 đã Accepted 26/10 | FL-01 | Mobile TL | Mở · hạn trước khi dựng khung app |
| B-04 | DEC | 23/10 | Rule 02 đã điền (E01, E05); rule 03, 05 còn `<điền>` (cây `lib/`, lệnh Flutter) | Audit harness | Mobile TL | Mở · hạn trước khi dựng khung app |
| B-05 | DEC | 27/10 | Chưa thấy kết quả spike ADR-E01 (Flutter, bản release obfuscate trên Android 8 và 15/16, soi merged manifest) | Dựng khung app, closed testing | Mobile TL | Mở · hạn trước khi dựng khung app |
| B-06 | B | 10/12 | Chưa có specs/ (submodule travel-spec chưa gắn), chưa có TASK đăng nhập PASS + commit spec ghim cho Screen 01 Figma 13:107; lib/ mới là scaffold counter mặc định, chưa có màn đăng nhập/theme/widget dùng chung | Implement Screen 01 | Chủ dự án + Mobile TL | Mở · cần /task-write + /task-review PASS trước /implement-task |
| B-01 | DEC | 23/10 | Stack app chưa chốt (ADR-E01) | Mọi task code | Mobile TL | Đóng 26/10 · ADR-E01 `Accepted` (Sang duyệt) |

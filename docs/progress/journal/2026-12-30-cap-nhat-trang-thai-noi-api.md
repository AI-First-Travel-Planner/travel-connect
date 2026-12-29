# 2026-12-30 — Cập nhật trạng thái nối API

Ghi nhận: Sang yêu cầu "update trang thai" sau checklist việc App làm được → cập nhật dashboard và checklist. Không treo luật nào.

- Đối chiếu `origin/main` `e71dc255` với `/v3/api-docs` staging ngày 30/12.
- Thêm vào bảng việc: J32 (TASK-107 ghim vị trí, soát lại phiếu theo `itinerary-api` v0.20), J33 (nơi chưa xếp giờ, CASC-E-044), J34 (ảnh điểm đến, CASC-E-046), J35 (số phút từng chặng, CASC-E-045).
- Sửa ghi chú cũ ở J14, J25, J29: TASK-146, 153, 163 đã vào `main`.
- Thêm câu hỏi về route mở chuyến bằng link, chưa phiếu nào nhận.
- Checklist: 25 / 76 mã F, theo số bộ sinh đếm được.
- Bộ quét báo sót 6 route app đã gọi (`hidden-posts`, `hidden-authors`, `me/saved`, `notifications`) vì không hiểu hằng trỏ sang hằng khác và method nhận `String path`. Đã sửa, thêm 2 ca test.
- Dòng RD-58, F-31, F-32, B-22, B-31 do PR #232 (TASK-030) sửa, không đụng ở đây.
- Còn chờ: ACK CASC-E-044 đến 047 ở travel-spec; `specs/` chưa ghim `itinerary-api` v0.20, `community-api` v0.2, `trip-api` v0.5, `route-api` v0.3.

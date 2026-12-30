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

## Lượt hai, đối chiếu `main` `1f544241`

Ghi nhận: Sang yêu cầu "cập nhật lại checklist từ nhánh main mới nhất". Không treo luật nào.

- Tick thêm F-35, F-71, F-91 theo quy ước đầu file (phần cốt lõi đã vào `main`): 29 / 78. Cả ba chưa thử trên máy thật, ghi ở từng dòng.
- F-27 giữ chưa tick: TASK-088 đã vào `main` nhưng còn thiếu AC-LT-27.1. F-31 (AC-LT-31.2), F-64 (AC-KP-64.3) cũng giữ.
- Bảng màn: RD-28 và RD-03 đã có giao diện, RD-04 là dữ liệu mẫu. Tổng 33 màn đã code, 8 màn chưa.
- F-11: Cài đặt cho chọn tiền tệ và báo "Giá hiện bằng …" nhưng chưa màn nào quy đổi.
- Trang `checklist-noi-api-staging.html`: TASK-087, 174 đã vào `main`; thêm TASK-177, 178, 179; Email liên hệ sang chờ backend (B-39).
- Ảnh điểm đến (TASK-180 đến 182) do PR #265 sửa, không đụng ở đây.
- Ghi nhận: Sang chốt "đồng ý tính là xong" cho F-35, F-71, F-91 khi chưa thử trên máy thật. Việc thử vẫn mở ở B-26 (F-35), B-38 (F-91) và ghi chú dòng F-71. Không treo luật nào.

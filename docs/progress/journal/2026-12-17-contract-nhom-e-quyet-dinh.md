# 2026-12-17 · Contract nhóm E: quyết định của Sang

Người chốt: Sang (chủ dự án), 17/12/2026, trả lời câu hỏi chốt sau khi viết xong nhóm E (13 file).
Luật treo: hard rule #5 (no-new-deps) theo `00-authority` §C, chỉ cho `web_socket_channel` (CQ-E22). Các quyết định còn lại nằm trong phạm vi bản nháp contract RD, không treo luật nào.

## Chốt theo đề xuất bản nháp

| Mã | Quyết định | Ảnh hưởng |
|---|---|---|
| CQ-E01 | Danh sách cuộn vô tận dùng con trỏ `page {nextCursor, hasMore}`; con trỏ hết hạn 1 giờ | `README.md` §1.5. **Phải sửa `_conventions.md` ở repo `travel-spec` (CASC-E)** trước khi Backend làm nhóm E |
| CQ-E22 | Thời gian thực dùng WebSocket + vé nối 30 giây | `realtime.md`. Thêm `web_socket_channel` vào `02-tech-stack.md` (pin chờ scaffold). Còn ADR giao thức ở Backend |
| CQ-E18 | Backend đổi lịch âm sang dương, trả `upcomingDates` | `event.md`. Khác PRD ("app đổi"): ghi vào phiếu CR |
| CQ-E15 | Hồ sơ `private`: người lạ chỉ thấy tên, ảnh; theo dõi không cần chấp nhận | `profile.md` |
| CQ-E05 | Mức xem bài `public`, `followers`, `private`, bắt buộc chọn khi đăng | `feed.md`, `checkin.md` |
| CQ-E14 | Username 3 đến 30 ký tự a-z 0-9 _ ., đổi 1 lần mỗi 30 ngày | `profile.md` |
| CQ-E21 | Người mới vào nhóm chỉ thấy tin từ lúc vào; thu hồi bất kỳ lúc nào | `chat.md` |
| CQ-E16 | Chặn không đổi thành viên chuyến | `safety.md`, `collab.md` |
| CQ-E07 | Khoản chi tạo từ check-in chỉ của người đăng; gỡ chuyến là gỡ cả khoản chi | `checkin.md` |
| CQ-E09 | Chép chuyến: 1 người, đi ngày mai, không báo chủ chuyến | `shared-trip.md` |
| CQ-E02, E03, E04, E06, E10, E11, E12, E13, E17, E19, E23 | Giữ thông số như bản nháp (bán kính check-in 2 km, nhận xét 500 ký tự, trùng nơi 50 m, tối đa 3 ảnh đóng góp, hộp thông báo 90 ngày...). Chưa đo thật | Chỉnh sau khi có số đo |

## Khác đề xuất của bản nháp

| Mã | Quyết định | Ảnh hưởng |
|---|---|---|
| CQ-E08 | **Hiện ngày đi** của chuyến chia sẻ, kể cả chuyến chưa kết thúc (bản nháp đề xuất giấu ngày để không lộ lúc chủ chuyến vắng nhà) | `shared-trip.md` §1.2, §2.2: `startDate`, `endDate`, `date` luôn trả. Rủi ro đã nêu và được chấp nhận: người lạ biết chủ chuyến đi khi nào. Chủ chuyến muốn giấu thì để bài `followers` hoặc `private`. Data safety và mô tả quyền riêng tư cần khớp |
| CQ-E20 | **Không đưa tour lên bản đồ khám phá**; bỏ `Tour.meetingPoint` | `discover-map.md` còn **6 lớp** (bỏ `tours`, `targetKind = tour`); `tour.md` về như cũ. **PRD v0.8 FR-KP-66 và mockup RD-02 còn lớp "Tour và vé", cần sửa theo** |

## Việc theo sau (chưa làm)

- Sửa `_conventions.md` (phân trang con trỏ) qua repo `travel-spec`, kèm `CASC-E`.
- Viết ADR giao thức WebSocket; ghim phiên bản `web_socket_channel` và xác nhận license khi scaffold.
- Sửa PRD FR-KP-66 và RD-02 (bỏ lớp tour).
- Phiếu CR: chuyến chung, chi tiêu, ảnh, cộng đồng, sự kiện (lịch âm), tìm kiếm và bản đồ khám phá.

Chưa quyết, vẫn mở: OQ-25 (nhà cung cấp dịch máy), OQ-27 (nhà cung cấp AI có giữ dữ liệu không), CQ nhóm B, C, D còn mở.

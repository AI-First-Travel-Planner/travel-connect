# 2026-12-31 — Đối chiếu 28 route mới trên staging với BLOCKERS và dashboard

Yêu cầu của Sang: đối chiếu route thật trên staging và mã Backend trên `main` với B-27, B-32, B-35, B-41, B-43; đáp ứng thì sửa hoặc đóng, còn thiếu thì ghi rõ. Cập nhật `WAIT`, `SCREENS`, `JOBS`, checklist theo rule 13. Không viết mã app, không viết phiếu.

PR #353 merge trong lúc làm, đã sửa phần lớn các chỗ này và thêm việc J57 đến J61. Lần này đối chiếu lại từ nguồn, chỉ sửa chỗ #353 còn thiếu hoặc ghi chưa đúng.

## Nguồn
- `/v3/api-docs` của staging ngày 31/12: 153 đường, đủ 28 route mới.
- travel-backend `origin/main` `0e4e8de`; staging đã có PR #207, là thay đổi mã mới nhất.
- travel-spec `origin/main` `fab44e6`: `collab-api` v0.1, `chat-api` v0.3, `expense-api` v0.1, `tour-api` v0.1, `community-api` v0.6, `trip-api` v0.7.
- travel-backend issue #162, #189, #191; travel-spec PR #283 (CR-025, còn mở).

Chưa gọi route nào bằng tài khoản đăng nhập. Gọi không đăng nhập thì đường nào dưới `/api` cũng trả 401, kể cả đường không tồn tại, nên không dùng làm bằng chứng.

## Kết quả
Không dòng nào đóng hẳn.

| Dòng | Đã có | Còn thiếu |
|---|---|---|
| B-27 | Nhóm chuyến | Hoàn tác thu hồi; xoá cuộc; báo cáo tin (`ReportTargetType` chỉ có `account`, `post`, `comment`); tìm trong một cuộc (`chat/search` chỉ nhận `q`, `limit`); người kia ở tin tìm được (`MessageHit` không có `participants`, `canSend`); trong nhóm: bình chọn, @La Cà, tin hệ thống |
| B-32 | Route ghi khoản chi, xin vào chuyến bằng mã | Không chờ Backend; còn màn RD-22, RD-13 ở app |
| B-35 | Chi tiêu 5 route; xem Kỷ niệm từ bài check-in | Ghi chú, việc cần làm; tải ảnh thẳng, tiêu đề, lời kể ở Kỷ niệm |
| B-41 | Thành viên, vai trò, chuyển quyền; xoá tài khoản thì máy chủ tự giao chuyến cho Người sửa vào sớm nhất | `GET account/me/deletion-preview` |
| B-43 | Gắn, gỡ chuyến; ảnh vào Kỷ niệm, tiền vào Chi tiêu; ảnh của nơi gợi ý | Nơi ghim hoặc tự gõ tên, Hoàn tác xoá bài (CR-025) |

## Sửa thêm so với #353
- B-27, B-35, B-41 ghi đủ phần thiếu ở bảng trên. B-19: còn ba công tắc thông báo, không phải bốn (`messages` đã có trên staging).
- `SCREENS`: RD-13, 19, 22 đổi cột staging từ "Chưa" sang "Một phần"; RD-08, 11, 50, 63, 74 ghi theo route đã có.
- `WAIT`, `JOBS` (J57, J60) và checklist sửa theo.

## Cần để ý khi viết phiếu
- `GET /trip/trips` và `pagination.total` nay gồm cả chuyến mình chỉ là thành viên (`TripRepository.countViewable`). App gán mọi chuyến là của mình (`lib/core/shared/trip_list/data/trip_summary_mapper.dart`), nên người đã vào chuyến của người khác sẽ thấy RD-74 đếm dư, RD-11 mời xoá chuyến không phải của mình (máy chủ từ chối, `TRIP_NOT_OWNER`). App chưa có màn vào chuyến; phải sửa cùng hoặc trước RD-13 (J58).
- Bài check-in có `tripId` và `costVnd` thì máy chủ luôn tạo khoản chi, không có cờ tắt cho công tắc "Ghi vào Chi tiêu" ở RD-50m (J60).

## Kiểm
- `node scripts/dashboard/build.mjs --check`: mã 0. `node --test scripts/dashboard/*.test.mjs`: 13 ca đạt.

## Gửi Backend
Kiểm lại staging lúc 10:42 cùng ngày: vẫn 153 đường, chưa có ghi chú của chuyến, chưa thêm được ảnh Kỷ niệm, chưa có `deletion-preview`.

Ghi nhận: Sang chốt "duyệt, tạo hai issue trên travel-backend đi" → đã tạo #209 (B-35) và #210 (B-41). Không treo luật nào.

Ghi nhận: Sang chốt "giữ ghi chú, bỏ tên người viết, ghi vào #209 đi" → người viết xoá tài khoản mà chuyến còn thì ghi chú giữ lại với `createdBy = null`; ảnh tải thẳng vẫn xoá theo BR-04. Đã ghi ở bình luận của #209.

Ghi nhận: Sang chốt "có, ghi thêm vào B-45 trong #356" → đọc `/legal/privacy.html` trên staging (v2, hiệu lực 31/12) rồi sửa B-45: tin La Cà theo chuyến đã có trong chính sách (TASK-206), còn mục 5 ghi xoá ngay toàn bộ dữ liệu khi xoá tài khoản nên trái BR-04. Danh sách Data safety ở `RELEASE-GOOGLE-PLAY.md` chưa có tin La Cà và dữ liệu được giữ.

Ghi nhận: Sang chốt "duyệt, tạo issue và sửa BR-04, B-45 đi" → đã tạo travel-backend #212 cho ba chỗ lệch của chính sách (xoá tài khoản, vị trí, độ tuổi). Tin nhắn riêng cũng được giữ ở phía người kia (`chat-api.md` §3.5, CQ-E21 chốt 17/12), nên thêm vào B-45 và BR-04 (PR #364).

## Còn lại
- PRD BR-04 sửa ở PR #364: ngoại lệ gồm tin nhắn riêng và tin trong nhóm, ghi chú, việc cần làm, khoản chi của chuyến.

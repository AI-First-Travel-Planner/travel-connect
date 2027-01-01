# HANDOFF backend · Cộng đồng (RD-60, RD-09, RD-08, RD-10)

> Trạng thái: **chờ Sang duyệt**. Đối chiếu OpenAPI staging `/v3/api-docs` ngày 24/12/2026. App đang dùng dữ liệu mẫu (TASK-089 đến 094).

## Staging đã có, nối được ngay
Bảng tin `for_you`, `following` · bình luận (đọc, viết, xoá, thích) · thích bài · lưu chuyến · hồ sơ, theo dõi · chuyến chia sẻ (xem, chép) · ẩn bài, ẩn người · chặn · báo cáo.

## Staging chưa có
| Màn | Cần gì | App hiện khi thiếu |
|---|---|---|
| Cả bốn | Ảnh đại diện trong `ProfileSummaryResponse` | Chữ tắt của tên |
| RD-60, 08, 09 | Bài check-in: `FeedItemResponse.kind = check_in` (nơi, ảnh, điểm bốn mặt, xác thực vị trí) và đọc một bài | Không có bài check-in |
| RD-60 | Tab nơi đang ở (`nearby`), khoảng cách | Rỗng |
| RD-60, 10 | Ảnh và tên của chuyến chia sẻ | Ảnh thay thế; tên ghép từ điểm đến |
| RD-60, 10 | Dịch lời kể, tiếng gốc của bài | Ẩn nút dịch |
| RD-09 | Lưu bài check-in; đưa nơi vào phần chưa xếp giờ; gửi cho bạn bè, nhóm; link của bài | "Tính năng này sẽ có ở bản sau." |
| RD-08 | Chuyến đi cùng nhau; thành phố đã tới; bài check-in của một người | Ẩn mục |
| RD-08 | Mời vào chuyến | Giữ mục trong menu, tấm mời báo "Tính năng này sẽ có ở bản sau." (Sang chốt 26/12: nút có sẵn thì báo) |
| RD-10 | Lượt dùng, lượt xem; chỗ nghỉ từng đêm | Ẩn |
| RD-10 (bản đồ, video) | Chặng giữa hai nơi liền nhau trong `SharedTrip.itinerary.days[]`, chi tiết ở mục dưới | Ghim và phim không có tuyến, ghi "Không có dữ liệu tuyến đường" (TASK-221) |
| RD-10 | Nhờ AI chỉnh từ chuyến chia sẻ | "Tính năng này sẽ có ở bản sau." |

## Tuyến đường ở chuyến chia sẻ (31/12/2026, chờ Sang duyệt)
Người xem mở bản đồ và video của chuyến chia sẻ (TASK-221). Máy chủ đã trả toạ độ từng nơi, chưa trả đường đi. `GET /routing/trips/{tripId}/itinerary/map` chỉ trả chuyến mà tài khoản có quyền đọc, và người xem không có `tripId`.

Đề nghị: thêm vào mỗi ngày của `SharedTrip.itinerary` danh sách chặng giữa hai nơi liền nhau, gồm vị trí của hai nơi trong ngày, phương tiện, thời gian, quãng đường, nguồn, trạng thái tuyến và tuyến `polyline5`. Nghĩa của từng phần như `Leg` (`itinerary-api.md` §3.6) và `segments[]` (`route-api.md` §3.1).
- Chặng chạm nơi tự thêm thì bỏ, để không lộ nơi đã ẩn (`community-api.md` §3.4).
- `showCost = false` thì không có tiền của chặng; `showDates = false` thì không có ngày.
- Không có tuyến thì `unavailable`, không trả đường thẳng.

Đây là đổi contract `community-api.md`, cần CR. Field mới, app cũ bỏ qua được.

## Cần kiểm khi nối
- **Không cần làm nữa (31/12, BUG-045).** Máy chủ đã trả kèm `place` trong `itinerary.days[].activities[]`, đúng contract §3.4. Chỉ `/v3/api-docs` ghi sai thành `placeId`, vì nhiều lớp cùng tên `Activity`. Đề nghị backend đặt tên schema riêng cho các lớp trùng tên.
- Bình luận và mức `public` (§1.3) cần contract quản trị trước khi mở cho người dùng. Sang chốt 26/12 mở bình luận ở cả ba bản (TASK-110), nên cần CR sửa §1.3 hoặc contract quản trị trước khi nộp prod.

## Việc phía app khi nối
- `lib/core/di/data_overrides.dart`: thay `ref.watch(_communityMock)` của từng cổng bằng repository thật.
- `lib/app/community_navigator.dart`: `openMyTrip` đổi sang mở `ItineraryScreen.server(tripId: tripId)`; hiện mở danh sách chuyến vì mã trong dữ liệu mẫu không có trên máy chủ.
- Bình luận mới tải 50 câu gốc đầu, chưa có đường tải tiếp. `fetchPosts` của một người trả cả danh sách, chưa có trang.
- `displayName` của hồ sơ và `publishedAt` có thể `null` theo contract; model của app đang bắt buộc, cần đổi lúc nối.
- `DELETE …/comments/{commentId}`: OpenAPI staging khai `ApiResponseDeleted { mediaId, deleted }`, contract ghi `{ deletedAt }`. Có thể trùng tên schema; app không đọc `data`.
- `TRIP_VALIDATION_FAILED` khi chép: lỗi từng ô nằm trong `details.fieldErrors` (`trip-api.md` §4). Tấm chép hiện mới ghi câu chung dưới biểu mẫu; lúc nối cần đưa câu của `startDate`, `budgetVnd`, `travelerCount` về dưới đúng ô.
- Lý do báo cáo: nháp `safety.md` §3.2 nói `impersonation` chỉ cho người, `wrong_place_info` chỉ cho bài và bình luận, sai loại thì 422; `community-api.md` v0.1.3 không ghi giới hạn này. App đang hiện đủ bốn lý do cho mọi loại. Hỏi backend, có giới hạn thì lọc ở `showReportSheet`.
- Contract §1.3: chỉ mở bình luận và bài công khai cho người dùng khi đã có hàng chờ xử lý báo cáo.

# HANDOFF backend · Cộng đồng (RD-60, RD-09, RD-08, RD-10)

> Trạng thái: **chờ Sang duyệt**. Đối chiếu OpenAPI staging `/v3/api-docs` ngày 24/12/2026. App đang dùng dữ liệu mẫu (TASK-089 đến 093).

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
| RD-08 | Chuyến đi cùng nhau; thành phố đã tới; mời vào chuyến; bài check-in của một người | Ẩn mục |
| RD-10 | Lượt dùng, lượt xem; chỗ nghỉ từng đêm | Ẩn |
| RD-10 | Nhờ AI chỉnh từ chuyến chia sẻ | "Tính năng này sẽ có ở bản sau." |

## Cần kiểm khi nối
- OpenAPI ghi `itinerary.days[].activities[]` chỉ có `placeId`, contract ghi có `place {name, type}`. RD-10 cần tên và loại nơi.

## Việc phía app khi nối
- `lib/core/di/data_overrides.dart`: thay `ref.watch(_communityMock)` của từng cổng bằng repository thật.
- `lib/app/community_navigator.dart`: `openMyTrip` đổi sang mở `ItineraryScreen.server(tripId: tripId)`; hiện mở danh sách chuyến vì mã trong dữ liệu mẫu không có trên máy chủ.
- Bình luận mới tải 50 câu gốc đầu, chưa có đường tải tiếp. `fetchPosts` của một người trả cả danh sách, chưa có trang.
- `displayName` của hồ sơ và `publishedAt` có thể `null` theo contract; model của app đang bắt buộc, cần đổi lúc nối.
- Contract §1.3: chỉ mở bình luận và bài công khai cho người dùng khi đã có hàng chờ xử lý báo cáo.

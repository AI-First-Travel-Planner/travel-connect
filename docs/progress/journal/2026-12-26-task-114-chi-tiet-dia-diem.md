# 26/12/2026 · TASK-114 RD-06 chi tiết địa điểm (F-58)

## Việc
Viết phiếu FRS TASK-114 cho F-58: chi tiết địa điểm và nơi gần đó. Dùng `GET /api/app/v1/place/places/{placeId}` và `…/{placeId}/nearby` (`place-api.md` v0.2, signed). App chưa có màn RD-06. `AppCommunityNavigator.openPlace` đang mở màn chờ `PlaceholderScreen('RD-06')`.

## Kiểm staging
OpenAPI staging (`/v3/api-docs`, 26/12) có đủ hai route. Schema khớp contract:
- `PlaceDetailResponse { place, introduction }`
- `NearbyPlaceResponse { place, distanceMeters }`
- `PlaceResponse` có `address`, `category`

## Quyết định
Ghi nhận: Sang chốt tách liên kết ngoài và bản đồ nhỏ ra phiếu sau → TASK-114 chỉ làm chi tiết và nơi gần, không thêm package. Không treo luật nào.

Câu chốt nguyên văn (trả lời câu hỏi lúc viết phiếu):
> Tách phiếu riêng (Đề xuất) — TASK-114: chi tiết + nơi gần, không thêm package. Ẩn 3 liên kết, phần Bản đồ chỉ hiện toạ độ hoặc "Không định vị được trên bản đồ.", ghi BLOCKERS. Phiếu sau thêm `url_launcher` (BSD-3, nhóm Flutter) cùng seam ở core. Bản đồ nhỏ chờ phiếu ghim Mapbox. Lý do: giữ TASK-114 ở cỡ M, không chạm manifest

Căn cứ:
- `url_launcher` không có trong `pubspec.yaml` và `docs/tech-stack-deps.md` (hard rule #5).
- `mapbox_maps_flutter` đã duyệt nhưng chưa ghim, chưa có seam.

## Cỡ
Phiếu ra 22 file (§12), vượt trần 12 file của cỡ M, nên đi quy trình cỡ L (rule 11; cùng cách tính với TASK-108). Không có dấu hiệu L nào khác, vì không thêm package và không chạm manifest. Ý "giữ cỡ M" trong câu chốt là để tránh thêm package; phần đó vẫn giữ.

## Ngoài phạm vi, chờ phiếu sau (chưa cấp số)
- Liên kết ngoài: `url_launcher` cần Sang duyệt package, soi merged manifest.
- Bản đồ nhỏ: ghim Mapbox, ADR-E05.
- Thêm vào chuyến: AC-KP-58.3, vướng B-13, B-20.
- Lưu: F-59.
- Chấm sao và "Có trong {n} lịch trình": F-60, `community-api.md` §2.11.
- Check-in: F-75.
- Báo đóng cửa, đề xuất sửa: chưa có contract.

## Việc khi merge TASK-114
Thêm dòng BLOCKERS: RD-06 ẩn ba liên kết ngoài và chưa có bản đồ nhỏ, chờ phiếu `url_launcher` và phiếu Mapbox.

## Trạng thái
Sang duyệt 26/12. Commit `spec(TASK-114)` `e45f2a1` trên nhánh `app/spec/task-114` của `travel-spec`, PR #159. `/task-review` lần 2 PASS. Trước commit thêm §11 A9: `place-api.md` v0.3 (CR-014) có `diningCategory`, `phone`, staging chưa có nên phiếu bỏ qua. PR #159 merge (`e52db8f`, kèm CR-014 #157). Ghim submodule `specs/` ở `e52db8f` (commit `48a0f4f`, PR ghim spec). Bước sau: `/implement-task TASK-114` ở phiên riêng; merge code sau TASK-109.

## Triển khai (nhánh `app/feat/task-114`)
- Feature mới `lib/features/place/`: domain, DTO, mapper, `PlaceApi`, `RemotePlaceRepository`, ba provider (chi tiết, nơi gần, đồng hồ UTC), màn `PlaceDetailScreen`, bảng thông tin, dải nơi gần. `openPlace` mở màn thật; `_placeOverride` gắn vào cả bản dev và bản thật.
- `StateView.failure` luôn hiện câu lỗi chung, nên ca `PLACE_NOT_FOUND` dùng `StateView.empty` với câu của máy chủ và nút Thử lại (AC-T114-6).
- Thêm BLOCKERS B-23: liên kết ngoài, bản đồ nhỏ.
- Sửa cách bấm quay lại trong TC-T114-17 (`AppHeader` thay vì `pageBack()`); không đổi giá trị kỳ vọng.
- Kiểm: kết quả lệnh ghi ở PR.
- Review lần 1: REQUEST CHANGES. Đã sửa lỗi bấm Thử lại vẫn hiện màn lỗi (Riverpod giữ `AsyncError` kèm `isLoading`), có ca test tái hiện. Thêm `onTap` cho `Semantics` của thẻ nơi gần.
- Lệch phiếu có chủ ý: thanh trên dùng `AppHeader` như các màn khác của app, thay cho `SliverAppBar` (§4). Tên lên thanh trên khi cuộn quá 72. Lúc đang tải dùng khung xương mặc định của `StateView`.
- Ghi nhận: Sang chốt 26/12 "Giữ StateView.empty — câu của máy chủ, nút Thử lại, cùng cách với RD-08. Không đổi file dùng chung, AC-T114-6 vẫn đạt." Không treo luật nào.
- Review lần 2: APPROVE (`33030ed..ba42f54`). Ghi chú không chặn: khoảng cách sao và điểm 4 dp theo `AppSpace.s1`; ca Thử lại chưa kiểm đúng biến thể đang tải.
- Ghi nhận: Sang chốt 26/12 "Push, mở PR, để CI chạy" test toàn bộ và coverage, không chạy lại trên máy. Chỉ merge sau TASK-109.

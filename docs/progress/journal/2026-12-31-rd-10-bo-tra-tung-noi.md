# 2026-12-31 — RD-10 lấy tên nơi từ lịch máy chủ trả, bỏ lời gọi từng địa điểm (cỡ S)

Ghi nhận: Sang chốt "đồng ý, bỏ bước gọi thêm đó đi" (31/12), sau khi được nêu rõ việc này đổi tiêu chí nghiệm thu và giá trị kỳ vọng của TASK-113. Treo hard rule #1 (không phiếu, chạm 4 file `lib/`) và #3, chỉ cho các ca ghi dưới đây.

## AC (EARS)
1. WHEN mở RD-10 THE SYSTEM SHALL gọi `GET …/shared-trips/{id}` đúng một lần và không gọi `GET /place/places/{placeId}`.
2. THE SYSTEM SHALL lấy tên, loại, nhóm nơi từ `activities[].place` (`community-api.md` §3.4), cách chia loại nơi giữ như TASK-113 FR-T113-3.
3. IF `place` thiếu tên hoặc tên trống THEN THE SYSTEM SHALL hiện "chưa xác định" cho hoạt động đó và hiện đủ các hoạt động còn lại.

## Làm
- `SharedPlaceDto { id, name?, type?, category? }`; `RemoteSharedTripRepository` bỏ bước tra; xoá `place_name_api.dart`.
- Giá trị kỳ vọng đổi, trong `remote_shared_trip_repository_test.dart`:
  - TC-T113-1: 4 request nơi thành 0.
  - TC-T113-2: nơi trả `404` thành nơi thiếu tên.
  - Bỏ ba ca chỉ kiểm bước tra: TC-T113-13 (4 lời gọi cùng lúc), nơi lỗi mạng hoặc 5xx, mã nơi có ký tự lạ trong đường dẫn.
- Phiếu TASK-113 sửa theo ở travel-spec.

## Kiểm
- `flutter test --concurrency=4 test/core/shared/community test/core/di test/features/shared_trip test/features/explore test/features/post test/app/community_navigator_test.dart`: 343 ca đạt. `flutter analyze` sạch.
- Chưa build, chưa gọi staging thật (TC-T113-12 cần token), chưa thử trên máy thật.

# 27/12/2026 · RD-57 chạm thẻ địa điểm mở RD-06 (cỡ S)

## Lời chốt

- Sang chốt 27/12: "làm cho chạm thẻ địa điểm mở RD-06".
- Ghi nhận: Sang chốt việc cỡ S → không viết phiếu, AC ghi ở đây trước khi code; treo hard rule #1 (`00-authority` §A, rule 11) và #2 (§B: gộp test và mã một commit, vẫn viết test đỏ trước).

## Căn cứ

- Design `specs/afp-design/app/pages/rd-57-chi-tiet-hoat-dong.md:15`: "Chạm thẻ địa điểm mở RD-06 (tour thì mở RD-19)".
- TASK-028 §1 "Ngoài phạm vi": "chạm thẻ địa điểm (RD-06, RD-19): phiếu khác". Chưa phiếu nào nhận.
- Mở RD-06 qua seam có sẵn `CommunityNavigator.openPlace` (`lib/core/shared/community/domain/community_navigator.dart`), bản thật `lib/app/community_navigator.dart` đã gắn ở cả dev, staging, prod (`lib/core/di/data_overrides.dart` `_communityOverrides`). Feature `itinerary` không import feature `place` (rule 03 luật 3).
- Chỉ nơi `origin = catalog` có trong kho địa điểm của backend; nơi tự nhập, tự ghim không có RD-06.

## AC (EARS)

1. WHEN người dùng chạm thẻ địa điểm ở RD-57 và nơi đó có `place.origin = catalog` THE SYSTEM SHALL mở RD-06 với `placeId = place.id` và tên ban đầu `place.name`.
2. WHEN `place.origin` là `user_manual`, `user_pinned`, hoặc vắng, lạ (`unknown`) THE SYSTEM SHALL để thẻ không chạm được: chạm không mở màn nào, trình đọc màn hình không đọc thẻ là nút.
3. WHEN hoạt động là tour (`kind = tour`) THE SYSTEM SHALL không mở RD-06; RD-19 chưa dựng, để phiếu khác.
4. WHILE thẻ chạm được THE SYSTEM SHALL nhận chạm trên cả thẻ (≥48dp) và đánh dấu thẻ là nút cho trình đọc màn hình.
5. Các phần khác của RD-57 (chip, cố định, menu, hoàn tác) giữ nguyên hành vi; toàn bộ test hiện có vẫn xanh.

## Kiểm

- Test: `test/features/itinerary/activity_detail_screen_test.dart`, nhóm "RD-57 chạm thẻ địa điểm".

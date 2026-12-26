# 26/12/2026 · TASK-108 · nền nối Cộng đồng

- Tách `CommentRepository` (4 hàm bình luận) và `SafetyRepository` (ẩn bài, ẩn người, chặn, báo cáo) khỏi `FeedRepository`, `PeopleRepository`; chữ ký giữ nguyên. `comments_controller`, `community_interactions` đọc cổng mới; `build()` của interactions watch thêm `safetyRepositoryProvider`.
- Bản mẫu cài đủ năm cổng; `data_overrides` gắn cả năm vào cùng `_communityMock`, chưa đổi cổng nào sang backend.
- Thêm DTO (`community_dto.dart`), mapper (`community_mapper.dart`), `SharedTripApi.getSharedTrip`. DTO đọc `placeId` theo staging, lệch contract §3.4 ở ESC-006.
- Ca đăng xuất của `community_session_test.dart` dựng lại ở scope con theo §6.6, không đổi giá trị kỳ vọng.
- build_runner sinh lại cả file `.freezed`, `.g` ngoài phiếu (chỉ khác khoảng trắng); đã khôi phục, chỉ giữ `community_dto*`.
- Kiểm: `flutter test test/core/shared/community` 67 ca xanh; `flutter analyze` sạch sau khi sửa một info ở test. Test toàn bộ, coverage, build debug: xem PR.

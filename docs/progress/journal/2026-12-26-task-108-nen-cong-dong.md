# 26/12/2026 · TASK-108 · nền nối Cộng đồng

- Tách `CommentRepository` (4 hàm bình luận) và `SafetyRepository` (ẩn bài, ẩn người, chặn, báo cáo) khỏi `FeedRepository`, `PeopleRepository`; chữ ký giữ nguyên. `comments_controller`, `community_interactions` đọc cổng mới; `build()` của interactions watch thêm `safetyRepositoryProvider`.
- Bản mẫu cài đủ năm cổng; `data_overrides` gắn cả năm vào cùng `_communityMock`, chưa đổi cổng nào sang backend.
- Thêm DTO (`community_dto.dart`), mapper (`community_mapper.dart`), `SharedTripApi.getSharedTrip`. DTO đọc `placeId` theo staging, lệch contract §3.4 ở ESC-006.
- Ca đăng xuất của `community_session_test.dart` dựng lại ở scope con theo §6.6, không đổi giá trị kỳ vọng.
- build_runner sinh lại cả file `.freezed`, `.g` ngoài phiếu (chỉ khác khoảng trắng); đã khôi phục, chỉ giữ `community_dto*`.
- Kiểm: `flutter analyze` sạch; `flutter test --coverage` 2033 ca xanh (36 bỏ qua); coverage toàn hệ 94,1%, tạo chuyến 96,5%, hồ sơ và xoá tài khoản 93,3%; `flutter build apk --flavor dev --debug` xong. Sau review: `test/core/shared/community` 69 ca xanh, analyze sạch.
- Review: APPROVE. Sửa sau review: tên hợp lệ hiện bản đã cắt khoảng trắng; thêm ca §6.2 (`totalVnd` null, `isIncomplete` true). Giữ `@Default` cho các field không null của contract (`likeCount`, `isLiked`…): OpenAPI staging 26/12 không đánh dấu field nào bắt buộc, thiếu một số đếm không nên làm hỏng cả bảng tin; cùng cách với `cost_estimate_dto.dart`. Thứ tự `stopCountsByType` sau khi gộp `other` có thể không còn giảm dần; nêu khi làm TASK-113.

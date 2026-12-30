# TASK-188 — bài check-in ở Khám phá và RD-09, lưu bài

- Ghi nhận: Sang chốt 31/12/2026, nguyên văn "đồng ý, làm TASK-188 trước rồi làm TASK-192 đi" → làm hai phiếu nối tiếp trong một phiên, treo luật #4 (`00-authority` §C). Mỗi phiếu một nhánh, một journal.
- Cỡ L theo phiếu; phiếu PASS `/task-review` 31/12, ghim travel-spec `8a4db49`. Đối chiếu `CheckInResponse`, `CheckInQueryService`, `StoryText` của travel-backend `origin/main`: khớp contract v0.3.
- Làm: bảng tin nhận bài check-in xen với chuyến, bỏ riêng bài sai hình dạng; RD-09 đọc `GET community/posts/{postId}`, thêm khối vị trí, ngày đi, chi phí, ai xem được; lời kể hiện đậm, nghiêng, danh sách; lưu, bỏ lưu bài check-in; RD-09 nhận câu báo để TASK-192 dùng.
- Test cũ đổi theo §11 A1 đã duyệt: hai ca "mở một bài" ở `remote_feed_repository_test.dart`.
- Quyết định nhỏ ngoài chữ của phiếu: dấu đậm, nghiêng chỉ tính trong một dòng; dấu `*` cạnh khoảng trắng không mở, đóng định dạng; `CheckInDto` không sinh `toString` để lời kể không lọt vào nhật ký.
- Worktree đặt ở ổ C vì ổ D hết chỗ lúc bắt đầu.
- Kiểm: `flutter analyze` sạch; `flutter test` cho `test/core/shared/community`, `test/features/{post,explore,search,people,shared_trip,share}`, `test/app`, `day_suggestions_test.dart` đạt; build `devDebug` và `check-android.sh` đạt. Coverage chưa đo. TC-T188-21 (staging) bỏ qua vì chưa có token tài khoản thử; SP-55 chưa chạy.
- Review: APPROVE, không có điểm chặn, 5 ghi nhận mức thấp. Đã sửa hai: thêm khẳng định bài không có lời kể thì không có khối lời kể; gói lại chú thích dài.
- Ghi nhận chưa sửa, cần chốt: hai dấu `*` dùng làm phép nhân trong cùng một dòng bị đọc là chữ nghiêng ("500k*2 đêm, vé 120k*3" hiện "500k2 đêm, vé 120k3"). Đúng §6.4 của phiếu và giống Markdown.
- Ghi nhận ngoài phạm vi: `feed_controller.dart` tính `offset` theo số bài hiện được, không theo `pagination`; cả trang đầu hỏng thì không tải tiếp được. Mã có từ trước.
- Gộp `main` (có #314 cùng sửa `community_dto.dart`): giữ cả DTO check-in lẫn `SharedPlaceDto`, sinh lại mã; hai route `assistant/trips` lấy theo `main`. Chạy lại sau khi gộp: `flutter test` cho `test/core/shared/community`, `test/features/{shared_trip,post,explore}`, `test/core/di` 369 ca đạt; `flutter analyze` sạch; `dashboard --check` mã 0.

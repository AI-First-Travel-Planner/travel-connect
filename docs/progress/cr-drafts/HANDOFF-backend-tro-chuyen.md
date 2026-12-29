# HANDOFF backend · Trò chuyện (RD-03)

> Trạng thái: **Sang duyệt 29/12/2026** · travel-backend issue #162. Đối chiếu OpenAPI staging `/v3/api-docs` ngày 27/12/2026 với `docs/rd-spec/PRD.md` FR-KP-72, 73, contract nháp `docs/rd-spec/api-contracts/chat.md` v0.1-draft và design `specs/afp-design/app/pages/rd-03-tro-chuyen.md`. App chạy RD-03 trên dữ liệu mẫu ở bản dev và staging; bản prod giữ màn chờ (Sang chốt 27/12, journal `2026-12-27-task-135-rd-03-tro-chuyen.md`; TASK-135).

## Staging chưa có

| # | Cần gì | Nguồn | Mức | App hiện khi thiếu |
|---|---|---|---|---|
| 1 | Toàn bộ `chat.md` §2.1 đến §2.10: danh sách cuộc, mở nhắn riêng, mở nhóm chuyến, lịch sử và bù tin, gửi, thu hồi, thả tim, đã đọc, tắt thông báo | FR-KP-72, 73 | Could, cần CR | Bản prod: màn chờ RD-03. Bản dev, staging: dữ liệu mẫu |
| 2 | Tìm theo tên cuộc và nội dung tin, trả cả cuộc và tin khớp, gõ không dấu được. Contract chưa có; đề xuất `GET /api/app/v1/chat/search?q=` | Page spec RD-03m; TASK-135 §11 A1 | Could | Bản dev, staging: tìm trên dữ liệu mẫu |
| 3 | Danh sách người để nhắn tin mới: "người mình theo dõi và người quen". Theo dõi đã có (`GET /community/profiles/{id}/following`); "người quen" chưa có định nghĩa | Page spec RD-03l; TASK-135 §11 A2 | Could | Bản dev, staging: người trong dữ liệu mẫu |
| 4 | Lọc "chưa đọc" ở §2.1 (đề xuất `unread=true`) | Page spec thẻ "Chưa đọc"; TASK-135 §11 A3 | Could | Lọc trên trang đã tải |

## Contract nháp cần sửa trước khi ký

| # | Chỗ | Sửa thành | Nguồn |
|---|---|---|---|
| 5 | §2.1 `preview` "[Ảnh]", "[Địa điểm]", "[Bài viết]" | Chữ page spec: "Đã gửi một ảnh", "Đã gửi {nơi}", "Đã gửi bài ở {nơi}", "Bình chọn: {câu hỏi}" | TASK-135 §11 A4 |
| 6 | §3.1 `participants: AuthorRef[]` | `ProfileSummary[]` như `profile.md` v0.2 | TASK-135 §11 A5 |
| 7 | §2.2, §4 `PROFILE_NOT_FOUND` | `COMMUNITY_PROFILE_NOT_FOUND` như `profile.md` v0.2 và staging | TASK-135 §11 A11 |
| 8b | §3.1 `lastMessage` không có mã người gửi | Thêm `senderId` hoặc `fromMe` để app ghi "Bạn: " đúng | TASK-135 §11 A4b |
| 8 | `Conversation` không có ảnh bìa nhóm | Thêm ảnh điểm đến của chuyến, hoặc chốt app dùng ảnh mặc định | TASK-135 §11 A5 |

## Việc phía app khi có API
- Viết `RemoteChatRepository` theo contract đã ký, xoá `SampleChatRepository` và dòng của nó ở `lib/core/di/sample_overrides.dart`.
- Tin mới tự hiện cần WebSocket (`realtime.md`), chờ ADR-AP (rule 02).

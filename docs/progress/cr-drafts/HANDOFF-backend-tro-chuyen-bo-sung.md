# HANDOFF backend · Trò chuyện, phần còn thiếu (RD-03)

> Trạng thái: Sang duyệt 30/12/2026, đã gửi ở travel-backend #189. Đối chiếu `chat-api.md` v0.1, `travel-backend` `origin/main` `67f9fb9` và `/v3/api-docs` của staging ngày 30/12/2026. Nối tiếp travel-backend issue #162. Sang chốt 30/12/2026: tin mới phải đến tức thì; giữ các phần dưới trong app như mockup.

12 API nhắn riêng đã đủ để app nối. Còn thiếu các phần sau, xếp theo mức cần.

| # | Cần gì | Vì sao | Đề xuất |
|---|---|---|---|
| 1 | **Tin đến tức thì** khi app đang mở | AC-NN-89.1, R-12.5, `chat-api.md` §1.2. Bản đầu app phải hỏi lại 2 giây một lần cho mỗi cuộc đang mở, tốn pin và lượt gọi | WebSocket theo `travel-connect/docs/rd-spec/api-contracts/realtime.md` §2.1, §3: vé nối 30 giây rồi khung JSON. Làm trước ba khung: `chat.message.created`, `chat.message.updated`, `chat.conversation.changed`. App vẫn bù bằng `since` sau mỗi lần nối |
| 2 | **Thông báo đẩy tin mới** khi app ở nền hoặc đã đóng | CQ-CH-02. Không có thì người dùng không biết có tin | Thêm loại vào `notification-api.md`; gộp theo cuộc; bỏ qua cuộc đang tắt thông báo; nội dung đẩy không kèm chữ của tin nếu máy đang khoá |
| 3 | **Hoàn tác thu hồi** | Mockup có "Hoàn tác" ở câu "Đã thu hồi tin nhắn". Hiện §2.6 xoá hẳn chữ ngay | Giữ chữ thêm 10 giây rồi mới xoá hẳn, và một route bỏ thu hồi trong khoảng đó. Hai bên thấy "Tin nhắn đã thu hồi" ngay từ đầu |
| 4 | **Xoá cuộc trò chuyện** ở phía mình | Mockup tấm Thông tin có "Xoá cuộc trò chuyện" kèm "Hoàn tác". Chưa có route | `DELETE /api/app/v1/chat/conversations/{conversationId}`: ẩn cuộc và tin cũ với riêng mình; người kia giữ nguyên; có tin mới thì cuộc hiện lại, chỉ từ tin đó. Có cách hoàn tác |
| 5 | **Báo cáo một tin** | AC-KP-71.3, AC-QT-80.2, R-12.2: quản trị chỉ thấy đúng tin bị báo. `POST /community/reports` mới có `account`, `post`, `comment` | Thêm `targetType = chat_message` (CQ-CH-03). Báo xong thì tin ẩn với người báo; người gửi không biết ai báo |
| 6 | **Tìm trong một cuộc** | Mockup có nút "Tìm trong cuộc này". §2.10 chỉ tìm trên mọi cuộc | Thêm `conversationId` tuỳ chọn vào `GET /chat/search` |
| 7 | **Nhóm chuyến** | Sang chốt giữ thẻ "Nhóm" ở danh sách | Như `chat-api.md` §1.2, chờ "đi cùng nhau" |
| 8 | **Người kia ở tin tìm được** (thêm 31/12/2026, Sang duyệt, đã gửi ở bình luận của #189) | `MessageHit` (§3.4) chỉ có mã và tên cuộc. Tin thuộc cuộc chưa tải thì app chỉ hiện ảnh chữ tắt, chưa biết còn nhắn được không, chưa biết người đó có đang bị chặn không (TASK-196 §11 A5) | Thêm `participants` và `canSend` như `Conversation` vào `MessageHit`; thêm trường nên không phá contract |

## Cần chốt

- Mục 1: hai tài liệu đang ghi khác nhau. `realtime.md` dùng khung JSON tự định nghĩa với vé nối; `TECH-ARCHITECTURE.md` 4.10 dùng STOMP. Đề xuất theo `realtime.md`, vì Sang đã chốt cách này ngày 17/12/2026 (CQ-E22) và app chỉ cần gói `web_socket_channel`. Cần ADR giao thức ở Backend và ADR-AP ở app.
- Mục 3: giữ chữ thêm 10 giây có được không, vì §3.5 đang ghi xoá hẳn khi thu hồi.
- Mục 5: giữ bản chụp của tin bị báo bao lâu, và làm gì khi tin đã thu hồi trước lúc báo.

## Việc phía app khi có API

- Mục 1: TASK-199. Mục 3, 5: TASK-197. Mục 4, 6: TASK-198. Mục 7: TASK-137. Mục 8: sửa nhỏ ở TASK-196.

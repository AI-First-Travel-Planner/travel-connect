# 2027-01-01 · TASK-199, tin nhắn tức thì

Ghi nhận: Sang chốt 01/01/2027, nguyên văn: "duyet ADR-AP-06, code TASK-199 luon".

- ADR-AP-06 được duyệt: một kết nối WebSocket khi app ở trước mặt, `web_socket_channel` 3.0.3 qua `core`, mốc bù lấy từ REST. Dòng ADR-AP-06 ở `architecture.md` (travel-spec) còn ghi Proposed, cần PR spec đổi sang Accepted.
- Luật được treo: `/task-review` lại phiếu và thứ tự commit test trước (`00-authority` §A, §B); thêm dependency (§C). Dùng AC-1 đến AC-5 của phiếu.

## Đã làm

- `lib/core/realtime/`: xin vé, nối, `hello`, nhịp tim 25 giây, nối lại 1 đến 30 giây lệch 20%, theo `Retry-After` và mã đóng của `realtime-api` v0.2 §3. Đóng khi ra nền, hết phiên, đổi tài khoản.
- Cuộc trò chuyện ghép thẳng tin trong khung; lỡ khung, `resync`, nối lại thì bù qua REST. Bù xong thì thôi hỏi định kỳ; rớt kết nối thì hỏi lại như cũ. Dùng cho cả nhắn riêng và nhóm chuyến.
- Vé chỉ gửi tới WSS của đúng máy chủ API. Khoá `ticket` được che trong màn log của bản dev, staging (trước đó chưa che). Lỗi bắt tay của thư viện có URL chứa vé nên bị bỏ, không ghi.
- `deviceId` dùng chung với thông báo đẩy, tách ra `device_id.dart`. `ApiFailure` có thêm `retryAfter`.
- Chỉ bật ở dev, staging, cùng chỗ với trò chuyện (`sample_overrides.dart`).

## Khác phiếu, và phần chưa làm

- Kết nối chỉ mở khi đang ở màn cuộc trò chuyện, không giữ suốt lúc app mở: chưa màn nào khác dùng khung. Vẫn tối đa một kết nối như ADR-E14 mục 4.
- Danh sách cuộc RD-03 chưa nhận tức thì, vẫn tải lại khi quay lại màn.
- Chưa chạy test (rule 05). SP-60 cần hai máy thật, chưa chạy.

## Review

REQUEST CHANGES ở `6b744ae7`, hai lỗi, đã sửa, chưa review lại:
- Test so record có chứa danh sách nên luôn đỏ: tách thành từng phép so, giữ nguyên giá trị mong đợi.
- Báo đã đọc hỏng lúc đang nhận tức thì thì không được báo lại: hẹn một lượt bù sau 4 giây, kèm một ca test.

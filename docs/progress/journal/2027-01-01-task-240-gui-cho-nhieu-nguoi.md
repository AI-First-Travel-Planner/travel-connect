# 01/01/2027 · TASK-240: gửi địa điểm, bài đăng cho nhiều người qua tin nhắn (RD-09f, RD-06, F-63, F-73)

- Ghi nhận: Sang giao 01/01/2027 "mỗi cái 1 session, làm nhanh, test ít thôi"; rồi chốt "bo phieu het, code luon cho nhanh" (phiên điều phối chuyển lại) → không viết phiếu, không `/task-review`, treo hard rule #1 theo `00-authority` §A. Cỡ M: một tấm, ba endpoint có sẵn, không chạm contract.
- AC:
  - AC-1: WHEN người dùng chạm "Gửi cho bạn bè" ở một bài (RD-60, RD-09, RD-10) hoặc ở RD-06 THE SYSTEM SHALL mở tấm "Gửi cho ai?" với người lấy từ `GET chat/contacts`.
  - AC-2: WHEN người dùng chọn 1 đến 10 người rồi bấm Gửi THE SYSTEM SHALL gọi `POST chat/shares` với đúng một trong `placeId`, `postId`, `accountIds` không trùng, `text` tới 500 ký tự, và `Idempotency-Key`.
  - AC-3: WHEN mọi người đều nhận được THE SYSTEM SHALL đóng tấm và báo đã gửi cho ai.
  - AC-4: IF có người `isSent = false` THEN THE SYSTEM SHALL giữ tấm, ghi rõ ở dòng từng người là đã gửi hay chưa gửi được, và không gửi lại cho người đã nhận.
  - AC-5: IF cả lời gọi lỗi THEN THE SYSTEM SHALL giữ người đã chọn và lời nhắn, báo lỗi; gửi lại cùng nội dung giữ nguyên khoá khi máy chủ chưa trả lời dứt khoát.
  - AC-6: WHERE nơi chưa được lưu THE SYSTEM SHALL không tự lưu khi người dùng chưa đồng ý (chat-api §2.5: chỉ gửi được nơi đã lưu).
- Đã có thiết kế RD-09f và khung mẫu từ TASK-091. Ghi nhận: Sang duyệt mockup `spikes/design/rd-09-gui-cho-ban-be.html` 01/01/2027: chỉ có người, không có nhóm chuyến (`chat/shares` không nhận nhóm); bỏ "Chép link", "Gửi cách khác"; thêm ô "Thêm lời nhắn"; người chưa nhận được thì tấm ở lại và ghi ở dòng người đó. Nơi chưa lưu: nút "Lưu và gửi", có câu nói trước là nơi sẽ nằm trong Đã lưu. Page spec RD-09, RD-06 chưa sửa theo.
- Mã: tấm ở `features/chat`, mở qua `CommunityNavigator.openSend`, `openSendPlace`; `PostSheetFrame` chuyển sang `core` để dùng chung. Gỡ đường gửi mẫu của TASK-091 (`fetchSendTargets`, `sendPost`, `SendTarget`) cùng các ca test của tấm cũ, trong đó TC-T091-6; ca mới ở `share_sheet_test.dart`.
- Bản prod chưa có trò chuyện: RD-06 không có nút gửi, nút ở bài vẫn báo "Tính năng này sẽ có ở bản sau." như trước.
- Sửa sau review: chờ lệnh lưu đang chạy xong rồi mới gửi; đổi phiên giữa lúc lưu và gửi thì dừng, không gửi dưới tên người sau; nơi bị bỏ lưu ở máy khác thì đọc lại Đã lưu; nút không quay mãi khi có màn khác mở lên trên; máy nhỏ mở bàn phím thì ô lời nhắn còn một dòng.
- Test: 5 ca đã viết, **chưa chạy** (rule 05). Chưa có ca cho đổi phiên giữa chừng và đóng tấm lúc đang gửi.

# 01/01/2027 · TASK-187 · RD-03 tìm bạn bè theo một phần tên

- Ghi nhận: Sang chốt 31/12/2026 "kiem tra nhanh main travel-backend lai lan nua, backend da them nhieu roi, co cai nao thi noi api cai do cho anh" → nối route Backend vừa thêm, không viết phiếu mới, treo luật #1 (`00-authority` §A). AC viết ở đây trước khi code. Ngày 01/01/2027 Sang chốt "lam tiep nhanh Tim ban be truoc di" → đưa phần tìm người lên `main` mới.
- Cỡ M: một màn đã có, một endpoint, không thêm field hay mã lỗi ngoài contract đã ký.
- Nguồn: `community-api.md` §2.1 "tìm người" (từ v0.5, `specs` ghim `b6ea455`), §3.2 `ProfileSummary`; `rd-03-tro-chuyen.md` khung RD-03o; travel-backend issue #185.

## AC

1. WHEN chữ trong ô có từ 2 đến 50 ký tự (bỏ khoảng trắng hai đầu và một "@" ở đầu) và người dùng dừng gõ 400 ms hoặc bấm phím Tìm, THE app SHALL gọi `GET community/profiles/search` và hiện mọi người theo đúng thứ tự máy chủ trả.
2. IF chữ chưa đủ 2 ký tự, THEN THE app SHALL không gọi máy chủ; bấm phím Tìm thì báo "Cần ít nhất 2 ký tự" dưới ô, ô trống thì không báo.
3. WHEN đổi chữ, xoá chữ, hết phiên hoặc đóng màn mà lượt tìm hay trang sau chưa về, THE app SHALL bỏ kết quả cũ khi nó về.
4. WHEN còn người chưa tải và danh sách cuộn tới cuối, THE app SHALL tải trang sau, mỗi người chỉ một dòng; trang sau lỗi thì giữ phần đã có và có "Thử lại" ở cuối.
5. IF máy chủ không trả ai, THEN THE app SHALL hiện "Không tìm thấy người này". Chính mình, người đã chặn nhau, hồ sơ riêng tư gõ chưa đủ tên đều vào câu này, vì máy chủ không trả.
6. IF lượt tìm lỗi hoặc mất mạng, THEN THE app SHALL hiện trạng thái tương ứng có "Thử lại", giữ chữ đã gõ, không hiện "Không tìm thấy người này".
7. THE app SHALL ghi "Đang theo dõi" theo `isFollowing`, thao tác trong phiên đè lên; vừa chặn thì ẩn dòng đó ngay và tìm lại từ đầu.
8. THE app SHALL che từ khoá tìm, tên hiển thị, tên người dùng trong nhật ký gỡ lỗi.

## Chọn cách làm

- RD-03 bỏ `by-username`: `search` đã trả hồ sơ riêng tư khi gõ đúng cả tên người dùng. Giữ hàm và route đó cho tấm mời của RD-13 (TASK-232), RD-13 không đổi.
- Chữ chưa có ở design, chờ Sang xem: tên ô "Tên hoặc tên người dùng"; câu hướng dẫn "Gõ tên hoặc tên người dùng của bạn mình, như hoai_an. Tài khoản riêng tư thì phải gõ đủ tên người dùng."; "Cần ít nhất 2 ký tự" (câu cũ ghi 3). Bỏ câu báo ký tự sai vì tên hiển thị có dấu, có khoảng trắng. Câu khi không thấy vẫn là "Kiểm tra lại tên người dùng rồi tìm lại.", chưa hợp khi gõ tên hiển thị. Ghi nhận: Sang chốt 01/01/2027 "Giữ câu cũ", không đổi chữ này.
- Ô bỏ dấu "@" ở đầu, thay bằng kính lúp như ô tìm nơi. Bỏ cờ tắt gợi ý bàn phím: cờ này làm vài bàn phím Android không gõ được Telex.
- Không có "Đây là bạn", "Đang theo dõi bạn" ở dòng kết quả: `ProfileSummary` không có `isMe`, `isFollowedBy`, và máy chủ không trả chính mình.
- Quá 60 lượt mỗi phút: hiện trạng thái Lỗi có "Thử lại", không tự chờ theo `Retry-After`.
- Chỉ chặn, bỏ chặn mới tìm lại từ đầu (`blockRevision`); ẩn bài, ẩn người thì giữ chỗ đang xem.
- Giới hạn chấp nhận: theo dõi hoặc bỏ theo dõi rồi cuộn tiếp có thể sót hoặc trùng một người, vì máy chủ đổi thứ tự giữa hai trang.

## Test

- Thêm TC-T187-28 (che nhật ký), TC-T187-29 đến 31 (tầng dữ liệu của `search`), TC-T187-23 đến 27 (chữ gửi đi, trang sau, cuối danh sách), TC-T187-32 (ẩn thì không tìm lại), TC-T187-33 (đã tải hai trang rồi chặn, bỏ chặn thì mỗi lần tìm lại từ đầu). TC-T187-1 đến 3 giữ nguyên, vẫn kiểm `by-username`.
- Kỳ vọng đổi vì contract v0.5: TC-T187-12 ("Bình", "hoai an" là chữ tìm hợp lệ; ngưỡng 3 thành 2 ký tự); TC-T187-14, 15 (không còn dòng của chính mình, người chỉ theo dõi mình không có dòng quan hệ); TC-T187-16, 19, 20 (dùng "Đang theo dõi", ô đọc "Tên hoặc tên người dùng"); TC-T187-10 (câu hướng dẫn mới); TC-T187-11 (tối đa 30 thành 50 ký tự); TC-T187-21 (gọi `search` thay `by-username`); TC-T187-22 (tìm tên của chính mình thì không ra ai).
- Chưa chạy test ở nhánh này (rule 05).
- Trên `1ef50a9e` (đã gộp `main` có TASK-175, `specs` ghim `06bc739`): `flutter analyze` cả dự án không có cảnh báo; `flutter build apk --flavor dev --debug` đạt; `node scripts/dashboard/build.mjs --check` mã 0. Sau đó chỉ sửa journal này.

## Review

Lượt 1: APPROVE, không có lỗi chặn, 6 điểm mức thấp. Đã sửa: ẩn bài làm tìm lại từ đầu, hai chú thích sai. Điểm chữ khi không thấy và thứ tự đổi giữa hai trang ghi ở trên.

Lượt 2, phần sửa sau lượt 1 (`266998f8`): APPROVE, 4 điểm mức thấp. Đã sửa: thêm TC-T187-33, viết lại chú thích `blockRevision`, journal ghi đúng phạm vi kiểm.

Lượt 3, phần sửa sau lượt 2 và lần gộp `main` (`6b2eca2a`): APPROVE, không có lỗi mã. Hai lần gộp `main` sau đó không có xung đột.

## Còn lại

- travel-spec PR #319 sửa `rd-03-tro-chuyen.md`, `TASK-187.md`, SP-50; review APPROVE ở `e8d2098`. Merge xong thì ghim `specs/`.
- Mockup `spikes/design/rd-03-tim-ban-be.html` còn ô "@" cũ.
- Sang thử SP-50 bản mới trên staging, có bước chặn rồi bỏ chặn từ kết quả tìm.
- Ảnh nơi khi check-in (RD-50) tách khỏi việc này, đã vào `main` ở #397.

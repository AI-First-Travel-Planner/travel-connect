# 31/12/2026 · Nối tìm người theo một phần tên (RD-03) và ảnh nơi khi check-in (RD-50)

- Ghi nhận: Sang chốt "kiem tra nhanh main travel-backend lai lan nua, backend da them nhieu roi, co cai nao thi noi api cai do cho anh" → nối hai phần Backend vừa thêm, không viết phiếu mới, treo luật #1 (`00-authority` §A). AC viết ở đây, trước khi code. Tìm người mang mã TASK-187, ảnh nơi mang mã TASK-192; mỗi phần một cặp commit `test(`, `feat(`.
- Cỡ M: hai màn đã có, hai endpoint, không cần thêm field hay mã lỗi ngoài contract đã ký.

## Nguồn

- `afp-ecosystem/api-contracts/community-api.md` v0.5 (signed), `specs` ghim `fc9180f`: §2.1 "tìm người", §3.2 `ProfileSummary`, §2.12 gợi ý nơi, §3.16 `PlaceSuggestion.coverPhoto`.
- `place-api.md` §3.7 `Photo` (tác giả, giấy phép, nguồn; "ảnh ngoài" có thể mất bất cứ lúc nào).
- `afp-design/app/pages/rd-03-tro-chuyen.md` (khung RD-03o), `rd-50-check-in.md` (bước 2, bước 3), prototype `man-50.js` (`pk50`, `tk50`: ảnh nơi, thiếu thì icon loại nơi).
- Đã đối chiếu mã travel-backend `origin/main` `8170c85`: `ProfileSearchService`, `CheckInPlaceSuggestionService`.

## AC

Tìm người (TASK-187):

1. WHEN chữ trong ô có từ 2 đến 50 ký tự (bỏ khoảng trắng hai đầu và một "@" ở đầu) và người dùng dừng gõ 400 ms hoặc bấm phím Tìm, THE app SHALL gọi `GET community/profiles/search` và hiện mọi người theo đúng thứ tự máy chủ trả.
2. IF chữ chưa đủ 2 ký tự, THEN THE app SHALL không gọi máy chủ; bấm phím Tìm thì báo "Cần ít nhất 2 ký tự" dưới ô, ô trống thì không báo.
3. WHEN đổi chữ, xoá chữ, hết phiên hoặc đóng màn mà lượt tìm hay trang sau chưa về, THE app SHALL bỏ kết quả cũ khi nó về.
4. WHEN còn người chưa tải và danh sách cuộn tới cuối, THE app SHALL tải trang sau, mỗi người chỉ một dòng; trang sau lỗi thì giữ phần đã có và có "Thử lại" ở cuối.
5. IF máy chủ không trả ai, THEN THE app SHALL hiện "Không tìm thấy người này". Chính mình, người đã chặn nhau, hồ sơ riêng tư gõ chưa đủ tên đều vào câu này, vì máy chủ không trả.
6. IF lượt tìm lỗi hoặc mất mạng, THEN THE app SHALL hiện trạng thái tương ứng có "Thử lại", giữ chữ đã gõ, không hiện "Không tìm thấy người này".
7. THE app SHALL ghi "Đang theo dõi" theo `isFollowing`, thao tác trong phiên đè lên; vừa chặn thì ẩn dòng đó ngay và tìm lại từ đầu.

Ảnh nơi (TASK-192):

8. WHEN `coverPhoto` dùng được, THE app SHALL hiện ảnh vuông thay icon loại nơi ở dòng nơi (bước 2) và thẻ nơi đã chọn (bước 3).
9. IF `coverPhoto` là `null`, thiếu, sai hình dạng, không ghi công được hoặc tải lỗi, THEN THE app SHALL hiện icon loại nơi trong khung cùng cỡ; nơi đó vẫn chọn được.
10. WHILE ảnh đang hiện ở bước 2, THE app SHALL có nút "Thông tin ảnh {nơi}" ở cuối dòng, mở tác giả, giấy phép, ảnh gốc; bấm nút này không chọn nơi.

Cả hai:

11. THE app SHALL che từ khoá tìm, tên hiển thị, tên người dùng và URL ảnh ký trong nhật ký gỡ lỗi.

## Chọn cách làm

- Bỏ hẳn lời gọi `by-username`: `search` đã trả hồ sơ riêng tư khi gõ đúng cả tên người dùng, nên không cần gọi hai đường.
- Chữ chưa có ở design, chờ Sang xem: tên ô "Tên hoặc tên người dùng" (lấy của RD-13); câu hướng dẫn "Gõ tên hoặc tên người dùng của bạn mình, như hoai_an. Tài khoản riêng tư thì phải gõ đủ tên người dùng." (câu cũ nói chưa tìm được theo tên hiển thị, nay sai); "Cần ít nhất 2 ký tự" (câu cũ ghi 3). Bỏ câu báo ký tự sai vì tên hiển thị có dấu, có khoảng trắng.
- Ô bỏ dấu "@" ở đầu, thay bằng kính lúp như ô tìm nơi. Bỏ cờ tắt gợi ý bàn phím: cờ này làm vài bàn phím Android không gõ được Telex.
- Ghi công ảnh ở bước 2 bằng nút ⓘ dùng chung (`PhotoInfoButton.plain`) như danh sách chọn điểm đến ở RD-31. Bước 3 chỉ có ảnh: cả thẻ đã là nút "Đổi nơi", ảnh vừa được ghi công ở bước 2 và ở RD-06 (contract chỉ buộc ở trang chi tiết).
- Phần tải ảnh máy chủ tách khỏi `DestinationPhotoLoader` thành `ServerPhotoLoader` để hai nơi dùng chung, không chép lại.

## Không làm

- "Đây là bạn", "Đang theo dõi bạn" ở dòng kết quả: `ProfileSummary` không có `isMe`, `isFollowedBy`, và máy chủ không trả chính mình.
- Chờ theo `Retry-After` khi quá 60 lượt mỗi phút: hiện trạng thái Lỗi có "Thử lại" như mọi màn khác.
- Gắn chuyến, nơi tự ghim, hoàn tác xoá bài ở RD-50: contract v0.5 chưa có.

## Kỳ vọng test cũ đổi vì contract v0.5

| Ca | Đổi gì |
|---|---|
| TC-T187-1, 2, 3 | Kiểm `profiles/search` thay `by-username`; "không thấy" là danh sách rỗng thay cho 404 |
| TC-T187-12 | "Bình", "hoai an" là chữ tìm hợp lệ; ngưỡng 3 thành 2 ký tự |
| TC-T187-14, 15 | Không còn dòng của chính mình; người chỉ theo dõi mình không có dòng quan hệ |
| TC-T187-16, 19, 20 | Dùng "Đang theo dõi" thay "Đang theo dõi bạn"; ô đọc "Tên hoặc tên người dùng" |
| TC-T187-10 | Câu hướng dẫn mới |
| TC-T187-22 | Tìm tên của chính mình thì không ra ai |

## Dòng cần sửa ở travel-spec

- `rd-03-tro-chuyen.md`: "Đi vào và đi ra" (bỏ "là chính mình thì mở Trang cá nhân"); đoạn Màn "Tìm bạn bè" (tên ô, bỏ "@", ra nhiều người, tải tiếp, dòng quan hệ); bảng Trạng thái "chưa tìm", "gõ sai"; bảng Dữ liệu "Người tìm thấy". Mockup `spikes/design/rd-03-tim-ban-be.html`.
- `rd-50-check-in.md`: dòng Backend (v0.5); bảng "Khác với ảnh export" bỏ dòng "Ảnh trên thẻ nơi"; bước 2 và bước 3 ghi ảnh, thiếu thì icon; bảng Dữ liệu thêm `coverPhoto`.
- `TASK-187.md` (FR 3, 4, §4, §5, §10), `TEST_PLAN.md` SP-50 (tên của A không còn ghi "Đây là bạn"; thêm gõ một phần tên của người công khai).

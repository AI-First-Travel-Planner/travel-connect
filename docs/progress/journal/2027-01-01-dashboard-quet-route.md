# 2027-01-01 · Dashboard báo sót route app đã gọi

> Cỡ S. Sang giao 01/01/2027: "mỗi cái 1 session, làm nhanh, test ít thôi". Chỉ sửa `scripts/dashboard/`, không sửa `lib/`.

Trên `origin/main` 3e845585, dashboard báo 21 route chưa gọi và 3 route staging chưa có. Thực tế còn 9 và 0.

## AC

1. WHEN method nhận `String path` (kể cả generic như `_page<T>`) được gọi trong cùng file API, máy quét SHALL lấy đường dẫn từ nơi gọi đó, như đang làm với repository.
2. WHEN đối số của hàm trong lớp Paths là chuỗi cố định (`'accept'`), máy quét SHALL điền chuỗi đó vào đường dẫn thay cho `{}`.
3. WHEN đường dẫn viết thẳng ở lời gọi (`'$_posts/$postId'`), máy quét SHALL nhận như một mẫu đường dẫn.
4. WHEN một file vừa có biến cục bộ `path` vừa có tham số `String path`, máy quét SHALL dùng khai báo gần nhất phía trên lời gọi, không sinh route không có thật (`GET chat/…/heart`).
5. `node scripts/dashboard/build.mjs` SHALL báo 9 route chưa gọi và 0 route staging chưa có, trừ khi main hoặc staging đã đổi.

## Kết quả

- Trước: đã gọi 130, chưa gọi 21, staging chưa có 3. Sau: đã gọi 142, chưa gọi 9, staging chưa có 0 (151 route staging).
- So từng route trước và sau: đúng 12 route chuyển sang "đã gọi", 3 dòng "staging chưa có" mất, không route nào khác đổi.
- 9 route còn lại: `DELETE`, `PUT community/posts/{postId}/trip` · `DELETE …/unscheduled-suggestions/{suggestionId}` · `DELETE media/{mediaId}` · `GET assistant/quota` · `GET trip/trips/{tripId}/memories` · `POST chat/shares` · `POST realtime/tickets` · `PUT chat/conversations/{conversationId}/mute`.
- Hai ca mới trong `lib.test.mjs` đỏ trước khi sửa; sau khi sửa 15/15 ca đạt. `build.mjs --check` thoát mã 0.
- Còn không nhận: đường dẫn ghép chuỗi trong hàm, hoặc chọn bằng `? :` (ghi ở `scripts/dashboard/README.md`).

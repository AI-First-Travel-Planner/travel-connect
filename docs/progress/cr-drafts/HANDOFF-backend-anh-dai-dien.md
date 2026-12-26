# HANDOFF backend · Ảnh đại diện (RD-36, 36k, 36l)

> Trạng thái: **Sang duyệt 26/12/2026** · travel-backend issue #141. Đối chiếu OpenAPI staging `/v3/api-docs` ngày 26/12/2026 và contract ở spec `f7945f2`.
> Nguồn: FR-KP-68 (Should), AC-KP-68.5, AC-NN-87.1 đến 87.3 · nháp `docs/rd-spec/api-contracts/profile.md` §2.4, §2.5.
> Contract cần sửa: `community-api.md` v0.2, chỉ thêm (additive). `media-api.md` v0.1.1 §1.2 đã hẹn phần này ở v0.2.

## Tóm tắt
Tải ảnh lên đã có. Còn thiếu bước gắn ảnh vào hồ sơ và field trả ảnh ra. Cần 2 route và 1 field `avatar` ở 3 schema.

## Staging đã có, dùng lại
- `POST /media/uploads`, `POST /media/uploads/{mediaId}/complete`, `GET`, `DELETE /media/{mediaId}`.
- Theo contract, `kind = avatar` được nhận và có kiểm nội dung. OpenAPI không ghi enum này, chưa gọi thử trên staging.

## Cần thêm

### 1. `PUT /api/app/v1/community/me/profile/avatar`: đặt hoặc đổi ảnh
- Bearer. Tự idempotent, không cần `Idempotency-Key`.
- Request: `{ "mediaId": "01900000-0000-7000-8000-0000000f0101" }`
- Response `200`: `ProfileResponse` có `avatar` mới.
- Quy tắc:
  1. Chỉ nhận ảnh của chính người gọi, `kind = avatar`, `status = ready`.
  2. Chưa đặt `username` vẫn đổi được ảnh.
  3. Gửi lại đúng ảnh đang dùng: `200`, không đổi gì.
  4. Đổi ảnh thì hồ sơ thôi giữ ảnh cũ. **Không xoá ảnh cũ ngay**: RD-36 có nút "Hoàn tác", app gửi lại `mediaId` cũ. Hạn xoá theo `media-api.md` §1.3 (trong vòng 7 ngày).
- Lỗi, dùng mã có sẵn ở `media-api.md` §4:

| Mã | HTTP | Khi nào |
|---|---|---|
| `MEDIA_NOT_FOUND` | 404 | Không có ảnh, ảnh của người khác, ảnh đã xoá |
| `MEDIA_NOT_READY` | 409 | Ảnh chưa `ready` |
| `MEDIA_KIND_MISMATCH` | 422 | `kind` khác `avatar` |
| `MEDIA_REJECTED` | 422 | Ảnh không đạt kiểm nội dung |
| `COMMON_VALIDATION_FAILED` | 422 | Thiếu hoặc sai `mediaId` |

### 2. `DELETE /api/app/v1/community/me/profile/avatar`: về hình mặc định
- Bearer. Response `200`: `ProfileResponse` với `avatar = null`. Đang không có ảnh vẫn trả `200`.

### 3. Field `avatar` trong dữ liệu trả về
Kiểu `MediaRef | null` (`media-api.md` §3.1). `null` là chưa có ảnh, app hiện hình mặc định.

```json
"avatar": { "mediaId": "01900000-0000-7000-8000-0000000f0101", "url": "https://…", "thumbUrl": "https://…", "width": 1024, "height": 1024 }
```

| Schema staging | Ảnh hiện ở |
|---|---|
| `ProfileResponse` | Trang của tôi, trang người khác |
| `ProfileSummaryResponse` | Tác giả chuyến chia sẻ, bình luận, đánh giá, danh sách người |
| `Actor` | Thông báo |

- Đổi ảnh thì mọi nơi trên trả ảnh mới (AC-KP-68.5): tham chiếu, không sao chép.
- `url`, `thumbUrl` là URL ký, sinh mỗi lần trả; không ghi log.
- Xoá tài khoản thì xoá ảnh theo `media-api.md` §3.4.

## Đã chốt (Sang, 26/12/2026)
1. Hồ sơ `private` nhìn từ người khác vẫn trả `avatar`, như `displayName`. Khi một bên đã chặn thì `avatar = null`.
2. Đổi ảnh thì không xoá ảnh cũ ngay, để "Hoàn tác" dùng được (mục 1, quy tắc 4).
3. Trang chủ và Tài khoản đọc ảnh của mình từ `GET /community/me/profile`; **không** thêm `avatar` vào `AccountResponse`.

Backend thấy điểm nào không làm được thì báo ở issue trước khi ký contract.

## Backend xong khi
- [ ] Tải ảnh `kind = avatar` tới `ready`, `PUT` trả `200`, `GET /community/me/profile` có `avatar`.
- [ ] Tài khoản khác thấy ảnh đó ở hồ sơ, bình luận và chuyến chia sẻ.
- [ ] Đổi sang ảnh B rồi `PUT` lại ảnh A ngay sau đó: `200`.
- [ ] `DELETE` hai lần: đều `200`, `avatar = null`.
- [ ] Bốn mã `MEDIA_*` trả đúng trường hợp ở bảng trên.
- [ ] `community-api.md` v0.2 đã ký; OpenAPI staging có 2 route và field `avatar`.

## Việc phía app khi có API
- Hiện app chỉ cho chọn trong 12 ảnh mẫu đóng gói sẵn (`photo_sheet.dart`), giữ trong bộ nhớ, tắt app là mất.
- Viết phiếu cỡ L: chọn ảnh từ máy và bỏ GPS cần package mới, phải duyệt theo hard rule #5; thêm luồng tải ảnh.
- Chỉ báo "Đã đổi ảnh đại diện" sau khi `PUT` trả `200`.

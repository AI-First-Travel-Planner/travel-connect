# HANDOFF backend · Email liên hệ của tài khoản số (RD-39)

> Trạng thái: **Sang duyệt đường A 30/12/2026** · travel-backend issue #172.
> Nguồn: FR-TK-92 (Should), AC-TK-92.2, AC-TK-92.5 · `account-api.md` v1.2 §2.14, §2.15 · ADR-E06 sửa 16/12/2026 P4 · Backend TASK-045.
> Thử trên staging với Firebase thật ngày 30/12/2026, bằng số thử và email đuôi `example.com`.

## Tóm tắt
Thêm hoặc gỡ email liên hệ làm Firebase huỷ phiên đang dùng. Thư xác minh lần đầu cũng không gửi được, vì Backend gửi bằng chính token vừa bị huỷ. Cần sửa Backend và contract §2.14 trước khi app nối.

## Đã đo

| Bước | Kết quả |
|---|---|
| Trước khi đổi: gọi Backend, đọc lại người dùng ở Firebase, làm mới phiên | Đều `200` |
| `PUT /account/me/contact-email` | `503 ACCOUNT_EMAIL_SEND_FAILED`, email **đã lưu** |
| Sau `PUT`: làm mới phiên, đọc lại người dùng ở Firebase | `400 TOKEN_EXPIRED` |
| Sau `PUT`: gọi thẳng `sendOobCode` bằng token cũ | `400 TOKEN_EXPIRED` |
| Sau `PUT`: `POST …/contact-email/verification` bằng token cũ | `503 ACCOUNT_EMAIL_SEND_FAILED` |
| Đăng nhập lại rồi `POST …/contact-email/verification` | `202` |
| `DELETE /account/me/contact-email` | `200`; phiên cũng bị huỷ như trên |

Chạy hai lượt; ba dòng gửi thư (`sendOobCode` và gửi lại) chỉ đo ở lượt hai, phần còn lại hai lượt như nhau. Token cũ vẫn gọi được Backend cho tới khi hết hạn vì Backend không bật `checkRevoked`, nên app chưa văng ngay mà văng ở lần làm mới phiên kế tiếp.

## Nguyên nhân
`FirebaseIdentityProvider.updateEmail` gọi `updateUser(...).setEmail(...)`. Firebase huỷ mọi refresh token khi email đổi. Sau đó `ContactEmailService.send(idToken)` dùng ID token của request, cấp trước lúc đổi, nên `sendOobCode` luôn bị từ chối.

## Cần sửa (đường A)

### 1. §2.14 trả thêm `customToken`
`PUT` và `DELETE` trả `200`:

```json
{ "customToken": "<string>", "verificationEmailSent": true, "account": { } }
```

- `customToken` tạo **sau** khi đổi email, cùng cách §2.13. App đăng nhập lại ngầm bằng token này, người dùng không thấy gì.
- `verificationEmailSent`: `true` khi thư đã gửi, `false` khi email đã lưu mà thư chưa gửi được. `DELETE` và `PUT` cùng email đang có trả `null`.
- **Lỗi gửi thư không còn trả `503` hay `429` ở §2.14.** Nếu trả lỗi thì app không nhận được `customToken` và người dùng mất phiên. App hiện nút gửi lại (§2.15).
- `PUT` cùng email đang có, `DELETE` khi không có email: vẫn trả `customToken`. App mất phản hồi thì gọi lại bằng token cũ còn hạn để lấy phiên mới.

Đổi hình dạng `200` của §2.14 là thay đổi phá vỡ, cần bump contract và CASC-E. App chưa gọi route này nên không có bản app nào bị ảnh hưởng.

### 2. Gửi thư bằng token cấp sau khi đổi email
Backend đổi `customToken` lấy ID token mới (REST `accounts:signInWithCustomToken`), rồi gọi `sendOobCode` bằng token đó.

### 3. §2.15 giữ nguyên
Chạy đúng khi app đã có phiên mới.

## Đường khác, không chọn

| Đường | Vì sao không chọn |
|---|---|
| B. Không đổi email ở Firebase, Backend tự gửi thư và tự làm liên kết xác minh | Giữ được phiên, nhưng cần dịch vụ gửi thư, mẫu thư, trang xác minh riêng và sửa ADR-E06 P4 |
| C. Không sửa gì, app bắt đăng nhập lại sau khi đổi email | Trái AC-TK-92.5; thư lần đầu vẫn không gửi được |

## Đã chốt (Sang, 30/12/2026)
Đường A: đổi email xong thì trả `customToken` để app mở lại phiên.

Hệ quả của đường A: chỉ giữ được phiên ở máy đang thao tác. Theo tài liệu Firebase, các máy khác của tài khoản phải đăng nhập lại; chưa thử với hai máy. App báo trước điều này ở màn thêm email.

Backend thấy điểm nào không làm được thì báo ở issue trước khi ký contract.

## Backend xong khi
- [ ] Tài khoản số thêm email: `200`, có `customToken`, `verificationEmailSent = true`, thư tới hộp thư thật.
- [ ] Dùng `customToken` mở phiên: làm mới phiên được, `GET /account/me` trả `200`.
- [ ] `DELETE`: `200`, `customToken` dùng được.
- [ ] Giả lập lỗi gửi thư: `200`, `customToken` có, `verificationEmailSent = false`, email đã lưu.
- [ ] `PUT` cùng email hai lần: lần hai `200`, có `customToken`, không gửi thêm thư.
- [ ] Bấm liên kết trong thư: `contactEmailVerification = verified`, và ghi lại phiên của app có còn không.
- [ ] `account-api.md` đã ký; OpenAPI staging có field mới.

## Việc phía app khi có API
Viết và làm TASK-175 (RD-39): thêm, đổi, gỡ, gửi lại thư; mở lại phiên bằng `customToken` sau mỗi lần đổi. Seam `signInWithCustomToken` đã có từ TASK-173.

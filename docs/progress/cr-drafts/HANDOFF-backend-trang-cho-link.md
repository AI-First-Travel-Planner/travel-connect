# HANDOFF backend · Trang chờ của link chia sẻ chuyến (RD-14, RD-10)

> Trạng thái: **Sang duyệt 30/12/2026** · travel-backend issue #188. Đối chiếu `travel-backend` `origin/main` `b57bdcc` và gọi thử staging ngày 30/12/2026.
> Nguồn: FR-CD-48 (Should), AC-CD-48.2, AC-CD-48.6 · R-08.4 · `community-api.md` v0.3 §1.3, §2.6, §3.12, CQ-CM-04 · nháp `docs/rd-spec/api-contracts/share.md` §2.5.
> Contract cần sửa: `community-api.md` §3.12, hoặc contract trang web riêng như CQ-CM-04 đã hẹn. Chỉ thêm.

## Cập nhật 31/12/2026: app đã xong, chờ trang chờ

App đã xong phần nhận link: TASK-195 vào `main` ngày 31/12/2026 ([travel-connect #304](https://github.com/AI-First-Travel-Planner/travel-connect/pull/304)), đã thử đạt trên máy thật. Trang chờ là phần còn lại để link chia sẻ mở được.

Yêu cầu không đổi. Kiểm lại ngày 31/12/2026: `GET /s/{linkToken}` trên staging vẫn trả `401`; `travel-backend` `main` (`b84ed7eb`) chưa có `/s/**` trong `PUBLIC_PATHS`, `WEB_BASE_URL` còn mặc định `http://localhost:8080`.

**App đang nhận đúng dạng này**

| Trường hợp | Liên kết ở nút "Mở app" (staging) | App làm gì |
|---|---|---|
| Token đúng dạng `^[A-Za-z0-9_-]{1,128}$` | `intent://s/{linkToken}#Intent;scheme=travelconnect;package=vn.travelconnect.app.staging;S.browser_fallback_url={…};end` | Đăng nhập nếu cần, gọi `by-link`, mở chuyến |
| Token sai dạng | `intent://s#Intent;scheme=travelconnect;package=vn.travelconnect.app.staging;S.browser_fallback_url={…};end` | Mở app như bình thường, không gọi máy chủ |

- Phần `s` ngay sau `intent://` là bắt buộc. Thiếu hoặc đổi chữ này thì Android không mở app.
- Giữ nguyên chữ hoa, chữ thường của token. Không thêm `/` ở cuối hay tham số `?…`: app coi là sai dạng và bỏ qua link.
- `by-link` trả `404 COMMUNITY_SHARED_TRIP_NOT_FOUND` thì app báo "Link cũ không mở được nữa". Trang chờ chỉ kiểm dạng token, không tra token còn dùng được hay không.
- Trang điều khoản (`ApiPaths.LEGAL_PAGES`) đã là trang web công khai trong `SecurityConfig`, có thể làm trang chờ theo cách đó.

**Cách tự kiểm**

1. Cài bản staging 1.0.0+28 trở lên từ Firebase App Distribution (nhóm `test-app`), đăng nhập.
2. Chia sẻ một chuyến ở mức "Chỉ link", mở `linkUrl` bằng Chrome trên máy Android rồi bấm "Mở app": vào đúng chuyến. Thử cả lúc app đang tắt.
3. Đổi link rồi mở link cũ: trang chờ giống hệt, app báo "Link cũ không mở được nữa".
4. Gỡ app rồi bấm "Mở app": sang trang tải.

Trang chờ lên staging thì báo ở issue này, phía app sẽ chạy SP-53 (gửi link qua Zalo giữa hai tài khoản).

## Tóm tắt
App đã cho chép và gửi link chuyến, nhưng link chưa mở được: `GET /s/{linkToken}` trên staging trả `401`. Cần một trang web công khai ở đường dẫn đó, có nút "Mở app" và "Tải ứng dụng", và cần đặt `WEB_BASE_URL`.

Route `GET /community/shared-trips/by-link/{linkToken}` đã có, giữ nguyên.

## Cần thêm

### 1. `GET {WEB_BASE_URL}/s/{linkToken}`: trang chờ
- Không cần đăng nhập: thêm `/s/**` vào `PUBLIC_PATHS` ở `SecurityConfig`.
- Trả `200` HTML tiếng Việt, xem tốt trên điện thoại. Có tên sản phẩm, một câu "Có người chia sẻ một chuyến đi với bạn.", hai nút, và dòng nhỏ "Không mở được? Hãy mở trang này bằng Chrome. Ứng dụng hiện chỉ có trên Android."
- **Không** có tên chuyến, ảnh, ngày, điểm đến, tên người gửi, kể cả trong thẻ xem trước khi dán link vào Zalo, Messenger (`og:title` chỉ ghi tên sản phẩm).
- Token sai, đã đổi hoặc đã thu hồi: vẫn đúng trang đó, không tra dữ liệu, không phân biệt. App sẽ báo "Link cũ không mở được nữa".
- Token không khớp `^[A-Za-z0-9_-]{1,128}$`: vẫn trang đó, nhưng không chèn chuỗi này vào HTML; "Mở app" chỉ mở app.

### 2. Nút "Mở app"
Là một liên kết để người dùng bấm, không tự chuyển trang:

```
intent://s/{linkToken}#Intent;scheme=travelconnect;package={ANDROID_PACKAGE};S.browser_fallback_url={APP_DOWNLOAD_URL đã mã hoá URL};end
```

App nhận được `travelconnect://s/{linkToken}`. Ghi rõ `package` để app khác không nhận được token. Máy chưa cài app thì trình duyệt mở `browser_fallback_url`.

### 3. Cấu hình theo môi trường

| Biến | Staging | Prod |
|---|---|---|
| `WEB_BASE_URL` (đã có, mặc định `http://localhost:8080`) | Địa chỉ staging đang chạy | Tên miền thật, chọn một lần vì link đã gửi dùng mãi |
| `ANDROID_PACKAGE` | `vn.travelconnect.app.staging` | `vn.travelconnect.app` |
| `APP_DOWNLOAD_URL` | Trang Firebase App Distribution | Trang Google Play, khi app đã phát hành |

### 4. An toàn
Token mang quyền xem chuyến.
- Không ghi token vào access log và log ứng dụng.
- Header: `Cache-Control: no-store`, `Referrer-Policy: no-referrer`, `X-Robots-Tag: noindex`.
- Không cookie, không script, không gọi bên thứ ba (kể cả phông chữ, thống kê).

## Đã chốt (Sang, 30/12/2026)
Nút tải đặt theo môi trường như bảng trên. `community-api.md` §3.12 đang ghi chỉ Firebase App Distribution, cần sửa cùng lúc với giao ước `travelconnect://`.

## Còn mở
Tên miền prod cho link, chờ Sang chốt. Không chặn việc làm trên staging.

Backend thấy điểm nào không làm được thì báo ở issue trước khi ký contract.

## Backend xong khi
- [ ] Mở `{WEB_BASE_URL}/s/{linkToken}` không đăng nhập trả `200` với token thật, token sai và token đã đổi; ba trang giống nhau, trừ chuỗi token trong nút "Mở app".
- [ ] `PUT /community/trips/{tripId}/share` với `level = link` trên staging trả `linkUrl` là địa chỉ staging, không phải `localhost`.
- [ ] Bấm "Mở app" bằng Chrome trên Android mở đúng app staging; chưa cài thì sang trang tải.
- [ ] Log của lượt mở trang không có token.
- [ ] Contract đã ghi giao ước `travelconnect://s/{linkToken}`.

## Việc phía app
- [x] TASK-195: nhận `travelconnect://s/{linkToken}`, đăng nhập nếu cần, gọi `by-link`, mở RD-10 (PR #304, 31/12/2026).
- [ ] SP-53 khi trang chờ lên staging.
- Mức "Chỉ link" ở bản prod vẫn tắt (`SHARE_LEVELS_ENABLED`) tới khi trang chờ chạy thật (`community-api.md` §1.3).

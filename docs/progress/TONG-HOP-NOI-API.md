# Tổng hợp nối API — FL, màn, backend staging

> **Bản chụp 27/12/2026, không cập nhật nữa.** Nơi theo dõi duy nhất là dashboard: `node scripts/dashboard/build.mjs --open` (rule 13).
> Lập 27/12/2026. Dùng để chọn việc nối API tiếp theo.
> Nguồn:
> - Backend: `GET /v3/api-docs` của staging (`config/staging.json`) lấy ngày 27/12, có **94 route**.
> - App: các file `lib/**/data/*_api.dart` và `lib/core/di/data_overrides.dart` trên `origin/main` (`d82a863`) và nhánh `app/feat/task-109`.
> - Danh sách: `docs/rd-spec/FEATURE-LIST.md` (mã F), `spikes/design/DANH-MUC.md` (41 màn), `docs/progress/BLOCKERS.md`.
> - Chi tiết từng mã F: `docs/progress/CHECKLIST-TINH-NANG.md`.
> Đây là bản chụp ngày 27/12. Backend đổi thì chạy lại lệnh ở mục 6 rồi sửa các bảng.

## Tóm tắt

| | Số |
|---|---|
| Route trên staging | 94 |
| App gọi, đã vào `main` | 35 |
| App gọi, đang ở nhánh TASK-109 (chưa merge) | 6 |
| **Staging đã có, app chưa gọi** | **53** |
| App gọi nhưng staging chưa có | 1 (`POST …/itinerary/activities`, B-20) |
| Màn đã code / 41 | 26 (nối đủ 11 · một phần 6 · dữ liệu mẫu 7 · không cần API 2) |

**Kết luận:** việc nối API đang chờ app nhiều hơn chờ backend. Có 8 màn đã có giao diện và staging đã có route, chỉ cần nối (mục 1A).

---

## 1. Nối gì tiếp theo

### 1A. Làm được ngay: màn đã có UI, staging đã có route

Xếp theo: mức MoSCoW, việc phát hành Google Play, phiếu đã có hay chưa.

| # | Việc | Màn | Mã F | Route staging cần gọi | Phiếu | Ghi chú |
|---|---|---|---|---|---|---|
| 1 | Sửa hoạt động trên lịch thật | RD-57, RD-63 | F-25 Must | `PUT …/itinerary/activities` (đã gọi ở TASK-032) · `PATCH …/activities/{activityId}` | TASK-119 nháp, chờ Sang duyệt | `PATCH` chỉ nhận `version`, `isPinned` (cố định). Đổi giờ, thời lượng, ngày, xoá thì gửi `PUT` cả lịch. Ghi chú, ngân sách, dự phòng vẫn chờ backend (B-13) |
| 2 | Bảng tin, thích, lưu chuyến | RD-60 | F-61, F-59 | `GET community/feed` · `PUT/DELETE posts/{id}/like` · `PUT/DELETE me/saved/shared-trips/{id}` · `GET shared-trips/{id}` | TASK-109 đang làm | Nhánh `app/feat/task-109` |
| 3 | Ẩn bài, ẩn người, chặn, báo cáo | RD-60, 09, 08, 10 | F-71 | `PUT/DELETE hidden-posts/{id}` · `PUT/DELETE hidden-authors/{id}` · `PUT/DELETE blocks/{id}` (đã gọi ở RD-47) · `POST community/reports` | TASK-112 đã viết | Nên làm sớm: Google Play yêu cầu app có nội dung người dùng tạo phải có báo cáo và chặn (suy luận theo chính sách UGC, chưa đối chiếu với Play Console) |
| 4 | Bình luận | RD-09, RD-10 | F-63 | `GET/POST posts/{id}/comments` · `DELETE …/comments/{id}` · `PUT/DELETE …/comments/{id}/like` | TASK-110 đã viết | Vướng B-21: mở bình luận ở cả 3 bản trái `community-api` §1.3 |
| 5 | Hồ sơ người khác, theo dõi | RD-08 | F-69, F-70 | `GET profiles/{id}` · `GET profiles/{id}/shared-trips` · `PUT/DELETE profiles/{id}/follow` · `GET …/followers`, `…/following` · `GET profiles/by-username/{username}` | TASK-111 đã viết | Phiếu chưa dùng followers, following, by-username |
| 6 | Chuyến được chia sẻ, chép chuyến | RD-10 | F-64 | `GET shared-trips/{id}` · `POST shared-trips/{id}/copies` | TASK-113 đã viết | Cần TASK-108 (đã merge) |
| 7 | Hộp thông báo | RD-05 | F-76 Should | `GET notification/notifications` · `POST …/{id}/read` · `POST …/read-all` · `GET notification/unread-count` | **Chưa có phiếu** | UI đang hiện thông báo mẫu (`lib/app/app_state.dart`). Staging trả `id, type, title, body, actor, groupedCount, target, readAt, createdAt` |
| 8 | Đã lưu, lưu địa điểm | RD-36 (`saved_screen.dart`), RD-06 | F-59 Should | `GET community/me/saved?kind=` · `PUT/DELETE me/saved/places/{placeId}` | **Chưa có phiếu** | Staging trả `kind, savedAt, note, place, sharedTrip`. Chưa có lưu bài, lưu sự kiện |
| 9 | Chia sẻ chuyến | RD-14 | F-48 Should | `GET/PUT community/trips/{tripId}/share` · `POST …/share/link-rotation` · `GET community/me/shares` · `GET shared-trips/by-link/{linkToken}` | TASK-049, 050 đã viết | Body `PUT`: `level, showDates, showCost, caption` |
| 10 | Đánh giá địa điểm | RD-06 | F-60 Could | `GET places/{id}/review-summary` · `GET …/reviews` · `PUT/DELETE …/reviews/me` · `GET places/{id}/shared-trips` | **Chưa có phiếu** | RD-06 đã có màn, chưa có phần đánh giá |

### 1B. Staging đã có route, app còn thiếu UI hoặc package

| Việc | Màn | Mã F | Route staging | Đang vướng |
|---|---|---|---|---|
| Bản đồ chuyến đi | RD-56 | F-35 Must | `GET routing/trips/{tripId}/itinerary/map?date=` | Ghim Vietmap, dựng seam `lib/core/map/` (TASK-031), rồi mới làm TASK-086, 087 |
| Tối ưu lịch trình | RD-65 | F-34 Should | `POST …/itinerary/optimizations` (body `version, goal`) | Chưa có phiếu, chưa có màn |
| Trợ lý La Cà | RD-28 | F-37 Should | `POST assistant/messages` · `GET …/messages/{id}` · `GET assistant/quota` | Chưa có phiếu, chưa có màn. `quota` còn trên staging dù F-39 đã bỏ: hỏi Sang có dùng không |
| Tải ảnh lên | Nền cho RD-36, RD-50, RD-11 | F-68, F-62, F-42, F-44 | `POST media/uploads` · `POST …/uploads/{id}/complete` · `GET/DELETE media/{id}` | Đổi ảnh đại diện còn thiếu field `avatar` (B-22). Chọn ảnh cần package (ADR-AP) |
| Thiết bị nhận thông báo đẩy | — | F-77 Should | `PUT/DELETE notification/devices/{deviceId}` | FCM chờ ADR-AP |
| Email liên hệ, đăng nhập số điện thoại | RD-71, RD-39 | Ngoài FL hiện tại | `PUT/DELETE account/me/contact-email` · `POST …/contact-email/verification` · `POST account/phone-registrations` · `POST account/sessions` · `POST account/phone-password-resets` | FEATURE-LIST chưa có mã F cho số điện thoại: hỏi Sang có làm không |

### 1C. Chờ backend: app đã làm hoặc màn cần, staging chưa có

| Thiếu trên staging | Màn bị chặn | Mã F | BLOCKERS |
|---|---|---|---|
| `POST …/itinerary/activities` (thêm nơi tự nhập) | RD-18 | F-30 | B-20 · travel-backend #117 |
| `POST trip/trips/from-narrative` | RD-01 | F-16 Must | B-14 · #116 |
| Field `note`, `budgetVnd`, `backup`, `kind` của hoạt động | RD-57 | F-25, F-28 | B-13 · #114 |
| Chi tiết từng khoản trong `categories[]`, khoảng cách quán ăn | RD-64, RD-63 | F-33 | B-18 |
| Field `avatar`, route đổi ảnh đại diện | RD-36 | F-68 | B-22 · #141 |
| Ảnh địa điểm | RD-63, RD-06 | F-24, F-58 | B-06 · #117 |
| Góp ý, công tắc thông báo, lời mời, ghi nhớ La Cà, đóng góp địa điểm | RD-39, RD-47, RD-42 | F-15, F-38, F-74 | B-19 |
| Cả domain `expense` (chi tiêu, chia tiền, Ví) | RD-22 | F-54, 55, 56 | B-08, B-09 |
| `receipt` (quét hoá đơn) | RD-54 | F-57 | — |
| `collab` (thành viên, mời, bình chọn, nhật ký) | RD-13 | F-45, 46, 47 | B-11 |
| `tour` | RD-19 | F-36 | — |
| `ontrip` (hôm nay trên đường, thời tiết) | RD-66 | F-52, 53 | — |
| `chat`, `realtime` | RD-03 | F-72, 73, 89 | — |
| `search` | RD-04 | F-65 | — |
| `event` | RD-25 | F-67 | — |
| `discover-map` | RD-02 | F-66 | — |
| `checkin` | RD-50 | F-62 | — |

Contract nháp cho các domain trên đã có ở `docs/rd-spec/api-contracts/`, nhưng backend staging chưa làm.

---

## 2. Bảng màn: FL, code, backend

Cột **App**: Đủ / Một phần / Mẫu (UI có, chạy dữ liệu mẫu) / Không cần / — (chưa code). Cột **Staging**: Có / Một phần / Chưa (domain chưa có route).

### Lên lịch bằng AI

| Màn | Tên | Mã F | Code | App | Staging | Việc tiếp |
|---|---|---|---|---|---|---|
| RD-01 | Trang chủ | F-16, F-40 | [x] | Một phần | Một phần | Chờ `from-narrative` (B-14) |
| RD-31 | Thông tin chuyến | F-17, 18, 23 | [x] | Đủ | Có | — |
| RD-61 | AI đang lên lịch | F-19 | [x] | Đủ | Có | — |
| RD-62 | So sánh 3 phương án | F-20, 21, 22 | [x] | Đủ | Có | F-22: chưa gửi được "điều muốn đổi" |
| RD-63 | Lịch từng ngày | F-24, 25, 26, 27, 29 | [x] | Một phần | Một phần | TASK-119 (1A #1), TASK-088 |
| RD-64 | Chi phí ước tính | F-33 | [x] | Đủ | Một phần | Chờ B-18 |
| RD-65 | Tối ưu lịch trình | F-34 | [ ] | — | Có | 1B: dựng màn và nối `optimizations` |
| RD-28 | Trợ lý AI | F-37, 38 | [ ] | — | Có | 1B: dựng màn và nối `assistant` |

### Chuyến đi

| Màn | Tên | Mã F | Code | App | Staging | Việc tiếp |
|---|---|---|---|---|---|---|
| RD-11 | Chuyến đi của tôi | F-40, 41, 42, 43, 44 | [x] | Đủ | Có | F-42–44 chờ phiếu và ảnh |
| RD-57 | Chi tiết hoạt động | F-25, 28 | [x] | Một phần | Một phần | TASK-119; chờ B-13 |
| RD-58 | Di chuyển giữa hai nơi | F-31, 32 | [ ] | — | Một phần (chặng nằm trong `GET itinerary`) | TASK-030; đổi phương tiện, thêm chặng tự nhập chưa có route |
| RD-18 | Thêm vào lịch | F-27, 30 | [x] | Một phần | Một phần | Chờ B-20; ghim vị trí TASK-107 |
| RD-19 | Tour | F-36 | [ ] | — | Chưa | Chờ backend |
| RD-56 | Bản đồ chuyến đi | F-35 | [ ] | — | Có | 1B: TASK-031 → 086 → 087 |
| RD-66 | Hôm nay trên đường đi | F-52, 53 | [ ] | — | Chưa | Chờ backend |
| RD-13 | Đi cùng nhau | F-45, 46, 47 | [ ] | — | Chưa | Chờ backend |
| RD-22 | Chi tiêu | F-54, 55, 56 | [x] (rút gọn) | Mẫu | Chưa | Chờ backend |
| RD-54 | Quét hoá đơn | F-57 | [ ] | — | Chưa | Chờ backend, package ảnh |
| RD-14 | Chia sẻ chuyến đi | F-48 | [x] (một phần) | Mẫu | Có | 1A #9: TASK-049, 050 |
| RD-16 | Xuất lịch trình | F-49, 50 | [x] | Không cần | — | TASK-042 (visa) |
| RD-15 | Nhìn lại chuyến đi | F-51 | [ ] | — | Có (dùng `GET …/map`) | Chờ bản đồ, package video |

### Khám phá và cộng đồng

| Màn | Tên | Mã F | Code | App | Staging | Việc tiếp |
|---|---|---|---|---|---|---|
| RD-60 | Khám phá | F-61, 59, 78 | [x] | Mẫu → đang nối | Có | 1A #2: TASK-109 |
| RD-04 | Tìm | F-65 | [ ] | — | Chưa | Chờ backend |
| RD-02 | Bản đồ khám phá | F-66 | [ ] | — | Chưa | Chờ backend |
| RD-06 | Chi tiết địa điểm | F-58, 59, 60, 75 | [x] | Đủ | Có | 1A #8, #10 |
| RD-25 | Sự kiện | F-67 | [ ] | — | Chưa | Chờ backend |
| RD-09 | Bài đăng, bình luận | F-63 | [x] | Mẫu | Có | 1A #4: TASK-110 |
| RD-10 | Chuyến được chia sẻ | F-64 | [x] | Mẫu | Có | 1A #6: TASK-113 |
| RD-50 | Check-in | F-62 | [ ] | — | Chưa (chỉ có `media`) | Chờ backend, package camera |
| RD-08 | Trang người khác | F-69, 70, 71 | [x] | Mẫu | Có | 1A #3, #5: TASK-111, 112 |
| RD-03 | Cộng đồng, trò chuyện | F-72, 73 | [ ] | — | Chưa | Chờ backend, WebSocket |
| RD-42 | Đóng góp địa điểm | F-74 | [ ] | — | Chưa | Chờ backend (B-19) |

### Tài khoản

| Màn | Tên | Mã F | Code | App | Staging | Việc tiếp |
|---|---|---|---|---|---|---|
| RD-70 | Hướng dẫn lần đầu | F-06 | [x] | Không cần | — | — |
| RD-71 | Đăng ký, đăng nhập | F-01, 02, 05 | [x] | Đủ | Có | Số điện thoại: 1B |
| RD-72 | Xác minh email, đặt lại mật khẩu | F-03, 04 | [x] | Đủ | Có | — |
| RD-36 | Trang cá nhân | F-68, 69, 59, 56 | [x] | Đủ | Một phần | Ảnh đại diện chờ B-22; Đã lưu 1A #8 |
| RD-73 | Hồ sơ du lịch | F-07 | [x] | Đủ | Có | — |
| RD-05 | Thông báo | F-76, 77 | [x] | Mẫu | Có | 1A #7: **viết phiếu** |
| RD-39 | Cài đặt | F-09, 11, 12, 13, 15 | [x] | Một phần | Một phần | Góp ý chờ B-19 |
| RD-47 | Quyền riêng tư | F-10, 71 | [x] | Một phần | Một phần | Công tắc báo cáo lỗi chờ Crashlytics |
| RD-74 | Xoá tài khoản | F-08 | [x] | Đủ | Có | — |

---

## 3. Route trên staging và app đã gọi chưa

Tiền tố chung `/api/app/v1`. ✅ app gọi trên `main` · 🟡 app gọi ở nhánh TASK-109 · ⬜ app chưa gọi · ❌ app gọi nhưng staging chưa có.

### account (16)

| Route | App | Màn |
|---|---|---|
| `GET account/legal` | ✅ | RD-71, 39, 47 |
| `POST account/me` · `GET account/me` · `PATCH account/me` · `DELETE account/me` | ✅ | RD-71, 72, 39, 74 |
| `POST account/me/email-verification` | ✅ | RD-72 |
| `POST account/password-reset-requests` | ✅ | RD-72 |
| `POST account/sign-out` | ✅ | RD-39 |
| `GET/PUT account/me/travel-profile` | ✅ | RD-73 |
| `PUT/DELETE account/me/contact-email` · `POST …/contact-email/verification` | ⬜ | Chưa có trong FL |
| `POST account/phone-registrations` · `POST account/sessions` · `POST account/phone-password-resets` | ⬜ | Số điện thoại, chưa có trong FL |

### trip, routing, planner, itinerary, place (20 trên staging)

| Route | App | Màn |
|---|---|---|
| `GET trip/destinations` | ✅ | RD-31 |
| `GET trip/trips` · `POST trip/trips` · `GET/PATCH/DELETE trip/trips/{tripId}` | ✅ | RD-11, 01, 31 |
| `GET routing/destination-order` | ✅ | RD-31 |
| `GET routing/trips/{tripId}/itinerary/map` | ⬜ | RD-56, RD-15 |
| `POST planner/trips/{tripId}/plan-jobs` · `GET planner/plan-jobs/{jobId}` · `GET …/options` · `POST …/options/{optionId}/report` | ✅ | RD-61, 62 |
| `GET itinerary/trips/{tripId}/itinerary` | ✅ | RD-63, 57, 64, 16 |
| `PUT …/itinerary/activities` | ✅ | RD-18, 63 |
| `POST …/itinerary/activities` | ❌ | RD-18 (B-20) |
| `PATCH …/itinerary/activities/{activityId}` | ⬜ | RD-57 (TASK-119) |
| `POST …/itinerary/selection` | ✅ | RD-62 |
| `POST …/itinerary/optimizations` | ⬜ | RD-65 |
| `GET place/destinations/{destinationId}/places` | ✅ | RD-18 |
| `GET place/places/{placeId}` · `GET …/nearby` | ✅ | RD-06 |

### community (43)

| Route | App | Màn |
|---|---|---|
| `GET/PUT community/me/profile` · `GET community/usernames/{username}/availability` | ✅ | RD-36 |
| `GET community/me/blocks` · `PUT/DELETE community/blocks/{accountId}` | ✅ | RD-47 |
| `GET community/shared-trips/{sharedTripId}` | 🟡 | RD-60, RD-10 (đã có ở TASK-108, dùng từ TASK-109) |
| `GET community/feed` · `PUT/DELETE posts/{postId}/like` · `PUT/DELETE me/saved/shared-trips/{id}` | 🟡 | RD-60 (TASK-109) |
| `PUT/DELETE hidden-posts/{postId}` · `PUT/DELETE hidden-authors/{accountId}` · `POST community/reports` | ⬜ | TASK-112 |
| `GET/POST posts/{postId}/comments` · `DELETE …/comments/{commentId}` · `PUT/DELETE …/comments/{commentId}/like` | ⬜ | RD-09 (TASK-110) |
| `GET profiles/{accountId}` · `GET …/shared-trips` · `PUT/DELETE …/follow` · `GET …/followers` · `GET …/following` · `GET profiles/by-username/{username}` | ⬜ | RD-08 (TASK-111) |
| `POST shared-trips/{sharedTripId}/copies` · `GET shared-trips/by-link/{linkToken}` | ⬜ | RD-10 (TASK-113), RD-14 |
| `GET/PUT community/trips/{tripId}/share` · `POST …/share/link-rotation` · `GET community/me/shares` | ⬜ | RD-14 (TASK-049, 050) |
| `GET community/me/saved` · `PUT/DELETE me/saved/places/{placeId}` | ⬜ | RD-36, RD-06 |
| `GET places/{placeId}/review-summary` · `GET …/reviews` · `PUT/DELETE …/reviews/me` · `GET places/{placeId}/shared-trips` | ⬜ | RD-06 |

### notification, media, assistant (15)

| Route | App | Màn |
|---|---|---|
| `GET/PATCH notification/settings` | ✅ | RD-39, 47 |
| `GET notification/notifications` · `POST …/{id}/read` · `POST …/read-all` · `GET notification/unread-count` | ⬜ | RD-05 |
| `PUT/DELETE notification/devices/{deviceId}` | ⬜ | Thông báo đẩy (ADR-AP) |
| `POST media/uploads` · `POST …/uploads/{mediaId}/complete` · `GET/DELETE media/{mediaId}` | ⬜ | Ảnh đại diện, check-in, kỷ niệm |
| `POST assistant/messages` · `GET …/messages/{messageId}` · `GET assistant/quota` | ⬜ | RD-28 |

---

## 4. Đề xuất thứ tự

1. **Làm hết các việc đã có phiếu ở 1A**: TASK-109 → TASK-119 → TASK-112 → TASK-110, 111, 113 (ba phiếu này độc lập, chạy song song được) → TASK-049, 050. Xong thì 4 màn cộng đồng không còn dữ liệu mẫu (đóng B-17).
2. **Viết phiếu mới cho 1A #7, #8, #10**: hộp thông báo RD-05, Đã lưu, đánh giá địa điểm. UI đã có, mỗi việc khoảng 2–4 route, có thể đi cỡ M.
3. **Ghim Vietmap (TASK-031)**: mở khoá RD-56 (Must) và sau đó RD-15.
4. **Hỏi Sang**: có làm đăng nhập số điện thoại, email liên hệ không; `assistant/quota` có còn dùng không.
5. Các mục ở 1C: theo dõi các issue bên `travel-backend`, không làm được ở phía app.

## 5. Cách đọc nhanh

- Muốn biết **màn X** đang thế nào: xem mục 2.
- Muốn biết **staging có route Y chưa, app đã gọi chưa**: xem mục 3.
- Muốn chọn **việc kế tiếp**: xem mục 1 và mục 4.

## 6. Cập nhật lại danh sách route

```bash
curl -s -o build/tmp/api-docs.json "$(node -p "require('./config/staging.json').API_BASE_URL")/v3/api-docs"
node -e "const d=require('./build/tmp/api-docs.json');for(const[p,o]of Object.entries(d.paths))for(const m of Object.keys(o))console.log(m.toUpperCase().padEnd(6),p)" | sort -k2
```

Route app đang gọi: tìm `static const` và `static String` trong `lib/**/data/*_api.dart`.

# Tech stack và kiến trúc hệ thống — AI Travel Planner theo bộ prototype RD

> Version: v0.4 (nháp, **chưa duyệt**) · Ngày: 23/12/2026
> Nguồn: prototype `spikes/design/` (41 màn app, 10 màn AD) · [DANH-MUC.md](../../spikes/design/DANH-MUC.md) ·
> [TINH-NANG.md](../../spikes/design/TINH-NANG.md) mục Tổng hợp · [FEATURE-LIST.md](FEATURE-LIST.md) v1.5 · [PRD.md](PRD.md) v0.9 ·
> ADR-E01..E10 (`specs/afp-ecosystem/ecosystem-adrs/`) · mã repo `travel-backend` (nhánh `main`, commit 24ed059, 16/12/2026) và app
> `travel-connect` (khung `lib/core`).
> Nguyên tắc (Sang chốt 16/12/2026): **cái nào đang chạy tốt thì giữ**; chỉ thêm hoặc thay ở chỗ design cần mà hệ chưa có.
> Danh tính giữ Firebase Auth, **phương án A** như staging (Sang chốt 23/12/2026; bản v0.3 theo A').
> Change log: v0.1 thiết kế lại từ đầu · v0.2 đọc hiện trạng travel-backend, giữ phần đang chạy, sửa nơi triển khai và trạng
> thái ADR cho đúng · v0.3 rà lại backend ở commit 24ed059 (lệch 56 commit so với v0.2): sửa số liệu, thêm tài khoản số điện
> thoại (có trong mã, không có trong design), thêm Mục 1.3 khoảng cách mã so với design, thêm việc nền cho backend (cấu hình theo
> môi trường, giới hạn tốc độ, quan sát, sao lưu), đồng bộ PRD v0.8 (`displayName`) · v0.4 đồng bộ PRD v0.9 (Sang chốt 23/12, theo
> backend staging): danh tính giữ phương án A, bỏ kế hoạch đổi sang A'; đồng thời theo `version` cả lịch; phân trang offset.
> Nhãn mỗi thành phần: **Giữ** (có trong mã, chạy, có test) · **Mở rộng** (có nền, cần thêm) · **Đổi** (có nhưng phải sửa
> cách làm) · **Thêm** (chưa có, đề xuất mới).

## Mục 0 — Kết luận

| # | Quyết định | Nhãn | Lý do ngắn |
|---|---|---|---|
| 1 | Ba khối: app Android Flutter, backend modular monolith (`travel-backend`), web quản trị Next.js | Giữ + Thêm web | Hai khối đầu đã có; web quản trị là phần design mới (AD-01..10) |
| 2 | Backend Java 21, Spring Boot 3.5.6, PostgreSQL 16 + PostGIS 3.4, Flyway, Testcontainers | Giữ | 9 module, 32 endpoint, khoảng 926 test, CI xanh trên mọi PR |
| 3 | Contract `/api/app/v1`, lớp vỏ `{success, data}`, 68 mã lỗi, UUIDv7, `Idempotency-Key` có lease | Giữ | Đúng `_conventions.md`, đã chạy |
| 4 | Lõi lên lịch: Gemini qua `PlannerModel`, prompt có phiên bản, bộ xếp giờ, bộ kiểm, xếp hạng, eval | Giữ | EVAL-01 đã chạy với prompt v6 (12/12); bản chạy hiện nay là v9, chưa chạy lại EVAL-01; eval tất định trong CI |
| 5 | Job: `plan_job` + executor trong tiến trình + phục hồi lúc khởi động | Giữ, Mở rộng | Áp cùng mẫu cho mọi việc nền mới (AI khác, ảnh, dọn dữ liệu) |
| 6 | Địa điểm OSM + nhập tay có nguồn, 6 điểm đến; tuyến xe Vietmap, đi bộ Valhalla hoặc ước lượng; Mapbox chỉ hiển thị | Giữ | ADR-E04, E05 (sửa 08 và 09/12) |
| 7 | Danh tính: email và Google chạy phương án A (app đăng nhập Firebase trực tiếp); tài khoản số điện thoại đã chạy theo kiểu A' (backend trả custom token) | **Giữ** (A cho email, Google; custom token chỉ cho số điện thoại) | Sang chốt 23/12 theo staging: khoá sai mật khẩu do Firebase; 18+ và `displayName` qua `POST /account/me` (4.4). Bản v0.3 định đổi sang A' |
| 8 | Staging và **prod** trên Railway (backend + PostGIS + web quản trị), một replica | Giữ staging, Thêm prod | ADR-E02 D4 sửa 03/12; staging đang chạy; Sang chốt prod trên Railway 16/12 |
| 9 | Realtime WebSocket, FCM + outbox, ảnh trên Cloudinary, tìm không dấu, hạn mức AI, kiểm duyệt, web quản trị | Thêm | Design cần, mã chưa có |
| 10 | Sửa lịch theo `version` của cả lịch (giữ như mã), quyền theo vai trò thành viên | Giữ `version`, Đổi quyền | Sang chốt 23/12 theo staging (PRD NFR-13); "Đi cùng nhau" (RD-13) cần thêm quyền thành viên, hiện chỉ chủ chuyến. Bản v0.3 định thêm `version` từng hoạt động |
| 11 | Việc nền cho backend trước khi thêm module: cấu hình theo môi trường, giới hạn tốc độ, quan sát, sao lưu, prod không dùng gói Trial | Đổi, Thêm | Mã chỉ có một `application.yaml`, không giới hạn tốc độ chung, Actuator chỉ mở `health`, staging chưa sao lưu (Mục 1.3, 9) |
| 12 | Tài khoản số điện thoại (TASK-044, 045) có trong mã nhưng không có trong prototype, PRD v0.8, contract | **Làm ở app** (Sang chốt 30/12/2026: F-91, F-92; contract có từ `account-api.md` v1.2) | Quy tắc "màn không trace về F-GDn-xx thì không build" (rule 08); chưa đụng, nêu ở Mục 12 |

## Mục 1 — Hiện trạng và cách xử lý

### 1.1 Backend `travel-backend`

| Thành phần | Hiện có | Chạy tốt? | Xử lý |
|---|---|---|---|
| Khung | Spring Boot 3.5.6, Java 21, Gradle, Lombok, springdoc 2.8.9 | Có, CI xanh | **Giữ** |
| Module | account, trip, place, planner, itinerary, routing, costing, integrations, common (~17.600 dòng) | Có | **Giữ**, thêm module mới (Mục 4.2) |
| API | 32 endpoint `/api/app/v1` (account 15, trip 6, place 1, planner 4, itinerary 4, routing 2); hằng `/api/web/v1` đã mở `permitAll` nhưng chưa có controller; không có huỷ job (Sang chốt 24/12) | Có | **Giữ**, thêm endpoint |
| Lớp vỏ, lỗi, id | `ApiResponse`, `GlobalExceptionHandler`, 68 `ErrorCode`, `UuidV7` | Có | **Giữ** |
| Idempotency | Filter + bảng có lease 60 giây, giữ 24 giờ, dọn mỗi giờ | Có (đã sửa BUG-003) | **Giữ**, áp thêm cho endpoint mới |
| CSDL | Postgres 16 + PostGIS, Flyway V1–V18 chỉ tiến (V17 tài khoản số điện thoại, V18 email liên hệ), Hibernate `validate` | Có | **Giữ**, migration tiếp từ V19 |
| AI | `PlannerModel` → Gemini gọi bằng `RestClient` (`gemini-3.5-flash-lite` ghim trong cấu hình, đầu ra có cấu trúc) hoặc giả; prompt v1–v9 trên classpath (v9 đang dùng); `generation_run` giữ 30 ngày | Có | **Giữ**, tách thành cổng AI dùng chung (4.6); không cần Spring AI |
| Job | `plan_job`, `PlanJobRunner` (8 thread, hàng đợi 50), hạn 55 giây, thử lại 1 lần, `PlanJobRecovery` lúc khởi động | Có | **Giữ**, mở rộng cho loại job mới |
| Địa điểm | `data/places/*.json` 6 điểm đến có nguồn, lệnh `load`; `PlaceSource` thật/giả | Có; staging mới nạp Hà Nội (B-05) | **Giữ**, nạp đủ 6 điểm |
| Tuyến | `RouteProvider`: Vietmap (xe), Valhalla (đi bộ), ước lượng, giả; `route_cache`; chặng liên tỉnh | Có | **Giữ** |
| Danh tính | Firebase Admin 9.2.0: kiểm ID token `password`, `google.com` (phương án A) và `custom` cho tài khoản số điện thoại; `sessions_valid_after`; bảng `revoked_token`; thư xác minh, đặt lại qua REST của Firebase (`X-Firebase-Locale: vi`). Chưa có `displayName` | Có | **Giữ** phương án A (4.4, Sang chốt 23/12); giữ phần gửi thư, emulator, `sessions_valid_after`; `PasswordChecker`, `sign_in_attempt`, custom token chỉ cho số điện thoại. `displayName`: ảnh chụp ở 24ed059; staging nay đã nhận qua `POST /account/me` (PR #56 `account.md` §2.0). Bản v0.3 định đổi email, Google sang A' |
| Tài khoản số điện thoại | `POST /account/phone-registrations`, `/sessions`, `/phone-password-resets`, `PUT/DELETE /account/me/contact-email` (TASK-044, 045); chỉ số +84, khoá theo HMAC | Có, test xanh | **Giữ**, app nối ở TASK-173 đến 175 (Sang chốt 30/12/2026) |
| Xoá tài khoản | `DELETE /account/me`, `deletion_log`, dọn định kỳ | Có | **Giữ**, thêm bước cho module mới |
| Đồng thời | `version` ở `trip` và `itinerary`; PUT cả danh sách hoạt động + PATCH một hoạt động | Có cho một người dùng | **Giữ** `version` cả lịch; thêm quyền thành viên (4.5) |
| Quyền | `trip.account_id`, mọi truy vấn lọc theo chủ | Có cho một người dùng | **Đổi** sang vai trò thành viên |
| Eval | EVAL-02/03/04 tất định trong CI; EVAL-01 20 chuyến người chấm | Có | **Giữ**, thêm eval cho trợ lý, quét hoá đơn |
| Dev | Compose: PostGIS, pgAdmin, Mailpit, Firebase Auth Emulator | Có | **Giữ** |
| Triển khai | Dockerfile nhiều bước chạy không root, Railway staging (dự án `travel-staging`, Singapore, **gói Trial**, một replica), `/healthz`, Postman; chưa có prod, chưa sao lưu; không có workflow deploy trong CI | Có | **Giữ**; prod và sao lưu ở Mục 9 |
| Cấu hình | Một `application.yaml`; `prod`, `staging` chỉ có trong chốt chặn của mã (`IdentityConfig`) | Chạy được | **Đổi**: tách theo môi trường (4.1) |
| Giới hạn tốc độ | Không có chung; chỉ có theo tính năng (`COMMON_RATE_LIMITED` cho thư, khoá đăng nhập số điện thoại, 450 lượt/ngày Vietmap) | Một phần | **Thêm** (4.1); các endpoint công khai chưa có chặn |
| Quan sát | Actuator chỉ mở `health`; log có `correlationId`; không Micrometer, không trace | Một phần | **Mở rộng** (Mục 9) |
| Phụ thuộc thừa | BOM Spring AI 1.1.0 được import nhưng không có artifact nào dùng; khối `spring.mail.*` và biến `MAIL_*` không có `JavaMailSender` đọc; `OPENAI_API_KEY` chỉ là chỗ giữ chỗ | — | Bỏ (dọn nhỏ) |
| Tài liệu | `docs/db/MIGRATIONS.md` chỉ liệt kê V1–V11, V15, V16; thiếu V12–V14, V17, V18 | Lỗi thời | **Đổi** (cập nhật) |
| Việc giao | TASK-013, 014 có spec, chưa thấy journal; không có TASK-043 | Chưa rõ | Hỏi Backend khi lập kế hoạch |

### 1.2 App `travel-connect`

Mới có khung `lib/core/design_system` và `lib/core/format` (8 tệp Dart, 8 tệp test); `pubspec.yaml` chưa có package ngoài
Flutter. Danh sách package đã duyệt ở ADR-E01 và rule 02: **Giữ** làm nền; phần thêm cho design mới ở Mục 3.

### 1.3 Khoảng cách giữa mã backend và design

Bản rà 17/12/2026 (`travel-backend` commit 24ed059). Cột "Cần" lấy từ module ở 4.2; chưa có contract thì ghi vào Mục 12 rủi ro 2.

| Nhóm design | Mã hiện có | Còn thiếu | Nhóm mức dựng (Mục 10) |
|---|---|---|---|
| Đăng ký, đăng nhập (RD-71) | Email, Google dùng Firebase trực tiếp, không có `displayName`; số điện thoại đã có endpoint | Không còn thiếu theo phương án A (Sang chốt 23/12): `displayName` qua `POST /account/me` đã có trên staging (PR #56 `account.md` §2.0); khoá sai mật khẩu do Firebase. Bản v0.3 ghi thiếu endpoint đăng ký email, đếm sai, Google lấy tên (hướng A') | 1 |
| Tạo chuyến, lên lịch AI (RD-01, 10, 61, 62) | `trip`, `planner`, `itinerary`, `routing`, `costing` | Hoạt động tự đặt, tối ưu (RD-65), chỉnh chuyến chung (RD-10) | 2 |
| Địa điểm, bản đồ (RD-02, 06, 66) | `place` có truy vấn `type`, `q`, phân trang | Lọc theo khung, nơi gần, ảnh, đánh giá, đã lưu, tour, sự kiện; nạp đủ 6 điểm đến lên staging (hiện chỉ Hà Nội) | 2 |
| Ảnh (mọi màn có ảnh) | Không có tải lên, không kho ảnh | `media` + Cloudinary (4.8) | 3 |
| Thông báo (RD-05) | Không có FCM, không có email giao dịch (chỉ thư xác minh của Firebase) | `notification`, `outbox`, FCM (4.9) | 3 |
| Đi cùng nhau (RD-13, 14) | Chỉ `trip.account_id` | `trip_member`, mời, mã, WebSocket (4.5, 4.10); `version` giữ ở cả lịch | 4 |
| Quản trị, kiểm duyệt (AD-01..10) | Không có vai trò, không có `/api/admin` | `admin`, `moderation`, nhật ký (Mục 5) | 5 |
| Cộng đồng, chat, tìm, trợ lý, chi tiêu | Không có | `social`, `chat`, `search`, `assistant`, `expense` (4.11) | 6 |
| Ngoại tuyến, xuất tệp, phim | Phía app là chính | Dịch vụ cho `since`, mã khoá chuyến tải về | 7 |

Cái đã đủ để app bắt đầu ngay (không cần chờ): đăng nhập qua token Firebase, hồ sơ du lịch, chuyến đi, lên lịch bằng AI có
phương án và lịch trình, bản đồ tuyến, chi phí ước tính, xoá tài khoản, trang pháp lý. Đây là nền cho các màn lõi của nhóm 1 và 2.

## Mục 2 — Bức tranh hệ thống

```mermaid
flowchart LR
  U[Người dùng] --> APP["App Android (Flutter)"]
  OP[Quản trị viên] --> ADM["Web quản trị (Next.js)"]
  E[Người mở link] --> WEB["Trang web của backend"]

  subgraph RW["Railway (staging, prod)"]
    API[travel-backend Spring Boot] --> PG[(PostGIS 16)]
    ADM -- "/api/admin/v1 qua mạng riêng" --> API
  end

  APP -- "REST /api/app/v1" --> API
  APP <-- "WebSocket /api/app/v1/ws (Thêm)" --> API
  WEB --- API

  API -- "ký upload, Admin API" --> CLD[(Cloudinary, Thêm)]
  APP -- "tải lên có ký, URL ký" --> CLD
  API --> GEM[Gemini]
  API --> RT["Vietmap · Valhalla"]
  API --> EXT["Thời tiết · dịch · kiểm ảnh · email (Thêm)"]
  API --> FCM[FCM, Thêm] --> APP
  API -- "Admin SDK, Identity Toolkit" --> FBA[Firebase Auth]
  APP -- "email, Google; custom token cho số điện thoại; ID token" --> FBA
  APP --> MBX[Mapbox hiển thị]
  APP --> CRA[Crashlytics]
```

App chỉ gọi backend; ngoại lệ là bản đồ hiển thị, phiên Firebase (đăng nhập email, Google trực tiếp; custom token cho số điện thoại), Crashlytics, tải ảnh qua URL ký [PRD Mục 0].

## Mục 3 — App Android

### 3.1 Giữ theo ADR-E01 và rule 02

Flutter stable ghim bằng FVM, minSdk 26, target 36, flavor `dev`/`staging`/`prod` · Riverpod · go_router · dio (interceptor
`Authorization`, `X-Correlation-Id`, `Accept-Language`, `Idempotency-Key`) · freezed + json_serializable · `flutter_secure_storage`,
`shared_preferences` · `google_sign_in` + `firebase_auth` (email, Google trực tiếp; custom token cho số điện thoại; rule 02 đã sửa theo 23/12) · `mapbox_maps_flutter` sau một seam ·
`firebase_crashlytics` · ARB locale `vi` · `flutter_test`, `mocktail`, `integration_test`, `flutter_lints`.

Cấu trúc `lib/core/` + `lib/features/<tên>/{presentation, state, domain, data}`, `StateView` 4 trạng thái (NFR-10).

### 3.2 Thêm cho design mới

Mỗi package thêm theo rule 00 §C: người quyết gật, ghim version, thêm dòng ở rule 02, nêu license và tình trạng bảo trì.

| Package | Để làm gì | Màn |
|---|---|---|
| `stomp_dart_client` | WebSocket STOMP, nối lại có lùi dần | 03, 05, 13, 22 |
| `firebase_messaging`, `flutter_local_notifications` | Push; nhắc 30 phút đặt trên máy | 05 |
| `drift` + `sqlcipher_flutter_libs` | Chuyến tải về, hàng đợi thao tác, mã hoá | 39 (FR-TK-13) |
| `connectivity_plus` | Biết mất mạng để xếp hàng | 39 |
| `geolocator` | Vị trí khi app mở, xin lúc bấm | 02, 50, 66 |
| `camera`, `image_picker` | Chụp, chọn ảnh | 11, 36, 50, 54 |
| `pdf`, `printing` | Xuất PDF dựng trên máy | 16 |
| `share_plus`, `url_launcher` | Chia sẻ link, mở trang nhà cung cấp | 06, 13, 14, 19 |
| Tự viết | Bộ lọc, khung ảnh (shader); bộ ghi DOCX; ghép phim nhìn lại bằng `MediaCodec` qua platform channel | 15, 16, 50 |

`ffmpeg_kit` đã ngừng bảo trì từ 2025 nên không dùng cho phim nhìn lại; spike trước khi hứa RD-15.

### 3.3 Ngoại tuyến

- "Tải về" ở RD-39 lưu chuyến, lịch trình, chặng, ảnh nhỏ vào drift kèm thời điểm tải.
- Sửa khi mất mạng vào hàng đợi kèm `version` của lịch và `Idempotency-Key`; có mạng thì gửi theo thứ tự; `409` thì không gửi
  đè: tải bản mới, dừng thao tác còn lại của chuyến, liệt kê thay đổi chưa gửi được ở RD-39h (PRD AC-TK-13.4, AC-LT-25.7).
- Chat, bài đăng không gửi khi mất mạng. Đăng xuất xoá CSDL trên máy (AC-TK-09.3).

## Mục 4 — Backend

### 4.1 Stack

| Lớp | Chọn | Nhãn |
|---|---|---|
| Ngôn ngữ, khung | Java 21, Spring Boot 3.5.6, Gradle | Giữ |
| CSDL | PostgreSQL 16 + PostGIS 3.4, Hibernate Spatial, Flyway chỉ tiến; thêm `unaccent`, `pg_trgm` | Giữ, Mở rộng |
| Truy cập dữ liệu | Spring Data JPA; `JdbcTemplate` cho truy vấn tay (đang dùng ở account) | Giữ |
| Bảo mật | Spring Security, `BearerTokenAuthenticationFilter`, Firebase Admin SDK | Giữ, Đổi luồng (4.4) |
| Realtime | `spring-boot-starter-websocket`, STOMP, broker trong tiến trình | Thêm |
| Kho ảnh | Cloudinary Java SDK, sau adapter `MediaStorage` | Thêm |
| Push | Firebase Admin SDK (đã có) gửi FCM | Thêm cách dùng, không thêm thư viện |
| Trang web | Thymeleaf | Thêm |
| Test | JUnit 5, Spring Boot Test, Testcontainers PostGIS, eval | Giữ |
| Cấu hình | `application.yaml` chung + `application-staging.yaml`, `application-prod.yaml` (chỉ ghi khác biệt); bí mật ở biến môi trường | Đổi |
| Giới hạn tốc độ | Bộ lọc theo IP và tài khoản cho endpoint công khai (`/account/sessions`, `/account/password-reset-requests`, đăng ký) và cho endpoint tốn tiền (tạo job AI đã có hạn mức riêng ở 4.6). Một replica nên giữ trong tiến trình; thư viện cần Sang gật (rule 00 §C) | Thêm |
| Quan sát | Micrometer có sẵn trong Actuator; mở thêm `metrics` và `prometheus` chỉ trên mạng riêng, thêm metric job, hết hạn mức AI, độ trễ Gemini, lượt Vietmap | Mở rộng |
| Gemini | Giữ gọi bằng `RestClient`; bỏ BOM Spring AI. Chỉ cân nhắc Spring AI nếu có nhà cung cấp thứ hai | Giữ, dọn |

### 4.2 Module

| Module | Nhãn | Sở hữu | Màn |
|---|---|---|---|
| `account` | Giữ, Mở rộng | Tài khoản, phiên, Google, thư, hồ sơ du lịch, cài đặt, thiết bị, xoá tài khoản | 39, 47, 70–74 |
| `trip` | Giữ, Mở rộng | + thành viên và vai trò, lời mời, mã, chia sẻ, ghi chú, kỷ niệm, ảnh bìa | 01, 10, 11, 13, 14, 31 |
| `itinerary` | Giữ, Đổi đồng thời | + quyền thành viên, nhật ký chuyến, bình chọn, hoạt động tự đặt; `version` giữ ở cả lịch | 18, 57, 58, 63 |
| `planner` | Giữ, Mở rộng | + tối ưu (RD-65), chỉnh chuyến được chia sẻ (RD-10) | 01, 10, 61, 62, 65 |
| `costing` | Giữ | Chi phí ước tính | 64 |
| `place` | Giữ, Mở rộng | + ảnh có nguồn, đánh giá, đã lưu, tour, sự kiện, đóng góp, lọc theo khung, nơi gần | 02, 06, 18, 19, 25, 42 |
| `routing` | Giữ | Tuyến, chặng, thứ tự điểm đến | 31, 56, 58, 66 |
| `integrations` | Giữ, Mở rộng | + thời tiết, dịch, kiểm ảnh, email | |
| `common` | Giữ | Lớp vỏ, lỗi, id, idempotency, bảo mật | |
| `ai` | Thêm (tách từ `integrations/ai`) | Cổng AI dùng chung, hạn mức theo ngày | mọi tính năng AI |
| `assistant` | Thêm | La Cà, ghi nhớ, @La Cà trong chat | 03, 28, 47 |
| `profile` | Thêm | Tên người dùng, ảnh đại diện, theo dõi, chặn | 08, 36, 47 |
| `social` | Thêm | Bài check-in, bảng tin, thích, bình luận, dịch bài | 09, 50, 60 |
| `chat` | Thêm | Trò chuyện nhóm và riêng | 03 |
| `expense` | Thêm | Khoản chi, chia tiền, quét hoá đơn | 22, 54 |
| `moderation` | Thêm | Báo cáo, gộp, ẩn, khoá tài khoản | 03, 08, 09, AD-02..04 |
| `notification` | Thêm | Hộp thông báo, token thiết bị, outbox, FCM | 05, 39 |
| `search` | Thêm | Tìm chung, tìm gần đây | 04 |
| `media` | Thêm | Tải lên qua URL ký, xử lý ảnh | mọi màn có ảnh |
| `realtime` | Thêm | WebSocket, kiểm quyền SUBSCRIBE | 03, 05, 13, 22 |
| `admin` | Thêm | Tài khoản quản trị, TOTP, nhật ký, hoàn tác | AD-01..10 |
| `web` | Thêm | Trang Thymeleaf | 13, 14, 74 |

Luật phụ thuộc giữ như rule 03 của backend: module chỉ ghi bảng của mình, đọc chéo qua service công khai, chỉ `integrations`
và `ai` gọi ra ngoài.

### 4.3 Quy ước API — Giữ

Giữ nguyên `_conventions.md` và mã hiện có: `/api/{app|web}/v1/{domain}/...`, `/healthz`, `{success, data, pagination}`, mã
`{DOMAIN}_{REASON}`, UUIDv7, `limit/offset`, `version` → `409`, `Idempotency-Key` 24 giờ, job `202` + hỏi trạng thái 2 giây.
Phân trang `limit/offset` dùng cho mọi danh sách, kể cả bảng tin và thông báo, như staging; bỏ đề xuất con trỏ của bản v0.3 (Sang
chốt 22/12; contract nháp README §1.5 ở PR #56). App lọc dòng trùng theo `id`. Riêng tin nhắn cần `before`, `since` theo thời
điểm, đặt khi làm chat.

Thêm, cần bump `_conventions.md` kèm CASC-E:
- Bề mặt `/api/admin/v1` (Mục 5).
- Đường WebSocket `/api/app/v1/ws`.

### 4.4 Danh tính — Giữ phương án A

Sang chốt 23/12/2026 theo staging (PRD v0.9 FR-TK-05, E-01): **giữ phương án A**, không đổi sang A'.

- Email và Google: app đăng nhập Firebase trực tiếp (tạo tài khoản, gửi thư xác minh qua SDK); backend nhận ID token có
  `sign_in_provider` là `password` hoặc `google.com` (`FirebaseIdentityProvider`).
- Lần đầu: app gọi `POST /account/me {consent{accepted, termsVersion}, displayName}` (`account-api.md` v1.2 §2.2, đã ký);
  chưa gọi mà dùng API thì nhận `403 ACCOUNT_NOT_REGISTERED`. Kiểm 18+ và `displayName` nằm ở đây.
- Sai mật khẩu email nhiều lần: Firebase tự khoá (`auth/too-many-requests`), mức do Firebase đặt; backend không đếm (PRD
  AC-TK-05.1, NFR-17).
- Số điện thoại (TASK-044): backend kiểm mật khẩu bằng `PasswordChecker`, đếm sai ở `sign_in_attempt` (khoá bằng HMAC của số),
  trả **custom token**; `mapSignInProvider` nhận `custom`. Giữ nguyên.
- Đăng xuất, khoá, xoá: giữ `sessions_valid_after`, `revoked_token`, thu hồi refresh token ở Firebase. Xác minh, đặt lại mật khẩu:
  giữ `FirebaseAccountEmailSender`. Dev: Firebase Auth Emulator trong Compose.
- Gộp tài khoản Google trùng email đã có mật khẩu: theo contract đã ký `account-api.md` v1.2 §2.2, §2.3 (Backend gỡ mật khẩu ở
  nhà cung cấp danh tính rồi thu hồi phiên mật khẩu, ADR-E06 sửa 18/12); PRD OQ-03 còn mở.
- Đăng nhập Google khi Firebase đang khoá đăng nhập bằng mật khẩu: còn mở ở PRD v0.9 OQ-05 (AC-TK-05.2 `[chờ xác nhận]`); Firebase quyết, kiểm trên staging rồi điền vào AC.

Bảng dưới là **đích A' của bản v0.3 (Sang chốt 16/12/2026), nay bỏ**; giữ làm vết:

| Việc | Cách làm | So với mã hiện có |
|---|---|---|
| Đăng ký email | App → backend `POST /account/registrations` (contract `account.md` v0.4-draft): kiểm 18+, tên hiển thị 1–50 ký tự (OQ-28), mật khẩu từ 8 ký tự; Admin SDK tạo user; lưu `consent` và `display_name`; trả `202` cùng một kết quả cho mọi email (BR-03) | Thêm endpoint; `consent` đã có (V2); cột `account.display_name` nullable ở V19 |
| Đăng nhập mật khẩu | App → backend: kiểm mật khẩu, đếm sai, khoá 15 phút sau 5 lần, trả custom token | Thêm endpoint; mở rộng `sign_in_attempt` và `PasswordChecker` (đang khoá theo số điện thoại) sang email |
| Google | App gửi Google ID token → backend áp quy tắc gộp OQ-23, lần đầu đồng ý 18+, **đọc `name` từ ID token làm `displayName`** (không có thì `null`, OQ-29), trả custom token | Thêm |
| Tên hiển thị | `Account.displayName` nullable trong phản hồi; không ghi log, không đưa vào ví dụ có dữ liệu thật | Thêm cột và field; chạm contract `account-api` (CR) |
| Mỗi request | Chỉ nhận token `sign_in_provider = custom`; từ chối token cấp trước `sessions_valid_after`, tài khoản khoá hoặc đã xoá | Đổi ánh xạ provider; `sessions_valid_after` đã có |
| Đăng xuất, khoá, xoá | Đặt `sessions_valid_after = now`, thu hồi refresh token ở Firebase, ngắt WebSocket | Giữ `sign-out`; `revoked_token` bỏ được khi A' chạy xong (v0.4 bỏ A' nên **giữ** `revoked_token`, xem phần Giữ ở trên) |
| Xác minh, đặt lại mật khẩu | Backend kiểm điều kiện rồi `sendOobCode`; Firebase gửi thư, trang hành động của Firebase (E06 sửa 09/12) | Giữ `FirebaseAccountEmailSender` |
| Dev | Firebase Auth Emulator trong Compose | Giữ |

Không cần CR `account-api` cho danh tính: contract đã ký v1.2 đã theo phương án A, contract nháp `account.md` cũng đã đổi theo
(PR #56). Việc còn lại: sửa ADR-E06 theo phương án A rồi đổi sang `Accepted` (PR repo spec, Mục 11).

### 4.5 Đồng thời và quyền — Đổi

- Giữ `version` của `trip`, `itinerary`, `PUT …/activities` cả lịch và `PATCH` một hoạt động (chỉ `isPinned`). Khác `version`
  của lịch là `409`, kể cả khi sửa hai hoạt động khác nhau; app tải lại, không ghi đè; hoàn tác là `PUT` lại bản trước (PRD
  NFR-13, AC-LT-25.7; Sang chốt 23/12, theo staging). Bản v0.3 định thêm `version` từng `activity`: bỏ.
- Thêm bảng `trip_member` (Chủ chuyến, Người sửa, Người xem) và một service kiểm quyền; thay lọc theo `trip.account_id` ở trip,
  itinerary, routing, planner. `trip.account_id` giữ làm Chủ chuyến.
- Mọi thay đổi trong chuyến chung ghi `trip_change_log` (NFR-14).

### 4.6 Job và AI — Giữ, Mở rộng

- **Planner giữ nguyên**: `plan_job`, `PlanJobRunner`, `PlanJobRecovery`, hạn 55 giây, thử lại 1 lần, `generation_run`.
- **Loại job mới** (tối ưu, chỉnh chuyến được chia sẻ, trợ lý, @La Cà, quét hoá đơn, dịch, kiểm ảnh, dọn tệp sau xoá tài khoản)
  dùng một bảng `background_job` (cột `kind`, `status`, `deadline_at`, `attempt`) chạy theo đúng mẫu runner và recovery của
  planner. Không chuyển `plan_job` vào bảng mới để khỏi đụng phần đang chạy.
- **Cổng AI**: tách `integrations/ai` thành module `ai`; `PlannerModel` giữ, thêm interface cho trả lời và đọc ảnh; cùng adapter
  Gemini; prompt có phiên bản như `prompts/`; mỗi việc có eval trước khi bật.
- **Hạn mức theo ngày** (FR-LT-39, AD-08): `ai_quota_usage (account, kind, ngày giờ Việt Nam)`, giữ lượt khi tạo job bằng khoá
  dòng, lỗi thì trả. Mặc định 5 lên lịch, 30 câu trợ lý, 10 lượt quét.
- **Báo "xong"**: app vẫn hỏi 2 giây (NFR-09); thêm sự kiện WebSocket `job.finished` khi người dùng đang ở màn khác.
- **Replica**: job chạy trong tiến trình nên giữ 1 replica như staging hiện nay. Khi cần 2 bản: lấy việc bằng
  `FOR UPDATE SKIP LOCKED` và relay WebSocket qua Redis (E02 Revisit).

### 4.7 Địa điểm, bản đồ, tuyến — Giữ

- Kho địa điểm theo E04 (OSM + nhập tay có nguồn), nạp bằng lệnh `load`. Việc còn lại: nạp đủ 6 điểm đến lên staging (B-05).
- Thêm lọc theo khung bản đồ và nơi gần (`ST_MakeEnvelope`, `ST_DWithin`, index GiST) cho RD-02, RD-66.
- Tuyến giữ theo E05 sửa 09/12: xe máy, taxi, ô tô gọi Vietmap Route v4 (giới hạn 450 lượt/ngày trong cấu hình); đi bộ Valhalla
  hoặc ước lượng; `route_cache`. Mapbox chỉ hiển thị trên app.
- Vị trí người dùng (RD-02, 50, 66) cần ADR sửa E05: chỉ khi app mở, xin lúc bấm, không lưu, không log.

### 4.8 Ảnh và tệp — Thêm

Kho ảnh là **Cloudinary** (Sang chốt 16/12/2026). Cloudinary gộp lưu trữ, đổi cỡ và phát ảnh, nên backend không tự xử lý ảnh.

1. **Tải lên có ký:** app xin `POST /media/uploads` (loại, ≤ 10 MB) → backend trả chữ ký upload (tham số khoá cứng: thư mục theo
   tài khoản, `type=authenticated`, giới hạn định dạng và dung lượng, incoming transformation giảm cỡ) → app tải thẳng lên
   Cloudinary → app gọi `POST /media/uploads/{id}/complete`, backend kiểm lại bằng Admin API rồi mới gắn ảnh vào bài, chuyến.
   `api_secret` chỉ nằm ở backend.
2. **Bỏ GPS (NFR-03):** lưu bản đã qua incoming transformation và chỉ phát bản biến đổi; cần kiểm bản gốc có còn giữ EXIF không,
   nếu còn thì không giữ bản gốc.
3. **Kiểm nội dung ảnh công khai (AC-NN-87.3):** add-on kiểm duyệt của Cloudinary (ứng viên Amazon Rekognition AI Moderation),
   kết quả về webhook; ảnh chưa qua thì bài chưa đăng, không đạt báo "Ảnh này không phù hợp quy tắc cộng đồng". Thay cho Google
   Cloud Vision ở bản trước.
4. **Phát ảnh:** chỉ qua URL có ký (`authenticated`), backend sinh URL khi trả dữ liệu. Nội dung bị ẩn hoặc chủ bị khoá thì backend
   thôi sinh URL và đổi ảnh sang loại `private` để URL đã phát ra cũng hết dùng được.
5. **Xoá:** xoá tài khoản, xoá bài, xoá ảnh gọi Admin API xoá cả bản gốc và bản biến đổi, chạy bằng `background_job` sau commit.

Adapter `MediaStorage` (thật: Cloudinary Java SDK; giả: lưu trong bộ nhớ) theo ADR-E07. Mã nghiệp vụ không gọi thẳng SDK.

**Cần kiểm trước khi chốt ADR kho ảnh** (theo tài liệu Cloudinary, chưa thử):
- URL ký thường **không tự hết hạn**; URL có hạn (token-based authentication) có thể nằm ở gói trả phí cao. Nếu không có, bước 4
  dựa vào đổi sang `private` khi ẩn, và URL ký coi như còn dùng được tới lúc đó.
- Gói và hạn mức (dung lượng, băng thông, số lượt kiểm duyệt) đủ cho dự kiến tải.
- Vùng lưu dữ liệu và cách khai trong Data safety, chính sách riêng tư (Luật 91/2025).

### 4.9 Thông báo — Thêm

- `outbox` ghi cùng giao dịch, bộ gửi lấy theo lô, thử lại lùi dần, chống trùng.
- Kênh: hộp thông báo trong app, FCM theo loại người dùng bật, email (lời mời người chưa có tài khoản, thư mở khoá, mã xoá
  tài khoản trên web).
- Nhắc 30 phút: app đặt thông báo cục bộ; backend đẩy khi người khác đổi lịch.

### 4.10 Realtime — Thêm

| Destination | Dùng cho |
|---|---|
| `/topic/trips/{tripId}` | Lịch trình, thành viên, bình chọn, chi tiêu |
| `/topic/conversations/{conversationId}` | Tin mới, thu hồi, thả tim |
| `/user/queue/events` | Thông báo, job xong, bị khoá |

Vỏ sự kiện `eventId, version, type, occurredAt, actorId, payload`. Sự kiện chỉ báo có thay đổi; app tải lại qua REST theo
`since` (AC-NN-89.2). Kiểm quyền lúc SUBSCRIBE và lúc gửi; người bị chặn không nhận tin của nhau. Railway hỗ trợ WebSocket trên
tên miền công khai.

### 4.11 Cộng đồng, kiểm duyệt, tìm kiếm — Thêm

- Bảng tin: truy vấn SQL theo thời gian, người theo dõi; "Dành cho bạn" bản đầu xếp theo độ mới và tương tác.
- Chặn lọc ở mọi truy vấn của social, chat, search, profile qua một hàm dùng chung.
- Báo cáo gộp theo đối tượng; ẩn có hiệu lực ngay; khoá tài khoản thu hồi phiên (4.4) và ẩn nội dung.
- Tìm: bảng `search_document` + `unaccent` + `pg_trgm`, cập nhật bằng sự kiện sau commit.
- Dịch bài (E-11): qua backend, cache theo bài.

### 4.12 Xoá tài khoản — Giữ, Mở rộng

Giữ `DELETE /account/me`, `deletion_log`, dọn định kỳ. Mỗi module mới thêm bước xoá và test. Ngoại lệ cascade: chuyến nhóm (chờ
chốt chuyển quyền hay xoá), tin nhắn và phần chia tiền (`SET NULL`), nhật ký quản trị (không khoá ngoại). Tệp trong kho xoá bằng
job sau commit.

## Mục 5 — Web quản trị — Thêm

| Mục | Chọn |
|---|---|
| Khung | Next.js (App Router) + React + TypeScript; TanStack Table; React Hook Form + Zod |
| Mô hình | BFF: Server Components và Route Handlers gọi backend; trình duyệt không gọi backend |
| Triển khai | Một dịch vụ Railway riêng (`output: 'standalone'`), cùng dự án với backend |
| Mạng | Next.js gọi `/api/admin/v1` qua tên miền riêng tư của Railway kèm khoá dùng chung; backend trả `404` cho `/api/admin/**` đến từ tên miền công khai |
| Phiên | Cookie `HttpOnly`, `Secure`, `SameSite=Strict`; hết hạn sau 30 phút không thao tác |
| Giao diện | Token từ `spikes/design/design-system/tokens.css`, khổ 1440×900 |

- Tài khoản quản trị riêng (không qua Firebase): Argon2id, TOTP bắt buộc mỗi lần, khoá 15 phút sau 5 lần sai, mỗi mã dùng một
  lần; tạo, thu hồi bằng lệnh chạy trên máy chủ; một cấp quyền (OQ-26).
- Nhật ký chỉ ghi thêm, cùng giao dịch với thao tác, có trước và sau (FR-QT-86, NFR-14); giữ 1 năm (OQ-10), phân vùng theo tháng.
- Hoàn tác 5 giây: ghi dòng mới có `reverts_id`; việc kèm theo vào outbox với `available_at = now() + 5 giây`.
- Sự kiện 5 kiểu lịch kể cả âm lịch (AD-07): lưu luật lặp, job hằng ngày sinh các lần diễn ra.

## Mục 6 — Trang web của backend — Thêm

Thymeleaf dưới `/api/web/v1` (hằng đã khai trong `ApiPaths`): xoá tài khoản không cần app, 2 bước (RD-74, NFR-05); trang chờ
link mời và link chia sẻ chỉ có "Mở app" và "Tải từ Google Play" (OQ-23); chính sách, điều khoản. Xác minh email và đặt mật khẩu
dùng trang hành động của Firebase (E06 sửa 09/12).

## Mục 7 — Dịch vụ ngoài

| Việc | Dịch vụ | Nhãn |
|---|---|---|
| Danh tính | Firebase Authentication | Giữ, Đổi luồng |
| AI lên lịch | Gemini (`gemini-3.5-flash-lite`) | Giữ |
| AI trả lời, đọc ảnh | Gemini qua cùng cổng; đổi khi eval kém | Thêm |
| Tuyến | Vietmap Route v4, Valhalla | Giữ |
| Bản đồ hiển thị | Mapbox (app) | Giữ |
| Báo lỗi | Crashlytics | Giữ |
| Push | FCM | Thêm |
| Kho ảnh, đổi cỡ, phát ảnh | Cloudinary | Thêm |
| Kiểm ảnh | Add-on kiểm duyệt của Cloudinary | Thêm |
| Lưu bản sao lưu CSDL | Firebase Storage, bucket riêng (Mục 9) | Thêm |
| Dịch | Google Cloud Translation | Thêm |
| Thời tiết theo giờ | Chờ OQ-15; gói miễn phí của Open-Meteo chỉ cho phi thương mại | Thêm |
| Email ngoài luồng Firebase | Dịch vụ thư giao dịch (OQ-14); dev dùng Mailpit | Thêm |
| Tỷ giá | Chờ OQ-09 | Thêm |

Mỗi dịch vụ có adapter giả (ADR-E07); prod không khởi động nếu còn adapter giả (đã có cho identity, places, ai).

## Mục 8 — Dữ liệu

Giữ 18 migration hiện có ở 24ed059 (V1–V18); bảng mới đi tiếp theo thứ tự dựng ở Mục 10. `account.display_name` đã thêm sau
24ed059: staging nhận `displayName` ở `POST /account/me` (PR #56 `account.md` §2.0); số migration chưa đối chiếu lại.

| Module | Bảng hiện có | Bảng thêm |
|---|---|---|
| account | `account` (có `phone_number`, `contact_email`), `consent`, `travel_profile`, `revoked_token`, `deletion_log`, `sign_in_attempt` | `account_settings`, `device` (`account.display_name` đã có trên staging; khoá sai mật khẩu email do Firebase, không mở rộng `sign_in_attempt`) |
| trip | `trip` | `trip_member`, `trip_invite`, `trip_join_code`, `trip_share`, `trip_note`, `memory` |
| itinerary | `itinerary` và bảng con, chặng liên tỉnh | `trip_change_log`, `poll`, `poll_vote` |
| planner | `plan_job`, `plan_option`, báo phương án, `generation_run` | — |
| place, routing | `place` và bảng con, `route_cache` | `place_photo`, `place_review`, `saved_item`, `tour`, `event`, `event_rule`, `event_occurrence`, `place_contribution` |
| ai | — | `background_job`, `ai_quota_config`, `ai_quota_usage` |
| cộng đồng | — | `profile`, `follow`, `block`, `post`, `post_media`, `comment`, `post_like`, `conversation`, `message`, `report`, `report_group`, `content_hidden` |
| khác | `idempotency_key` | `expense`, `expense_share`, `settlement`, `notification`, `outbox`, `search_document`, `media_object`, `admin_account`, `admin_audit_log` |

## Mục 9 — Triển khai và vận hành

- **Staging: giữ Railway** (backend từ `Dockerfile` + `postgis/postgis:16-3.4` có volume, một replica, health check `/healthz`,
  deploy tự động từ `main`). Thêm dịch vụ web quản trị trong cùng dự án.
- **Prod: Railway** (Sang chốt 16/12/2026). Một môi trường `production` trong dự án Railway, cùng ba dịch vụ như staging
  (backend từ `Dockerfile`, PostGIS có volume, web quản trị); deploy từ tag thay vì tự động từ `main`, có duyệt tay (ADR-E10).
  Biến môi trường, Firebase project, tài khoản Cloudinary tách riêng staging và prod. Prod không khởi động nếu còn adapter giả.
- **Sao lưu**: giữ E02 D7 — `pg_dump` hằng ngày, giữ 7 bản, lưu ngoài Railway, trên **Firebase Storage** (Sang chốt 16/12/2026):
  - Bucket riêng chỉ cho sao lưu, mỗi môi trường một bucket; nên đặt ở một Firebase project riêng để mất quyền project chính không
    mất luôn bản sao lưu.
  - Backend đẩy lên bằng Firebase Admin SDK đã có, không thêm thư viện. Security rules chặn mọi truy cập từ app; chỉ service
    account của backend được ghi.
  - Mã hoá bản dump trước khi đẩy; khoá mã hoá để ở biến môi trường Railway, không để trên Firebase.
  - Giữ 7 bản bằng lifecycle rule của bucket (xoá bản quá 8 ngày), không tự viết job dọn.
  - Khôi phục thử ít nhất mỗi quý, kèm chạy lại danh sách xoá từ `deletion_log` (E02 D7).
  - Cần kiểm: tạo bucket Storage có thể bắt buộc gói Blaze.
  - Không đặt bản dump trên Cloudinary (không dành cho dữ liệu này).
- **Gói Railway**: staging đang ở gói **Trial**; prod không đặt trên gói này. Chốt gói trả phí, hạn mức bộ nhớ và CPU trước khi
  mở prod (suy luận, chưa đo; kiểm trên Railway).
- **Cấu hình theo môi trường**: thêm `application-staging.yaml`, `application-prod.yaml`; prod từ chối adapter giả của mọi cổng
  (chốt chặn hiện chỉ có ở identity, mở rộng cho places, ai, routes); `docs/deploy/` thêm trang `prod-railway.md`.
- **Tài liệu**: cập nhật `docs/db/MIGRATIONS.md` (thiếu V12–V14, V17, V18) cùng PR với V19.
- **Theo dõi**: giữ E09 (log JSON có `correlationId`, Crashlytics, `/healthz`); thêm metric job và tỉ lệ hết lượt AI qua Actuator
  (hiện chỉ mở `health`); `metrics` và `prometheus` chỉ trên mạng riêng.
- **CI**: giữ GitHub Actions build + test mọi PR; thêm CI cho web quản trị (lint, test, build).
- **Dev**: giữ Compose; ảnh dùng adapter giả, hoặc tài khoản Cloudinary riêng cho dev khi cần thử thật.

## Mục 10 — Thứ tự dựng

0. **Việc nền, làm trước khi thêm module** (một PR nhỏ mỗi việc): cấu hình theo môi trường, cập nhật `MIGRATIONS.md`, bỏ BOM
   Spring AI và khối `spring.mail`, giới hạn tốc độ cho endpoint công khai, chạy lại EVAL-01 với prompt v9.
1. Danh tính giữ phương án A (4.4), `displayName` qua `POST /account/me` đã có trên staging (PR #56 `account.md` §2.0, chạy thử trả `201`). Nạp đủ 6 điểm đến lên staging.
2. Mở rộng lõi Must: hoạt động tự đặt, lọc theo khung bản đồ, ảnh địa điểm; app các màn lõi.
3. Nền mới: `media` + Cloudinary, `ai` (cổng + hạn mức), `background_job`, `outbox` + FCM.
4. Thành viên: `trip_member`, quyền theo vai trò, nhật ký chuyến, WebSocket, bình chọn.
5. Web quản trị + moderation, trước khi mở nội dung người dùng tạo (chính sách UGC của Google Play).
6. Cộng đồng, chat, tìm, trợ lý, chi tiêu, quét hoá đơn.
7. Ngoại tuyến, trên đường đi, xuất tệp, phim nhìn lại.

## Mục 11 — ADR

| ADR | Trạng thái | Việc |
|---|---|---|
| E01 app stack | Accepted | Thêm package ở 3.2 theo rule 00 §C; ADR-AP ngoại tuyến (drift + SQLCipher) |
| E02 backend | Accepted, sửa 03/12 | Sửa: WebSocket, `background_job`, prod trên Railway (thay VPS ở D4), bản `pg_dump` lưu trên Firebase Storage (D7) |
| E03 AI | Accepted (Gemini) | Mở rộng cổng AI cho trợ lý, đọc ảnh, hạn mức |
| E04 dữ liệu địa điểm | Accepted | Giữ |
| E05 bản đồ, tuyến | Accepted, sửa 08 và 09/12 | ADR thay D1: vị trí khi dùng |
| E06 danh tính | **Proposed** | Sửa ADR theo phương án A như staging (Sang chốt 23/12) rồi Accepted; PR repo spec |
| E07 mock-first | Proposed | Đang áp trong mã; đổi sang Accepted |
| E08, E10 | Accepted | Giữ |
| E09 quan sát | Accepted | Giữ, thêm metric |
| Mới | — | ADR web quản trị và bề mặt `admin`; ADR kho ảnh và kiểm ảnh; ADR quyền thành viên |

## Mục 12 — Rủi ro và câu hỏi mở

**Rủi ro:**
1. Giữ phương án A thì Backend không thấy lần sai mật khẩu email; mức khoá do Firebase đặt, lệch AC-TK-05.1 bản cũ (Sang chấp
   nhận 23/12). Rủi ro đổi A → A' của bản v0.3 không còn.
2. Khoảng 20 nhóm contract chưa viết (TINH-NANG.md Tổng hợp mục 2); code trước contract thì phải làm lại.
3. Một replica: job và WebSocket nằm trong tiến trình; vượt tải thì phải làm 4.6 mục Replica.
4. Vietmap giới hạn 450 lượt/ngày trong cấu hình; thêm tối ưu lịch và trên đường đi sẽ gọi nhiều hơn.
5. Phim nhìn lại trên máy: cần spike.
6. Chưa có giới hạn tốc độ chung: `/account/sessions`, `/account/password-reset-requests` mở công khai, chỉ có khoá theo tính
   năng; mở rộng prod mà không thêm thì dễ bị dò mật khẩu và gọi tốn thư.
7. Staging chạy gói Railway Trial, không sao lưu; dữ liệu staging hiện mất được, prod thì không.
8. Prompt v9 đang chạy mà EVAL-01 chính thức mới chạy trên v6.

**Câu hỏi mở cho Sang:**
1. Gói Cloudinary: có cần URL ký có hạn (4.8) không, và vùng lưu dữ liệu nào?
2. Chuyến nhóm khi Chủ chuyến xoá tài khoản: chuyển quyền hay xoá?
3. ✅ Sang chốt 30/12/2026: đường (b), xem F-91, F-92. **Tài khoản số điện thoại** (TASK-044, 045: đăng ký bằng OTP, đăng nhập số + mật khẩu, email liên hệ) đã có trong backend,
   test xanh, nhưng prototype RD, PRD v0.8 và contract `account.md` không có. Ba đường: (a) giữ mã, không dùng ở app, ghi "ngoài
   phạm vi" trong PRD; (b) thêm vào PRD và design bằng CR; (c) gỡ khỏi backend. Đề xuất (a) vì không tốn công, không mở thêm
   bề mặt; nhưng bề mặt công khai vẫn mở (`/account/sessions`), cần giới hạn tốc độ (rủi ro 6).
4. Các câu hỏi phạm vi ở TINH-NANG.md (điểm đến cả nước, chat giữa người dùng, mẫu visa…) vẫn mở.

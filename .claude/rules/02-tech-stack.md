# Tech Stack Rules — afp-app (Android)

> ADR-E01, E05, E09, E10 `Accepted` (Sang 26/10/2026) · ADR-E06 (đăng nhập Google) `Accepted` (Sang 23/12/2026, phương án A; travel-spec PR #126). Phạm vi theo `docs/rd-spec/` (17/12/2026); chữ GĐ1/GĐ2 bên dưới chỉ là lịch sử.
> **Bảng dependency đã duyệt và hạng mục chờ ADR-AP: `docs/tech-stack-deps.md`** — đọc trước khi thêm hoặc ghim package (hard rule #5). Mobile TL sở hữu cả hai file.
> Phiên bản Flutter và từng plugin ghim khi scaffold, cùng PR với task `foundation`; ADR-E01 giao Mobile TL ghim, không đoán số. Spike có nhãn đặt ở `spikes/`, không merge.

## Nền tảng
- Hướng: **Flutter** (ADR-E01) · chỉ phát hành Android; iOS ngoài phạm vi (PRD Mục 1), thêm iOS cần CR L1
- Ngôn ngữ + SDK: **Dart 3.x** · Flutter kênh **stable**, ghim cho cả team và CI bằng **FVM** (`.fvmrc`): `<ghim khi scaffold>`
- minSdk: **26** (Android 8.0) · **targetSdk / compileSdk: 36** (Android 16) — mức Play dự kiến áp cho app mới từ 31/08/2026. Mobile TL kiểm lại trên Play Console trước khi mở closed testing và trước khi nộp xin production (cả hai ở GĐ3; AC-F37.7 dời PRD-GD3), rồi ghim
- Đóng gói: **AAB** (`flutter build appbundle --release --obfuscate --split-debug-info`) · R8 cho phần Android · ký bằng **Play App Signing** (ADR-E10) · flavor `dev` / `staging` / `prod` bằng `--flavor` + `--dart-define`
- Giao diện: Material 3 · chuỗi hiển thị tiếng Việt qua `flutter_localizations` + tệp ARB, một locale `vi` (NFR-GD1-09; rule 03 luật 5)

## Kiến trúc
- State + DI: **Riverpod** (`flutter_riverpod`) · lớp presentation → state → domain → data (rule 03). Repository giả và thật đổi bằng override provider (ADR-E07)
- Routing: **`go_router`**. **Không** dùng App Links: liên kết trong email, link mời và link chia sẻ mở trang web chờ của Backend, có nút Mở app và Tải từ Google Play (PRD OQ-23). Nút Mở app của link chia sẻ chuyến mở app bằng đường dẫn riêng `travelconnect://s/{linkToken}` (TASK-195), app nhận ở `lib/core/links/incoming_link_source.dart`
- Gọi API: một client typed theo contract bằng **`dio`**; interceptor gắn `Authorization`, `X-Correlation-Id`, `Accept-Language`, `Idempotency-Key`; chuẩn hoá lỗi envelope. Model JSON sinh bằng `freezed` + `json_serializable`
- **Không gọi API trong widget/view** — qua repository → state
- Thao tác chạy lâu (tạo lịch trình): gửi → `202` + `jobId` → hỏi trạng thái định kỳ (2 giây một lần, ADR-E03 Decision 5). Thông báo đẩy FCM (F-77, F-90) đã duyệt (ADR-E12, ADR-AP-02, Sang chốt 28/12/2026), xem bảng dịch vụ bên dưới. Tin nhắn tức thì bằng WebSocket (F-89): ADR-AP-06, Sang duyệt 01/01/2027, TASK-199; qua `lib/core/realtime/`, `web_socket_channel` `3.0.3`. Mở lại chuyến đi đọc trạng thái job từ máy chủ (AC-F14.8)

## Lưu trữ và bảo mật
- Token chỉ ở kho bảo mật của hệ điều hành: `flutter_secure_storage` (Keystore-backed). **Cấm** lưu token ở preferences thường; `shared_preferences` chỉ cho cờ không nhạy cảm (vd đã xem hướng dẫn, F-GD1-35)
- Phiên đăng nhập theo ADR-E06; tắt sao lưu tự động cho vùng chứa phiên (`dataExtractionRules` trong `AndroidManifest.xml`)
- Lưu offline trên máy nằm trong phạm vi (F-13: tải trước chuyến, hàng đợi thao tác, bản lưu mã hoá, PRD AC-TK-13.5). Chọn kho lưu (vd `drift`) và cách mã hoá chờ ADR-AP; chưa có CSDL cục bộ cho tới khi duyệt. Nguồn chân lý ở máy chủ
- Không thu analytics (PRD NFR-07, AC-F37.5): mọi plugin/SDK thêm vào phải khai Data safety và qua bước soi merged manifest (ADR-E10)

## Dịch vụ phía app
| Dịch vụ | SDK (ghim) | Vì sao | ADR |
|---|---|---|---|
| Đăng nhập Google | `google_sign_in` + `firebase_auth` (email, Google đăng nhập Firebase trực tiếp rồi `POST /account/me`; custom token chỉ cho số điện thoại — Sang chốt 23/12/2026 theo staging, `docs/rd-spec/TECH-ARCHITECTURE.md` 4.4) — `<ghim khi scaffold>` | FL-01 | E01 · E06 `Accepted` |
| Bản đồ hiển thị | `vietmap_flutter_gl` `4.1.3` — khoá `public tile` qua `--dart-define=VIETMAP_TILE_KEY` | FL-17 | E05 |
| Crash | `firebase_crashlytics` — `<ghim khi scaffold>`; mỗi bản release tải **cả** mapping R8 **và** tệp symbol Dart | Vận hành; **phải khai Data safety** | E09 |
| Thông báo đẩy | `firebase_messaging` `17.2.0` — quyền thêm vào manifest gộp: `POST_NOTIFICATIONS` (xin khi người dùng bấm "Bật thông báo"), `WAKE_LOCK`, `com.google.android.c2dm.permission.RECEIVE` · `flutter_local_notifications` `22.3.3` hiện thông báo lúc app đang mở (TASK-152, CR-017), thêm quyền `VIBRATE` (quyền thường, không hỏi người dùng) và cần core library desugaring ở Gradle; `deviceId` giữ ở `flutter_secure_storage` `11.2.0`; **phải khai Data safety** (mã thiết bị chia sẻ với Google) trước track Play đầu tiên có bản này | F-77 | E12 · AP-02 |
| Analytics, quảng cáo | **Không dùng** | Không thu analytics | E01 |

## Test
- Unit + widget: `flutter_test` + `mocktail` · luồng chính: `integration_test`
- Lint: `flutter_lints`; `flutter analyze` không cảnh báo mới là điều kiện CI
- Coverage dòng: `flutter test --coverage` · tối thiểu **≥70% toàn hệ · ≥85% cho luồng tạo chuyến đi và xoá tài khoản** (DECISIONS 25/10), đo ở CI

## Dependency
- Danh sách duyệt, pin, license: `docs/tech-stack-deps.md`. Package ngoài danh sách: không thêm (hard rule #5).
- Chọn ảnh, chụp qua ứng dụng máy ảnh: `image_picker` + `flutter_image_compress` (ADR-AP-03, TASK-151), chỉ qua `lib/core/media/`; tải lên bằng `mediaUploadControllerProvider`. Chụp cần quyền `CAMERA` (TASK-177): gọi `hasCameraPermission()` trước, chưa có thì mở `showCameraPermissionSheet` rồi mới `pick(camera)`.
- Lưới ảnh trong app: `photo_manager` (ADR-AP-03 sửa 30/12/2026, TASK-178), chỉ import ở `lib/core/media/photo_library.dart`. Đọc `PhotoLibrary.access()` trước: chưa hỏi thì `showPhotosPermissionSheet`, bị từ chối thì `pick(gallery)`, được phép thì `showPhotoGridSheet`; ảnh chọn được đưa cho `uploadFile`. Bản có quyền ảnh chỉ lên Play sau khi khai lý do (B-40).
- Hạng mục cần package/kiến trúc mới (kho mã hoá, Word/video, camera trong app): chờ ADR-AP, xem cuối file đó.

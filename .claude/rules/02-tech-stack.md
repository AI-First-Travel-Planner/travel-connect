# Tech Stack Rules — afp-app (Android)

> ✅ **ADR-E01 (stack app), E05 (bản đồ), E09 (crash), E10 (build, ký) đã `Accepted` (Sang duyệt 26/10/2026)** — phần nền tảng, bản đồ, crash điền dưới đây. ⏳ Còn chờ ADR-E06 (đăng nhập Google, email) đang `Proposed` — chi tiết luồng đăng nhập chờ E06.
> 🔄 **17/12/2026: phạm vi theo `docs/rd-spec/` (FL v1.6, USERFLOW v1.1, PRD v0.8), không chia giai đoạn.** Chữ "GĐ1/GĐ2" còn lại ở dưới chỉ là lịch sử. Chỗ trái PRD đã sửa. Hạng mục cần package hoặc kiến trúc mới (thông báo đẩy, WebSocket, lưu offline mã hoá, dựng PDF/Word/video, camera, vị trí) ghi ở cuối file, **chưa duyệt**: hard rule #5 và #6 vẫn chặn tới khi có ADR-AP và gật từng package.
> Phiên bản Flutter và từng plugin: **ghim khi scaffold** (`<ghim khi scaffold>`), cùng PR với task `foundation`; ADR-E01 giao Mobile TL ghim, không đoán số. Package ngoài danh sách bên dưới: không thêm (hard rule #5). Spike có nhãn đặt ở `spikes/`, không merge.
> Mobile TL sở hữu file này. Điền ngay sau khi ADR `Accepted`, cùng PR với ADR.

## Nền tảng
- Hướng: **Flutter** (ADR-E01) · chỉ phát hành Android; iOS ngoài phạm vi (PRD Mục 1), thêm iOS cần CR L1
- Ngôn ngữ + SDK: **Dart 3.x** · Flutter kênh **stable**, ghim cho cả team và CI bằng **FVM** (`.fvmrc`): `<ghim khi scaffold>`
- minSdk: **26** (Android 8.0) · **targetSdk / compileSdk: 36** (Android 16) — mức Play dự kiến áp cho app mới từ 31/08/2026. Mobile TL kiểm lại trên Play Console trước khi mở closed testing và trước khi nộp xin production (cả hai ở GĐ3; AC-F37.7 dời PRD-GD3), rồi ghim
- Đóng gói: **AAB** (`flutter build appbundle --release --obfuscate --split-debug-info`) · R8 cho phần Android · ký bằng **Play App Signing** (ADR-E10) · flavor `dev` / `staging` / `prod` bằng `--flavor` + `--dart-define`
- Giao diện: Material 3 · chuỗi hiển thị tiếng Việt qua `flutter_localizations` + tệp ARB, một locale `vi` (NFR-GD1-09; rule 03 luật 5)

## Kiến trúc
- State + DI: **Riverpod** (`flutter_riverpod`) · lớp presentation → state → domain → data (rule 03). Repository giả và thật đổi bằng override provider (ADR-E07)
- Routing: **`go_router`**. **Không** dùng App Links: liên kết trong email, link mời và link chia sẻ mở trang web chờ của Backend, có nút Mở app và Tải từ Google Play (PRD OQ-23)
- Gọi API: một client typed theo contract bằng **`dio`**; interceptor gắn `Authorization`, `X-Correlation-Id`, `Accept-Language`, `Idempotency-Key`; chuẩn hoá lỗi envelope. Model JSON sinh bằng `freezed` + `json_serializable`
- **Không gọi API trong widget/view** — qua repository → state
- Thao tác chạy lâu (tạo lịch trình): gửi → `202` + `jobId` → hỏi trạng thái định kỳ (2 giây một lần, ADR-E03 Decision 5). Thông báo đẩy FCM (F-77, F-90) và đồng bộ tức thì bằng WebSocket (F-89) nằm trong phạm vi nhưng chờ ADR-AP; chưa dùng cho tới khi duyệt. Mở lại chuyến đi đọc trạng thái job từ máy chủ (AC-F14.8)

## Lưu trữ và bảo mật
- Token chỉ ở kho bảo mật của hệ điều hành: `flutter_secure_storage` (Keystore-backed). **Cấm** lưu token ở preferences thường; `shared_preferences` chỉ cho cờ không nhạy cảm (vd đã xem hướng dẫn, F-GD1-35)
- Phiên đăng nhập theo ADR-E06; tắt sao lưu tự động cho vùng chứa phiên (`dataExtractionRules` trong `AndroidManifest.xml`)
- Lưu offline trên máy nằm trong phạm vi (F-13: tải trước chuyến, hàng đợi thao tác, bản lưu mã hoá, PRD AC-TK-13.5). Chọn kho lưu (vd `drift`) và cách mã hoá chờ ADR-AP; chưa có CSDL cục bộ cho tới khi duyệt. Nguồn chân lý ở máy chủ
- Không thu analytics (PRD NFR-07, AC-F37.5): mọi plugin/SDK thêm vào phải khai Data safety và qua bước soi merged manifest (ADR-E10)

## Dịch vụ phía app
| Dịch vụ | SDK (ghim) | Vì sao | ADR |
|---|---|---|---|
| Đăng nhập Google | `google_sign_in` + `firebase_auth` (chỉ custom token) — `<ghim khi scaffold>` | FL-01 | E01 · ⏳ E06 `Proposed` |
| Bản đồ hiển thị | `mapbox_maps_flutter` — `<ghim khi scaffold>` | FL-17 | E05 |
| Crash | `firebase_crashlytics` — `<ghim khi scaffold>`; mỗi bản release tải **cả** mapping R8 **và** tệp symbol Dart | Vận hành; **phải khai Data safety** | E09 |
| Analytics, quảng cáo | **Không dùng** | Không thu analytics | E01 |

## Test
- Unit + widget: `flutter_test` + `mocktail` · luồng chính: `integration_test`
- Lint: `flutter_lints`; `flutter analyze` không cảnh báo mới là điều kiện CI
- Coverage dòng: `flutter test --coverage` · tối thiểu **≥70% toàn hệ · ≥85% cho luồng tạo chuyến đi và xoá tài khoản** (DECISIONS 25/10), đo ở CI

## Dependency đã duyệt
> Danh sách theo bảng Decision của ADR-E01 (Sang duyệt 26/10/2026). Pin và license: Mobile TL điền khi ghim lúc scaffold — chưa có pubspec nên chưa có số.

| Package | Pin | Vì sao (1 dòng) | License | Duyệt (ai · ngày) |
|---|---|---|---|---|
| Flutter SDK (stable) + FVM | `<ghim khi scaffold>` | Nền tảng app (ADR-E01) | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `flutter_localizations` + ARB | theo Flutter SDK 3.47.9 (ghim 20/12/2026) | Chuỗi tiếng Việt, locale `vi`; chữ Material (nút, hộp chọn ngày) cũng tiếng Việt | BSD-3-Clause (cùng Flutter SDK, LICENSE ở gốc SDK) | Sang · 26/10/2026 |
| `intl` | `0.20.3` (ghim 20/12/2026) | `flutter gen-l10n` sinh mã import `intl`; ghim đúng bản `flutter_localizations` của Flutter 3.47.9 đang giải. Bảo trì: nhóm Dart (dart.dev), phát hành đều | BSD-3-Clause (LICENSE trong pub cache) | Sang · 20/12/2026 (TASK-003, `00-authority` §C) |
| `go_router` | `<ghim khi scaffold>` | Điều hướng | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `flutter_riverpod` | `3.5.0` (ghim 20/12/2026) | State + DI. Bảo trì: nhóm Riverpod, phát hành đều | MIT (LICENSE trong pub cache) | Sang · 26/10/2026 |
| `dio` | `5.11.1` (ghim 20/12/2026) | Client HTTP typed, interceptor header. Bảo trì: cfug, phát hành đều | MIT (LICENSE trong pub cache) | Sang · 26/10/2026 |
| `freezed`, `json_serializable` (sinh mã bằng `build_runner`) | `freezed` `4.0.3` + `freezed_annotation` `3.1.0` · `json_serializable` `6.15.2` + `json_annotation` `4.12.0` · `build_runner` `2.17.2` (ghim 20/12/2026) | Model JSON bất biến theo contract. Bảo trì: freezed cùng tác giả Riverpod; json_serializable và build_runner do nhóm Dart duy trì, phát hành đều | freezed, freezed_annotation: MIT · json_annotation, json_serializable, build_runner: BSD-3-Clause (LICENSE trong pub cache) | Sang · 26/10/2026 |
| `shared_preferences` | `2.5.6` (ghim 22/12/2026) | Cờ không nhạy cảm: đã xem hướng dẫn, đã đăng nhập, tuỳ chọn Cài đặt (BUG-009); không lưu email, token. Bảo trì: nhóm Flutter (flutter/packages), phát hành đều | BSD-3-Clause (LICENSE trong pub cache) | Sang · 26/10/2026 |
| `flutter_secure_storage` | `<ghim khi scaffold>` | Dữ liệu nhạy cảm ở Keystore (NFR-ATP-03) | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `google_sign_in`, `firebase_auth` | `google_sign_in` `7.2.0` · `firebase_auth` `7.2.0` (ghim 20/12/2026) | Đăng nhập Google, custom token (ADR-E06 `Proposed`). Bảo trì: `firebase_auth` do nhóm FlutterFire, `google_sign_in` do nhóm Flutter, phát hành đều | BSD-3-Clause (LICENSE trong pub cache) | Sang · 26/10/2026 (ADR-E01) |
| `firebase_core` | `5.3.0` (ghim 20/12/2026) | Khởi tạo Firebase, bắt buộc cho `firebase_auth` và `firebase_crashlytics`. Bảo trì: nhóm FlutterFire, phát hành đều | BSD-3-Clause (LICENSE trong pub cache) | Sang · 20/12/2026 (`00-authority` §C) |
| Plugin Gradle `com.google.gms.google-services` | `4.6.0` (ghim 20/12/2026, `android/settings.gradle.kts`) | Nạp `google-services.json` cho `firebase_auth`, `firebase_crashlytics`; chỉ áp khi file có mặt. Bảo trì: Google, bản 4.6.0 phát hành 11/11/2026 | Apache-2.0 (POM trên Google Maven) | Sang · 20/12/2026 (`00-authority` §C) |
| `mapbox_maps_flutter` | `<ghim khi scaffold>` | Bản đồ hiển thị (ADR-E05) | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `firebase_crashlytics` | `6.2.0` (ghim 20/12/2026) | Crash (ADR-E09). Bảo trì: nhóm FlutterFire, phát hành đều | BSD-3-Clause (LICENSE trong pub cache) | Sang · 26/10/2026 |
| `web_socket_channel` | `<ghim khi scaffold>` | Kênh thời gian thực: chat, thông báo, tiến độ lập lịch (realtime.md, CQ-E22); do nhóm Dart duy trì | BSD-3 (theo nhà xuất bản, `<xác nhận khi ghim>`) | Sang · 17/12/2026 |
| `flutter_test`, `mocktail`, `integration_test`, `flutter_lints` (dev) | `mocktail` `1.0.5` (ghim 20/12/2026); các gói còn lại `<ghim khi scaffold>` | Test và lint. Bảo trì mocktail: felangel, ổn định | `mocktail` MIT (LICENSE trong pub cache); còn lại `<xác nhận khi ghim>` | Sang · 26/10/2026 |

## Hạng mục cần ADR-AP (phạm vi RD 17/12/2026) — chưa duyệt

> Chưa chọn package, chưa ghim, chưa kiểm license và tình trạng bảo trì. Theo `00-authority` §C: người quyết gật từng package, cùng lượt ghim version, thêm dòng vào bảng "Dependency đã duyệt" và nêu license, bảo trì. Phần đổi kiến trúc (#6) vẫn phải qua ADR.

| Hạng mục | Mã F · FR | Vì sao | Trạng thái |
|---|---|---|---|
| Thông báo đẩy FCM ở app | F-77, F-90 · FR-KP-77, FR-NN-90 | Nhắc 30 phút, lời mời, phương án AI xong, hai người cùng sửa | Chờ ADR-AP |
| WebSocket, tải bù theo `since` | F-89, F-72 · FR-NN-89, FR-KP-72 | Chat và thay đổi chuyến chung đồng bộ tức thì | Chờ ADR-AP |
| Kho lưu trên máy có mã hoá | F-13 · FR-TK-13 | Chuyến tải trước, hàng đợi thao tác lúc mất mạng | Chờ ADR-AP |
| Dựng PDF, Word, video trên máy | F-49, F-50, F-51 · FR-CD-49 → 51 | Xuất lịch, mẫu visa, nhìn lại chuyến; hộ chiếu không rời máy | Chờ ADR-AP |
| Camera, chọn ảnh, vị trí | F-52, F-57, F-62 · FR-CD-52, 57, FR-KP-62 | Check-in, quét hoá đơn, gợi ý nơi gần, gợi ý trễ giờ; xin quyền đúng lúc, không xin vị trí nền | Chờ ADR-AP |

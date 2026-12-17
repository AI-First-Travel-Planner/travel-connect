# Tech Stack Rules — afp-app (Android)

> ✅ **ADR-E01 (stack app), E05 (bản đồ), E09 (crash), E10 (build, ký) đã `Accepted` (Sang duyệt 26/10/2026)** — phần nền tảng, bản đồ, crash điền dưới đây. ⏳ Còn chờ ADR-E06 (đăng nhập Google, email) đang `Proposed` — chi tiết luồng đăng nhập chờ E06.
> Phiên bản Flutter và từng plugin: **ghim khi scaffold** (`<ghim khi scaffold>`), cùng PR với task `foundation`; ADR-E01 giao Mobile TL ghim, không đoán số. Package ngoài danh sách bên dưới: không thêm (hard rule #5). Spike có nhãn đặt ở `spikes/`, không merge.
> Mobile TL sở hữu file này. Điền ngay sau khi ADR `Accepted`, cùng PR với ADR.

## Nền tảng
- Hướng: **Flutter** (ADR-E01) · chỉ phát hành Android ở GĐ1; iOS ngoài phạm vi, thêm iOS cần CR L1
- Ngôn ngữ + SDK: **Dart 3.x** · Flutter kênh **stable**, ghim cho cả team và CI bằng **FVM** (`.fvmrc`): `<ghim khi scaffold>`
- minSdk: **26** (Android 8.0) · **targetSdk / compileSdk: 36** (Android 16) — mức Play dự kiến áp cho app mới từ 31/08/2026. Mobile TL kiểm lại trên Play Console trước khi mở closed testing và trước khi nộp xin production (cả hai ở GĐ3; AC-F37.7 dời PRD-GD3), rồi ghim
- Đóng gói: **AAB** (`flutter build appbundle --release --obfuscate --split-debug-info`) · R8 cho phần Android · ký bằng **Play App Signing** (ADR-E10) · flavor `dev` / `staging` / `prod` bằng `--flavor` + `--dart-define`
- Giao diện: Material 3 · chuỗi hiển thị tiếng Việt qua `flutter_localizations` + tệp ARB, một locale `vi` (NFR-GD1-09; rule 03 luật 5)

## Kiến trúc
- State + DI: **Riverpod** (`flutter_riverpod`) · lớp presentation → state → domain → data (rule 03). Repository giả và thật đổi bằng override provider (ADR-E07)
- Routing: **`go_router`**. GĐ1 **không** dùng App Links: liên kết trong email mở trang web của Backend
- Gọi API: một client typed theo contract bằng **`dio`**; interceptor gắn `Authorization`, `X-Correlation-Id`, `Accept-Language`, `Idempotency-Key`; chuẩn hoá lỗi envelope. Model JSON sinh bằng `freezed` + `json_serializable`
- **Không gọi API trong widget/view** — qua repository → state
- Thao tác chạy lâu (tạo lịch trình): gửi → `202` + `jobId` → hỏi trạng thái định kỳ (2 giây một lần, ADR-E03 Decision 5). GĐ1 không dùng thông báo đẩy (FL-29 là GĐ2). Mở lại chuyến đi đọc trạng thái job từ máy chủ (AC-F14.8)

## Lưu trữ và bảo mật
- Token chỉ ở kho bảo mật của hệ điều hành: `flutter_secure_storage` (Keystore-backed). **Cấm** lưu token ở preferences thường; `shared_preferences` chỉ cho cờ không nhạy cảm (vd đã xem hướng dẫn, F-GD1-35)
- Phiên đăng nhập theo ADR-E06; tắt sao lưu tự động cho vùng chứa phiên (`dataExtractionRules` trong `AndroidManifest.xml`)
- **Không** CSDL cục bộ ở GĐ1 (offline là FL-22, GĐ2 — khi đó ADR-AP bổ sung, vd `drift`). Cache lịch trình offline (GĐ2): mã hoá; nguồn chân lý ở máy chủ
- GĐ1 không thu analytics (AC-F37.5): mọi plugin/SDK thêm vào phải khai Data safety và qua bước soi merged manifest (ADR-E10)

## Dịch vụ phía app
| Dịch vụ | SDK (ghim) | Vì sao | ADR |
|---|---|---|---|
| Đăng nhập Google | `google_sign_in` + `firebase_auth` (chỉ custom token) — `<ghim khi scaffold>` | FL-01 | E01 · ⏳ E06 `Proposed` |
| Bản đồ hiển thị | `mapbox_maps_flutter` — `<ghim khi scaffold>` | FL-17 | E05 |
| Crash | `firebase_crashlytics` — `<ghim khi scaffold>`; mỗi bản release tải **cả** mapping R8 **và** tệp symbol Dart | Vận hành; **phải khai Data safety** | E09 |
| Analytics, quảng cáo | **Không dùng** | GĐ1 không thu analytics | E01 |

## Test
- Unit + widget: `flutter_test` + `mocktail` · luồng chính: `integration_test` · ảnh chụp máy thật cho mọi thay đổi UI (rule 08)
- Lint: `flutter_lints`; `flutter analyze` không cảnh báo mới là điều kiện CI
- Coverage dòng: `flutter test --coverage` · tối thiểu **≥70% toàn hệ · ≥85% cho luồng tạo chuyến đi và xoá tài khoản** (DECISIONS 25/10), đo ở CI

## Dependency đã duyệt
> Danh sách theo bảng Decision của ADR-E01 (Sang duyệt 26/10/2026). Pin và license: Mobile TL điền khi ghim lúc scaffold — chưa có pubspec nên chưa có số.

| Package | Pin | Vì sao (1 dòng) | License | Duyệt (ai · ngày) |
|---|---|---|---|---|
| Flutter SDK (stable) + FVM | `<ghim khi scaffold>` | Nền tảng app (ADR-E01) | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `flutter_localizations` + ARB | theo Flutter SDK | Chuỗi tiếng Việt, locale `vi` | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `go_router` | `<ghim khi scaffold>` | Điều hướng | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `flutter_riverpod` | `<ghim khi scaffold>` | State + DI | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `dio` | `<ghim khi scaffold>` | Client HTTP typed, interceptor header | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `freezed`, `json_serializable` (sinh mã bằng `build_runner`) | `<ghim khi scaffold>` | Model JSON bất biến theo contract | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `shared_preferences` | `<ghim khi scaffold>` | Cờ không nhạy cảm | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `flutter_secure_storage` | `<ghim khi scaffold>` | Dữ liệu nhạy cảm ở Keystore (NFR-ATP-03) | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `google_sign_in`, `firebase_auth` | `<ghim khi scaffold>` | Đăng nhập Google, custom token (ADR-E06 `Proposed`) | `<xác nhận khi ghim>` | Sang · 26/10/2026 (ADR-E01) |
| `mapbox_maps_flutter` | `<ghim khi scaffold>` | Bản đồ hiển thị (ADR-E05) | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `firebase_crashlytics` | `<ghim khi scaffold>` | Crash (ADR-E09) | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `web_socket_channel` | `<ghim khi scaffold>` | Kênh thời gian thực: chat, thông báo, tiến độ lập lịch (realtime.md, CQ-E22); do nhóm Dart duy trì | BSD-3 (theo nhà xuất bản, `<xác nhận khi ghim>`) | Sang · 17/12/2026 |
| `flutter_test`, `mocktail`, `integration_test`, `flutter_lints` (dev) | `<ghim khi scaffold>` | Test và lint | `<xác nhận khi ghim>` | Sang · 26/10/2026 |

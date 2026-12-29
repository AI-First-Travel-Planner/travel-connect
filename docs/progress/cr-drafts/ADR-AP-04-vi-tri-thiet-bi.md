# ADR-AP-04 · Lấy vị trí máy cho tab "nơi đang ở" ở Khám phá

> Trạng thái: **Accepted · Sang chốt 28/12/2026**. Phần RD-60 theo toạ độ (TASK-162) chỉ có hiệu lực sau khi CR-018 ký (contract `nearby`). Sửa 29/12 (Sang chốt): TASK-160 (seam, quyền gần đúng, RD-47) và TASK-161 (tab đầu theo chuyến đang đi, nút "Bật vị trí") làm trước vì không gọi route mới; bản có hai phiếu này chưa lên track production tới khi TASK-162 hoặc TASK-035 lên. Dòng quyết định ở `specs/afp-app/docs/specs/architecture.md` §6, sửa ADR-E10 kèm theo, travel-spec PR #188 (đã merge 28/12) và PR #203 (sửa 29/12, ghim `49d136d`).
> Nguồn: AC-KP-61.1, NFR-02, NFR-06, AC-TK-10.2, AC-TK-10.3 (`docs/rd-spec/PRD.md`) · `specs/afp-design/app/pages/rd-60-kham-pha.md` dòng 26, 32, 63, 88 · TASK-035 (RD-66, Sang duyệt 22/12) · ADR-E10 · `docs/tech-stack-deps.md` dòng 48 · BLOCKERS B-28, B-29.
> Backend đi kèm: `HANDOFF-backend-bang-tin-gan-ban.md`.

## Bối cảnh
- Tab đầu của RD-60 phải hiện bài trong 15 km, gần trước, và ghi tên nơi người dùng đang ở (AC-KP-61.1). Hiện tên tab là chuỗi cố định "Đà Nẵng" (`app_vi.arb:526` `exploreNearbyCity`) và tab không gọi máy chủ (`remote_feed_repository.dart:22-24`, `FeedTab.nearby` trả `UnsupportedFailure`).
- TASK-035 (RD-66 "Hôm nay", chưa làm) đã gật `geolocator` 14.2.0 với seam `lib/core/location/geolocator_location_service.dart`, quyền `ACCESS_FINE_LOCATION` + `ACCESS_COARSE_LOCATION`, chặn quyền nền. ADR này dùng lại đúng package và seam đó.
- ADR-E10 (bước kiểm manifest) đang cấm cả ba quyền vị trí; `android/app/src/main/AndroidManifest.xml:9-10` gỡ `FINE`, `COARSE` bằng `tools:node="remove"`.
- Đã có sẵn ở app: cờ `LaunchStore.locationOn`, `locationBackground` (`lib/app/launch_store.dart:24-25, 58-59`), nút "Ngừng dùng vị trí" ở Quyền riêng tư (`privacy_screen.dart:216-227`). Màn này còn công tắc "Báo trễ khi không mở ứng dụng" (`privacy_screen.dart:207-214`), trái AC-TK-10.3.
- Ràng buộc: chỉ xin quyền khi người dùng bấm vào tính năng cần nó, kèm giải thích (NFR-06). Không xin vị trí nền (AC-TK-10.3). Không log, không lưu vị trí ở app và máy chủ (NFR-02, `00-authority` §D).

## Quyết định
1. **Dùng chung `geolocator` `14.2.0` và một seam với TASK-035** (Sang chốt 28/12): `lib/core/location/geolocator_location_service.dart` là file duy nhất import package (rule 03 luật 4). Phiếu nào làm trước thì tạo seam, phiếu sau dùng lại. Không thêm `permission_handler`. MIT, Baseflow bảo trì, Flutter Favorite.
2. **RD-60 chỉ cần vị trí gần đúng**: đọc với độ chính xác thấp, đủ cho bán kính 15 km. Manifest: `ACCESS_COARSE_LOCATION` khi phiếu đầu tiên dùng vị trí lên (RD-60, hoặc TASK-035 nếu lên trước); `ACCESS_FINE_LOCATION` chỉ thêm khi TASK-035 lên (RD-66 giữ "Gần bạn" chính xác). Không bao giờ có `ACCESS_BACKGROUND_LOCATION` (gỡ bằng `tools:node="remove"` như TASK-035).
3. **Chỉ xin quyền khi bấm** (NFR-06; tab mở bằng vuốt ngang nên không tính là bấm):

| Tình trạng | Tab đầu |
|---|---|
| Đã có quyền, `locationOn` bật | Đọc vị trí một lần khi mở tab, gọi bảng tin `nearby` và tên nơi |
| Chưa có quyền, hoặc `locationOn` tắt | Không hỏi. Có chuyến đang đi ⇒ bảng tin theo thành phố của chuyến (mục 6); không có ⇒ trạng thái rỗng. Cả hai đều có nút "Bật vị trí"; bấm thì hiện lời giải thích rồi hộp quyền của hệ điều hành |
| Đã từ chối hẳn | Như dòng trên; sau lời giải thích, snackbar có nút "Mở Cài đặt", app không tự mở (Sang chốt 29/12: `check()` của plugin không báo được từ chối hẳn; TASK-161 §11 A7) |
| Lấy vị trí lỗi, tắt định vị | Như dòng "chưa có quyền" |

4. **Không giữ, không log vị trí trên máy**: toạ độ chỉ ở bộ nhớ trong lượt gọi; không ghi `shared_preferences`, tệp, log, breadcrumb hay báo cáo Crashlytics. Làm tròn còn 2 chữ số thập phân (khoảng 1,1 km) trước khi gửi. Nhật ký mạng gỡ lỗi ở dev, staging đã che `lat`, `lng` trong URL (`lib/core/debug_log/logger/debug_log_redactor.dart:44-45`); phiếu thêm test cho hai route mới.
5. **App không tự đổi toạ độ ra tên nơi** (không gọi dịch vụ geocoding ngoài, rule 09). Tên nơi do Backend trả (handoff mục 2).
6. **Không có vị trí** ⇒ theo thành phố của chuyến đang đi qua `GET /community/feed?tab=for_you&destinationId=…` (route có sẵn). Chọn điểm đến: chuyến đang đi bắt đầu sớm nhất; trong chuyến đó lấy điểm đến của ngày hôm nay theo lịch, không có thì điểm đến `order = 1`. Đây là đề xuất, phiếu chốt lại. Nhánh "thành phố đã chọn" của AC-KP-61.1 để sau: thiết kế đã có tấm "Đổi thành phố" RD-02j (`rd-02-ban-do-kham-pha.md:24, 50`) nhưng RD-02 chưa dựng.
7. **"Ngừng dùng vị trí" (AC-TK-10.2)** dùng lại cờ `LaunchStore.locationOn` có sẵn (mặc định `false`), không tạo cờ mới. `request()` của seam, khi hệ điều hành cấp quyền, tự đặt `locationOn = true` cho mọi màn gọi nó (RD-60, RD-66 TASK-035), để cờ không chặn RD-66; seam kiểm cờ này trước khi đọc vị trí; cờ tắt thì coi như chưa có quyền (mục 3). Nút "Cho phép vị trí" ở Quyền riêng tư (`privacy_screen.dart:231-240`) hiện chỉ bật cờ, không mở hộp quyền; phiếu nối nút này vào seam.
8. **Seam thêm tham số độ chính xác**: FR-T035-1 chỉ có `current()` độ chính xác cao; phiếu nào làm trước thì thêm tham số để RD-60 đọc mức thấp, RD-66 giữ mức cao.

## Phương án bỏ
| Phương án | Vì sao bỏ |
|---|---|
| Seam riêng `device_location.dart` cho RD-60 (bản nháp đầu) | Hai seam cho một package, trái rule 03 luật 4 và TASK-035 |
| Cả app chỉ `COARSE`, sửa TASK-035 | "Gần bạn", "nơi kế tiếp" ở RD-66 kém chính xác; phải sửa phiếu đã PASS (Sang chọn không làm, 28/12) |
| `location` `10.2.0` (MIT, Lyokone) | `geolocator` đã được gật ở TASK-035 |
| Tự viết platform channel gọi `LocationManager` | Thêm mã Kotlin phải tự bảo trì |

**Dự phòng (không phải phương án bỏ):** lọc theo thành phố bằng `destinationId` khi không có vị trí (mục 6).

## Hệ quả
- **ADR-E10**: sửa bước kiểm manifest, cho phép `ACCESS_COARSE_LOCATION` (phiếu đầu tiên dùng vị trí, RD-60 hoặc TASK-035) và `ACCESS_FINE_LOCATION` (TASK-035); vẫn fail nếu có `ACCESS_BACKGROUND_LOCATION`, `FOREGROUND_SERVICE_LOCATION` hoặc service `com.baseflow.geolocator.GeolocatorLocationService` của plugin (không phải lớp Dart cùng tên của seam). Cùng PR travel-spec #188.
- **File app phải sửa ở phiếu đầu tiên dùng vị trí (RD-60 hoặc TASK-035)**: `android/app/src/main/AndroidManifest.xml:10` bỏ dòng gỡ `ACCESS_COARSE_LOCATION`, thêm `<service android:name="com.baseflow.geolocator.GeolocatorLocationService" tools:node="remove" />` (Sang chốt 28/12); `scripts/ci/check-android.sh:14` thêm `ACCESS_COARSE_LOCATION` vào danh sách cho phép và fail nếu service trên còn trong manifest gộp; `test/android/vietmap_config_test.dart` (TC-49 của TASK-031) bỏ quyền vừa mở khỏi danh sách kiểm gỡ, căn cứ AC-25 sửa 28/12 của TASK-031 (travel-spec #199). TASK-035 làm tương tự với `ACCESS_FINE_LOCATION`.
- **Data safety**: "Vị trí gần đúng" (RD-60), thêm "Vị trí chính xác" khi TASK-035 lên · có thu · không chia sẻ (đúng cho RD-60; TASK-035 có thể đổi thành chia sẻ với bên cung cấp tuyến đường, `TASK-035.md:149`) · không bắt buộc (người dùng tự bật) · mục đích "Chức năng ứng dụng" · chỉ khi app đang mở · "xử lý tạm thời" vì Backend không lưu toạ độ (NFR-02, handoff mục 4). Sửa `RELEASE-GOOGLE-PLAY.md` cùng phiếu.
- **Manifest gộp**: `geolocator_android` kéo `play-services-location`, và có thể khai sẵn service `com.baseflow.geolocator.GeolocatorLocationService` kiểu `foregroundServiceType="location"` (chưa kiểm, máy chưa có pub cache). App luôn gỡ service này (dòng trên); phiếu soi manifest gộp bằng `bash scripts/ci/check-android.sh devDebug` để xác nhận.
- **Công tắc "Báo trễ khi không mở ứng dụng"** ở Quyền riêng tư trái AC-TK-10.3 (FEATURE-LIST: RD-47d phải gỡ). Có từ trước ADR này; phiếu RD-60 hoặc một việc sửa riêng gỡ nó, cùng `locationBackground`.
- **Phiếu triển khai cỡ L** (rule 11): seam (nếu TASK-035 chưa làm), luồng quyền mục 3, tab đầu đủ 4 trạng thái màn, dự phòng mục 6, gỡ chuỗi cố định `exploreNearbyCity`. Chữ trên màn (nút, câu rỗng, tên tab khi Backend không trả tên nơi) chốt ở phiếu theo rule 08 luật 1.
- Bản dev, staging trên giả lập cần đặt toạ độ giả (Extended controls → Location) khi test.

## Đã chốt (Sang, 28/12/2026)
1. "duyệt geolocator, lấy cả chuyến chia sẻ, hiện nút Bật vị trí": duyệt package, tab gồm cả chuyến chia sẻ, có nút "Bật vị trí" (mục 3). Thiết kế chưa vẽ nút này: chủ dự án chốt tại chỗ (rule 08 luật 1, `00-authority`).
2. Sau review PR #188, chọn "Chung seam, RD-60 gần đúng": một seam theo TASK-035; RD-60 đọc mức gần đúng; RD-66 giữ `FINE`; ADR-E10 mở `COARSE` ngay, `FINE` khi làm TASK-035.
3. Sau review lại: "gỡ service bằng tools:node remove": app gỡ `com.baseflow.geolocator.GeolocatorLocationService` bằng `tools:node="remove"`, CI fail nếu service còn trong manifest gộp.
4. Sau review lần ba: "sửa locationOn, phiếu gỡ service, tên service rồi push lại": `request()` của seam tự bật `locationOn` khi được cấp quyền; phiếu đầu tiên dùng vị trí (RD-60 hoặc TASK-035) gỡ service và sửa `check-android.sh`; ghi tên đầy đủ của service plugin.

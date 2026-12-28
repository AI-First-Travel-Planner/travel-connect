# ADR-AP-04 · Lấy vị trí máy cho tab "nơi đang ở" ở Khám phá

> Trạng thái: **Accepted · Sang chốt 28/12/2026**. Dòng package đã thêm vào `docs/tech-stack-deps.md` (hard rule #5, `00-authority` §C). Dòng quyết định ở `specs/afp-app/docs/specs/architecture.md` §6, travel-spec PR #188 (chờ merge).
> Nguồn: AC-KP-61.1, NFR-06, AC-TK-10.2, AC-TK-10.3 (`docs/rd-spec/PRD.md`) · `specs/afp-design/app/pages/rd-60-kham-pha.md` dòng 26, 63, 88 · `docs/tech-stack-deps.md` dòng 47 · BLOCKERS B-28, B-29.
> Backend đi kèm: `HANDOFF-backend-bang-tin-gan-ban.md`.

## Bối cảnh
- Tab đầu của RD-60 phải hiện bài trong 15 km, gần trước, và ghi tên nơi người dùng đang ở (AC-KP-61.1). Hiện tên tab là chuỗi cố định "Đà Nẵng" (`app_vi.arb` `exploreNearbyCity`) và tab không gọi máy chủ (`remote_feed_repository.dart`, `FeedTab.nearby` trả `UnsupportedFailure`).
- App chưa có package vị trí. Mục "Camera, chọn ảnh, vị trí" ở `tech-stack-deps.md` đang chờ ADR-AP.
- Ràng buộc: chỉ xin quyền khi người dùng chạm vào tính năng cần nó, kèm giải thích, từ chối thì phần khác vẫn chạy (NFR-06). Không xin vị trí nền (AC-TK-10.3). Có nút "Ngừng dùng vị trí" (AC-TK-10.2). Không log vị trí (`00-authority` §D).

## Quyết định
1. **Package `geolocator` `14.2.0`** (phát hành 07/12/2026; `geolocator_android` `5.3.1`, 16/12/2026). MIT. Bảo trì: Baseflow, Flutter Favorite, pub points 160/160. Chỉ import ở một file seam `lib/core/location/device_location.dart` (rule 03 luật 4). Dùng API xin quyền của chính `geolocator`, **không** thêm `permission_handler`.
2. **Chỉ quyền `ACCESS_COARSE_LOCATION`**. Không xin `ACCESS_FINE_LOCATION`, không xin `ACCESS_BACKGROUND_LOCATION`. Độ chính xác cỡ vài km là đủ cho bán kính 15 km và tên thành phố. Từ Android 12 người dùng vẫn có thể chọn "vị trí gần đúng", nên chọn này khớp cả hai trường hợp.
3. **Lấy một lần, lúc dùng**: chỉ đọc vị trí khi người dùng mở tab "nơi đang ở" và đã cho quyền; không theo dõi liên tục, không đọc lúc app chạy nền. Lần đầu mở tab thì hiện lời giải thích, người dùng bấm thì mới hiện hộp quyền của hệ điều hành.
4. **Không giữ vị trí trên máy**: toạ độ chỉ ở bộ nhớ, không ghi `shared_preferences`, không ghi tệp, không log, không gửi Crashlytics. Làm tròn còn 2 chữ số thập phân (khoảng 1,1 km) trước khi gửi Backend.
5. **App không tự đổi toạ độ ra tên nơi** (không gọi dịch vụ geocoding ngoài, rule 09). Tên nơi do Backend trả (handoff mục 2).
6. **Khi không có vị trí** (từ chối, tắt định vị, đã bấm "Ngừng dùng vị trí", hoặc lấy vị trí lỗi), theo AC-KP-61.1:
   1. Có chuyến đang đi ⇒ tab mang tên thành phố của chuyến đó, gọi `GET /community/feed?tab=for_you&destinationId=…` (route có sẵn, không cần Backend sửa).
   2. Không có ⇒ trạng thái rỗng có nút "Bật vị trí". "Thành phố đã chọn" trong AC chưa có màn chọn: ngoài phạm vi ADR này, cần vẽ trước (rule 08).
7. Cờ "Ngừng dùng vị trí" (AC-TK-10.2) là cờ không nhạy cảm, được lưu ở `shared_preferences` theo rule 02.

## Phương án bỏ
| Phương án | Vì sao bỏ |
|---|---|
| `location` `10.2.0` (MIT, Lyokone, 150/160) | Cũng dùng được; `geolocator` được dùng nhiều hơn, điểm pub đủ, cùng nhà bảo trì với các plugin Baseflow khác và có sẵn API xin quyền một lần |
| Tự viết platform channel gọi `LocationManager` | Thêm mã Kotlin phải tự bảo trì, cần test riêng; lợi duy nhất là bỏ được Play Services |
| Không dùng GPS, chỉ lọc theo thành phố (cách 1 đã nêu) | Không đạt "bài trong 15 km, gần trước". Giữ làm đường dự phòng (mục 6) |
| Xin thêm vị trí chính xác (`FINE`) | Không cần cho 15 km. Nếu sau này bản đồ khám phá RD-02 "gần bạn" (AC-KP-66.2) cần thì ghi ADR riêng |

## Hệ quả
- **Data safety**: khai "Vị trí gần đúng" · có thu · không chia sẻ cho bên thứ ba · mục đích "Chức năng của ứng dụng" · xử lý tạm thời nếu Backend cam kết không lưu toạ độ (handoff mục 4). Sửa `RELEASE-GOOGLE-PLAY.md` cùng phiếu.
- **Manifest**: thêm `ACCESS_COARSE_LOCATION`. `geolocator_android` dùng `play-services-location` (theo build.gradle của plugin; phải xác nhận khi ghim), nên cần soi merged manifest bằng `bash scripts/ci/check-android.sh devDebug` để xem plugin có kéo thêm quyền hoặc service nào không.
- **Phiếu triển khai cỡ L** (rule 11: thêm package, quyền máy, manifest, Data safety). Gồm: seam vị trí, lời giải thích và hộp quyền, tab đầu RD-60 có đủ 4 trạng thái màn, dự phòng ở mục 6, nút "Ngừng dùng vị trí" ở RD-47 nếu chưa có phiếu khác nhận.
- Gỡ chuỗi cố định `exploreNearbyCity = "Đà Nẵng"`, thay bằng tên Backend trả hoặc tên thành phố của chuyến đang đi.
- Bản dev và staging chạy trên giả lập cần đặt toạ độ giả (Extended controls → Location) khi test.

## Đã chốt (Sang, 28/12/2026)
Câu chốt nguyên văn: "duyệt geolocator, lấy cả chuyến chia sẻ, hiện nút Bật vị trí".
1. Duyệt `geolocator` `14.2.0`, chỉ xin `COARSE` (mục 1, 2).
2. Tab gồm cả chuyến chia sẻ, không chỉ bài check-in (handoff mục 1).
3. Không có vị trí và không có chuyến đang đi: hiện nút "Bật vị trí" cho tới khi có màn chọn thành phố (mục 6.2). Thiết kế chưa vẽ trạng thái này: chủ dự án chốt tại chỗ (rule 08 luật 1, `00-authority`), phiếu ghi lại chữ và bố cục.

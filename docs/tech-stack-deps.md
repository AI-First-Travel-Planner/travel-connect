# Dependency app — bảng duyệt (tách từ rule 02 ngày 22/12/2026)

> Nguồn duy nhất cho hard rule #5: package không có ở bảng dưới thì không thêm. Thêm package theo `00-authority` §C: ghim version, thêm một dòng, nêu license + bảo trì.
> Mobile TL sở hữu file này. Vết tách: `docs/progress/journal/2026-12-22-quy-trinh-theo-co.md`.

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
| `shared_preferences` | `<ghim khi scaffold>` | Cờ không nhạy cảm | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `flutter_secure_storage` | `<ghim khi scaffold>` | Dữ liệu nhạy cảm ở Keystore (NFR-ATP-03) | `<xác nhận khi ghim>` | Sang · 26/10/2026 |
| `google_sign_in`, `firebase_auth` | `google_sign_in` `7.2.0` · `firebase_auth` `7.2.0` (ghim 20/12/2026) | Đăng nhập Google, custom token (ADR-E06 `Proposed`). Bảo trì: `firebase_auth` do nhóm FlutterFire, `google_sign_in` do nhóm Flutter, phát hành đều | BSD-3-Clause (LICENSE trong pub cache) | Sang · 26/10/2026 (ADR-E01) |
| `firebase_core` | `5.3.0` (ghim 20/12/2026) | Khởi tạo Firebase, bắt buộc cho `firebase_auth` và `firebase_crashlytics`. Bảo trì: nhóm FlutterFire, phát hành đều | BSD-3-Clause (LICENSE trong pub cache) | Sang · 20/12/2026 (`00-authority` §C) |
| Plugin Gradle `com.google.gms.google-services` | `4.6.0` (ghim 20/12/2026, `android/settings.gradle.kts`) | Nạp `google-services.json` cho `firebase_auth`, `firebase_crashlytics`; chỉ áp khi file có mặt. Bảo trì: Google, bản 4.6.0 phát hành 11/11/2026 | Apache-2.0 (POM trên Google Maven) | Sang · 20/12/2026 (`00-authority` §C) |
| `vietmap_flutter_gl` | `4.1.3` (ghim 26/12/2026) | Bản đồ hiển thị Vietmap (ADR-E05 sửa 26/12/2026 lần 3, TASK-031), chỉ import ở `lib/core/map/vietmap_app_map.dart`. Bảo trì: Vietmap (`maps.vietmap.vn`), 4.1.3 phát hành 04/12/2026, ba bản từ 08/2026. Mỗi lần nâng (plugin, hai gói `pre`, SDK native): kiểm manifest gộp chỉ còn quyền cho phép, R8 vẫn build, chạy lại K2 (b), (c) của TASK-031 | BSD-3-Clause (theo tag giấy phép trên pub.dev, đọc 26/12/2026) | Sang · 26/12/2026 |
| `vietmap_gl_platform_interface`, `vietmap_flutter_gl_web` (bị kéo theo) | `1.1.0-pre.2` · `0.0.2-pre.2` (theo `pubspec.lock`, 26/12/2026) | Hai gói bản `pre` do plugin phụ thuộc; không import trực tiếp. Nâng plugin thì xem lại | BSD-3-Clause (theo tag giấy phép trên pub.dev, đọc 26/12/2026) | Sang · 26/12/2026 |
| SDK Android `com.github.vietmap-company:maps-sdk-android` (bị kéo theo) | `4.1.1` (tải từ JitPack khi build, không có checksum do app ghim) | SDK native của plugin. 637 lớp, không có lớp telemetry theo tên (bản thử 26/12). Gỡ ba quyền SDK khai bằng `tools:node="remove"`, luật R8 ở `android/app/proguard-rules.pro` | **Chưa xác nhận**: chưa đọc được giấy phép (TASK-031 §11 A4) | Sang · 26/12/2026 |
| Gói bị kéo theo của plugin | `turf` 0.0.14 · `supercluster` 3.2.0 · `geotypes` · `kdbush` · `rbush` · `turf_equality` · `turf_pip` · `sweepline_intersections` · `dart_sort_queue` · `benchmark` · `js` 0.7.2 | Phụ thuộc bắc cầu của `vietmap_flutter_gl`, không import trực tiếp | MIT, ISC hoặc BSD-3-Clause (theo tag giấy phép trên pub.dev, đọc 26/12/2026) | Sang · 26/12/2026 |
| `firebase_crashlytics` | `6.2.0` (ghim 20/12/2026) | Crash (ADR-E09). Bảo trì: nhóm FlutterFire, phát hành đều | BSD-3-Clause (LICENSE trong pub cache) | Sang · 26/10/2026 |
| `web_socket_channel` | `<ghim khi scaffold>` | Kênh thời gian thực: chat, thông báo, tiến độ lập lịch (realtime.md, CQ-E22); do nhóm Dart duy trì | BSD-3 (theo nhà xuất bản, `<xác nhận khi ghim>`) | Sang · 17/12/2026 |
| Font icon Phosphor (asset, không phải package) | `assets/fonts/phosphor/` Regular + Fill, chép nguyên từ `phosphor_flutter` 2.1.0 (ghim 22/12/2026) | Icon thanh đáy cùng bộ với prototype. Gói `phosphor_flutter` 2.1.0 không biên dịch trên Flutter 3.47.9 (`IconData` là final class), bản cuối ra khoảng 2 năm trước, nên không dùng gói | MIT (`assets/fonts/phosphor/LICENSE.txt`, hiện ở trang Giấy phép) | Sang · 22/12/2026 (`00-authority` §C, `journal/2026-12-22-navbar-theo-prototype.md`) |
| Phông Phudu (asset, không phải package) | `assets/fonts/phudu/Phudu-Bold.ttf`, bản tĩnh 700 cắt từ `Phudu[wght].ttf` của kho `google/fonts` (`ofl/phudu`, commit `f509719`, ghim 25/12/2026) bằng `fonttools varLib.instancer --static wght=700` chạy một lần trên máy | Tên nơi đến kiểu bưu thiếp ở RD-61 (TASK-082). Đủ dấu tiếng Việt. Bảo trì: kho Google Fonts | SIL OFL 1.1 (`assets/fonts/phudu/OFL.txt`, hiện ở trang Giấy phép) | Sang · 23/12 và 25/12/2026 (`00-authority` §C, `journal/2026-12-25-rd-61-thiet-ke-lai-man-cho.md`) |
| `pdf` | `3.14.0` (ghim 25/12/2026) | Dựng PDF lịch trình trên máy (F-49, TASK-041), chỉ import ở `lib/core/export/pdf_document_builder.dart`. Bảo trì: DavBfr, phát hành đều | Apache-2.0 (LICENSE trong pub cache) | Sang · 22/12 và 25/12/2026 (`00-authority` §C, `journal/2026-12-25-task-041-xuat-lich-trinh.md`) |
| `share_plus` | `13.3.1` (ghim 25/12/2026) | Mở bảng chia sẻ của điện thoại, chỉ import ở `lib/core/export/file_export_service.dart`. Bảo trì: Flutter Community, phát hành đều | BSD-3-Clause (LICENSE trong pub cache) | Sang · 22/12 và 25/12/2026 (như trên) |
| `path_provider` | `2.1.7` (ghim 25/12/2026) | Thư mục tạm cho tệp chia sẻ, cùng seam với `share_plus`. Bảo trì: nhóm Flutter, phát hành đều | BSD-3-Clause (LICENSE trong pub cache) | Sang · 22/12 và 25/12/2026 (như trên) |
| `geolocator` | `14.2.0` (ghim 28/12/2026, kéo theo `geolocator_android` `5.3.1`) | Vị trí lúc dùng: "Gần bạn" ở RD-66 (TASK-035, `FINE` + `COARSE`) và tab "nơi đang ở" ở RD-60 (ADR-AP-04, chỉ mức gần đúng). Chỉ import ở `lib/core/location/geolocator_location_service.dart`. Bảo trì: Baseflow, Flutter Favorite | MIT (pub.dev; xác nhận LICENSE trong pub cache khi thêm) | Sang · 22/12/2026 (TASK-035) và 28/12/2026 (ADR-AP-04, `journal/2026-12-28-rd-60-tab-noi-dang-o-gps.md`) |
| Phông Be Vietnam Pro (asset, không phải package) | `assets/fonts/be_vietnam_pro/` Regular, Bold, Italic, chép nguyên từ kho `google/fonts` (`ofl/bevietnampro`, commit `beb9d30`, ghim 25/12/2026) | Chữ trong tệp PDF (TASK-041); phông mặc định của `pdf` thiếu dấu tiếng Việt. Giao diện app không dùng. Bảo trì: kho Google Fonts | SIL OFL 1.1 (`assets/fonts/be_vietnam_pro/OFL.txt`, hiện ở trang Giấy phép) | Sang · 25/12/2026 (phiếu TASK-041 §11 A4) |
| `flutter_test`, `mocktail`, `integration_test`, `flutter_lints` (dev) | `mocktail` `1.0.5` (ghim 20/12/2026); các gói còn lại `<ghim khi scaffold>` | Test và lint. Bảo trì mocktail: felangel, ổn định | `mocktail` MIT (LICENSE trong pub cache); còn lại `<xác nhận khi ghim>` | Sang · 26/10/2026 |

## Hạng mục cần ADR-AP (phạm vi RD 17/12/2026) — chưa duyệt

> Chưa chọn package, chưa ghim, chưa kiểm license và tình trạng bảo trì. Theo `00-authority` §C: người quyết gật từng package, cùng lượt ghim version, thêm dòng vào bảng "Dependency đã duyệt" và nêu license, bảo trì. Phần đổi kiến trúc (#6) vẫn phải qua ADR.

| Hạng mục | Mã F · FR | Vì sao | Trạng thái |
|---|---|---|---|
| Thông báo đẩy FCM ở app | F-77, F-90 · FR-KP-77, FR-NN-90 | Nhắc 30 phút, lời mời, phương án AI xong, hai người cùng sửa | Chờ ADR-AP |
| WebSocket, tải bù theo `since` | F-89, F-72 · FR-NN-89, FR-KP-72 | Chat và thay đổi chuyến chung đồng bộ tức thì | Chờ ADR-AP |
| Kho lưu trên máy có mã hoá | F-13 · FR-TK-13 | Chuyến tải trước, hàng đợi thao tác lúc mất mạng | Chờ ADR-AP |
| Dựng Word, video trên máy | F-50, F-51 · FR-CD-50, 51 | Mẫu visa, nhìn lại chuyến; hộ chiếu không rời máy | PDF đã duyệt (bảng trên) · Word, video chờ ADR-AP |
| Camera, chọn ảnh, vị trí | F-52, F-57, F-62 · FR-CD-52, 57, FR-KP-62 | Check-in, quét hoá đơn, gợi ý nơi gần, gợi ý trễ giờ; xin quyền đúng lúc, không xin vị trí nền | Đã duyệt: chọn ảnh, chụp qua app máy ảnh (`image_picker`, ADR-AP-03), vị trí lúc dùng (`geolocator`, bảng trên) · phần còn lại chờ ADR-AP |

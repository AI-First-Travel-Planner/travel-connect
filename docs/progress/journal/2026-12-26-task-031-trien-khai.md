# 2026-12-26 · TASK-031 triển khai (Vietmap)

- Cỡ L (thêm package, manifest, Gradle/R8). Phiếu ghim `travel-spec` `fc917de`, `/task-review` PASS lần 2.
- Ghi nhận: Sang chốt "Làm trước, K2 sau" → làm FR-T031-2 đến FR-T031-6 khi chưa có máy Android thật, treo thứ tự bước ở FR-T031-1. K2 và AC-22 (logcat bản release không có `apikey=`) phải chạy trên máy thật trước khi merge; không có máy thì PR giữ ở nháp.
- Nhánh `app/feat/task-031-vietmap` từ `origin/main`. Worktree `tc-task-031` (nhánh `app/feat/task-031`, Mapbox, chưa push) là bản cũ, không dùng.
- Probe: kiểu bản đồ trả 401/403 coi là `unavailable` (đúng chữ phiếu: chỉ ô 401/403 mới là `keyRejected`). Chưa gặp thực tế; ghi lại nếu K2 cho thấy khác.

## Đã làm
- `test(TASK-031)` đỏ (`1c1a307`): TC-01, 16, 17, 46–54. `feat`: pubspec ghim `vietmap_flutter_gl` 4.1.3 (lock đúng phiếu, chỉ thêm 14 gói), manifest gỡ ba quyền, `proguard-rules.pro`, CD staging nhận `VIETMAP_TILE_KEY`, `.gitignore`, rule 02, 05, `docs/tech-stack-deps.md`, seam `lib/core/map/`, ba chuỗi ARB.
- Lệch có chủ ý nhỏ: ghim dùng `AppColors.surface` làm viền và `AppColors.onPrimary` làm màu số (test `no_hardcoded_style_test` cấm `Colors.`). Giữ cặp tương phản theo palette sáng và tối.

## K1 (làm trên máy dev, không có khoá)
- `flutter build apk --flavor dev --debug`: xong. `check-android.sh devDebug`: đạt.
- `flutter build apk --flavor staging --release --dart-define-from-file=config/staging.json` (101,6 MB, R8 chạy với ba luật `-dontwarn`): xong. `check-android.sh stagingRelease`: đạt.
- Manifest gộp stagingRelease, đọc cả thẻ nhiều dòng: `INTERNET`, `ACCESS_NETWORK_STATE`, `vn.travelconnect.app.staging.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`; `uses-feature` `glEsVersion 0x00020000` required, `android.hardware.wifi` required=false. Cần ghi cho Data safety.

## Chưa làm, phải có máy thật trước khi merge
- K2 (a)–(g), AC-22 (logcat bản release không có `apikey=`): luật `-assumenosideeffects` chỉ có hiệu lực nếu R8 tối ưu; chưa biết.
- K3 dung lượng (arm64 trước và sau): chưa đo. Bản staging release gộp mọi ABI là 101,6 MB, không so được với số của bản thử.
- `ensureVisible` hiện chỉ canh camera tới điểm, chưa bù vùng bị che; `isVisible` đổi toạ độ SDK (điểm ảnh) sang dp bằng `devicePixelRatio`. Cả hai chưa kiểm trên máy thật.

## Review lần 1: CHANGES REQUESTED, không có BLOCKER trong mã
Đã sửa: M1 (vẽ tuyến không còn làm hỏng chuỗi vẽ hay chặn ghim, `onReady`), cập nhật tuyến giữa chừng không mất, probe một hạn chót mỗi yêu cầu và mã hoá khoá trong URL, chỉ nhận `https` (cùng `http` vòng lặp cục bộ cho test), facade bỏ qua lời gọi sau khi bản đồ gỡ, thứ tự ghim ổn định; thêm test kiểu bản đồ trả 401/404/500 và kết quả kiểm khoá đến sau khi màn gỡ.
Còn mở, cần chốt:
- **M2**: luật R8 chỉ gỡ `Log.v`, `Log.d`. Nếu K2 (b) thấy `apikey=` ở ca khoá sai hoặc mất mạng thì đường là thêm `i(...)`, `w(...)`; phiếu A5 cấm tự đổi cách nên chờ Sang.
- **M3**: plugin dựng lại bộ quản lý tuyến mỗi lần SDK nạp kiểu bản đồ, mà phiếu FR-T031-5 nói vẽ đúng một lần cho mỗi lần dựng. Sau khi bật rồi tắt chế độ máy bay (K2 d) tuyến có thể mất mà ghim còn. Đề xuất: ở các lần nạp sau vẽ lại tuyến, `onReady` vẫn một lần. Cần Sang chốt vì đổi chữ phiếu.
- Test của `vietmap_app_map.dart` ở 0%: lớp ghi lời gọi bỏ qua cổng "một lần", chỉ K2 mới chứng minh.

## Danh sách cho người khai Data safety (FR-T031-3)
- Gửi tới Vietmap (`maps.vietmap.vn`): yêu cầu kiểu bản đồ và ô bản đồ của vùng đang xem, kèm khoá `public tile`; địa chỉ IP của máy. Không gửi tài khoản, `tripId`, tên nơi.
- Nội dung gói tin của SDK **chưa xác nhận** (chưa bắt được); danh sách tên máy chủ từ K2 (c) chưa có. Không khai theo suy đoán.
- Hai yêu cầu kiểm khoá mỗi phiên (kiểu bản đồ, ô `5/25/14`) cũng đi tới Vietmap.
- SDK native khai OpenGL ES 2.0 bắt buộc; `android.hardware.wifi` `required=false`.

## Sang chốt về vẽ lại tuyến (26/12/2026)
Ghi nhận: Sang chốt "Vẽ lại ở các lần nạp sau" → làm: lần nạp kiểu bản đồ sau lần đầu đặt lại danh sách tuyến và vẽ lại, `onReady` vẫn đúng một lần; treo câu "chỉ vẽ đúng một lần cho mỗi lần dựng" ở FR-T031-5 (`00-authority` §A). Mã đã sửa ở `vietmap_app_map.dart`. Chữ phiếu còn cần sửa ở `travel-spec` bằng PR riêng; K2 (d) phải xác nhận tuyến còn sau khi bật rồi tắt chế độ máy bay.
M3 coi như đã chốt. M2 (luật R8 cho `Log.i`, `Log.w`) vẫn chờ K2.

## Review lần 2: CHANGES REQUESTED, đã xử lý
- N1 (tuyến ma khi vẽ lại chen với lần nạp style): bỏ theo dõi `_lines`, mỗi lần vẽ gọi `clearPolylines()` rồi vẽ lại từ đầu.
- N2: lỗi vẽ tuyến ghi `runtimeType` ở chế độ debug, không ghi nội dung. N3: `isVisible` kiểm lại `disposed` sau `await`.
- N5: thêm test hạn chót một yêu cầu (tiêu đề chậm rồi thân chậm), chỉ nhận `https` (ngoài vòng lặp cục bộ), mã hoá khoá trong query.
- N4: K2 phải thêm (h): ô trong `style.json` thật của Vietmap có phải `https` không. Nếu không, probe báo `unavailable` mãi dù SDK tải được.
- Review lần 3: test "http ngoài vòng lặp" không thể đỏ (đích không tồn tại nên luôn `unavailable`). Đổi: `MapKeyProbe` nhận `insecureHosts` (mặc định rỗng, chỉ `https`); test dùng máy chủ cục bộ thật và đòi không có yêu cầu ô khi danh sách rỗng. Lỗi vẽ tuyến lần đầu bị nuốt thì tuyến chỉ hiện ở lần nạp hoặc đổi tuyến sau: K2 (d) kiểm.

## Chạy lại toàn bộ trước khi nhờ review (sau commit `7b49fe0`)
- Lần 1: 4 test probe đỏ khi chạy cả bộ song song (hạn chót 400 ms quá chặt trên máy đang tải). Sửa test: hạn chót mặc định 5 giây, chỉ ca quá giờ dùng 400 ms. Không đổi giá trị kỳ vọng.
- Lần 2: `flutter analyze` không còn cảnh báo; `flutter test --coverage` 2016 qua, 35 bỏ qua; coverage toàn hệ 93,7%, tạo chuyến đi 96,5%, hồ sơ và xoá tài khoản 93,3%.
- `flutter build apk --flavor dev --debug`: xong, `check-android.sh devDebug` đạt. `flutter build apk --flavor staging --release --dart-define-from-file=config/staging.json`: xong (101,6 MB), `check-android.sh stagingRelease` đạt. Các lần này chưa có khoá bản đồ.

## Sang chốt bỏ K2 (27/12/2026)
Ghi nhận: Sang chốt "bỏ K2 đi" → PR #114 không chờ máy Android thật, merge khi toàn bộ test xanh và review đạt; treo bước K2 ở FR-T031-1 và điều kiện "K2, AC-22 phải chạy trên máy thật trước khi merge" ở mục đầu journal này (`00-authority` §A). AC-22 bỏ cùng K2 vì cũng cần máy thật. K3 (dung lượng arm64) vẫn chưa đo.
Hệ quả, chưa ai kiểm (ghi ở BLOCKERS B-26, chặn khai Data safety, không chặn merge):
- M2: luật R8 chỉ gỡ `Log.v`, `Log.d`; chưa biết `apikey=` có lộ ở `Log.i`, `Log.w` khi khoá sai hoặc mất mạng.
- K2 (c): danh sách tên máy chủ SDK gọi tới, cần cho Data safety (FR-T031-3); không khai theo suy đoán.
- K2 (h): ô trong `style.json` thật của Vietmap có là `https` không; nếu không, probe báo `unavailable` mãi. Cùng rủi ro nếu nguồn vector khai bằng `url` (TileJSON) thay vì `tiles` (review lần 4, MINOR-3); kiểm một lần bằng `curl` `style.json` thật trước khi bật cho người dùng.
- K2 (d): tuyến còn sau khi bật rồi tắt chế độ máy bay; `ensureVisible`, `isVisible` (đổi điểm ảnh sang dp) chưa chạy trên máy thật.

## Gộp main (27/12/2026)
- Nhánh sau main 72 commit, PR báo xung đột. Gộp `origin/main`, cả 7 xung đột là hai bên cùng thêm, giữ cả hai: rule 05 và `cd-staging.yml` lấy `-t lib/main_staging.dart` của main, giữ khoá Vietmap; `DEPLOYS.md` giữ dòng +11, +12 và +13→+15; `data_overrides.dart` giữ `_tripMapOverride` (TASK-086) và phần chi tiết địa điểm của main; ARB nối khoá `map*` và `placeDetail*`, `gen/` sinh lại bằng `flutter gen-l10n`.
- Gitlink `specs` lấy `269396a` của main: chứa `f7945f2`, TASK-031.md không đổi giữa hai bản.
- `flutter analyze`: không còn cảnh báo.
- TC-46 đỏ sau khi gộp: `place_detail_screen.dart` (TASK-114, từ main) có chú thích "chờ phiếu Mapbox". Sửa chữ chú thích thành seam `lib/core/map`, không đổi test.
- Lần chạy cả bộ đầu tiên hỏng vì máy hết bộ nhớ (hai bộ test không nạp được), không phải lỗi mã; chạy lại `--concurrency=4`: 2334 qua, 44 bỏ qua; coverage toàn hệ 93,3%, tạo chuyến đi 96,4%, hồ sơ và xoá tài khoản 93,3%.
- Review lần 4: APPROVE, không BLOCKER, MAJOR. MINOR-3 ghi vào mục bỏ K2 ở trên, MINOR-4 đính chính ở `DEPLOYS.md` dòng +12. Còn mở: MINOR-1 (`insecureHosts` công khai, chưa test khoá mặc định rỗng; đề xuất `@visibleForTesting` và một ca test), MINOR-2 (`7b49fe0` gộp sửa test với mã trong một commit `feat(`, cỡ L).

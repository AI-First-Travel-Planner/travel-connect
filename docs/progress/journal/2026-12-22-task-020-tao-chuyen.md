# 2026-12-22 — TASK-020: tạo và sửa chuyến (RD-31) nối staging

Tiếp nối `2026-12-21-ke-hoach-noi-backend.md` mục A, thứ tự 2. TASK-019 (danh sách + xoá chuyến) đã xong ở `7880d2e`.

## Quyết định trước khi viết phiếu

Ghi nhận: Sang chốt "1. lay het tu get, 2. co, 3-chan kem loi" → làm như sau, treo hard rule #1 (mô tả miệng là đủ để viết phiếu; vẫn chờ phiếu PASS và duyệt mới code):

1. Danh sách điểm đến ở RD-31 lấy hết từ `GET /trip/destinations`, bỏ danh sách cục bộ.
2. `PATCH /trip/trips/{id}` (sửa chuyến) nằm trong TASK-020, cùng `GET /trip/destinations` và `POST /trip/trips` (3 endpoint, đúng trần).
3. Mất mạng khi tạo hoặc sửa chuyến: chặn, hiện lỗi kèm nút thử lại, giữ dữ liệu đã nhập; không dùng hàng đợi offline (hàng đợi còn chờ ADR-AP).

## Bước 0 task-write: vượt ngân sách, tách chain

Gộp một phiếu ước ~15h, ~9 FR, 3 màn (Thông tin chuyến, Chọn điểm đến, Thứ tự điểm đến), ~28 file; vượt trần 8h / 6 FR / 2 màn / 24 file. Gọi thử staging không token: cả 3 route trả 401 (có route); shape có token chưa kiểm.

Ghi nhận: Sang chốt qua AskUserQuestion, cả ba theo đề xuất, treo hard rule #1:

1. "3 phiếu, 1 chain" → `CH-020-tao-sua-chuyen`: TASK-020 danh mục điểm đến (`GET /trip/destinations`, màn Chọn điểm đến) → TASK-025 tạo chuyến (`POST /trip/trips`) → TASK-026 sửa chuyến (`GET /trips/{id}` dùng lại, `PATCH`, `409`). Số 021–024 giữ cho luồng AI theo kế hoạch 21/12.
2. "POST rồi chạy màn giả" → trước TASK-021, nút "Lên lịch với AI" ở chuyến mới gọi `POST /trip/trips` rồi mới mở màn chờ AI giả; màn chờ không tự tạo chuyến cục bộ nữa. Thuộc TASK-025.
3. "Mỗi nhóm chọn một" → phương tiện chọn một trong mỗi nhóm (`preferredTransport`, `intercityTransport`); nhóm giữa các thành phố chỉ hiện khi có từ 2 nơi. Cần commit `design(rd-31)` sửa mô tả. Thuộc TASK-025.

## Phiếu TASK-020 và review

- Viết `specs/afp-app/docs/specs/tasks/TASK-020.md` (1/3): ~5h, 6 FR, 1 endpoint, 1 màn, 19 file. `Parallel: no`: `data_overrides.dart` trùng TASK-016 (chưa làm).
- Task-review lần 1: NEEDS-FIX 3 điểm: truy vết theo PRD v0.8 (FR-AI-17, AC-AI-17.1, E-06 thay "FL-04, R-05"); `_bare` phải bỏ dấu câu để "tp hcm" khớp "TP.HCM"; TC-05 ghi rõ `UnauthenticatedFailure`. Đã sửa, thêm AC-10 và TC-16 cho AC-AI-17.1.
- Task-review lần 2: PASS.

Ghi nhận: Sang chốt "ok" → duyệt A1 (màn Chọn điểm đến ẩn dòng tỉnh thành vì contract không có field này) và A2 (điểm đến từ máy chủ không có toạ độ, thời gian di chuyển ghi "chưa xác định", không lấy toạ độ từ danh sách trong app). Commit `design(rd-31)` sửa mô tả dòng nơi và `spec(TASK-020)` ở repo spec, nhánh `app/spec/task-020` tách từ `fc48ef0` (có phiếu TASK-016 mà TASK-020 trỏ tới). Phiếu đủ điều kiện `/implement-task`.

## TASK-025 (2/3): tạo chuyến

- Viết nháp `specs/afp-app/docs/specs/tasks/TASK-025.md` trong cây `specs/` (nhánh `app/spec/task-016`, chưa commit): ~8h, 6 FR, 1 endpoint (`POST /trip/trips`), 2 màn (RD-31, màn chờ RD-61 chỉ thêm tham số), 22 file. `Parallel: no`: trùng TASK-020 (`trip_info_screen.dart`), TASK-014, TASK-016 (`data_overrides.dart`), TASK-012, TASK-015, TASK-016 (`strings.dart`).
- Task-review TASK-025: PASS, điều kiện Sang duyệt A1–A3.

Ghi nhận: Sang chốt "ok, duyệt cả 3, commit lên nhánh task-020" → treo hard rule #3 (`00-authority` §A) cho đúng 5 test dưới đây, không test nào khác:

- A1: kỳ vọng của 5 test trong `test/trip_create_widget_test.dart` là Type B, sửa theo TASK-025: (1) "chọn điểm đến, ngân sách rồi nút lên lịch bật"; (2) "phương tiện: chọn 3 mục chỉ hiện 2 đầu"; (3) "phương tiện: hai nhóm riêng, Ô tô cá nhân chọn cả hai mà tóm tắt chỉ một lần"; (4) "nút lên lịch mở màn AI đang lên lịch"; (5) "lưu, lên lịch sau: báo đã lưu và quay lại".
- A2: sau khi lưu chuyến mới, mở RD-11 bằng `pushAndRemoveUntil(TripsScreen, r.isFirst)` từ mọi lối vào.
- A3: thêm trạng thái "Nơi ngoài danh mục" và câu "{tên} chưa có trong danh sách điểm đến. Bỏ nơi này hoặc chọn nơi khác." vào design RD-31.

Commit `design(rd-31)` (tấm Phương tiện chọn một mỗi nhóm, nhóm giữa các thành phố khi ≥2 nơi, trạng thái nơi ngoài danh mục) và `spec(TASK-025)` lên nhánh `app/spec/task-020`.

PR #112 (nhánh `app/spec/task-020`): Sang chọn base `app/spec/master-plan-ui-mock`, vì `main` chưa có phiếu TASK-003 → TASK-019.

## TASK-026 (3/3): sửa chuyến

- Viết nháp `specs/afp-app/docs/specs/tasks/TASK-026.md` trong cây `specs/` (chưa commit). Ước lượng: ~8h, 6 FR, 2 endpoint (`GET`, `PATCH /trip/trips/{id}`), 1 màn (RD-31 chế độ sửa, lối vào ở RD-11), 23 file. Nằm trong ngân sách, không cần tách thêm.
- Nguồn: PRD FR-AI-23 (AC-AI-23.1, 23.4–23.6), FR-AI-17 AC-AI-17.8; contract `trip-api.md` v0.2 §2.4, §2.5.
- `Parallel: no`: còn chờ TASK-025 (`blocks`); đụng file `data_overrides.dart`, `trips_screen.dart`, `strings.dart`, `trip_info_screen.dart`, `api_client.dart` (kết quả `task-collision.sh` ghi ở header phiếu).
- Task-review lần 1: NEEDS-FIX, 4 điểm: AC-AI-23.3 chưa nhắc (cờ "chưa khớp" do máy chủ tính); §7 thiếu messageEn; thiếu "nút đỏ" cho "Lưu và bỏ phương án"; dòng Dependencies thiếu TASK-015, TASK-004. Sang: "sửa 4 điểm rồi chạy lại task-review đi". Đã sửa cả 4.
- Task-review lần 2: PASS.
- Chờ Sang duyệt: A1 ("Tải lại" sau 409 bỏ thay đổi chưa lưu), A2 (không có chữ tự chế), A3 (thêm SP-11 vào TEST_PLAN).

Ghi nhận: Sang chốt "ok, duyệt cả 3, commit lên nhánh task-020 rồi push" → duyệt A1, A2, A3 của TASK-026. Commit `spec(TASK-026)` (phiếu + SP-11 trong `TEST_PLAN.md`) lên nhánh `app/spec/task-020`, push vào PR #112. Không treo luật nào.

## Cách làm tiếp

`/task-write TASK-020` → `/task-review TASK-020` → Sang duyệt → commit `spec(TASK-020)` → `/implement-task`.

## Thi công TASK-020

- Worktree `travel-connect-task-020`, nhánh `app/feat/task-020` tách từ `app/feat/task-014` (975640f). Sang chọn gốc task-014 (có sẵn TASK-016, TASK-014 cùng sửa `data_overrides.dart`). Ghim `specs/` ở `a5ea483`.
- `test(TASK-020)` 97db435: đỏ vì chưa có module `core/shared/destinations` và `searchIn`.
- Hai test cũ trong `test/trip_create_widget_test.dart` chỉ đổi phần dựng (TC-15): scope con override `destinationCatalogProvider` trả `DestinationCatalog.all` bằng `SynchronousFuture`. Override repository ở scope con không đủ, vì provider phụ thuộc vẫn chạy ở scope gốc. Không đổi kỳ vọng nào.
- `Destination.hashCode` là hằng số: `==` theo `id` khi cả hai có, còn lại theo tên, nên không có field nào băm được mà giữ đúng luật.

Ghi nhận: Sang chốt "Type B: test theo AsyncStateView" → treo hard rule #3 (`00-authority` §A) cho đúng một test: TC-08 "đang tải" trong `test/features/trip_create/where_screen_remote_test.dart`. Kỳ vọng cũ (thấy `CircularProgressIndicator` ngay) sai so với `AsyncStateView` chung (MASTER §6: 300 ms trống rồi Skeleton). Kỳ vọng mới: sau 300 ms thấy `Skeleton`, chưa có nơi nào, dải chip vẫn hiện, chưa có "Thử lại".
- Kết quả: `flutter analyze` sạch; `flutter test` 589 đạt, 12 bỏ qua (staging, không truyền URL); coverage toàn hệ 91,2%, tạo chuyến 97,3%, file mới của danh mục 100%. `flutter build apk --flavor dev --debug` và `check-android.sh devDebug` đạt.
- Chưa đo: TC-14 có token và thời gian hiện danh mục trên máy thật (§8), chờ chạy app với tài khoản staging.
- Review: APPROVE (phiên review riêng), không blocker. Đã sửa hai nit cơ học: dòng doc trùng trên `WhereScreen`, thụt lề thân `_results`.
- Còn treo sau review:
  - S-1: §10 TASK-020 ghi override repository danh mục bằng repository giả; test làm override thẳng `destinationCatalogProvider` (lý do ở trên). Sửa câu chữ §10 ở lần bump spec sau, hoặc Sang ghi nhận cách này.
  - S-2: TC-14 mới có ca không token (401); ca có token chưa làm vì chưa có cách truyền token cho test staging. Giữ Q1 mở.
- Lưu ý cho TASK-025:
  - `Destination ==` không bắc cầu (A có id1 = B không id = C có id2 cùng tên, nhưng A ≠ C). Đừng dùng `Set`, `toSet()` hay khoá `Map` trên `Destination`.
  - Nháp có "Huế" không `id` mà danh mục cũng có "Huế" có `id`: chạm dòng danh mục sẽ bỏ chọn bản không `id`, chạm lần nữa mới có bản có `id`. TASK-025 gán `id` theo tên trước khi `POST` (Q2) nên không ảnh hưởng dữ liệu gửi đi.

## Thi công TASK-025 (22/12)

- Ghi nhận: Sang chốt "implement-task TASK-025 đi" ngay sau TASK-020 trong cùng phiên → làm TASK-025 tiếp, treo hard rule #4 (1 phiên 1 task) theo `00-authority` §C. Giữ commit riêng `test(TASK-025)`, `feat(TASK-025)`.
- Nhánh `app/feat/task-025` dựng trên `app/feat/task-020` (c41371b), vì TASK-020 là dep `blocks` và PR #29 chưa merge.
- Ghi nhận: Sang chốt "Type B: chọn 2 nơi trước" cho test `{400×650, 360×640}: tấm Phương tiện không tràn` (`test/trip_create_widget_test.dart`), test thứ 6 ngoài A1 → phần dựng chọn 2 điểm đến trước khi mở tấm, kỳ vọng giữ nguyên. Treo hard rule #3 chỉ cho test này.
- AC (EARS) theo phiếu §9, không thêm AC mới.
- Quyết định nhỏ khi làm:
  - RD-31 giữ `StatefulWidget`; container Riverpod lấy lúc chạm nút (`ProviderScope.containerOf`), giữ subscription tới khi rời màn. Lý do: 2 test hồ sơ (`test/profile_screen_test.dart`) dựng RD-31 không có `ProviderScope`; đổi sang `ConsumerStatefulWidget` sẽ phải sửa file ngoài §12.
  - Thêm `TripInfoScreen.initialDraft` (nháp mở sẵn) để TC-16 dựng được nháp từ câu kể có nơi chưa có `id`; các nơi gọi cũ không đổi.
  - Mapper khớp tên bằng `DestinationCatalog.searchIn` hai chiều với tỉnh rỗng, tức tên đã bỏ dấu phải bằng nhau. Không mở `_bare` ra công khai, vì `destination_catalog.dart` không nằm trong §12.
  - Bộ gửi chỉ tải danh mục khi có nơi chưa có `id`; giữ subscription trong lúc chờ vì danh mục là `autoDispose`; lỗi lạ đổi thành `ServerFailure`, không ném xuyên lớp.
  - `NetworkFailure` (quá giờ) hiện như mất mạng, theo §7 dòng "Mất mạng, quá giờ".
  - Màn chờ với `serverTripId` vẫn đặt `AppState.running` (để chặn lượt thứ hai, AC-AI-16.5) nhưng không gọi `addTrip`.
- Sửa cơ học ở test sau commit đỏ, không đổi kỳ vọng: bỏ import thừa; container của test bộ gửi tắt tự thử lại như `appRoot`; test "Đang gửi" chờ 50 ms cho interceptor của Dio; bỏ override `tripListControllerProvider` sai kiểu ở `_host`.
- Kết quả: `flutter analyze` sạch; `flutter test --coverage` 632 đạt, 13 bỏ qua; `check-coverage.sh` toàn hệ 91,2%, tạo chuyến 95,9%, hồ sơ 93,6%; `flutter build apk --flavor dev --debug` và `check-android.sh devDebug` đạt.
- Chưa làm, chưa đo:
  - Commit `design(rd-31)` ở repo spec (tấm Phương tiện chọn một, dòng trạng thái "Nơi ngoài danh mục", A3) chưa có; cần làm ở nhánh spec.
  - `401 AUTH_*` và `403 ACCOUNT_NOT_REGISTERED` đang hiện banner lỗi chung; luồng phiên hết hạn (TASK-015) và điều hướng TASK-012 chưa có trên nhánh này.
  - TC-22 mới có ca không token (401); ca có token chờ Q4.
  - Thời gian từ lúc chạm nút tới RD-11/RD-61 (§8, ≤2 giây) chưa đo trên máy thật.
- Review TASK-025 lần 1: REQUEST-CHANGES, không blocker. Đã sửa, mỗi mục một test tái hiện viết trước (`test(TASK-025)` 45937a7):
  - N1: lỗi theo dòng của 422 cộng dồn và sót qua lần gửi sau → xoá lỗi dòng khi bắt đầu gửi.
  - N2: "Thử lại" bỏ qua điều kiện bật nút và kiểm lượt AI → "Thử lại" đi lại đúng đường của nút đã chạm, tắt khi form không hợp lệ.
  - n1: mapper hoặc repository ném lỗi thì trạng thái kẹt "đang gửi" → bắt lỗi, về `ServerFailure`.
  - n5: lỗi 422 không khớp dòng nào nằm trên hộp bắt buộc (§4), không ở chân màn.
  - n7: sửa câu ghi kết quả review TASK-020 theo rule 10.
- Ghi vết cho TASK-021, TASK-026 (n2, phiếu không nói tới): sau "Lên lịch với AI", RD-31 vẫn nằm dưới màn chờ; quay lại rồi chạm lần nữa sẽ tạo chuyến thứ hai với key mới. Cần chốt chặn hay cho phép khi làm lượt AI thật.
- Sau khi sửa: `flutter analyze` sạch; `flutter test --coverage` 637 đạt, 13 bỏ qua; toàn hệ 91,2%, tạo chuyến 95,9%.

## Thi công TASK-026 (24/12)

- Ghi nhận: Sang chốt "ok sửa luôn itinerary_screen.dart trong nhánh này" → thêm file này vào phạm vi TASK-026 (ngoài §12, thay phần "Ngoài phạm vi" và Q1 của phiếu cho lối vào từ Lịch trình trên máy chủ).
- Ghi nhận: Sang chốt lựa chọn "Đổi kỳ vọng — Kỳ vọng mới: form mở theo mã chuyến trên máy chủ và gọi GET /trip/trips/{id}." và "Luôn hiện — Mở lại app vẫn sửa được chuyến và lên lịch được cho chuyến chưa có lịch, ngay từ màn lịch trình. Thay chốt 23/12." → đổi kỳ vọng 5 test (Type B), treo #3 theo §A cho đúng 5 test này: «404 ITINERARY_NOT_FOUND, không có chuyến cục bộ → khối chưa có lịch, hiện Thông tin chuyến, không báo lỗi»; «404 ITINERARY_NOT_FOUND, có chuyến cục bộ → Thông tin chuyến mở RD-31 của đúng chuyến đó»; «200 nhưng không có ngày nào → cùng khối chuyến chưa có lịch: biểu tượng, nút mở RD-31 của chuyến»; «có chuyến cục bộ: bốn mục; ba mục đầu mở màn chờ RD-64, RD-14, RD-13; Quản lý mở RD-31 của chuyến»; «không có chuyến cục bộ: vẫn bốn mục, hiện Quản lý chuyến đi».
- Làm: RD-31 đọc, sửa chuyến qua `GET`, `PATCH /trip/trips/{id}` (merge patch); hộp 409, "Bỏ phương án đang có?", "Bỏ thông tin vừa nhập?"; lối vào từ RD-11 (mục "Quản lý chuyến đi" sẵn có) và Lịch trình trên máy chủ, quay về thì đọc lại lịch.
- Quyết định: patch so với nháp dựng từ bản đã tải, để giá trị màn không hiện được không bị gửi `null`; "Tải lại" bỏ nháp (§11 A1); thêm chữ "Ở lại" (AC-9); nới khoảng chọn ngày cho chuyến đã qua hoặc xa hơn một năm; giữ tham số `localTrip` vì còn nơi gọi ngoài phạm vi.
- TDD: `test(TASK-026)` 2c7ed36 đỏ (9 tệp, chưa có mã) trước khi code; sau đó chỉ bỏ một import thừa ở test, không đổi kỳ vọng.
- Review lần 1: REQUEST-CHANGES. Đã sửa, test đỏ trước (1e5beb8, 9 test): RD-31 đang đọc lại thì hiện trạng thái đang tải; đọc lại lịch mất mạng, quá giờ, 5xx thì giữ lịch và báo snackbar; máy chủ đã báo không còn thì không chớp lại lịch cũ; hộp 409 chặn nút back; 404 không đóng nhầm màn bên dưới và đóng cả hộp đang mở.
- Kết quả sau khi sửa: `flutter analyze` sạch; `flutter test --coverage` 1099 đạt, 23 bỏ qua; toàn hệ 92,5%, tạo chuyến 95,7%, hồ sơ 93,7%; build apk dev debug và `check-android.sh devDebug` đạt; staging không token (trước review) 2 đạt, ca có token bỏ qua.
- Chưa đo: thời gian ≤2 giây (§8); máy chủ nhận `merge-patch+json` khi có token (Q3).
- Còn hở: `401 AUTH_*`, `403 ACCOUNT_NOT_REGISTERED` hiện lỗi chung như TASK-025, chưa đúng phiếu §7; Trang chủ giữ bản chuyến trong phiên, chưa cập nhật sau khi sửa trên máy chủ; tiêu đề RD-63 lấy từ danh sách nên có thể cũ sau khi đổi điểm đến.

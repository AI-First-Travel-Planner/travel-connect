# 2026-12-22 · TASK-028 → TASK-044 · Phiếu UI giả cho 10 màn nhóm Chuyến đi

- Việc: viết phiếu FRS (UI, dữ liệu giả, chưa nối backend staging) cho 10 màn nhóm Chuyến đi trong `docs/progress/MAN-CHUA-CODE.md`: RD-57, RD-58, RD-18, RD-19, RD-56, RD-66, RD-13, RD-54, RD-16, RD-15. Ngoài phạm vi: RD-22, RD-14 (đã làm một phần), nhóm Khám phá, RD-64, RD-65, RD-28.
- Ghi nhận: Sang chốt 22/12 qua hộp hỏi:
  - "Chỉ 10 màn chưa code"
  - "Gật package luôn trong phiếu": phiếu ghi package, ghim version, license, tình trạng bảo trì. Treo hard rule #5 theo `00-authority` §C. Lượt implement thêm dòng vào `02-tech-stack.md` (bảng Dependency đã duyệt) và gỡ dòng tương ứng ở "Hạng mục cần ADR-AP".
  - "Viết và commit luôn": phiếu viết xong commit `spec(TASK-NNN)` ở repo spec, không chờ duyệt vòng hai. Treo hard rule #1 (cổng duyệt phiếu).
- Package ghim (pub.dev, tra 22/12/2026):
  - `mapbox_maps_flutter` 3.37.1 (đã duyệt ADR-E05; nay ghim)
  - `geolocator` 14.2.0 (MIT, Baseflow)
  - `image_picker` 1.2.4 (Apache-2.0/BSD-3, flutter.dev)
  - `pdf` 3.14.0 và `printing` 6.0.0 (Apache-2.0, DavBfr)
  - `share_plus` 13.3.1 (BSD-3, fluttercommunity)
  - `path_provider` 2.1.7 (BSD-3, flutter.dev)
  - Bỏ `ffmpeg_kit_flutter_new` 6.0.0 ghi lúc đầu: pub.dev ghi đây là bản Full GPL (x264, x265), nên app dùng nó phải phát hành theo GPL-3.0. TASK-044 §11 Q1 nêu bốn đường; đề xuất `ffmpeg_kit_flutter_new_min` 5.0.0 (LGPL-3.0). TASK-044 chưa implement được tới khi Sang chọn.
  - `gal` 3.0.2 (BSD-3) cho TASK-044: lưu video vào Thư viện ảnh như design; ngoài danh sách lúc đầu, cần Sang xác nhận.
- Không thêm: `permission_handler`, vì xin quyền đi qua chính plugin (`geolocator`, `image_picker`).
- Số phiếu: TASK-021 → 024 đã giữ cho kế hoạch nối backend, 025 → 027 đã dùng. Phiếu mới bắt đầu từ TASK-028.
- Repo spec: nhánh `app/spec/chuyen-di-ui-mock`.

## Task-review TASK-028 (22/12)

- Lần 1: BLOCKED. Mục L: mô phỏng 5 endpoint, vượt trần 3 của skill `task-write`. Cần sửa nhẹ ở mục I (cách nối nguồn lịch cục bộ), mục H (lỗi thời lượng hiện snackbar), mục K (57i thuộc F-28 "Could · Cần CR").
- Ghi nhận: Sang chốt "chốt ngoại lệ 5 endpoint, sửa các mục còn lại" → TASK-028 giữ một phiếu, 5 endpoint giả; treo trần "≤3 endpoint" của skill `task-write` cho phiếu này. Lý do: bản giả trong bộ nhớ, tách theo endpoint ở phiếu nối backend.
- Sửa phiếu:
  - FR-T028-1: thêm `localItinerarySourceProvider`, override bằng `ProviderScope` con ở `lib/app/app.dart`; §12 lên 24 file.
  - §7: lý do hiện snackbar cho lỗi thời lượng.
  - §11: thêm dòng về F-28, giữ A1 chờ Sang.
- Task-review TASK-028 lần 2 (22/12): PASS (mục L theo ngoại lệ Sang chốt). Lưu ý khi code: `ProviderScope` con phải override cả `itineraryRepositoryProvider` hoặc provider khai `dependencies`.

## Task-review TASK-029 (22/12)

- Lần 1: BLOCKED. Mục L: mô phỏng 6 endpoint. Cần sửa nhẹ ở mục F (TC-05 giả định tổng chi 3.900.000, khác fixture §2.2 và khác mock §5 tổng 2.150.000) và mục K (F-28 "Cần CR"; chữ tiền viết cứng "đ").
- Ghi nhận: Sang chốt "chốt ngoại lệ 6 endpoint, sửa các mục còn lại" → TASK-029 giữ một phiếu, 6 endpoint giả; treo trần "≤3 endpoint" của skill `task-write` cho phiếu này.
- Sửa phiếu: TC-05 tự đặt tổng chi bằng hàm chỉ dùng trong test; §2 và §11 A5 ghi F-28 "Cần CR"; §11 Q6 ghi fixture khác mock §5; chữ tiền qua `money()`. Commit `b1f064d` (repo spec).
- Task-review TASK-029 lần 2 (22/12): PASS (mục L theo ngoại lệ Sang chốt). §12 không đổi nên output `task-collision.sh` giữ như lần 1.

## Task-review TASK-030 (22/12)

- Lần 1: BLOCKED. Mục L: mô phỏng 5 endpoint (GET lịch, PATCH, POST, DELETE chặng, POST undo). Mục M: dòng Parallel liệt kê sai `test/fixtures_contract_test.dart` và `test/core/di/data_overrides_test.dart`, vì câu cuối §12 có đường dẫn hai file mà phiếu không sửa. Mục I: quy ước `id` hoạt động chưa thống nhất với TASK-028.
- Ghi nhận: Sang chốt "chốt ngoại lệ endpoint cho cả nhóm, sửa các mục còn lại" → mọi phiếu sóng 3a (TASK-028 → 044, dữ liệu giả) không áp trần "≤3 endpoint" của skill `task-write`/`task-review` gate L; các trần khác giữ. Phiếu nối backend tách theo endpoint. Ghi ở `_MASTER-PLAN.md` sóng 3a.
- Sửa phiếu:
  - TASK-030: câu cuối §12 bỏ đường dẫn file test chung; dòng Parallel bỏ hai file đó; §11 ghi quy ước `activityId = stop.id.toString()` chung với TASK-028; dòng Trạng thái ghi ngoại lệ.
  - TASK-028 FR-T028-1: `id` hoạt động = `stop.id.toString()`.
  - Dòng Parallel của TASK-028, 029, 031, 032, 034, 037, 038, 039: bỏ 030 khỏi nhóm hai file test trên.
- Task-review TASK-030 lần 2 (22/12): PASS. `task-collision.sh "Hoàn thiện" TASK-030` còn 5 file, khớp dòng Parallel.

## Task-review TASK-031 (22/12)

- Lần 1: NEEDS-FIX, không có lỗi chặn (2 endpoint, 24/24 file). Mục F: TC-01 chép thiếu dấu backtick trước `@` của chuỗi polyline mẫu, giải mã sẽ sai điểm thứ ba. Mục M: câu cuối §12 có đường dẫn hai file test chung, script báo đụng sai. Mục K: §11 A2 ghi `AppColors.mapDay` 8 màu, mã có 14 màu mỗi theme.
- Sang chốt "sửa đi" → sửa TC-01 (code span hai backtick), câu cuối §12, §11 A2. Dòng Parallel của TASK-031 bỏ hai file test; bỏ 031 khỏi nhóm hai file đó ở TASK-028, 029, 032, 034, 037, 038, 039.
- Ghi chú: contract `itinerary.md` §2.18 ghi backend staging đã có endpoint bản đồ (24ed059); phiếu vẫn dùng bản giả theo lời Sang chốt 22/12.

## Task-review TASK-032 (22/12)

- Lần 1: NEEDS-FIX, không có lỗi chặn (mục L theo ngoại lệ endpoint sóng 3a). Mục M: đoạn cuối §12 nhắc `pubspec.yaml`, `data_overrides.dart` (để nói không sửa) và `strings.dart` không đường dẫn, script báo đụng sai. Mục H: thiếu `ITINERARY_PLACE_NOT_ALLOWED`, `ITINERARY_ACTIVITY_NOT_FOUND` của §2.10. Mục D: "Biển An Bàng" ghi là từ mock §5, mock chỉ có Biển Mỹ Khê.
- Sang chốt "sửa đi" → viết lại đoạn cuối §12 không tên file; §7 thêm hai mã (messageVi theo GĐ1 `itinerary-api.md` §4.1); §5 ghi An Bàng là dòng thêm vào fixture. Dòng Parallel của TASK-032 bỏ `pubspec.yaml`, `data_overrides.dart`; bỏ 032 khỏi hai nhóm đó ở các phiếu khác. Collision chạy lại khớp dòng Parallel.

## Task-review TASK-033 (22/12)

- Lần 1: NEEDS-FIX, không có lỗi chặn (1 endpoint, 12 file). Mục M: đoạn cuối §12 ghi `strings.dart` không đường dẫn, script ra dòng thừa (TASK-028, 029 cũng vậy). Mục N: dep "các phiếu cùng nhóm (file)" không có mã phiếu. Mục F: TC-13 nằm giữa TC-08 và TC-09.
- Sang chốt "sửa" → TASK-028, 029, 033 đổi tên trần thành "file chuỗi ở `core/l10n`"; TASK-033 bỏ dep không mã, đánh số lại TC-09 → TC-13 (chỉ đổi số, không đổi nội dung). Collision chạy lại không còn dòng thừa.

## Task-review TASK-029 lần 3 và task-write (22/12)

- Lần 3: NEEDS-FIX, không có lỗi chặn. Phiếu đã đổi sau lần 2 (commit spec của TASK-030 → 033) nên chấm lại. Mục F, K: TC-07, TC-09, TC-11 và FR-T029-4 ghi tiền hậu tố `đ`, `money()` (`lib/core/utils/format.dart:14`) ra `₫`. Mục N: dep "các phiếu nhóm Chuyến đi", "phiếu RD-54" chưa có mã; TASK-040 đã có. Mục H: thiếu `ITINERARY_ACTIVITY_NOT_FOUND`, `TRIP_NOT_FOUND`, mã ngoài `ITINERARY_VALIDATION_FAILED`; `EXPENSE_ACTIVITY_INVALID` lệch gợi ý contract chưa ghi lý do.
- Ghi nhận: Sang chốt "chốt dùng ₫, chạy /task-write TASK-029" → hậu tố tiền `₫`; kỳ vọng tiền ở TC-07 ("Đã chi 450.000 ₫"), TC-09 ("Dự kiến 150.000 ₫"), TC-11 ("120.000 ₫") và chữ ở AC-8 đổi theo lời chốt; treo hard rule #3 cho đúng các giá trị này (00-authority §A). Dòng DECISIONS 22/12 (chạm afp-app, afp-design). `MASTER.md` §7, §8 còn `đ`, chờ commit `design(...)`.
- Sửa phiếu: Dependencies ghi đủ mã phiếu (file) và TASK-040; §5 `limit = 20`, fixture nơi bổ sung field không null của `Place`; §7 thêm ba mã; §11 Q5 cập nhật, thêm Q7 (`EXPENSE_ACTIVITY_INVALID`), Q8 (hậu tố tiền). §12 không đổi; `task-collision.sh` (`TASKS_DIR=specs/afp-app/docs/specs/tasks`) ra 15 file, khớp dòng Parallel.
- Ghi chú công cụ: `task-collision.sh` mặc định `TASKS_DIR=docs/specs/tasks`, chạy ở gốc repo này ra rỗng; phải truyền `TASKS_DIR`.
- Task-review TASK-029 lần 4 (22/12): PASS (mục L theo ngoại lệ Sang chốt). Spec commit `0c5574a`, DECISIONS `7fe6353` (repo spec).

## TASK-029: hậu tố tiền, chốt lại (22/12)

- Khi chuẩn bị `/implement-task` mới thấy travel-spec main đã có PR #122 (0641d02): TASK-029 kỳ vọng "đ", dep BUG-020 (PR #43 travel-connect, `money()` → "đ" theo MASTER §8). Ngược với lời chốt "₫" ở mục trên.
- Ghi nhận: Sang chốt "Giữ "đ" — Theo PR #122 đã merge và BUG-020 … mở PR spec mới chỉ mang các sửa không xung đột (limit=20, field fixture, ITINERARY_VALIDATION_FAILED, Q7). Implement chờ PR #43 merge." → lời chốt "₫" và hai commit local `0c5574a`, `7fe6353` (repo spec, nhánh `app/spec/chuyen-di-ui-mock`, chưa push) bỏ, không đưa lên. Dòng DECISIONS "₫" không vào main.
- Spec mới: nhánh `app/spec/task-029-sua-2` từ main e4ebd88, commit `994b9ae` (dep đủ mã phiếu + TASK-040, `limit = 20`, field fixture `Place`, `ITINERARY_VALIDATION_FAILED`, Q5, Q7). Collision vẫn 15 file.
- `/implement-task TASK-029` chờ PR #43 (BUG-020) merge; worktree `../tc-task-029`, nhánh `app/feat/task-029` (= origin/main 44f501e).

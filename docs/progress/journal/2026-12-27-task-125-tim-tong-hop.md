# 27/12/2026 · TASK-125 RD-04 Tìm tổng hợp (F-65)

Phiếu và các câu chốt: `2026-12-27-plan-6-man-rd.md`. Nhánh `app/feat/task-125`, `specs/` ghim `269396a`. Không treo luật nào ngoài quy ước không dữ liệu mẫu trong `lib/` đã ghi ở đó.

- Màn Tìm chạy trên dữ liệu mẫu, gắn ở `lib/core/di/sample_overrides.dart`; chỉ `main_dev.dart`, `main_staging.dart` import. Bản prod vẫn mở màn chờ.
- Hàng thẻ theo thứ tự ở export (Người dùng, Bài viết, Lịch trình, Địa điểm, …); nhóm trong "Tất cả" theo page spec.
- `ProfileSummary` không có cờ "là mình": màn so `accountId` với `searchMyAccountIdProvider`. Khi nối backend phải gắn mã tài khoản thật ở `data_overrides.dart`, nếu không dòng của chính mình sẽ có nút Theo dõi.
- Phụ đề bài viết mẫu là tên người đăng, lịch trình mẫu là "{n} ngày · {người đăng}" theo page spec; contract §2.2 ghi "tên nơi" và "{n} ngày". Màn chỉ hiện `subtitle` nên không phụ thuộc.

## Triển khai (27/12)
- Cỡ L. `test(TASK-125)` đỏ trước (`12e0deb`), `feat(TASK-125)` xanh sau (`2db257a`). 20/20 file đúng §12; đủ 24 TC có test.
- Hai test sửa trong `feat(` sau commit đỏ, không đổi giá trị kỳ vọng nào:
  - TC-T125-18 (`search_screen_test.dart`): thêm mở thẻ "Người dùng · 1" trước khi chạm "Theo dõi". Ở 360×640, chữ 130%, nhóm Người dùng của "quoc huy" đứng thứ 4 trong "Tất cả", dòng nằm ở y=669–801, dưới đáy khung cuộn (122–640), nên `find.text` không thấy. Nút vẫn có ở "Tất cả" (cùng `SearchHitRow`), TC-T125-22 đã phủ. Sau review thêm một lần `meetsGuideline` sau khi mở thẻ để còn kiểm vùng chạm của nút ở chữ 130%.
  - `search_controller_test.dart:271`: `pump()` thành `pump(1 ms)`. Bản gốc đỏ vì "A Timer is still pending": hẹn giờ làm mới 0 ms Riverpod đặt sau `invalidate`, không phải lịch sử tìm còn lộ. `build()` trả `SearchState()` mới, `_fetchHome`, `saveRecent`, `clearRecent` đều chặn theo `_session`.
- Gộp `origin/main` (`f5888e5`): một xung đột ở `app_vi.arb`, lấy `placeDetailKind` và ba khoá `placeDetailPhone*` của main (TASK-119), nối khoá `search*`, sinh lại `gen/` bằng `flutter gen-l10n`.
- Ledger: `CHECKLIST-TINH-NANG.md` (F-65, RD-04), `scripts/dashboard/data.mjs` (RD-04 thành "part", gỡ J17).

## Kiểm
- `flutter analyze` sạch. `flutter test --coverage --concurrency=4`: 2426 qua, 45 bỏ qua; toàn hệ 93,5%, tạo chuyến đi 96,5%, hồ sơ và xoá tài khoản 93,3%. File `search`: repository mẫu 100%, model 100%, controller 93,4%, màn 99,2%, dòng kết quả 98,6%; `sample_overrides.dart` 100%.
- `node scripts/dashboard/build.mjs --check`: không cảnh báo.
- Chưa có ảnh máy thật các khung 04, 04b, 04c, 04d, 04h đặt cạnh export (§10, rule 08): không có máy Android nối vào.

## Review: APPROVE, không BLOCKER, MAJOR
- Reviewer chạy lại thật và xác nhận cả hai lần sửa test hợp lệ (đo vị trí dòng, chạy lại bản gốc).
- MINOR 1 (journal), 2 (thêm `meetsGuideline` ở TC-18), 3 (chú thích sai cơ chế): đã xử lý.
- MINOR 4: phiếu ghi `Complexity: M` ở dòng 3 mà dòng 7 ghi cỡ L, cần sửa ở travel-spec; ảnh máy thật chưa có.
- Góp ý chưa làm: phím tìm trên bàn phím (`TextInputAction.search`) chưa có `onSubmitted`; lề `_gutter = 20` theo export, chưa dùng `AppSize.layoutGutter` (16).

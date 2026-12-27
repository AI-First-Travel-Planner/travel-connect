# 2026-12-27 · TASK-120 sửa hoạt động trên lịch thật (F-25, phiếu 2/2 của CH-051)

Phiếu nối các thao tác sửa đã dựng ở RD-57 (TASK-028, dữ liệu giả) vào `PUT …/itinerary/activities` (`itinerary-api.md` v0.13 §2.8) và `PATCH …/activities/{activityId}` (§2.9). Theo quyết định 24/12 (`2026-12-24-sua-lich-bang-put-activities.md`), không chờ route sửa riêng ở B-13.

## Quyết định khi viết phiếu

Ghi nhận: Sang chốt ba câu sau ngày 27/12. Không treo luật nào.

1. Đổi thứ tự (AC-LT-25.3 so với §2.8 "thứ tự = thứ tự `startTime`", CQ-IT-03): chọn "Ẩn nút, ghi handoff". Ở lịch thật, ẩn "Đưa lên trước" và "Đưa xuống sau" ở RD-57g. Thêm CQ-IT-03 vào `cr-drafts/HANDOFF-backend-lich-trinh-rd.md`. Giữ nguyên AC đã duyệt.
2. Hoàn tác (staging không có route hoàn tác, B-13): chọn "App giữ bản trước, PUT lại". App áp ngược đúng thao tác lên lịch hiện tại rồi gửi `PUT` với `version` mới. Nếu là cố định thì gọi `PATCH` ngược. Cái giá: nơi đã xoá được khôi phục sẽ có id mới, và máy chủ đánh dấu `isManuallyEdited` cho nơi đó.
3. Gợi ý giờ "Đổi sang HH:MM" (AC-LT-25.2, §3.4 không có `suggestedStartTime`): chọn "App tự tính". Dùng lại cách tính của TASK-028 FR-T028-3. Không có giờ hợp lệ thì không gợi ý.

## Sửa phiếu sau `/task-review` (BLOCKED, 27/12)

Ghi nhận: Sang chốt "ok sửa theo đề xuất, hoàn tác theo PRD" (27/12). Không treo luật nào.

- Hoàn tác theo `docs/rd-spec/PRD.md:431` ("hoàn tác là lưu lại bản lịch ngay trước đó"). App giữ bản chụp lịch trước lần sửa, kèm `version` mà lần lưu đó trả về. Bấm Hoàn tác thì gửi lại bản chụp với `version` đó. Nơi đã xoá mang `id = null`. Ai đó sửa lịch sau lần lưu này thì `version` lệch, máy chủ trả `409`, app xử lý như AC-LT-25.7. Cách này thay cho áp ngược thao tác ở mục 2 phía trên. Quyết định "app giữ bản trước, PUT lại" vẫn giữ. Cố định vẫn hoàn tác bằng `PATCH` ngược, với `version` của lần lưu đó.
- Làm theo các đề xuất của review:
  - TASK-107 chưa merge (chỉ có commit docs, `19c1f53` và `4ab40f0`), nên ghi là dependency loại `file`.
  - Khai nguồn `place.origin` là `docs/rd-spec/api-contracts/itinerary.md:553`, ngoài v0.13.
  - Ghi đúng một đường lưu: `SavedItineraryController.save`.
  - Lấy lịch mới nhất từ `savedItineraryProvider`.
  - Thêm các ca biên: thử lại `PATCH`, token cũ, lần đọc lại về muộn.
  - Khi máy chủ không gửi câu báo `409`, dùng `L10n.activityConflict`.
  - Ghi R-07.4 là phụ thuộc của B-11.

## Duyệt phiếu (27/12)

Ghi nhận: Sang chốt "duyệt, Q1 làm phiếu riêng, Q2 đồng ý, commit spec" (27/12).
- Phiếu TASK-120 đã duyệt, sau khi `/task-review` chấm lại ra PASS. Commit `spec(TASK-120)` ở travel-spec.
- Q1: menu giữ lâu RD-63i làm phiếu riêng, cấp số lúc viết, sau khi TASK-120 merge.
- Q2: đồng ý sửa giá trị kỳ vọng của TASK-051 TC-06 trong `test/features/itinerary/data/remote_itinerary_repository_test.dart`. Chỉ sửa ca patch chỉ có `isPinned`: ca này gọi `PATCH`, không còn trả `UnsupportedFailure`. Luật bị treo: hard rule #3 (`00-authority` §A, Type B do Sang nói ra), chỉ cho đúng ca này.

## Sang chốt §11 Q3 (27/12)
- Ghi nhận: Sang chốt "Q3 không khôi phục được" → nơi tự nhập (`origin` `user_manual`, `user_pinned`) đã xoá không khôi phục qua `placeId`; giữ §6 luật 7 (snackbar "Đã xoá" không kèm Hoàn tác) và TC-10 như phiếu. Không treo luật nào, không đổi mã. TC-14 không cần đo câu này nữa.

## Đổi số phiếu 119 → 120 (27/12)

Lúc commit spec thì thấy số TASK-119 đã dùng cho phiếu khác: "RD-06 hiện loại quán ăn và số điện thoại", travel-spec PR #163, đã merge, đang làm ở `app/feat/task-119`. Phiếu sửa hoạt động vì vậy đổi sang TASK-120. Chỉ đổi số, nội dung giữ nguyên. Mã FR đổi theo, từ `FR-T119-k` sang `FR-T120-k`.

## Triển khai (27/12)
- Cỡ L (luồng lịch trình, ngưỡng coverage 85%; đọc `place.origin` ngoài contract, §11 C). Nhánh `app/feat/task-120`, `specs/` ghim `269396a`.
- `test(TASK-120)` đỏ trước (`5ad85e1`): test import `domain/start_time_suggestion.dart` chưa có nên không biên dịch. `feat(TASK-120)` xanh sau (`ab797b0`).
- Trong `feat(` có sửa một dòng test của chính commit `test(`: `saved_itinerary_controller_test.dart:132` đổi `(undone! as Ok<ItineraryEdit>)` thành `... as Ok<ItineraryEdit>` vì bản cũ không biên dịch. Giá trị kỳ vọng (780, `isNull`, version 6) giữ nguyên.
- Đính chính dòng "dùng `L10n.activityConflict`" ở mục quyết định: `409` không kèm `messageVi` thì dùng `L10n.itineraryChangedElsewhere` (đúng FR-T120-6 và mã). `L10n.activityConflict` chỉ còn ở test cũ của bản giả, nơi luôn có `messageVi`.
- File ngoài §12: `activity_detail_sheets.dart` thêm `canReorder` (ẩn "Đưa lên trước", "Đưa xuống sau" trên lịch thật, AC-08); test mới `test/support/fake_server_itinerary.dart`; ledger `CHECKLIST-TINH-NANG.md`, `scripts/dashboard/data.mjs` (rule 13). Cùng lượt sửa dòng RD-56 và F-35 ở dashboard, checklist cho khớp TASK-031, 086 đã vào `main` (#114) và gắn B-26: phần ghi vết còn sót của TASK-031.
- Gộp `origin/main` (`eb74b59`), không xung đột.

## Kiểm
- `flutter analyze` sạch. `flutter test --coverage --concurrency=4`: 2375 qua, 45 bỏ qua; toàn hệ 93,3%, tạo chuyến đi 96,4%, hồ sơ và xoá tài khoản 93,3%.
- Coverage 4 file ở §8: `itinerary_save.dart` 100%, `activity_detail_controller.dart` 99,0%, `saved_itinerary_controller.dart` 100%, `remote_itinerary_repository.dart` 100%.
- `node scripts/dashboard/build.mjs --check`: không cảnh báo.
- TC-14 (staging): **chưa chạy**, bỏ qua vì máy này thiếu `STAGING_ID_TOKEN`, `STAGING_EDIT_TRIP_ID`. Q3 đã chốt ở trên nên TC-14 không cần đo nơi tự nhập.

## Review: CHANGES REQUESTED, không có BLOCKER trong mã
- MAJOR 1 (journal thiếu phần triển khai) và MINOR 1, 2: ghi ở hai mục trên.
- MINOR 3: thêm `PlaceOrigin.unknown` (có Hoàn tác) và `userPinned` (không có) vào TC-10 (c). Thử đột biến coi `unknown` như nơi tự nhập thì ca đỏ, rồi khôi phục mã.
- MINOR 4, để Sang biết, chưa sửa (đúng chữ FR-T120-5, AC-10): đổi chip thời lượng thì bản hoàn tác bị bỏ nhưng snackbar Hoàn tác cũ còn tới hết 5 giây, chạm không có gì; `expiresAt` tính từ lúc lưu xong, snackbar "Đã xoá" ở RD-63 hiện sau khi RD-57 đóng nên phần cuối có thể chạm mà không có gì.
- MINOR 5: chưa có ca chữ 130% cho hộp cảnh báo và nút "Đổi sang {giờ}"; component cũ, rủi ro thấp, chưa làm.

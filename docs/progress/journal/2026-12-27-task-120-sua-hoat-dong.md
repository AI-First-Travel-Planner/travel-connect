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

## Còn chờ Sang
- §11 Q3: nơi tự nhập đã xoá có khôi phục được qua `placeId` không. Đo bằng TC-14 khi làm phiếu.

## Đổi số phiếu 119 → 120 (27/12)

Lúc commit spec thì thấy số TASK-119 đã dùng cho phiếu khác: "RD-06 hiện loại quán ăn và số điện thoại", travel-spec PR #163, đã merge, đang làm ở `app/feat/task-119`. Phiếu sửa hoạt động vì vậy đổi sang TASK-120. Chỉ đổi số, nội dung giữ nguyên. Mã FR đổi theo, từ `FR-T119-k` sang `FR-T120-k`.

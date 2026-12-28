# 2026-12-28 · TASK-049 · Sửa phiếu sau review

## Quyết định

- Ghi nhận: Sang chốt "CHỐT" theo đề xuất của `/task-review` → mục "Chia sẻ chuyến đi" ở menu lịch trình RD-63 để phiếu nhỏ ngay sau, TASK-049 chỉ mở tấm từ RD-11. Không treo luật.

## Đã làm

- `/task-review` 28/12: NEEDS-FIX, không có BLOCKER. Sửa ở travel-spec nhánh `app/spec/task-049-sua-sau-review` (chồng trên nhánh TASK-050, PR #190), commit af2486d, PR https://github.com/AI-First-Travel-Planner/travel-spec/pull/191 (Sang duyệt: "ok commit, push và mở PR luôn").
- 28/12: PR #191 đã merge vào nhánh của #190 chứ không vào `main`; mở lại cùng commit ở https://github.com/AI-First-Travel-Planner/travel-spec/pull/192, đã merge vào `main` (`97f1a3f`).
- Màn log lắc máy (dev, staging) che `linkToken` nhưng để lộ token qua `linkUrl`: thêm việc che `linkUrl`, `caption` vào phiếu (AC-15, TC-15). Hiện chưa lộ gì qua đường này vì app chưa gọi API chia sẻ.
- Chuyến đang chia sẻ mà mất lịch trình: AC-05 giữ mức máy chủ trả thay vì "Riêng tư", thêm AC-16, TC-17.
- Thêm AC-13, AC-14, TC-14, TC-16 cho `404 TRIP_NOT_FOUND`, `409 COMMUNITY_SHARE_PRIVATE`; thêm SP-29.
- Bỏ ba file package khỏi §12 vì TASK-041 đã ghim `share_plus`; còn 23 file. Cỡ L theo rule 11.

## Còn lại

- Phiếu nhỏ chưa cấp số: nối RD-63 vào tấm Chia sẻ. Cần Sang phán Type B cho ca ở `itinerary_server_screen_test.dart` đang kỳ vọng màn chờ RD-14.

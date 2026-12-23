# 2026-12-23 · TASK-052 RD-63 Lịch từng ngày theo artboard (cỡ M)

## Quyết định
- Yêu cầu: "update UI RD-63".
- Sang chốt: cỡ **M**, viết phiếu FRS qua `/task-write` rồi `/task-review`. Không treo luật nào (M giữ #1, chỉ được gộp test và code một commit theo rule 11).
- Sang chốt: commit RD-01 (`662b3df`, nhánh `app/tweak/rd-01-trang-chu`) trước, RD-63 làm ở nhánh mới `app/feat/rd-63-lich-tung-ngay` tách từ `origin/main`, trong worktree riêng `.claude/worktrees/rd-63`. Lý do: thư mục chính đang có thay đổi RD-62 của một phiên khác.
- Sang chốt: cột trái dòng hoạt động (quãng đường, phương tiện) do **TASK-052 đọc từ `Day.legs` thật** của `GET itinerary` (`itinerary-api.md` v0.11 §3.6 `distance`, `transportMode`), thiếu thì "chưa xác định". TASK-030 giữ phần chạm chặng mở RD-58 và đổi phương tiện. Không thêm dữ liệu giả vào `lib/`.
- Sang chốt: **TASK-052 đặt nút cộng nổi** đúng artboard, chạm mở tấm thêm hoạt động đang có. TASK-032 thay nội dung bằng menu RD-63l.

## Nguồn
- `specs/afp-design/app/pages/rd-63-lich-tung-ngay-tuy-chinh.md` · export `rd-63-lich-tung-ngay-tuy-chinh.png`, `@states.png`
- Đối chiếu trước: `2026-12-22-doi-chieu-ui-artboard-rd.md` dòng RD-63, RD-63e

## Việc kèm
- TASK-030, TASK-032: thêm dòng con trỏ sang TASK-052 trong cùng PR spec.

## Duyệt phiếu (23/12)
- `/task-review` lần 1 NEEDS-FIX (F: thiếu AC/TC cho "Thêm mô tả", menu ba chấm · I: cờ `hasLegIn` mâu thuẫn §6 luật 4 · M: `pubspec.yaml` ngoài §12); đã sửa, lần 2 PASS.
- Sang chốt Q1: menu ba chấm đủ bốn mục như design; Chi phí ước tính, Chia sẻ chuyến đi, Thành viên mở màn chờ (RD-64, RD-14, RD-13); "Quản lý chuyến đi" mở RD-31, ẩn khi nhánh server không có `localTrip`.
- Sang chốt Q2: hiện ô "Thêm mô tả", chạm báo snackbar "Chưa thêm được mô tả. Tính năng sẽ có ở bản sau."
- Sang chốt Q3: quãng đường ghi theo artboard ("0.6 km", dấu chấm).
- Sang duyệt phiếu: commit `spec(TASK-052)`, push, mở PR travel-spec.

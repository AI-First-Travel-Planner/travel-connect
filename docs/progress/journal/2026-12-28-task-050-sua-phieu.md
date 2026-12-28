# 2026-12-28 · TASK-050 · Sửa phiếu sau review

## Quyết định

- Ghi nhận: Sang chốt "theo đề xuất" cho hai câu hỏi của `/task-review`:
  1. Giữ dòng "Sửa bài đăng" trong tấm Chia sẻ dù RD-60 đã vào `main` (TASK-090, TASK-109) → tiếp tục treo **rule 08 luật cứng UI #1** cho riêng dòng này. Thay điều kiện "tới khi có RD-60" ở `2026-12-22-phieu-rd22-rd14.md`, "Quyết định lượt 4".
  2. Giữ dòng phụ "Nên tắt tới khi bạn đi về" làm lời nhắc của AC-CD-48.4. Không treo luật.

## Đã làm

- `/task-review` 28/12: NEEDS-FIX, không có BLOCKER. Sửa ở travel-spec nhánh `app/spec/task-050-sua-sau-review`, commit 0f55fab, PR https://github.com/AI-First-Travel-Planner/travel-spec/pull/190 (Sang duyệt mở PR: "OK").
- Sửa: AC-06 loại trừ `409`, `404`; thêm AC-11, TC-14; TC-10 map sang AC-11 (giá trị kỳ vọng giữ nguyên); thêm SP-28 vào TEST_PLAN; cập nhật số dòng nguồn, `share.md` v0.2, danh sách đụng file.

## Còn lại

- Phiếu sau, chưa cấp số: menu ba chấm trên bài của mình ở RD-60 ("Sửa bài đăng", "Ai xem được") và dòng "Xem bài đăng" trong tấm Chia sẻ.
- TASK-049 chưa có mã và viết từ 22/12: rà lại trước khi code (lối vào từ menu RD-63 nay đã có, đang mở màn chờ). SP của TASK-049 cũng chưa có trong TEST_PLAN.

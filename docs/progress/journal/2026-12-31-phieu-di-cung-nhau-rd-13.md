# 31/12/2026 · Phiếu Đi cùng nhau (RD-13, F-45), sửa chỗ còn sót

Sang giao: "viet phieu lam chuc nang di cung nhau", rồi "viet phieu khop voi ma da co o nhanh do".

## Ghi nhận (Sang chốt 31/12/2026)

| Việc | Chốt | Luật bị treo |
|---|---|---|
| Phiếu so với mã | Viết khớp với mã đã có ở nhánh `app/feat/noi-di-cung-nhau-rd-13` (PR #369) | Thứ tự phiếu trước, mã sau (#1, theo `00-authority` §A) |
| Cách tách | "5 phiếu theo luồng": 230 vai trò, rời chuyến · 231 thành viên · 232 mời, duyệt · 233 tham gia, lời mời của tôi · 234 nhóm trò chuyện | Trần endpoint, file của `/task-write` |
| Chỗ mã chưa đúng | "Ghi hành vi đúng, kèm danh sách phải sửa" | Không |
| Làm tiếp | "CODE va PR luon cho anh khoi test local chi khi conflict thi moi sua thoi con lai anh test tren staging" | Chạy test trên máy; `/task-review` PASS trước khi code (rule 11) |

## Kết quả

- Năm phiếu TASK-230 đến 234, chuỗi CH-230-di-cung-nhau, thay TASK-037: travel-spec PR #313. `/task-review` chưa chạy.
- Đối chiếu phiếu với mã thấy bảy chỗ chưa đạt, sửa ở `bugs/BUG-063.md` (PR #376, xếp chồng lên #369).
- Theo contract, khác PRD: vào chuyến mặc định là Người xem, chỉ Trưởng nhóm mời (AC-CD-45.2); tên "Trưởng nhóm" thay "Chủ chuyến".

## Merge

- Ghi nhận: Sang chốt 31/12/2026 "ok, merge 376 rồi 369 và 313 luôn đi" → merge theo thứ tự đó, không chờ test, review và `/task-review`; "ok" cũng là duyệt chỗ đặt mã `lib/core/shared/trip_members/`, `lib/features/trip_collab/` (B-11 đóng).
- Sau đó: ghim `specs/` b6ea455, dashboard và checklist đổi từ TASK-037 sang TASK-230 đến 234, rule 03 thêm `trip_collab`.

## Còn lại

- Chưa có phiếu: mời từ RD-08, mở app bằng link mời, cuộc nhóm trong danh sách RD-03 (TASK-137).
- Thử staging: SP-73, 74, 75 trong `TEST_PLAN.md` của PR #313.

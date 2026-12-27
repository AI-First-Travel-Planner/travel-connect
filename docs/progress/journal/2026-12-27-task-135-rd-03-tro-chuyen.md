# 27/12/2026 · TASK-135 · RD-03 danh sách trò chuyện, tìm, nhắn tin mới

Yêu cầu: "Vẽ màn RD-03 cộng đồng cho anh lên task đi". RD-03 thuộc kế hoạch 6 màn (`2026-12-27-plan-6-man-rd.md`), chia ba phiếu TASK-135, 136, 137 thành chuỗi `CH-135-tro-chuyen`.

## Căn cứ

- `/v3/api-docs` staging ngày 27/12 (71 route): không có route `chat`, `conversation`, `message` nào ngoài `assistant/messages` của RD-28.
- `docs/rd-spec/api-contracts/chat.md` v0.1-draft: có §2.1 danh sách, §2.2 mở nhắn riêng; không có endpoint tìm, không có danh sách người để nhắn.
- Page spec `rd-03-tro-chuyen.md`, prototype `spikes/design/man-03.js`.

## Lời chốt

Ghi nhận: Sang chốt bốn đề xuất ngày 27/12/2026, không treo luật nào thêm ngoài lời chốt dữ liệu mẫu cho 6 màn (journal kế hoạch 6 màn, mục 1):

1. **Tìm (RD-03m)**: "Cổng có hàm tìm, ghi handoff". `ChatRepository` có `search(q)` chạy trên dữ liệu mẫu; phần contract thiếu ghi vào `cr-drafts/HANDOFF-backend-tro-chuyen.md`.
2. **"Nhắn cho ai?" (RD-03l)**: "Dữ liệu mẫu cộng đồng". Người từ `mockPeople`, theo dõi theo `communityInteractionsProvider`, cộng người trong các cuộc mẫu; bỏ người chặn nhau và chính mình.
3. **Chạm một cuộc**: "Màn chờ tới khi có 136". Mở màn chờ `RD-03b`.
4. **Số phiếu**: "TASK-135 trước". Viết, tự chấm TASK-135; Sang duyệt rồi mới viết 136, 137.

## Phiếu

- TASK-135 ở `travel-spec` nhánh `app/spec/task-135-rd-03-danh-sach`. `/task-review` (phiên chấm riêng) vòng 1 NEEDS-FIX bảy lỗi, đã sửa; vòng 2 PASS. Chờ Sang duyệt. Chưa commit, chưa code.
- Handoff `cr-drafts/HANDOFF-backend-tro-chuyen.md` và dòng BLOCKERS B-27, chờ Sang duyệt.
- Cỡ L theo rule 11 (24 file, vượt trần 12 của cỡ M).

## Duyệt

Ghi nhận: Sang duyệt phiếu TASK-135 và handoff ngày 27/12/2026 ("duyệt, commit rồi mở hai PR") → commit `spec(TASK-135)` ở travel-spec, mở PR travel-spec và PR travel-connect (journal, handoff, BLOCKERS B-27). Không treo luật nào. Bước kế: merge PR spec, ghim submodule `specs/`, rồi `/implement-task TASK-135`; viết TASK-136, 137 sau.

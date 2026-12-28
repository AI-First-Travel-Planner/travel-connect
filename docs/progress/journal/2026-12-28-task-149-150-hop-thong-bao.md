# 28/12/2026 — TASK-149, 150: nối API hộp thông báo, đọc, số chưa đọc

## Yêu cầu
Sang: "nối api Hộp thông báo, đánh dấu đã đọc, số chưa đọc".

## Đã kiểm
- Staging `/v3/api-docs` (28/12) có `GET /notification/notifications`, `POST …/{notificationId}/read`, `POST …/read-all`, `GET /notification/unread-count`. Schema `NotificationResponse`, `ReadAllResponse`, `UnreadCountResponse` khớp `notification-api.md` v0.1 (signed) §2.1–2.4, §3.1. Không chạm contract.
- Spec ghim `ac89b76` chưa có phiếu nào nhận việc này. RD-05 và chuông Trang chủ đang đọc thông báo tính trên máy (`AppState.feed`).

## Sang chốt (28/12)
- Cỡ L, viết phiếu trước (rule 11): 4 endpoint, vượt trần M. Không treo luật nào.
- Chạm một thông báo thì gọi đọc một rồi mở đích đã có màn. Theo contract đã ký, các đích là `plan_options` → RD-62, `profile` → RD-08, `post` → RD-10. `kind` lạ hoặc `available = false` thì chỉ đánh dấu đã đọc.
- Thẻ Lời mời, Yêu cầu, nút nhận lời mời, nhập mã: giữ sau cờ `uncontractedNotices` (BUG-007).
- Tách chain CH-149-hop-thong-bao: TASK-149 (RD-05: danh sách, đọc một, đọc hết) → TASK-150 (chuông: số chưa đọc, `blocks`).

## Còn chờ
- ~~TASK-149 §11 Q1~~. Đã chốt, xem dưới.

## Sang chốt (28/12, lượt sau)
- Q1: "Bỏ Hoàn tác khi đã gọi máy chủ". Đã gọi read-all thì snackbar chỉ có "Đã đọc hết". Chỉ đọc hết dòng tính trên máy thì giữ Hoàn tác. Không treo luật nào. Page spec RD-05 cần commit `design(rd-05)` riêng để ghi lại.
- Chấm lại vòng 3 rồi mới commit `spec(TASK-149, TASK-150)`, push và mở PR travel-spec.

## Kết quả
- `/task-review` vòng 3: TASK-149 PASS, TASK-150 PASS. Bản chấm là `e342c30`.
- PR spec: travel-spec #185 (`app/spec/task-149-150`) đã merge thành `4eca125`; travel-connect ghim spec `4eca125` ở PR #173.
- Bước sau: `/implement-task TASK-149` ở phiên riêng. TASK-150 làm sau khi 149 merge. Đến 28/12 chưa có commit mã nào của hai phiếu trên `main`.

## Đổi số
- Lúc đầu đặt TASK-148, 149. Trong lúc review, `travel-spec` main đã có `6b152b5 spec(TASK-148)` (Đã lưu, RD-36m). Vì vậy hộp thông báo thành TASK-149, chuông thành TASK-150. Nhánh spec dựng lại từ `6b152b5`. Bảng kanban đã báo `stop` cho lần báo nhầm TASK-148 của phiên này.

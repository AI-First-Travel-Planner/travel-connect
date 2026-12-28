# HANDOFF backend · Trợ lý La Cà (RD-28)

> Trạng thái: **chờ Sang duyệt**. Đối chiếu OpenAPI staging `/v3/api-docs` ngày 27/12/2026 với `docs/rd-spec/PRD.md` FR-LT-37, 38, 39 và design `specs/afp-design/app/pages/rd-28-tro-ly-ai.md`. App ẩn các phần dưới (Sang chốt 27/12, journal `2026-12-27-task-121-122-tro-ly-la-ca.md`; TASK-121, TASK-122), mở lại khi có API.

## Staging đã có, nối ở TASK-121, TASK-122
`POST /api/app/v1/assistant/messages` · `GET /api/app/v1/assistant/messages/{messageId}` · áp đề xuất bằng `PUT /api/app/v1/itinerary/trips/{tripId}/itinerary/activities` (`validUntil`, `lodgingOptions`). Theo `assistant-api.md` v0.2.

## Staging còn mà PRD đã bỏ

| # | Việc | Nguồn | App làm gì |
|---|---|---|---|
| 1 | Bỏ giới hạn lượt trợ lý mỗi ngày: `GET /assistant/quota`, `429 ASSISTANT_QUOTA_EXCEEDED`, 30 lượt mỗi ngày | PRD FR-LT-39 Won't (Sang chốt 23/12, journal `2026-12-23-plan-noi-backend-luong-chuyen.md`); MASTER §5 | Không gọi `/quota`, không hiện số lượt. Gặp `429` thì khoá ô nhập trong lượt mở màn này và hiện `messageVi` |

Trần 60 lần gọi AI mỗi ngày (contract §3.5) là chống lạm dụng, không phải hạn mức hiện cho người dùng. Sang quyết giữ hay bỏ.

## Staging chưa có

| # | Cần gì | Nguồn | Mức | App hiện khi thiếu |
|---|---|---|---|---|
| 2 | Lưu cuộc trò chuyện, danh sách, mở lại, xoá, khôi phục (nháp `docs/rd-spec/api-contracts/assistant.md` §2.1, 2.3, 2.5) | FR-LT-37 AC-LT-37.1, 37.7; RD-28i | Should | Không có nút "Các cuộc trò chuyện". Mở từ chuyến luôn là cuộc mới; rời màn là mất cuộc (contract v0.2 §3.2) |
| 3 | Gửi ảnh để hỏi (nháp `assistant.md` §2.2, field ảnh) | FR-LT-37 AC-LT-37.2; RD-28c | Should, cần CR | Không có nút ảnh, không có gợi ý "Ảnh này chụp ở đâu?" |
| 4 | Ghi nhớ sở thích, "Nhớ cho lần sau" (nháp `assistant.md` §2.8–2.10) | FR-LT-38; RD-28h | Could, cần CR | Đã có ở `HANDOFF-backend-cai-dat.md` mục 4. Ẩn tấm "Trợ lý La Cà" |
| 5 | Gợi ý hỏi tiếp dạng nút ở tin cuối, nút đi tiếp "Tìm cách gần hơn", "Tìm cách rẻ hơn" | Design RD-28 "Các loại trả lời" | Could | Không hiện |

## Việc phía app khi có API
- Mục 2, 3: phiếu mới cho RD-28i, RD-28c; cần ghim lại `assistant-api.md` bản có các route này.
- Mục 1: nếu backend bỏ `429` thì gỡ nhánh khoá ô nhập ở `assistant_chat_controller.dart` (TASK-121 FR-T121-5).

# 2026-12-17 · Contract nhóm C: quyết định của Sang

Người chốt: Sang (chủ dự án), 17/12/2026, trả lời câu hỏi chốt trong phiên viết contract nhóm C.
Luật treo: không có. Các quyết định nằm trong phạm vi bản nháp contract RD, chưa chạm contract đã ký.

| Mã | Quyết định | Ảnh hưởng |
|---|---|---|
| CQ-C07 | Tối ưu lịch (FR-LT-34) tất định, không dùng AI, không trừ hạn mức | `optimize.md` giữ `calls_ai: no` |
| CQ-C13 | Viết `media.md` sau nhóm D, dùng chung cho ảnh trợ lý, quét hoá đơn, ảnh nhật ký | `assistant.md` giữ `attachments`, chờ `media.md` |
| CQ-C14 | Câu hỏi trợ lý tối đa 1.000 ký tự; hạn 60 giây; mỗi cuộc một câu chờ; đề xuất sửa lịch hết hạn sau 24 giờ | `assistant.md` bỏ dấu chờ xác nhận |
| CQ-C15 | `note` của hoạt động không gửi AI; tối đa 100 điều ghi nhớ | Như trên |

Thứ tự việc tiếp theo: viết nhóm D (FR-CD-40 đến 57), rồi `media.md`.

Chưa quyết, vẫn mở: CQ-C01 đến C06, C08 đến C12 (tạm theo bản nháp); các phiếu CR cho nhóm B, C; có mở PR `(ecosystem)` cho `TECH-ARCHITECTURE.md` không.

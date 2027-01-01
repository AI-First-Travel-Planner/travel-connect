# 31/12/2026 · TASK-227 RD-22 sửa, xoá khoản chi, gắn nơi trong lịch

- Ghi nhận: Sang chốt "code TASK-227 rồi mở PR luôn đi", theo cách chốt cùng ngày: không chạy test trên máy, Sang thử trên staging → treo thứ tự TDD (test đỏ trước), phần kiểm trên máy của rule 05 và DoD rule 04 cho phiếu này. Test vẫn viết kèm.
- Biểu mẫu thêm và sửa dùng chung `ExpenseFormScreen`; xoá có hỏi xác nhận, không Hoàn tác (Sang chốt 31/12).
- Xung đột khi hai người cùng sửa: đọc lại cả tab, giữ ô mình đã đổi, không tự gửi lại.
- Khác phiếu §12: phản hồi xoá đọc thẳng `summary`, không thêm DTO, nên không đụng `expense_dto`, `expense_mapper`.

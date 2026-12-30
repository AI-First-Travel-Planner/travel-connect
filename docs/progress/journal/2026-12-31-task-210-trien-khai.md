# 31/12/2026 · TASK-210 Lên lịch qua chat với La Cà (CR-024 phần 1)

- Ghi nhận: Sang giao "APP cập nhật API cho anh" kèm thông báo CR-024 → viết phiếu, soát PASS, làm mã trong cùng phiên khi PR spec (travel-spec #295) chưa merge (treo #1 phần spec đã vào `main`).
- App đọc `tripDraft` ở cuộc hỏi chung; `isReady = true` thì tự mở RD-31 điền sẵn, mỗi câu trả lời một lần; quay lại chat có nút "Xem lại thông tin chuyến". App không tự tạo chuyến.
- RD-31 mở từ La Cà có hình La Cà và bong bóng nhắc; chạm hoặc bắt đầu sửa thì bong bóng ẩn. Nền bong bóng là `primaryContainer`, vì trắng trên thẻ trắng thì chìm.
- Phần 2 của CR-024 (cuộc La Cà theo chuyến) ở TASK-208, 209, không làm ở đây.
- Review mã lượt một: REQUEST CHANGES, hai điểm. Câu trả lời về lúc chat đang đóng vẫn mở RD-31; ngày có tháng 13 hoặc 00 vẫn được nhận. Viết ca tái hiện thấy đỏ rồi sửa (`14f85bda`). Lượt hai (`719874a5`, đã gộp `main`): APPROVE.
- Build tại máy cần `-P kotlin.incremental=false`; không có cờ này thì hỏng ở cache Kotlin của các plugin.
- Kiểm: xem mục Bằng chứng của PR. TC-T210-13 (staging) cần token, SP-64 cần máy thật: chưa chạy. Chưa chạy test toàn bộ, chưa đo coverage.

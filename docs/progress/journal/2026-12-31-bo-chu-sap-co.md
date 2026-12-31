# 31/12/2026 · Bỏ chữ "Sắp có" trong app

- Ghi nhận: Sang chốt "bo cac chu sap co roi build lai ban 44", rồi nói rõ "chi an chu sap co thoi" → chỉ bỏ chữ, giữ nguyên các dòng và tab; build staging số 44. Treo hard rule #1 (`00-authority` §A, cỡ S, không viết phiếu).
- Câu này thay phần nhãn "Sắp có" chốt cùng ngày ở `2026-12-31-cai-dat-ro-rang.md`. Kỳ vọng test cũ trái câu chốt đổi theo (treo #3, chỉ trong phạm vi này).
- Cỡ S vì: Sang nêu tại chỗ, hai màn có sẵn, không chạm contract, không có dấu hiệu L.

## AC (EARS)

1. WHEN mở Cài đặt THE SYSTEM SHALL vẫn hiện Tiền tệ, Tự động dịch bài viết, Dùng khi mất mạng, Đóng góp địa điểm, Góp ý và báo lỗi ở dạng mờ, không bấm được, không kèm chữ; trình đọc màn hình đọc tên dòng là nút đang tắt.
2. WHEN mở tab Kỷ niệm hoặc Ghi chú của chuyến THE SYSTEM SHALL hiện trạng thái rỗng của tab, không kèm nhãn; vẫn đủ bốn tab, không có ô nhập.
3. THE SYSTEM SHALL không còn chữ "Sắp có" ở màn nào.

## Ghi chú

- B-19 và B-35 vẫn mở: năm dòng mờ và hai tab rỗng phải có chức năng hoặc ẩn trước khi nộp Play.
- Không chạy test trên máy (rule 05, Sang chốt 31/12); chỉ `dart analyze`.

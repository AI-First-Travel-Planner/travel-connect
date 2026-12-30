# 31/12/2026 · TASK-196 Danh sách trò chuyện bằng dữ liệu thật (RD-03)

- Ghi nhận: Sang chốt "Viết phiếu rồi làm luôn" → viết phiếu, soát độc lập PASS ở lượt hai, làm mã trong cùng phiên khi PR spec chưa merge (treo #1 phần spec đã vào `main`).
- Ghi nhận: Sang chốt "Mở ở tin mới nhất" khi chạm một tin tìm được; nhảy đúng tin là phiếu sau (dashboard J53).
- Ghi nhận: Sang chốt "Giữ một phiếu, cho vượt" trần 24 file.
- Ghi nhận: Sang chốt "Cho sửa bốn ca này" (TC-T135-15, 16, ca mở lại tấm chọn người, TC-T135-22) và "Cho đổi ca này" (TC-T135-21) → đổi kỳ vọng năm ca (treo #3, chỉ năm ca này).
- Danh sách, tìm, "Nhắn cho ai?" nối staging ở dev, staging; prod giữ màn chờ. Bản mẫu chuyển sang `test/`. Bảng log che thêm `q`, nên cũng che từ khoá tìm địa điểm.
- Trở về màn thì lấy lại đúng số dòng đã tải rồi thay toàn bộ, không ghép với bản cũ, để cuộc vừa mất không sót lại.
- Sau commit đỏ có sửa cách so sánh ở năm ca mới, giữ nguyên giá trị kỳ vọng.
- Review mã độc lập lượt một (`84d08cf3`): REQUEST CHANGES, hai điểm. Tấm chọn người kẹt vòng quay khi đang tải trang tiếp mà mở cuộc và đọc lại đều hỏng: viết ca tái hiện thấy đỏ rồi sửa. Thêm ca giữ chỗ đang cuộn (AC-T196-3), mã vốn đã đúng.
- Review lượt hai (`0cf5774e`, đã gộp `main`): APPROVE. Để lại hai góp ý không chặn: hết phiên lúc tấm chọn người đang mở mà đọc lại hỏng thì danh sách cũ hiện thoáng qua; tìm khi ở thẻ "Nhóm" rồi quay lại thì vài ảnh thành chữ tắt.
- Kiểm: xem mục Bằng chứng của PR. TC-T196-23 cần token, SP-59 cần hai máy: chưa chạy.

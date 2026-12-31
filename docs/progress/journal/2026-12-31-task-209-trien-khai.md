# 31/12/2026 · TASK-209 các dòng La Cà theo chuyến ở Trò chuyện (RD-03)

- Ghi nhận: Sang chốt "để phiên kia làm nốt #322, em làm TASK-209" → gộp nhánh TASK-208, sau đó gộp `main` khi #322 đã merge.
- Mở La Cà từ Trò chuyện đi qua màn bọc `lib/app/trip_assistant_screen.dart`: tự giữ lịch của chuyến để áp đề xuất, kể cả khi rời màn lúc đang lưu.
- Ghi nhận: Sang chốt "Cho sửa ba chỗ" → sửa test màn bọc viết sai so với phiếu (hard rule #3): chữ "Đề xuất thay đổi" lúc lịch chưa tải (TASK-208 §6 quy tắc 11), không cấm "Chỗ ở: chưa xác định" ở RD-63, lỗi lịch về sau tin cũ. Mã không đổi theo test.
- Review độc lập lượt một (`3cc41e33`): REQUEST CHANGES. Tìm hoặc đổi thẻ thì các dòng tải lại từ đầu và thu về ba dòng; làm mới ở thẻ khác gọi máy chủ hai lần. Viết ca thấy đỏ (`596e0b7e`) rồi sửa (`99e5a718`). Lượt hai (`99e5a718`): APPROVE.
- Thêm ngoài phiếu: kéo xuống ở "Chưa đọc", "Nhóm" mà chỉ phần chuyến hỏng thì không báo, vì phần đó đang không hiện.
- Kiểm: xem mục Bằng chứng của PR. Chưa chạy: TC-T209-20 có token, SP-63 (máy thật), coverage.

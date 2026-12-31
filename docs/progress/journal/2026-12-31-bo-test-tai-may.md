# Bỏ test tại máy, thử trên staging (31/12/2026)

- Ghi nhận: Sang chốt "CODE va PR luon cho anh khoi test local chi khi conflict thi moi sua thoi con lai anh test tren staging" → code xong mở PR luôn, không chạy `flutter test` tại máy; chỉ sửa khi có xung đột. Sang thử trên bản staging.
- Treo: rule 05, phần test phần thay đổi và phần chạy cả bộ khi build để giao; #2 thứ tự TDD (`00-authority` §B). Giữ: sửa bug vẫn kèm một test tái hiện; PR, DEPLOYS ghi rõ "chưa chạy test".
- Áp dụng ngay cho bản 1.0.0+37: dừng lượt test toàn bộ trước khi chạy.
- Chưa sửa rule 05: chờ Sang nói áp dụng cho mọi phiên hay chỉ phiên này.

# Bỏ test tại máy, thử trên staging (31/12/2026)

- Ghi nhận: Sang chốt "CODE va PR luon cho anh khoi test local chi khi conflict thi moi sua thoi con lai anh test tren staging" → code xong mở PR luôn, không chạy `flutter test` tại máy; chỉ sửa khi có xung đột. Sang thử trên bản staging.
- Treo: rule 05, phần test phần thay đổi và phần chạy cả bộ khi build để giao; #2 thứ tự TDD (`00-authority` §B). Giữ: sửa bug vẫn kèm một test tái hiện; PR, DEPLOYS ghi rõ "chưa chạy test".
- Áp dụng ngay cho bản 1.0.0+37: dừng lượt test toàn bộ trước khi chạy.
- Ghi nhận: Sang chốt tiếp "ok, sửa rule 05 rồi merge luôn #371 đi" → rule 05 đổi trong cùng PR, áp dụng mọi phiên. Bản lên Google Play vẫn chạy cả bộ như cũ, vì câu chốt chỉ nói staging. Vẫn viết test, chỉ không chạy trên máy.

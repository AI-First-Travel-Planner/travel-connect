# 31/12/2026 · TASK-208 La Cà mở lại tin cũ theo chuyến (RD-28)

- Ghi nhận: Sang chốt "merge xong thì làm TASK-208 luôn" → làm mã sau khi travel-spec #294 và PR #318 đã vào `main`; dừng ở PR, chờ Sang xem.
- Ghi nhận: Sang chốt "Chỉ còn nút khi còn dùng được" → đề xuất cũ chỉ còn Đồng ý, Giữ nguyên khi version của lịch chưa đổi; hết dùng được thì ghi "Đề xuất trước đó".
- Tin cũ tải tiếp khi cuộn gần đầu, tin đang thấy đứng yên. Câu đang dở được chờ tiếp, tối đa 75 giây.
- Thanh báo "Thử lại", "Hoàn tác" đóng khi rời màn, gồm cả hỏi chung ngoài chuyến (cố ý: nút trỏ về màn đã đóng).
- Review độc lập lượt một (`3aefc80f`): REQUEST CHANGES. Mất mốc tin cũ (404) lúc đang gửi thì app gọi lại liên tục; thiếu ca TC-T208-5. Viết ca thấy đỏ rồi sửa, kèm hai lỗi nhỏ: tin cũ về giữa lúc cuộn làm dừng sai chỗ, câu đang dở bị coi là đề xuất cũ.
- Review lượt hai (`f554b50d`): APPROVE. Lượt ba, phần gộp `main` có #310, #324, #321 (`ac2c0219`): APPROVE.
- Ghi nhận: Sang chốt "gộp nốt main, soát đạt thì merge #322" → merge khi chưa chạy test cả bộ, chưa đo coverage.
- Chờ Sang quyết: mở bàn phím che tin mới nhất, có từ TASK-121, phiếu không nêu nên giữ nguyên.
- Build ở ổ D hỏng vì kho gói nằm ổ C (Kotlin "Could not close incremental caches"); build ở worktree trên ổ C thì đạt.
- Kiểm: xem mục Bằng chứng của PR. TC-T208-21 (staging, không token) đạt. Chưa chạy: TC-T208-22 (cần token staging), SP-62 (máy thật).

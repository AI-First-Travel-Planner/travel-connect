# 2027-01-01 · Bỏ phiếu cho nhóm nối API còn lại

Ghi nhận: Sang chốt 01/01/2027, nguyên văn: "moi cai 1 session lam nhanh test it thoi", sau đó "bo phieu het, code luon cho nhanh".

- Áp dụng: TASK-237 (gắn, gỡ chuyến cho bài check-in), TASK-238 (xem Kỷ niệm), TASK-239 (tắt thông báo cuộc trò chuyện), TASK-240 (gửi nơi, bài cho nhiều người), TASK-241 (xoá gợi ý chưa xếp giờ), TASK-199 (tin tức thì, dùng phiếu đã có, không chấm lại).
- Luật được treo: hard rule #1 và bước `/task-write`, `/task-review` của rule 11, theo `00-authority` §A. Mỗi việc ghi 3 đến 6 dòng AC (EARS) vào journal riêng trước khi code.
- Không đổi: mỗi việc một PR vào `main`, không tự merge; contract, kiến trúc, quyền riêng tư theo `00-authority` §D.
- TASK-199: Sang duyệt ADR-AP-06 cùng ngày, xem `2027-01-01-task-199-tin-tuc-thi.md`.

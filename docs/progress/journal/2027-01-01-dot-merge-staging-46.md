# 01/01/2027: merge bảy việc bàn giao, build staging 46

> Ghi nhận: Sang chốt "dieu phoi cac phien kia xong thi tu test. tu PR va merge PR, sau khi merge het thi build staging 46 cho anh" → chạy test phần thay đổi trên máy, merge khi đạt; treo phần "không chạy test trên máy" và "merge khi Sang nói" của rule 05 cho đợt này.

## Đã merge

| PR app | Việc | PR spec | Test phần thay đổi |
|---|---|---|---|
| #397 | TASK-192, ảnh nơi ở Check-in | #318 | 360 + 125 ca đạt |
| #401 | TASK-236, bài của mình ở RD-10 | #316 | 1992 ca đạt, 4 ca đỏ sẵn trên `main` (BUG-066) |
| #403 | TASK-235, dán link mở chuyến | #317 | 321 ca đạt |
| #398 | TASK-197, thao tác trên tin nhắn | #314 | 260 ca đạt |
| #405 | BUG-066, 17 ca test đỏ sẵn | không có | 193 ca đạt |
| #399 | TASK-175, email liên hệ | #315 | 1221 ca đạt; 6 ca đỏ do nhịp chờ của test, sửa rồi chạy lại ba file: 121 ca đạt |
| #400 | TASK-034, tour quanh điểm đến | chưa có | 2146 ca đạt |
| #396 | TASK-187, tìm bạn theo một phần tên | #319 | 581 ca đạt |

Cả bộ test chỉ chạy một lần, trên `main` ở `bdda17ca` (sau #397): 6259 ca đạt, 17 ca đỏ, đã sửa ở BUG-066. Chưa chạy cả bộ trên `aa3de5c4`.

## Sang chốt

- Số smoke: TASK-197 giữ SP-76, TASK-235 dùng SP-77, TASK-236 dùng SP-78.
- TASK-175 (#399, chạm đăng nhập): merge khi test đạt, không đọc diff trước. Rủi ro còn lại: bị đăng xuất sau khi đổi email liên hệ; thử SP-45.
- TASK-034: giữ ô tìm và chip điểm đến ở RD-19; chấp nhận commit `7a796c6a` gộp test và mã. Tour mẫu ở prod: lần đầu chọn ẩn, sau đó chọn "Giữ như mã hiện tại" ở phiên TASK-034; làm theo câu sau.
- BUG-066: đổi số bản đồ mong đợi của TC-T223-11 từ 2 thành 3.
- "bo test toan bo, merge xong build luon di em": bản 46 không chạy cả bộ test.

## Còn lại

- Thử tay trên bản 46: SP-45, SP-50, SP-56, SP-76, SP-77, SP-78, tour RD-19.
- Page spec `rd-19-tour.md` chưa có ô tìm và chip điểm đến.
- Trước khi nộp Google Play: xem lại tour mẫu ở prod (B-48).
- `specs/` ghim `8c56277` (có #319).

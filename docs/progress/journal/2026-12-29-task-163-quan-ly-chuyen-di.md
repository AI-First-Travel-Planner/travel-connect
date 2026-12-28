# 29/12/2026 — TASK-163: phiếu dựng RD-11d Quản lý chuyến đi

## Yêu cầu
Sang: "tại sao mở quản lý chuyến đi lại mở trang thông tin chuyến", rồi "viết phiếu dựng màn RD-11d".

## Nguyên nhân
RD-11d chưa dựng. TASK-052 §11 Q1 (23/12) chốt mục "Quản lý chuyến đi" mở RD-31, nên RD-11 và RD-63 đều mở thẳng form Thông tin chuyến.

## Sang chốt (29/12)
Ghi nhận: Sang chốt "duyệt cả bốn đề xuất, commit phiếu và mở PR".
- Q1: ẩn tab Thành viên, Bình chọn, Hoạt động và dòng Trò chuyện, Đổi ảnh bìa, Nhìn lại tới khi có màn thật.
- Q2: đổi kỳ vọng bốn ca test cũ theo bảng ở TASK-163 §11 Q2. Treo hard rule #3 cho đúng bốn dòng đó.
- Q3: giữ "Chia sẻ chuyến đi" ở menu RD-11 và "Xuất lịch trình" ở menu RD-63.
- Q4: xoá chuyến khi mở từ RD-63 thì đóng cả RD-63, về màn đã mở RD-63.

Phần TASK-052 §11 Q1 nói "Quản lý chuyến đi" mở RD-31 hết hiệu lực với chuyến trên máy chủ khi TASK-163 vào `main`.

## Task-review (29/12)
- Lượt một: NEEDS-FIX (F, H), 10 điểm. Sang chốt "sửa cả 10 điểm, đẩy lên PR #206 rồi chấm lại".
- Lượt hai trên `c7d1103`: PASS A–N. Bổ sung sau đó: khoá mọi dòng khi đang đọc lịch để xuất, gọt chữ AC-12, cách nhận biết provider chưa có.
- Ngân sách: 23/24 file, 6/6 FR-T, 3/3 endpoint. Phát sinh thêm file hoặc endpoint thì phải tách phiếu.

## Ghim spec (29/12)
- travel-spec #206 đã merge; travel-connect ghim `6b1ad45`.
- Dashboard thêm J28 (TASK-163). F-41 bỏ tích và RD-11 đổi thành "Một phần", vì FR-CD-41 gồm cả màn Quản lý chuyến đi mà app chưa có.

## Còn lại
- `/implement-task TASK-163` ở phiên mới, nhánh tách từ `main` sau khi PR ghim spec merge.

# 01/01/2027 · TASK-236: RD-10 khi là bài của mình (F-64, J45)

- Ghi nhận: Sang chốt 01/01/2027 "Nút Mở lịch trình đang mở danh sách chuyến, phải mở đúng lịch của chuyến đó", "Nút chia sẻ đang mở 'Gửi cho ai?'", "Chưa có menu ba chấm cho bài của mình" → làm TASK-236. Vì vậy TC-T093-6 đổi hai giá trị (phiếu §10.1): có icon ba chấm; "Mở lịch trình" gọi `itinerary:mine`.
- Sang dặn cho việc này: không chạy `flutter test`; chạy `flutter analyze`, build debug dev, `dashboard --check`; review bằng agent `reviewer`; mở PR, không tự merge.
- `/task-review` lượt 1: NEEDS-FIX, 7 điểm, đã sửa hết trong phiếu, chưa soát lại. Điểm nặng nhất: đổi mục người xem thấy trên bài Chỉ link không làm `sharedPostRevisionProvider` tăng, nên RD-10 phải tự đọc lại khi đóng tấm.
- Tạm ngưng theo yêu cầu chuyển máy. Phiếu, page spec, SP-76 ở nhánh `app/spec/task-236` của travel-spec. Chưa sửa mã, chưa chạy analyze, build, `dashboard --check`.
- Chờ Sang: `SharedTrip` không có `tripId`, nên bài đã Riêng tư từ trước mà phiên này chưa từng mở thì vẫn báo "Không tìm thấy chuyến đi." (phiếu §11 A1). Có mở CR hay không?

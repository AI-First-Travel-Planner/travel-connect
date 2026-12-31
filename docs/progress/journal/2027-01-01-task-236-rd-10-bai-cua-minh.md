# 01/01/2027 · TASK-236: RD-10 khi là bài của mình (F-64, J45)

- Ghi nhận: Sang chốt 01/01/2027 "Nút Mở lịch trình đang mở danh sách chuyến, phải mở đúng lịch của chuyến đó", "Nút chia sẻ đang mở 'Gửi cho ai?'", "Chưa có menu ba chấm cho bài của mình" → làm TASK-236. Vì vậy TC-T093-6 đổi hai giá trị (phiếu §10.1): có icon ba chấm; "Mở lịch trình" gọi `itinerary:mine`.
- Sang dặn cho việc này: không chạy `flutter test`; chạy `flutter analyze`, build debug dev, `dashboard --check`; review bằng agent `reviewer`; mở PR, không tự merge.
- `/task-review` lượt 1: NEEDS-FIX, 7 điểm, đã sửa hết trong phiếu, chưa soát lại. Điểm nặng nhất: đổi mục người xem thấy trên bài Chỉ link không làm `sharedPostRevisionProvider` tăng, nên RD-10 phải tự đọc lại khi đóng tấm.
- Tạm ngưng theo yêu cầu chuyển máy. Phiếu, page spec, SP-78 ở nhánh `app/spec/task-236` của travel-spec. Chưa sửa mã, chưa chạy analyze, build, `dashboard --check`.
- Chờ Sang: `SharedTrip` không có `tripId`, nên bài đã Riêng tư từ trước mà phiên này chưa từng mở thì vẫn báo "Không tìm thấy chuyến đi." (phiếu §11 A1). Có mở CR hay không?
- Ghi nhận: Sang chốt 01/01/2027 đổi ca của TASK-236 từ SP-76 thành SP-78 (TASK-197 giữ SP-76, TASK-235 dùng SP-77) → đã sửa `TEST_PLAN.md` và phiếu ở nhánh spec.
- `/task-review` lượt 2: NEEDS-FIX, 2 điểm (phiên bản `trip-api.md` là v0.7 và thiếu `myRole` ở §5; chưa nêu ca đóng tấm khi lượt ghi trên bài Chỉ link còn chờ, nay là §11 A7). Lượt 3: PASS. Travel-spec #316 hết nháp, chờ Sang merge; merge xong thì ghim `specs/` rồi mới viết mã.
- Travel-spec #316 đã merge, `specs/` ghim `e4483e4`. Mã theo phiếu §12, 9 file: `openMyPostTrip` tra chuyến trong một khung màn; phần nhớ mã chuyến gắn phiên ở `my_post_provider.dart`; RD-10 đọc lại khi đóng màn đã mở và khi bài đổi.
- Dashboard: gỡ J45, thêm RD-10 vào hai route, J51 trỏ TASK-197 vì bản spec mới có phiếu đó.
- Kiểm: `flutter analyze` không có vấn đề; `dashboard --check` mã 0. Test đã viết, **chưa chạy** (rule 05). SP-78 chưa chạy.
- Review: APPROVE, 4 điểm mức thấp, giữ nguyên mã. Lưu bài Công khai từ RD-10 thì đọc lại hai lần (khi ghi xong và khi snackbar đóng), chỉ thừa một request. TC-T236-11 không tự chứng minh được điều kiện `isCurrent` vì `Navigator` cũng chặn lần chạm thứ hai. TC-T236-13 dùng điều hướng giả. Phần nhớ vẫn dùng khi vừa chuyển Trưởng nhóm trong phiên, máy chủ là bên từ chối.

# TASK-193 — sửa, xoá, đổi người xem bài check-in của mình

- Quy trình cỡ L (24 file, đổi kỳ vọng test cũ), phiếu PASS `/task-review` 31/12, Sang duyệt phiếu và §11 A1, A2. Ghi nhận: Sang chốt 31/12 "đồng ý sửa cùng TASK-193, làm tiếp TASK-193 đi": treo luật #4 (`00-authority` §C), nhánh xếp trên TASK-189 (PR #325).
- Cũng theo câu chốt đó, sửa luôn lỗi mở chồng trang cá nhân, ngoài §12: chạm tên trên thẻ bài ở RD-36, RD-08 không mở thêm chính trang đang xem (`me_screen.dart`, `person_screen.dart` và test của hai màn).
- Test cũ chỉ đổi đúng bảng §11 A1 của phiếu; hai lớp giả ở `checkin_flow_test.dart`, `checkin_place_screen_test.dart` thêm hàm mới để biên dịch.

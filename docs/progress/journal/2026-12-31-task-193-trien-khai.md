# TASK-193 — sửa, xoá, đổi người xem bài check-in của mình

- Quy trình cỡ L (24 file, đổi kỳ vọng test cũ), phiếu PASS `/task-review` 31/12, Sang duyệt phiếu và §11 A1, A2. Ghi nhận: Sang chốt 31/12 "đồng ý sửa cùng TASK-193, làm tiếp TASK-193 đi": treo luật #4 (`00-authority` §C), nhánh xếp trên TASK-189 (PR #325).
- Cũng theo câu chốt đó, sửa luôn lỗi mở chồng trang cá nhân, ngoài §12: chạm tên trên thẻ bài ở RD-36, RD-08 không mở thêm chính trang đang xem (`me_screen.dart`, `person_screen.dart` và test của hai màn).
- Test cũ chỉ đổi đúng bảng §11 A1 của phiếu; hai lớp giả ở `checkin_flow_test.dart`, `checkin_place_screen_test.dart` thêm hàm mới để biên dịch.
- Đã làm: menu ba mục trên bài của mình ở thẻ bài và RD-09; màn sửa dùng lại màn viết bài (`CheckinEditFlow`); đổi người xem, xoá có hỏi lại; RD-09 đọc lại khi bài đổi, bài mất thì báo.
- Quyết định nhỏ: chỉ gửi field đã đổi kèm `version`; gặp 409 sau một lần lưu không có trả lời thì chỉ coi là đã lưu khi cả bài trên máy chủ trùng nội dung đang hiện; đổi người xem gặp 409 mà bài đang ở đúng mức vừa chọn thì cũng là đã lưu. Đồng ý "Bỏ" ở màn ảnh là bỏ cả lần sửa.
- Giới hạn: ảnh máy chủ không trả URL thì app không thấy, nên đổi ảnh của bài đó sẽ bỏ luôn ảnh này (mapper TASK-188, ngoài §12).
- Kiểm: ghi ở PR. Chưa chạy: ca staging cần token (TC-T193-18), SP-57 trên máy thật, coverage.
- Sau review: thông báo lưu, lỗi của đổi người xem hiện ở màn đang xem dù RD-09 đã đóng (đổi `_visibleMessenger` thành hàm dùng chung ở `community_widgets.dart`, ngoài §12); bớt ảnh thì chấm chỉ trang vẫn sáng; RD-09 đọc lại khi bài đổi lúc còn tải lần đầu; tải lại xong thì bỏ hộp hỏi còn treo.
- Chọn lại đúng mức đang ghi trên thẻ thì app đọc bài từ máy chủ trước: mức thật khác thì lưu, đọc không được thì báo lỗi. Trước đó app bỏ qua im lặng, bài có thể vẫn Công khai khi thẻ chưa đọc lại. Bỏ sửa lúc đang tải lại không còn đóng luôn các màn dưới.
- Còn lại: thẻ chưa đọc lại xong thì dấu chọn vẫn ở mức cũ; chọn mức khác hoặc "Sửa bài" lúc đó thì máy chủ báo bài đã đổi, không ghi đè. Lượt đọc lại bị lỗi thì thẻ giữ mức cũ tới lần đọc sau. Gửi mức mới mà hết giờ chờ thì app báo lỗi và không đọc lại, dù máy chủ có thể đã nhận; chọn lại mức nào cũng được lưu đúng hoặc được báo.

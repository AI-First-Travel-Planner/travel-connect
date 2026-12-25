# 25/12/2026 · Sửa phiếu TASK-041 xuất lịch trình

- Sang chốt: “Chốt theo đề xuất. Sửa TASK-041 trong repo rồi chạy lại /task-review, chưa triển khai.”
- Phạm vi F-49 của lượt này gồm bảng PDF A4, bật tắt chi phí, lưu theo nơi người dùng chọn và chia sẻ qua ứng dụng khác. Lối vào tạm tại Tuỳ chọn chuyến đi của RD-63 sau khi có lịch thật. Lối vào RD-11d và gửi vào trò chuyện RD-03 thuộc phần tiếp nối.
- Nguồn là lịch đã lưu do `savedItineraryProvider` đọc. Xem trước, lưu và chia sẻ dùng cùng bản chụp. Tổng, dự phòng, người đi và cờ liên tỉnh theo dữ liệu máy chủ. Khi giá chi tiết thiếu có thể dùng câu “Một số điểm dừng chưa có giá chi tiết.” riêng với trạng thái chưa đủ của tổng.
- Lưu qua hộp thoại hệ thống Android. Xác nhận “Đã lưu \"{tên tệp}\".” sau khi ghi thành công. Xử lý riêng huỷ và lỗi. Nhánh chia sẻ chỉ xác nhận việc mở bảng chia sẻ.
- Giữ ba pin `pdf` 3.14.0, `share_plus` 13.3.1, `path_provider` 2.1.7 trong TASK-041 và chuyển `printing` 6.0.0 sang lượt raster của TASK-042. Vết duyệt phiên bản gốc ở `2026-12-22-phieu-nhom-chuyen-di.md:4–14`. Ngoại lệ hard rule #5 chỉ áp dụng cho các pin đã duyệt, theo `00-authority` §C.
- Delta AC và kỳ vọng của phiếu theo phán quyết tại chỗ (`00-authority` §A): đổi lối vào của AC-1 và TC-06, đổi nguồn giá của AC-3 và TC-01/02, đổi đích lưu và câu báo của AC-6 và TC-10. Giữ A4 nền trắng, bật tắt chi phí, nhãn thiếu giá, ví dụ tên tệp, và hành vi chia sẻ qua ứng dụng khác. Đây là thay đổi yêu cầu của phiếu chưa triển khai. Các expected của test đang có trong repo giữ nguyên.
- Đã viết lại phiếu ở repo spec, nhánh `app/spec/task-041-xuat-lich-trinh` (gốc `e9ad35c`), kèm dòng TASK-041, 042 của `_MASTER-PLAN.md` và SP-22 của `TEST_PLAN.md`. Chưa commit, chờ Sang duyệt phiếu. Chưa có mã app.
- `/task-review`: lần 1 NEEDS-FIX (4 lỗi phải sửa, 7 góp ý), đã sửa đủ; lần 2 PASS. 24 tệp, đúng trần; phát sinh thêm tệp thì dừng và cân lại.
- Giả định cần Sang xem ở §11: A2 chỗ ở có giá ghi "chưa xác định" (thiếu số phòng); A6 tắt chi phí thì bỏ số người tạm tính, khác design.
- `task-collision.sh` chạy từ gốc app phải đặt `TASKS_DIR=specs/afp-app/docs/specs/tasks`; thiếu thì script báo rỗng sai.
- Việc sau: TASK-042 viết lại theo seam mới; PRD AC-CD-49.2 và design RD-16 sửa câu "vào Tải xuống".
- Ghi nhận: Sang chốt "đồng ý cả hai, commit và mở PR spec" ⇒ duyệt phiếu, A2 và A6; commit `spec(TASK-041)` và mở PR ở repo spec.
- travel-spec #142 đã merge vào `main` (`fa10fbf`); ghim submodule `specs/` ở commit này. Việc kế: `/implement-task TASK-041` ở phiên riêng.

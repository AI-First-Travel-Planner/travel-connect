# 2026-12-24 · TASK-084 Trang chủ và màn chờ AI không còn dùng MockPlanner

- Các câu chốt chung của chuỗi 083, 084, 085 ở `2026-12-24-go-mock-planner.md`.
- Ghi nhận: Sang chốt "Duyệt sửa test" (Type B, B5) → `trip_info_back_dialog_test.dart` "chuyến mới đã tạo xong rồi quay lại từ màn chờ: không hỏi" bấm quay lại từ màn chờ, giữ hai kỳ vọng cũ; treo #3 theo `00-authority` §A cho đúng ca này.
- Chấm độc lập TASK-084, TASK-085 lần 2: PASS.

## Thi công (24/12)

- RD-61 chỉ chạy lượt thật; RD-01 câu kể mở RD-31 điền sẵn, ẩn lịch chia sẻ; tạo chuyến xong thì RD-61 thay RD-31.
- Đỏ trước ở `5db4142`: 90 xanh, 25 đỏ trên 8 file test. Test cũ đổi đúng B1 đến B5; "lên lịch lại" chỉ đổi phần dựng.
- Kiểm: `analyze` sạch; 1200 xanh, 25 bỏ qua; coverage toàn hệ 92.7%, tạo chuyến đi 96.2%; `check-android.sh devDebug` đạt.
- Ngoài phiếu: RD-31 mở từ câu kể thì ẩn snackbar đang hiện để câu báo ra ngay.
- Chưa chạy: thử trên máy thật hoặc giả lập với staging. Handoff §13 (mục D) chờ Sang duyệt.

## Review 0a75adf (24/12): REQUEST-CHANGES, đã sửa

- Lỗi chặn (AC-12, FR-T084-6): đang gửi mà mở "Ngân sách", "Ngày đi" hoặc chọn nơi thì RD-61 thay route đó, RD-31 còn lại, gửi được chuyến thứ hai.
- Sửa: khoá form khi đang gửi (chạm, trình đọc màn hình, bàn phím); đóng mọi route nằm trên RD-31 rồi mới thay RD-31 bằng RD-61.
- TC-14 cũ xanh cả khi bỏ chốt `_composing`: Navigator chỉ nuốt con trỏ, không chặn phím Enter lặp. Giữ chốt, test bấm bằng phím; thêm test cho `hideCurrentSnackBar`.
- Đỏ trước ở `019c473`: 7 test. Kiểm: `analyze` sạch; 1210 xanh, 25 bỏ qua; coverage toàn hệ 92.7%, tạo chuyến đi 96.2%; `check-android.sh devDebug` đạt.

## Review lần 2, 750c79e (24/12): APPROVE

- Chạy lại chín ca gửi trùng: không còn RD-31 trong ngăn, mỗi ca một POST tạo chuyến. Bỏ từng chốt trong sáu chốt thì test đều đỏ.
- Chưa sửa, không chặn: `ExcludeFocus` làm mất tiêu điểm bàn phím sau khi gửi lỗi (chưa thử); dò tên nơi theo chuỗi con ("miễn thuế" ra Huế, `models.dart:82`); phiếu §11 (1) chưa nêu lỗi 5xx.

# 2026-12-27 · TASK-143 · RD-56 giao diện mới và chế độ tối

- Việc: màn Bản đồ chuyến đi theo bản vẽ mới (travel-spec #170, #175, phiếu #178 `1f44572`): thẻ nổi trên ghim, tuyến có viền, hai nút `AppButton` secondary ngang hàng, kiểu bản đồ tối Vietmap `dm` theo công tắc "Giao diện tối".
- Cỡ M (phiếu PASS theo người chấm độc lập, ba lượt). Sang chốt 27/12: giữ màu ngày bản tối đang có trong app · tách ảnh và địa chỉ thật sang phiếu sau TASK-138 · làm TASK-143 trước TASK-087.
- Quyết định khi làm: ba màu mới ở lớp `AppMapColors` riêng, không thêm vào `AppColorPalette` (test TASK-001 TC-09 khoá 18 màu). Nhãn ghim giữ `mapPinSemantics`, thẻ nổi `ExcludeSemantics` (không đổi TC-54 của TASK-031). Camera: màn cộng 70dp vào `insets.top`, seam không đổi.
- Thẻ dịch vào trong khi ghim sát mép bằng `RenderCalloutShift` (dịch lúc vẽ, vì chỉ lúc đó biết vị trí ghim trên màn); ghim không dịch.
- Lệch giữa phiếu và mã cũ, giữ nguyên theo phiếu: page spec ghi "ghim chưa chọn: tên nơi nằm dưới ghim, như trước", nhưng ghim hiện tại không vẽ tên dưới ghim (chỉ nhãn đọc). Không thêm tên dưới ghim ở phiếu này; cần Sang chốt nếu muốn có.
- Bản sáng: số trắng trên ba màu ngày sáng trong code (`#EF6C00` 3,08:1, `#558B2F` 4,10:1, `#9E9D24` 2,88:1) dưới 4,5:1 từ trước phiếu này; không sửa ở đây (phiếu §11 Q1).
- Hàng nút tấm dưới: `IntrinsicHeight` + stretch để hai nút cao bằng nhau khi một nhãn xuống dòng; chiều cao hàng tính theo cỡ chữ (hai dòng từ 115%).
- Review (agent `reviewer`): REQUEST CHANGES lần 1 (3 MAJOR: TC-28 cũ bị ghi đè cỡ chữ, TC-15 tự đo bằng giá trị do mã báo, thiếu test đổi công tắc ở cấp màn); đã sửa hết, thêm `applyPaintTransform`, số dòng nhãn theo cỡ chữ (3 dòng từ 200%), mã FR 142→143. Chưa review lại lần 2.
- Kiểm: `flutter analyze` còn 2 info cũ ở `test/features/assistant/assistant_screen_test.dart` (file không đụng); `flutter test -j 3` toàn bộ +2540, bỏ qua 49, exit 0 (bản sau review); `flutter build apk --flavor dev --debug` đạt và `check-android.sh devDebug` đạt (trên commit đầu, trước các sửa review chỉ đổi Dart); coverage toàn hệ 93,4%, tạo chuyến đi 96,5%, hồ sơ và xoá tài khoản 93,3% (đo trên commit đầu).
- Test viết trước mã nhưng chưa chạy ở trạng thái đỏ: lần chạy đầu đã có mã (test mới tham chiếu lớp chưa có nên không biên dịch được trước đó).

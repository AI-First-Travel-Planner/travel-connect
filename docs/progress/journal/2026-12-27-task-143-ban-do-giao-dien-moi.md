# 2026-12-27 · TASK-143 · RD-56 giao diện mới và chế độ tối

- Việc: màn Bản đồ chuyến đi theo bản vẽ mới (travel-spec #170, #175, phiếu #178 `1f44572`): thẻ nổi trên ghim, tuyến có viền, hai nút `AppButton` secondary ngang hàng, kiểu bản đồ tối Vietmap `dm` theo công tắc "Giao diện tối".
- Cỡ M (phiếu PASS theo người chấm độc lập, ba lượt). Sang chốt 27/12: giữ màu ngày bản tối đang có trong app · tách ảnh và địa chỉ thật sang phiếu sau TASK-138 · làm TASK-143 trước TASK-087.
- Quyết định khi làm: ba màu mới ở lớp `AppMapColors` riêng, không thêm vào `AppColorPalette` (test TASK-001 TC-09 khoá 18 màu). Nhãn ghim giữ `mapPinSemantics`, thẻ nổi `ExcludeSemantics` (không đổi TC-54 của TASK-031). Camera: màn cộng 70dp vào `insets.top`, seam không đổi.
- Thẻ dịch vào trong khi ghim sát mép bằng `RenderCalloutShift` (dịch lúc vẽ, vì chỉ lúc đó biết vị trí ghim trên màn); ghim không dịch.
- Lệch giữa phiếu và mã cũ, giữ nguyên theo phiếu: page spec ghi "ghim chưa chọn: tên nơi nằm dưới ghim, như trước", nhưng ghim hiện tại không vẽ tên dưới ghim (chỉ nhãn đọc). Không thêm tên dưới ghim ở phiếu này; cần Sang chốt nếu muốn có.
- Bản sáng: số trắng trên ba màu ngày sáng trong code (`#EF6C00` 3,08:1, `#558B2F` 4,10:1, `#9E9D24` 2,88:1) dưới 4,5:1 từ trước phiếu này; không sửa ở đây (phiếu §11 Q1).
- Hàng nút tấm dưới: `IntrinsicHeight` + stretch để hai nút cao bằng nhau khi một nhãn xuống dòng; chiều cao hàng tính theo cỡ chữ (hai dòng từ 115%).
- Lệnh kiểm: xem mục Bằng chứng ở PR.

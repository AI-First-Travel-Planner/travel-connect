# 25/12/2026 · Triển khai TASK-041 xuất bảng lịch trình

- Ghi nhận: Sang chốt "Thêm token giấy, 25 tệp" ⇒ thêm `paper`, `paperInk`, `paperRule` vào `app_overlay.dart`; treo trần 24 tệp của phiếu cho lượt này. Lý do: `no_hardcoded_style_test` cấm màu ngoài thư mục token.
- Hàng tiêu đề cột nằm ở đầu trang PDF nên tự lặp khi sang trang; dòng ngày đi liền điểm dừng đầu của ngày. PDF dựng ở isolate riêng.
- Icon bảng và PDF dùng Material vì bộ Phosphor của app chưa có, tránh sửa thêm tệp token.
- Review 271a0e7: APPROVE, 4 góp ý nhỏ. Đã sửa: nơi lưu không nhận chế độ ghi "wt" thì dùng "w" nếu tệp đang rỗng; không mở được để ghi thì xoá tệp 0 byte nếu nơi lưu cho phép (hai nhánh này chưa thử trên máy). Thêm test AC-4, AC-9.
- Máy ảo Android 16, mở thẳng RD-16 bằng dữ liệu mẫu: lưu, trùng tên, huỷ, xoay máy khi hộp thoại mở, chia sẻ lúc mất mạng, chuyển sang trình in đều đạt. Lượt thử chạy trước khi giới hạn "w" cho tệp rỗng.
- Số đo: dựng PDF 5 ngày × 12 dòng 549 ms trên máy tính (bản debug). APK debug 178,5 → 221,0 MB, build tăng dần nên không đại diện; chưa đo bản release.
- Giới hạn đã biết: tên địa điểm dùng dấu tổ hợp (NFD) hoặc chữ ngoài Latin (Hàn, Trung) in sai trong PDF; chưa kiểm dữ liệu staging có trường hợp này không. Ghi đè tệp cũ mà lỗi giữa chừng thì tệp đó bị xoá (theo phiếu: xoá tệp dở).
- Chưa thử: đi từ RD-63 với backend staging trên máy, lưu vào nơi ngoài Tải xuống, lỗi ghi tệp trên máy, thời gian dựng PDF trên điện thoại thật.
- Review lần sửa cuối 3c53e87 và bản gộp main 0e72a88: APPROVE, 2 góp ý nhỏ không chặn. Giới hạn thêm: nơi lưu vừa không nhận "wt" vừa không trả kích thước tệp thì app báo lỗi nhưng còn lại tệp 0 byte, vì không phân biệt được với tệp cũ của người dùng.
- Còn nợ: chạy lại lượt lưu trên máy ảo sau khi giới hạn "w" cho tệp rỗng.
- Kiểm lại sau khi gộp main: flutter analyze sạch, 1833 test đạt, 31 bỏ qua. Build debug và kiểm manifest ở lượt này bị dừng giữa chừng, chờ CI.

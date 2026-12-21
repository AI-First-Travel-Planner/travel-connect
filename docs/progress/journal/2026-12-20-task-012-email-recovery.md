# TASK-012 — Quên mật khẩu và Xác minh email trên staging

Sang chốt “ok theo staging lên task thực hiện”. TASK-012 dùng account-api v1.2 và trang hành động Firebase của staging.

- Quên mật khẩu dùng chung màn RD-72g cho 202 và mã 409 không đủ điều kiện. Hợp đồng HTTP chung theo RD tiếp tục được theo dõi riêng.
- Xác minh email dùng trang Firebase từ thư. Flutter gửi lại thư và đồng bộ Account khi quay lại app.
- Ghim nền đăng nhập thật ở commit app cd6f94f644853456ea441529410b071f8d3ff0fb. Sang đã xác nhận smoke đăng nhập staging thành công.
- Kết quả review phiếu PASS cho phạm vi Flutter staging. Các tiêu chí web theo RD được ghi riêng trong mục 11.

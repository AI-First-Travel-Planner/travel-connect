# 2026-12-25 — Bản web gọi staging báo mất mạng

- Ghi nhận: **Sang chốt** "A" ⇒ không chạy app trên web, thử bằng máy ảo Android hoặc APK staging. Không sửa app, không yêu cầu backend bật CORS. Không treo luật nào.
- Hiện tượng: staging web báo lỗi không kết nối mạng.
- Nguyên nhân: backend staging chưa có CORS. Preflight `OPTIONS /account/me` và `/trip/trips` trả `401 AUTH_TOKEN_MISSING`, không có `Access-Control-Allow-Origin`; `SecurityConfig.java` (travel-backend) không cấu hình CORS. App đổi `connectionError` thành `OfflineFailure` (`lib/core/network/api_client.dart`) nên hiện câu mất mạng.
- Backend staging vẫn chạy (`/v3/api-docs` trả 200). Android không bị vì CORS chỉ áp dụng trên trình duyệt.
- Nếu sau này cần web: backend bật CORS ở staging theo danh sách địa chỉ được phép; app thêm `FirebaseOptions` cho web (cỡ L, chạm đăng nhập).
- Chưa kiểm: chưa mở bản web trên trình duyệt; kết luận từ phản hồi staging và mã nguồn.

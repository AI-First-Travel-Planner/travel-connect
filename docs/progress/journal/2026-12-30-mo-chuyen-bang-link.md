# 30/12/2026 · Mở chuyến bằng link chia sẻ (F-48, RD-10)

- Ghi nhận: chủ dự án chốt "ok" cho đề xuất: trang chờ của Backend, nút "Mở app" mở app bằng đường dẫn riêng, thêm ô dán link ở Tìm kiếm → soạn handoff Backend và phiếu app. Không treo luật nào; giữ quyết định không dùng App Links (23/12/2026).
- Hiện trạng kiểm ngày 30/12: Backend `b57bdcc` có `GET community/shared-trips/by-link/{linkToken}`, app chưa gọi. `GET /s/…` trên staging trả 401, nên link gửi từ bản staging (đang bật `SHARE_LEVELS_ENABLED`) chưa mở được.
- Phiếu: TASK-195, cỡ L vì sửa `AndroidManifest.xml` và chạm luồng đăng nhập. Số 188 đến 194 đã dùng ở Backend.
- Handoff: `docs/progress/cr-drafts/HANDOFF-backend-trang-cho-link.md`, theo dõi ở B-42.
- Dữ kiện mới sau khi chốt: RD-04 ở prod còn là màn chờ, dev và staging chạy dữ liệu mẫu (TASK-125). Đặt ô dán link ở đó thì người dùng prod chưa dùng được. Tách khỏi TASK-195.
- Ghi nhận: Sang chốt "ok duyệt, commit rồi mở PR và tạo issue backend" → duyệt TASK-195 và handoff; ô dán link chuyển sang Chuyến đi của tôi (RD-11), phiếu riêng; nút tải trên trang chờ theo môi trường: staging Firebase App Distribution, prod Google Play khi đã phát hành. Mở PR ở hai repo, tạo travel-backend #188.
- TASK-195 chưa chạy `/task-review` độc lập; phải PASS trước khi code.
- Còn chờ Sang: tên miền prod cho link.

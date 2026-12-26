# 2026-12-26 — Handoff backend ảnh đại diện

- Ghi nhận: **Sang chốt** "duyệt, tách nhánh mở PR và tạo issue travel-backend" ⇒ duyệt `cr-drafts/HANDOFF-backend-anh-dai-dien.md` cùng ba đề xuất: hồ sơ riêng tư vẫn trả ảnh, chặn thì không; không xoá ảnh cũ ngay khi đổi; app đọc ảnh của mình từ `GET /community/me/profile`. Không treo luật nào.
- Đối chiếu OpenAPI staging 26/12: có dịch vụ tải ảnh, chưa có route gắn ảnh vào hồ sơ, chưa có field `avatar` ở schema nào.
- Kết quả: travel-backend issue #141, BLOCKERS B-22.
- Chưa kiểm: chưa gọi thử `POST /media/uploads` với `kind = avatar` trên staging.
- App chưa đổi mã: tấm chọn ảnh ở RD-36 vẫn dùng ảnh mẫu, giữ trong bộ nhớ và báo "Đã đổi ảnh đại diện". Chưa chốt có tạm ẩn trong lúc chờ không.

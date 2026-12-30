# TASK-136 · Phiếu cuộc trò chuyện riêng (RD-03)

- Sang giao "viết phiếu nối nhắn tin riêng RD-03 cho anh". Backend đã có 12 API nhắn riêng, contract `chat-api.md` v0.1 (CR-023), nên phải tách phiếu.
- Ghi nhận: Sang chốt "duyệt hết, viết phiếu TASK-136 cho anh" → tách chuỗi phiếu, cho TASK-136 dùng 4 endpoint, treo trần 3 endpoint của `/task-write` cho riêng phiếu này.
- Ghi nhận: Sang chốt tiếp "1-ok, 2-tức thì, 3-vẫn hiện không ẩn, 4-vẫn để và handoff, 5-ok" → prod giữ màn chờ; tin mới phải đến tức thì; giữ thẻ "Nhóm"; giữ "Hoàn tác" thu hồi, "Xoá cuộc trò chuyện", báo cáo tin và gửi handoff cho Backend; che chữ của tin trong bảng log.
- Tức thì cần WebSocket ở Backend và ADR-AP ở app nên thành TASK-199. TASK-136 hỏi lại 2 giây một lần trong lúc chờ.
- Số 195 đã dùng cho phiếu khác, nên chuỗi là 136, 196, 197, 198, 199, 137. Smoke SP-54.
- Handoff: `docs/progress/cr-drafts/HANDOFF-backend-tro-chuyen-bo-sung.md`.
- Ghi nhận: Sang chốt "duyệt handoff, tạo issue backend cho anh" → tạo travel-backend #189.
- Soát phiếu: lượt một 10 điểm, lượt hai 4 chỗ câu chữ, đã sửa hết. Hiện tim và dòng trích chuyển sang TASK-197.
- Sang duyệt merge travel-spec #278 (`4eee1be`); `specs/` ghim ở commit đó. `node scripts/dashboard/build.mjs --check` mã 0. Chưa gọi thử 4 API bằng tài khoản staging.

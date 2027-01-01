# 30/12/2026 · TASK-187 Tìm bạn bè theo tên người dùng (RD-03)

- Ghi nhận: Sang chốt "lên task làm mục tìm người theo tên người dùng cho anh" → phiếu TASK-187 (bản nháp mang số 184, đổi vì số đó đã dùng cho đánh giá địa điểm), quy trình cỡ L. Làm trong cùng phiên với TASK-183, treo hard rule #4 (`00-authority` §C); commit và ledger riêng.
- Ghi nhận: Sang chốt "ở màn cộng đồng anh muốn làm ở đó", thay cho "Ô tìm riêng ở Trang cá nhân" chốt trước đó → icon bạn bè ở RD-03, mở màn Tìm bạn bè. RD-36 không đổi.
- Ghi nhận: Sang chốt "vẽ lại mockup màn này thanh tìm kiếm ở trên các nhãn Tất cả chưa đọc nhóm", "bỏ nhãn tin nhắn" → ô tìm tin nhắn luôn hiện trên ba thẻ; tin nhắn riêng nằm trong Tất cả.
- Ghi nhận: Sang chốt "khi sẽ ra như facebook sau đó bấm vào thì sẽ hiện ra trang người khác đã làm rồi có thể theo dõi hoặc nhắn tin" → dừng gõ là ra dòng người, chạm thì mở RD-08.
- Ghi nhận: Sang chốt "Cả ba bản đều thật" → hỏi máy chủ thật ở dev, staging, prod, không có tên mẫu.
- Ghi nhận: Sang chốt "duyệt mockup, sửa bốn ca test rồi làm luôn, mở PR" → đổi đúng phần kiểm thẻ "Tin nhắn" ở TC-T135-4 (hai file), TC-T135-6, TC-T135-17 (Type B, `00-authority` §A); mở PR ở hai repo, không tự merge. Ca khác đỏ thì dừng.
- Máy chủ (`3d649f0`) chỉ khớp đúng nguyên tên người dùng nên ra tối đa một người. Đề xuất tìm gần đúng: `docs/progress/cr-drafts/HANDOFF-backend-tim-ban-be.md`.
- "Nhắn tin" ở RD-08 vẫn mở màn chờ, chờ API trò chuyện (B-27).
- Soát phiếu độc lập: lượt một nêu 3 điểm nên sửa, 5 điểm nhỏ; lượt hai PASS. TC-T135-17 chuyển sang thẻ "Nhóm" và kiểm lượt gọi máy chủ, vì "Chưa đọc" dùng chung danh sách với "Tất cả" nên không kiểm được vế "thẻ khác tải lại khi mở".
- PR phiếu travel-spec #268: Sang chốt "merge PR #268 cho anh", đã merge 30/12/2026; `specs` ghim `12db084`.
- Review mã độc lập: một lỗi bắt buộc sửa. Quay lại từ RD-08 thì bàn phím tự bật, vì scope của trang còn nhớ ô tìm. Đã viết ca tái hiện thấy đỏ rồi sửa; thêm ca chặn lúc đang tìm.
- Kiểm: `flutter test` phần đổi (chat, people, profile, core/shared/community, app), `flutter analyze`, build dev, `check-android.sh devDebug`. Staging không token đạt; TC-T187-22 và SP-50 cần tài khoản thật, chưa chạy.
- Ghi nhận: Sang chốt "merge PR #291 cho anh và nhớ tạo issues backend" → tạo travel-backend #185 (tìm theo một phần tên, tên hiển thị), merge PR #291.
- Ghi nhận: Sang chốt "đồng ý cả hai, ghi vào issue #185 cho anh" → hồ sơ riêng tư chỉ ra khi gõ đúng cả tên người dùng; làm route riêng, không gộp API tìm tổng hợp. Đã ghi vào travel-backend #185 và handoff.
- Dashboard `--check` báo 20 route mới trên staging (12 trò chuyện, 8 check-in): đã gắn màn RD-03, RD-50, 08, 09, 36, 60; cập nhật B-27, checklist. Chỉ đọc OpenAPI, chưa gọi thử route nào.
- Ghi nhận: Sang báo "SP-50 đạt rồi" (30/12/2026) sau khi có bản staging 1.0.0+27 → checklist F-69, RD-03 và dashboard ghi SP-50 đạt. Máy và phiên bản Android dùng để thử chưa được nêu. TC-T187-22 vẫn chưa chạy, cần token staging.

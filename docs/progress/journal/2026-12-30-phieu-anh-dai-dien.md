# 30/12/2026 — Phiếu ảnh đại diện (TASK-169, 170, 171)

Sang yêu cầu: "đồng ý, merge PR 235 rồi viết phiếu ảnh đại diện". Nguồn: J31, AC-KP-68.5, `community-api.md` v0.2 §2.1 (CASC-E-047).

## Lời chốt
Ghi nhận: Sang chốt 30/12/2026 qua bảng hỏi trong phiên:
1. **Tách ba phiếu**, chuỗi `CH-169-anh-dai-dien`: 169 đổi, bỏ ảnh ở RD-36; 170 hiện ảnh ở Trang chủ, Cài đặt, bài đăng, bình luận, trang người khác; 171 ảnh người gửi trong Thông báo. Lý do: gộp thì vượt trần `/task-write` (hơn 24 file, hơn 2 màn).
2. **Duyệt mockup** `spikes/design/rd-36-anh-dai-dien.html`: tấm "Ảnh đại diện" có ba dòng (Chọn từ thư viện, Chụp ảnh, Dùng hình mặc định) thay lưới ảnh trong máy, vì app không xin quyền đọc ảnh (ADR-AP-03).
3. Trong tấm Sửa hồ sơ, **đổi ảnh có hiệu lực ngay**, không chờ "Lưu" (contract lưu ảnh bằng lời gọi riêng). Khác prototype `man-36.js`.

## Duyệt phiếu
Ghi nhận: Sang duyệt 30/12/2026 ("duyệt, commit và mở PR phiếu") ba phiếu TASK-169, 170, 171, gồm việc đổi câu dưới công tắc "Hồ sơ công khai" thành "… chỉ thấy ảnh, tên và tên người dùng." (TASK-169 Q1), vì hồ sơ riêng tư vẫn trả ảnh cho người khác.
Ghi nhận: Sang chốt 30/12/2026 ("đồng ý sửa test cũ, merge PR 235 rồi làm TASK-169") sửa ba chỗ test cũ: `test/me_screen_test.dart` (ca chọn ảnh mẫu), `edit_sheet_test.dart:35`, `test/app/sign_out_test.dart:309`, `:342`. Treo hard rule #3 theo `00-authority` §A, chỉ cho ba chỗ này.
`/task-review` độc lập lượt một: 169, 170 NEEDS-FIX, 171 PASS; đã sửa. Lượt hai: 169 PASS; 170, 171 chỉ còn một câu ở `MASTER.md` (`Avatar`), đã sửa, người chấm ghi sửa xong là PASS. PR phiếu: travel-spec #235.

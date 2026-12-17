# 2026-12-17 · spike/rd-71-ten-hien-thi · Thêm ô tên hiển thị ở màn Đăng ký (RD-71b)

- Ghi nhận: **Chủ dự án chốt** "Tôi muốn đổi thêm tên người dùng vào màn đăng ký", rồi chọn tại chỗ: (1) là **tên hiển thị**, không phải tên người dùng duy nhất (F-68, R-12.4); (2) **bắt buộc**, chỉ ở đăng ký bằng email, đăng ký Google (RD-71h) không hỏi; (3) lượt này chỉ sửa mockup, page spec và contract để phiếu riêng. Treo: `08-design-spec` luật 1 không bị treo (RD-71 đã có page spec); chỉ đi trước page spec ở ô mới, ghi ở mục "Phiếu page spec và contract" dưới.
- AC (EARS): (1) Khi mở Đăng ký, thấy ô "Tên của bạn" (biểu tượng người) trên ô Email. (2) Khi bấm "Tạo tài khoản" mà ô tên trống hoặc chỉ có dấu cách, dưới ô hiện "Nhập tên của bạn." và con trỏ nhảy vào ô tên nếu đó là ô lỗi đầu tiên; gõ lại thì lỗi mất. (3) Khi đăng ký xong, tên đã cắt dấu cách hai đầu thành tên trong hồ sơ, Trang chủ chào đúng tên đó. (4) Đăng ký bằng Google không thêm ô nào.
- Làm: `spikes/design/man-71.js`, thêm ô `n` vào `STATE.au.f`, `fd71` (biểu tượng, `autocomplete="name"`), `SCREEN.signup`, `check71`, `make71`, `enter71` (ghi `S.me36.n`).
- Đã kiểm trên trình duyệt: khung RD-71b có ba ô; khung RD-71c hiện bốn lỗi, con trỏ ở ô tên; đăng ký xong sang RD-72, Trang chủ "Chào Minh Thư"; nút "Tạo tài khoản" còn trong khung khi chưa cuộn. Chưa thử trên máy thật, chưa xem giao diện tối.

## Phiếu page spec và contract (làm cùng ngày)

- Ghi nhận: **Chủ dự án chốt** "làm phiếu page spec và contract cho ô tên hiển thị" ⇒ lập phiếu CR nháp và sửa contract bộ RD. Không sửa `specs/` (chỉ đọc).
- Phiếu: `docs/progress/cr-drafts/CR-NHAP-ten-hien-thi-dang-ky.md`. Chưa cấp mã CR. Đề xuất nấc L2, lên L1 nếu AC-TK-01.1 đã ký. Ghi mười một điểm cần sửa ở page spec RD-71, `scr-app-53`, PRD và contract, kèm AC đề xuất AC-TK-01.6.
- Contract: `docs/rd-spec/api-contracts/account.md` v0.3 → v0.4-draft. Thêm `displayName` (bắt buộc) ở §2.2, vào `Account` §3.1 (nên §2.3, §2.5, §2.6 trả thêm), §2.5 lấy từ token Google, hai mã lỗi `ACCOUNT_DISPLAY_NAME_REQUIRED` và `ACCOUNT_DISPLAY_NAME_TOO_LONG`, mock, changelog. Kiểm tên chạy trước khi tra email đã có tài khoản, để không lộ email nào đã đăng ký (BR-03).
- Câu hỏi mở **OQ-28** (độ dài, ký tự cho phép; tạm 50) và **OQ-29** (Google không có tên; tạm `null`). Lúc đầu tôi đặt OQ-15, OQ-16 rồi phát hiện trùng với hai OQ đã có trong PRD (thời tiết, câu kể không có điểm đến), nên đổi sang mã tiếp theo trước khi commit. Mã OQ của contract dùng chung bảng với PRD, nên hai dòng này cũng thêm vào PRD (xem dưới).
- Ghi nhận: **Chủ dự án chốt** "sửa PRD bộ RD luôn" ⇒ PRD `docs/rd-spec/PRD.md` v0.7 → **v0.8, chờ duyệt** (v0.7 đã Sang duyệt, nên các sửa này chưa tính là đã duyệt). Sửa: FR-TK-01 (Mô tả, Input/Output, AC-TK-01.1, AC-TK-01.3 thêm "không đổi tên hiển thị cũ" `[derived]`, thêm AC-TK-01.6, 01.7), FR-TK-02 (Input/Output, thêm AC-TK-02.5), thực thể Tài khoản ở Mục 5, OQ-28 và OQ-29 ở Mục 10 (số câu mở 14 → 16), hai dòng việc design ở Mục 11, tiêu đề và changelog. `account.md` đổi `source` sang PRD v0.8 và dòng "Phủ" ở §2.2, §2.5; phiếu CR đánh dấu các điểm 7 đến 10 đã sửa. Không đổi số AC có sẵn nên không có tham chiếu nào gãy.
- Chưa làm: page spec RD-71 và `scr-app-53` (trong `specs/`); Feature List F-01 nếu có liệt kê các ô; sửa mockup RD-71h lấy tên từ tài khoản Google; rule 04 thêm "tên" vào danh sách không ghi log; Data safety kiểm đã khai loại "Tên" chưa.

## Lỗi `AVATAR` khai báo hai lần (đã sửa cùng ngày, commit riêng)

- Ghi nhận: **Chủ dự án chốt** "sửa lỗi AVATAR trước" ⇒ sửa lỗi này trước khi làm page spec và contract.
- Hiện tượng: `spikes/design/index.html` nạp cả `app.js` và `design-system/top.js`, cả hai khai báo `const AVATAR` ⇒ `SyntaxError`, `app.js` không chạy, cả bộ mockup hỏng ở trạng thái đã commit.
- Nguyên nhân: commit `05b28d2` (nhánh spike) đã xoá `design-system/top.js` cùng các tệp design system cũ và chuyển `AVATAR` sang `app.js`. Commit `45202c3` (main) chuyển thư mục design lại, đưa `top.js` và dòng nạp nó trong `index.html` quay lại sau merge.
- Sửa: bỏ dòng `<script src="design-system/top.js">` khỏi `spikes/design/index.html`. Bộ RD không dùng gì từ `top.js` (`topScreens`, `plain`, `tlFilter` chỉ có trong `design-system/`). Không sửa `top.js`, vì `design-system/index.html` nạp nó mà không nạp `app.js`, nên cần `AVATAR` của chính nó.
- Kiểm trên trình duyệt, không chặn gì: `index.html` 365 khung RD, không lỗi; `design-system/index.html` 56 khung, không lỗi; RD-71b có ba ô, bấm "Tạo tài khoản" hiện đủ bốn lỗi. Spike chưa có bộ test, bằng chứng là kiểm trên trình duyệt.
- Còn lại: `design-system/` đã bị `05b28d2` xoá ý định "bộ RD không dùng" nhưng đang còn trong cây sau merge. Có giữ hay xoá là việc người quyết, chưa làm.

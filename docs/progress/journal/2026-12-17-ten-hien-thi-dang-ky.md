# 2026-12-17 · spike/rd-71-ten-hien-thi · Thêm ô tên hiển thị ở màn Đăng ký (RD-71b)

- Ghi nhận: **Chủ dự án chốt** "Tôi muốn đổi thêm tên người dùng vào màn đăng ký", rồi chọn tại chỗ: (1) là **tên hiển thị**, không phải tên người dùng duy nhất (F-68, R-12.4); (2) **bắt buộc**, chỉ ở đăng ký bằng email, đăng ký Google (RD-71h) không hỏi; (3) lượt này chỉ sửa mockup, page spec và contract để phiếu riêng. Treo: `08-design-spec` luật 1 không bị treo (RD-71 đã có page spec); chỉ đi trước page spec ở ô mới, ghi ở mục "Chờ" dưới.
- AC (EARS): (1) Khi mở Đăng ký, thấy ô "Tên của bạn" (biểu tượng người) trên ô Email. (2) Khi bấm "Tạo tài khoản" mà ô tên trống hoặc chỉ có dấu cách, dưới ô hiện "Nhập tên của bạn." và con trỏ nhảy vào ô tên nếu đó là ô lỗi đầu tiên; gõ lại thì lỗi mất. (3) Khi đăng ký xong, tên đã cắt dấu cách hai đầu thành tên trong hồ sơ, Trang chủ chào đúng tên đó. (4) Đăng ký bằng Google không thêm ô nào.
- Làm: `spikes/design/man-71.js`, thêm ô `n` vào `STATE.au.f`, `fd71` (biểu tượng, `autocomplete="name"`), `SCREEN.signup`, `check71`, `make71`, `enter71` (ghi `S.me36.n`).
- Đã kiểm trên trình duyệt: khung RD-71b có ba ô; khung RD-71c hiện bốn lỗi, con trỏ ở ô tên; đăng ký xong sang RD-72, Trang chủ "Chào Minh Thư"; nút "Tạo tài khoản" còn trong khung khi chưa cuộn. Chưa thử trên máy thật, chưa xem giao diện tối.

## Chờ (không làm ở lượt này)

- Page spec `rd-71-dang-ky-dang-nhap.md` (trong `specs/`, chỉ đọc): thêm ô "Tên của bạn" vào bố cục Đăng ký, câu lỗi "Nhập tên của bạn." vào bảng Trạng thái, mục Dữ liệu hiển thị. Page spec cũ `scr-app-53-dang-ky.md` còn ghi "Không hỏi tên hiển thị", cần soát lại.
- Contract `account.md` §2.2: request thêm `displayName` (bắt buộc), `fieldErrors` thêm lỗi ô này, đổi là bump version và `CASC-E`. `account.md` dòng 848 đang ghi nhóm E mới thêm `displayName`.
- Độ dài tối đa và ký tự cho phép của tên chưa có trong PRD; mockup chưa giới hạn.
- Đăng nhập Google lần đầu giữ tên mặc định của mockup, chưa lấy tên từ tài khoản Google ở RD-71h (đã có từ trước).

## Lỗi `AVATAR` khai báo hai lần (đã sửa cùng ngày, commit riêng)

- Ghi nhận: **Chủ dự án chốt** "sửa lỗi AVATAR trước" ⇒ sửa lỗi này trước khi làm page spec và contract.
- Hiện tượng: `spikes/design/index.html` nạp cả `app.js` và `design-system/top.js`, cả hai khai báo `const AVATAR` ⇒ `SyntaxError`, `app.js` không chạy, cả bộ mockup hỏng ở trạng thái đã commit.
- Nguyên nhân: commit `05b28d2` (nhánh spike) đã xoá `design-system/top.js` cùng các tệp design system cũ và chuyển `AVATAR` sang `app.js`. Commit `45202c3` (main) chuyển thư mục design lại, đưa `top.js` và dòng nạp nó trong `index.html` quay lại sau merge.
- Sửa: bỏ dòng `<script src="design-system/top.js">` khỏi `spikes/design/index.html`. Bộ RD không dùng gì từ `top.js` (`topScreens`, `plain`, `tlFilter` chỉ có trong `design-system/`). Không sửa `top.js`, vì `design-system/index.html` nạp nó mà không nạp `app.js`, nên cần `AVATAR` của chính nó.
- Kiểm trên trình duyệt, không chặn gì: `index.html` 365 khung RD, không lỗi; `design-system/index.html` 56 khung, không lỗi; RD-71b có ba ô, bấm "Tạo tài khoản" hiện đủ bốn lỗi. Spike chưa có bộ test, bằng chứng là kiểm trên trình duyệt.
- Còn lại: `design-system/` đã bị `05b28d2` xoá ý định "bộ RD không dùng" nhưng đang còn trong cây sau merge. Có giữ hay xoá là việc người quyết, chưa làm.

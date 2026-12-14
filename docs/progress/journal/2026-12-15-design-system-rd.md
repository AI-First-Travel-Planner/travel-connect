# 2026-12-15 · spike/design-system-rd · Design system theo bộ RD

- Ghi nhận: **Sang chốt** "cập nhật design system theo bộ RD đi" → cập nhật trang `spikes/design/design-system/` cho khớp bộ màn RD đã duyệt. Treo: không (spike, đi bằng PR).
- AC:
  1. Khi mở trang design system, thanh dưới là bản của bộ RD: Trang chủ, Khám phá, nút máy ảnh không chữ, Cộng đồng, Tài khoản; thanh nổi, đổi tab có chuyển động như bộ RD.
  2. Khi mở trang design system, mọi chỗ có nhân vật dùng La Cà, không còn nhân vật ghim cũ. Logo giữ ghim nón lá.
  3. Khi sửa thanh dưới hoặc La Cà, chỉ sửa một chỗ trong `design-system/` (dựng HTML, CSS, chuyển động); bộ màn RD và trang design system cùng đổi, bộ màn RD hiện như trước.
  4. Khi mở phần "Màn mẫu", trang phải hiện khung thật của bộ RD, không còn màn SCR-APP cũ.
  5. Khi mở bảng phủ màn, trang phải liệt kê 41 màn RD thay cho 52 màn SCR-APP; trang web và quản trị giữ nguyên.

## Làm

- Chuyển `nav.css`, `nav.js`, `la-ca.js` từ `spikes/design/` vào `spikes/design/design-system/`; chuyển phần CSS thanh dưới và nét vẽ La Cà ra khỏi `app.css`. Bộ màn RD nạp từ chỗ mới.
- Trang design system: thanh dưới năm mục của RD, bấm thử có chuyển động; La Cà thay nhân vật ghim ở Nhận diện, Mascot, StateView, GeneratingProgress; xoá `design-system/mascot.js`. Logo giữ ghim nón lá.
- "Màn mẫu" là khung thật RD-01, 61, 62, 63, 60, 36 nhúng từ `../index.html?man=NN`.
- "Phủ màn": 41 màn RD, cột component dò từ `man-NN.js` (chỉ phần dùng từ design system); trang web và quản trị giữ nguyên.
- Theo review PR #11: phần dựng HTML thanh dưới gộp vào `design-system/nav.js` (`NAVS`, `navBar`); `app.js` chỉ gắn hành động từng nút, `parts.js` gọi thẳng. Mục "Đã chốt" của trang ghi thanh dưới theo bộ RD.

## Kiểm

- Bộ RD: chụp 350 khung trước và sau, tắt chuyển động. 70 khung tự đổi giữa hai lần chụp trước khi sửa nên không so được; 19 khung lệch dưới 60 điểm ảnh do nén, nhìn không khác. Lỗi 404 có từ trước.
- Trang design system: không lỗi script, không file thiếu; đổi tab chạy chuyển động, nút máy ảnh không đổi tab; 6 khung mẫu mở được; lọc "App, bộ RD" ra 41 dòng; mọi link component trỏ đúng.
- Chưa thử trên máy thật.

## Còn lại

- Bộ RD gần như chỉ dùng Button, IconButton, ChipGroup, Snackbar, Dialog, StateView, Switch, Mascot, BottomNav từ design system. Ô nhập, đầu trang, thẻ ảnh của RD vẫn là CSS riêng từng màn trong `app.css`, chưa thành component.
- GeneratingProgress vẫn là bản cũ, khác màn RD-61.
- Bản chép ở `travel-spec` (`afp-design/app/prototype/`) chưa theo.
- Còn mã không dùng: `navIcon` ở `design-system/icons.js`, các hàm `TOP.*` cũ ở `top.js`, CSS nhân vật ghim cũ (`.mc .pin`, `.mc .cap`, `.mc .all`) ở `components.css` và `motion.css`.

# 2026-12-11 · spike/mockups · Nhận diện đề xuất (logo, màu, font)

- Ghi nhận: **Sang yêu cầu** "Chưa có brand: logo, màu và font. tạo cho tôi" ⇒ dựng bộ nhận diện đề xuất ở `spikes/brand/` và áp vào `spikes/mockups/`.
- Luật bị treo, chỉ trong spike: MASTER v0.3 §3 "Chờ brand: không bịa mã màu".
- Hướng: "tường vàng, cửa xanh". Logo: ghim bản đồ đội nón lá, không chứa chữ cái (tên app còn mở, DQ-18).
- Màu: xanh `#0B5A4A` (chính), vàng `#F5B83D` (trang trí), nền `#F6F8F5`, chữ `#13261F`. Các cặp chữ/nền đã tính, đều ≥4.5:1; viền trường ≥3:1. Thay bảng xanh mòng két + cam san hô dùng thử trước đó.
- Font: Be Vietnam Pro (giao diện), Phudu (chỉ tên thương hiệu, vì chỉ có chữ in hoa). Cả hai SIL OFL 1.1, kèm file giấy phép ở `spikes/brand/fonts/`.
- Chưa làm: tra trùng nhãn hiệu cho logo; chốt tên app. Chưa đổi MASTER (repo spec chỉ đọc). Duyệt chính thức ⇒ `design(...)` ở repo spec, cập nhật §3 và phát `CASC-E` trước khi dùng cho app thật.

## Phản hồi cùng ngày

- Ghi nhận: **Sang** xem bản "tường vàng, cửa xanh" và nhận xét "quá xấu"; phần xấu là **giao diện màn hình**; chọn phong cách **"Xanh biển tươi"**.
- Làm: 3 phương án A (đầu trang xanh), B (ảnh lớn), C (cuống vé) trên 3 màn `auth-welcome`, `trip-list`, `plan-detail` ở `spikes/mockups/options/`. Chờ Sang chọn, chưa áp vào mockup chính.
- Bỏ dải màu và hình vẽ giữ chỗ, dùng ảnh thật từ Wikimedia Commons (CC0, phạm vi công cộng, CC BY, CC BY-SA). Tác giả và giấy phép: `spikes/mockups/options/photos/CREDITS.md`.
- Giữ logo và font; logo đổi sang nền xanh biển `#0A6AE0`.

## Chốt phong cách

- Ghi nhận: **Sang chốt** "chọn A với màn chào của B" ⇒ áp vào mockup chính. Luật treo như trên, chỉ trong spike.
- Màu chính `#0862D2` (đậm hơn bản chọn `#0A6AE0` một chút để chữ xanh trên nền xanh nhạt đạt ≥4.5:1), nhấn vàng `#FFC22E`, nền `#F1F6FC`. Bỏ bảng "tường vàng, cửa xanh". Logo và trang `spikes/brand/` đổi màu theo.
- Bố cục mới: SCR-01, 02, 09, 12, 14, 16. Các màn còn lại nhận màu, font và thanh đầu xanh, chưa đổi bố cục.
- Màn chào B thêm logo vì page spec yêu cầu "Logo + tên ứng dụng".
- Ảnh chuyển sang `spikes/mockups/photos/` (kèm `CREDITS.md`).
- Thiếu contract: `place-api` không có field ảnh địa điểm ⇒ B-06 ở `BLOCKERS.md`. Ảnh 6 điểm đến có thể đóng gói trong app.

## Thiết kế lại SCR-01

- Ghi nhận: **Sang yêu cầu** "design lại SCR-01" ⇒ thay bố cục hướng dẫn lần đầu trong mockup. Luật treo như trên, chỉ trong spike.
- Mỗi trang minh hoạ bằng mảnh giao diện của chính app: (1) lưới 6 điểm đến, đã chọn 2; (2) ba phương án kèm chi phí; (3) ba chỗ thiếu dữ liệu với nhãn "chưa xác định", "chưa gồm", "Gợi ý chưa xếp giờ". Chữ của màn giữ nguyên theo page spec.
- Vuốt ngang để chuyển trang đã chạy trong mockup.
- Kiểm trên trình duyệt: cỡ chữ 100% và 130% không tràn, không lỗi console. Chữ bên trong hình minh hoạ giữ cỡ cố định (hình trang trí, ẩn với trình đọc màn hình). Chưa thử trên máy thật.

## Bố cục mới SCR-03 → SCR-08

- Ghi nhận: **Sang chốt** "làm tiếp SCR-03 đến SCR-08" ⇒ đổi bố cục 6 màn trong mockup. Luật treo như trên, chỉ trong spike.
- SCR-03, 05, 06, 07: đầu trang là ảnh điểm đến với tiêu đề lớn (Hội An, Mỹ Khê, TP.HCM, Đà Lạt), form nằm trên tấm nền trắng bo góc. Khác `AppBar` chuẩn của MASTER §4 ⇒ khi dùng thật cần `design(...)`.
- SCR-04 và bước "đã gửi" của SCR-07: phong bì kèm bưu thiếp thay biểu tượng thư. Banner xác minh của SCR-04 đặt trong danh sách chuyến đi thật, bỏ khối giữ chỗ.
- SCR-08: trang chính sách hiện mục lục 12 mục theo `web/privacy-policy`; phần nội dung pháp lý, phiên bản, ngày hiệu lực, email liên hệ để dạng `{…}` vì chưa duyệt. Trang điều khoản còn chờ DQ-03.
- Sửa kèm ở cỡ chữ 130%: nút "Thử lại" trên snackbar bị cắt khi mã tham chiếu dài (mọi màn); snackbar che nút cuối form.
- Kiểm trên trình duyệt: 162 khung không tràn ngang ở 100% và 130%, không trùng id, không lỗi console. Chưa thử trên máy thật và chưa thử khi bàn phím mở.

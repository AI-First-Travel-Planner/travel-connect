# 2026-12-11 · spike/mockups · Đổi giao diện mockup theo mẫu app du lịch

- Quyết định (00-authority §E): **Sang chốt tại chỗ** ngày 11/12/2026, trả lời 3 câu hỏi:
  - "Đổi cả bố cục" — theo mẫu app du lịch: thẻ có ảnh bìa, màn chi tiết có ảnh hero, lịch trình dạng timeline.
  - "Bảng màu đề xuất, gắn nhãn" — dùng một bảng màu đề xuất kiểu du lịch, ghi rõ "đề xuất, chờ brand".
  - "3–4 màn chính trước" — làm thử trên `trip-list`, `trip-detail`, `plan-compare`, `plan-detail`; duyệt hướng rồi mới áp cho các màn còn lại.
- Luật bị treo, **chỉ trong `spikes/mockups/`** (spike, không merge):
  - `08-design-spec.md` luật cứng 1 + mục "Đổi design" (đổi bố cục phải sửa design spec trước).
  - MASTER v0.3 §3 "Chờ brand: không bịa mã màu".
- Chưa đổi: page spec, MASTER (repo spec chỉ đọc). Nếu hướng mới được duyệt cho app thật ⇒ phải có commit `design({page})` ở repo spec + MASTER §3 trước khi task app dùng.
- Giữ nguyên: mọi chữ hiển thị nguyên văn page spec, đủ trạng thái, nhãn dữ liệu thiếu (MASTER §7), tương phản ≥4.5:1 cho chữ, vùng chạm ≥48dp, không tràn ở cỡ chữ 130%.
- Ảnh điểm đến: chưa có ảnh được phép dùng ⇒ khối màu giữ chỗ có nhãn "Ảnh minh hoạ", không lấy ảnh trên mạng.
- Nguồn tham khảo mẫu giao diện: screensdesign.com (travel itinerary app design examples), các case study trên Medium/Contra, GitHub wiki MetisArom/trip-view (nút tạo chuyến đi đặt đầu danh sách).

## Bổ sung cùng ngày · SCR-01 `onboarding`

- Ghi nhận: **Sang chốt** "tôi cần làm ở SCR-01" ⇒ áp phong cách mới cho màn hướng dẫn lần đầu; luật treo như trên, chỉ trong spike.
- Đổi: hình minh hoạ tràn viền ở nửa trên, tấm nội dung bo góc ở nửa dưới, "Bỏ qua" đặt trên hình. Giữ nguyên câu chữ, 3 trang, chấm vị trí, nút chính ở đáy.
- Hình là bản giữ chỗ có nhãn "Minh hoạ (chờ brand)". Thao tác vuốt ngang trong page spec chưa mô phỏng, mockup chỉ có nút.

## Bổ sung cùng ngày · SCR-02 `auth-welcome`

- Ghi nhận: **Sang chốt** "làm tiếp SCR-02" ⇒ áp phong cách mới cho màn chào; luật treo như trên, chỉ trong spike.
- Đổi: mảng ghép 6 ô cho 6 điểm đến ở nửa trên (hình vẽ giữ chỗ, nhãn "Minh hoạ (chờ brand)"), logo + tên app nằm giữa, khối nút ở đáy. Giữ nguyên câu chữ, thứ tự nút và 4 trạng thái.
- Sửa kèm: snackbar che liên kết "Đăng nhập" ở trạng thái lỗi Google và mất mạng (trái AC-F04.4) ⇒ chừa chỗ ở đáy, cả khi cỡ chữ 130%.

# 2026-12-12 · spike/mockups · Design system đề xuất 1.0

- Ghi nhận: **Sang yêu cầu** "từ FL tôi muốn gen-design-spec, trước đó tạo 1 trang design system […] Mục tiêu phải có design system để làm mốc chủ t duyệt rồi mới tiếp tục làm", hướng du lịch, AI-First ⇒ dựng `spikes/design-system/`. **Chưa gen design spec nào; chờ duyệt.**
- Luật bị treo, chỉ trong spike: MASTER v0.3 §3 "Chờ brand: không bịa mã màu".
- Nền: Feature List v1.2 (65 màn: APP 50, WEB 4, QT 11). Bản này còn là nháp chờ ký và khác spec trên `main` (27 màn GĐ1, đăng nhập email) mà Backend đang theo.
- Gồm: nguyên tắc, ngôn ngữ AI, nhận diện, token (màu, chữ, khoảng cách, bo góc, độ nổi, chuyển động), icon, ảnh, 47 component, 6 màn mẫu, web và quản trị, câu chữ, trợ năng, bảng 65 màn → component.
- Ngôn ngữ AI: nón lá vàng + nét đứt = AI đề xuất; nét liền = người dùng đã chọn.

## Chờ Sang duyệt

1. Ngôn ngữ AI.
2. Bộ token. Duyệt xong mới ghi vào `MASTER.md` bằng `design(...)` và phát `CASC-E`.
3. Thanh điều hướng: M1, M2 ba mục; M3 năm mục; AI ở giữa. Mọi tài liệu hiện ghi hai mục (CR-004) ⇒ cần CR.
4. Lấy Feature List v1.2 làm nền dù chưa ký.
5. Không làm chế độ tối.
6. Còn thiếu: ảnh Hà Tiên, Nha Trang, Huế; tên app chính thức; tra trùng nhãn hiệu cho logo.

## Đã kiểm

- 65/65 mã màn, tên, mốc khớp Feature List v1.2.
- Trình duyệt ở 1440, 768, 360: trang không tràn ngang, không lỗi console. Các cặp màu trong bảng đều đạt mức tối thiểu.
- Cỡ chữ 130%: không tràn ở 1440 và 768. Ở 360, khung mẫu hẹp hơn máy thật nên thanh điều hướng năm mục tràn 3px và bảng so sánh của `DecisionBar` tràn 20px ⇒ đo lại khi dựng màn.
- Chưa thử trên máy thật và với trình đọc màn hình.

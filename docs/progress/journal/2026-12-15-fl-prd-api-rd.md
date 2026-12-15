# 2026-12-15 · spike/tinh-nang-userflow-rd · FL, userflow, PRD, API contract theo bộ RD

- Ghi nhận: **Sang chốt** "từ bản design hãy viết FL cho dự án với design mới, format giống skill gen FL (không sánh FL cũ ở travel-spec). Mục tiêu: viết lại FL, userflow -> PRD -> Thiết kế API Contract để backend xử lý" → viết bộ tài liệu mới từ prototype RD. Treo: không (spike tài liệu, đi bằng PR; không chạm `specs/`).
- Các điểm đã chốt (grilling):
  1. Sang chốt "không chia giia đoạn nữa chỉ chia theo mức độ ưu tiên" → FL, PRD, API chỉ gắn mức ưu tiên, bỏ nhãn GĐ1/GĐ2/GĐ3. Chạm hơn một hệ (PRD-GDn, backend) ⇒ thêm dòng `afp-ecosystem/progress/DECISIONS.md` khi đưa sang travel-spec (`specs/` chỉ đọc ở repo này).
  2. Thang MoSCoW. Sang chốt "Q1-b": mục vượt SOW (chat, xuất video, mẫu visa, tiền tệ, quét hoá đơn, sự kiện, đóng góp địa điểm) xếp ưu tiên theo giá trị như mục khác và **vẫn viết API**. Vượt SOW ⇒ cần CR phía hợp đồng; ghi chú ở PRD.
  3. API chung cho mọi điểm đến ở Việt Nam; dữ liệu nạp dần.
  4. Giữ path và shape 27 endpoint đang `impl`; phần mới mở rộng bằng field tuỳ chọn hoặc contract domain mới; breaking ghi `CASC-E`.
  5. Thêm workspace `AD` `[ĐỀ XUẤT]`: xem báo cáo, ẩn nội dung, khoá tài khoản; có API admin, chưa có design.
  6. Ghi markdown ở `spikes/design/rd-spec/`: `FEATURE-LIST.md` (FL-1.0), `USERFLOW.md` (Mermaid, quy tắc trên cạnh), `PRD.md` (PRD-1.0), `api-contracts/*.md` theo `_conventions.md`; đi bằng PR.
  7. Thứ tự FL → userflow → PRD → API, dừng duyệt sau mỗi tầng.
  8. Sang chốt "ok hết" vòng 2:
     - Thời gian thực: WebSocket cho chat và thay đổi chuyến chung; còn lại REST; rớt kết nối thì đồng bộ lại qua REST theo con trỏ `since`.
     - Cùng sửa: sửa theo thao tác, `version` từng hoạt động, xung đột chỉ khi cùng một hoạt động, có nhật ký; PUT cả lịch giữ để tương thích.
     - Vai trò chuyến chung: Chủ chuyến · Người sửa · Người xem; mời bằng link, mã, tên người dùng; lời mời hết hạn 7 ngày; chủ xoá tài khoản ⇒ chuyển cho người sửa lâu nhất, không có thì xoá chuyến.
     - Hạn mức AI theo ngày, cấu hình ở máy chủ, mặc định 5 lập lịch · 30 câu trợ lý · 10 quét hoá đơn (đề xuất, chưa đo); hết lượt `429 AI_QUOTA_EXCEEDED` kèm thời điểm dùng lại.
     - Ảnh: URL ký, tải thẳng lên kho; máy chủ xoá EXIF GPS, ≤10 MB, kiểm nội dung trước khi công khai. PDF, Word, video dựng trên máy.
     - Quên mật khẩu: một câu chung cho mọi email; design màn quên mật khẩu sửa theo.
     - Tour, sự kiện: danh mục riêng nhập qua API admin, có liên kết nhà cung cấp, app không bán vé.
  9. Mặc định không bị sửa: thông báo đẩy FCM; xin quyền vị trí đúng lúc cần, không lưu toạ độ (lệch ADR-E05 D1, cần ADR); hồ sơ và chuyến mặc định riêng tư; ngoại tuyến có cache mã hoá và hàng đợi theo thao tác; xoá tài khoản gồm mọi dữ liệu mới, tin trong nhóm ghi "Người dùng đã xoá".
- Kết quả tầng 1: `spikes/design/rd-spec/FEATURE-LIST.md` (FL-1.0): 90 mã F (Must 30 · Should 34 · Could 26), 31 mã có phần cần CR; phủ Đủ 69 · Thiếu một phần 10 · Thiếu 7 (workspace AD) · N/A 4. Chờ Sang duyệt trước khi viết userflow.
- Sang duyệt FL, chốt thêm (bản FL v1.1):
  10. Link chia sẻ: "Bắt buộc cài app" → chưa cài thì link mở Google Play; không có trang web xem chuyến, không có đường đọc công khai. Cần App Links, lệch `02-tech-stack.md` ("GĐ1 không dùng App Links") ⇒ ghi ở tầng API, cần Mobile TL sửa rule.
  11. Mã giới thiệu: "Bỏ khỏi FL và API" → F-14 Won't, gỡ khung 39m.
  12. Quản trị: "Vẽ design AD trước" → vẽ 10 màn AD trước userflow.
  13. Khung thiếu: "Duyệt, vẽ khung thiếu trước" → vẽ bổ sung vào prototype RD trước userflow, mỗi màn duyệt rồi mới vẽ màn sau.
- Vẽ khung thiếu (mục 5 FL) xong, mỗi màn một commit sau khi Sang duyệt: RD-72 (câu chung), RD-61 (huỷ), RD-62 (phương án thay thế, hết lượt lên lịch lại), RD-01 và RD-54 (hết lượt AI), RD-13 (vai trò, "Chủ chuyến"), RD-36 (Đã lưu: bài), RD-60 (bài đã dịch), RD-71 (tài khoản bị khoá), RD-74 (WB-03 xoá tài khoản trên web).
  14. Sang chốt: "vẽ AD bằng admin.html riêng" → 10 màn AD vẽ ở `spikes/design/admin.html`, khung màn hình máy tính 1440px, dùng chung token và biểu tượng với prototype app; prototype điện thoại không đổi. Vẫn duyệt từng màn rồi mới commit.
  15. Sang hỏi "tại sao lại dùng design system cũ", rồi chốt "xóa các thứ liên quan đến design system cũ", chọn xoá tệp không dùng → `admin.html` bỏ `components.css`, style gốc kiểu RD viết trong `admin.css`. Xoá khỏi `spikes/design/design-system/` các tệp không màn nào nạp: trang design system cũ (`index.html`, `ds.js`, `page.css`, `parts.js`), `mascot.js`, `calendar.css`, `calendar.js`, `top.css`, `top.js`, `icons.js`. Hằng `AVATAR` chuyển từ `top.js` sang `app.js`. Còn giữ `tokens.css`, `components.css`, `motion.css` (bộ RD vẫn nạp). Kiểm: bảng khung RD tải không lỗi console. Không treo luật nào.
  16. Sang duyệt AD-01 (đăng nhập quản trị) và AD-02 (hàng báo cáo), kèm quy tắc: quản trị viên bắt buộc nhập mã 6 số khi đăng nhập; nhiều người báo cùng một nội dung thì gộp một dòng, xếp theo lượt báo giảm dần, bằng lượt thì cái chờ lâu hơn trước.
  17. Sang duyệt AD-03 (chi tiết báo cáo), kèm quy tắc: "Giữ nguyên" làm ngay, ẩn và khoá phải xác nhận; xử lý xong mọi người báo nhận thông báo kết quả, người bị báo không biết ai báo; nội dung bị ẩn thì người đăng nhận thông báo "vi phạm quy tắc cộng đồng", không ghi lý do cụ thể; khoá tài khoản thì đăng xuất mọi máy, mọi bài, bình luận, lịch trình chia sẻ ẩn với tất cả, mở khoá ở AD-04; mọi việc xử lý hoàn tác được trong 5 giây. Tin nhắn bị báo chỉ hiện đúng tin đó.
  18. Sang duyệt AD-04 (tài khoản bị khoá), kèm quy tắc: mở khoá thì người dùng nhận email báo (lúc bị khoá không vào app được); nội dung hiện lại trừ nội dung đã ẩn vì báo cáo; yêu cầu xem lại vẫn qua email hỗ trợ (RD-71), trang không có hàng chờ yêu cầu xem lại; mở khoá phải xác nhận, hoàn tác được trong 5 giây.
  19. Sang duyệt AD-05 (đóng góp địa điểm: địa điểm mới, đề xuất sửa, báo đóng cửa), kèm quy tắc: chưa nhận thì chọn lý do có sẵn, người gửi thấy đúng câu đó ở Đóng góp của tôi; báo đóng cửa gộp theo địa điểm; xử lý xong mục rời hàng chờ, lịch sử ở AD-10; hệ thống gắn nhãn "Có thể trùng" khi gần nơi có sẵn và tên giống, quản trị viên quyết. Ghi chú vận hành: một phiên khác từng chuyển thư mục làm việc sang `chore/xuat-anh-la-ca`; Sang chốt chuyển về `spike/tinh-nang-userflow-rd` để vẽ tiếp AD.

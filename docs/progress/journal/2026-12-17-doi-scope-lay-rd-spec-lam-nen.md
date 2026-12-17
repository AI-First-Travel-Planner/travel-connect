# 2026-12-17 · app/docs/dong-bo-fl-prd-userflow · Đổi scope, lấy bộ RD làm nền

- Ghi nhận: người chạy phiên chốt (chưa xác nhận là Sang hay Nhi, xem bên dưới) "bỏ mấy cái quyết định trước đó lấy FL.PRD, USERFLOW làm nền tôi đã đổi scope nên đổi" ⇒ `docs/rd-spec/{FEATURE-LIST,USERFLOW,PRD}.md` là nền của phạm vi; quyết định, journal, rule và `PRD-GDn` cũ chỉ còn là lịch sử. Không treo luật nào.
- Ghi nhận: cùng người chốt chọn "Theo PRD" khi ba tài liệu vênh nhau ⇒ FL và USERFLOW sửa cho khớp PRD; chọn "Sửa cả rule 02 và CLAUDE.md" ⇒ cập nhật hai file đó theo phạm vi mới.
- Việc làm (sau review ba tài liệu):
  - FL v1.5 → v1.6: F-48 link chưa cài app mở trang web chờ, bỏ "cần App Links"; F-36 ghi chấm điểm tour (Cần CR), coverage Thiếu một phần; bảng Đếm sửa Could 24, Won't 2, phủ Đủ 80 · Thiếu một phần 4; F-78 vào sitemap; mục "PRD nguồn" trỏ PRD.
  - USERFLOW v1.0 → v1.1: sơ đồ UF-08 sửa nút Google Play thành trang web chờ; bỏ F-79 khỏi UF-13 và ghi "Won't, không có luồng" ở bảng truy vết; thêm R-11.6 (dịch bài, F-78); trích FL v1.6.
  - PRD v0.7 → v0.8: trích FL v1.6, USERFLOW v1.1; FR-LT-36 ghi Cần CR cho chấm điểm; FR-KP-78 nối R-11.6; AC-TK-04.6, AC-TK-11.4 viết lại Given/When/Then; thêm OQ-28 (nơi tính khoảng cách check-in 1 km, vênh NFR-02) và gắn AC-KP-62.3; sửa chữ còn sót ở Mục 5, Mục 6, OQ-24; Mục 11 thêm bảng hạng mục cần ADR-AP. Còn 15 câu hỏi mở.
  - `.claude/rules/02-tech-stack.md`: bỏ các câu "GĐ1 không dùng thông báo đẩy", "không CSDL cục bộ", "GĐ1 không App Links"; thêm mục cuối "Hạng mục cần ADR-AP" (FCM, WebSocket, kho offline mã hoá, dựng PDF/Word/video, camera/ảnh/vị trí). **Chưa chọn package, chưa ghim, chưa duyệt**.
  - `CLAUDE.md`: dòng Giai đoạn đổi thành Phạm vi theo `docs/rd-spec/`; điểm đến là mọi nơi ở Việt Nam.
- Không đổi (không treo được hoặc không có quyền sửa): `01-hard-rules.md` (#1 vẫn trỏ `specs/afp-app/docs/specs/`, cần người có quyền sửa file đó trỏ sang `docs/rd-spec/`); hard rule #5 và #6 (package mới và đổi kiến trúc vẫn cần gật từng package và ADR-AP, `00-authority` §C, §D); `specs/` là submodule chỉ đọc.
- Việc người quyết cần xác nhận: tên người chốt (điền lại dòng đầu nếu là Sang hoặc Nhi, theo `00-authority` chỉ hai người này chốt tại chỗ); F-02 đăng nhập Google xếp Must trong khi ADR-E06 còn `Proposed` (BLOCKERS B-03); sau khi đổi scope, các phiếu TASK cũ ghim `PRD-GDn` cần soát lại.

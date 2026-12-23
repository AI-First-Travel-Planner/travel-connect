# 2026-12-23 · PRD v0.9 theo backend staging

## Quyết định
Ghi nhận: Sang chốt 23/12/2026, trả lời bốn câu hỏi về bảng lệch ở `docs/rd-spec/api-contracts/README.md` §1.7 (PR 56), nguyên văn lựa chọn:
- Xác thực (AC-TK-05.1, email qua Backend): "Sửa PRD theo staging"
- Lịch trình và AI (R-03.1 một lượt mỗi chuyến; sửa lịch một `PUT`; tối ưu đồng bộ): "Theo staging cả ba"
- Cộng đồng (CQ-D12, E03, E08, E09, E14, E17; xoá tài khoản; công tắc thông báo): "Nhận theo staging cả nhóm"
- Link chia sẻ, link mời (CQ-D13): "Theo staging, không App Links"

Sau đó Sang: "ok, sửa PRD ở PR riêng". Không treo hard rule nào: PRD ở `docs/rd-spec/` của repo app, `specs/` không đổi.

## Sửa trong PRD (v0.8 → v0.9)
- FR-TK-05, AC-TK-05.1, 05.2, E-01, OQ-05: Firebase tự khoá sai mật khẩu, mức do Firebase đặt; email và Google đăng nhập thẳng Firebase.
- AC-AI-16.4, 16.5, 22.6, AC-KP-64.4, Mục 7 R-03.1: một lượt chạy một lúc cho mỗi chuyến; chuyến khác nhau không chặn nhau.
- Quy tắc chung nhóm C, AC-LT-25.7, AC-CD-47.2, NFR-13, Mục 7 R-07: lưu cả lịch kèm `version` của lịch; hoàn tác là lưu lại bản trước; khác `version` là xung đột, kể cả khi sửa hai hoạt động khác nhau.
- FR-CD-48, AC-CD-48.3, 48.4: hai công tắc Ngày đi, Chi phí; lịch trình luôn hiện.
- AC-KP-64.2: chép hỏi ngày đi và ngân sách.
- Mục 11: thêm việc design RD-71e, RD-14c, RD-08 (chép), RD-13m.

## Sửa theo review lần 1 (trên `d7112c5`, CHANGES-REQUESTED)
- AC-KP-64.2: ngày đi và ngân sách **bắt buộc**, số người tuỳ chọn (`community-api.md` §2.9 đã ký), bỏ "bỏ trống được".
- AC-AI-22.6: ví dụ đổi sang "Chủ chuyến vừa gửi từ máy khác" (chỉ Chủ chuyến tạo lượt, AC-AI-22.7).
- Bản cũ còn sót, đổi theo `version` cả lịch: mô tả FR-CD-47, AC-CD-47.3, Input/Output FR-LT-25, AC-TK-13.4; mô hình dữ liệu chuyển `version` từ Hoạt động sang Lịch trình.
- NFR-17: khoá đăng nhập do Firebase đặt.
- AC-LT-25.7, RD-13m: bỏ lựa chọn "áp lại thay đổi lên bản mới" (có thể đè bản mới), theo `itinerary-api.md` §2.8 "tải lại, không ghi đè". AC-CD-48.4: bỏ "lối tắt Ngày đi" (UX chưa có trong RD-14c).

## Sửa theo review lần 2 (trên `5f0a355`, CHANGES-REQUESTED)
- Ba chỗ còn "chọn bản giữ", đổi theo "tải lại, không ghi đè" (`itinerary-api.md` §2.8): mô tả FR-TK-13, AC-TK-13.4 (hàng đợi lúc mất mạng: dừng thao tác còn lại của chuyến, RD-39h liệt kê thay đổi chưa gửi được để làm lại), AC-CD-47.2. Thêm việc design RD-39h ở Mục 11. Cách xử lý hàng đợi là suy luận theo quyết định, cần Sang duyệt.

## Không sửa, vì PRD không ghi
- Tối ưu đồng bộ: PRD không ghi chạy nền; AC-LT-34.1 "đang tính" vẫn đúng.
- App Links: PRD đã ghi không App Links (AC-CD-48.6, OQ-23).
- Bình luận 300 ký tự, luật tên người dùng, `saveCount`, xoá tài khoản xoá ngay bài và bình luận, công tắc chỉ tắt đẩy (AC-TK-12.1 đã đúng): PRD không ghi mức cụ thể; mức nằm ở contract nháp (PR 56).

## Đính chính lúc hỏi
Câu hỏi về lịch trình ghi hệ quả "mất hoàn tác từng thao tác". Kiểm lại contract (`optimize.md` §2.0, `itinerary-api.md` §2.10): hoàn tác trên staging là `PUT` lại bản trước, nên **hoàn tác vẫn còn**; hệ quả thật là xung đột theo cả lịch. Nhẹ hơn điều đã nêu, quyết định không đổi.

## Cần làm sau
- `USERFLOW.md` (R-03.1, R-07.6, R-08.5, R-08.7) còn ghi bản cũ; PRD thắng khi vênh (CLAUDE.md), sửa USERFLOW khi Sang yêu cầu.
- `TECH-ARCHITECTURE.md:246` còn ghi `version` từng hoạt động (NFR-13): cần sửa theo NFR-13 mới; tài liệu kiến trúc, chờ Sang hoặc Mobile TL.
- `CLAUDE.md` còn ghi "PRD v0.8".
- Dòng quyết định ở `afp-ecosystem/progress/DECISIONS.md` qua PR repo spec.

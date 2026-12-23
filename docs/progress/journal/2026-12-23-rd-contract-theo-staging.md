# 2026-12-23 · Contract nháp RD khớp backend staging

Nguồn: thay đổi chưa commit ở worktree `tc-rd-contract-staging` (viết 22/12), đưa lên PR ngày 23/12 theo lời Sang.

## Quyết định
Ghi nhận: Sang chốt 22/12/2026 "Khớp backend staging" → endpoint nào staging đã có thì contract nháp trong `docs/rd-spec/api-contracts/` theo đúng đường dẫn, request, response của staging; phần nháp có mà staging chưa có thì giữ, ghi `[chưa có trên staging]`. Không treo hard rule nào: đây là bản nháp ở repo app, bản chính thức ở `specs/afp-ecosystem/api-contracts/` không đổi (rule 09, §D).

Câu chốt nguyên văn ghi trong `docs/rd-spec/api-contracts/README.md` dòng 7.

## Đổi chính
- §1.2 Xác thực: bỏ đề xuất "email đi qua Backend, trả custom token" (journal mục 47, 15/12). Email và Google gọi thẳng Firebase; số điện thoại đi qua Backend; thiếu tài khoản ⇒ `403 ACCOUNT_NOT_REGISTERED`, app gọi `POST /account/me`.
- §1.5 Danh sách: bỏ con trỏ `cursor`, `page {nextCursor, hasMore}` (CQ-E01); mọi danh sách dùng `limit`, `offset`, `pagination {limit, offset, total}`.
- Khoá sai mật khẩu email do Firebase tự áp, lệch AC-TK-05.1 (ghi ở §1.7).
- Một lượt lên lịch mỗi lúc **cho mỗi chuyến** (staging), lệch R-03.1 (mỗi người).
- §1.7 (mới): bảng đối chiếu nháp với staging. 141 dòng gắn `[chưa có trên staging]`.

## Sửa theo review lần 1 (trên `996dbb8`, CHANGES-REQUESTED)
- Thân mục chỉ đổi tiêu đề: `notification.md` §2.5 theo bảng §2.0; `account.md` §2.15, §2.16 chỉ trỏ sang notification §2.5; `itinerary.md` §2.2 theo `place-api.md` §2.1 (theo điểm đến, offset); `place.md` §2.5–2.7 theo §2.0. `account.md` §2.2, §2.4 và mock: ghi rõ khoá sai mật khẩu email do Firebase, hai endpoint chỉ là đề xuất.
- Bỏ hết `page {nextCursor, hasMore}`: `chat.md`, `event.md`, `notification.md`, `place.md` dùng `pagination {limit, offset, total}`.
- Bảng CQ (README, `share.md`, `profile.md`, `saved.md`): CQ-D12, D13, E03, E08, E09, E14, E17 đổi từ "đã chốt như bản nháp" thành "lệch staging, chờ Sang chốt", giữ quyết định 17/12 làm vết.
- `shared-trip.md`: thuật ngữ, câu ngày lịch, mock theo `showDates`, `showCost`, `isNew`. `feed.md` lỗi theo trường dùng `content`. `event.md` bỏ ô thừa ở bảng request.

## Sửa theo review lần 2 (trên `d2d8e59`, CHANGES-REQUESTED)
- `notification.md` §2.1–2.4 theo `notification-api.md` v0.1 đã ký: bỏ `tab`, `meta.unreadByTab` khỏi shape hiện hành; §2.2 trả `{notification, unreadCount}`; §2.3 không có thân; §2.4 chỉ `{unreadCount}`. Ba tab gắn `[chưa có trên staging]` ở §1.2, §1.4, §3, mock.
- Bảng CQ con: `shared-trip.md` CQ-E08, E09 và `feed.md` CQ-E03 đổi sang "lệch staging, chờ Sang chốt" như README.
- `shared-trip.md` §2.4 bỏ cách gọi "phần `cost`/`itinerary` được cho xem"; `ontrip.md` trỏ thẳng `notification.md` §2.5 và `/notification/settings`; `event.md` §2.4 ghi rõ `total` khác `pagination.total`.

## Review lần 3 (trên `65259cc`): APPROVE
Sửa luôn 4 chỗ sót không chặn: mock `notification.md` §2.1, §2.3 bỏ `tab=all`; `Notification.tab` ở bảng enum gắn `[chưa có trên staging]`; cột Công tắc ở `notification.md` §1.4 ghi công tắc staging ở `/notification/settings`; `shared-trip.md` §2.3 CQ-E09 ghi lệch staging, chờ Sang chốt.

## Quyết định 23/12 về bảng lệch README §1.7
Ghi nhận: Sang chốt 23/12/2026, trả lời bốn câu hỏi (nguyên văn lựa chọn):
- Xác thực (AC-TK-05.1, email qua Backend): "Sửa PRD theo staging"
- Lịch trình và AI (R-03.1 một lượt mỗi chuyến; sửa lịch một `PUT`; tối ưu đồng bộ): "Theo staging cả ba"
- Cộng đồng (CQ-D12, E03, E08, E09, E14, E17; xoá tài khoản; công tắc thông báo): "Nhận theo staging cả nhóm"
- Link chia sẻ, link mời (CQ-D13): "Theo staging, không App Links"

→ Contract nháp: bảng CQ đổi "chờ Sang chốt" thành "Sang chốt 23/12/2026: theo staging"; README §1.7 ghi quyết định. Không treo hard rule nào (nháp ở repo app, `specs/` không đổi). Hệ quả đã nêu lúc hỏi và được nhận: mất hoàn tác từng thao tác sửa lịch (R-09.2, AC-LT-25.7); chủ chuyến tắt được ngày đi; tác giả thấy số lượt lưu. **Đính chính 23/12:** hoàn tác không mất. Trên staging, hoàn tác là `PUT` lại bản trước (`optimize.md` §2.0, `itinerary-api.md` §2.10). Hệ quả thật là xung đột tính theo `version` của cả lịch (AC-LT-25.7), nhẹ hơn điều đã nêu, nên quyết định không đổi (journal `2026-12-23-prd-theo-staging.md`).

## Cần làm sau
- Sửa PRD (`docs/rd-spec/PRD.md`) theo các quyết định trên: PR riêng, commit `spec(`.
- Quyết định chạm Backend và contract ecosystem: thêm dòng vào `afp-ecosystem/progress/DECISIONS.md` qua PR repo spec (submodule `specs/` chỉ đọc ở repo này).
- Bản nháp chuyển sang `specs/afp-ecosystem/api-contracts/` qua PR repo spec + `registry.md` + `CASC-E` khi Backend duyệt (README dòng 4).

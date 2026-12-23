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

## Cần quyết sau
- Các lệch so với PRD ghi ở §1.7 (AC-TK-05.1, R-03.1, …) cần Sang và Backend xem: sửa PRD hay sửa staging.
- Bản nháp chuyển sang `specs/afp-ecosystem/api-contracts/` qua PR repo spec + `registry.md` + `CASC-E` khi Backend duyệt (README dòng 4).

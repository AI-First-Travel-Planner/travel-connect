# 2026-12-17 — Chốt hai câu hỏi chặn contract nhóm B (lên lịch bằng AI)

Người làm: (để trống)

## Bối cảnh

Viết contract bộ RD theo từng nhóm, mỗi nhóm dừng chờ duyệt (`docs/rd-spec/api-contracts/README.md`). Nhóm A xong (account, web-account,
feedback). Nhóm B (FR-AI: RD-01, 31, 61, 62, 64, 65) bị chặn bởi hai câu hỏi ở `spikes/design/TINH-NANG.md` mục Tổng hợp, câu 1 và 2.

## Quyết định (Sang chốt tại chỗ, 17/12/2026)

Lời yêu cầu: "hỏi để chốt". Trả lời trong hộp hỏi:

1. **Điểm đến:** "Nơi bất kỳ ở Việt Nam" (đi khác đề xuất ban đầu là 6 điểm đến cố định).
2. **Ngân sách:** "Sửa design: nhập số tiền" (đổi mockup RD-01 từ mức chữ Tiết kiệm, Vừa phải, Thoải mái sang ô nhập số tiền VND,
   khớp FL-04).

Ghi nhận: Sang chốt hai điều trên → sửa mockup RD-01 (`design(RD-01)`), rồi viết contract nhóm B; treo hard rule #1 theo
`00-authority` §A.

## Hệ quả đã thấy trước (chưa làm, cần xử lý riêng)

- Điểm 1 đi xa hơn backend hiện có: bảng `destination` chỉ 6 dòng (V5), dữ liệu địa điểm chỉ 6 nơi (FL-35, ADR-E04), AI lên lịch
  dựa trên kho địa điểm này. Nơi bất kỳ chạm ADR-E04 và schema (rule #6, `00-authority` §D không nới): contract ghi là đề xuất, kèm
  phiếu CR và câu hỏi mở về nguồn dữ liệu địa điểm ngoài 6 nơi. Chạm >1 hệ: cần thêm dòng `afp-ecosystem/progress/DECISIONS.md`
  (thư mục `specs/` chỉ đọc ở repo này, ghi qua PR bên `travel-spec`).
- Điểm 2 cần sửa design trước (rule 08, "Đổi design"): `design(RD-01)`, rồi PRD (FR-AI Input/Output, thực thể Chuyến đi), rồi page
  spec ở `specs/` qua phiếu CR.

## Việc tiếp theo

- Sửa mockup RD-01 ô ngân sách (`spikes/design/man-01.js`) và PRD dòng ngân sách.
- Viết `docs/rd-spec/api-contracts/` nhóm B.

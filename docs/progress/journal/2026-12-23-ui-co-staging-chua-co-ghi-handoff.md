# 2026-12-23 · UI có mà backend staging chưa có ⇒ ghi handoff cho Sang duyệt

## Câu chốt (nguyên văn)

> "khi UI có mà staging chưa có thì ghi vào handoff cho Sang duyệt và Sang sẽ điều chỉnh backend"

Người chốt: Sang (chủ dự án), theo `00-authority` §E.

## Hiểu và áp dụng

- Khi màn, nút hay trường đã có trên UI (design, RD, mã app) mà **backend staging** chưa có field, endpoint hay hành vi tương ứng (kiểm bằng gọi staging hoặc mã `travel-backend` `origin/main`, không suy từ contract):
  1. Ghi phần thiếu vào file handoff trong `docs/progress/cr-drafts/HANDOFF-backend-<chủ đề>.md`. Chủ đề đã có file thì bổ sung, chưa có thì tạo file mới theo khung `HANDOFF-backend-lich-trinh-rd.md`.
  2. Mỗi mục ghi: field/route cần thêm, kiểu, màn dùng, căn cứ đối chiếu (kết quả gọi staging hoặc `file:dòng` + sha backend).
  3. Trạng thái mục là **chờ Sang duyệt**. Sang duyệt rồi tự điều chỉnh backend.
- App không tự chế field ngoài backend. Trong lúc chờ, app ẩn phần đó hoặc báo "chưa hỗ trợ" và không thêm dữ liệu giả vào `lib/` (xem quy ước không giả/mock).
- Thêm hoặc cập nhật một dòng trong `docs/progress/BLOCKERS.md` trỏ tới file handoff (như B-13).

## Luật bị treo

Không treo hard rule nào. Quyết định này bổ sung cách xử lý cho `09-ecosystem` (field thiếu ⇒ ESCALATION): bước đầu là handoff để Sang duyệt. Đổi contract ở travel-spec vẫn đi theo luồng CR/ESCALATION như cũ (`00-authority` §D).

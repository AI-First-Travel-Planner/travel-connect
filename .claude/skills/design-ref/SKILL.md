---
name: design-ref
description: Dùng khi user gõ /design-ref [thương hiệu], hoặc muốn mượn phong cách (màu, chữ, khoảng cách, bo góc) của một trang/ứng dụng có tiếng để tham khảo khi vẽ mockup trong spikes/design.
---
# Skill: design-ref

Tra DESIGN.md của thương hiệu khác trong bộ `awesome-design-md` (VoltAgent, MIT) — **chỉ để tham khảo**.

## Nguồn
- Bản clone cục bộ: `refs/awesome-design-md/design-md/<thương-hiệu>/DESIGN.md`
- Không commit (đã loại trong `.git/info/exclude`). Thiếu thư mục ⇒ báo user và đưa lệnh:
  `git clone --depth 1 https://github.com/VoltAgent/awesome-design-md.git refs/awesome-design-md`
- Cập nhật: `git -C refs/awesome-design-md pull`

## Cách làm
1. Không có tên thương hiệu ⇒ `ls refs/awesome-design-md/design-md` rồi gợi ý 3–5 cái hợp app du lịch (vd airbnb, uber, spotify, pinterest) kèm một câu vì sao.
2. Có tên ⇒ đọc **cả file** DESIGN.md (không đọc tóm tắt), trích phần user cần: bảng màu, thang chữ, khoảng cách, bo góc, bóng, component.
3. Đối chiếu với `specs/afp-design/app/MASTER.md` và `DESIGN.md` ở gốc repo (cùng khuôn, giá trị mockup): nêu chỗ khớp, chỗ khác.

## Ranh giới (rule 08)
- Màu, cỡ chữ, khoảng cách chính thức **lấy từ token trong MASTER.md**, không chép mã màu từ DESIGN.md vào spec hay mã app.
- Muốn đưa một ý từ DESIGN.md vào hệ thống thật ⇒ sửa design spec trước (`design({page})`), theo rule 08 "Đổi design".
- Không dựng giao diện nhái thương hiệu khác (logo, tên, bố cục nhận diện) — chỉ mượn nguyên tắc.

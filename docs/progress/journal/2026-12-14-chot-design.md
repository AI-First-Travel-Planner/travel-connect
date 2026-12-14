# 14/12/2026 — Chốt bản design

- Ghi nhận: **Sang chốt** "chốt bản design ở thư mục ondetour-redesign đổi tên thành design của dự án và các mockup hay screen khác đổi tên thành version cũ"; chọn tên `design/` ở gốc repo, đổi ngay.
- Treo: cây thư mục ở rule 03 và quy ước "spike đặt ở `spikes/`" của rule 02 đối với `design/`.

## Đổi tên

| Trước | Sau | Vai trò |
|---|---|---|
| `spikes/ondetour-redesign/` | `design/` | Bản design đã chốt |
| `spikes/mockups/` | `spikes/mockups-cu/` | Bản cũ |
| `spikes/screens/` | `spikes/screens-cu/` | Bản cũ |

`spikes/design-system/` và `spikes/brand/` giữ tên vì `design/` đang dùng.

## Còn lại

- Ảnh và `CREDITS.md` đã chuyển sang `design/photos/` (Sang yêu cầu "chuyển ảnh sang design/ luôn đi"). `design/` không còn lấy gì từ bản cũ; bản cũ và `spikes/design-system/`, `spikes/brand/options/` lấy ảnh từ đây.
- Spec design chính thức ở `specs/afp-design/app/` chưa đổi theo (submodule chỉ đọc, sửa ở repo `travel-spec`).
- Journal cũ giữ nguyên đường dẫn cũ.
- `spikes/brand/options/` thiếu `form.css`, `form.js` trong `spikes/design-system/` từ trước khi đổi tên.

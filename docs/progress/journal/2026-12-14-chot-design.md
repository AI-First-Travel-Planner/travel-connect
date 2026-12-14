# 14/12/2026 — Chốt bản design

- Ghi nhận: **Sang chốt** "chốt bản design ở thư mục ondetour-redesign đổi tên thành design của dự án và các mockup hay screen khác đổi tên thành version cũ"; chọn tên `design/` ở gốc repo, đổi ngay.
- Treo: cây thư mục ở rule 03 và quy ước "spike đặt ở `spikes/`" của rule 02 đối với `design/`.

## Đổi tên

| Trước | Sau | Vai trò |
|---|---|---|
| `spikes/ondetour-redesign/` | `design/` | Bản design đã chốt |
| `spikes/mockups/` | `spikes/mockups-cu/` | Bản cũ |
| `spikes/screens/` | `spikes/screens-cu/` | Bản cũ |

## Brand và design system

Sang yêu cầu "chuyển brand với design system đã chốt sang design".

| Trước | Sau |
|---|---|
| `spikes/design-system/` | `design/design-system/` |
| `spikes/brand/{fonts,logo,mascot/mascots.js}` | `design/brand/` |
| `spikes/brand/` phần còn lại (trang so sánh phương án) | `spikes/brand-cu/` |

Trang design system vẫn dùng nhân vật ghim cũ trong `mascot.js`, chưa đổi sang La Cà.

## Còn lại

- Ảnh và `CREDITS.md` đã chuyển sang `design/photos/` (Sang yêu cầu "chuyển ảnh sang design/ luôn đi"). `design/` không còn lấy gì từ bản cũ; bản cũ và `design/design-system/`, `spikes/brand-cu/options/` lấy ảnh từ đây.
- Spec design chính thức ở `specs/afp-design/app/` chưa đổi theo (submodule chỉ đọc, sửa ở repo `travel-spec`).
- Journal cũ giữ nguyên đường dẫn cũ.
- `spikes/brand-cu/options/` thiếu `form.css`, `form.js` trong `design/design-system/` từ trước khi đổi tên.

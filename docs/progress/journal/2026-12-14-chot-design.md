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

## Dọn repo theo SpecFlow

Sang yêu cầu "sau khi tôi design thì repo rác nhiều quá dọn sạch và chuẩn specflow"; chọn gom khảo sát vào `spikes/research/`, xoá bản cũ, chuyển design về `spikes/design/`.

| Việc | Chi tiết |
|---|---|
| Chuyển | `design/` sang `spikes/design/`; `reports/` và `research_notes/` sang `spikes/research/` (ghi chú ở `notes/`) |
| Xoá khỏi git | `spikes/mockups-cu/`, `spikes/screens-cu/`, `spikes/brand-cu/`; lấy lại từ lịch sử nhánh `spike/mockups` |
| Xoá file cục bộ | cache build (`flutter clean`), log crash Java, ảnh và log trong `.playwright-mcp/` |
| Sửa | khung "Chạy thử" của trang design system (nhúng demo trong `brand-cu`) thành link tới bộ màn đã chốt |

Dòng "Treo: cây thư mục ở rule 03" ở đầu file hết hiệu lực vì design đã về lại `spikes/`.

Còn lại:

- `docs/progress/cr-drafts/` nằm ngoài cấu trúc SpecFlow; chỗ đúng là `afp-ecosystem/cr/` ở repo `travel-spec`.
- `spikes/design/` chưa đưa vào `specs/afp-design/app/`; việc đó đi bằng PR riêng ở `travel-spec`.

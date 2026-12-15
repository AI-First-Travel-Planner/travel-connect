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

## Bộ màn RD (13 và 14/12)

- Ghi nhận: **Sang chốt** "lưu ý thêm vẽ từng màn tôi duyệt mới vẽ tiếp". 41 màn RD, trạng thái duyệt ghi ở `spikes/design/DANH-MUC.md`, mỗi màn một commit trên nhánh `spike/mockups`.
- Ghi nhận: **Sang chốt** "luôn kết hợp thôi cái travel-connect của tôi ví dụ bên ondetour không có thì thêm vô". Bộ màn gồm tính năng của cả travel-connect (mã FL) và OnDetour (mã OFL).
- Ghi nhận: **Sang chốt** "ngay từ đầu vẫn dùng design system nhưng bố cục thì giống ondetour".
- Treo: rule 08 "Màn ngoài phạm vi" đối với bản vẽ trong `spikes/design/`. RD-02, 04, 15, 16, 25, 42 chỉ mang mã OFL, không có FL.
- Việc treo chỉ cho bản vẽ. Chưa có quyết định nào cho build sáu màn đó; khi viết task, rule 08 vẫn áp (cần phiếu CR).

## Theo review PR #9

- Ghi nhận: **Sang chốt** sửa hết các mục review nêu; gỡ ảnh chụp OnDetour khỏi PR; đưa vào `main` bằng squash merge và giữ nhánh `spike/mockups`.
- Treo: quy ước "spike không merge" của rule 02 đối với PR #9: bộ màn `spikes/design/` và khảo sát `spikes/research/` vào `main`.
- Khảo sát đưa vào git gồm cả `spikes/research/ondetour/` và `spikes/research/ondetour-architecture.html` (trang này chứa tên miền và đường dẫn API của app bên thứ ba).
- Ảnh ở `spikes/research/ondetour/img/` chỉ giữ trên máy (đã thêm vào `.gitignore`). `thong-ke.html` chỉ hiện ảnh trên máy có sẵn thư mục này. Lịch sử nhánh `spike/mockups` vẫn còn ảnh.
- Sửa thêm: link gãy ở CR nháp và `feature-list.md`, email mẫu sang `@example.com`, bỏ đường dẫn máy cá nhân trong ghi chú, thêm `spikes/design/LICENSE-phosphor.txt`.

## Đưa bộ RD sang `travel-spec`

- Ghi nhận: **Sang chốt** "Chọn viết lại page spec theo RD nhưng không cần đối chiếu SCR-APP và chép cả thư mục và export/screen từng màn" → ở `travel-spec`, nhánh `design/app-bo-man-rd`, PR vào `main`.
- Treo: không. Việc ở repo spec, đi bằng PR (hard rule #8).

| Việc | Chỗ ở `travel-spec` |
|---|---|
| Chép nguyên `spikes/design/` | `afp-design/app/prototype/` |
| Ảnh khung chính và ảnh ghép mọi khung của 41 màn, 360 × 780 @2x | `afp-design/app/exports/screens/rd-NN-<tên>.png`, `rd-NN-<tên>@states.png` |
| 41 page spec theo bộ RD, không đối chiếu SCR-APP | `afp-design/app/pages/rd-*.md` |
| Mục lục bộ RD; bộ SCR-APP giữ để tra | `afp-design/app/pages/README.md` |
| MASTER lên v1.4, trỏ bản xem được sang `prototype/` | `afp-design/app/MASTER.md` |

- Gitlink `specs` ở repo này chưa đổi; cập nhật sau khi PR bên `travel-spec` merge.
- 15/12: ảnh màn nén về bảng 256 màu (48 MB còn 14 MB) trước khi merge. PR travel-spec #71 đã merge (`621e42e`); gitlink `specs` đổi từ `12efb8a` sang `621e42e`.

## Trang chủ và thanh dưới của bộ RD (chốt 13/12, ghi bổ sung 15/12)

- Ghi nhận: **Sang chốt** "app tôi tập trung vào lên plan bằng AI" → Trang chủ là màn lên lịch bằng AI (RD-01); bảng tin check-in chuyển sang tab Khám phá (RD-60).
- Thanh dưới của bộ RD: Trang chủ, Khám phá, nút máy ảnh không chữ, Cộng đồng, Tài khoản. Ngày 14/12 Sang duyệt thanh dưới nổi, giữ nguyên năm mục này (`2026-12-14-navbar.md`).
- Thay quyết định 12/12 "sửa thành Trang chủ Khám phá Hành trình Tài khoản", nút AI ở giữa (`2026-12-12-design-system.md`).
- Chưa đổi theo: CR nháp ở `docs/progress/cr-drafts/` và trang `spikes/design/design-system/` vẫn vẽ bộ 12/12. Bộ 13/12 là bản hiện hành.

---
version: alpha
name: AI-Travel-Planner-app
description: Ứng dụng Android lập lịch trình du lịch trong nước bằng tiếng Việt, nơi AI đề xuất còn người dùng quyết định. Nền xanh nhạt gần trắng (#F1F6FC), thẻ trắng, một màu thương hiệu xanh dương (#0862D2) cho nút chính và mục đang chọn, một màu vàng nắng (#FFC22E) dành riêng cho dấu hiệu AI. Chữ Be Vietnam Pro đủ dấu tiếng Việt, tiêu đề đậm 700 nhưng cỡ vừa (22sp); ảnh địa điểm lớn gánh phần thị giác. Góc bo mềm (16dp cho nút, trường, chip; 24dp cho thẻ, sheet, hộp thoại). Dữ liệu thiếu luôn hiện nhãn cố định ("chưa xác định", "chưa gồm", "ước tính chưa đủ"), không bao giờ hiện 0 thay cho "không biết"; mọi số tiền là "Ước tính".

colors:
  primary: "#0862D2"
  on-primary: "#FFFFFF"
  primary-pressed: "#064EA8"
  primary-container: "#E6F0FD"
  on-primary-container: "#064EA8"
  background: "#F1F6FC"
  surface: "#FFFFFF"
  surface-variant: "#E9F0F8"
  border: "#6F8197"
  divider: "#D3DEEA"
  text-primary: "#0F2137"
  text-secondary: "#4A5C73"
  text-muted: "#52647B"
  ai: "#FFC22E"
  on-ai: "#0F2137"
  ai-container: "#FFF1C9"
  ai-outline: "#0862D2"
  warning: "#8F4700"
  warning-container: "#FFEFD6"
  on-warning-container: "#572B00"
  error: "#B3261E"
  on-error: "#FFFFFF"
  error-container: "#FCE9E7"
  on-error-container: "#7A1510"
  success: "#16703F"
  success-container: "#E2F4E9"
  on-success-container: "#0D4B29"
  info: "#1F5FA8"
  focus: "#0B57D0"
  ink: "#0F2137"
  navy: "#0B2E5E"
  map-day-1: "#0862D2"
  map-day-2: "#B3400F"
  map-day-3: "#16703F"
  map-day-4: "#7A3FA8"
  map-day-5: "#A3195B"
  map-day-6: "#0B6576"
  map-day-7: "#6B5200"

typography:
  display:
    fontFamily: "'Be Vietnam Pro', Roboto, 'Noto Sans', system-ui, sans-serif"
    fontSize: 30sp
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: -0.01em
  title-lg:
    fontFamily: "'Be Vietnam Pro', Roboto, 'Noto Sans', sans-serif"
    fontSize: 22sp
    fontWeight: 700
    lineHeight: 28sp
    letterSpacing: 0
  appbar-title:
    fontFamily: "'Be Vietnam Pro', Roboto, 'Noto Sans', sans-serif"
    fontSize: 18sp
    fontWeight: 700
    lineHeight: 1.35
    letterSpacing: 0
  title-md:
    fontFamily: "'Be Vietnam Pro', Roboto, 'Noto Sans', sans-serif"
    fontSize: 16sp
    fontWeight: 700
    lineHeight: 24sp
    letterSpacing: 0
  body:
    fontFamily: "'Be Vietnam Pro', Roboto, 'Noto Sans', sans-serif"
    fontSize: 16sp
    fontWeight: 400
    lineHeight: 24sp
    letterSpacing: 0
  body-sm:
    fontFamily: "'Be Vietnam Pro', Roboto, 'Noto Sans', sans-serif"
    fontSize: 14sp
    fontWeight: 400
    lineHeight: 20sp
    letterSpacing: 0
  label:
    fontFamily: "'Be Vietnam Pro', Roboto, 'Noto Sans', sans-serif"
    fontSize: 14sp
    fontWeight: 600
    lineHeight: 20sp
    letterSpacing: 0
  caption:
    fontFamily: "'Be Vietnam Pro', Roboto, 'Noto Sans', sans-serif"
    fontSize: 12sp
    fontWeight: 500
    lineHeight: 1.34
    letterSpacing: 0
  money:
    fontFamily: "'Be Vietnam Pro', Roboto, 'Noto Sans', sans-serif"
    fontSize: 18sp
    fontWeight: 700
    lineHeight: 24sp
    letterSpacing: 0
    fontVariantNumeric: tabular-nums
  destination-poster:
    fontFamily: "Phudu, 'Be Vietnam Pro', sans-serif"
    fontWeight: 700
    lineHeight: 1.12
    letterSpacing: 0.01em

rounded:
  sm: 8dp
  md: 16dp
  lg: 24dp
  full: 999dp

spacing:
  space-1: 4dp
  space-2: 8dp
  space-3: 12dp
  space-4: 16dp
  space-5: 24dp
  space-6: 32dp
  space-7: 48dp
  gutter: 16dp
  touch-min: 48dp
  field-height: 56dp
  icon: 24dp

components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    padding: 10dp 20dp
    height: 48dp
  button-primary-pressed:
    backgroundColor: "{colors.primary-pressed}"
    textColor: "{colors.on-primary}"
  button-tonal:
    backgroundColor: "{colors.primary-container}"
    textColor: "{colors.on-primary-container}"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    height: 48dp
  button-secondary:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.primary}"
    borderColor: "{colors.border}"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    height: 48dp
  button-text:
    backgroundColor: transparent
    textColor: "{colors.primary}"
    typography: "{typography.label}"
    padding: 0 12dp
    height: 48dp
  button-destructive:
    backgroundColor: "{colors.error}"
    textColor: "{colors.on-error}"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    height: 48dp
  button-disabled:
    backgroundColor: "{colors.surface-variant}"
    textColor: "{colors.text-muted}"
  icon-button:
    backgroundColor: transparent
    textColor: "{colors.text-primary}"
    rounded: "{rounded.full}"
    height: 48dp
  text-field:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.text-primary}"
    borderColor: "{colors.border}"
    typography: "{typography.body}"
    rounded: "{rounded.md}"
    padding: 0 4dp 0 16dp
    height: 56dp
  text-field-focus:
    borderColor: "{colors.focus}"
  text-field-error:
    borderColor: "{colors.error}"
  chip:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.text-primary}"
    borderColor: "{colors.border}"
    typography: "{typography.body-sm}"
    rounded: "{rounded.md}"
    padding: 8dp 16dp
    height: 48dp
  chip-selected:
    backgroundColor: "{colors.primary-container}"
    textColor: "{colors.on-primary-container}"
    borderColor: "{colors.primary}"
  app-bar:
    backgroundColor: "{colors.background}"
    textColor: "{colors.text-primary}"
    typography: "{typography.appbar-title}"
    height: 64dp
  app-bar-scrolled:
    backgroundColor: "{colors.surface}"
    borderColor: "{colors.divider}"
  bottom-nav:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.text-secondary}"
    typography: "{typography.caption}"
  bottom-nav-active:
    textColor: "{colors.primary}"
    indicatorColor: "{colors.primary-container}"
  day-tab:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.text-primary}"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    height: 56dp
  day-tab-selected:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
  trip-card:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.lg}"
    photoHeight: 132dp
    padding: 12dp 16dp 16dp
  plan-card:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.lg}"
    padding: 16dp
  ai-proposal-card:
    backgroundColor: "{colors.surface}"
    borderColor: "{colors.ai-outline}"
    borderStyle: dashed 2dp
    rounded: "{rounded.lg}"
    padding: 16dp
  decided-card:
    backgroundColor: "{colors.surface}"
    borderColor: "{colors.primary}"
    borderStyle: solid 2dp
    rounded: "{rounded.lg}"
    padding: 16dp
  trip-status-chip:
    backgroundColor: "{colors.surface-variant}"
    textColor: "{colors.text-secondary}"
    typography: "{typography.caption}"
    rounded: "{rounded.sm}"
    padding: 5dp 8dp
  estimate-tag:
    backgroundColor: "{colors.warning-container}"
    textColor: "{colors.on-warning-container}"
    typography: "{typography.caption}"
    rounded: "{rounded.sm}"
    padding: 2dp 6dp
  banner-info:
    backgroundColor: "{colors.primary-container}"
    textColor: "{colors.text-primary}"
    iconColor: "{colors.info}"
    typography: "{typography.body-sm}"
    rounded: "{rounded.md}"
    padding: 12dp 16dp
  banner-warning:
    backgroundColor: "{colors.warning-container}"
    textColor: "{colors.on-warning-container}"
    iconColor: "{colors.warning}"
  banner-error:
    backgroundColor: "{colors.error-container}"
    textColor: "{colors.on-error-container}"
    iconColor: "{colors.error}"
  snackbar:
    backgroundColor: "{colors.ink}"
    textColor: "#FFFFFF"
    actionColor: "{colors.ai}"
    typography: "{typography.body-sm}"
    rounded: "{rounded.md}"
    height: 56dp
  dialog:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.lg}"
    padding: 24dp
  bottom-sheet:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.lg} {rounded.lg} 0 0"
    padding: 8dp 16dp 20dp
  thumbnail:
    backgroundColor: "{colors.primary-container}"
    rounded: "{rounded.md}"
    size: 64dp
---

> **Nguồn và thứ bậc.** File này viết lại `specs/afp-design/app/MASTER.md` v0.3 (spec commit `12efb8a`, 10/12/2026) theo khuôn DESIGN.md. **Tên token, nguyên tắc, component, nhãn, định dạng, trợ năng** lấy từ MASTER. **Giá trị màu, phông, bo góc, độ nổi, chuyển động** lấy từ bộ mockup `spikes/design/design-system/tokens.css` (đề xuất 1.0, 12/12/2026) vì MASTER §3 còn để "⏳ chờ brand".
> - Mọi giá trị màu và phông ở đây là **đề xuất, chưa chính thức**. Khi MASTER có giá trị thật, MASTER thắng và file này phải cập nhật theo.
> - Mâu thuẫn giữa file này và MASTER ⇒ MASTER đúng. Mã sản phẩm (Flutter) lấy token theo MASTER, không chép mã màu từ đây (rule 08).

## Overview

AI Travel Planner là app Android giúp du khách lập lịch trình trong nước: nhập chuyến đi, AI đưa tối đa 3 phương án, người dùng so sánh và chọn một làm lịch trình, rồi sửa tay. Mọi quyết định thuộc về người dùng; giao diện luôn tách bạch **cái AI đề xuất** và **cái người dùng đã chốt**.

Nền màn là xanh rất nhạt (`{colors.background}` — #F1F6FC), thẻ và sheet nằm trên nền trắng (`{colors.surface}`). Một màu thương hiệu duy nhất là **xanh dương** (`{colors.primary}` — #0862D2) cho nút chính, mục đang chọn, ngày đang xem. **Vàng nắng** (`{colors.ai}` — #FFC22E) là màu riêng của AI: vòng sáng quanh nút AI, nút hành động trong snackbar, nền khối AI nhạt (`{colors.ai-container}`). Không dùng vàng cho việc khác.

Chữ là **Be Vietnam Pro** (đủ dấu tiếng Việt), tiêu đề màn 22sp đậm 700 — cỡ vừa, để ảnh địa điểm lớn và khoảng trắng gánh phần thị giác. Góc bo mềm: 16dp cho phần tử tương tác (nút, trường, chip), 24dp cho khối chứa (thẻ, sheet, hộp thoại).

**Đặc điểm chính:**
- **AI đề xuất, người dùng quyết định.** Phương án của AI có viền đứt (`{component.ai-proposal-card}`); cái người dùng đã chọn có viền liền xanh (`{component.decided-card}`). Không màn nào tự thay lịch trình.
- **Không đoán khi thiếu dữ liệu.** Trường thiếu hiện nhãn cố định (xem "Fixed Labels"), không để trống, không hiện `0 đ`.
- **Mọi số tiền là ước tính.** Số tiền luôn kèm `{component.estimate-tag}` "Ước tính" và dòng nguồn khi có.
- **Cảnh báo không chặn, lỗi nhập chặn tại trường.** Chồng giờ, ngoài giờ mở cửa, vượt ngân sách hiện bằng icon + chữ màu `{colors.warning}`, vẫn cho lưu.
- **Ảnh lớn, mỗi lúc một việc.** Một nút chính mỗi màn; màn thoáng, không nhồi thông tin.
- **La Cà là gương mặt của app.** Mascot đội nón lá thay logo, đứng ở màn rỗng, màn lỗi, màn chờ AI (xem "Brand và mascot La Cà").
- Chỉ tiếng Việt, xưng "bạn", câu ngắn.

## Principles

| # | Nguyên tắc | Hệ quả trên giao diện |
|---|---|---|
| P1 | AI đề xuất, người dùng quyết định | Phương án chỉ thành lịch trình khi người dùng bấm chọn. Tạo lại, đổi thông tin, báo phương án không sửa lịch trình đang có |
| P2 | Không đoán khi thiếu dữ liệu | Nhãn cố định, không để trống im lặng, không hiện `0` thay cho "không biết" |
| P3 | Mọi số tiền là chi phí ước tính | Luôn kèm "Ước tính"; có nguồn và ngày cập nhật khi có. Không dùng chữ "giá", "báo giá" |
| P4 | Cảnh báo không chặn, lỗi nhập chặn tại trường | Cảnh báo hiện tại chỗ, vẫn lưu được. Trường sai báo ngay dưới trường, không gửi |
| P5 | Chỉ dữ liệu của chính mình | Không hiện dữ liệu người dùng khác |
| P6 | Máy chủ là nguồn dữ liệu | Không offline ở GĐ1; mất mạng hiện trạng thái mất mạng, không cho sửa bản cũ |
| P7 | Thuật ngữ khoá | Chuyến đi · Điểm đến · Lịch trình · Phương án · Hoạt động · Hoạt động cố định · Hồ sơ du lịch · Chi phí ước tính. **Cấm "thành phố"** |
| P8 | Ngoài phạm vi GĐ1 không vẽ | Không chatbot, offline, GPS, thời tiết, nhắc lịch, cộng đồng, nhóm, đặt chỗ, thanh toán |

## Colors

### Thương hiệu
- **Xanh dương** (`{colors.primary}` — #0862D2): nút chính, mục đang chọn ở thanh dưới và tab ngày, viền thẻ đã chốt, thanh tiến trình. MASTER: `color.primary`.
- **Xanh nhấn** (`{colors.primary-pressed}` — #064EA8): trạng thái nhấn của nút chính.
- **Nền xanh nhạt** (`{colors.primary-container}` — #E6F0FD) với chữ `{colors.on-primary-container}` (#064EA8): nút tonal, chip đã chọn, banner info, chỉ báo mục đang chọn ở thanh dưới, nền ô ảnh thiếu ảnh.
- **Xanh đêm** (`{colors.navy}` — #0B2E5E): viền chữ tên điểm đến kiểu bưu thiếp (chỉ dùng trên ảnh).

### Ngôn ngữ AI
- **Vàng nắng** (`{colors.ai}` — #FFC22E) với chữ `{colors.on-ai}` (#0F2137): dấu hiệu AI — vòng sáng nút AI đang chọn, nút hành động trong snackbar. **Chỉ dùng cho AI.**
- **Nền vàng nhạt** (`{colors.ai-container}` — #FFF1C9): khối gợi ý của AI.
- **Viền đề xuất** (`{colors.ai-outline}` — #0862D2): viền **đứt** 2dp quanh phương án AI chưa được chọn; đường thời gian hoạt động do AI xếp cũng là nét đứt.

### Bề mặt
- **Nền màn** (`{colors.background}` — #F1F6FC). MASTER: `color.background`.
- **Bề mặt** (`{colors.surface}` — #FFFFFF): thẻ, sheet, hộp thoại, trường nhập. MASTER: `color.surface`.
- **Bề mặt phụ** (`{colors.surface-variant}` — #E9F0F8): khối phụ (gợi ý chưa xếp giờ, chặng), nút vô hiệu, chip trạng thái mặc định. MASTER: `color.surface.variant`.

### Viền
- **Viền** (`{colors.border}` — #6F8197): viền trường nhập, chip, nút secondary. Phải ≥3:1 với nền. MASTER: `color.border`.
- **Đường chia** (`{colors.divider}` — #D3DEEA): đường kẻ giữa dòng, viền dưới thanh trên khi cuộn.

### Chữ
- **Chữ chính** (`{colors.text-primary}` — #0F2137): tiêu đề, nội dung. ≥4.5:1.
- **Chữ phụ** (`{colors.text-secondary}` — #4A5C73): nhãn trường, dòng phụ, nguồn dữ liệu. ≥4.5:1.
- **Chữ mờ** (`{colors.text-muted}` — #52647B): nhãn dữ liệu thiếu, placeholder. **≥4.5:1** — nhãn thiếu là thông tin, không được mờ quá.

### Ngữ nghĩa
Mỗi vai có ba màu: màu chính (icon, chữ trên nền sáng), nền khối (`-container`), chữ trên nền khối (`on-…-container`). Luôn đi kèm icon + chữ, không dựa màu một mình.

| Vai | Chính | Nền khối | Chữ trên nền khối | Dùng cho |
|---|---|---|---|---|
| Cảnh báo | #8F4700 | #FFEFD6 | #572B00 | Chồng giờ, ngoài/thiếu giờ mở cửa, vượt ngân sách, lịch trình lệch, phương án thay thế, nhãn "Ước tính" |
| Lỗi | #B3261E | #FCE9E7 | #7A1510 | Lỗi tại trường, hành động xoá |
| Thành công | #16703F | #E2F4E9 | #0D4B29 | Đã lưu, đã xác minh |
| Thông tin | #1F5FA8 | (dùng `primary-container`) | — | Banner nhắc xác minh email |
| Focus | #0B57D0 | — | — | Viền focus bàn phím / TalkBack, ≥3:1 |

### Bản đồ theo ngày
`{colors.map-day-1}` … `{colors.map-day-7}`: màu ghim và đường tuyến theo ngày (xanh, cam gạch, xanh lá, tím, hồng đậm, xanh két, vàng đất). MASTER định nghĩa tới ngày 14; mockup mới có 7 — ngày 8 trở đi chưa có giá trị. Ghim luôn có **số thứ tự**, không dựa màu một mình.

### Chế độ tối
Chưa yêu cầu ở GĐ1. Token đặt theo vai trò nên thêm sau không phải đổi màn. (Mockup có bản thử tối trong `spikes/design/app.css`, chưa phải đề xuất.)

## Typography

### Phông
**Be Vietnam Pro** (400, 500, 600, 700; giấy phép OFL) cho toàn app, dự phòng `Roboto, "Noto Sans", system-ui`. Phông phải hỗ trợ đủ dấu tiếng Việt — không thay bằng phông thiếu dấu. **Phudu** (700) chỉ dùng cho tên điểm đến kiểu bưu thiếp trên ảnh lớn (chữ vàng `{colors.ai}`, viền dày `{colors.navy}`, nghiêng −3°); không dùng ở nơi khác.

### Thang chữ

| Token | Cỡ | Đậm | Dòng | Dùng cho | MASTER |
|---|---|---|---|---|---|
| `{typography.display}` | 30sp | 700 | 1.2 | Câu chào lớn ở màn đầu | (mockup thêm) |
| `{typography.title-lg}` | 22sp | 700 | 28sp | Tiêu đề màn | `type.title.lg` |
| `{typography.appbar-title}` | 18sp | 700 | 1.35 | Tiêu đề trên thanh trên | (mockup thêm) |
| `{typography.title-md}` | 16sp | 700 | 24sp | Tiêu đề thẻ, ngày | `type.title.md` |
| `{typography.body}` | 16sp | 400 | 24sp | Nội dung | `type.body` |
| `{typography.body-sm}` | 14sp | 400 | 20sp | Chữ phụ, nguồn dữ liệu | `type.body.sm` |
| `{typography.label}` | 14sp | 600 | 20sp | Nút, nhãn trường, chip | `type.label` |
| `{typography.caption}` | 12sp | 500 | 1.34 | Chip trạng thái, nhãn thanh dưới, "Ước tính" | (mockup thêm) |
| `{typography.money}` | 18sp | 700 | 24sp | Tổng chi phí ước tính — **số đều độ rộng** | `type.money` |

### Nguyên tắc
- Đơn vị `sp` để theo cỡ chữ hệ thống. **Cỡ chữ 130% không vỡ bố cục**: không cắt chữ, không chồng khối; nội dung dài thì cuộn.
- Tiêu đề đậm nhưng không to: 22sp là trần cho tiêu đề màn. Chỗ duy nhất chữ được lớn là tên điểm đến trên ảnh và câu chào ở màn đầu.
- Mọi cột số (tiền, giờ) dùng số đều độ rộng (`tabular-nums`) để thẳng hàng.

## Brand và mascot La Cà

> Nguồn: `spikes/design/brand/mascot/mascots.js` (hình vẽ) và `spikes/design/la-ca.js` (cách gọi). Đề xuất của bộ mockup, chưa có trong MASTER.

**La Cà** là nhân vật chibi màu vàng cam có đốm nâu, hai sừng nhỏ, **đội nón lá**, quàng khăn caro. La Cà là gương mặt của app: thay logo, đứng ở các trạng thái màn hình, và là "người nói" khi AI đề xuất. Tên app hiển thị đi kèm: **Travel Connect** (Sang chốt 12/12/2026).

### Logo
- Logo là **đầu La Cà** (`LaCa.dau('chibi')`) đặt cạnh tên app: đầu 44dp, tên `title-md`, dòng phụ `body-sm` màu `{colors.text-secondary}` (vd "Operation Portal" ở trang admin).
- Biểu tượng ghim nón lá cũ **không dùng** nữa (Sang chốt 15/12/2026, thay quyết định 14/12). App icon (`app-icon.svg`, `app-icon-512.png`) và `adaptive-foreground.svg` đã vẽ lại theo đầu La Cà (15/12/2026): nền primary, đầu chiếm 84/108; bản adaptive 70/108 (chóp tai lố vùng an toàn 66dp một chút, mặt nạ tròn vẫn hiện đủ). `mark-mono.svg` (đơn sắc cho themed icon Android 13+) cũng là đầu La Cà: bóng một màu, khoét mắt, mõm, miệng, vành nón. `mark.svg`, `mark-on-blue.svg` (cùng hình, đầu La Cà nổi trên cả nền trắng và nền xanh) và `horizontal*.svg` (đầu La Cà + chữ travel connect giữ nguyên) cũng đã vẽ lại 15/12. Toàn bộ `brand/logo/` giờ là đầu La Cà.

### Năm tâm trạng
Gọi bằng `mascot(mood)` hoặc `LaCa.nv('chibi', mood)`; thêm lớp `still` để đứng yên (màn tĩnh, ảnh chụp).

| Tâm trạng | Ý nghĩa | Dùng ở |
|---|---|---|
| `hi` — chào | Mặc định, mời bắt đầu | Màn rỗng (chưa có gì), lời chào |
| `think` — đang nghĩ | AI đang xử lý, chưa có kết quả | Chờ AI trả lời, "chưa có gì để nhìn lại" |
| `happy` — xong việc | Làm xong, không còn việc | Phương án đã sẵn sàng, hết việc chờ (vd hết báo cáo chờ) |
| `oops` — có lỗi | Không tìm thấy, có lỗi | Tìm không ra, ST-ERROR |
| `sleep` — nghỉ | Tạm không làm được | Mất mạng (ST-OFFLINE), hết lượt AI trong ngày |

### Sáu tư thế hoạt động
`LaCa.lc(tư thế)` — La Cà đang làm một việc du lịch, có nhãn cho trình đọc màn hình ("La Cà, kéo vali"):
`vali` kéo vali · `bando` xem bản đồ · `chup` chụp ảnh · `bien` tắm biển · `pho` ăn phở · `nui` leo núi.
Dùng ở chỗ mời hành động hoặc màn chờ AI (vd `bando` khi AI đang lên lịch trình, `vali` ở nút hỏi trợ lý).

### Kích thước
| Chỗ | Cỡ |
|---|---|
| Logo, dòng việc trong danh sách | 44–48dp (chỉ đầu) |
| Màn rỗng, lỗi, mất mạng | 132dp (cả người) |
| Màn chờ AI, màn lớn | 184–204dp |

### Giọng nói
- La Cà xưng **"mình"**, gọi người dùng **"bạn"**; câu ngắn, thân thiện ("Mình có 3 phương án cho bạn!", "Xong mình báo").
- La Cà **chỉ đề xuất** (P1): không nói "mình đã đổi lịch trình của bạn" khi người dùng chưa đồng ý.
- Không dùng "chính xác", "đảm bảo", "tốt nhất".

### Quy tắc
- Một La Cà mỗi màn. Không đặt La Cà cạnh thông tin cần đọc kỹ (bảng chi phí, form) — chỉ ở trạng thái và lời mời.
- La Cà là hình trang trí: `aria-hidden`, chữ bên cạnh phải tự đủ nghĩa (trừ tư thế `lc` có nhãn riêng).
- Không đổi màu, không bỏ nón lá, không vẽ lại theo kiểu khác.
- Chuyển động (Sang chốt 30/12/2026, bản chạy thử `spikes/design/la-ca-chuyen-dong.html`): nút La Cà nổi và hình mở đầu màn trợ lý nhún liên tục; chờ AI thì lặp tới khi có kết quả; chỗ khác diễn một lượt rồi đứng yên.
- Tôn trọng "giảm chuyển động": La Cà đứng yên (`still`).

## Layout

### Khoảng cách
- **Đơn vị gốc:** 4dp.
- **Token:** `space-1` 4 · `space-2` 8 · `space-3` 12 · `space-4` 16 · `space-5` 24 · `space-6` 32 dp (MASTER `space.1…6`) · `space-7` 48dp (mockup thêm).
- **Lề hai bên màn:** `{spacing.gutter}` 16dp.
- **Trong thẻ:** 12–16dp; hộp thoại 24dp.
- **Giữa chip, nút cạnh nhau:** 8dp — cũng là khoảng cách tối thiểu giữa hai vùng chạm.

### Kích thước
- Vùng chạm tối thiểu `{spacing.touch-min}` 48dp cho mọi nút, chip, dòng bấm được.
- Trường nhập cao `{spacing.field-height}` 56dp; icon 24dp.
- Thanh trên 64dp (cộng thanh trạng thái).

### Màn hình
- Điện thoại Android, hướng dọc, một cột. Không thiết kế tablet ở GĐ1.
- Màn có ảnh đầu (chi tiết chuyến đi, địa điểm): ảnh cao ≥248dp tràn lên dưới thanh trên, tiêu đề chữ trắng 28sp trên lớp tối dần; phần nội dung bên dưới trượt lên che ảnh với góc trên bo 24dp.
- Màn trong (không phải tab chính): **không dùng thanh xanh**. Nền sáng, tiêu đề và nút quay lại chung một hàng.

## Elevation

Ba tầng, bóng ám xanh đậm nhẹ (không dùng đen thuần):

| Tầng | Giá trị (mockup) | Dùng cho | MASTER |
|---|---|---|---|
| Phẳng | không bóng | Nền, danh sách, phần lớn bề mặt | — |
| Thẻ | `0 1px 2px rgba(13,48,100,.06), 0 4px 14px rgba(13,48,100,.08)` | `trip-card`, thẻ địa điểm | `elevation.card` (1) |
| Sheet | `0 -2px 24px rgba(13,48,100,.16)` | Bottom sheet, thanh chốt ở đáy | `elevation.sheet` (3) |
| Hộp thoại | `0 12px 40px rgba(13,48,100,.26)` | Dialog | `elevation.dialog` (6) |

Phân lớp chủ yếu bằng màu (thẻ trắng trên nền xanh nhạt), không chồng bóng.

## Motion

| Token | Giá trị | Dùng cho |
|---|---|---|
| fast | 120ms, `cubic-bezier(.2,0,0,1)` | Đổi màu nút, công tắc |
| base | 220ms, `cubic-bezier(.2,0,0,1)` | Thanh trên đổi nền khi cuộn, hiện/ẩn |
| slow | 420ms | Chuyển khối lớn |
| spring | 500ms, đàn hồi nhẹ | Nhấn nút (thu 0.97), chỉ báo thanh dưới trượt |
| route | 900ms | Vẽ đường tuyến trên bản đồ |

Tôn trọng "giảm chuyển động" của hệ thống: tắt hết chuyển tiếp; tiến trình chờ AI **không nhấp nháy**.

## Components

### Nút
**`button-primary`** — nền `{colors.primary}`, chữ trắng 14sp/600, bo 16dp, cao 48dp, đệm 10×20dp. Mỗi màn **một** nút chính. Nhấn: nền `{colors.primary-pressed}`, thu nhẹ 0.97.
**`button-tonal`** — nền `{colors.primary-container}`, chữ `{colors.on-primary-container}`. Hành động phụ nổi bật.
**`button-secondary`** — nền trắng, chữ xanh, viền 1dp `{colors.border}`.
**`button-text`** — chỉ chữ xanh, dùng cho "Bỏ qua", "Huỷ" trong hộp thoại.
**`button-destructive`** — nền `{colors.error}`, chữ trắng. Chỉ cho xoá.
**Đang xử lý** — nút vô hiệu, vòng tải 18dp thay icon; giữ tới khi có phản hồi (gửi một lần).
**Vô hiệu** — nền `{colors.surface-variant}`, chữ `{colors.text-muted}`.

### Trường nhập
**`text-field`** — nhãn 14sp/600 **phía trên** trường (cách 6dp), hộp trắng cao 56dp, viền 1dp `{colors.border}`, bo 16dp. Focus: viền `{colors.focus}` dày thêm 1dp. Lỗi: viền `{colors.error}`, dòng lỗi có icon ngay dưới trường. Vô hiệu: nền `{colors.surface-variant}`.
Biến thể theo MASTER: `MoneyField` (VND số nguyên, tự chèn dấu chấm, đơn vị " đ" bên phải) · `DateField` `dd/MM/yyyy` · `TimeField` `HH:mm` 24 giờ · `NumberStepper` (1–20, cho để trống; số 22sp/700 giữa hai nút tròn viền).

### Chip
**`chip`** — cao 48dp, bo 16dp, viền 1dp, chữ 14sp/500. **Đã chọn**: nền `{colors.primary-container}`, viền 2dp `{colors.primary}`, chữ 600. `ChipGroup`: chọn một · chọn nhiều · có thứ tự (điểm đến — hiện số thứ tự).

### Điều hướng
**`app-bar`** — cao 64dp, **hoà vào nền** (`{colors.background}`); cuộn xuống mới đổi sang nền trắng và viền dưới `{colors.divider}`. Nút quay lại 48dp tròn bên trái, menu ⋮ bên phải. Trên màn có ảnh đầu: trong suốt, tiêu đề chỉ hiện khi cuộn qua ảnh.
**`bottom-nav`** — GĐ1 theo MASTER có **2 mục**: Chuyến đi · Tài khoản. Mục đang chọn: icon + chữ `{colors.primary}` đậm, nền chỉ báo `{colors.primary-container}` bo tròn sau icon, trượt đàn hồi khi đổi mục. (Bộ mockup RD đang thử thanh 5 mục có nút AI tròn nổi ở giữa — ngoài phạm vi GĐ1, không dùng cho app GĐ1.)
**`day-tab`** — `DayTabs` cuộn ngang, mỗi tab cao 56dp, rộng ≥84dp, hai dòng ("Ngày 1" + "T3, 01/12"). Đang chọn: nền `{colors.primary}`, chữ trắng.

### Thẻ
**`trip-card`** (`TripCard`) — nền trắng, bo 24dp, bóng tầng thẻ, ảnh đầu cao 132dp; `TripStatusChip` đặt góc trên trái ảnh. Thân thẻ: tên chuyến đi (`title-md`), ngày và số ngày (`body-sm` phụ).
**`plan-card`** (`PlanCard`) — đánh số "Phương án 1/2/3" **theo thứ tự máy chủ**, không gắn huy hiệu kiểu "Tốt nhất". Chứa `CostSummary`, thanh ngân sách (8dp; vượt ngân sách thì thanh đổi `{colors.warning}`), nút "Báo phương án không phù hợp". Phương án chưa chọn: viền đứt `{colors.ai-outline}`; phương án thay thế kèm `ViolationList`.
**`decided-card`** — viền liền 2dp `{colors.primary}`: lịch trình đã chốt.
**`thumbnail`** — 64dp, bo 16dp; thiếu ảnh thì nền `{colors.primary-container}` + icon loại địa điểm màu `{colors.primary}`.

### Dòng thời gian lịch trình
**`ActivityRow`** — ba cột: giờ (48dp, 14sp/700 số đều) · đường thời gian (20dp, nét 2dp màu ngày; nét **đứt** nếu do AI xếp chưa sửa; chấm tròn 20dp có số thứ tự) · nội dung (thumbnail + tên + dòng phụ). Biến thể: thường · cố định (icon ghim) · cảnh báo chồng giờ / ngoài giờ mở cửa / thiếu giờ mở cửa (dòng cảnh báo 12sp/500 `{colors.warning}` + icon 16dp) · chế độ sửa (tay kéo + nút xoá; luôn có nút "Lên"/"Xuống" thay cho kéo).
**`LegRow`** — chặng giữa hai hoạt động, chữ 12sp phụ: phương tiện · thời gian · khoảng cách · chi phí; thiếu trường nào ghi "chưa xác định" đúng chỗ đó.
**`UnscheduledList`** — khối "Gợi ý chưa xếp giờ" cuối mỗi ngày, nền `{colors.surface-variant}`; chế độ sửa có nút "Đưa vào lịch".

### Chi phí
**`CostSummary`** — tổng bằng `{typography.money}` + `estimate-tag` "Ước tính". Trạng thái: trong ngân sách · "Vượt ngân sách {số tiền}" (cảnh báo) · "ước tính chưa đủ".
**`CostBreakdownTable`** — dòng cao ≥44dp, kẻ `{colors.divider}`, số canh phải: di chuyển · lưu trú · ăn uống · vé tham quan · gửi xe · dự phòng. Khoản thiếu giá: "chưa gồm: {tên khoản}".
**`estimate-tag`** + **`SourceNote`** — nhãn "Ước tính" 12sp/600 trên nền `{colors.warning-container}`, bo 8dp; dòng nguồn 12sp phụ: "Nguồn: {nguồn} · cập nhật {dd/MM/yyyy}" (không có ngày ⇒ chỉ ghi nguồn).

### Nhãn trạng thái
**`trip-status-chip`** (`TripStatusChip`) — 12sp/600, bo 8dp, icon 14dp. Chưa có lịch trình (xám `surface-variant`) · Đang tạo (`primary-container`) · Chờ chọn phương án (`primary-container`) · Có lịch trình (`success-container`) · Lịch trình chưa khớp (`warning-container`).

### Phản hồi
**`banner`** — bo 16dp, đệm 12×16dp, icon trái 24dp, chữ 14sp; có thể kèm nút chữ gạch chân. Biến thể info · warning · error · success theo bảng màu ngữ nghĩa.
**`snackbar`** — nền `{colors.ink}`, chữ trắng, cao ≥56dp, bo 16dp; nút "Thử lại" màu `{colors.ai}` đậm 700.
**`dialog`** — nền trắng, bo 24dp, đệm 24dp, nút canh phải. Biến thể phá huỷ: nút xác nhận `button-destructive`, nêu rõ hậu quả.
**`bottom-sheet`** — bo trên 24dp, tay nắm 36×4dp `{colors.border}`; dùng cho `activity-edit`, `plan-report`, `place-detail`.
**`GeneratingProgress`** — chờ AI (tới 60 giây): tiến trình không xác định + chữ giải thích; **không khoá app**, không có nút Huỷ; quá lâu thì thêm câu "lâu hơn dự kiến".

### Bản đồ
**`MapView`** — khung bo 24dp. `MapPin` màu theo ngày, có số thứ tự. `RouteSegment` vẽ theo tuyến thật; đoạn không lấy được tuyến **không vẽ gì** (không vẽ đường thẳng hay nét đứt giả) và ghi "Không có dữ liệu tuyến đường" ở danh sách đoạn. `UnlocatedList`: địa điểm "Không định vị được".

## States

Mọi màn có dữ liệu máy chủ đủ 4 trạng thái, và theo mặc định dưới đây trừ khi page spec ghi khác:

| Trạng thái | Hiển thị |
|---|---|
| Đang tải | Skeleton đúng hình khối của màn khi >300ms (dải `{colors.surface-variant}` lấp lánh, bo 8dp); >10 giây thêm "Đang tải, vui lòng chờ…" |
| Rỗng | La Cà `hi` (132dp) + một câu nói rõ chưa có gì + đúng một nút chính; hết việc chờ thì La Cà `happy` |
| Lỗi | La Cà `oops` + "Đã có lỗi xảy ra. Vui lòng thử lại." + dòng nhỏ "Mã tham chiếu: {correlationId}" + nút "Thử lại" |
| Mất mạng | La Cà `sleep` + "Không có kết nối mạng. Kiểm tra kết nối rồi thử lại." + "Thử lại"; không hiện dữ liệu cũ để sửa |
| Phiên hết hạn | Hộp thoại "Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại. Dữ liệu đã lưu của bạn vẫn còn." → "Đăng nhập" |
| Xung đột hai thiết bị | Hộp thoại "Dữ liệu này vừa được thay đổi trên thiết bị khác. Tải lại để xem bản mới nhất rồi sửa tiếp." → "Tải lại" |
| Lưu chỉnh sửa | "Đang lưu…" → "Đã lưu"; lỗi ⇒ snackbar "Chưa lưu được thay đổi." + "Thử lại" |

## Fixed Labels

Chữ nguyên văn — **không diễn đạt lại**. Chỉ viết hoa chữ cái đầu khi nhãn đứng đầu dòng hoặc đứng một mình trong chip.

| Tình huống | Nhãn |
|---|---|
| Chặng thiếu thời gian / khoảng cách / chi phí | "chưa xác định" |
| Khoản chi chưa có giá | "chưa gồm: {tên khoản}" |
| Tổng có khoản thiếu | "ước tính chưa đủ" |
| Địa điểm thiếu thời lượng | mục "Gợi ý chưa xếp giờ" |
| Thiếu số người | "tạm tính 1 người" |
| Lưu trú, ăn uống trong tổng | "tính theo lựa chọn 1" |
| Đang sinh phương án | "Đang tạo" |
| Thiếu toạ độ | "Không định vị được" |
| Không có tuyến | "Không có dữ liệu tuyến đường" |
| Số liệu từ nguồn ngoài | "Ước tính" + "Nguồn: {nguồn} · cập nhật {dd/MM/yyyy}" |
| Vượt ngân sách | "Vượt ngân sách {số tiền}" |
| Phương án vi phạm ràng buộc | "Phương án thay thế" + danh sách vi phạm |
| Thiếu giờ mở cửa | "Chưa có giờ mở cửa — hãy kiểm tra trước khi đi" |
| Nút báo | "Báo phương án không phù hợp" |
| Chú thích chi phí | "Chi phí ước tính, không phải giá đặt dịch vụ." |

Không thay "chưa gồm" bằng "chưa có giá". Không hiện `0 đ` cho giá thiếu.

## Language and Format

| Mục | Quy ước |
|---|---|
| Ngôn ngữ | Tiếng Việt toàn bộ giao diện |
| Số tiền | VND số nguyên, dấu chấm phân nghìn, hậu tố " đ": `7.000.000 đ`. Không làm tròn thành "triệu" |
| Ngày | `dd/MM/yyyy`; trong lịch trình kèm thứ: `T3, 01/12/2026` |
| Giờ | `HH:mm` 24 giờ, giờ địa phương tại điểm đến |
| Số ngày | "{N} ngày", tính cả ngày đi và ngày về |
| Xưng hô | "bạn"; câu ngắn; không thuật ngữ kỹ thuật, không mã lỗi ở nội dung chính |
| Câu chữ về AI | "AI đề xuất"; không dùng "chính xác", "đảm bảo", "tốt nhất" |

## Accessibility (WCAG 2.1 AA)

- Vùng chạm ≥48dp; hai vùng chạm cách nhau ≥8dp.
- Tương phản chữ ≥4.5:1 (chữ ≥18sp đậm: ≥3:1); viền trường, icon trạng thái ≥3:1.
- Lỗi, cảnh báo, nhãn thiếu, phương án thay thế, ghim theo ngày: luôn **icon + chữ**, không dựa màu một mình.
- Focus: viền 3dp `{colors.focus}` cách 2dp.
- TalkBack: mọi icon nút có nhãn; `PlanCard` đọc thành một câu ("Phương án 1. Tổng chi phí ước tính 7.000.000 đồng. Trong ngân sách."); lỗi trường được đọc khi xuất hiện; snackbar được đọc.
- Kéo thả luôn có nút "Lên" / "Xuống" thay thế.
- Cỡ chữ 130% không vỡ bố cục.

## Do's and Don'ts

**Nên**
- Một nút chính mỗi màn; ảnh địa điểm lớn; nhiều khoảng trắng.
- Phân biệt rõ đề xuất của AI (viền đứt, vàng AI) với cái đã chốt (viền liền xanh).
- Ghi nguồn và "Ước tính" cạnh mọi con số từ bên ngoài.

**Không nên**
- Dùng vàng `{colors.ai}` cho việc không liên quan AI.
- Gắn huy hiệu "Tốt nhất", "Gần ngân sách nhất" cho phương án.
- Vẽ tuyến giả (đường thẳng, nét đứt) khi không có dữ liệu tuyến.
- Hiện `0`, để trống, hoặc tự diễn đạt lại nhãn dữ liệu thiếu.
- Vẽ tính năng ngoài GĐ1 (P8) vào màn của app.

## Known Gaps

- **Màu và phông chưa chính thức.** MASTER §3 vẫn "⏳ chờ brand"; mọi mã màu và phông ở đây là đề xuất của bộ mockup. Đổi giá trị token sau khi chốt là `CASC-E`.
- **Bo góc lệch MASTER.** MASTER đề xuất `radius.sm/md/lg` = 4 · 8 · 16dp; file này theo mockup 8 · 16 · 24dp (cộng `full`). Chờ chốt cùng brand.
- **La Cà chưa có trong MASTER.** Mascot, logo đầu La Cà, tên "Travel Connect" (chốt 12/12, chưa tra trùng nhãn hiệu) đều từ bộ mockup; MASTER §4 chưa có component mascot, §6 ghi màn rỗng là "minh hoạ nhẹ". Muốn chính thức ⇒ thêm vào MASTER (và chốt tên app, DQ-18).
- **Màu ghim ngày 8–14** chưa có giá trị.
- **Token chỉ có ở mockup**, chưa có tên trong MASTER: `primary-pressed`, `primary-container`, `on-primary-container`, `divider`, `ai`, `on-ai`, `ai-container`, `ai-outline`, `error-container`, `success-container` và các `on-…-container`, `typography.display`, `appbar-title`, `caption`, `space-7`, toàn bộ motion. Muốn dùng chính thức ⇒ thêm vào MASTER trước.
- **Chế độ tối** chưa yêu cầu ở GĐ1.
- **Câu hỏi mở** ảnh hưởng giao diện (nút Huỷ khi chờ AI, chữ cho trường thiếu của lưu trú/ăn uống…): xem MASTER §11 (DQ-01 … DQ-19).

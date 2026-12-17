# CR nháp · Ô "Tên của bạn" ở màn Đăng ký bằng email (RD-71b)

> Bản nháp theo `afp-ecosystem/cr/CR-TEMPLATE.md`, đặt tạm ở repo app. Chưa cấp mã CR: cấp khi chuyển sang `travel-spec`.
> Căn cứ: PRD bộ RD v0.7 (`docs/rd-spec/PRD.md`), contract `docs/rd-spec/api-contracts/account.md` v0.4-draft, mockup `spikes/design/man-71.js` (commit `a32866c`). Các tài liệu này đều là bản nháp chưa ký.
> Ghi vết quyết định: `docs/progress/journal/2026-12-17-ten-hien-thi-dang-ky.md`.

| Trường | Nội dung |
|---|---|
| **Ngày lập** | 17/12/2026 |
| **Người lập** (BA/PM) | |
| **Người yêu cầu** | Chủ dự án |
| **Sức ép thời gian** | Không có hạn theo ngày. Cần chốt trước khi viết design spec và task cho RD-71 |
| **Nấc vào** | Đề xuất **L2** (đổi bố cục một màn, kèm đổi contract). Lên **L1** nếu AC-TK-01.1 trong PRD đã ký; người thẩm định xác nhận |
| **Hệ bị chạm** | design, app, backend |
| **Contract đổi?** | Có: `account.md` §2.2, §2.5, §3.1 (đã sửa ở v0.4-draft, chờ chuyển lên `specs/afp-ecosystem/api-contracts/` khi duyệt) |
| **Feature / mã BRD liên quan** | FL-01, F-01 · FR-TK-01, FR-TK-02 · AC-TK-01.1, 01.6, 01.7 · AC-TK-02.5 |

## 1. Cần gì

Màn Đăng ký bằng email có thêm ô **"Tên của bạn"** (tên hiển thị) ở trên ô Email. Ô bắt buộc. Đăng ký bằng Google (RD-71h) không hỏi, lấy tên từ tài khoản Google.

Chủ dự án chốt tại chỗ ngày 17/12/2026: đây là **tên hiển thị**, không phải tên người dùng duy nhất (F-68, R-12.4). Tên người dùng duy nhất vẫn thuộc trang cá nhân, nhóm E.

| # | Tài liệu | Đang ghi | Đề xuất sửa |
|---|---|---|---|
| 1 | Page spec `rd-71-dang-ky-dang-nhap.md` · **Bố cục** | Đăng ký có ô Email, ô Mật khẩu, ô đồng ý | Thêm ô "Tên của bạn" (icon người) trên ô Email |
| 2 | Page spec RD-71 · **Trạng thái** | Dòng "Thiếu hoặc sai ô" chỉ có lỗi email, mật khẩu | Thêm "Nhập tên của bạn." Con trỏ nhảy tới ô lỗi đầu tiên, nên ô tên đứng đầu khi trống |
| 3 | Page spec RD-71 · **Dữ liệu hiển thị** | Không có ô tên | Thêm dòng: ô tên → `POST /account/registrations` `displayName`. Khi thiếu: không gửi, báo lỗi tại ô |
| 4 | Page spec RD-71 · **Tiêu chí hiển thị** | Không có | "Người dùng đăng ký xong → Trang chủ chào đúng tên vừa nhập, đã bỏ khoảng trắng hai đầu" |
| 5 | Page spec RD-71 · **Mã khung** | RD-71b, 71c | Không đổi mã. Nội dung khung 71b, 71c vẽ lại theo mockup |
| 6 | Page spec cũ `scr-app-53-dang-ky.md` dòng 60 | "Không hỏi tên hiển thị vì tài khoản chỉ có email." | Trái với quyết định này. Đánh dấu bị RD-71 thay thế, hoặc sửa theo |
| 7 | PRD · FR-TK-01 | Input chỉ có email, mật khẩu, ô xác nhận. AC-TK-01.1 chỉ có ba lỗi | **Đã sửa ở PRD v0.8** (chờ duyệt): "tên hiển thị" vào Mô tả và Input/Output; lỗi "Nhập tên của bạn." vào AC-TK-01.1; AC-TK-01.3 thêm "không đổi tên hiển thị cũ"; thêm AC-TK-01.6, 01.7 |
| 8 | PRD · FR-TK-02 | Không nói tên | **Đã sửa ở PRD v0.8**: Input/Output ghi tên lấy từ tài khoản Google; thêm AC-TK-02.5 |
| 9 | PRD · Mục 5, thực thể Tài khoản | Có "tên người dùng", chưa có tên hiển thị | **Đã sửa ở PRD v0.8**: thêm "tên hiển thị" (PII), tách khỏi "tên người dùng" (duy nhất) |
| 10 | PRD · bảng câu hỏi mở, Mục 11 | OQ-01 đến OQ-27 | **Đã sửa ở PRD v0.8**: thêm OQ-28, OQ-29 (mục 3.3); Mục 11 thêm hai dòng việc design cho RD-71b, 71c và RD-71h. Mã OQ của contract dùng chung bảng với PRD |
| 11 | Contract `account.md` | Chưa có `displayName` | **Đã sửa ở v0.4-draft**: field `displayName` ở §2.2 (bắt buộc), §3.1; §2.5 lấy từ token Google; mã lỗi `ACCOUNT_DISPLAY_NAME_REQUIRED`, `ACCOUNT_DISPLAY_NAME_TOO_LONG`; mock tương ứng |

**AC đã thêm vào PRD v0.8** (chờ duyệt):

- **AC-TK-01.1** (sửa): thêm vào danh sách lỗi: tên trống hoặc chỉ có khoảng trắng → "Nhập tên của bạn."
- **AC-TK-01.6** (mới): Given khách đăng ký bằng email thành công When vào Trang chủ Then tên đã bỏ khoảng trắng hai đầu là tên hiển thị của tài khoản và Trang chủ chào bằng tên đó.
- **AC-TK-01.7** (mới): Given tên dài hơn giới hạn When gửi Then báo lỗi ngay tại ô tên và không tạo tài khoản. `[chờ xác nhận — OQ-28]`
- **AC-TK-02.5** (mới): Given tài khoản Google chưa từng đăng ký When hoàn tất ở RD-71h Then tên hiển thị lấy từ tên của tài khoản Google, RD-71h không có ô tên. Tài khoản Google không có tên: `[chờ xác nhận — OQ-29]`.

## 2. Vì sao

- Trang chủ chào theo tên ("Chào {tên}"), Cài đặt (RD-39) và trang cá nhân (RD-36) đều hiện tên. Tài khoản email chỉ có email và mật khẩu nên chưa có tên nào để hiện; mockup hiện đang dùng tên mặc định giả.
- Hỏi tên ngay lúc đăng ký tốn thêm một ô, nhưng người dùng không phải quay lại hồ sơ sửa một tên mặc định.
- Nếu không làm: tài khoản email phải hiện tên rỗng hoặc đoán từ email, và nhóm E phải thêm bước nhập tên sau.

Đây là nhận định thiết kế, chưa thử với người dùng thật.

## 3. Thẩm định

| | |
|---|---|
| **TL thẩm định** | |
| **Người đối trọng** | |
| **Ảnh hưởng cổng M1/M2/M3** | Thêm một ô ở một màn đã có, nhỏ. Chưa ước lượng công |
| **Ảnh hưởng contract / cascade** | Có. `account.md` đổi hình dạng API (request §2.2 thêm field bắt buộc, `Account` thêm field). Cần `CASC-E` cho app và backend khi contract chuyển sang `specs/` |
| **Ảnh hưởng Google Play** | Không xin quyền mới. App thu thêm một loại dữ liệu cá nhân, là tên: người phụ trách Data safety kiểm đã khai loại "Tên" chưa. Contract ghi không ghi log `displayName` (§2.2); rule 04 hiện chỉ nêu token, email, vị trí, nên rule cần thêm tên nếu duyệt |

### 3.1 Tài liệu phải sửa nếu duyệt

- Design: page spec RD-71 (mục 1 đến 5 ở trên), `scr-app-53-dang-ky.md` (mục 6), export `rd-71-dang-ky-dang-nhap.png` và `@states.png` chụp lại.
- PRD bộ RD: mục 7 đến 10. Feature List: F-01 nếu có liệt kê các ô.
- Contract: chuyển `account.md` v0.4-draft sang `specs/afp-ecosystem/api-contracts/`, bump version, thêm `CASC-E`.
- DECISIONS: thêm một dòng (chạm app, backend, design).

### 3.2 Đã làm sẵn

- Mockup RD-71b, 71c: `spikes/design/man-71.js`. Kiểm trên trình duyệt: bốn lỗi hiện đúng, con trỏ ở ô tên, đăng ký xong Trang chủ chào đúng tên.
- Mockup RD-71h: đăng ký Google lấy tên từ tài khoản Google đã chọn, khớp contract §2.5 và AC-TK-02.5. Kiểm trên trình duyệt: tài khoản Google mới "Nguyễn An" thì Trang chủ chào "Nguyễn An"; tài khoản có sẵn và đăng ký email không đổi.
- Contract `account.md` v0.4-draft, README §5 thêm OQ-28, OQ-29.

### 3.3 Câu còn mở

| Mã | Câu hỏi | Đề xuất tạm |
|---|---|---|
| OQ-28 | Độ dài tối đa và ký tự cho phép của tên hiển thị | 1 đến 50 ký tự sau khi bỏ khoảng trắng hai đầu, không cấm ký tự. Mockup chưa giới hạn. Suy luận, chưa đo |
| OQ-29 | Tài khoản Google mà token không có tên thì `displayName` là gì, và màn nào hiện nhãn thiếu dữ liệu | `null`. Chờ người thẩm định chọn: nhãn thiếu dữ liệu theo design spec, hoặc yêu cầu nhập tên ở lần đầu |

### 3.4 Rủi ro

- Thêm ô làm dài màn Đăng ký. Đã kiểm: nút "Tạo tài khoản" vẫn nằm trong khung khi chưa cuộn; chưa thử trên máy thật, chưa thử cỡ chữ hệ thống 130%.
- "Tên hiển thị" và "tên người dùng" dễ bị gọi nhầm với nhau trong hồ sơ. Cần giữ hai thuật ngữ tách bạch ở page spec và PRD.
- Dòng **Backend** của page spec RD-71 hiện còn ghi `POST /account/me` theo GĐ1, trong khi contract bộ RD đăng ký qua `POST /account/registrations`. Đã có từ trước phiếu này; nên sửa cùng đợt.

## 4. Phương án

Lịch và công chưa ước lượng, người thẩm định điền.

| | Nội dung | Lịch | Công | Rủi ro |
|---|---|---|---|---|
| **A** (đề xuất, chủ dự án chốt tại chỗ) | Ô bắt buộc ở đăng ký email. Google lấy tên từ token, không hỏi | | | Tài khoản Google có thể không có tên (OQ-29) |
| **B** | Bắt buộc ở cả hai đường: RD-71h thêm ô, điền sẵn tên Google để người dùng sửa | | | RD-71h dài hơn, thêm một bước cho người Google vốn đã ít ô |
| **C** | Giữ Đăng ký như cũ; tên đặt mặc định và sửa ở hồ sơ (RD-36), dời sang giai đoạn sau | | | Chưa có tên để chào ở Trang chủ ngay sau đăng ký |

## 5. Kết cục

| | |
|---|---|
| **Phương án chọn** | A, chủ dự án chốt tại chỗ 17/12/2026. Chờ người thẩm định xác nhận |
| **Người quyết · ngày** | |
| **Delta hồ sơ** | Page spec RD-71, `scr-app-53` · PRD bộ RD (FR-TK-01, 02, Mục 5, bảng OQ) · contract `account.md` v0.3→v0.4-draft |
| **Branch / PR** | `spike/rd-71-ten-hien-thi` (mockup, contract, phiếu). Chuyển phần `specs/` bằng nhánh riêng ở `travel-spec` |
| **Đã ghi DECISIONS** | Chưa. Ghi khi chuyển sang `travel-spec` |

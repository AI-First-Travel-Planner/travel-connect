# Feature List — AI Travel Planner theo bộ prototype RD

> Schema: FL-1.0 · Version: v1.8 · Ngày: 30/12/2026
> Nguồn: prototype `spikes/design/` (41 màn, 365 khung) · trang quản trị `spikes/design/admin.html` (10 màn AD) · [DANH-MUC.md](../../spikes/design/DANH-MUC.md) · [TINH-NANG.md](../../spikes/design/TINH-NANG.md)
> PRD nguồn: [PRD.md](PRD.md) v0.10. Khi FL, userflow và PRD vênh nhau thì theo PRD (ghi nhận 17/12/2026, journal 2026-12-17-doi-scope-lay-rd-spec-lam-nen). Thứ tự viết: FL → userflow → PRD → API contract. Mã tính năng `F-NN` đặt ở file này, PRD dùng lại đúng mã.
> Quyết định nền: [journal 2026-12-15-fl-prd-api-rd.md](../progress/journal/2026-12-15-fl-prd-api-rd.md)
> Change log: v1.0 khởi tạo, viết mới từ prototype RD, không đối chiếu FL cũ ở travel-spec. · v1.1 (Sang duyệt 15/12): F-14 sang Won't; link chia sẻ bắt buộc cài app; vẽ khung thiếu và workspace AD trước userflow. · v1.2: cập nhật Coverage Matrix sau khi vẽ khung thiếu và 10 màn AD (Sang duyệt từng màn, journal mục 16–24). · v1.3: vẽ nốt khung thiếu: RD-61 khung 61f, 61g (F-19), dòng thông tin máy ở 39n (F-15), gỡ 39m (F-14); phủ Đủ 85, Thiếu một phần 0 (journal mục 25–27). · v1.4: theo câu hỏi mở của PRD, F-11 bỏ chọn ngôn ngữ (chỉ tiếng Việt), F-10 bỏ vị trí nền, F-01 đăng ký dùng câu chung; RD-71, RD-39b, RD-47d chờ sửa (journal mục 34–36). · v1.5: F-79 sang Won't (không có trang web công khai, journal mục 43); F-36 thêm chấm điểm tour của người dùng, chờ vẽ màn (journal mục 40). · v1.6 (17/12/2026, đồng bộ theo PRD v0.8): F-48 link chưa cài app mở trang web chờ của Backend, không App Links; ghi chấm điểm tour vào dòng F-36 (Cần CR) và coverage F-36 thành Thiếu một phần; sửa bảng Đếm (Could 24, Won't 2); F-78 vào sitemap. · v1.7 (23/12/2026, Sang chốt, PRD v0.9): F-39, F-84 sang Won't, bỏ hạn mức AI theo ngày cho lên lịch, trợ lý, quét hoá đơn; bỏ SCR-EU-S05, SCR-AD-08 và các khung hết lượt 01u, 62f, 28k, 54h; F-19 không còn trả lượt; sửa bảng Đếm (Must 29, Should 33, Won't 4). · 24/12 (Sang chốt): F-19 bỏ huỷ lượt lên lịch. · v1.8 (30/12/2026, Sang chốt): thêm F-91 tài khoản số điện thoại, F-92 email liên hệ; sửa bảng Đếm (Should 35, cộng 92).

## Config digest

| Rule | Giá trị áp dụng |
|---|---|
| Phân kỳ | Không chia giai đoạn. Mỗi tính năng chỉ có một mức ưu tiên MoSCoW |
| Ưu tiên | **Must**: thiếu thì không lên lịch được, hoặc Google Play từ chối · **Should**: giá trị lớn, thiếu vẫn có đường khác · **Could**: thêm trải nghiệm · **Won't**: không làm |
| Phạm vi hợp đồng | Mục vượt SOW vẫn xếp ưu tiên theo giá trị và vẫn có API. Cột "Hợp đồng" ghi `Cần CR` để PO lập phiếu với khách |
| Điểm đến | Mọi nơi ở Việt Nam. Nơi chưa có dữ liệu hiện "chưa hỗ trợ" |
| Workspace | `EU` du khách (app Android) · `AD` vận hành, kiểm duyệt (web, `[ĐỀ XUẤT]`) · `WB` trang web mở từ email |
| Nhãn dữ liệu thiếu (khoá chữ) | "chưa xác định" · "chưa gồm" · "ước tính chưa đủ" · "gợi ý chưa xếp giờ" · "tạm tính 1 người" |
| Dữ liệu cá nhân | Token chỉ ở kho bảo mật của máy. Không log mật khẩu, token, email, vị trí. Ảnh bỏ toạ độ GPS trước khi lưu. Thông tin hộ chiếu không rời máy |
| Nguyên tắc AI | AI đề xuất, người dùng quyết định. Lịch chỉ đổi khi người dùng bấm đồng ý, và hoàn tác được |

### Khoá thuật ngữ

| Dùng | Không dùng | Nghĩa |
|---|---|---|
| chuyến đi | trip, hành trình | Một lần đi gồm điểm đến, ngày, ngân sách, thành viên |
| lịch trình | plan, itinerary | Lịch từng ngày đã lưu của một chuyến đi |
| phương án | option, gợi ý | Một trong ba lịch trình AI đề xuất, chưa lưu |
| hoạt động | điểm dừng, item | Một nơi hoặc việc trong lịch trình, có ngày và giờ |
| chặng | leg, đoạn đường | Di chuyển giữa hai hoạt động liền nhau |
| La Cà | bot, AI | Tên trợ lý AI hiện với người dùng |
| bài check-in | post | Bài có ảnh gắn một nơi, đăng ở Khám phá |
| chuyến được chia sẻ | lịch công khai | Chuyến đi người khác cho xem qua link hoặc công khai |
| Chủ chuyến · Người sửa · Người xem | trưởng nhóm, member | Ba vai trò trong chuyến đi chung. Chữ "trưởng nhóm" trên prototype đổi thành "Chủ chuyến" |

## 1. Roles và Workspaces

| Mã WS | Người thao tác | Platform | Việc chính |
|---|---|---|---|
| `EU` | Du khách đã đăng nhập, từ 18 tuổi | App Android (Flutter, minSdk 26) | Lên lịch bằng AI, chỉnh lịch trình, đi cùng nhau, chi tiêu, khám phá, đăng bài |
| `EU` khách | Người chưa đăng nhập | App Android | Xem hướng dẫn lần đầu, đăng ký, đăng nhập, đọc chính sách và điều khoản |
| `WB` | Người bấm liên kết trong email | Web responsive | Xác minh email, đặt mật khẩu mới, yêu cầu xoá tài khoản khi không vào được app |
| `AD` `[ĐỀ XUẤT]` | Nhóm vận hành, kiểm duyệt | Web desktop | Xử lý báo cáo, khoá tài khoản, duyệt đóng góp địa điểm, nhập tour và sự kiện |

**Vai trò trong một chuyến đi** (quyền dữ liệu, không phải workspace):

| Vai trò | Được làm | Không được làm |
|---|---|---|
| Chủ chuyến | Mọi việc: sửa, mời, duyệt người xin vào, đổi vai trò, đổi mức chia sẻ, đóng bình chọn, xoá chuyến | — |
| Người sửa | Sửa lịch trình, ghi chi tiêu, tạo và bầu bình chọn, mời người khác (Chủ chuyến duyệt) | Xoá chuyến, đổi vai trò, đổi mức chia sẻ |
| Người xem | Xem lịch trình, bình luận, bầu bình chọn | Sửa lịch, ghi chi tiêu |
| Người chỉ có tên | Không có tài khoản, chỉ dùng để chia tiền | Không đăng nhập, không thấy gì |

Quy tắc: lời mời hết hạn sau 7 ngày. Chủ chuyến xoá tài khoản thì chuyến chuyển cho Người sửa vào chuyến sớm nhất. Không có Người sửa thì xoá chuyến.

**Tác nhân hệ thống:** La Cà (gọi AI qua Backend) · bộ lập lịch gửi nhắc 30 phút · bộ kiểm ảnh.

## 2. Sitemap

Quy ước mã: `SCR-EU-NN` dùng đúng số của màn RD (`SCR-EU-63` = RD-63) để tra ngược về prototype. Khung con giữ mã RD (`RD-63m`). Sheet và hộp thoại dùng ở nhiều màn tách thành `SCR-EU-Mxx`.

### 2.1 Thanh dưới (top-level)

| Mục | Mở màn | Ghi chú |
|---|---|---|
| Trang chủ | SCR-EU-01 | Màn mặc định sau đăng nhập |
| Khám phá | SCR-EU-60 | Bảng tin bài check-in, lối vào Tìm và Bản đồ khám phá |
| Nút máy ảnh (không chữ) | SCR-EU-50 | Check-in |
| Cộng đồng | SCR-EU-03 | Danh sách trò chuyện |
| Tài khoản | SCR-EU-36 | Trang cá nhân, lối vào Cài đặt và Ví |

### 2.2 Workspace `EU`

| SCR-ID | Tên | Loại | Cấp | Khung | Lối vào | Mã F |
|---|---|---|---|---|---|---|
| SCR-EU-01 | Trang chủ | page | top-level | 01, 01s, 01t | Thanh dưới; sau đăng nhập | F-16, F-40, F-37, F-64 |
| SCR-EU-31 | Thông tin chuyến | page | detail | 31, 31b–31n | 01; 11b; 11d; 63 | F-17, F-18, F-23, F-07 |
| SCR-EU-61 | AI đang lên lịch trình | page | detail | 61, 61b–61g | 01; 31; 62d; 63d; 10h; 28b | F-19 |
| SCR-EU-62 | So sánh 3 phương án | page | detail | 62, 62b, 62c, 62d | 61c; 11; thông báo | F-20, F-21, F-22 |
| SCR-EU-28 | Trợ lý AI | page | detail | 28, 28b–28k | 01; 63; 03 | F-37, F-38 |
| SCR-EU-63 | Lịch từng ngày | page | detail | 63, 63b–63n | 11; 62b; 01 | F-24, F-25, F-26, F-27, F-29, F-31, F-22 |
| SCR-EU-57 | Chi tiết hoạt động | page | detail | 57, 57b–57i | 63; 56; 05 | F-25, F-28, F-54 |
| SCR-EU-58 | Di chuyển giữa hai nơi | modal | detail | 58, 58b–58f | 63k; 56c; 63l | F-31, F-32 |
| SCR-EU-18 | Thêm vào lịch | modal | detail | 18, 18b–18h | 63l; 63g | F-30 |
| SCR-EU-19 | Tour | page | detail | 19, 19b–19e | 18d; 02g; 04c | F-36 |
| SCR-EU-56 | Bản đồ chuyến đi | page | detail | 56, 56b–56e | 63; 10e | F-35 |
| SCR-EU-64 | Chi phí ước tính | page | detail | 64, 64b–64f | 63; 62 | F-33 |
| SCR-EU-65 | Tối ưu lịch trình | modal | detail | 65, 65b–65h | 64; 63 | F-34 |
| SCR-EU-11 | Chuyến đi của tôi | page | detail | 11, 11b–11k | 01; 36; 72c | F-40, F-41, F-42, F-43, F-44 |
| SCR-EU-13 | Đi cùng nhau | tab | detail | 13, 13b–13m | 11d; 63; 05 | F-45, F-46, F-47 |
| SCR-EU-14 | Chia sẻ chuyến đi | modal | detail | 14, 14b–14g | 63; 11d | F-48 |
| SCR-EU-16 | Xuất lịch trình | modal | detail | 16, 16b–16f | 11d | F-49, F-50 |
| SCR-EU-15 | Nhìn lại chuyến đi | page | detail | 15, 15b–15i | 11d | F-51 |
| SCR-EU-66 | Hôm nay trên đường đi | page | detail | 66, 66b–66g | 11 (chuyến đang đi); 05g | F-52, F-53 |
| SCR-EU-22 | Chi tiêu | tab | detail | 22, 22b–22l | 63; 36; 57h | F-54, F-55, F-56 |
| SCR-EU-54 | Quét hoá đơn | modal | detail | 54, 54b–54g | 22f; 63l | F-57 |
| SCR-EU-60 | Khám phá | page | top-level | 60, 60b, 60g | Thanh dưới | F-61, F-71, F-78 |
| SCR-EU-04 | Tìm | page | detail | 04, 04b–04h | 60 | F-65 |
| SCR-EU-02 | Bản đồ khám phá | page | detail | 02, 02b–02l | 60 | F-66 |
| SCR-EU-06 | Chi tiết địa điểm | page | detail | 06, 06b–06n | 02; 04; 09d; 10b; 56 | F-58, F-59, F-60, F-75 |
| SCR-EU-25 | Sự kiện | page | detail | 25, 25b–25i | 02d; 04f; 36 | F-67 |
| SCR-EU-42 | Đóng góp địa điểm | page | detail | 42, 42b–42j | 39; 06m; 06n | F-74, F-75 |
| SCR-EU-09 | Bài đăng và bình luận | page | detail | 09, 09b–09h | 60; 08c; 36b; 06c | F-63 |
| SCR-EU-10 | Chuyến được chia sẻ | page | detail | 10, 10b–10k | 01; 04e; 08d; 36n; 06l | F-64 |
| SCR-EU-50 | Check-in | page | top-level | 50, 50b–50p | Thanh dưới; 57; 25d | F-62 |
| SCR-EU-08 | Trang người khác | page | detail | 08, 08b–08l | 09d; 04d; 36i; 25h | F-70, F-69, F-71 |
| SCR-EU-03 | Cộng đồng, trò chuyện | page | top-level | 03, 03b–03n | Thanh dưới; 08; 11d | F-72, F-73 |
| SCR-EU-36 | Trang cá nhân | page | top-level | 36, 36b–36n | Thanh dưới | F-68, F-69, F-59 |
| SCR-EU-M01 | Chọn ngày và giờ | modal | — | 63m, 63n, 57d, 19d, 25f | 06i; 18; 19; 25; 09g | F-25, F-30 |
| SCR-EU-M02 | Chọn chuyến đi | modal | — | 06i, 09g, 25e, 08h, 22l | 06; 09; 25; 08; 22 | F-30, F-45 |
| SCR-EU-M03 | Báo cáo nội dung | modal | — | 03h, 08l, 09h, 60g, 10 | Mọi nội dung người dùng tạo | F-71 |
| SCR-EU-M04 | Gửi cho bạn bè hoặc nhóm | modal | — | 09f, 16c | 09d; 10; 25b; 16b | F-63, F-73 |

### 2.3 Màn hệ thống `EU`

| SCR-ID | Tên | Loại | Khung | Nhãn | Mã F |
|---|---|---|---|---|---|
| SCR-EU-S01 | Màn khởi động | page | — | `[HỆ THỐNG]` `[ĐỀ XUẤT]` (prototype chưa vẽ) | — |
| SCR-EU-70 | Hướng dẫn lần đầu | page | 70, 70b, 70c, 70d | `[HỆ THỐNG]` | F-06 |
| SCR-EU-71 | Đăng ký, đăng nhập | page | 71, 71b–71j | `[HỆ THỐNG]` | F-01, F-02, F-05, F-91 |
| SCR-EU-72 | Xác minh email, đặt lại mật khẩu | page | 72, 72d, 72e, 72f, 72g, 72j | `[HỆ THỐNG]` | F-03, F-04, F-91 |
| SCR-EU-73 | Hồ sơ du lịch | page | 73, 73b–73g | `[HỆ THỐNG]` | F-07 |
| SCR-EU-39 | Cài đặt | page | 39, 39b–39l, 39n–39p | `[HỆ THỐNG]` | F-09, F-11, F-12, F-13, F-15, F-78, F-91, F-92 |
| SCR-EU-47 | Quyền riêng tư | page | 47, 47b–47h | `[HỆ THỐNG]` | F-10, F-38, F-71 |
| SCR-EU-74 | Xoá tài khoản | page | 74, 74b, 74c, 74d | `[HỆ THỐNG]` | F-08 |
| SCR-EU-05 | Thông báo | page | 05, 05b–05h | `[HỆ THỐNG]` | F-76, F-77, F-53, F-45 |
| SCR-EU-M05 | Hỏi quyền máy (vị trí, máy ảnh, ảnh, thông báo) | modal | 02k, 05f, 47d, 50b, 66c | `[HỆ THỐNG]` | F-52, F-62, F-66, F-77 |
| SCR-EU-S02 | Trạng thái chung: đang tải, rỗng, lỗi, mất mạng | panel | `StateView` ở mọi màn | `[HỆ THỐNG]` | — |
| SCR-EU-S03 | Phiên hết hạn | panel | 71f | `[HỆ THỐNG]` | F-05 |
| SCR-EU-S04 | Bắt buộc cập nhật bản mới | modal | — | `[HỆ THỐNG]` `[ĐỀ XUẤT]` (prototype chưa vẽ) | — |
| SCR-EU-S05 | Hết hạn mức AI — bỏ (F-39 Won't, 23/12) | panel | 28k | `[HỆ THỐNG]` | F-39 |

### 2.4 Workspace `WB` (trang web mở từ email)

| SCR-ID | Tên | Loại | Khung | Nhãn | Mã F |
|---|---|---|---|---|---|
| SCR-WB-01 | Đã xác minh email | page | 72b (email), 72c | `[HỆ THỐNG]` | F-03 |
| SCR-WB-02 | Đặt mật khẩu mới | page | 72h, 72i | `[HỆ THỐNG]` | F-04 |
| SCR-WB-03 | Yêu cầu xoá tài khoản trên web | page | — | `[HỆ THỐNG]` `[ĐỀ XUẤT]` (Google Play yêu cầu lối xoá ngoài app) | F-08 |

### 2.5 Workspace `AD` `[ĐỀ XUẤT]` (vẽ ở `admin.html`)

| SCR-ID | Tên | Loại | Lối vào | Mã F |
|---|---|---|---|---|
| SCR-AD-01 | Đăng nhập quản trị | page | URL riêng | `[HỆ THỐNG]` |
| SCR-AD-02 | Hàng báo cáo | page | Menu | F-80 |
| SCR-AD-03 | Chi tiết báo cáo: xem nội dung, ẩn, khoá tài khoản | page | AD-02 | F-80, F-81 |
| SCR-AD-04 | Tài khoản bị khoá | page | Menu | F-81 |
| SCR-AD-05 | Duyệt đóng góp địa điểm, đề xuất sửa, báo đóng cửa | page | Menu | F-82 |
| SCR-AD-06 | Danh mục tour | page | Menu | F-83 |
| SCR-AD-07 | Danh mục sự kiện | page | Menu | F-83 |
| SCR-AD-08 | Hạn mức AI — bỏ (F-84 Won't, 23/12) | page | Menu | F-84 |
| SCR-AD-09 | Góp ý và báo lỗi | page | Menu | F-85 |
| SCR-AD-10 | Nhật ký thao tác quản trị | page | Menu | F-86 |

## 3. Feature Inventory

Cột "Hợp đồng": `SOW` = có trong SOW hoặc BRD · `Cần CR` = vượt SOW, vẫn làm theo quyết định Q1-b, PO lập phiếu với khách.

### A. Tài khoản và hệ thống

| Mã | Tính năng | Màn, khung | Ưu tiên | Hợp đồng |
|---|---|---|---|---|
| F-01 | Đăng ký và đăng nhập bằng email, xác nhận từ 18 tuổi, đồng ý điều khoản | EU-71: 71, 71b, 71c, 71d | Must | SOW |
| F-02 | Đăng nhập bằng Google, lần đầu đồng ý điều khoản | EU-71: 71g, 71h | Must | SOW |
| F-03 | Xác minh email: kiểm tra hộp thư, gửi lại, banner nhắc ở danh sách chuyến và Cài đặt | EU-72: 72, 72d · EU-39: 39l · WB-01 | Should | SOW |
| F-04 | Quên mật khẩu, đặt mật khẩu mới trên web. Mọi email nhận cùng một câu báo | EU-72: 72e, 72g · WB-02 | Must | SOW |
| F-05 | Khoá 15 phút sau 5 lần sai mật khẩu; phiên hết hạn thì về đăng nhập rồi trả lại màn đang dùng | EU-71: 71e, 71f | Must | SOW |
| F-06 | Hướng dẫn lần đầu 3 trang, bỏ qua được, xem lại từ Cài đặt | EU-70 | Should | SOW |
| F-07 | Hồ sơ du lịch: sở thích, phong cách, phương tiện, ngân sách thường dùng, tuổi; xoá từng mục; chuyến mới lấy mặc định từ hồ sơ | EU-73 · EU-31 (73g) | Must | SOW |
| F-08 | Xoá tài khoản 2 bước, nói rõ dữ liệu xoá ngay và trong 30 ngày, cảnh báo chuyến có người đi cùng, đăng xuất sau khi xoá; xoá được từ web | EU-74 · WB-03 | Must | SOW |
| F-09 | Đăng xuất, báo trước khi còn thay đổi chưa gửi | EU-39: 39o, 39p | Must | SOW |
| F-10 | Quyền riêng tư: bật tắt gửi báo cáo lỗi, quyền vị trí, chính sách và điều khoản mở trong app | EU-47: 47, 47d, 47g, 47h · EU-71 | Must | SOW |
| F-11 | Tiền tệ hiển thị, giao diện tối. Chỉ tiếng Việt, không chọn ngôn ngữ (Sang chốt 15/12) | EU-39: 39c, 39d | Could | Cần CR |
| F-12 | Chọn loại thông báo, mỗi loại một công tắc | EU-39: 39e | Should | SOW |
| F-13 | Dùng khi mất mạng: tải trước chuyến, hàng đợi thay đổi, gửi khi có mạng, chọn bản khi xung đột | EU-39: 39f–39k | Should | SOW |
| F-14 | Nhập mã giới thiệu — bỏ, chưa có luật thưởng (Sang chốt 15/12) | EU-39: 39m (đã gỡ khỏi prototype) | Won't | — |
| F-15 | Góp ý và báo lỗi | EU-39: 39n · AD-09 | Should | SOW |
| F-91 | Đăng ký, đăng nhập, đặt lại mật khẩu bằng số điện thoại Việt Nam. Mã SMS chỉ gửi lúc đăng ký và quên mật khẩu | EU-71: 71b, 71d, 71j · EU-72: 72e, 72j · EU-39 | Should | Cần CR |
| F-92 | Email liên hệ cho tài khoản số điện thoại: thêm, đổi, gỡ, xác minh | EU-39 | Should | Cần CR |

### B. Lên lịch bằng AI

| Mã | Tính năng | Màn, khung | Ưu tiên | Hợp đồng |
|---|---|---|---|---|
| F-16 | Kể một câu, chọn tuỳ ý số ngày, số người, ngân sách, rồi lên lịch với AI; ý tưởng điền sẵn | EU-01: 01, 01s, 01t | Must | SOW |
| F-17 | Tự điền thông tin chuyến: 1 tới 5 điểm đến, ngày đi và về, ngân sách; tuỳ chọn số người, giờ, sở thích, phương tiện; lưu để lên lịch sau | EU-31: 31–31e, 31h, 31m, 31n | Must | SOW |
| F-18 | So thứ tự điểm đến hiện tại với thứ tự AI đề xuất theo tổng giờ di chuyển | EU-31: 31f, 31g | Should | SOW |
| F-19 | Chờ AI lên lịch: tiến trình, thu nhỏ vẫn chạy, tự mở khi xong, AI lỗi hoặc quá 60 giây thì dừng và cho thử lại | EU-61 | Must | SOW |
| F-20 | So sánh 3 phương án, xem và chỉnh trước khi chọn, chọn thì các phương án khác không lưu; phương án thay thế kèm điểm vi phạm | EU-62: 62, 62b · EU-63: 63b, 63e | Must | SOW |
| F-21 | Báo phương án không phù hợp kèm lý do | EU-62: 62c | Should | SOW |
| F-22 | Lên lịch lại với điều muốn đổi, giữ hoạt động đã cố định | EU-62: 62d · EU-63: 63d | Must | SOW |
| F-23 | Sửa chuyến đã có lịch: cảnh báo trước khi lưu, banner "chưa khớp", hỏi trước khi bỏ phương án đang chờ | EU-31: 31i, 31k, 31l | Must | SOW |

### C. Lịch trình

| Mã | Tính năng | Màn, khung | Ưu tiên | Hợp đồng |
|---|---|---|---|---|
| F-24 | Xem lịch từng ngày: hoạt động, chặng, gợi ý chưa xếp giờ, tab dính khi cuộn | EU-63: 63, 63h | Must | SOW |
| F-25 | Sửa hoạt động: thêm, xoá, đổi giờ, chuyển ngày, đổi thứ tự, cố định; cảnh báo trùng giờ và ngoài giờ mở cửa; hoàn tác | EU-63: 63i, 63m, 63n · EU-57: 57, 57b, 57d, 57e, 57g · M01 | Must | SOW |
| F-26 | Quản lý ngày: thêm ngày trước hoặc sau, chuyển, sắp xếp, xoá ngày; ngày trống | EU-63: 63f, 63g | Should | Cần CR |
| F-27 | Gợi ý chưa xếp giờ: nơi chưa có thời lượng hoặc giờ nằm riêng, kéo vào ngày được | EU-63 · EU-18: 18f | Must | SOW |
| F-28 | Dự phòng, ghi chú, ngân sách cho từng hoạt động; nơi thiếu thông tin | EU-57: 57c, 57f, 57i | Could | Cần CR |
| F-29 | Đổi quán ăn hoặc chỗ ở trong 3 lựa chọn | EU-63: 63c · EU-18: 18c | Should | SOW |
| F-30 | Thêm vào lịch: tìm nơi tham quan, quán, chỗ ở, tour, gõ không dấu; nhập thủ công; ghim vị trí | EU-18 · M01 · M02 · EU-06: 06h, 06i · EU-09: 09g | Must | SOW |
| F-31 | Chặng di chuyển: thời gian, quãng đường, chi phí, đổi phương tiện trong 8 loại, báo trễ | EU-58: 58 · EU-63: 63k · EU-56: 56c | Must | SOW |
| F-32 | Thêm chặng tự nhập có điểm đầu, điểm cuối, giờ đi, giờ tới, qua đêm (chuyến bay, xe khách, tàu) | EU-58: 58b–58f | Should | SOW |
| F-33 | Chi phí ước tính: tổng theo số người, 6 nhóm có chi tiết, dự phòng, phần chưa gồm, so với ngân sách, tạm tính 1 người | EU-64 | Must | SOW |
| F-34 | Tối ưu lịch trình: gần hơn, rẻ hơn, sắp lại điểm dừng; so trước và sau; bỏ từng thay đổi; giữ nơi cố định và ngày đã qua; hoàn tác | EU-65 | Should | SOW |
| F-35 | Bản đồ chuyến đi: điểm đánh số, tuyến, chọn ngày hoặc cả chuyến, danh sách chặng, nơi không định vị được | EU-56 · EU-10: 10e | Must | SOW |
| F-36 | Tour: danh sách, chi tiết, giá gồm và chưa gồm, thêm vào lịch, mở trang nhà cung cấp, điểm đánh giá do người dùng app chấm; app không bán | EU-19 · EU-18: 18d · màn chấm điểm chưa vẽ | Could | SOW (chấm điểm: Cần CR) |
| F-37 | Trợ lý La Cà: hỏi đáp, gợi ý nơi, gửi ảnh, đề xuất sửa lịch có so trước và sau, đồng ý mới đổi; nhiều cuộc trò chuyện | EU-28: 28–28g, 28i · EU-01 | Should | SOW (sửa lịch bằng câu nói) · Cần CR (hỏi đáp, gửi ảnh) |
| F-38 | Ghi nhớ sở thích của La Cà: xem, quên từng điều, tắt và xoá hết | EU-28: 28h · EU-47: 47b, 47c | Could | Cần CR |
| F-39 | Hạn mức AI theo ngày — bỏ, không đếm lượt AI theo ngày (Sang chốt 23/12) | EU-28: 28k · S05 (chờ gỡ) | Won't | — |

### D. Chuyến đi, nhóm, trên đường

| Mã | Tính năng | Màn, khung | Ưu tiên | Hợp đồng |
|---|---|---|---|---|
| F-40 | Danh sách chuyến: Đang đi, Sắp đi, Đã đi; nhãn chờ AI, chờ chọn phương án, chờ duyệt vào chuyến; chuyến trên Trang chủ | EU-11: 11, 11b · EU-01 | Must | SOW |
| F-41 | Quản lý chuyến và xoá chuyến có nói rõ hậu quả | EU-11: 11c, 11d, 11f | Must | SOW |
| F-42 | Đổi ảnh bìa chuyến | EU-11: 11e | Could | Cần CR |
| F-43 | Ghi chú và việc cần làm của chuyến | EU-11: 11g | Could | Cần CR |
| F-44 | Kỷ niệm: ảnh, tiêu đề, lời kể | EU-11: 11h, 11i, 11k | Could | Cần CR |
| F-45 | Đi cùng nhau: thành viên, mời bằng tên người dùng, mã hoặc link, người chỉ có tên, xin vào bằng mã, duyệt, lời mời hết hạn, rời chuyến | EU-13: 13–13d, 13k, 13l · EU-05: 05b, 05c, 05d, 05h · M02 | Should | SOW |
| F-46 | Bình chọn: tối đa 5 nơi, mỗi người một phiếu đổi được, Chủ chuyến đóng và chọn khi hoà, nơi thắng vào lịch | EU-13: 13e–13h · EU-03: 03b | Could | SOW |
| F-47 | Nhật ký thay đổi và xử lý hai người cùng sửa một hoạt động | EU-13: 13i, 13m · EU-39: 39h | Should | SOW |
| F-48 | Chia sẻ chuyến 3 mức (riêng tư, chỉ link, công khai), đổi link, chọn phần người xem thấy, đăng lên Khám phá, sửa và gỡ bài. Người nhận link phải cài app và đăng nhập mới xem được: chưa cài thì link mở trang web chờ của Backend, có nút Mở app và Tải từ Google Play | EU-14 · EU-10: 10k | Should | SOW |
| F-49 | Xuất bảng lịch trình A4 thành PDF, bật tắt chi phí, gửi vào trò chuyện của chuyến | EU-16: 16, 16b, 16c | Could | Cần CR |
| F-50 | Mẫu lịch trình xin visa tiếng Anh; thông tin hộ chiếu chỉ ở máy | EU-16: 16d, 16e, 16f | Could | Cần CR |
| F-51 | Nhìn lại chuyến: phim trên bản đồ, chọn ngày, tốc độ, xuất video dọc hoặc vuông trên máy | EU-15 | Could | Cần CR |
| F-52 | Hôm nay trên đường: nơi kế tiếp, giờ nên đi, cảnh báo trễ từ 15 phút, thời tiết theo giờ, gợi ý khi mưa từ 60%, nơi gần theo thời gian đi; đổi lịch chỉ khi người dùng chọn | EU-66 · M05 | Should | SOW |
| F-53 | Nhắc 30 phút trước hoạt động kèm thời gian đi, cả trên màn khoá | EU-05: 05, 05g | Should | SOW |
| F-54 | Chi tiêu: ghi, sửa, xoá khoản chi; 6 nhóm; đặt ngân sách; cảnh báo 80% và 100%; xem theo ngày hoặc nhóm; chi tiêu gắn hoạt động | EU-22: 22–22g · EU-57: 57h · EU-50: 50m | Should | SOW |
| F-55 | Chia tiền nhóm: chia đều, theo phần, theo số tiền; ai đưa ai; đánh dấu đã đưa | EU-22: 22h, 22i, 22k | Could | SOW |
| F-56 | Ví: chi tiêu của mọi chuyến | EU-22: 22l · EU-36 | Could | SOW |
| F-57 | Quét hoá đơn: đọc số tiền, mô tả, nhóm, ngày; giữ số người dùng đã gõ; báo khi không đọc được | EU-54 | Could | Cần CR |

### E. Khám phá và cộng đồng

| Mã | Tính năng | Màn, khung | Ưu tiên | Hợp đồng |
|---|---|---|---|---|
| F-58 | Chi tiết địa điểm: ảnh, điểm, giờ mở cửa, thời lượng, chi phí, món, bản đồ nhỏ, nơi gần trong 15 km, nhãn thiếu thông tin | EU-06: 06, 06b, 06d–06g | Must | SOW |
| F-59 | Lưu địa điểm kèm ghi chú, lưu bài, lưu lịch trình; danh sách Đã lưu | EU-06: 06h · EU-36: 36m, 36n · EU-02 | Should | SOW |
| F-60 | Chấm sao, viết đánh giá; xem "có trong lịch trình của ai" | EU-06: 06k, 06l | Could | SOW |
| F-61 | Bảng tin Khám phá 3 tab: nơi đang ở, Dành cho bạn, Bạn bè | EU-60: 60, 60b | Should | SOW |
| F-62 | Check-in: chụp hoặc chọn ảnh, bộ lọc, khung; chọn nơi; cảm nghĩ, chấm 4 mặt, chi phí, ai xem được; báo khi ở xa; ảnh vào Kỷ niệm, tiền vào Chi tiêu; sửa, xoá | EU-50 · M05 | Should | SOW |
| F-63 | Bình luận, trả lời, thích, xoá; bài đầy đủ; gửi cho bạn bè hoặc nhóm; thêm nơi trong bài vào chuyến | EU-09 · M04 | Should | SOW (gửi cho nhóm: Cần CR) |
| F-64 | Xem chuyến được chia sẻ kiểu câu chuyện hoặc gọn; chép nguyên; nhờ AI chỉnh theo số ngày, số người, ngân sách | EU-10: 10–10i · EU-01 | Should | SOW |
| F-65 | Tìm tổng hợp: người, bài, lịch trình, địa điểm, chỗ ở, tour, sự kiện; gõ không dấu; tìm gần đây | EU-04 | Should | Cần CR |
| F-66 | Bản đồ khám phá 7 lớp, tìm lại ở khu vực đang xem, đổi thành phố, gần bạn | EU-02 · M05 | Could | Cần CR |
| F-67 | Sự kiện: danh sách theo thời gian, tham gia, lưu, thêm vào chuyến đúng ngày, ai tham gia | EU-25 · EU-04: 04f, 04g | Could | Cần CR |
| F-68 | Trang cá nhân: tên, tên người dùng duy nhất, ảnh đại diện, giới thiệu, liên kết mạng xã hội, bản đồ thành phố đã tới, bài và chuyến kèm mức xem | EU-36: 36–36h, 36k, 36l | Should | SOW (trang cá nhân) · Cần CR (liên kết mạng xã hội) |
| F-69 | Theo dõi và bỏ theo dõi; danh sách người theo dõi và đang theo dõi | EU-36: 36i · EU-08 · EU-04: 04d | Should | SOW |
| F-70 | Trang người khác: giới thiệu, bài, chuyến được chia sẻ, chuyến đi cùng nhau, mời vào chuyến | EU-08: 08–08h | Should | SOW |
| F-71 | Ẩn bài, ẩn mọi bài của một người, chặn, bỏ chặn, báo cáo người, bài, bình luận, tin nhắn; danh sách người đã chặn | EU-08: 08g, 08i–08l · EU-60: 60g · EU-47: 47e, 47f · M03 | Must | SOW |
| F-72 | Trò chuyện nhóm của chuyến, gọi @La Cà, bình chọn trong chat, gửi ảnh và nơi trong lịch, trả lời, thả tim, thu hồi, tắt thông báo | EU-03: 03–03f, 03h–03k, 03m, 03n | Could | Cần CR |
| F-73 | Nhắn riêng giữa hai người | EU-03: 03g, 03l · M04 | Could | Cần CR |
| F-74 | Đóng góp địa điểm bằng link Google Maps hoặc ghim; theo dõi trạng thái xác minh; sửa, rút lại | EU-42: 42–42h, 42j | Could | Cần CR |
| F-75 | Đề xuất sửa thông tin nơi, báo đóng cửa | EU-06: 06m, 06n · EU-42: 42i | Could | Cần CR |
| F-76 | Hộp thông báo trong app: Tất cả, Lời mời, Yêu cầu; đọc hết | EU-05: 05–05d | Should | SOW |
| F-77 | Thông báo đẩy; chỉ xin quyền khi người dùng bấm bật | EU-05: 05e, 05f · M05 | Should | SOW |
| F-78 | Tự dịch bài | EU-39 · EU-60 | Could | Cần CR |
| F-79 | Hiện trang cá nhân trên Google — bỏ, không có trang web công khai (Sang chốt 15/12) | EU-47 (công tắc chờ gỡ) | Won't | — |

### F. Quản trị `[ĐỀ XUẤT]`

| Mã | Tính năng | Màn | Ưu tiên | Hợp đồng |
|---|---|---|---|---|
| F-80 | Xử lý báo cáo: hàng chờ, xem nội dung, ẩn hoặc giữ, phản hồi người báo | AD-02, AD-03 | Must | Cần CR |
| F-81 | Khoá và mở khoá tài khoản vi phạm | AD-03, AD-04 | Must | Cần CR |
| F-82 | Duyệt đóng góp địa điểm, đề xuất sửa, báo đóng cửa | AD-05 | Could | Cần CR |
| F-83 | Nhập và sửa danh mục tour, sự kiện có liên kết nhà cung cấp | AD-06, AD-07 | Could | Cần CR |
| F-84 | Đặt hạn mức AI theo loại — bỏ cùng F-39 (Sang chốt 23/12) | AD-08 (chờ gỡ) | Won't | — |
| F-85 | Xem góp ý và báo lỗi của người dùng | AD-09 | Should | Cần CR |
| F-86 | Nhật ký mọi thao tác quản trị | AD-10 | Should | Cần CR |

### G. Không có màn (non-UI)

| Mã | Tính năng | Ưu tiên | Lý do không có màn |
|---|---|---|---|
| F-87 | Xử lý ảnh tải lên: bỏ toạ độ GPS, giới hạn 10 MB, kiểm nội dung trước khi công khai | Must | Chạy ở máy chủ |
| F-88 | Danh mục điểm đến và dữ liệu địa điểm nạp dần cho mọi nơi ở Việt Nam | Must | Dữ liệu nền |
| F-89 | Đồng bộ tức thì qua WebSocket cho chat và chuyến chung; rớt kết nối thì tải lại theo con trỏ `since` | Should | Hạ tầng |
| F-90 | Bộ lập lịch gửi nhắc và thông báo đẩy | Should | Chạy nền ở máy chủ |

## 4. Coverage Matrix

Trạng thái: **Đủ** = prototype có khung cho mọi phần · **Thiếu một phần** = thiếu khung hoặc khung phải sửa · **Thiếu** = chưa vẽ · **N/A** = non-UI.

| Mã | Ưu tiên | SCR | Trạng thái | Ghi chú |
|---|---|---|---|---|
| F-01 | Must | EU-71 | Thiếu một phần | Đăng ký với email đã có tài khoản phải dùng câu chung, bỏ câu "Email này đã có tài khoản" |
| F-02 | Must | EU-71 | Đủ | |
| F-03 | Should | EU-72, EU-39, WB-01 | Đủ | |
| F-04 | Must | EU-72, WB-02 | Đủ | Khung 72f đã gỡ, 72g dùng câu chung cho mọi email |
| F-05 | Must | EU-71, S03 | Đủ | |
| F-06 | Should | EU-70 | Đủ | |
| F-07 | Must | EU-73, EU-31 | Đủ | |
| F-08 | Must | EU-74, WB-03 | Đủ | WB-03 vẽ ở 74e tới 74h |
| F-09 | Must | EU-39 | Đủ | |
| F-10 | Must | EU-47 | Thiếu một phần | RD-47d phải gỡ công tắc báo trễ khi không mở app (không xin vị trí nền) |
| F-11 | Could | EU-39 | Thiếu một phần | Khung 39b (chọn ngôn ngữ) phải gỡ |
| F-12 | Should | EU-39 | Đủ | |
| F-13 | Should | EU-39 | Đủ | |
| F-14 | Won't | — | N/A | Bỏ, không có API. Khung 39m đã gỡ khỏi prototype |
| F-15 | Should | EU-39, AD-09 | Đủ | 39n có dòng báo gửi kèm thông tin máy, không gửi vị trí (quy tắc AD-09, journal mục 23, 26); AD-09 đã vẽ |
| F-16 | Must | EU-01 | Đủ | |
| F-17 | Must | EU-31 | Đủ | |
| F-18 | Should | EU-31 | Đủ | |
| F-19 | Must | EU-61 | Đủ | Khung 61d, 61e (huỷ) không dựng, Sang chốt 24/12; AI lỗi hoặc quá 60 giây ở 61f, 61g (journal mục 25) |
| F-20 | Must | EU-62, EU-63 | Đủ | Phương án thay thế ở 62e |
| F-21 | Should | EU-62 | Đủ | |
| F-22 | Must | EU-62, EU-63 | Đủ | |
| F-23 | Must | EU-31 | Đủ | |
| F-24 | Must | EU-63 | Đủ | |
| F-25 | Must | EU-63, EU-57, M01 | Đủ | |
| F-26 | Should | EU-63 | Đủ | |
| F-27 | Must | EU-63, EU-18 | Đủ | |
| F-28 | Could | EU-57 | Đủ | |
| F-29 | Should | EU-63, EU-18 | Đủ | |
| F-30 | Must | EU-18, M01, M02 | Đủ | |
| F-31 | Must | EU-58, EU-63, EU-56 | Đủ | |
| F-32 | Should | EU-58 | Đủ | |
| F-33 | Must | EU-64 | Đủ | |
| F-34 | Should | EU-65 | Đủ | |
| F-35 | Must | EU-56 | Đủ | |
| F-36 | Could | EU-19, EU-18 | Thiếu một phần | Chấm điểm tour của người dùng chờ vẽ màn (PRD OQ-21) |
| F-37 | Should | EU-28 | Đủ | |
| F-38 | Could | EU-28, EU-47 | Đủ | |
| F-39 | Won't | — | N/A | Bỏ, không có API. Khung 28k, 01u, 62f, 54h, S05 chờ gỡ khỏi prototype |
| F-40 | Must | EU-11, EU-01 | Đủ | |
| F-41 | Must | EU-11 | Đủ | |
| F-42 | Could | EU-11 | Đủ | |
| F-43 | Could | EU-11 | Đủ | |
| F-44 | Could | EU-11 | Đủ | |
| F-45 | Should | EU-13, EU-05, M02 | Đủ | Đổi vai trò ở 13n, 13o; dùng chữ "Chủ chuyến" |
| F-46 | Could | EU-13, EU-03 | Đủ | |
| F-47 | Should | EU-13, EU-39 | Đủ | |
| F-48 | Should | EU-14, EU-10 | Đủ | Link mở trang web chờ của Backend, chỉ có nút Mở app và Tải từ Google Play; không App Links, khớp rule 02 (PRD OQ-23) |
| F-49 | Could | EU-16 | Đủ | |
| F-50 | Could | EU-16 | Đủ | |
| F-51 | Could | EU-15 | Đủ | |
| F-52 | Should | EU-66, M05 | Đủ | |
| F-53 | Should | EU-05 | Đủ | |
| F-54 | Should | EU-22, EU-57, EU-50 | Đủ | |
| F-55 | Could | EU-22 | Đủ | |
| F-56 | Could | EU-22, EU-36 | Đủ | |
| F-57 | Could | EU-54 | Đủ | |
| F-58 | Must | EU-06 | Đủ | |
| F-59 | Should | EU-06, EU-36 | Đủ | Đã lưu: bài viết ở 36o |
| F-60 | Could | EU-06 | Đủ | |
| F-61 | Should | EU-60 | Đủ | |
| F-62 | Should | EU-50, M05 | Đủ | |
| F-63 | Should | EU-09, M04 | Đủ | |
| F-64 | Should | EU-10, EU-01 | Đủ | |
| F-65 | Should | EU-04 | Đủ | |
| F-66 | Could | EU-02, M05 | Đủ | |
| F-67 | Could | EU-25, EU-04 | Đủ | |
| F-68 | Should | EU-36 | Đủ | |
| F-69 | Should | EU-36, EU-08, EU-04 | Đủ | |
| F-70 | Should | EU-08 | Đủ | |
| F-71 | Must | EU-08, EU-60, EU-47, M03 | Đủ | |
| F-72 | Could | EU-03 | Đủ | |
| F-73 | Could | EU-03, M04 | Đủ | |
| F-74 | Could | EU-42 | Đủ | |
| F-75 | Could | EU-06, EU-42 | Đủ | |
| F-76 | Should | EU-05 | Đủ | |
| F-77 | Should | EU-05, M05 | Đủ | |
| F-78 | Could | EU-39, EU-60 | Đủ | Bài đã dịch và nút xem bản gốc ở 60h |
| F-79 | Won't | — | N/A | Bỏ, không có API. RD-47 gỡ công tắc |
| F-80 | Must | AD-02, AD-03 | Đủ | Khung 02, 02b…, 03 tới 03f |
| F-81 | Must | AD-03, AD-04 | Đủ | AD-04 khung 04 tới 04d; phía app ở 71i |
| F-82 | Could | AD-05 | Đủ | Khung 05 tới 05f |
| F-83 | Could | AD-06, AD-07 | Đủ | Tour 06 tới 06e; sự kiện 07 tới 07e |
| F-84 | Won't | — | N/A | Bỏ, không có API. AD-08 chờ gỡ |
| F-85 | Should | AD-09 | Đủ | Khung 09 tới 09e |
| F-86 | Should | AD-10 | Đủ | Khung 10 tới 10d |
| F-87 | Must | — | N/A | Non-UI, chạy ở máy chủ |
| F-88 | Must | — | N/A | Non-UI, dữ liệu nền |
| F-89 | Should | — | N/A | Non-UI, hạ tầng |
| F-90 | Should | — | N/A | Non-UI, chạy nền |
| F-91 | Should | EU-71, EU-72, EU-39 | Thiếu một phần | Chưa vẽ 71j, 72j; design page đã mô tả, dùng lại khung sẵn có |
| F-92 | Should | EU-39 | Thiếu | Chưa vẽ mục email liên hệ |

### Đếm

| Ưu tiên | Số mã | Có phần `Cần CR` |
|---|---|---|
| Must | 29 | 2 (F-80, F-81) |
| Should | 35 | 9 |
| Could | 24 | 20 |
| Won't | 4 | 0 |
| **Cộng** | **92** | **31** |

Trạng thái phủ: Đủ 78 · Thiếu một phần 5 (F-01, F-10, F-11, F-36, F-91) · Thiếu 1 (F-92) · N/A 8. 92 mã ở mục 3 đều có dòng ở mục 4.

## 5. Việc cần làm trước tầng sau

| # | Việc | Ai | Chặn gì |
|---|---|---|---|
| 1 | ✅ Vẽ khung còn thiếu (Sang chốt 15/12), xong cả F-19 (61f, 61g), F-15 (39n), F-14 (gỡ 39m) | Design | — |
| 2 | ✅ Vẽ workspace `AD` (10 màn web, `admin.html`), Sang duyệt từng màn | Design | — |
| 3 | Lập phiếu CR với khách cho các mã `Cần CR` | PO | Nghiệm thu hợp đồng, không chặn viết API |
| 4 | Sửa RD-71 (đăng ký câu chung), gỡ RD-39b (chọn ngôn ngữ), gỡ công tắc ở RD-47d (vị trí nền) và RD-47 (hiện trên Google); vẽ màn chấm điểm tour (F-36) | Design | Không chặn PRD, API |

# PRD — AI Travel Planner theo bộ prototype RD

> Schema: DEV-PRD-1.1 · Version: v0.10 (v0.10 thêm FR-TK-91 tài khoản số điện thoại, FR-TK-92 email liên hệ, Sang chốt 30/12 · v0.9 theo backend staging, Sang chốt 23/12: khoá sai mật khẩu do Firebase, một lượt AI mỗi chuyến, sửa lịch theo `version` cả lịch, chia sẻ bằng hai công tắc Ngày đi và Chi phí, chép hỏi ngày đi và ngân sách, bỏ hạn mức AI theo ngày; journal 2026-12-23-prd-theo-staging.md · v0.7 đủ 7 nhóm, Sang duyệt; v0.8 thêm tên hiển thị ở đăng ký và ngân sách nhập số tiền ở Trang chủ, chờ duyệt; còn 16 câu hỏi mở, chốt khi viết API) · Ngày: 2026-12-30
> Nguồn, theo thứ tự ưu tiên khi vênh nhau:
> 1. Quyết định của Sang (chủ dự án) ghi ở [journal 2026-12-15-fl-prd-api-rd.md](../progress/journal/2026-12-15-fl-prd-api-rd.md), trích bằng "journal mục N"
> 2. [FEATURE-LIST.md](FEATURE-LIST.md) v1.8, trích bằng mã `F-NN` và `SCR-*`. Đây là **tầng ràng buộc** cho Mục 9
> 3. [USERFLOW.md](USERFLOW.md) v1.1, trích bằng mã luồng `UF-NN` và mã quy tắc `R-NN.n`
> 4. Prototype `spikes/design/` (`man-*.js`, `ad-*.js`), trích bằng mã khung `RD-NNx`, `AD-NNx`
> 5. Rule dự án `.claude/rules/00`, `02`, `04` (stack, quy ước, quyền riêng tư, Google Play)
>
> Terminology lock: đã áp, theo FL mục "Khoá thuật ngữ"
> Change log: v0.1 — khung chung (Mục 0–2, 4, 6, 8, 10, 11) và nhóm A (FR-TK, 14 FR). · v0.2 — Sang duyệt cách viết nhóm A; chốt OQ-02 (đăng ký dùng câu chung, AC-TK-01.3 viết lại, BR-03 mở rộng), OQ-07 (bỏ vị trí nền, AC-TK-10.3 viết lại), OQ-08 (chỉ tiếng Việt, FR-TK-11 bỏ chọn ngôn ngữ) (journal mục 34–36) · v0.3 — nhóm B (FR-AI, 8 FR, 57 AC), thực thể và vòng đời Chuyến đi, Lượt lên lịch, Phương án; OQ-16 tới OQ-20; Sang duyệt nhóm B, chốt OQ-16, OQ-19, OQ-20 (journal mục 37–39) · v0.4 — nhóm C (FR-LT, 16 FR), thực thể Lịch trình, Hoạt động, Chặng, Cuộc trò chuyện, Ghi nhớ; OQ-21, OQ-22; Sang duyệt nhóm C, chốt OQ-21, OQ-22 (journal mục 40–41) · v0.5 — nhóm D (FR-CD, 18 FR), thực thể Thành viên, Lời mời, Bình chọn, Nhật ký thay đổi, Chia sẻ, Khoản chi, Kỷ niệm, Ghi chú; OQ-23; Sang duyệt nhóm D, chốt OQ-23 (journal mục 42) · v0.6 — nhóm E (FR-KP, 22 FR), thực thể Địa điểm, Bài check-in, Bình luận, Theo dõi, Chặn, Báo cáo, Tin nhắn, Đóng góp, Sự kiện, Thông báo; E-11; OQ-24, OQ-25; Sang duyệt nhóm E, chốt OQ-24 (F-79 sang Won't), OQ-25 (dịch máy riêng) (journal mục 43–44) · v0.7 — nhóm F (FR-QT, 7 FR) và G (FR-NN, 4 FR), thực thể quản trị; OQ-26, OQ-27; Sang duyệt F và G, chốt OQ-26, OQ-27 (journal mục 45–46) · v0.8 — thêm tên hiển thị ở đăng ký bằng email: FR-TK-01 (sửa AC-TK-01.1, 01.3; thêm AC-TK-01.6, 01.7), FR-TK-02 (thêm AC-TK-02.5), thực thể Tài khoản, Mục 11; OQ-28, OQ-29. Chủ dự án chốt ngày 17/12, chờ duyệt (journal 2026-12-17-ten-hien-thi-dang-ky.md); cùng v0.8: FR-AI-16 và thực thể Chuyến đi đổi ngân sách ở Trang chủ từ ba mức chữ sang số tiền VND, bỏ trống được (journal 2026-12-17-contract-nhom-b-quyet-dinh.md) · v0.9 — bỏ hạn mức AI theo ngày cho cả ba loại (lên lịch, trợ lý, quét hoá đơn): FR-LT-39, FR-QT-84 sang Won't, bỏ AC-AI-16.5, 16.6, 22.5, AC-CD-57.4, AC-KP-64.4, mọi chỗ trừ và trả lượt; NFR-17 chỉ còn chặn lạm dụng đăng nhập; một lượt chạy mỗi lúc tính theo chuyến (R-03.1). Sang chốt 23/12 (journal 2026-12-23-plan-noi-backend-luong-chuyen.md) · 24/12 (Sang chốt): bỏ nút Huỷ lượt lên lịch, giữ DX-03: sửa FR-AI-19, bỏ AC-AI-19.6 và R-03.5 (journal 2026-12-24-prd-bo-nut-huy.md) · 25/12 (Sang chốt): đổi chữ màn chờ AI ở AC-AI-19.2, 19.4 theo thiết kế RD-61 mới (journal 2026-12-25-prd-chu-man-cho-ai.md) · 31/12 (Sang chốt): thêm AC-LT-37.8 lên lịch qua chat (journal 2026-12-31-prd-len-lich-qua-chat.md) · 31/12 (Sang chốt): BR-04 thêm ngoại lệ giữ tin nhắn riêng, ghi chú, việc cần làm, khoản chi của chuyến khi người viết xoá tài khoản (journal 2026-12-31-prd-br-04-ghi-chu.md)

## Cách đọc cho agent

- Mã FR giữ đúng số của mã F trong FL: `FR-TK-07` là F-07. Nhóm: `TK` tài khoản và hệ thống (A) · `AI` lên lịch bằng AI (B) · `LT` lịch trình (C) · `CD` chuyến đi, nhóm, trên đường (D) · `KP` khám phá và cộng đồng (E) · `QT` quản trị (F) · `NN` không có màn (G).
- Mã quy tắc nghiệp vụ dùng lại mã `R-NN.n` của userflow (journal mục 32). Quy tắc chỉ có ở PRD mang mã `BR-NN`.
- AC ba tầng: không nhãn là có nguồn; `[derived]` là hệ quả tất yếu, nguồn không nói thẳng; `[chờ xác nhận — OQ-NN]` là chưa được code.
- Task chạm OQ còn mở thì dừng và hỏi, không tự trả lời.

## Mục 0 — Context

Ứng dụng Android cho du khách lên lịch trình đi chơi ở mọi nơi tại Việt Nam. Người dùng kể một câu hoặc điền thông tin chuyến, AI đề xuất 3 phương án, người dùng chọn một rồi tự chỉnh, đi cùng bạn bè, ghi chi tiêu, đăng bài check-in. AI chỉ đề xuất; lịch trình chỉ đổi khi người dùng đồng ý. Ràng buộc lớn: bắt buộc phát hành Google Play (xoá tài khoản trong app và trên web, quyền xin đúng lúc, Data safety khai đúng), dữ liệu cá nhân theo Luật 91/2025, app chỉ gọi Backend, không gọi thẳng dịch vụ AI, dữ liệu địa điểm hay email (trừ bản đồ hiển thị và đăng nhập Google). Không chia giai đoạn; mỗi yêu cầu một mức ưu tiên MoSCoW (journal mục 1).

Thuật ngữ: theo FL mục "Khoá thuật ngữ" (chuyến đi, lịch trình, phương án, hoạt động, chặng, La Cà, bài check-in, chuyến được chia sẻ, Chủ chuyến · Người sửa · Người xem).

## Mục 1 — Problem, Goals, Non-goals

**Problem.** Du khách tự lên lịch mất nhiều thời gian: phải tự tìm nơi, tính giờ di chuyển, giờ mở cửa và chi phí, rồi khó chia lịch với người đi cùng. Dữ liệu địa điểm thường thiếu, nên công cụ phải nói rõ phần chưa biết thay vì đoán (FL Config digest, nhãn dữ liệu thiếu).

**Goals.**

| Mã | Goal | FR chính |
|---|---|---|
| G-01 | Từ một câu mô tả, người dùng có lịch trình từng ngày đã lưu, không phải tự điền form | FR-AI-16, FR-AI-19, FR-AI-20 |
| G-02 | Người dùng sửa được mọi phần của lịch trình, mọi thay đổi hoàn tác được | FR-LT-24 → FR-LT-35 |
| G-03 | Người đi cùng xem, sửa, chia tiền trên cùng một chuyến | FR-CD-45 → FR-CD-55 |
| G-04 | Phần dữ liệu thiếu luôn hiện đúng nhãn, không hiện 0 thay cho "không biết" | cắt ngang, BR-01 |
| G-05 | Đạt điều kiện phát hành Google Play | FR-TK-08, NFR-05 → NFR-08 |

Success metrics: nguồn chưa có chỉ tiêu nghiệm thu đo được, nên không đặt số (OQ-01).

**Non-goals.**

| Không làm | Nguồn |
|---|---|
| Nhập mã giới thiệu (F-14, Won't) | FL F-14, journal mục 11 |
| Hiện trang cá nhân trên Google (F-79, Won't): không có trang web công khai nào xem được nội dung | FL F-79, journal mục 43 |
| Hạn mức AI theo ngày (F-39, F-84, Won't): không đếm, không chặn lượt lên lịch, câu trợ lý, lần quét hoá đơn theo ngày | Sang chốt 23/12, journal 2026-12-23-plan-noi-backend-luong-chuyen.md |
| Bán tour, vé, đặt chỗ trong app; app chỉ mở trang nhà cung cấp | journal mục 8, F-36 |
| Chuyển tiền giữa người đi cùng; chi tiêu chỉ ghi lại | R-09.8 |
| Trang web xem chuyến được chia sẻ, đường đọc công khai không cần app | journal mục 10 |
| App iOS | rule 02 |
| Analytics, quảng cáo | rule 02 |
| Tự đổi lịch trình khi người dùng chưa đồng ý | FL Config digest |

## Mục 2 — Personas & Roles

**Vai trò hệ thống:**

| Mã | Role | Thấy, làm được | Không làm được |
|---|---|---|---|
| KH | Khách chưa đăng nhập (app) | Hướng dẫn lần đầu, đăng ký, đăng nhập, quên mật khẩu, đọc chính sách và điều khoản | Mọi dữ liệu chuyến đi, cộng đồng |
| EU | Du khách đã đăng nhập, từ 18 tuổi | Mọi tính năng app với dữ liệu của mình và dữ liệu người khác cho xem | Dữ liệu riêng tư của người khác; thao tác quản trị |
| WB | Người mở liên kết trong email (web) | Xác minh email, đặt mật khẩu mới, xoá tài khoản bằng liên kết đúng của mình | Mọi thứ khác |
| AD | Quản trị viên (web), một cấp, tài khoản tạo bằng lệnh trên máy chủ (OQ-26) | AD-01 tới AD-10 | Sửa nội dung người dùng; đọc tin nhắn ngoài tin bị báo cáo (journal mục 17) |
| SYS | Hệ thống: La Cà qua Backend, bộ lập lịch, bộ kiểm ảnh | Việc chạy nền | — |

**Vai trò trong một chuyến đi (quyền theo dữ liệu, FL mục 1):**

| Mã | Role | Được làm | Không được làm |
|---|---|---|---|
| CC | Chủ chuyến | Mọi việc: sửa, mời, duyệt người xin vào, đổi vai trò, đổi mức chia sẻ, đóng bình chọn, xoá chuyến | — |
| NS | Người sửa | Sửa lịch, ghi chi tiêu, tạo và bầu bình chọn, mời (Chủ chuyến duyệt) | Xoá chuyến, đổi vai trò, đổi mức chia sẻ, sửa thông tin chuyến, lên lịch lại bằng AI (OQ-19) |
| NX | Người xem | Xem lịch trình, bình luận, bầu bình chọn | Sửa lịch, ghi chi tiêu |
| TEN | Người chỉ có tên | Không có tài khoản, chỉ dùng để chia tiền | Không đăng nhập, không thấy gì |

## Mục 3 — Functional Requirements

### Nhóm A · Tài khoản và hệ thống (FR-TK)

### FR-TK-01 — Đăng ký và đăng nhập bằng email
- **Mô tả:** Khách tạo tài khoản bằng tên hiển thị, email và mật khẩu, xác nhận đủ 18 tuổi và đồng ý điều khoản trong một ô. Gửi đăng ký xong luôn sang màn kiểm tra hộp thư, kể cả khi email đã có tài khoản, để không lộ email nào đã đăng ký. Người đã có tài khoản đăng nhập bằng email và mật khẩu.
- **Actor:** KH.
- **Input/Output:** Tên hiển thị, email, mật khẩu, ô xác nhận → tài khoản "chưa xác minh", phiên đăng nhập mở. Đăng nhập: email, mật khẩu → phiên đăng nhập.
- **AC:**
  - AC-TK-01.1 — Given khách ở RD-71b When gửi với tên trống hoặc chỉ có khoảng trắng, email sai định dạng, mật khẩu dưới 8 ký tự hoặc chưa tích ô xác nhận Then báo lỗi ngay tại ô đó ("Nhập tên của bạn." · "Email không đúng định dạng." · "Mật khẩu cần tối thiểu 8 ký tự." · "Bạn cần xác nhận đủ 18 tuổi và đồng ý điều khoản để tạo tài khoản.") và không tạo tài khoản.
  - AC-TK-01.2 — Given thông tin hợp lệ When bấm Tạo tài khoản Then tài khoản được tạo ở trạng thái "chưa xác minh", email xác minh được gửi, app mở RD-72.
  - AC-TK-01.3 — Given email đã có tài khoản When đăng ký Then app vẫn mở RD-72 như AC-TK-01.2, không tạo tài khoản mới, không đổi mật khẩu cũ, không đổi tên hiển thị cũ `[derived]`; email đó nhận thư báo đã có tài khoản kèm lối đăng nhập và đặt lại mật khẩu. (Sang chốt OQ-02 ngày 15/12)
  - AC-TK-01.4 — Given email hoặc mật khẩu sai When đăng nhập Then báo đúng một câu "Email hoặc mật khẩu không đúng.", không nói phần nào sai.
  - AC-TK-01.5 — Given đăng nhập đúng When tài khoản không bị khoá Then mở RD-01 Trang chủ.
  - AC-TK-01.6 — Given khách đăng ký bằng email thành công When vào Trang chủ Then tên đã bỏ khoảng trắng hai đầu là tên hiển thị của tài khoản và Trang chủ chào bằng tên đó.
  - AC-TK-01.7 — Given tên dài hơn giới hạn When gửi Then báo lỗi ngay tại ô tên và không tạo tài khoản. `[chờ xác nhận — OQ-28]`
- **Business rules áp dụng:** R-01.2, R-01.4, BR-03.
- **Phụ thuộc:** E-02 (gửi email).
- **Priority:** Must · SOW.
- **Nguồn:** F-01; UF-01; RD-71b, 71c, 71d; journal 2026-12-17-ten-hien-thi-dang-ky.md (tên hiển thị).

### FR-TK-02 — Đăng nhập bằng Google `[AT-RISK — E-01]`
- **Mô tả:** Khách chọn tài khoản Google. Lần đầu thì xác nhận đủ 18 tuổi và đồng ý điều khoản rồi mới tạo tài khoản. Lần sau vào thẳng Trang chủ.
- **Actor:** KH.
- **Input/Output:** Tài khoản Google được chọn → phiên đăng nhập; lần đầu thêm ô xác nhận. Tên hiển thị lấy từ tài khoản Google, không hỏi lại.
- **AC:**
  - AC-TK-02.1 — Given khách bấm Google When huỷ ở bước chọn tài khoản Then chỉ đóng, không báo lỗi.
  - AC-TK-02.2 — Given tài khoản Google chưa từng đăng ký When chọn Then mở RD-71h, phải tích ô xác nhận mới hoàn tất.
  - AC-TK-02.3 — Given tài khoản Google đã đăng ký When chọn Then mở Trang chủ.
  - AC-TK-02.4 — Given email Google trùng email đã đăng ký bằng mật khẩu When chọn Then `[chờ xác nhận — OQ-03]`.
  - AC-TK-02.5 — Given tài khoản Google chưa từng đăng ký When hoàn tất ở RD-71h Then tên hiển thị lấy từ tên của tài khoản Google, RD-71h không có ô tên. Tài khoản Google không có tên: `[chờ xác nhận — OQ-29]`.
- **Business rules áp dụng:** R-01.6.
- **Phụ thuộc:** E-01; FR-TK-01.
- **Priority:** Must · SOW.
- **Nguồn:** F-02; UF-01; RD-71g, 71h.

### FR-TK-03 — Xác minh email
- **Mô tả:** Tài khoản email mới nhận email có liên kết xác minh. Liên kết mở trang web báo đã xác minh. Chưa xác minh vẫn dùng app, nhưng danh sách chuyến và Cài đặt có dòng nhắc không đóng hẳn được, kèm nút gửi lại email.
- **Actor:** EU, WB.
- **Input/Output:** Bấm gửi lại → email xác minh mới. Mở liên kết → tài khoản "đã xác minh".
- **AC:**
  - AC-TK-03.1 — Given tài khoản chưa xác minh When mở danh sách chuyến hoặc Cài đặt Then thấy dòng nhắc kèm nút gửi lại email.
  - AC-TK-03.2 — Given dòng nhắc When bấm gửi lại Then gửi email mới và báo đã gửi tới email đó.
  - AC-TK-03.3 — Given liên kết xác minh hợp lệ When mở Then trang WB-01 báo đã xác minh, tài khoản chuyển "đã xác minh", dòng nhắc trong app tự mất.
  - AC-TK-03.4 — Given email đã xác minh rồi When mở lại liên kết Then báo "Email này đã được xác minh trước đó."
  - AC-TK-03.5 — Given liên kết hết hạn When mở Then `[chờ xác nhận — OQ-04]`.
- **Business rules áp dụng:** R-01.3, R-02.1.
- **Phụ thuộc:** E-02; FR-TK-01.
- **Priority:** Should · SOW.
- **Nguồn:** F-03; UF-02; RD-72, 72b, 72c, 72d, 39l.

### FR-TK-04 — Quên mật khẩu, đặt mật khẩu mới trên web
- **Mô tả:** Người dùng nhập email để nhận liên kết đặt lại. Mọi email đúng định dạng nhận cùng một câu trả lời. Liên kết mở trang web để đặt mật khẩu mới, rồi đăng nhập lại trong app.
- **Actor:** KH, WB.
- **Input/Output:** Email → câu chung "đã gửi liên kết". Liên kết + mật khẩu mới nhập hai lần → mật khẩu đổi.
- **AC:**
  - AC-TK-04.1 — Given email đúng định dạng bất kỳ When gửi Then hiện cùng một câu, dù email chưa đăng ký, là tài khoản Google hay chưa xác minh.
  - AC-TK-04.2 — Given email có tài khoản mật khẩu đã xác minh When gửi Then email đặt lại được gửi; các trường hợp khác không gửi gì.
  - AC-TK-04.3 — Given trang WB-02 When nhập mật khẩu mới dưới 8 ký tự hoặc hai ô không khớp Then báo lỗi tại ô, không đổi.
  - AC-TK-04.4 — Given liên kết đã dùng hoặc hết hạn When mở Then báo "Liên kết đặt lại mật khẩu đã hết hạn hoặc đã được dùng" kèm hướng dẫn xin liên kết mới.
  - AC-TK-04.5 — Given đặt mật khẩu mới thành công When xong Then mọi phiên đăng nhập cũ của tài khoản bị đóng. `[derived]`
  - AC-TK-04.6 — Given liên kết đặt lại mật khẩu được tạo When tính hạn dùng Then hết hạn sau thời hạn do OQ-04 chốt `[chờ xác nhận — OQ-04]`.
- **Business rules áp dụng:** R-02.2, R-02.3, BR-03.
- **Phụ thuộc:** E-02.
- **Priority:** Must · SOW.
- **Nguồn:** F-04; UF-02; RD-72e, 72g, 72h, 72i; journal mục 8.

### FR-TK-05 — Khoá đăng nhập, phiên hết hạn, tài khoản bị khoá
- **Mô tả:** Sai mật khẩu nhiều lần thì Firebase tạm khoá đăng nhập bằng mật khẩu; số lần và thời gian khoá do Firebase đặt, Backend không đếm (Sang chốt 23/12, theo staging). Phiên hết hạn thì về màn đăng nhập, đăng nhập lại thì trở về đúng màn đang dùng. Tài khoản bị quản trị viên khoá thì chỉ báo khoá sau khi đã đúng mật khẩu hoặc đúng tài khoản Google.
- **Actor:** KH, EU.
- **Input/Output:** Firebase báo tạm khoá (`auth/too-many-requests`) → báo khoá. Phiên hết hạn → RD-71f. Tài khoản bị khoá + đăng nhập đúng → RD-71i.
- **AC:**
  - AC-TK-05.1 — Given sai mật khẩu nhiều lần liên tiếp When Firebase báo tạm khoá Then báo "Bạn đã nhập sai mật khẩu nhiều lần. Đăng nhập bằng mật khẩu tạm khoá. Vui lòng thử lại sau." và không gửi tiếp cho tới khi Firebase cho đăng nhập lại. Số lần sai và thời gian khoá do Firebase đặt, app không tự đếm (Sang chốt 23/12, theo staging; bản trước: 5 lần, 15 phút).
  - AC-TK-05.2 — Given Firebase đang khoá đăng nhập bằng mật khẩu When đăng nhập bằng Google Then `[chờ xác nhận — OQ-05]`.
  - AC-TK-05.3 — Given phiên hết hạn When app gọi máy chủ Then mở RD-71f; đăng nhập lại xong trả về đúng màn đang dùng, bản đang sửa không mất.
  - AC-TK-05.4 — Given tài khoản bị khoá When đăng nhập sai mật khẩu Then báo như AC-TK-01.4, không lộ việc bị khoá.
  - AC-TK-05.5 — Given tài khoản bị khoá When đăng nhập đúng Then mở RD-71i, có lối gửi email hỗ trợ xin xem lại; không mở phiên.
- **Business rules áp dụng:** R-01.4, R-01.5, R-00.2, R-14.3.
- **Phụ thuộc:** FR-TK-01; FR-QT-81.
- **Priority:** Must · SOW.
- **Nguồn:** F-05; UF-00, UF-01; RD-71e, 71f, 71i; journal mục 17, 18.

### FR-TK-06 — Hướng dẫn lần đầu
- **Mô tả:** Lần đầu mở app hiện 3 trang hướng dẫn (tạo chuyến đi, ba phương án, thông tin thiếu), bỏ qua được. Đã xem hoặc bỏ qua thì không tự hiện lại. Xem lại từ Cài đặt, xem xong quay về Cài đặt.
- **Actor:** KH, EU.
- **Input/Output:** Lần mở đầu tiên → RD-70; Xong hoặc Bỏ qua → cờ "đã xem" lưu trên máy.
- **AC:**
  - AC-TK-06.1 — Given máy chưa có cờ "đã xem" When mở app Then hiện RD-70 trước màn chào.
  - AC-TK-06.2 — Given đang ở trang bất kỳ When bấm Bỏ qua Then lưu cờ "đã xem" và mở màn chào.
  - AC-TK-06.3 — Given đã có cờ "đã xem" When mở app Then không hiện hướng dẫn.
  - AC-TK-06.4 — Given Cài đặt When bấm "Xem lại hướng dẫn" Then mở RD-70; xong quay về Cài đặt.
- **Business rules áp dụng:** R-01.1.
- **Phụ thuộc:** —
- **Priority:** Should · SOW.
- **Nguồn:** F-06; UF-01; RD-70, 70d; rule 02 (cờ không nhạy cảm lưu ở bộ nhớ thường).

### FR-TK-07 — Hồ sơ du lịch
- **Mô tả:** Người dùng lưu sở thích, phong cách (Tiết kiệm · Cân bằng · Thoải mái), phương tiện đi xa và đi gần, ngân sách thường dùng, tuổi. Mọi trường bỏ trống được, xoá được từng mục. Chuyến mới không chọn riêng thì lấy mặc định từ hồ sơ và ghi rõ là lấy từ hồ sơ.
- **Actor:** EU.
- **Input/Output:** Các trường hồ sơ → hồ sơ lưu; tạo chuyến → giá trị mặc định kèm nhãn "từ hồ sơ".
- **AC:**
  - AC-TK-07.1 — Given hồ sơ trống When lưu Then lưu được, không bắt buộc trường nào.
  - AC-TK-07.2 — Given nhập tuổi ngoài khoảng 18 tới 120 When lưu Then báo "Tuổi không hợp lệ." Giới hạn trên chính thức `[chờ xác nhận — OQ-06]`.
  - AC-TK-07.3 — Given đang sửa chưa lưu When bấm quay lại Then hỏi trước khi bỏ thay đổi (RD-73f).
  - AC-TK-07.4 — Given hồ sơ có ngân sách và phương tiện When tạo chuyến mới không chọn riêng Then chuyến dùng giá trị hồ sơ và ghi "lấy từ hồ sơ" (RD-73g).
  - AC-TK-07.5 — Given chuyến đã chọn riêng When hồ sơ đổi Then chuyến giữ giá trị riêng. `[derived]`
- **Business rules áp dụng:** R-01.7, R-04.1.
- **Phụ thuộc:** —
- **Priority:** Must · SOW.
- **Nguồn:** F-07; UF-01, UF-04; RD-73, 73b–73g.

### FR-TK-08 — Xoá tài khoản (app và web)
- **Mô tả:** Xoá trong app qua 2 bước, không hỏi mật khẩu, không bắt gõ chữ xác nhận. Màn đầu nói rõ dữ liệu xoá ngay, dữ liệu xoá trong tối đa 30 ngày, và chuyến nào chuyển cho người đi cùng. Máy chủ xoá xong mới đóng phiên và về màn chào. Người không còn cài app xoá trên web bằng email và liên kết xác nhận.
- **Actor:** EU (app), WB (web).
- **Input/Output:** App: 2 lần xác nhận → tài khoản xoá, phiên đóng. Web: email → câu chung; liên kết xác nhận → tài khoản xoá.
- **AC:**
  - AC-TK-08.1 — Given EU mở RD-74 When có chuyến mình tạo có Người sửa Then màn có mục "Chuyển cho người đi cùng" ghi số chuyến; chuyến không có Người sửa ghi người đi cùng cũng mất chuyến đó; chuyến của người khác không đếm vào số bị xoá.
  - AC-TK-08.2 — Given đã xác nhận lần hai When máy chủ đang xoá Then hộp thoại không đóng được tới khi xong.
  - AC-TK-08.3 — Given xoá xong When về màn chào Then báo "Tài khoản của bạn đã được xoá."; email này đăng ký lại được thành tài khoản mới không có dữ liệu cũ.
  - AC-TK-08.4 — Given trang WB-03 When nhập email bất kỳ đúng định dạng Then hiện cùng một câu; email có tài khoản nhận liên kết xác nhận dùng được trong 24 giờ.
  - AC-TK-08.5 — Given liên kết xác nhận hợp lệ When bấm Xoá tài khoản Then tài khoản xoá như trong app.
  - AC-TK-08.6 — Given tài khoản đã xoá When người khác xem tin nhắn cũ trong nhóm Then tên hiện "Người dùng đã xoá".
- **Business rules áp dụng:** R-13.4, R-13.5, R-13.6, BR-03, BR-04.
- **Phụ thuộc:** E-02; FR-CD-45.
- **Priority:** Must · SOW.
- **Nguồn:** F-08; UF-13; RD-74, 74b–74h; journal mục 8, 9, 31; rule 00 §D.

### FR-TK-09 — Đăng xuất
- **Mô tả:** Đăng xuất từ Cài đặt. Còn thay đổi chưa gửi lên máy chủ thì báo trước, không để mất ngầm.
- **Actor:** EU.
- **Input/Output:** Bấm Đăng xuất → phiên đóng trên máy này, dữ liệu phiên xoá khỏi máy.
- **AC:**
  - AC-TK-09.1 — Given không có thay đổi chờ gửi When bấm Đăng xuất và xác nhận Then phiên đóng, mở RD-39p rồi màn chào.
  - AC-TK-09.2 — Given còn thay đổi chờ gửi When bấm Đăng xuất Then báo trước khi đóng phiên, không bỏ ngầm các thay đổi đó.
  - AC-TK-09.3 — Given đăng xuất xong When mở lại app Then không còn token; dữ liệu chuyến đã tải trước của tài khoản này bị xoá khỏi máy. `[derived]`
- **Business rules áp dụng:** R-13.3.
- **Phụ thuộc:** FR-TK-13.
- **Priority:** Must · SOW.
- **Nguồn:** F-09; UF-13; RD-39o, 39p.

### FR-TK-10 — Quyền riêng tư
- **Mô tả:** Màn Quyền riêng tư gom: bật tắt gửi báo cáo lỗi, quyền vị trí (chỉ khi đang dùng app), ghi nhớ của La Cà, người đã chặn, chính sách quyền riêng tư và điều khoản mở ngay trong app, lối xoá tài khoản.
- **Actor:** EU; KH (chỉ đọc chính sách và điều khoản).
- **Input/Output:** Công tắc → cài đặt lưu; trang chính sách, điều khoản → nội dung đọc trong app.
- **AC:**
  - AC-TK-10.1 — Given công tắc "Gửi báo cáo lỗi" tắt When app gặp lỗi Then không gửi báo cáo lỗi lên dịch vụ crash.
  - AC-TK-10.2 — Given quyền vị trí đang bật When bấm "Ngừng dùng vị trí" Then app ngừng dùng vị trí, các tính năng khác vẫn chạy.
  - AC-TK-10.3 — Given bất kỳ lúc nào When app không mở Then app không dùng vị trí; app không xin quyền vị trí nền. Nhắc 30 phút trước hoạt động vẫn chạy theo giờ trong lịch, không đo từ chỗ đang đứng. (Sang chốt OQ-07 ngày 15/12)
  - AC-TK-10.4 — Given KH ở màn đăng ký When bấm chính sách hoặc điều khoản Then mở trong app, không cần đăng nhập.
- **Business rules áp dụng:** R-09.1.
- **Phụ thuộc:** E-07; FR-LT-38 (ghi nhớ); FR-KP-71 (chặn).
- **Priority:** Must · SOW.
- **Nguồn:** F-10; UF-13; RD-47, 47d, 47g, 47h.

### FR-TK-11 — Tiền tệ hiển thị, giao diện tối
- **Mô tả:** Người dùng chọn tiền tệ hiển thị và bật giao diện tối. App chỉ có tiếng Việt, không có chọn ngôn ngữ. Tiền tệ khác VND là số quy đổi ước tính ở lớp hiển thị; dữ liệu và ô nhập vẫn là đồng.
- **Actor:** EU.
- **Input/Output:** Lựa chọn → cài đặt lưu, giao diện đổi ngay.
- **AC:**
  - AC-TK-11.1 — Given chọn tiền tệ khác VND When xem chi phí Then số hiện theo tiền đã chọn kèm ghi chú là số quy đổi ước tính; ô nhập tiền vẫn nhận đồng.
  - AC-TK-11.2 — Given đang hiển thị tiền khác VND When lưu chi tiêu Then giá trị lưu là đồng, không lưu số đã quy đổi. `[derived]`
  - AC-TK-11.3 — Given mở Cài đặt When tìm mục ngôn ngữ Then không có; mọi chuỗi giao diện là tiếng Việt. (Sang chốt OQ-08 ngày 15/12, theo rule 02)
  - AC-TK-11.4 — Given chọn tiền tệ khác VND When quy đổi để hiển thị Then dùng nguồn tỷ giá và tần suất cập nhật do OQ-09 chốt `[chờ xác nhận — OQ-09]`.
- **Business rules áp dụng:** —
- **Phụ thuộc:** E-10.
- **Priority:** Could · Cần CR.
- **Nguồn:** F-11; RD-39b, 39c, 39d.

### FR-TK-12 — Chọn loại thông báo
- **Mô tả:** Mỗi loại thông báo một công tắc, chia ba nhóm: Trên đường đi (Nhắc lịch 30 phút trước mỗi hoạt động · Trễ giờ và thời tiết), Đi cùng nhau (Lời mời và yêu cầu · Thay đổi trong chuyến · Tin nhắn), Cộng đồng (Người theo dõi và bài mới).
- **Actor:** EU.
- **Input/Output:** Công tắc → cài đặt thông báo lưu ở máy chủ.
- **AC:**
  - AC-TK-12.1 — Given loại X tắt When có sự kiện loại X Then không gửi thông báo đẩy loại X; hộp thông báo trong app vẫn ghi. `[derived]`
  - AC-TK-12.2 — Given chưa cấp quyền thông báo của máy When bật công tắc đầu tiên Then mới hỏi quyền (RD-05f).
  - AC-TK-12.3 — Given người dùng từ chối quyền When xem RD-39 Then dòng Thông báo ghi "Đang tắt".
- **Business rules áp dụng:** R-13.1, R-09.3.
- **Phụ thuộc:** E-03; FR-KP-77.
- **Priority:** Should · SOW.
- **Nguồn:** F-12; UF-13; RD-39e, 05f.

### FR-TK-13 — Dùng khi mất mạng
- **Mô tả:** Người dùng tải trước từng chuyến để xem khi mất mạng. Thay đổi lúc mất mạng xếp hàng theo thao tác, có mạng thì tự gửi. Người khác đã lưu lịch trong lúc mất mạng (khác `version` của lịch, NFR-13) thì không gửi đè: tải bản mới, báo người dùng những thay đổi chưa gửi được để làm lại nếu vẫn muốn. Phần cần mạng thì báo rõ.
- **Actor:** EU.
- **Input/Output:** Tải trước → bản lưu trên máy có thời điểm tải. Thao tác lúc mất mạng → hàng đợi. Có mạng → gửi; xung đột → tải bản mới, liệt kê thay đổi chưa gửi được (RD-39h), không ghi đè.
- **AC:**
  - AC-TK-13.1 — Given chuyến đã tải trước When mất mạng Then xem và sửa được; danh sách chuyến ghi rõ chuyến nào dùng được (RD-39i).
  - AC-TK-13.2 — Given đang mất mạng When mở phần cần mạng (AI, Khám phá) Then hiện RD-39k, không hiện lỗi chung.
  - AC-TK-13.3 — Given hàng đợi có thay đổi When có mạng lại Then gửi theo đúng thứ tự thao tác, mỗi thao tác giữ khoá chống trùng.
  - AC-TK-13.4 — Given người khác đã lưu lịch sau lần mình tải (khác `version` của lịch, NFR-13) When gửi hàng đợi Then không gửi đè: tải bản mới nhất, dừng các thao tác còn trong hàng đợi của chuyến đó, hiện RD-39h liệt kê những thay đổi chưa gửi được để người dùng làm lại trên bản mới nếu vẫn muốn; không tự chọn (AC-LT-25.7; Sang chốt 23/12, theo staging; bản trước: chọn bản giữ).
  - AC-TK-13.5 — Given bản lưu trên máy When lưu Then được mã hoá (journal mục 9).
- **Business rules áp dụng:** R-00.4, R-07.6.
- **Phụ thuộc:** FR-CD-47.
- **Priority:** Should · SOW.
- **Nguồn:** F-13; UF-00; RD-39f–39k; journal mục 9.

### FR-TK-15 — Góp ý và báo lỗi
- **Mô tả:** Người dùng chọn Góp ý hoặc Báo lỗi, nhập nội dung tối đa 1000 ký tự rồi gửi. App tự gửi kèm phiên bản app, đời máy, phiên bản Android và màn đang mở; không gửi vị trí. Không có kênh trả lời trong app.
- **Actor:** EU.
- **Input/Output:** Loại, nội dung, thông tin máy → một mục ở hàng AD-09.
- **AC:**
  - AC-TK-15.1 — Given nội dung trống When xem nút Gửi Then nút bị khoá.
  - AC-TK-15.2 — Given gửi thành công When xong Then đóng bảng, báo "Đã gửi. Cảm ơn bạn đã góp ý".
  - AC-TK-15.3 — Given bảng đang mở When đọc Then thấy dòng báo gửi kèm thông tin máy, không gửi vị trí.
  - AC-TK-15.4 — Given AD đánh dấu đã xử lý When xong Then người gửi không nhận thông báo.
- **Business rules áp dụng:** R-13.2, R-14.9.
- **Phụ thuộc:** FR-QT-85.
- **Priority:** Should · SOW.
- **Nguồn:** F-15; UF-13; RD-39n; journal mục 23, 26.

### FR-TK-91 — Tài khoản số điện thoại
- **Mô tả:** Người dùng nhập số điện thoại Việt Nam vào cùng ô với email để đăng ký, đăng nhập, đặt lại mật khẩu. Mã SMS chứng minh người dùng giữ số, chỉ gửi lúc đăng ký và quên mật khẩu; đăng nhập dùng số và mật khẩu.
- **Actor:** KH, EU.
- **Input/Output:** Số + mật khẩu + tên + đồng ý điều khoản + mã SMS → tài khoản và phiên. Số + mật khẩu → phiên.
- **AC:**
  - AC-TK-91.1 — Given số Việt Nam đúng định dạng và các ô hợp lệ When bấm Tạo tài khoản Then gửi mã SMS và mở RD-71j; số nước ngoài báo "Hiện chỉ hỗ trợ số điện thoại Việt Nam."
  - AC-TK-91.2 — Given mã đúng When tạo tài khoản xong Then vào Trang chủ, không có bước xác minh email.
  - AC-TK-91.3 — Given số đã có tài khoản When chưa nhập đúng mã Then app không cho biết; nhập đúng mã thì báo và mở Đăng nhập điền sẵn số.
  - AC-TK-91.4 — Given tài khoản số When đăng nhập Then không gửi SMS; sai mật khẩu 5 lần liên tiếp thì máy chủ khoá 15 phút.
  - AC-TK-91.5 — Given vừa gửi mã When chưa đủ 60 giây Then không gửi lại được.
  - AC-TK-91.6 — Given quên mật khẩu When nhập số và đúng mã Then đặt mật khẩu mới ngay trong app; số chưa có tài khoản thì báo sau khi đúng mã.
  - AC-TK-91.7 — Given đặt mật khẩu mới xong When máy khác đang đăng nhập tài khoản đó Then máy khác phải đăng nhập lại.
  - AC-TK-91.8 — Given tài khoản số When mở Cài đặt Then hiện số dạng che, ví dụ 090•••4567.
- **Business rules áp dụng:** R-00.2, BR-03.
- **Phụ thuộc:** E-01; FR-TK-01; dịch vụ gửi SMS của Firebase (BLOCKERS B-38).
- **Priority:** Should · Cần CR.
- **Nguồn:** F-91; ADR-E06 sửa 16/12/2026; `account-api.md` v1.2 §2.11–2.13; Sang chốt 30/12/2026 (journal 2026-12-30-phieu-so-dien-thoai).

### FR-TK-92 — Email liên hệ
- **Mô tả:** Tài khoản số điện thoại thêm, đổi, gỡ và xác minh một email liên hệ ở Cài đặt. Email này không dùng để đăng nhập.
- **Actor:** EU có tài khoản số điện thoại.
- **Input/Output:** Email → email liên hệ chưa xác minh và một thư xác minh.
- **AC:**
  - AC-TK-92.1 — Given tài khoản email hoặc Google When mở Cài đặt Then không có mục email liên hệ.
  - AC-TK-92.2 — Given email đúng định dạng When lưu Then hiện email với nhãn chưa xác minh và gửi thư xác minh.
  - AC-TK-92.3 — Given email đã dùng cho tài khoản khác When lưu Then báo "Email này đã được dùng cho tài khoản khác.", giữ email cũ.
  - AC-TK-92.4 — Given đã có email liên hệ When gỡ Then Cài đặt trở về trạng thái chưa có email liên hệ.
  - AC-TK-92.5 — Given thêm, đổi hoặc gỡ email liên hệ When xong Then người dùng vẫn đang đăng nhập `[chờ xác nhận — BLOCKERS B-39]`.
- **Phụ thuộc:** FR-TK-91; E-02.
- **Priority:** Should · Cần CR.
- **Nguồn:** F-92; `account-api.md` v1.2 §2.14, §2.15; Sang chốt 30/12/2026 (cùng journal).

### Nhóm B · Lên lịch bằng AI (FR-AI)

### FR-AI-16 — Kể một câu rồi lên lịch với AI
- **Mô tả:** Ở Trang chủ, người dùng kể chuyến đi bằng một câu, chọn tuỳ ý số ngày, số người, ngân sách, rồi bấm "Lên lịch với AI". App tạo chuyến từ câu kể và gửi lên máy chủ. Thẻ "Thử một ý tưởng" điền sẵn câu kể, số ngày, số người.
- **Actor:** EU.
- **Input/Output:** Câu kể (bắt buộc); số ngày (1 ngày tới 5 ngày, 1 tuần); số người (Một mình, 2 người, Nhóm bạn, Cả nhà); ngân sách (số tiền VND cho cả chuyến, nhập tay hoặc chạm gợi ý 1, 3, 5, 10, 20 triệu; bỏ trống được) → chuyến mới và một lượt lên lịch đang chạy.
- **AC:**
  - AC-AI-16.1 — Given ô kể trống When ở Trang chủ Then nút "Lên lịch với AI" mờ, không bấm được.
  - AC-AI-16.2 — Given chạm một thẻ ý tưởng Then câu kể, số ngày, số người điền theo thẻ, trang cuộn lên ô kể; chưa gửi gì.
  - AC-AI-16.3 — Given đang chọn một mục trong bảng chọn When chạm lại đúng mục đó Then bỏ chọn, ô trở về nhãn mặc định ("Mấy ngày" · "Mấy người" · "Ngân sách").
  - AC-AI-16.4 — Given còn lượt When bấm "Lên lịch với AI" Then trừ một lượt, tạo chuyến, mở RD-61; ô kể và ba lựa chọn về trống. Tạm thời (Sang chốt 31/12, thay câu chốt 24/12; staging chưa có `from-narrative`, B-14): mở RD-28 hỏi chung và gửi ngay "Lên lịch" cộng câu kể, số ngày, số người, ngân sách đã chọn; chưa tạo chuyến, chưa tạo lượt lên lịch. La Cà gom đủ nơi đến, ngày, ngân sách thì mở RD-31 điền sẵn (TASK-210). Máy chủ nhận câu thì ô kể và ba lựa chọn về trống; gửi không được thì giữ nguyên.
  - AC-AI-16.5 — Given chuyến khác đang có lượt chạy When bấm Then vẫn tạo chuyến mới và chạy lượt mới như AC-AI-16.4: mỗi chuyến chỉ một lượt chạy một lúc, các chuyến khác nhau không chặn nhau (R-03.1; Sang chốt 23/12, theo staging; bản trước: một lượt mỗi người).
  - AC-AI-16.6 — Bỏ 23/12 (Sang chốt): không có hạn mức AI theo ngày, bỏ RD-01u.
  - AC-AI-16.7 — Given chưa chọn số người When gửi Then hỏi số người một lần như RD-31m; bỏ qua thì chi phí ghi "tạm tính 1 người" (R-03.2). Tạm thời: không hỏi số người, câu gửi La Cà chỉ có phần đã chọn (Sang chốt 31/12).
  - AC-AI-16.8 — Given câu kể không nhận ra điểm đến nào ở Việt Nam When gửi Then AI tự chọn điểm đến hợp với câu kể; mỗi phương án ghi rõ điểm đến đã chọn, chuyến lấy điểm đến của phương án được chọn. (Sang chốt OQ-16 ngày 15/12) Tạm thời: câu kể vẫn gửi cho La Cà ở RD-28 (Sang chốt 31/12).
- **Business rules áp dụng:** R-03.1, R-03.2, R-03.3.
- **Phụ thuộc:** E-04; FR-AI-19.
- **Priority:** Must · SOW.
- **Nguồn:** F-16; UF-03; RD-01, 01s, 01t, 01u; man-01.

### FR-AI-17 — Tự điền thông tin chuyến
- **Mô tả:** Từ RD-31n chọn "Tự điền thông tin". Bắt buộc: 1 tới 5 điểm đến theo thứ tự đi, ngày đi và về, ngân sách cả chuyến. Tuỳ chọn: số người, giờ đi và về, sở thích, phương tiện đi xa và đi gần; để trống thì lấy từ hồ sơ du lịch. Lưu để lên lịch sau, hoặc lên lịch với AI ngay.
- **Actor:** EU.
- **Input/Output:** Thông tin chuyến → chuyến "Chưa có lịch trình", hoặc chuyến kèm một lượt lên lịch đang chạy.
- **AC:**
  - AC-AI-17.1 — Given đã chọn 5 điểm đến When chọn thêm Then báo "Chọn tối đa 5 điểm đến." và không thêm.
  - AC-AI-17.2 — Given số điểm đến nhiều hơn số ngày Then báo "Số điểm đến không được nhiều hơn số ngày của chuyến đi (N ngày)." ngay dưới hàng điểm đến; không lưu, không lên lịch được.
  - AC-AI-17.3 — Given chọn ngày trên lịch tháng When ngày về cách ngày đi quá 13 ngày Then không nhận ngày về đó: chuyến dài tối đa 14 ngày.
  - AC-AI-17.4 — Given chuyến đi trong ngày When giờ về không sau giờ đi Then báo "Đi trong ngày thì giờ về phải sau giờ đi." và không nhận.
  - AC-AI-17.5 — Given thiếu điểm đến, ngày hoặc ngân sách Then nút "Lên lịch với AI" mờ và không có nút lưu.
  - AC-AI-17.6 — Given đủ thông tin bắt buộc When bấm "Lưu, lên lịch sau" Then chuyến lưu với nhãn "Chưa có lịch trình", mở Chuyến đi của tôi, báo "Đã lưu chuyến đi" (R-04.3). `[derived]`
  - AC-AI-17.7 — Given đủ thông tin bắt buộc When bấm "Lên lịch với AI" Then đi như AC-AI-16.4 tới 16.7, kiểm số người.
  - AC-AI-17.8 — Given đã nhập mà chưa lưu When bấm quay lại Then hỏi "Bỏ thông tin vừa nhập?" (Ở lại · Bỏ).
  - AC-AI-17.9 — Given trường tuỳ chọn để trống When tạo chuyến mới Then sở thích hiện theo hồ sơ du lịch (R-04.1); không có trong hồ sơ thì ghi "Chưa chọn".
- **Business rules áp dụng:** R-01.7, R-04.1, R-04.3.
- **Phụ thuộc:** FR-TK-07; FR-AI-16; E-06 (danh sách nơi).
- **Priority:** Must · SOW.
- **Nguồn:** F-17; UF-04; RD-31, 31b–31e, 31h, 31m, 31n; man-31.

### FR-AI-18 — So thứ tự điểm đến
- **Mô tả:** Chuyến từ 2 điểm đến có dòng "Thứ tự điểm đến" kèm tổng giờ di chuyển. Mở ra thì so thứ tự hiện tại với thứ tự đề xuất có tổng giờ ngắn nhất; người dùng chọn đề xuất hoặc tự xếp.
- **Actor:** EU.
- **Input/Output:** Danh sách điểm đến → tổng giờ di chuyển của từng cách xếp; thứ tự được chọn.
- **AC:**
  - AC-AI-18.1 — Given chuyến chỉ có 1 điểm đến Then không có dòng "Thứ tự điểm đến", thẻ điểm đến không đánh số.
  - AC-AI-18.2 — Given 2 điểm đến trở lên Then giờ di chuyển là ước tính theo phương tiện giữa các thành phố đã chọn, làm tròn 15 phút; chưa chọn thì tính theo ô tô cá nhân. Ô tô cá nhân, xe khách ghi "ước tính theo đường bộ"; máy bay ghi "ước tính theo máy bay"; tàu hoả ghi "ước tính theo tàu hoả" (R-04.2).
  - AC-AI-18.3 — Given thứ tự đang có đã ngắn nhất, kể cả khi đi ngược lại bằng giờ Then đề xuất giữ nguyên thứ tự đang có.
  - AC-AI-18.4 — Given có nơi không có toạ độ Then tổng giờ ghi "chưa xác định" và đề xuất giữ nguyên thứ tự.
  - AC-AI-18.5 — Given chọn đề xuất hoặc tự xếp When bấm dùng Then thứ tự điểm đến của chuyến đổi theo; không gọi AI. `[derived]`
- **Business rules áp dụng:** R-04.2, BR-01.
- **Phụ thuộc:** E-06 (toạ độ nơi).
- **Priority:** Should · SOW.
- **Nguồn:** F-18; UF-04; RD-31f, 31g; man-31.

### FR-AI-19 — Chờ AI lên lịch
- **Mô tả:** Màn chờ cho thấy AI đang làm gì. Người dùng thu nhỏ được, AI vẫn chạy; xong thì tự mở màn chọn hoặc báo. Không có nút Huỷ. AI lỗi hoặc quá 60 giây thì dừng và cho thử lại.
- **Actor:** EU, SYS.
- **Input/Output:** Mã lượt → trạng thái lượt (đang chạy · có phương án · bị bỏ · lỗi).
- **AC:**
  - AC-AI-19.1 — Given vừa gửi When máy chủ nhận Then trả `202` kèm mã lượt; app hỏi trạng thái 2 giây một lần; mở lại chuyến thì đọc trạng thái từ máy chủ (R-03.3).
  - AC-AI-19.2 — Given đang chạy Then màn chờ kể lần lượt việc AI làm, không ghi phần trăm, có dòng "Thường chưa tới một phút. Bạn cứ lướt app, xong mình báo."
  - AC-AI-19.3 — Given đang chạy When bấm thu nhỏ Then về Trang chủ, AI chạy tiếp, dòng chuyến ghi "AI đang lên lịch trình" (R-03.4).
  - AC-AI-19.4 — Given xong khi người dùng còn ở màn chờ Then màn ghi "Có {n} phương án cho bạn", máy chủ không trả số phương án thì ghi "Đã có phương án cho bạn", rồi tự mở RD-62 (R-03.7).
  - AC-AI-19.5 — Given xong khi người dùng ở màn khác Then không tự mở; dòng chuyến đổi thành "Có 3 phương án, chọn một" và có thông báo "<tên chuyến>: đã có 3 phương án".
  - AC-AI-19.6 — Bỏ 24/12 (Sang chốt): người dùng không huỷ được lượt đang chạy; RD-61 không có nút Huỷ, không dựng khung RD-61d, 61e.
  - AC-AI-19.7 — Given AI lỗi hoặc chạy quá 60 giây Then máy chủ dừng lượt; RD-61f ghi "Chưa lên được lịch trình", có nút Thử lại và Về Trang chủ (R-03.6).
  - AC-AI-19.8 — Given lỗi khi đã thu nhỏ Then dòng chuyến ở Trang chủ đổi thành "Chưa lên được lịch trình" và có thông báo (RD-61g).
  - AC-AI-19.9 — Given ở RD-61f When bấm Thử lại Then chạy một lượt mới như AC-AI-16.4.
  - AC-AI-19.10 — Given đang chạy When thông tin chuyến bị đổi (FR-AI-23) Then lượt đó bị bỏ, kết quả của nó không tính (R-03.12). (Sang chốt OQ-20 ngày 15/12)
  - AC-AI-19.11 — Given chuyến bị xoá trong lúc chờ Then kết quả của lượt bị bỏ, không có thông báo.
- **Business rules áp dụng:** R-03.3 → R-03.7, R-03.12.
- **Phụ thuộc:** E-04, E-03 (thông báo).
- **Priority:** Must · SOW.
- **Nguồn:** F-19; UF-03; RD-61, 61b–61g; man-61; journal mục 25.

### FR-AI-20 — So sánh 3 phương án và chọn
- **Mô tả:** Ba phương án trên một màn, theo thứ tự máy chủ trả. Chạm mở một phương án, hai cái còn lại vẫn thấy tên và chi phí. Xem và chỉnh từng ngày trước khi chọn. Chọn thì phương án đó thành lịch trình của chuyến, hai cái kia không lưu. Không có lịch đúng hết yêu cầu thì máy chủ trả một phương án thay thế kèm từng điểm vi phạm.
- **Actor:** EU.
- **Input/Output:** Lượt có phương án → lịch trình của chuyến.
- **AC:**
  - AC-AI-20.1 — Given mở RD-62 Then ba phương án theo đúng thứ tự máy chủ trả, phương án đầu mở sẵn; mỗi thẻ có tên kiểu đi, ước tính chi phí, tóm tắt tới 3 ngày đầu.
  - AC-AI-20.2 — Given hiện chi phí Then ghi "Ước tính X cho N người"; chưa có số người thì theo nhãn "tạm tính 1 người" (BR-01). Thiếu giá thì thêm "Ước tính chưa gồm …"; vượt ngân sách thì "Vượt ngân sách của bạn X"; chuyến hơn 3 ngày thì "Còn N ngày nữa".
  - AC-AI-20.3 — Given bấm "Xem và chỉnh" Then mở RD-63e; phần đã chỉnh hiện lại trên thẻ phương án và đi theo phương án khi được chọn (R-03.8).
  - AC-AI-20.4 — Given bấm Chọn Then hỏi "Chọn “<tên>”?" kèm "Phương án này sẽ thành lịch trình của chuyến đi. Hai phương án còn lại sẽ không được lưu." (Xem lại · Chọn).
  - AC-AI-20.5 — Given đồng ý Then phương án thành lịch trình của chuyến, mở RD-63; hai phương án kia bị xoá (R-03.8).
  - AC-AI-20.6 — Given đóng RD-62 khi chưa chọn Then chuyến chưa có lịch về Trang chủ, phương án vẫn chờ ở dòng "Có 3 phương án, chọn một"; chuyến đang lên lịch lại thì giữ lịch đang dùng. Phương án chờ giữ bao lâu `[chờ xác nhận — OQ-17]`.
  - AC-AI-20.7 — Given máy chủ trả phương án thay thế (R-03.11) Then màn ghi "Lịch gần nhất" và "Chưa có lịch đúng hết yêu cầu", thẻ có nhãn "Phương án thay thế", dòng "N chỗ chưa đúng yêu cầu" và liệt kê từng vi phạm (vd "Ngày 2: … đóng cửa lúc 17:00, lịch xếp tới 17:30").
  - AC-AI-20.8 — Given chọn phương án thay thế Then câu hỏi lại ghi "Phương án này sẽ thành lịch trình của chuyến đi, kể cả những chỗ chưa đúng yêu cầu. Bạn chỉnh lại lúc nào cũng được."
- **Business rules áp dụng:** R-03.8, R-03.11, R-05.9, BR-01.
- **Phụ thuộc:** FR-AI-19; nhóm C (sửa lịch ở RD-63e).
- **Priority:** Must · SOW.
- **Nguồn:** F-20; UF-03; RD-62, 62b, 62e, 63e; man-62.

### FR-AI-21 — Báo phương án không phù hợp
- **Mô tả:** Mỗi thẻ phương án có nút cờ để báo phương án chưa ổn, kèm lý do. Báo chỉ để ghi nhận, không đổi gì.
- **Actor:** EU.
- **Input/Output:** Phương án, lý do → bản ghi báo phương án.
- **AC:**
  - AC-AI-21.1 — Given bấm cờ Then mở RD-62c "Phương án này chưa ổn?" với dòng "Báo để AI đề xuất tốt hơn. Phương án và lịch trình của bạn không bị thay đổi.", ô lý do và nút "Gửi báo cáo".
  - AC-AI-21.2 — Given ô lý do trống When gửi Then `[chờ xác nhận — OQ-18]` (RD-62c ghi "không bắt buộc"; F-21 ghi "kèm lý do").
  - AC-AI-21.3 — Given đã gửi Then cờ của phương án đó tắt, đọc là "Đã báo phương án này"; không báo lần hai trên cùng phương án.
  - AC-AI-21.4 — Given đã gửi Then không lên lịch lại, không đổi phương án nào (R-03.9).
- **Business rules áp dụng:** R-03.9.
- **Phụ thuộc:** FR-AI-20.
- **Priority:** Should · SOW.
- **Nguồn:** F-21; UF-03; RD-62c; man-62.

### FR-AI-22 — Lên lịch lại
- **Mô tả:** Chưa ưng ba phương án, hoặc muốn đổi lịch đã lưu, người dùng chọn điều muốn đổi và lên lịch lại. Nơi đã cố định giữ nguyên chỗ. Dùng một lượt.
- **Actor:** EU, chỉ Chủ chuyến (Sang chốt OQ-19 ngày 15/12).
- **Input/Output:** Điều muốn đổi, nơi cố định → lượt lên lịch mới, kết quả là ba phương án mới.
- **AC:**
  - AC-AI-22.1 — Given bấm "Chưa ưng? Lên lịch lại" ở RD-62 hoặc lên lịch lại ở RD-63 Then mở "Bạn muốn đổi gì?" với các mục chọn nhiều (Thong thả hơn · Ít di chuyển · Tiết kiệm hơn · Nhiều món ngon · Nhiều nơi ngoài trời) và ô "Hoặc kể thêm cho AI". Tạm bỏ (Sang chốt 24/12, theo staging: `plan-jobs` chưa nhận mong muốn): thay bằng hộp hỏi lại "Lên lịch lại?", không có mục chọn và ô kể thêm.
  - AC-AI-22.2 — Given chuyến có nơi đã cố định Then bảng ghi "Giữ nguyên A, B và N nơi khác."; lượt mới giữ những nơi đó đúng ngày và giờ (R-03.10, R-05.3).
  - AC-AI-22.3 — Given mở từ lịch đã lưu Then ghi "Lịch đang dùng chỉ đổi khi bạn chọn phương án mới."; mở từ RD-62 thì ghi "Kết quả mới sẽ thay ba phương án này." Tạm thời, mở từ RD-62 thì hộp ghi "AI sẽ làm kết quả mới thay {N} phương án này. Khi AI bắt đầu, các phương án cũ không xem lại được." (Sang chốt 24/12, theo staging).
  - AC-AI-22.4 — Given còn lượt When gửi Then trừ một lượt, sang FR-AI-19; ba phương án cũ và các lần báo trên chúng bị bỏ.
  - AC-AI-22.5 — Bỏ 23/12 (Sang chốt): không có hạn mức AI theo ngày, bỏ RD-62f.
  - AC-AI-22.6 — Given chuyến này đang có lượt chạy (vd Chủ chuyến vừa gửi từ máy khác) When gửi Then báo "AI đang lên lịch cho chuyến này. Bạn đợi một chút nhé", mở lượt đang chạy, không trừ lượt (R-03.1; Sang chốt 23/12, theo staging).
  - AC-AI-22.7 — Given người dùng là Người sửa hoặc Người xem Then không có nút lên lịch lại. (OQ-19)
- **Business rules áp dụng:** R-03.1, R-03.10, R-05.3.
- **Phụ thuộc:** FR-AI-19; nhóm C (cố định hoạt động).
- **Priority:** Must · SOW.
- **Nguồn:** F-22; UF-03; RD-62d, 62f, 63d; man-62.

### FR-AI-23 — Sửa chuyến đã có lịch
- **Mô tả:** Sửa thông tin chuyến không tự đổi lịch trình. Đổi điểm đến hoặc ngày khi đã có lịch thì cảnh báo trước khi lưu, lưu xong gắn "chưa khớp". Còn phương án chờ chọn hoặc lượt đang chạy thì hỏi trước khi bỏ.
- **Actor:** EU, chỉ Chủ chuyến. Người sửa và Người xem không sửa được thông tin chuyến (Sang chốt OQ-19 ngày 15/12).
- **Input/Output:** Thông tin chuyến đã sửa → chuyến cập nhật; lịch trình giữ nguyên.
- **AC:**
  - AC-AI-23.1 — Given chuyến đã có lịch When đổi điểm đến hoặc ngày Then hiện ngay "Chuyến đi đã có lịch trình. Lịch trình hiện tại được giữ nguyên nhưng sẽ không khớp thông tin mới; bạn có thể tạo lại lịch trình sau." trước khi lưu (RD-31i).
  - AC-AI-23.2 — Given lưu thay đổi đó Then lịch trình giữ nguyên, có banner "chưa khớp", dòng chuyến ghi "Lịch trình chưa khớp"; banner còn tới khi lên lịch lại hoặc tự chỉnh (R-04.4).
  - AC-AI-23.3 — Given đổi điểm đến và ngày về đúng như lúc có lịch Then hết "chưa khớp".
  - AC-AI-23.4 — Given chỉ đổi ngân sách, số người hoặc phần tuỳ chọn Then không gắn "chưa khớp".
  - AC-AI-23.5 — Given còn phương án chờ chọn hoặc lượt đang chạy When lưu thay đổi ngày, điểm đến, ngân sách hoặc số người Then hỏi "Bỏ phương án đang có?" kèm "Đổi ngày, điểm đến, ngân sách hoặc số người sẽ dừng lượt tạo đang chạy và bỏ các phương án chờ chọn." (Không lưu · Lưu và bỏ phương án) (R-04.5, R-03.12).
  - AC-AI-23.6 — Given chưa đổi gì Then nút "Lưu thay đổi" mờ; lưu xong báo "Đã lưu".
  - AC-AI-23.7 — Given người dùng là Người sửa hoặc Người xem của chuyến Then Thông tin chuyến chỉ đọc, không có nút lưu; máy chủ từ chối nếu vẫn gửi. (OQ-19)
- **Business rules áp dụng:** R-03.12, R-04.4, R-04.5.
- **Phụ thuộc:** FR-AI-17, FR-AI-19; nhóm D (vai trò trong chuyến).
- **Priority:** Must · SOW.
- **Nguồn:** F-23; UF-04; RD-31i, 31k, 31l; man-31.

### Nhóm C · Lịch trình và trợ lý (FR-LT)

Quyền chung của nhóm C: Chủ chuyến và Người sửa sửa lịch; Người xem chỉ xem, không có nút sửa, máy chủ từ chối nếu vẫn gửi (R-07.4). Mọi sửa tay chỉ đổi đúng chỗ được sửa (R-05.1). Việc sửa có "Hoàn tác" thì nút hiện 5 giây trên thanh báo (`app.js`). Mỗi lần sửa lưu cả lịch kèm `version` của lịch; hoàn tác là lưu lại bản lịch ngay trước đó. Người khác đã sửa lịch sau đó thì hoàn tác gặp xung đột, xử lý như AC-LT-25.7 (Sang chốt 23/12, theo staging).

### FR-LT-24 — Xem lịch từng ngày
- **Mô tả:** Lịch trình đã lưu hiện theo ngày: hoạt động theo giờ, chặng giữa hai nơi, mục "gợi ý chưa xếp giờ". Thanh trên có bốn tab của chuyến, cuộn xuống thì bốn tab ở lại trên đầu.
- **Actor:** EU (CC, NS, NX).
- **Input/Output:** Chuyến → lịch theo ngày.
- **AC:**
  - AC-LT-24.1 — Given mở chuyến có lịch Then mỗi hoạt động có giờ, tên, địa chỉ; giữa hai nơi liền nhau có quãng đường và giờ đi.
  - AC-LT-24.2 — Given cuộn qua ảnh bìa Then thanh trên thành nền sáng, có tên chuyến; bốn tab ở lại trên đầu (RD-63h).
  - AC-LT-24.3 — Given ngày không có hoạt động Then ngày vẫn hiện, ghi ngày còn trống (RD-63g).
  - AC-LT-24.4 — Given thiếu giờ mở cửa, đánh giá hoặc quãng đường Then ghi "chưa xác định", không hiện 0 (BR-01).
- **Business rules áp dụng:** R-05.4, BR-01.
- **Phụ thuộc:** FR-AI-20.
- **Priority:** Must · SOW.
- **Nguồn:** F-24; UF-05; RD-63, 63h; man-63.

### FR-LT-25 — Sửa hoạt động
- **Mô tả:** Thêm, xoá, đổi giờ, chuyển ngày, đổi thứ tự (giữ lâu rồi kéo), cố định một hoạt động. Trùng giờ hoặc ngoài giờ mở cửa thì cảnh báo và gợi ý giờ khác, không chặn lưu. Mỗi sửa hoàn tác được.
- **Actor:** EU (CC, NS).
- **Input/Output:** Thao tác sửa trên một hoạt động → lưu cả lịch kèm `version` của lịch (NFR-13) → lịch cập nhật.
- **AC:**
  - AC-LT-25.1 — Given đổi giờ ở bảng chọn giờ (M01) Then hoạt động nằm đúng chỗ theo giờ mới, báo "Bắt đầu lúc HH:MM" kèm Hoàn tác.
  - AC-LT-25.2 — Given giờ mới trùng nơi khác hoặc ngoài giờ mở cửa Then ghi "Trùng giờ với <tên>" hoặc "Ngoài giờ mở cửa (HH:MM – HH:MM)" và gợi ý giờ gần nhất hợp lệ; không có giờ hợp lệ thì không gợi ý; vẫn lưu được (R-05.2).
  - AC-LT-25.3 — Given kéo đổi thứ tự trong ngày Then giờ từng nơi giữ nguyên, báo "Đã đổi thứ tự. Giờ từng nơi giữ nguyên" kèm Hoàn tác.
  - AC-LT-25.4 — Given chuyển sang ngày khác Then đặt vào ngày đó theo đúng thứ tự giờ, báo "Đã chuyển sang ngày N" kèm Hoàn tác.
  - AC-LT-25.5 — Given xoá một hoạt động Then hỏi "Xoá hoạt động <tên>?" kèm "Các nơi khác giữ nguyên giờ."; xoá xong báo "Đã xoá" kèm Hoàn tác.
  - AC-LT-25.6 — Given bấm Cố định Then hoạt động giữ nguyên ngày và giờ khi lên lịch lại hoặc tối ưu (R-05.3).
  - AC-LT-25.7 — Given người khác đã lưu lịch sau lần mình tải (khác `version` của lịch) When lưu Then không ghi đè: báo ngay trên lịch, tải bản mới nhất, người dùng làm lại thay đổi của mình trên bản mới nếu vẫn muốn (`itinerary-api.md` §2.8). Hai người sửa hai hoạt động khác nhau cũng xung đột (R-07.6, NFR-13; Sang chốt 23/12, theo staging; bản trước: chỉ xung đột khi cùng một hoạt động).
- **Business rules áp dụng:** R-05.1 → R-05.3, R-07.6.
- **Phụ thuộc:** E-06 (giờ mở cửa).
- **Priority:** Must · SOW.
- **Nguồn:** F-25; UF-05; RD-63i, 63m, 63n, 57, 57b, 57d, 57e, 57g, M01; man-57, man-63.

### FR-LT-26 — Quản lý ngày
- **Mô tả:** Tuỳ chọn của một ngày: thêm ngày trước hoặc sau, chuyển ngày, sắp xếp, xoá ngày. Ngày trống vẫn giữ trong lịch.
- **Actor:** EU (CC, NS).
- **Input/Output:** Thao tác trên một ngày → lịch cập nhật.
- **AC:**
  - AC-LT-26.1 — Given chuyển một ngày sang chỗ khác Then cả ngày đổi chỗ, giờ trong ngày giữ nguyên, báo "Đã chuyển tới <ngày>" kèm Hoàn tác.
  - AC-LT-26.2 — Given xoá một ngày Then hỏi "Xoá <ngày>?" kèm số hoạt động và số chuyến di chuyển cũng bị xoá (R-05.6).
  - AC-LT-26.3 — Given xoá hết hoạt động của một ngày Then ngày vẫn giữ trong lịch, ghi ngày còn trống.
  - AC-LT-26.4 — Given thêm hoặc xoá ngày Then ngày về của chuyến đổi theo, chuyến không dài quá 14 ngày (AC-AI-17.3). `[derived]`
- **Business rules áp dụng:** R-05.6.
- **Phụ thuộc:** FR-LT-24.
- **Priority:** Should · Cần CR.
- **Nguồn:** F-26; UF-05; RD-63f, 63g; man-63.

### FR-LT-27 — Gợi ý chưa xếp giờ
- **Mô tả:** Nơi chưa có thời lượng hoặc chưa có giờ nằm ở mục "gợi ý chưa xếp giờ", kéo vào một ngày được.
- **Actor:** EU (CC, NS).
- **AC:**
  - AC-LT-27.1 — Given thêm một nơi chưa có thời lượng (RD-18f) Then nơi đó vào "gợi ý chưa xếp giờ", không vào ngày (R-05.4).
  - AC-LT-27.2 — Given kéo một nơi từ gợi ý vào ngày và chọn giờ Then nơi đó rời mục gợi ý, nằm đúng chỗ theo giờ.
  - AC-LT-27.3 — Given mục gợi ý trống Then không hiện mục. `[derived]`
- **Business rules áp dụng:** R-05.4, BR-01.
- **Priority:** Must · SOW.
- **Nguồn:** F-27; UF-05; RD-63, 18f; man-18, man-63.

### FR-LT-28 — Dự phòng, ghi chú, ngân sách của hoạt động
- **Mô tả:** Mỗi hoạt động có nơi dự phòng, ghi chú và ngân sách riêng. Nơi thiếu thông tin ghi rõ phần thiếu.
- **Actor:** EU (CC, NS).
- **AC:**
  - AC-LT-28.1 — Given thêm dự phòng (RD-57f) Then nơi dự phòng gắn với hoạt động; đổi sang dự phòng thì nơi cũ lui về dự phòng, giờ giữ nguyên, báo "Đã đổi sang <tên>" kèm Hoàn tác.
  - AC-LT-28.2 — Given nhập ngân sách Then số tiền chấm nghìn khi gõ; chưa có số thì chưa lưu được. Ngân sách hoạt động thay giá ước tính ở FR-LT-33.
  - AC-LT-28.3 — Given nơi thiếu giờ mở cửa hoặc đánh giá (RD-57i) Then ghi "chưa xác định" từng phần thiếu.
- **Business rules áp dụng:** BR-01.
- **Priority:** Could · Cần CR.
- **Nguồn:** F-28; RD-57c, 57f, 57i; man-57.

### FR-LT-29 — Đổi quán ăn hoặc chỗ ở
- **Mô tả:** Quán ăn và chỗ ở có 3 lựa chọn, mỗi lựa chọn có tên, cách bao xa, giá. Chọn cái khác thì thay đúng chỗ đó.
- **Actor:** EU (CC, NS).
- **AC:**
  - AC-LT-29.1 — Given mở đổi quán (RD-63c) Then hiện 3 lựa chọn kèm cách bao xa và giá; giá thiếu ghi "chưa xác định".
  - AC-LT-29.2 — Given chọn quán khác Then chỉ thay quán đó, giờ giữ nguyên; hai chặng nối với quán tính lại (R-05.1).
  - AC-LT-29.3 — Given đổi chỗ ở Then báo "Đã đổi chỗ ở sang <tên>" kèm Hoàn tác; chi phí lưu trú tính lại.
- **Business rules áp dụng:** R-05.1.
- **Phụ thuộc:** E-06.
- **Priority:** Should · SOW.
- **Nguồn:** F-29; UF-05; RD-63c, 18c; man-63, man-18.

### FR-LT-30 — Thêm vào lịch
- **Mô tả:** Tấm "Thêm vào lịch" có 4 loại: nơi tham quan, quán ăn, chỗ ở, tour. Gõ để tìm trong mọi loại, gõ không dấu vẫn ra. Không có nơi cần thì nhập thủ công hoặc ghim vị trí trên bản đồ. Chọn ngày và giờ (M01); thêm từ ngoài chuyến thì chọn chuyến (M02).
- **Actor:** EU (CC, NS).
- **Input/Output:** Nơi (có sẵn, nhập tay hoặc ghim), ngày, giờ → hoạt động mới.
- **AC:**
  - AC-LT-30.1 — Given chưa gõ Then danh sách theo loại đang chọn; đang gõ thì tìm trong mọi loại.
  - AC-LT-30.2 — Given gõ không dấu (vd "bien") hoặc có dấu (vd "biển") Then so tên nơi sau khi bỏ dấu ở cả hai phía, ra mọi nơi khớp; gõ "biển" có thể ra cả nơi tên có "biên" (Sang chốt 24/12, theo staging; bản trước: gõ có dấu thì so đúng dấu).
  - AC-LT-30.3 — Given không có kết quả Then ghi "Không tìm thấy địa điểm phù hợp trong dữ liệu của <thành phố>." kèm lối nhập thủ công và ghim vị trí.
  - AC-LT-30.4 — Given nhập thủ công (RD-18g) Then cần tên; nơi không có toạ độ thì giờ di chuyển ghi "chưa xác định".
  - AC-LT-30.5 — Given ghim vị trí (RD-18h) Then ghim đứng giữa, người dùng kéo bản đồ; vị trí ghim là toạ độ của nơi.
  - AC-LT-30.6 — Given thêm xong Then báo "Đã thêm vào <ngày>"; nơi chưa có thời lượng vào "gợi ý chưa xếp giờ" (FR-LT-27).
  - AC-LT-30.7 — Given ô tìm Then chỉ nhớ chữ đã tìm ra nơi người dùng chọn.
- **Business rules áp dụng:** R-05.4, BR-01.
- **Phụ thuộc:** E-06, E-05.
- **Priority:** Must · SOW.
- **Nguồn:** F-30; UF-05; RD-18, 18b–18h, M01, M02, 06h, 06i, 09g; man-18.

### FR-LT-31 — Chặng di chuyển
- **Mô tả:** Chặng giữa hai nơi liền nhau có thời gian, quãng đường, chi phí. Đổi phương tiện trong 8 loại: Đi bộ, Xe máy, Ô tô, Xe khách, Tàu hoả, Tàu thuỷ, Máy bay, Taxi và xe công nghệ. Tới nơi sau giờ hoạt động kế tiếp thì báo trễ.
- **Actor:** EU (CC, NS).
- **AC:**
  - AC-LT-31.1 — Given mở một chặng (RD-58) Then hiện thời gian, quãng đường, chi phí; phần không có ghi "chưa xác định".
  - AC-LT-31.2 — Given đổi phương tiện (RD-63k) Then thời gian và chi phí chặng tính lại, phần khác của lịch không đổi (R-05.1).
  - AC-LT-31.3 — Given giờ tới muộn hơn giờ bắt đầu nơi kế tiếp Then ghi "Tới nơi lúc HH:MM, trễ N phút"; không tự dời giờ.
  - AC-LT-31.4 — Given phương tiện là xe khách, tàu hoặc máy bay Then không ước tính giờ theo quãng đường; dùng chặng tự nhập (FR-LT-32).
- **Business rules áp dụng:** R-05.1, BR-01.
- **Phụ thuộc:** E-05, E-06.
- **Priority:** Must · SOW.
- **Nguồn:** F-31; UF-05; RD-58, 63k, 56c; man-58.

### FR-LT-32 — Chặng tự nhập
- **Mô tả:** Thêm chuyến bay, xe khách, tàu: điểm đầu, điểm cuối, giờ đi, giờ tới; tới hôm sau được.
- **Actor:** EU (CC, NS).
- **AC:**
  - AC-LT-32.1 — Given chọn điểm đầu hoặc cuối Then chọn được nơi trong lịch, bến xe, nhà ga, sân bay, hoặc gõ tên (RD-58c).
  - AC-LT-32.2 — Given giờ tới qua nửa đêm Then giờ tới kèm ngày tới, ghi tới nơi hôm sau (RD-58e).
  - AC-LT-32.3 — Given dời giờ đi Then giờ tới dời theo; sửa giờ tới thì giờ đi đứng yên.
  - AC-LT-32.4 — Given lưu Then chặng nằm trước nơi bắt đầu sau nó, không có thì nằm cuối ngày (RD-58f); trùng giờ thì ghi "Trùng giờ với <tên>", không chặn.
  - AC-LT-32.5 — Given xoá chặng Then báo "Đã xoá di chuyển" kèm Hoàn tác.
- **Business rules áp dụng:** R-05.5, R-05.2.
- **Priority:** Should · SOW.
- **Nguồn:** F-32; UF-05; RD-58b–58f; man-58.

### FR-LT-33 — Chi phí ước tính
- **Mô tả:** Tổng chi phí theo số người, so với ngân sách. 6 nhóm: Di chuyển, Lưu trú, Ăn uống, Vé tham quan, Gửi xe, Dự phòng; chạm một nhóm để xem từng khoản. Khoản thiếu giá ghi "chưa gồm". Số ở đây là số hiện ở RD-62.
- **Actor:** EU (CC, NS, NX).
- **Input/Output:** Lịch trình, số người, ngân sách → tổng, từng nhóm, phần "chưa gồm".
- **AC:**
  - AC-LT-33.1 — Given đủ giá Then tổng = tổng các khoản + dự phòng; dự phòng bằng 10% phần đã biết giá, làm tròn lên nghìn đồng (man-64).
  - AC-LT-33.2 — Given khoản thiếu giá Then khoản ghi "chưa gồm", nhóm ghi "N khoản chưa gồm", tổng ghi "ước tính chưa đủ"; không cộng như 0 (R-05.9).
  - AC-LT-33.3 — Given chưa có số người Then tính cho 1 người, ghi "tạm tính 1 người", có lối nhập số người (RD-64f).
  - AC-LT-33.4 — Given chưa đặt ngân sách Then có lối đặt (RD-64e); đã đặt thì ghi trong hay vượt ngân sách bao nhiêu (RD-64b, 64c).
  - AC-LT-33.5 — Given vượt ngân sách Then có lối "Tìm cách rẻ hơn": lịch đã lưu mở FR-LT-34, phương án đang xem mở FR-AI-22.
  - AC-LT-33.6 — Given tính khoản Then lưu trú theo số phòng (2 người một phòng) × số đêm; ăn uống 3 bữa mỗi ngày theo giá quán; vé theo số người. (man-64)
- **Business rules áp dụng:** R-05.9, BR-01.
- **Phụ thuộc:** E-06 (giá).
- **Priority:** Must · SOW.
- **Nguồn:** F-33; UF-05; RD-64, 64b–64f; man-64.

### FR-LT-34 — Tối ưu lịch trình
- **Mô tả:** Chọn mục tiêu gần hơn, rẻ hơn hoặc sắp lại điểm dừng. Xem trước và sau, bỏ từng thay đổi không muốn, rồi áp dụng. Không tìm được cách tốt hơn thì nói thẳng. Không dùng lượt AI lên lịch. `[derived]`
- **Actor:** EU (CC, NS).
- **AC:**
  - AC-LT-34.1 — Given đang tính (RD-65b) Then ghi "AI đang so các cách đi" và "Lịch trình chỉ đổi khi bạn áp dụng."
  - AC-LT-34.2 — Given có cách tốt hơn Then liệt kê từng thay đổi theo ngày, ghi giờ cũ hoặc quán cũ, kèm so trước và sau (phút đi lại, tiền đi lại).
  - AC-LT-34.3 — Given bỏ một thay đổi (RD-65e) Then số so sánh tính lại, thay đổi đó không áp dụng.
  - AC-LT-34.4 — Given áp dụng Then lịch đổi theo đúng các thay đổi còn lại, báo "Đã đổi lịch: <mục tiêu>" kèm Hoàn tác (RD-65h).
  - AC-LT-34.5 — Given không tìm được cách tốt hơn Then nói rõ lý do theo ngày và "Lịch trình của bạn giữ nguyên." (R-05.7).
  - AC-LT-34.6 — Given tối ưu Then giữ nơi đã cố định, ngày đã qua và hôm nay; không sinh thêm trùng giờ hay ngoài giờ mở cửa; ngày thiếu dữ liệu chặng không so (R-05.8).
- **Business rules áp dụng:** R-05.7, R-05.8, R-05.3.
- **Priority:** Should · SOW.
- **Nguồn:** F-34; UF-05; RD-65, 65b–65h; man-65.

### FR-LT-35 — Bản đồ chuyến đi
- **Mô tả:** Ghim đánh số theo thứ tự trong ngày, tuyến giữa hai nơi liền nhau, tấm dưới cho từng nơi. Chọn một ngày hoặc cả chuyến, mở danh sách chặng. Nơi không định vị được liệt kê riêng.
- **Actor:** EU (CC, NS, NX).
- **AC:**
  - AC-LT-35.1 — Given chọn một ngày Then ghim đánh số theo thứ tự, tuyến nối hai nơi liền nhau; vuốt tấm dưới thì đổi nơi, bản đồ dời tới ghim nếu bị che.
  - AC-LT-35.2 — Given chọn cả chuyến (RD-56d) Then hiện mọi ngày, số thứ tự giữ theo ngày.
  - AC-LT-35.3 — Given nơi không có toạ độ Then không đặt ghim giả; nơi đó vẫn giữ số thứ tự và nằm trong danh sách riêng (R-05.10, RD-56e).
  - AC-LT-35.4 — Given ngày không có hoạt động Then ghi "Ngày này chưa có hoạt động."
  - AC-LT-35.5 — Given chặng xe khách, tàu, máy bay Then thời gian theo giờ đã nhập, không ước tính theo quãng đường.
- **Business rules áp dụng:** R-05.10, BR-01.
- **Phụ thuộc:** E-05.
- **Priority:** Must · SOW.
- **Nguồn:** F-35; UF-05; RD-56, 56b–56e, 10e; man-56.

### FR-LT-36 — Tour
- **Mô tả:** Danh sách tour quanh điểm đến và chi tiết một tour: giá, phần gồm và chưa gồm, thời lượng, điểm đánh giá. Thêm vào lịch, mở trang nhà cung cấp. App không bán, không đặt chỗ, không thanh toán.
- **Actor:** EU.
- **AC:**
  - AC-LT-36.1 — Given tour thiếu giá hoặc thời lượng Then ghi "chưa xác định", không hiện 0 (journal mục 20).
  - AC-LT-36.2 — Given tour có link nhà cung cấp Then có nút mở trang nhà cung cấp, báo "Đang mở trang nhà cung cấp"; không có link thì không có nút.
  - AC-LT-36.3 — Given bấm "Thêm vào lịch" Then chọn ngày và giờ (M01); tour đã có trong lịch thì ghi đã có (RD-19e).
  - AC-LT-36.4 — Given quản trị ẩn tour Then tour không còn ở danh sách; người đã thêm vào lịch vẫn giữ (journal mục 20).
  - AC-LT-36.5 — Given hiện điểm đánh giá Then điểm và số đánh giá do người dùng app chấm; chưa có lượt chấm thì ghi "Đánh giá: chưa xác định". Cách chấm (ai, lúc nào, màn nào) chờ vẽ màn mới, cần CR. (Sang chốt OQ-21 ngày 15/12)
- **Business rules áp dụng:** BR-01.
- **Phụ thuộc:** AD-06 (danh mục tour).
- **Priority:** Could · SOW (chấm điểm: Cần CR).
- **Nguồn:** F-36; UF-05, UF-11; RD-19, 19b–19e, 18d; man-19; journal mục 20.

### FR-LT-37 — Trợ lý La Cà
- **Mô tả:** Hỏi đáp, gợi ý nơi nên đi, gửi ảnh để hỏi. Mở từ một chuyến thì La Cà đề xuất sửa lịch kèm so trước và sau; người dùng đồng ý thì lịch mới đổi. Nhiều cuộc trò chuyện.
- **Actor:** EU. Sửa lịch qua La Cà theo quyền sửa lịch (CC, NS).
- **Input/Output:** Câu hỏi hoặc ảnh, chuyến (nếu có) → câu trả lời, nơi gợi ý, hoặc đề xuất sửa lịch.
- **AC:**
  - AC-LT-37.1 — Given mở từ Trang chủ Then cuộc mới, hỏi chung; mở từ một chuyến thì nói tiếp cuộc gần nhất về chuyến đó (RD-28d).
  - AC-LT-37.2 — Given hỏi hoặc gửi ảnh Then câu trả lời có thể kèm nơi nên đi với tên, ảnh, lý do.
  - AC-LT-37.3 — Given nhờ sửa lịch Then La Cà trả đề xuất kèm so trước và sau từng chỗ đổi; lịch chưa đổi (R-06.1).
  - AC-LT-37.4 — Given đồng ý Then lịch đổi, báo "Đã đổi lịch trình" kèm Hoàn tác; không đồng ý thì lịch giữ nguyên.
  - AC-LT-37.5 — Given lịch đã bị sửa tay sau lúc đề xuất Then đồng ý không áp dụng đè lên phần đã sửa tay. (man-28)
  - AC-LT-37.6 — Given La Cà không hiểu hoặc không làm được (vd đặt vé) Then nói rõ, lịch giữ nguyên (R-06.2).
  - AC-LT-37.7 — Given cuộc chưa hỏi gì Then không lưu (R-06.4); xoá cuộc báo "Đã xoá cuộc trò chuyện" kèm Hoàn tác. Cuộc đã lưu giữ tới khi người dùng xoá cuộc hoặc xoá tài khoản, không giới hạn số cuộc. (Sang chốt OQ-22 ngày 15/12)
  - AC-LT-37.8 — Given nhờ lên lịch ở cuộc hỏi chung Then La Cà hỏi dần tới khi đủ nơi đến, ngày đi, ngày về, ngân sách, rồi app mở RD-31 điền sẵn, mỗi câu trả lời chỉ tự mở một lần; quay lại cuộc trò chuyện thì có nút "Xem lại thông tin chuyến". Chuyến chỉ được tạo khi người dùng tự bấm tạo ở RD-31. (Sang chốt 31/12, CR-024 §4.1)
- **Business rules áp dụng:** R-06.1, R-06.2, R-06.4.
- **Phụ thuộc:** E-04.
- **Priority:** Should · SOW (sửa lịch bằng câu nói) · Cần CR (hỏi đáp, gửi ảnh).
- **Nguồn:** F-37; UF-06; RD-28, 28b–28g, 28i; man-28.

### FR-LT-38 — Ghi nhớ sở thích của La Cà
- **Mô tả:** La Cà ghi nhớ sở thích người dùng kể (vd ăn chay). Người dùng xem từng điều, quên từng điều, tắt và xoá hết.
- **Actor:** EU.
- **AC:**
  - AC-LT-38.1 — Given mở ghi nhớ (RD-28h) Then thấy từng điều La Cà nhớ, quên được từng điều.
  - AC-LT-38.2 — Given tắt ghi nhớ Then xoá hết, báo "Đã tắt và xoá hết ghi nhớ" kèm Hoàn tác (R-06.3).
  - AC-LT-38.3 — Given ghi nhớ đang tắt Then La Cà không ghi điều mới. `[derived]`
  - AC-LT-38.4 — Given xoá tài khoản Then ghi nhớ bị xoá (BR-04).
- **Business rules áp dụng:** R-06.3, BR-04.
- **Phụ thuộc:** FR-TK-10 (công tắc ở Quyền riêng tư, RD-47b, 47c).
- **Priority:** Could · Cần CR.
- **Nguồn:** F-38; UF-06; RD-28h, 47b, 47c; man-28.

### FR-LT-39 — Hạn mức AI theo ngày (bỏ)
- **Priority:** Won't. Sang chốt 23/12 bỏ hạn mức AI theo ngày cho cả lên lịch, trợ lý, quét hoá đơn (journal 2026-12-23-plan-noi-backend-luong-chuyen.md). Bỏ AC-LT-39.1 tới 39.5, R-00.3, các khung RD-01u, 62f, 28k, 54h, S05 phần hết lượt.
- **Nguồn:** F-39 (Won't).

### Nhóm D · Chuyến đi, đi cùng nhau, trên đường (FR-CD)

### FR-CD-40 — Danh sách chuyến
- **Mô tả:** Chuyến đi của tôi chia Đang đi, Sắp đi, Đã đi. Dòng chuyến có nhãn trạng thái lịch (FR-AI) và nhãn chờ duyệt vào chuyến. Trang chủ hiện chuyến đang đi và tối đa hai chuyến gần nhất.
- **Actor:** EU.
- **AC:**
  - AC-CD-40.1 — Given có chuyến Then xếp vào Đang đi, Sắp đi, Đã đi theo ngày đi và về so với hôm nay; chuyến chưa có ngày nằm ở Sắp đi. `[derived]`
  - AC-CD-40.2 — Given chuyến đang đi Then hiện ảnh lớn và việc kế tiếp trong hôm nay.
  - AC-CD-40.3 — Given dòng chuyến Then ghi đúng trạng thái: "AI đang lên lịch trình" · "Có 3 phương án, chọn một" · "Chưa lên được lịch trình" · "Chưa có lịch trình" · "Lịch trình chưa khớp" · chờ duyệt vào chuyến (R-03.4, R-04.4).
  - AC-CD-40.4 — Given chưa có chuyến nào Then ghi "Bạn chưa có chuyến đi nào" và "Kể nơi bạn muốn đến, AI sẽ lên lịch." (RD-11b).
  - AC-CD-40.5 — Given Trang chủ Then chuyến đã có lịch trình và gần ngày đi nhất được ghim đầu mục tới hết ngày về, có nhãn đếm ngày (Sang chốt 31/12); bên dưới chuyến vừa tạo nằm trên cùng, tối đa hai dòng, còn lại xem ở Chuyến đi của tôi.
- **Business rules áp dụng:** R-03.4, R-04.4.
- **Priority:** Must · SOW.
- **Nguồn:** F-40; UF-10; RD-11, 11b, 01; man-11, man-01.

### FR-CD-41 — Quản lý và xoá chuyến
- **Mô tả:** Màn Quản lý chuyến gom: thông tin chuyến, đi cùng nhau, chia sẻ, xuất, nhìn lại, ảnh bìa, xoá chuyến. Chỉ Chủ chuyến xoá; chuyến có người đi cùng thì nói rõ cả nhóm mất chuyến.
- **Actor:** EU (xoá: chỉ CC).
- **AC:**
  - AC-CD-41.1 — Given chuyến chưa có lịch trình Then mục xuất và nhìn lại không mở được (R-10.1).
  - AC-CD-41.2 — Given Chủ chuyến bấm xoá (RD-11f) Then hỏi trước, nói rõ dữ liệu mất (lịch, chi tiêu, kỷ niệm); có người đi cùng thì nói cả nhóm mất chuyến (R-10.4).
  - AC-CD-41.3 — Given Người sửa hoặc Người xem Then không có mục xoá chuyến; có mục rời chuyến (FR-CD-45).
  - AC-CD-41.4 — Given xoá trong lúc AI đang lên lịch Then lượt bị bỏ (AC-AI-19.11).
- **Business rules áp dụng:** R-10.1, R-10.4.
- **Priority:** Must · SOW.
- **Nguồn:** F-41; UF-10; RD-11c, 11d, 11f; man-11.

### FR-CD-42 — Đổi ảnh bìa
- **Actor:** EU (CC, NS `[derived]`).
- **AC:**
  - AC-CD-42.1 — Given chọn ảnh trong máy hoặc chụp Then ảnh thành bìa, báo "Đã đổi ảnh bìa".
  - AC-CD-42.2 — Given ảnh tải lên Then bỏ toạ độ GPS, tối đa 10 MB (NFR-03).
- **Priority:** Could · Cần CR.
- **Nguồn:** F-42; RD-11e; man-11.

### FR-CD-43 — Ghi chú và việc cần làm
- **Mô tả:** Một ô gõ, nút bên trái đổi giữa ghi chú và việc cần làm; việc cần làm đánh dấu xong được.
- **Actor:** EU (CC, NS; NX chỉ xem `[derived]`).
- **AC:**
  - AC-CD-43.1 — Given chưa có gì Then ghi "Chưa có ghi chú nào" và "Ghi điều cần nhớ, hoặc lập danh sách việc cần làm."
  - AC-CD-43.2 — Given thêm, đánh dấu xong, xoá Then lưu ngay; xoá báo "Đã xoá".
- **Priority:** Could · Cần CR.
- **Nguồn:** F-43; RD-11g; man-11.

### FR-CD-44 — Kỷ niệm
- **Mô tả:** Ảnh của chuyến, mỗi ảnh có tiêu đề và lời kể riêng. Ảnh check-in gắn chuyến vào đây.
- **Actor:** EU (thành viên chuyến).
- **AC:**
  - AC-CD-44.1 — Given chưa có ảnh Then ghi "Thêm ảnh cho chuyến đi" và "Chụp ngay hoặc chọn ảnh có sẵn. Mỗi ảnh có tiêu đề và lời kể riêng."
  - AC-CD-44.2 — Given thêm ảnh Then bỏ toạ độ GPS, tối đa 10 MB; xoá báo "Đã xoá ảnh" (NFR-03, R-09.7).
  - AC-CD-44.3 — Given đăng check-in có gắn chuyến Then ảnh vào Kỷ niệm của chuyến đó (R-09.7).
- **Priority:** Could · Cần CR.
- **Nguồn:** F-44; RD-11h, 11i, 11k, 57 (Check-in tại đây); man-11.

### FR-CD-45 — Đi cùng nhau
- **Mô tả:** Thành viên và lời mời. Ba cách thêm người: mời bằng tên người dùng, bằng mã hoặc link, thêm người chỉ có tên để chia tiền. Người có mã xin vào, Chủ chuyến duyệt. Lời mời hết hạn sau 7 ngày. Chủ chuyến đổi vai trò. Rời chuyến.
- **Actor:** EU (mời: CC, NS; duyệt, đổi vai trò: CC).
- **AC:**
  - AC-CD-45.1 — Given mời bằng tên người dùng không có Then ghi "Không tìm thấy người này" và "Kiểm tra lại tên người dùng, hoặc mời bằng mã."
  - AC-CD-45.2 — Given người được mời có tài khoản Then mặc định là Người sửa; lời mời hết hạn sau 7 ngày; Người sửa mời thì Chủ chuyến phải duyệt (R-07.2).
  - AC-CD-45.3 — Given chép mã hoặc gửi link Then báo "Đã sao chép mã" hoặc mở bảng chia sẻ của điện thoại; đổi mã thì mã cũ báo "Mã cũ không dùng được nữa". Link mở trang web của Backend chỉ có nút "Mở app" và "Tải từ Google Play", không hiện nội dung chuyến; không dùng App Links, khớp rule 02 (Sang chốt OQ-23 ngày 15/12).
  - AC-CD-45.4 — Given người có mã xin vào (RD-13k) Then báo "Đã gửi yêu cầu tới <tên>"; cho tới khi được đồng ý chỉ biết tên người tạo chuyến (R-07.3, RD-13l).
  - AC-CD-45.5 — Given thêm người chỉ có tên trùng tên đã có Then báo "Đã có người tên này"; người chỉ có tên không có tài khoản, không thấy gì (R-07.1).
  - AC-CD-45.6 — Given Chủ chuyến đổi vai trò Then người đó nhận quyền mới ngay (RD-13n, 13o) (R-07.4).
  - AC-CD-45.7 — Given rời chuyến hoặc bị bỏ khỏi chuyến Then mất quyền vào chuyến; tên vẫn giữ trong khoản chi để sổ chi không lệch (R-07.7).
  - AC-CD-45.8 — Given nhận lời mời ở Thông báo Then chuyến vào danh sách của mình, báo "Bạn đã vào chuyến <tên>"; từ chối báo "Đã từ chối lời mời của <tên>".
- **Business rules áp dụng:** R-07.1 → R-07.4, R-07.7.
- **Phụ thuộc:** E-03; E-08.
- **Priority:** Should · SOW.
- **Nguồn:** F-45; UF-07; RD-13–13d, 13k, 13l, 13n, 13o, 05b, 05c, 05d, 05h, M02; man-13, man-05.

### FR-CD-46 — Bình chọn
- **Mô tả:** Đưa tối đa 5 nơi lên để cả nhóm chọn. Mỗi người một phiếu, đổi được tới khi Chủ chuyến đóng. Hoà thì Chủ chuyến chọn. Nơi thắng vào lịch.
- **Actor:** EU (tạo: CC, NS; bầu: CC, NS, NX; đóng: CC).
- **AC:**
  - AC-CD-46.1 — Given chọn quá 5 nơi Then báo "Chọn nhiều nhất 5 nơi"; nơi đã có báo "Nơi này đã có trong bình chọn".
  - AC-CD-46.2 — Given đã bầu Then đổi phiếu được tới khi Chủ chuyến đóng.
  - AC-CD-46.3 — Given đóng mà hoà Then Chủ chuyến chọn một nơi (RD-13f).
  - AC-CD-46.4 — Given bình chọn bữa ăn của một ngày Then nơi thắng thay đúng bữa đó, báo "Bữa tối ngày N: <tên>" (R-07.5).
- **Business rules áp dụng:** R-07.5.
- **Priority:** Could · SOW.
- **Nguồn:** F-46; UF-07; RD-13e–13h, 03b; man-13.

### FR-CD-47 — Nhật ký thay đổi, hai người cùng sửa
- **Mô tả:** Tab Hoạt động ghi việc người khác thêm hoặc sửa trong chuyến. Hai người cùng sửa lịch (khác `version` của lịch) thì báo ngay trên lịch như AC-LT-25.7.
- **Actor:** EU (thành viên chuyến).
- **AC:**
  - AC-CD-47.1 — Given chưa có thay đổi Then ghi "Chưa có hoạt động" và "Những gì người khác thêm hoặc sửa trong chuyến sẽ hiện ở đây."
  - AC-CD-47.2 — Given hai người cùng sửa lịch (khác `version` của lịch, AC-LT-25.7) Then không ghi đè: báo trên lịch trình (RD-13m), tải bản mới, người dùng làm lại thay đổi của mình nếu vẫn muốn; không ai mất phần mình sửa mà không biết (R-07.6).
  - AC-CD-47.3 — Given hai người sửa hai hoạt động khác nhau Then người lưu sau vẫn gặp xung đột theo `version` của lịch (AC-LT-25.7); không ai mất phần mình sửa mà không biết (Sang chốt 23/12, theo staging; bản trước: không xung đột, cả hai cùng lưu).
  - AC-CD-47.4 — Given sửa lúc mất mạng rồi có mạng lại Then áp dụng như AC-CD-47.2 (R-00.4, RD-39h).
- **Business rules áp dụng:** R-07.6, R-00.4, NFR-13, NFR-14.
- **Priority:** Should · SOW.
- **Nguồn:** F-47; UF-07; RD-13i, 13m, 39h; man-13.

### FR-CD-48 — Chia sẻ chuyến
- **Mô tả:** Ba mức: Riêng tư, Chỉ link, Công khai. Chọn có cho người xem thấy ngày đi và chi phí không; lịch trình luôn hiện (Sang chốt 23/12, theo staging). Đăng lên Khám phá, sửa và gỡ bài. Người nhận link phải cài app và đăng nhập mới xem được.
- **Actor:** EU (đổi mức chia sẻ: chỉ CC).
- **AC:**
  - AC-CD-48.1 — Given chuyến mới Then mức Riêng tư (R-08.1).
  - AC-CD-48.2 — Given chọn Chỉ link Then có link, "Đã chép link" khi chép; về Riêng tư thì mọi link đã gửi hết hiệu lực, báo "Link cũ không mở được nữa"; bật lại là link mới (R-08.3).
  - AC-CD-48.3 — Given bật tắt "Ngày đi" và "Chi phí" (RD-14c) Then người xem luôn thấy lịch trình; tắt Ngày đi thì không thấy ngày nào, tắt Chi phí thì không thấy tiền nào (R-08.7; Sang chốt 23/12, theo staging; bản trước: chọn 4 phần lịch trình, chi phí, bản đồ, kỷ niệm). Chi phí hiện số đã chi nếu có, chưa thì số ước tính.
  - AC-CD-48.4 — Given đăng lên Khám phá Then bài dựng thẳng từ chuyến, luôn khớp lịch trình và mức xem hiện tại; chuyến chưa kết thúc mà đang bật Ngày đi thì nhắc người lạ sẽ biết bạn đang ở đâu (R-08.2; Sang chốt 23/12, theo staging).
  - AC-CD-48.5 — Given chuyến chưa có lịch trình Then không chia sẻ được (RD-14g).
  - AC-CD-48.6 — Given người nhận mở link Then link mở trang web của Backend chỉ có nút "Mở app" và "Tải từ Google Play", không hiện nội dung chuyến; không dùng App Links, khớp rule 02 (Sang chốt OQ-23 ngày 15/12); trong app mới xem được chuyến (R-08.4).
- **Business rules áp dụng:** R-08.1 → R-08.4, R-08.7.
- **Phụ thuộc:** E-08.
- **Priority:** Should · SOW.
- **Nguồn:** F-48; UF-08; RD-14, 14b–14g, 10k; man-14; journal mục 10.

### FR-CD-49 — Xuất bảng lịch trình PDF
- **Mô tả:** Bảng lịch trình khổ A4, bật tắt chi phí, lưu vào Tải xuống, mở bảng chia sẻ, hoặc gửi vào trò chuyện của chuyến. Dựng trên máy.
- **Actor:** EU.
- **AC:**
  - AC-CD-49.1 — Given xem trước Then trang A4 nền trắng kể cả khi máy để nền tối; khoản thiếu giá ghi "chưa gồm".
  - AC-CD-49.2 — Given lưu Then báo "Đã lưu "<tên tệp>" vào Tải xuống."; gửi vào trò chuyện báo "Đã gửi bảng lịch trình vào trò chuyện của chuyến."
  - AC-CD-49.3 — Given tạo tệp Then dựng trên máy, không gửi lên máy chủ (R-10.3, NFR-04).
- **Priority:** Could · Cần CR.
- **Nguồn:** F-49; UF-10; RD-16, 16b, 16c; man-16.

### FR-CD-50 — Mẫu lịch trình xin visa
- **Mô tả:** Trang tiếng Anh theo mẫu Schedule of Stay. Thông tin hộ chiếu chỉ ở trong máy để tạo tệp.
- **Actor:** EU.
- **AC:**
  - AC-CD-50.1 — Given thiếu thông tin hộ chiếu Then báo phần thiếu, chưa tạo tệp (RD-16e).
  - AC-CD-50.2 — Given rời màn Then thông tin hộ chiếu bị xoá khỏi máy; không bao giờ gửi lên máy chủ (R-10.2, NFR-04).
- **Priority:** Could · Cần CR.
- **Nguồn:** F-50; UF-10; RD-16d, 16e, 16f; man-16.

### FR-CD-51 — Nhìn lại chuyến
- **Mô tả:** Phim ngắn trên bản đồ: La Cà đi lần lượt qua các nơi có toạ độ, chọn ngày, tốc độ, xuất video dọc hoặc vuông trên máy.
- **Actor:** EU.
- **AC:**
  - AC-CD-51.1 — Given chuyến không có nơi nào có toạ độ Then ghi chưa có gì để nhìn lại, báo "Mở tab Lịch trình để thêm địa điểm có vị trí." (RD-15i).
  - AC-CD-51.2 — Given mở phim Then tự phát, trừ khi máy bật giảm chuyển động.
  - AC-CD-51.3 — Given xuất video Then dựng trên máy, có tiến trình, huỷ được ("Đã huỷ tạo video."); không gửi lên máy chủ (R-10.3).
- **Priority:** Could · Cần CR.
- **Nguồn:** F-51; UF-10; RD-15, 15b–15i; man-15.

### FR-CD-52 — Hôm nay trên đường
- **Mô tả:** Trong chuyến đang đi: nơi kế tiếp, giờ nên đi, cảnh báo trễ từ 15 phút, thời tiết theo giờ, cách đổi khi mưa từ 60%, nơi gần theo thời gian đi. Đổi lịch chỉ khi người dùng chọn.
- **Actor:** EU (CC, NS đổi lịch; NX chỉ xem `[derived]`).
- **AC:**
  - AC-CD-52.1 — Given chưa cho dùng vị trí Then mọi phần vẫn chạy, thời gian đi lấy theo chặng trong lịch; xin quyền chỉ khi người dùng bấm bật (R-09.1). Chỉ dùng vị trí khi app đang mở, không lưu toạ độ (journal mục 35, NFR-02).
  - AC-CD-52.2 — Given dự kiến tới nơi kế tiếp trễ từ 15 phút Then cảnh báo; chọn điều chỉnh thì lùi giờ nơi này, nơi sau chỉ lùi khi bị đè giờ, hoặc bỏ qua để đi thẳng nơi sau; hoàn tác được (R-09.2).
  - AC-CD-52.3 — Given xác suất mưa từ 60% ở giờ của một nơi ngoài trời (hôm nay hoặc ngày mai) Then gợi ý đổi giờ với nơi trong nhà cùng ngày hoặc thay bằng nơi trong nhà khác; chỉ đổi khi người dùng chọn.
  - AC-CD-52.4 — Given chưa có dự báo Then báo "Vẫn chưa có dự báo. Thử lại sau nhé"; không hiện 0% (BR-01). Nguồn dự báo: OQ-15.
  - AC-CD-52.5 — Given nơi gần Then xếp theo số phút đi bằng phương tiện đang chọn, không theo bán kính.
  - AC-CD-52.6 — Given hôm nay đi xong (RD-66g) Then báo đã xong ngày, không còn nơi kế tiếp.
- **Business rules áp dụng:** R-09.1, R-09.2, BR-01, NFR-06.
- **Phụ thuộc:** E-09, E-05, E-06.
- **Priority:** Should · SOW.
- **Nguồn:** F-52; UF-09; RD-66, 66b–66g, M05; man-66.

### FR-CD-53 — Nhắc 30 phút trước hoạt động
- **Actor:** SYS → EU.
- **AC:**
  - AC-CD-53.1 — Given người dùng bật loại thông báo nhắc lịch Then đúng 30 phút trước giờ bắt đầu hoạt động kế tiếp có thông báo kèm thời gian đi, hiện cả trên màn khoá (RD-05g) (R-09.3).
  - AC-CD-53.2 — Given thời gian đi Then theo chặng trong lịch, không đo từ chỗ đang đứng (journal mục 35).
  - AC-CD-53.3 — Given giờ hoạt động đổi Then giờ nhắc đổi theo. `[derived]`
  - AC-CD-53.4 — Given chưa từng bật thông báo Then xin quyền gửi thông báo chỉ khi người dùng bấm bật (RD-05e, 05f, NFR-06).
- **Business rules áp dụng:** R-09.3, R-13.1.
- **Phụ thuộc:** E-03; FR-TK-12.
- **Priority:** Should · SOW.
- **Nguồn:** F-53; UF-09; RD-05, 05g; man-05.

### FR-CD-54 — Chi tiêu
- **Mô tả:** Tab Chi tiêu của chuyến: ghi, sửa, xoá khoản chi; nhóm chi; đặt ngân sách; cảnh báo 80% và 100%; xem theo ngày hoặc nhóm; chi tiêu gắn hoạt động. Chỉ ghi lại, không chuyển tiền.
- **Actor:** EU (ghi: CC, NS; NX xem).
- **AC:**
  - AC-CD-54.1 — Given ghi khoản chi Then bắt buộc số tiền và nhóm; không có mô tả thì lấy tên nhóm.
  - AC-CD-54.2 — Given tổng chi tới 80% ngân sách Then báo "Đã dùng 80% ngân sách"; vượt 100% thì báo vượt; không chặn ghi (R-09.5).
  - AC-CD-54.3 — Given chưa có chi tiêu và chưa đặt ngân sách (RD-22b) Then có lối đặt ngân sách và ghi khoản đầu.
  - AC-CD-54.4 — Given thêm chi tiêu từ một hoạt động (RD-57h) Then khoản chi gắn hoạt động đó, hiện ở chi tiết hoạt động.
  - AC-CD-54.5 — Given xoá khoản chi Then báo "Đã xoá khoản chi".
- **Business rules áp dụng:** R-09.5, R-09.8.
- **Priority:** Should · SOW.
- **Nguồn:** F-54; UF-09; RD-22–22g, 57h, 50m; man-22.

### FR-CD-55 — Chia tiền nhóm
- **Mô tả:** Mỗi khoản chia đều, theo phần, hoặc theo số tiền. Bảng ai đưa ai bao nhiêu, đánh dấu đã đưa.
- **Actor:** EU (CC, NS).
- **AC:**
  - AC-CD-55.1 — Given chia Then cần ít nhất một người ("Cần ít nhất một người"); phần dư khi chia cộng cho người trả, người trả không chia thì cộng cho người đầu (R-09.8).
  - AC-CD-55.2 — Given chia theo số tiền chưa đủ tổng (RD-22i) Then báo phần còn thiếu, chưa nhận.
  - AC-CD-55.3 — Given đổi số người chia Then số tiền từng người trở về chia đều.
  - AC-CD-55.4 — Given bảng ai đưa ai Then ghép người nợ nhiều nhất với người được nhận nhiều nhất để ít lần đưa tiền; đánh dấu đã đưa báo "Đã ghi: A đưa B <số tiền>".
- **Business rules áp dụng:** R-09.8, R-07.1.
- **Priority:** Could · SOW.
- **Nguồn:** F-55; UF-09; RD-22h, 22i, 22k; man-22.

### FR-CD-56 — Ví
- **Actor:** EU.
- **AC:**
  - AC-CD-56.1 — Given mở Ví Then gom chi tiêu của mọi chuyến mình là thành viên; chưa có thì ghi "Chưa có chi tiêu" và "Khoản chi của mọi chuyến đi sẽ gom ở đây."
- **Priority:** Could · SOW.
- **Nguồn:** F-56; RD-22l, 36; man-22.

### FR-CD-57 — Quét hoá đơn
- **Mô tả:** Chụp hoặc chọn ảnh hoá đơn, AI đọc số tiền, mô tả, nhóm, ngày rồi điền vào biểu mẫu chi tiêu. Chỉ điền ô còn trống, không tự lưu.
- **Actor:** EU.
- **AC:**
  - AC-CD-57.1 — Given chọn ảnh Then đọc rồi điền các ô còn trống (RD-54d); người dùng kiểm rồi tự lưu (R-09.4).
  - AC-CD-57.2 — Given người dùng đã gõ số tiền khác số trên hoá đơn Then giữ số đã gõ, chỉ báo số trên hoá đơn (RD-54f).
  - AC-CD-57.3 — Given không đọc được số tiền (RD-54e) hoặc ảnh không có hoá đơn (RD-54g) Then báo rõ.
  - AC-CD-57.4 — Bỏ 23/12 (Sang chốt): không có hạn mức quét theo ngày, bỏ RD-54h.
  - AC-CD-57.5 — Given ảnh hoá đơn Then bỏ toạ độ GPS, tối đa 10 MB (NFR-03).
- **Business rules áp dụng:** R-09.4.
- **Phụ thuộc:** E-04.
- **Priority:** Could · Cần CR.
- **Nguồn:** F-57; UF-09; RD-54, 54b–54h; man-54.

### Nhóm E · Khám phá và cộng đồng (FR-KP)

Quy tắc chung của nhóm E: người đã chặn nhau không thấy bài, trang, tin nhắn của nhau (R-12.1). Ảnh tải lên bỏ toạ độ GPS, tối đa 10 MB, kiểm nội dung trước khi công khai (NFR-03). Dữ liệu thiếu hiện "chưa xác định" (BR-01).

### FR-KP-58 — Chi tiết địa điểm
- **Mô tả:** Ảnh, điểm đánh giá, giờ mở cửa, thời lượng, chi phí, món, bản đồ nhỏ, nơi gần trong 15 km, liên kết nhà cung cấp. Thêm nơi vào một chuyến chưa đi xong.
- **Actor:** EU.
- **AC:**
  - AC-KP-58.1 — Given thiếu giờ mở cửa, giá, thời lượng hoặc đánh giá Then ghi "chưa xác định" từng phần (RD-06d–06g); không hiện 0.
  - AC-KP-58.2 — Given phần nơi gần Then chỉ nơi trong 15 km, gần trước.
  - AC-KP-58.3 — Given thêm vào chuyến (RD-06h, 06i, M02) Then chỉ chọn chuyến chưa đi xong; chuyến ở xa nơi này thì nói trước. Chỗ ở thì thành chỗ nghỉ của chuyến ("Đã đổi chỗ ở của chuyến <tên>"); nơi khác chọn ngày và giờ như FR-LT-30.
  - AC-KP-58.4 — Given nơi chưa có dữ liệu ở thành phố đó Then ghi "chưa hỗ trợ" (R-11.1).
- **Business rules áp dụng:** R-11.1, BR-01.
- **Phụ thuộc:** E-06, E-05.
- **Priority:** Must · SOW.
- **Nguồn:** F-58; UF-11; RD-06, 06b, 06d–06i; man-06.

### FR-KP-59 — Đã lưu
- **Mô tả:** Lưu địa điểm kèm ghi chú, lưu bài check-in, lưu lịch trình của người khác. Danh sách Đã lưu ở trang cá nhân.
- **Actor:** EU.
- **AC:**
  - AC-KP-59.1 — Given lưu một nơi Then ghi chú lúc lưu đi kèm, hiện ở Đã lưu (RD-36m, 36n).
  - AC-KP-59.2 — Given bỏ lưu Then báo "Đã bỏ lưu".
  - AC-KP-59.3 — Given nội dung đã lưu bị gỡ hoặc người đăng chặn mình Then mục đó không còn hiện. `[derived]`
- **Priority:** Should · SOW.
- **Nguồn:** F-59; UF-11; RD-06h, 36m, 36n, 02; man-36.

### FR-KP-60 — Chấm sao và đánh giá địa điểm
- **Actor:** EU.
- **AC:**
  - AC-KP-60.1 — Given chấm sao Then điểm chung cộng lần chấm của mình; chưa ai chấm thì "Đánh giá: Không có" (Sang chốt 30/12/2026).
  - AC-KP-60.2 — Given xoá đánh giá của mình Then báo "Đã xoá đánh giá", điểm chung tính lại.
  - AC-KP-60.3 — Given "có trong lịch trình của ai" (RD-06l) Then chỉ hiện chuyến công khai có ghé nơi này, của mình chỉ khi đã đăng công khai.
- **Priority:** Could · SOW.
- **Nguồn:** F-60; UF-11; RD-06k, 06l; man-06.

### FR-KP-61 — Bảng tin Khám phá
- **Mô tả:** Ba tab vuốt ngang: nơi đang ở (bài trong 15 km, gần trước), Dành cho bạn, Bạn bè.
- **Actor:** EU.
- **AC:**
  - AC-KP-61.1 — Given tab nơi đang ở Then bài trong 15 km, gần trước; chưa cho vị trí thì theo thành phố của chuyến đang đi hoặc thành phố đã chọn `[derived]`.
  - AC-KP-61.2 — Given tab Bạn bè Then bài của người mình theo dõi, mới trước.
  - AC-KP-61.3 — Given ẩn một bài hoặc mọi bài của một người Then báo "Đã ẩn bài này" hoặc "Đã ẩn mọi bài của <tên>" (FR-KP-71).
  - AC-KP-61.4 — Given bài đang hiện bản dịch Then ghi rõ là bản dịch và dịch từ tiếng nào (FR-KP-78).
- **Priority:** Should · SOW.
- **Nguồn:** F-61; UF-12; RD-60, 60b; man-60.

### FR-KP-62 — Check-in
- **Mô tả:** Ba bước: chụp hoặc chọn ảnh (bộ lọc, khung), chọn nơi, viết và chấm. Chỉ cần ảnh và nơi, mọi phần khác bỏ trống được. Ai xem được. Gắn chuyến thì ảnh vào Kỷ niệm, tiền vào Chi tiêu.
- **Actor:** EU.
- **AC:**
  - AC-KP-62.1 — Given chọn quá 6 ảnh Then báo "Mỗi bài tối đa 6 ảnh".
  - AC-KP-62.2 — Given chọn nơi Then gợi ý các nơi trong lịch trình hôm nay và nơi gần chỗ đang đứng; không cho vị trí thì vẫn tìm nơi được (R-09.1).
  - AC-KP-62.3 — Given đăng trong vòng 1 km và trong ngày Then bài được coi là đã xác thực; ở xa vẫn đăng được, chỉ báo (R-09.6). Nơi tính khoảng cách `[chờ xác nhận — OQ-28]`.
  - AC-KP-62.4 — Given chấm 4 mặt (đồ ăn, giá cả, không gian, dịch vụ) Then hiện ở trang chi tiết bài; nơi không bán đồ ăn thì không hỏi mặt đồ ăn.
  - AC-KP-62.5 — Given đang đi một chuyến và nơi nằm trong vùng của chuyến Then gắn sẵn chuyến; chỉ chuyến đã bắt đầu mới gắn được; gỡ chuyến thì gỡ đúng ảnh và khoản chi đã thêm (R-09.7).
  - AC-KP-62.6 — Given lời kể Then chỉ giữ in đậm, in nghiêng, danh sách và xuống dòng.
  - AC-KP-62.7 — Given sửa hoặc xoá bài Then báo "Đã lưu bài" hoặc "Đã xoá bài".
- **Business rules áp dụng:** R-09.1, R-09.6, R-09.7, NFR-03.
- **Phụ thuộc:** FR-CD-44, FR-CD-54.
- **Priority:** Should · SOW.
- **Nguồn:** F-62; UF-09; RD-50, M05; man-50.

### FR-KP-63 — Bình luận, thích, gửi bài
- **Mô tả:** Bình luận mở thành tấm trượt trên bảng tin; trả lời, thích, xoá. Bài đầy đủ. Gửi bài cho bạn bè hoặc nhóm của chuyến. Đưa nơi trong bài vào một chuyến.
- **Actor:** EU.
- **AC:**
  - AC-KP-63.1 — Given trả lời một bình luận Then câu trả lời đứng ngay dưới câu được trả lời.
  - AC-KP-63.2 — Given xoá bình luận Then các câu trả lời của nó cũng không hiện, báo "Đã xoá bình luận".
  - AC-KP-63.3 — Given thêm nơi trong bài vào chuyến Then chỉ chuyến chưa đi xong, nơi vào "gợi ý chưa xếp giờ", báo "Đã thêm vào chuyến <tên>, phần Chưa xếp giờ".
  - AC-KP-63.4 — Given gửi bài (M04) Then chọn được nhiều nơi nhận: bạn bè, nhóm của chuyến.
- **Priority:** Should · SOW (gửi cho nhóm: Cần CR).
- **Nguồn:** F-63; UF-12; RD-09, M04; man-09.

### FR-KP-64 — Xem chuyến được chia sẻ, chép, nhờ AI chỉnh
- **Mô tả:** Xem chuyến của người khác kiểu câu chuyện hoặc gọn. Chép nguyên vào Chuyến đi của tôi, hoặc nhờ AI chỉnh theo số ngày, số người, ngân sách.
- **Actor:** EU.
- **AC:**
  - AC-KP-64.1 — Given xem Then chỉ thấy những phần người đăng cho xem (R-08.7).
  - AC-KP-64.2 — Given chép Then hỏi ngày đi (không trước hôm nay; điền sẵn ngày gốc nếu người đăng cho xem và chưa qua) và ngân sách (bắt buộc cả hai), số người (tuỳ chọn) theo RD-31 (`community-api.md` §2.9 đã ký), rồi báo "Đã chép vào Chuyến đi của tôi"; đã chép rồi thì mở lại bản đã chép, không hỏi lại, không tạo bản trùng (R-08.5; Sang chốt 23/12, theo staging; bản trước: chép ngay, ngày mai).
  - AC-KP-64.3 — Given nhờ AI chỉnh Then mở ra đã chọn sẵn theo chuyến gốc; chạy một lượt lên lịch; ba bản chỉnh dựng từ lịch gốc, không giữ được hết thì ghi rõ đã bỏ gì (R-08.6).
  - AC-KP-64.4 — Given chuyến khác đang có lượt AI chạy When nhờ AI chỉnh Then vẫn chạy: bản chỉnh là chuyến mới, có lượt riêng (R-03.1; Sang chốt 23/12, theo staging).
  - AC-KP-64.5 — Given Trang chủ "Lịch trình mọi người đã đi" When bấm "Dùng lịch này" Then như AC-KP-64.3, RD-62 ghi "3 phương án từ lịch của <tên>". Mở lại mục này 31/12 (Sang chốt, thay chốt ẩn 24/12), đọc `GET /community/feed?tab=for_you`; staging chưa có nhờ AI chỉnh nên nút mở RD-10 kèm tấm chọn chép nguyên hoặc nhờ AI chỉnh (journal `2026-12-31-trang-chu-lich-trinh-moi-nguoi.md`).
- **Business rules áp dụng:** R-08.5 → R-08.7.
- **Phụ thuộc:** FR-AI-19, FR-AI-20.
- **Priority:** Should · SOW.
- **Nguồn:** F-64; UF-08; RD-10–10i, 01; man-10, man-62.

### FR-KP-65 — Tìm tổng hợp
- **Mô tả:** Một ô tìm cho người, bài check-in, lịch trình chia sẻ, địa điểm, chỗ ở, tour, sự kiện. Gõ không dấu. Tìm gần đây.
- **Actor:** EU.
- **AC:**
  - AC-KP-65.1 — Given chưa gõ Then hiện gợi ý và tìm gần đây; gõ rồi thì thẻ lọc loại và kết quả từng loại.
  - AC-KP-65.2 — Given gõ không dấu Then ra kết quả có dấu tương ứng (như AC-LT-30.2).
  - AC-KP-65.3 — Given mở một kết quả Then lưu lời tìm vào tìm gần đây.
  - AC-KP-65.4 — Given người đã chặn mình hoặc bị mình chặn Then không ra trong kết quả (R-12.1). `[derived]`
- **Priority:** Should · Cần CR.
- **Nguồn:** F-65; UF-11; RD-04; man-04.

### FR-KP-66 — Bản đồ khám phá
- **Mô tả:** Bản đồ cả thành phố, 7 lớp: đề xuất, bạn bè, sự kiện, tham quan, ăn uống, tour và vé, lịch trình. Tìm lại ở khu vực đang xem, đổi thành phố, gần bạn.
- **Actor:** EU.
- **AC:**
  - AC-KP-66.1 — Given kéo bản đồ đi xa Then hiện nút tìm lại ở khu vực đang xem; bấm thì báo "Đã tìm lại trong khu vực đang xem."
  - AC-KP-66.2 — Given bấm gần bạn Then xin quyền vị trí lúc đó, kèm lý do; từ chối thì báo "Bản đồ vẫn dùng được khi không bật vị trí." (NFR-06).
  - AC-KP-66.3 — Given lớp Sự kiện Then ghim nằm đúng nơi tổ chức.
  - AC-KP-66.4 — Given tên ghim đè nhau Then ẩn tên, ghim vẫn bấm được.
- **Phụ thuộc:** E-05, E-06.
- **Priority:** Could · Cần CR.
- **Nguồn:** F-66; UF-11; RD-02, M05; man-02.

### FR-KP-67 — Sự kiện
- **Mô tả:** Danh sách sự kiện theo thời gian, trang một sự kiện, tham gia, lưu, thêm vào chuyến đúng ngày diễn ra, ai tham gia.
- **Actor:** EU.
- **AC:**
  - AC-KP-67.1 — Given sự kiện Then nhãn đang diễn ra, sắp tới hoặc chưa rõ ngày; ngày, giờ, phí chưa rõ thì "chưa xác định" (R-11.3).
  - AC-KP-67.2 — Given thêm vào chuyến Then chỉ hiện chuyến trùng ngày diễn ra; sự kiện chưa rõ ngày thì người dùng tự chọn ngày (R-11.3).
  - AC-KP-67.3 — Given lịch hằng tháng theo ngày âm lịch Then app đổi sang ngày dương (journal mục 21).
  - AC-KP-67.4 — Given quản trị đổi ngày hoặc giờ Then người đã tham gia nhận thông báo; quá ngày kết thúc thì sự kiện rời app; quản trị ẩn thì người đã thêm vào chuyến vẫn giữ (journal mục 21).
- **Business rules áp dụng:** R-11.3, BR-01.
- **Phụ thuộc:** AD-07.
- **Priority:** Could · Cần CR.
- **Nguồn:** F-67; UF-11; RD-25, 04f, 04g; man-25; journal mục 21.

### FR-KP-68 — Trang cá nhân
- **Mô tả:** Tên, tên người dùng duy nhất, ảnh đại diện, giới thiệu, liên kết mạng xã hội, bản đồ thành phố đã tới, bài và chuyến kèm mức xem.
- **Actor:** EU.
- **AC:**
  - AC-KP-68.1 — Given đổi tên người dùng trùng người khác Then không lưu được; tên người dùng là thứ người khác gõ để mời vào chuyến (R-12.4).
  - AC-KP-68.2 — Given dán cả đường link mạng xã hội Then chỉ giữ tên.
  - AC-KP-68.3 — Given bản đồ nơi đã tới Then lấy từ chuyến đang đi, đã đi và check-in; nơi tự đặt tên không có vị trí thì không lên bản đồ.
  - AC-KP-68.4 — Given hồ sơ mới Then mặc định riêng tư (R-12.4).
  - AC-KP-68.5 — Given lưu hồ sơ hoặc đổi ảnh đại diện Then báo "Đã lưu hồ sơ" hoặc "Đã đổi ảnh đại diện"; ảnh mới hiện ở mọi chỗ có hình của mình.
- **Business rules áp dụng:** R-12.4, NFR-03.
- **Priority:** Should · SOW (trang cá nhân) · Cần CR (liên kết mạng xã hội).
- **Nguồn:** F-68; UF-12; RD-36–36h, 36k, 36l; man-36.

### FR-KP-69 — Theo dõi
- **Actor:** EU.
- **AC:**
  - AC-KP-69.1 — Given bỏ theo dõi trong danh sách Then dòng đó vẫn giữ để lỡ tay còn bấm lại được.
  - AC-KP-69.2 — Given chặn một người Then bỏ theo dõi luôn hai chiều; bỏ chặn không tự theo dõi lại.
- **Priority:** Should · SOW.
- **Nguồn:** F-69; UF-12; RD-36i, 08, 04d; man-36, man-08.

### FR-KP-70 — Trang người khác
- **Mô tả:** Giới thiệu, bài, chuyến được chia sẻ, chuyến hai người đã đi cùng nhau, mời vào chuyến, nhắn tin.
- **Actor:** EU.
- **AC:**
  - AC-KP-70.1 — Given xem Then chỉ thấy bài và chuyến người đó cho mình xem; chuyến đi cùng nhau xếp gần đây trước.
  - AC-KP-70.2 — Given mời vào chuyến Then chọn chuyến của mình (M02), báo "Đã mời <tên> vào chuyến <tên chuyến>" (FR-CD-45).
- **Priority:** Should · SOW.
- **Nguồn:** F-70; UF-12; RD-08–08h; man-08.

### FR-KP-71 — Ẩn, chặn, báo cáo
- **Mô tả:** Ẩn một bài, ẩn mọi bài của một người, chặn, bỏ chặn, báo cáo người, bài, bình luận, tin nhắn. Danh sách người đã chặn ở Quyền riêng tư.
- **Actor:** EU.
- **AC:**
  - AC-KP-71.1 — Given chặn Then báo "Đã chặn <tên>"; hai người không thấy bài, trang, tin nhắn của nhau (R-12.1).
  - AC-KP-71.2 — Given bỏ chặn ở Quyền riêng tư (RD-47e, 47f) Then báo "Đã bỏ chặn <tên>".
  - AC-KP-71.3 — Given báo cáo Then chọn lý do (M03), báo "Đã gửi báo cáo"; vào hàng AD-02; người bị báo không biết ai báo; báo tin nhắn thì quản trị chỉ thấy đúng tin đó (R-12.2).
  - AC-KP-71.4 — Given quản trị xử lý xong Then mọi người báo nhận thông báo kết quả (journal mục 17).
- **Business rules áp dụng:** R-12.1, R-12.2.
- **Phụ thuộc:** AD-02, AD-03.
- **Priority:** Must · SOW.
- **Nguồn:** F-71; UF-12; RD-08g, 08i–08l, 60g, 47e, 47f, M03; journal mục 16, 17.

### FR-KP-72 — Trò chuyện nhóm của chuyến
- **Mô tả:** Mỗi chuyến có người đi cùng có một nhóm chat. Gọi @La Cà, bình chọn trong chat, gửi ảnh và nơi trong lịch, trả lời, thả tim, thu hồi, tắt thông báo.
- **Actor:** EU (thành viên chuyến).
- **AC:**
  - AC-KP-72.1 — Given gõ @ Then hiện người để gọi; gọi La Cà thì hiện câu hỏi mẫu (R-12.3).
  - AC-KP-72.2 — Given La Cà trả lời trong nhóm Then chỉ đọc dữ liệu của chuyến; điều không có thì nói là "chưa xác định".
  - AC-KP-72.3 — Given thu hồi tin nhắn Then báo "Đã thu hồi tin nhắn".
  - AC-KP-72.4 — Given tin mới hoặc thay đổi chuyến Then đồng bộ tức thì; rớt kết nối thì tải lại theo con trỏ `since` (R-12.5).
  - AC-KP-72.5 — Given chuyến đi một mình Then nhóm chỉ hiện khi đã mở chat.
- **Business rules áp dụng:** R-12.3, R-12.5.
- **Phụ thuộc:** E-04; E-03.
- **Priority:** Could · Cần CR.
- **Nguồn:** F-72; UF-12; RD-03–03f, 03h–03k, 03m, 03n; man-03.

### FR-KP-73 — Nhắn riêng
- **Actor:** EU.
- **AC:**
  - AC-KP-73.1 — Given nhắn riêng Then gửi được nơi mình đã lưu (nhóm thì gửi nơi trong lịch của chuyến).
  - AC-KP-73.2 — Given người đã chặn nhau Then không nhắn được (R-12.1).
- **Priority:** Could · Cần CR.
- **Nguồn:** F-73; UF-12; RD-03g, 03l, M04; man-03.

### FR-KP-74 — Đóng góp địa điểm
- **Mô tả:** Gửi nơi mới bằng link Google Maps hoặc ghim trên bản đồ. Đóng góp của tôi: trạng thái đang chờ, đã nhận, chưa nhận kèm lý do; sửa, rút lại.
- **Actor:** EU.
- **AC:**
  - AC-KP-74.1 — Given dán link Then nhận link rút gọn hoặc link đầy đủ có tên nơi; kết quả kiểm link nằm ngay dưới ô.
  - AC-KP-74.2 — Given nơi đã có trong app Then không gửi trùng, mở nơi có sẵn (R-11.5).
  - AC-KP-74.3 — Given rút lại khi đang chờ Then báo "Đã rút lại".
  - AC-KP-74.4 — Given quản trị chưa nhận Then người gửi thấy đúng lý do quản trị chọn (journal mục 19).
- **Business rules áp dụng:** R-11.2, R-11.5.
- **Phụ thuộc:** AD-05.
- **Priority:** Could · Cần CR.
- **Nguồn:** F-74; UF-11; RD-42–42h, 42j; man-42.

### FR-KP-75 — Đề xuất sửa, báo đóng cửa
- **Actor:** EU.
- **AC:**
  - AC-KP-75.1 — Given gửi đề xuất sửa hoặc báo đóng cửa Then báo "Đã gửi đề xuất. Cảm ơn bạn", vào hàng AD-05; kết quả ở Đóng góp của tôi (R-11.2).
- **Business rules áp dụng:** R-11.2.
- **Priority:** Could · Cần CR.
- **Nguồn:** F-75; UF-11; RD-06m, 06n, 42i; man-06.

### FR-KP-76 — Hộp thông báo
- **Mô tả:** Ba tab: Tất cả, Lời mời, Yêu cầu. Gồm nhắc lịch, hai người cùng sửa, phương án AI đã xong, bài mới của người mình theo dõi. Đọc hết.
- **Actor:** EU.
- **AC:**
  - AC-KP-76.1 — Given bấm đọc hết Then mọi thông báo thành đã đọc, báo "Đã đọc hết".
  - AC-KP-76.2 — Given tab Yêu cầu trống Then ghi chưa có yêu cầu (RD-05d).
  - AC-KP-76.3 — Given chạm thông báo phương án AI đã xong Then mở RD-62 của chuyến đó (R-03.7).
- **Priority:** Should · SOW.
- **Nguồn:** F-76; UF-03, UF-07; RD-05–05d; man-05.

### FR-KP-77 — Thông báo đẩy
- **Actor:** SYS → EU.
- **AC:**
  - AC-KP-77.1 — Given chưa có chuyến nào Then chưa từng xin quyền thông báo; chỉ xin khi người dùng bấm bật (R-13.1, RD-05e, 05f).
  - AC-KP-77.2 — Given loại thông báo bị tắt ở Cài đặt (FR-TK-12) Then không gửi loại đó.
- **Business rules áp dụng:** R-13.1, NFR-06.
- **Phụ thuộc:** E-03.
- **Priority:** Should · SOW.
- **Nguồn:** F-77; UF-13; RD-05e, 05f, M05; man-05.

### FR-KP-78 — Tự dịch bài
- **Mô tả:** Bài viết tiếng khác dịch sang tiếng Việt. Công tắc "Tự động dịch bài viết" ở Cài đặt; từng bài có nút "Dịch sang tiếng Việt".
- **Actor:** EU.
- **AC:**
  - AC-KP-78.1 — Given bài đang hiện bản dịch Then ghi "Đã dịch từ <tiếng>", xem lại bản gốc được.
  - AC-KP-78.2 — Given app chỉ có tiếng Việt (journal mục 36) Then chỉ dịch sang tiếng Việt.
  - AC-KP-78.3 — Given dịch Then app gọi Backend, Backend gọi dịch vụ dịch máy riêng (E-11) (journal mục 44).
- **Business rules áp dụng:** R-11.6.
- **Phụ thuộc:** E-11 (dịch máy riêng qua Backend, Sang chốt OQ-25 ngày 15/12).
- **Priority:** Could · Cần CR.
- **Nguồn:** F-78; UF-11; RD-39, 60; man-39, man-60.

### Nhóm F · Quản trị (FR-QT, web `admin.html`)

Quy tắc chung của nhóm F: quản trị viên đăng nhập ở AD-01, bắt buộc nhập mã 6 số mỗi lần (R-14.1). Tài khoản quản trị do kỹ thuật tạo và thu hồi bằng lệnh trên máy chủ; lần đầu đăng nhập thì quét mã để cài ứng dụng tạo mã 6 số; chỉ một cấp quản trị, không có màn quản lý quản trị viên (Sang chốt OQ-26 ngày 15/12). Mọi thao tác ở AD-01 tới AD-09, kể cả đăng nhập, ghi vào nhật ký (FR-QT-86). Việc nào hoàn tác được thì nút hiện 5 giây. Quản trị viên không sửa nội dung của người dùng, không đọc tin nhắn ngoài tin bị báo cáo (Mục 2).

### FR-QT-80 — Xử lý báo cáo
- **Mô tả:** Hàng chờ báo cáo (AD-02) và chi tiết một báo cáo (AD-03): xem nội dung, giữ nguyên, ẩn, hoặc khoá người đăng (FR-QT-81). Người báo nhận kết quả.
- **Actor:** AD.
- **AC:**
  - AC-QT-80.1 — Given nhiều người báo cùng một nội dung Then gộp một dòng; hàng xếp theo lượt báo giảm dần, bằng nhau thì cái chờ lâu hơn trước (R-14.2).
  - AC-QT-80.2 — Given báo cáo tin nhắn Then chỉ hiện đúng tin bị báo (R-12.2).
  - AC-QT-80.3 — Given bấm "Giữ nguyên" Then làm ngay; ẩn thì phải xác nhận. Cả hai hoàn tác được trong 5 giây (R-14.4).
  - AC-QT-80.4 — Given xử lý xong Then mọi người báo nhận thông báo kết quả; người bị báo không biết ai báo (R-14.4, R-12.2).
  - AC-QT-80.5 — Given nội dung bị ẩn Then người đăng nhận "vi phạm quy tắc cộng đồng", không ghi lý do cụ thể (R-14.4).
- **Business rules áp dụng:** R-12.2, R-14.2, R-14.4.
- **Priority:** Must · Cần CR.
- **Nguồn:** F-80; UF-14; AD-02, AD-03; ad-02.js, ad-03.js; journal mục 16, 17.

### FR-QT-81 — Khoá và mở khoá tài khoản
- **Actor:** AD.
- **AC:**
  - AC-QT-81.1 — Given khoá tài khoản (phải xác nhận) Then đăng xuất mọi máy; mọi bài, bình luận, lịch trình chia sẻ ẩn với tất cả (R-14.3); người đó đăng nhập thì thấy màn tài khoản bị khoá (FR-TK-05).
  - AC-QT-81.2 — Given mở khoá ở AD-04 (phải xác nhận) Then người dùng nhận email; nội dung hiện lại, trừ nội dung đã ẩn vì báo cáo (R-14.5).
  - AC-QT-81.3 — Given khoá hoặc mở khoá Then hoàn tác được trong 5 giây (R-14.4, R-14.5).
  - AC-QT-81.4 — Given người bị khoá muốn xem lại Then qua email hỗ trợ (RD-71); AD-04 không có hàng chờ yêu cầu xem lại (journal mục 18).
- **Business rules áp dụng:** R-14.3 → R-14.5.
- **Phụ thuộc:** E-02.
- **Priority:** Must · Cần CR.
- **Nguồn:** F-81; UF-14; AD-03, AD-04; journal mục 17, 18.

### FR-QT-82 — Duyệt đóng góp địa điểm
- **Mô tả:** Hàng chờ AD-05: địa điểm mới, đề xuất sửa, báo đóng cửa. Nhận hoặc chưa nhận kèm lý do có sẵn.
- **Actor:** AD.
- **AC:**
  - AC-QT-82.1 — Given chưa nhận Then chọn lý do có sẵn; người gửi thấy đúng câu đó ở Đóng góp của tôi (R-14.6).
  - AC-QT-82.2 — Given nhiều báo đóng cửa cùng một nơi Then gộp theo địa điểm (R-14.6).
  - AC-QT-82.3 — Given nơi mới gần nơi có sẵn và tên giống Then hệ thống gắn nhãn "Có thể trùng"; quản trị viên quyết (R-14.6).
  - AC-QT-82.4 — Given xử lý xong Then mục rời hàng chờ, lịch sử xem ở AD-10.
- **Business rules áp dụng:** R-14.6, R-11.2.
- **Priority:** Could · Cần CR.
- **Nguồn:** F-82; UF-14; AD-05; journal mục 19.

### FR-QT-83 — Danh mục tour và sự kiện
- **Actor:** AD.
- **AC:**
  - AC-QT-83.1 — Given lưu tour Then bắt buộc tên, điểm đến, nhà cung cấp, ít nhất một ảnh; link nhà cung cấp không bắt buộc; giá và thời lượng để trống thì app hiện "chưa xác định" (journal mục 20).
  - AC-QT-83.2 — Given lưu sự kiện Then bắt buộc tên, loại, điểm đến, nơi tổ chức, ít nhất một ảnh; link ban tổ chức không bắt buộc, phải là https; lịch chọn một trong 5 kiểu: chưa công bố, một ngày, từ ngày đến ngày, hằng tuần theo thứ, hằng tháng theo ngày âm lịch; phí chọn miễn phí, có phí (nhập giá) hoặc chưa rõ (journal mục 21).
  - AC-QT-83.3 — Given lưu Then hiện trong app ngay, không duyệt lần hai (R-14.7).
  - AC-QT-83.4 — Given muốn bỏ một tour hoặc sự kiện Then chỉ ẩn, không xoá; người đã thêm vào lịch vẫn giữ (R-14.7).
  - AC-QT-83.5 — Given đổi ngày hoặc giờ sự kiện Then người đã tham gia nhận thông báo; qua ngày kết thúc thì tự rời app, nằm ở tab Đã kết thúc (journal mục 21).
- **Business rules áp dụng:** R-14.7, R-11.3, R-11.4, BR-01.
- **Priority:** Could · Cần CR.
- **Nguồn:** F-83; UF-14; AD-06, AD-07; journal mục 20, 21.

### FR-QT-84 — Hạn mức AI (bỏ)
- **Priority:** Won't. Sang chốt 23/12 bỏ hạn mức AI theo ngày (journal 2026-12-23-plan-noi-backend-luong-chuyen.md). Bỏ AC-QT-84.1 tới 84.4, R-14.8, màn AD-08.
- **Nguồn:** F-84 (Won't).

### FR-QT-85 — Góp ý và báo lỗi
- **Actor:** AD.
- **AC:**
  - AC-QT-85.1 — Given danh sách Then mới nhất lên đầu; mỗi mục kèm phiên bản app, đời máy, phiên bản Android, màn đang mở.
  - AC-QT-85.2 — Given đánh dấu đã xử lý hoặc mở lại Then không cần xác nhận, hoàn tác được trong 5 giây; chỉ lưu ai xử lý lúc nào; người gửi không nhận thông báo (R-14.9).
  - AC-QT-85.3 — Given xem Then không có ghi chú nội bộ, không gắn người phụ trách (journal mục 23).
- **Business rules áp dụng:** R-14.9, R-13.2.
- **Priority:** Should · Cần CR.
- **Nguồn:** F-85; UF-14; AD-09; journal mục 23.

### FR-QT-86 — Nhật ký thao tác quản trị
- **Actor:** AD.
- **AC:**
  - AC-QT-86.1 — Given mọi thao tác ở AD-01 tới AD-09, kể cả đăng nhập quản trị (trình duyệt, máy, có mã 6 số) Then ghi một dòng (R-14.10).
  - AC-QT-86.2 — Given thao tác đổi giá trị Then ghi giá trị trước và sau.
  - AC-QT-86.3 — Given hoàn tác trong 5 giây Then vẫn ghi; dòng gốc gắn nhãn "Đã hoàn tác".
  - AC-QT-86.4 — Given bất kỳ ai Then không sửa, không xoá được dòng nhật ký.
  - AC-QT-86.5 — Given lọc Then lọc theo khu vực và người làm; chưa có lọc khoảng ngày và xuất tệp. Thời gian lưu: OQ-10.
- **Business rules áp dụng:** R-14.10, NFR-14, NFR-15.
- **Priority:** Should · Cần CR.
- **Nguồn:** F-86; UF-14; AD-10; journal mục 24.

### Nhóm G · Nền tảng (FR-NN, không có màn)

### FR-NN-87 — Xử lý ảnh tải lên
- **Actor:** SYS.
- **AC:**
  - AC-NN-87.1 — Given ảnh tải lên (bìa, kỷ niệm, check-in, hoá đơn, ảnh đại diện, ảnh gửi La Cà) Then máy chủ bỏ toạ độ GPS trước khi lưu (R-09.7, NFR-03).
  - AC-NN-87.2 — Given ảnh quá 10 MB Then không nhận, báo cho người dùng.
  - AC-NN-87.3 — Given ảnh sẽ công khai (bài, ảnh đại diện) Then kiểm nội dung trước khi công khai; không đạt thì không hiện. Kiểm ngay khi tải lên; ảnh không đạt thì bài chưa đăng được, báo "Ảnh này không phù hợp quy tắc cộng đồng", người dùng bỏ ảnh đó rồi đăng (Sang chốt OQ-27 ngày 15/12).
- **Priority:** Must · SOW.
- **Nguồn:** F-87; R-09.7; journal mục 8.

### FR-NN-88 — Danh mục điểm đến và dữ liệu địa điểm
- **Actor:** SYS.
- **AC:**
  - AC-NN-88.1 — Given điểm đến Then mọi nơi ở Việt Nam chọn được; dữ liệu nạp dần (R-11.1).
  - AC-NN-88.2 — Given nơi chưa có dữ liệu Then app hiện "chưa hỗ trợ"; thiếu từng phần thì "chưa xác định" (BR-01).
  - AC-NN-88.3 — Given ảnh địa điểm Then theo E-06; chưa có field ảnh thì hiện biểu tượng (BLOCKERS B-06).
- **Phụ thuộc:** E-06.
- **Priority:** Must · SOW.
- **Nguồn:** F-88; R-11.1; FL Config digest.

### FR-NN-89 — Đồng bộ tức thì
- **Actor:** SYS.
- **AC:**
  - AC-NN-89.1 — Given chat và thay đổi chuyến chung Then đồng bộ tức thì qua WebSocket (R-12.5).
  - AC-NN-89.2 — Given rớt kết nối Then khi nối lại, tải phần còn thiếu theo con trỏ `since`, không mất tin, không trùng tin.
- **Priority:** Should · SOW.
- **Nguồn:** F-89; R-12.5; journal mục 8.

### FR-NN-90 — Bộ lập lịch nhắc và thông báo đẩy
- **Actor:** SYS.
- **AC:**
  - AC-NN-90.1 — Given hoạt động có giờ trong chuyến đang đi Then máy chủ đặt nhắc đúng 30 phút trước, chỉ khi người dùng bật loại thông báo này (R-09.3, FR-CD-53).
  - AC-NN-90.2 — Given giờ hoạt động đổi hoặc hoạt động bị xoá Then nhắc cũ bị huỷ, nhắc mới đặt theo giờ mới. `[derived]`
  - AC-NN-90.3 — Given thông báo đẩy khác (lời mời, phương án AI xong, hai người cùng sửa, kết quả báo cáo) Then gửi qua E-03 theo công tắc từng loại (FR-TK-12).
- **Phụ thuộc:** E-03.
- **Priority:** Should · SOW.
- **Nguồn:** F-90; R-09.3.

## Mục 4 — Non-Functional Requirements

| Mã | Nhóm | Yêu cầu đo được | Nguồn |
|---|---|---|---|
| NFR-01 | Security | Token chỉ lưu ở kho bảo mật của hệ điều hành (Keystore), không lưu ở bộ nhớ thường. Tắt sao lưu tự động cho vùng chứa phiên | rule 02, rule 00 §D |
| NFR-02 | Privacy | Không ghi log mật khẩu, token, email, vị trí ở app và máy chủ. Không lưu toạ độ người dùng | rule 00 §D, rule 04, journal mục 9 |
| NFR-03 | Privacy | Ảnh tải lên bỏ toạ độ GPS trước khi lưu, tối đa 10 MB, kiểm nội dung trước khi công khai | journal mục 8, F-87 |
| NFR-04 | Privacy | Thông tin hộ chiếu không rời máy. PDF, Word, video dựng trên máy | F-50, journal mục 8 |
| NFR-05 | Compliance | Xoá tài khoản có trong app và trên web, 2 bước, đăng xuất sau khi xoá | rule 00 §D, F-08 |
| NFR-06 | Compliance | Mọi quyền máy (vị trí, máy ảnh, ảnh, thông báo) chỉ xin khi người dùng bấm vào tính năng cần quyền, kèm giải thích; từ chối thì tính năng khác vẫn chạy. Không xin quyền vị trí nền (journal mục 35) | rule 04, R-09.1, R-13.1 |
| NFR-07 | Compliance | Data safety khai đúng mọi SDK. Không thu analytics | rule 02 |
| NFR-08 | Compliance | targetSdk, compileSdk 36; minSdk 26 | rule 02 |
| NFR-09 | Performance | Lên lịch bằng AI quá 60 giây thì máy chủ dừng lượt. App hỏi trạng thái 2 giây một lần | R-03.3, R-03.6 |
| NFR-10 | Availability | Mọi màn có dữ liệu máy chủ có đủ 4 trạng thái: đang tải, rỗng, lỗi có Thử lại, mất mạng | rule 04 |
| NFR-11 | a11y | Vùng chạm tối thiểu 48dp; cỡ chữ hệ thống 130% không vỡ bố cục; nội dung có mô tả cho trình đọc màn hình | rule 04 |
| NFR-12 | i18n | Chuỗi hiển thị qua tệp ngôn ngữ, không viết cứng trong màn. Tiền VND định dạng `1.250.000 đ` | rule 02, rule 04 |
| NFR-13 | Concurrency | Sửa lịch bằng một lần lưu cả lịch kèm `version` của lịch; khác `version` là xung đột (Sang chốt 23/12, theo staging; bản trước: `version` từng hoạt động). POST tạo dữ liệu hoặc gọi AI gửi `Idempotency-Key`, thử lại giữ nguyên khoá | journal mục 8, rule 04 |
| NFR-14 | Audit trail | Mọi thao tác quản trị ghi nhật ký chỉ đọc, ghi trước và sau khi đổi giá trị. Thay đổi trong chuyến chung ghi nhật ký thay đổi | R-14.10, R-07.6 |
| NFR-15 | Data retention | Xoá tài khoản: dữ liệu chính xoá ngay; bản sao lưu và nhật ký hệ thống xoá trong tối đa 30 ngày. Thời gian lưu nhật ký quản trị `[chờ xác nhận — OQ-10]` (đề xuất 1 năm) | RD-74, journal mục 24 |
| NFR-16 | Backup / recovery | `[chờ xác nhận — OQ-11]` | nguồn im lặng |
| NFR-17 | Rate limit | Không có hạn mức AI theo ngày (Sang chốt 23/12); khoá đăng nhập khi sai mật khẩu nhiều lần do Firebase đặt (AC-TK-05.1). Chặn lạm dụng ở đăng ký, quên mật khẩu, xoá trên web, gửi lại email `[chờ xác nhận — OQ-12]` | R-01.4 |

## Mục 5 — Data entities

Nhóm A khai các thực thể của tài khoản, nhóm B khai chuyến đi và lên lịch bằng AI, nhóm C khai lịch trình và trợ lý, nhóm D khai chuyến chung, chia sẻ, chi tiêu, nhóm E khai khám phá và cộng đồng, nhóm F khai quản trị.

| Entity | Thuộc tính chính | Quan hệ | PII / nhạy cảm | Nguồn |
|---|---|---|---|---|
| Tài khoản | email, tên hiển thị, cách đăng nhập (mật khẩu · Google), mật khẩu, lúc xác nhận 18 tuổi, trạng thái, tên người dùng (duy nhất, khác tên hiển thị) | 1-1 Hồ sơ du lịch, 1-1 Cài đặt, 1-n Phiên | email, tên hiển thị: PII · mật khẩu: nhạy cảm | F-01, F-02, F-68 |
| Phiên đăng nhập | máy, lúc mở, lúc hết hạn | n-1 Tài khoản | token: nhạy cảm | F-05, NFR-01 |
| Hồ sơ du lịch | sở thích, phong cách, phương tiện đi xa, đi gần, ngân sách thường dùng, tuổi | 1-1 Tài khoản | tuổi: PII | F-07 |
| Cài đặt | tiền tệ, giao diện tối, công tắc từng loại thông báo, gửi báo cáo lỗi, La Cà nhớ sở thích | 1-1 Tài khoản | — | F-10 → F-12 |
| Liên kết email | loại (xác minh · đặt lại mật khẩu · xoá tài khoản), hết hạn lúc nào, đã dùng chưa | n-1 Tài khoản | — | F-03, F-04, F-08 |
| Góp ý | loại (Góp ý · Báo lỗi), nội dung ≤1000 ký tự, phiên bản app, đời máy, phiên bản Android, màn đang mở, lúc gửi, trạng thái, ai xử lý lúc nào | n-1 Tài khoản | — | F-15, journal mục 23 |
| Chuyến đi | câu kể gốc, 1 tới 5 điểm đến có thứ tự, ngày đi, ngày về (tối đa 14 ngày), ngân sách (số tiền VND cho cả chuyến, bỏ trống được), số người, giờ đi và về, sở thích, phương tiện đi xa và đi gần, trạng thái lịch, cờ "chưa khớp" | n-1 Tài khoản (Chủ chuyến), 1-n Lượt lên lịch, 0-1 Lịch trình | — | F-16, F-17, F-23 |
| Lượt lên lịch | chuyến, loại (lần đầu · lên lịch lại), điều muốn đổi, nơi giữ nguyên, trạng thái, lúc bắt đầu, khoá chống trùng | n-1 Chuyến đi, 0-n Phương án | — | F-19, F-22, R-03.3 |
| Phương án | thứ tự máy chủ trả, tên kiểu đi, các ngày và hoạt động, ước tính chi phí, phần "chưa gồm", là phương án thay thế không, danh sách vi phạm, bản đã chỉnh trước khi chọn | n-1 Lượt lên lịch | — | F-20, R-03.11 |
| Báo phương án | phương án, lý do, lúc gửi | n-1 Phương án, n-1 Tài khoản | — | F-21 |
| Lịch trình | các ngày (theo thứ tự, ngày trống được), mục "gợi ý chưa xếp giờ", chỗ ở đang chọn, `version` (NFR-13) | 1-1 Chuyến đi, 1-n Hoạt động, 1-n Chặng | — | F-24, F-26, F-27 |
| Hoạt động | nơi (có sẵn · nhập tay · ghim, toạ độ có thể trống), loại (tham quan · quán · chỗ ở · tour), ngày, giờ bắt đầu, thời lượng, cố định, dự phòng, ghi chú, ngân sách, 3 lựa chọn (quán, chỗ ở) | n-1 Lịch trình | toạ độ do người dùng ghim | F-25, F-28 → F-30 |
| Chặng | từ, tới, phương tiện (8 loại), thời gian, quãng đường, chi phí; chặng tự nhập có giờ đi, giờ tới, ngày tới | n-1 Lịch trình | — | F-31, F-32 |
| Cuộc trò chuyện La Cà | chuyến (có thể trống), các tin (câu hỏi, ảnh, câu trả lời, đề xuất sửa lịch kèm trạng thái đồng ý), lúc tạo | n-1 Tài khoản, n-1 Chuyến đi | ảnh người dùng gửi | F-37 |
| Ghi nhớ La Cà | từng điều nhớ, lúc ghi; công tắc bật tắt | n-1 Tài khoản | sở thích cá nhân | F-38 |
| Thành viên chuyến | chuyến, tài khoản (trống với người chỉ có tên), tên hiển thị, vai trò (CC · NS · NX · TEN), lúc vào | n-1 Chuyến đi, n-1 Tài khoản | — | F-45, R-07.1 |
| Lời mời, yêu cầu vào | chuyến, người mời hoặc người xin, cách (tên người dùng · mã · link), trạng thái, hết hạn (7 ngày), cần Chủ chuyến duyệt | n-1 Chuyến đi | — | F-45, R-07.2, R-07.3 |
| Mã tham gia | chuyến, mã, còn hiệu lực | 1-1 Chuyến đi | — | F-45 |
| Bình chọn | chuyến, loại (nơi · bữa ăn của một ngày), tối đa 5 nơi, phiếu (mỗi thành viên một), trạng thái, nơi thắng | n-1 Chuyến đi | — | F-46 |
| Nhật ký thay đổi | chuyến, ai, lúc nào, thao tác, đối tượng, trước, sau | n-1 Chuyến đi | — | F-47, NFR-14 |
| Chia sẻ | chuyến, mức (riêng tư · chỉ link · công khai), link (đổi khi về riêng tư), phần cho xem, bài trên Khám phá | 1-1 Chuyến đi | — | F-48 |
| Khoản chi | chuyến, số tiền, mô tả, nhóm, ngày, người trả, người chia, cách chia (đều · phần · số tiền), hoạt động gắn, ảnh hoá đơn | n-1 Chuyến đi | ảnh hoá đơn | F-54, F-55, F-57 |
| Lần đưa tiền | chuyến, từ, tới, số tiền, đã đưa | n-1 Chuyến đi | — | F-55 |
| Kỷ niệm | chuyến, ảnh (bỏ GPS), tiêu đề, lời kể | n-1 Chuyến đi | ảnh | F-44 |
| Ghi chú chuyến | chuyến, loại (ghi chú · việc cần làm), nội dung, đã xong | n-1 Chuyến đi | — | F-43 |
| Địa điểm | tên, loại, toạ độ (có thể trống), địa chỉ, giờ mở cửa, thời lượng, giá, món, ảnh, liên kết nhà cung cấp, điểm chung | — | — | F-58, R-11.1 |
| Lưu | người dùng, loại (nơi · bài · lịch trình), đối tượng, ghi chú | n-1 Tài khoản | — | F-59 |
| Đánh giá địa điểm | nơi, người dùng, số sao, lời đánh giá | n-1 Địa điểm, n-1 Tài khoản | — | F-60 |
| Bài check-in | người đăng, nơi, tối đa 6 ảnh (bộ lọc, khung), lời kể, điểm 4 mặt, chi phí, ai xem được, chuyến gắn, đã xác thực, ngôn ngữ | n-1 Tài khoản, n-1 Địa điểm | ảnh (bỏ GPS) | F-62, R-09.6 |
| Bình luận, lượt thích | bài, người viết, lời, trả lời câu nào | n-1 Bài | — | F-63 |
| Theo dõi, chặn, ẩn | người làm, người bị (hoặc bài bị ẩn) | n-1 Tài khoản | — | F-69, F-71 |
| Báo cáo | người báo, đối tượng (người · bài · bình luận · tin nhắn), lý do, trạng thái xử lý | n-1 Tài khoản | — | F-71, journal mục 16, 17 |
| Cuộc trò chuyện, tin nhắn | loại (nhóm của chuyến · riêng), người gửi, nội dung (chữ · ảnh · nơi · bình chọn), trả lời, thả tim, đã thu hồi | n-1 Chuyến đi hoặc 2 Tài khoản | nội dung riêng tư | F-72, F-73 |
| Đóng góp địa điểm | người gửi, loại (nơi mới · đề xuất sửa · báo đóng cửa), link hoặc ghim, trạng thái (đang chờ · đã nhận · chưa nhận), lý do | n-1 Tài khoản | — | F-74, F-75 |
| Sự kiện, tham gia | sự kiện (từ AD-07), người tham gia, đã lưu | n-1 Tài khoản | — | F-67 |
| Thông báo | người nhận, loại, đối tượng, đã đọc | n-1 Tài khoản | — | F-76, F-77 |
| Tài khoản quản trị | email, mật khẩu, khoá tạo mã 6 số (bắt buộc), trạng thái; tạo và thu hồi bằng lệnh trên máy chủ, một cấp | 1-n Nhật ký quản trị | email: PII · mật khẩu, khoá mã: nhạy cảm | R-14.1, OQ-26 |
| Nhật ký quản trị | ai, lúc nào, khu vực (AD-01 tới AD-09), thao tác, đối tượng, trước, sau, đã hoàn tác, trình duyệt và máy khi đăng nhập | n-1 Tài khoản quản trị | — | F-86, R-14.10 |
| Tour | tên, điểm đến, nhà cung cấp, link (https, không bắt buộc), ảnh (≥1), giá, thời lượng, gồm và chưa gồm, đang hiện hay ẩn; điểm do người dùng chấm (OQ-21) | — | — | F-36, F-83 |
| Sự kiện | tên, loại, điểm đến, nơi tổ chức, ảnh (≥1), link ban tổ chức, kiểu lịch (5 kiểu), giờ, phí (miễn phí · có phí · chưa rõ), đang hiện hay ẩn | 1-n Tham gia | — | F-67, F-83 |
| Thao tác chờ gửi (trên máy) | loại thao tác, đối tượng, `version` lúc sửa, khoá chống trùng | n-1 Chuyến đi | theo dữ liệu chuyến | F-13 |

**Vòng đời Tài khoản.** Transition không có trong bảng là bị cấm.

| Từ | Tới | Kích hoạt | Tầng |
|---|---|---|---|
| — | Chưa xác minh | Đăng ký bằng email | sourced (F-01) |
| — | Đã xác minh | Đăng ký bằng Google | `[derived]` (email Google đã được Google xác minh) |
| Chưa xác minh | Đã xác minh | Mở liên kết xác minh | sourced (F-03) |
| Chưa xác minh, Đã xác minh | Bị khoá | AD khoá ở AD-03 | sourced (journal mục 17) |
| Bị khoá | Trạng thái trước khi khoá | AD mở khoá ở AD-04 | sourced (journal mục 18) |
| Chưa xác minh, Đã xác minh | Đã xoá | EU xác nhận lần hai, hoặc WB xác nhận liên kết | sourced (F-08) |
| Bị khoá | Đã xoá | `[chờ xác nhận — OQ-13]` | — |

**Vòng đời Góp ý.** Chưa xử lý → Đã xử lý (AD đánh dấu) · Đã xử lý → Chưa xử lý (AD mở lại). Cả hai hoàn tác được trong 5 giây (journal mục 23).

**Vòng đời Lượt lên lịch.** Transition không có trong bảng là bị cấm.

| Từ | Tới | Kích hoạt | Lượt AI | Tầng |
|---|---|---|---|---|
| — | Đang chạy | Gửi từ Trang chủ, RD-31, Thử lại hoặc Lên lịch lại | Trừ 1 | sourced (R-03.3, R-03.10) |
| Đang chạy | Có phương án | Máy chủ xong, trả 3 phương án hoặc 1 phương án thay thế | — | sourced (R-03.7, R-03.11) |
| Đang chạy | Lỗi | AI lỗi hoặc quá 60 giây | Trả lại | sourced (R-03.6) |
| Đang chạy | Bị bỏ | Thông tin chuyến đổi, hoặc chuyến bị xoá | Trả lại | sourced (R-03.12; OQ-20 Sang chốt 15/12) |
| Có phương án | Đã chọn | Người dùng chọn một phương án; các phương án khác xoá | — | sourced (R-03.8) |
| Có phương án | Bị bỏ | Lên lịch lại thay ba phương án, hoặc đổi thông tin chuyến | — | sourced (R-04.5, RD-62d) |

**Trạng thái lịch của Chuyến đi** (dòng chuyến ở Trang chủ và Chuyến đi của tôi): "Chưa có lịch trình" (lưu chưa lên lịch, bị bỏ khi chưa có lịch) · "AI đang lên lịch trình" · "Có 3 phương án, chọn một" · "Chưa lên được lịch trình" · "Đã lưu lịch trình" · "Lịch trình chưa khớp". Nguồn: man-61, R-03.4, R-04.4.

**Vòng đời Liên kết email.** Còn hạn → Đã dùng (mở và hoàn tất) · Còn hạn → Hết hạn (quá thời hạn). Đã dùng và Hết hạn không quay lại Còn hạn. `[derived]`

## Mục 6 — Integration points

| Mã | Hệ thống ngoài | Chiều | Dữ liệu | Sẵn sàng | Nguồn |
|---|---|---|---|---|---|
| E-01 | Google Sign-In + Firebase Auth: email và Google đăng nhập thẳng với Firebase; số điện thoại qua Backend (custom token) — Sang chốt 23/12, theo staging | Hai chiều | Danh tính Google → phiên | Chưa rõ: ADR-E06 `Proposed` | rule 02, BLOCKERS B-03 |
| E-02 | Dịch vụ gửi email (qua Backend) | Ghi | Email xác minh, đặt lại mật khẩu, xoá tài khoản, mở khoá | Chưa rõ (OQ-14) | F-03, F-04, F-08 |
| E-03 | Thông báo đẩy FCM | Ghi | Nhắc lịch, lời mời, thay đổi trong chuyến, tin nhắn | Có (journal mục 9) | F-77 |
| E-04 | Dịch vụ AI (qua Backend) | Hai chiều | Lên lịch, trợ lý, quét hoá đơn | Có ở Backend (ADR-E03) | F-16, F-37, F-57 |
| E-05 | Bản đồ hiển thị Mapbox | Đọc | Nền bản đồ, tuyến | Có (ADR-E05) | F-35, F-66 |
| E-06 | Dữ liệu địa điểm (qua Backend) | Đọc | Nơi, giờ mở cửa, giá, ảnh | Một phần: chưa có ảnh (BLOCKERS B-06) | F-58, F-88 |
| E-07 | Firebase Crashlytics | Ghi | Báo cáo lỗi, tắt được | Có (ADR-E09) | F-10 |
| E-08 | Google Play, trang web chờ của Backend | Đọc | Link mời, link chia sẻ mở trang web chờ có nút Mở app và Tải từ Google Play; không App Links | Chốt (OQ-23) | journal mục 10, 42 |
| E-09 | Dự báo thời tiết theo giờ | Đọc | Nhiệt độ, xác suất mưa | Chưa rõ (OQ-15) | F-52 |
| E-10 | Tỷ giá | Đọc | Tỷ giá quy đổi hiển thị | Chưa rõ (OQ-09) | F-11 |
| E-11 | Dịch máy riêng, vd Google Translate (qua Backend) | Đọc | Bản dịch bài sang tiếng Việt | Chốt hướng (OQ-25); nhà cung cấp chốt ở ADR phía Backend | F-78, journal mục 44 |

## Mục 7 — Business rules

Quy tắc của userflow (`R-NN.n`) là quy tắc nghiệp vụ của PRD, giữ nguyên mã và nội dung ở [USERFLOW.md](USERFLOW.md). Bảng dưới liệt kê quy tắc nhóm A dùng, và các quy tắc chỉ có ở PRD (`BR-NN`).

| Mã | Phát biểu | FR áp dụng | Nguồn |
|---|---|---|---|
| R-00.2, R-00.4 | Phiên hết hạn trả về đúng màn; mất mạng dùng dữ liệu đã tải, hàng đợi theo thao tác | FR-TK-05, FR-TK-13 | USERFLOW |
| R-01.1 → R-01.7 | Hướng dẫn, đăng ký, xác minh, khoá đăng nhập, tài khoản bị khoá, Google, hồ sơ | FR-TK-01 → FR-TK-07 | USERFLOW |
| R-02.1 → R-02.3 | Xác minh email, câu chung khi quên mật khẩu, liên kết dùng một lần | FR-TK-03, FR-TK-04 | USERFLOW |
| R-13.1 → R-13.6 | Quyền thông báo, góp ý, đăng xuất, xoá tài khoản | FR-TK-08, 09, 12, 15 | USERFLOW |
| R-03.1 → R-03.12 | Lên lịch bằng AI: một lượt mỗi lúc cho mỗi chuyến (Sang chốt 23/12, theo staging; USERFLOW ghi mỗi người), hỏi số người, chờ, lỗi, chọn, báo, lên lịch lại, phương án thay thế | FR-AI-16, 19 → 22 | USERFLOW |
| R-04.1 → R-04.5 | Tự điền chuyến, thứ tự điểm đến, lưu lên lịch sau, "chưa khớp", bỏ phương án chờ | FR-AI-17, 18, 23 | USERFLOW |
| R-05.1 → R-05.10 | Sửa tay, trùng giờ, cố định, gợi ý chưa xếp giờ, chặng tự nhập, xoá ngày, tối ưu, chi phí, bản đồ | FR-LT-24 → 35 | USERFLOW |
| R-06.1 → R-06.4 | La Cà chỉ đề xuất, không làm được thì nói rõ, ghi nhớ, cuộc chưa hỏi không lưu | FR-LT-37, 38 | USERFLOW |
| R-07.1 → R-07.7 | Đi cùng nhau: người chỉ có tên, lời mời 7 ngày, xin vào, vai trò, bình chọn, sửa theo `version` của cả lịch (Sang chốt 23/12; USERFLOW ghi theo thao tác), rời chuyến | FR-CD-45 → 47 | USERFLOW |
| R-08.1 → R-08.4, R-08.7 | Chia sẻ: riêng tư mặc định, bài dựng từ chuyến, link mới khi bật lại, bắt buộc cài app, phần cho xem | FR-CD-48 | USERFLOW |
| R-09.1 → R-09.5, R-09.7, R-09.8 | Trên đường: quyền vị trí, gợi ý chỉ đổi khi chọn, nhắc 30 phút, quét hoá đơn, cảnh báo ngân sách, ảnh, chia tiền | FR-CD-44, 52 → 57 | USERFLOW |
| R-10.1 → R-10.4 | Xuất và nhìn lại cần lịch trình, hộ chiếu không rời máy, dựng trên máy, chỉ Chủ chuyến xoá | FR-CD-41, 49 → 51 | USERFLOW |
| R-08.5 → R-08.7 | Chép không trùng, nhờ AI chỉnh chạy một lượt lên lịch, chỉ thấy phần cho xem | FR-KP-64 | USERFLOW |
| R-09.6 | Check-in trong 1 km và trong ngày là đã xác thực | FR-KP-62 | USERFLOW |
| R-11.1 → R-11.6 | Khám phá: nơi chưa hỗ trợ, đóng góp vào AD-05, sự kiện, không bán tour, không gửi trùng, dịch bài | FR-KP-58, 67, 74, 75, 78 | USERFLOW |
| R-12.1 → R-12.5 | Cộng đồng: chặn, báo cáo, La Cà trong nhóm, tên người dùng duy nhất, đồng bộ tức thì | FR-KP-61 → 73 | USERFLOW |
| R-14.1 → R-14.10 | Quản trị: mã 6 số, gộp báo cáo, khoá, kết quả cho người báo, mở khoá, đóng góp, danh mục, hạn mức (R-14.8 bỏ 23/12), góp ý, nhật ký | FR-QT-80 → 86 | USERFLOW |
| BR-01 | Dữ liệu thiếu hiện đúng nhãn "chưa xác định" · "chưa gồm" · "ước tính chưa đủ" · "gợi ý chưa xếp giờ" · "tạm tính 1 người"; không hiện 0 thay cho không biết | cắt ngang | FL Config digest, rule 04 |
| BR-02 | Thông báo lỗi của máy chủ: `messageEn` trống thì dùng `messageVi`; không hiện chuỗi trống | cắt ngang | rule 04 |
| BR-03 | Đăng ký, quên mật khẩu, xoá trên web trả cùng một kết quả cho mọi email đúng định dạng, không lộ email nào có tài khoản. Với số điện thoại, app chỉ cho biết số đã có hay chưa có tài khoản sau khi đúng mã SMS. Thông tin riêng gửi qua email tới chính hộp thư đó | FR-TK-01, FR-TK-04, FR-TK-08, FR-TK-91 | journal mục 8, 34; RD-72g, RD-74 |
| BR-04 | Xoá tài khoản xoá mọi dữ liệu do người dùng tạo. Ngoại lệ, giữ lại với tên "Người dùng đã xoá": tin nhắn riêng và tin trong nhóm; ghi chú, việc cần làm và khoản chi ở chuyến vẫn còn sau khi xoá (Sang chốt 31/12) | FR-TK-08, FR-CD-43, FR-CD-54, FR-KP-72, FR-KP-73 | journal mục 9; journal 2026-12-31-prd-br-04-ghi-chu.md |

## Mục 8 — Scope & Phasing

Nguồn không phân kỳ: Sang chốt bỏ chia giai đoạn, chỉ dùng mức ưu tiên (journal mục 1). Từ 17/12/2026 bộ FL, PRD, USERFLOW là nền của phạm vi; `.claude/rules/02-tech-stack.md` và `CLAUDE.md` đã cập nhật theo (journal 2026-12-17-doi-scope-lay-rd-spec-lam-nen). Cột "Hợp đồng" của FL (`SOW` · `Cần CR`) ghi ở dòng Priority của từng FR.

## Mục 9 — Coverage nguồn ràng buộc

Tầng ràng buộc: 92 mã F của FL v1.8. Đủ 7 nhóm:

| Mã F | Nội dung | Cover bởi | Trạng thái |
|---|---|---|---|
| F-01 | Đăng ký, đăng nhập bằng email | FR-TK-01 | Đã cover |
| F-02 | Đăng nhập Google | FR-TK-02 | Đã cover; AT-RISK E-01 |
| F-03 | Xác minh email | FR-TK-03 | Đã cover |
| F-04 | Quên mật khẩu | FR-TK-04 | Đã cover |
| F-05 | Khoá đăng nhập, phiên hết hạn | FR-TK-05 | Đã cover |
| F-06 | Hướng dẫn lần đầu | FR-TK-06 | Đã cover |
| F-07 | Hồ sơ du lịch | FR-TK-07 | Đã cover |
| F-08 | Xoá tài khoản | FR-TK-08, NFR-05 | Đã cover |
| F-09 | Đăng xuất | FR-TK-09 | Đã cover |
| F-10 | Quyền riêng tư | FR-TK-10 | Đã cover |
| F-11 | Tiền tệ, giao diện tối (bỏ chọn ngôn ngữ) | FR-TK-11 | Đã cover; AC-TK-11.4 chờ OQ-09 |
| F-12 | Loại thông báo | FR-TK-12 | Đã cover |
| F-13 | Dùng khi mất mạng | FR-TK-13 | Đã cover |
| F-14 | Mã giới thiệu | Mục 1 Non-goals | Không cover — Won't (journal mục 11) |
| F-15 | Góp ý và báo lỗi | FR-TK-15 | Đã cover |
| F-16 | Kể một câu, lên lịch với AI | FR-AI-16 | Đã cover |
| F-17 | Tự điền thông tin chuyến | FR-AI-17 | Đã cover |
| F-18 | So thứ tự điểm đến | FR-AI-18 | Đã cover |
| F-19 | Chờ AI lên lịch | FR-AI-19, NFR-09 | Đã cover |
| F-20 | So sánh 3 phương án, chọn, phương án thay thế | FR-AI-20 | Đã cover; AC-AI-20.6 chờ OQ-17 |
| F-21 | Báo phương án không phù hợp | FR-AI-21 | Đã cover; AC-AI-21.2 chờ OQ-18 |
| F-22 | Lên lịch lại | FR-AI-22 | Đã cover |
| F-23 | Sửa chuyến đã có lịch | FR-AI-23 | Đã cover |
| F-24 | Xem lịch từng ngày | FR-LT-24 | Đã cover |
| F-25 | Sửa hoạt động | FR-LT-25 | Đã cover |
| F-26 | Quản lý ngày | FR-LT-26 | Đã cover |
| F-27 | Gợi ý chưa xếp giờ | FR-LT-27 | Đã cover |
| F-28 | Dự phòng, ghi chú, ngân sách | FR-LT-28 | Đã cover |
| F-29 | Đổi quán ăn, chỗ ở | FR-LT-29 | Đã cover |
| F-30 | Thêm vào lịch | FR-LT-30 | Đã cover |
| F-31 | Chặng di chuyển | FR-LT-31 | Đã cover |
| F-32 | Chặng tự nhập | FR-LT-32 | Đã cover |
| F-33 | Chi phí ước tính | FR-LT-33 | Đã cover |
| F-34 | Tối ưu lịch trình | FR-LT-34 | Đã cover |
| F-35 | Bản đồ chuyến đi | FR-LT-35 | Đã cover |
| F-36 | Tour | FR-LT-36 | Đã cover; chấm điểm tour chờ màn mới (OQ-21) |
| F-37 | Trợ lý La Cà | FR-LT-37 | Đã cover |
| F-38 | Ghi nhớ của La Cà | FR-LT-38 | Đã cover |
| F-39 | Hạn mức AI theo ngày | Mục 1 Non-goals | Không cover — Won't (Sang chốt 23/12) |
| F-40 | Danh sách chuyến | FR-CD-40 | Đã cover |
| F-41 | Quản lý, xoá chuyến | FR-CD-41 | Đã cover |
| F-42 | Ảnh bìa | FR-CD-42 | Đã cover |
| F-43 | Ghi chú, việc cần làm | FR-CD-43 | Đã cover |
| F-44 | Kỷ niệm | FR-CD-44 | Đã cover |
| F-45 | Đi cùng nhau | FR-CD-45 | Đã cover |
| F-46 | Bình chọn | FR-CD-46 | Đã cover |
| F-47 | Nhật ký, hai người cùng sửa | FR-CD-47 | Đã cover |
| F-48 | Chia sẻ chuyến | FR-CD-48 | Đã cover |
| F-49 | Xuất PDF | FR-CD-49 | Đã cover |
| F-50 | Mẫu xin visa | FR-CD-50, NFR-04 | Đã cover |
| F-51 | Nhìn lại chuyến | FR-CD-51 | Đã cover |
| F-52 | Hôm nay trên đường | FR-CD-52 | Đã cover; dự báo chờ OQ-15 |
| F-53 | Nhắc 30 phút | FR-CD-53 | Đã cover |
| F-54 | Chi tiêu | FR-CD-54 | Đã cover |
| F-55 | Chia tiền nhóm | FR-CD-55 | Đã cover |
| F-56 | Ví | FR-CD-56 | Đã cover |
| F-57 | Quét hoá đơn | FR-CD-57 | Đã cover |
| F-58 | Chi tiết địa điểm | FR-KP-58 | Đã cover |
| F-59 | Đã lưu | FR-KP-59 | Đã cover |
| F-60 | Chấm sao, đánh giá | FR-KP-60 | Đã cover |
| F-61 | Bảng tin Khám phá | FR-KP-61 | Đã cover |
| F-62 | Check-in | FR-KP-62 | Đã cover |
| F-63 | Bình luận, gửi bài | FR-KP-63 | Đã cover |
| F-64 | Chuyến được chia sẻ, chép, AI chỉnh | FR-KP-64 | Đã cover |
| F-65 | Tìm tổng hợp | FR-KP-65 | Đã cover |
| F-66 | Bản đồ khám phá | FR-KP-66 | Đã cover |
| F-67 | Sự kiện | FR-KP-67 | Đã cover |
| F-68 | Trang cá nhân | FR-KP-68 | Đã cover |
| F-69 | Theo dõi | FR-KP-69 | Đã cover |
| F-70 | Trang người khác | FR-KP-70 | Đã cover |
| F-71 | Ẩn, chặn, báo cáo | FR-KP-71 | Đã cover |
| F-72 | Trò chuyện nhóm | FR-KP-72 | Đã cover |
| F-73 | Nhắn riêng | FR-KP-73 | Đã cover |
| F-74 | Đóng góp địa điểm | FR-KP-74 | Đã cover |
| F-75 | Đề xuất sửa, báo đóng cửa | FR-KP-75 | Đã cover |
| F-76 | Hộp thông báo | FR-KP-76 | Đã cover |
| F-77 | Thông báo đẩy | FR-KP-77 | Đã cover |
| F-78 | Tự dịch bài | FR-KP-78 | Đã cover |
| F-79 | Hiện trang cá nhân trên Google | Mục 1 Non-goals | Không cover — Won't (journal mục 43) |
| F-80 | Xử lý báo cáo | FR-QT-80 | Đã cover |
| F-81 | Khoá, mở khoá | FR-QT-81 | Đã cover |
| F-82 | Duyệt đóng góp | FR-QT-82 | Đã cover |
| F-83 | Danh mục tour, sự kiện | FR-QT-83 | Đã cover |
| F-84 | Hạn mức AI | Mục 1 Non-goals | Không cover — Won't (Sang chốt 23/12) |
| F-85 | Góp ý và báo lỗi | FR-QT-85 | Đã cover |
| F-86 | Nhật ký quản trị | FR-QT-86, NFR-14 | Đã cover |
| F-87 | Xử lý ảnh | FR-NN-87, NFR-03 | Đã cover |
| F-88 | Dữ liệu địa điểm | FR-NN-88 | Đã cover |
| F-89 | Đồng bộ tức thì | FR-NN-89 | Đã cover |
| F-90 | Bộ lập lịch nhắc | FR-NN-90 | Đã cover |
| F-91 | Tài khoản số điện thoại | FR-TK-91 | Đã cover |
| F-92 | Email liên hệ | FR-TK-92 | Đã cover; AC-TK-92.5 chờ B-39 |

## Mục 10 — Open Questions

| Mã | Câu hỏi | Block | Nguồn gây mơ hồ | Trạng thái |
|---|---|---|---|---|
| OQ-01 | Có chỉ tiêu nghiệm thu đo được cho các goal không (tỷ lệ lên lịch thành công, thời gian từ câu kể tới lịch đã lưu)? | Mục 1 | Nguồn không có KPI | Mở |
| OQ-02 | Đăng ký bằng email đã có tài khoản: giữ câu "Email này đã có tài khoản" như RD-71, hay đổi sang câu chung kèm email báo cho chủ tài khoản để không lộ email (như BR-03)? | AC-TK-01.3 | RD-71 vênh BR-03 | Sang chốt 15/12: câu chung, kèm email báo cho chủ tài khoản. RD-71 sửa theo |
| OQ-03 | Email Google trùng email đã đăng ký bằng mật khẩu: gộp vào tài khoản cũ hay báo dùng cách đăng nhập cũ? | AC-TK-02.4 | Nguồn im lặng; ADR-E06 `Proposed` | Mở |
| OQ-04 | Thời hạn liên kết xác minh email và liên kết đặt lại mật khẩu? (liên kết xoá trên web đã có: 24 giờ) | AC-TK-03.5, AC-TK-04.6 | R-02.3 ghi "chốt ở API" | Mở |
| OQ-05 | Firebase đang khoá đăng nhập bằng mật khẩu, đăng nhập bằng Google có được không? (Firebase quyết, kiểm trên staging) | AC-TK-05.2 | RD-71e ghi "Đăng nhập bằng mật khẩu tạm khoá" | Mở |
| OQ-06 | Giới hạn trên của tuổi trong hồ sơ (prototype dùng 120, chờ DQ-05)? | AC-TK-07.2 | man-73 | Mở |
| OQ-07 | "Báo trễ khi không mở ứng dụng" cần quyền vị trí nền. Giữ tính năng (phải khai và qua duyệt quyền vị trí nền của Google Play) hay bỏ? | AC-TK-10.3, FR-CD-52 | RD-47d; chính sách Google Play | Sang chốt 15/12: bỏ vị trí nền. RD-47d gỡ công tắc |
| OQ-08 | Ngôn ngữ hiển thị: chỉ tiếng Việt theo rule 02, hay 12 ngôn ngữ như RD-39b (cần CR và đổi rule 02)? | AC-TK-11.3 | RD-39b vênh rule 02 | Sang chốt 15/12: chỉ tiếng Việt. RD-39b gỡ chọn ngôn ngữ |
| OQ-09 | Nguồn tỷ giá và tần suất cập nhật cho tiền tệ hiển thị? | AC-TK-11.4, E-10 | RD-39c dùng tỷ giá minh hoạ | Mở |
| OQ-10 | Thời gian lưu nhật ký quản trị (đề xuất 1 năm)? | NFR-15 | journal mục 24 | Mở |
| OQ-11 | Yêu cầu sao lưu và phục hồi (RPO, RTO)? | NFR-16, cắt ngang | Nguồn im lặng | Mở |
| OQ-12 | Giới hạn tần suất cho đăng ký, quên mật khẩu, xoá trên web, gửi lại email xác minh? | NFR-17; FR-TK-01, 03, 04, 08 | Nguồn im lặng | Mở |
| OQ-13 | Tài khoản đang bị khoá có tự xoá được không (Google Play yêu cầu lối xoá cho mọi người dùng)? | Vòng đời Tài khoản, FR-TK-08 | Nguồn im lặng | Mở |
| OQ-14 | Dịch vụ gửi email nào, Backend đã có chưa? | E-02; FR-TK-01, 03, 04, 08 | Nguồn im lặng | Mở |
| OQ-15 | Nguồn dự báo thời tiết theo giờ? | E-09, FR-CD-52 | Nguồn im lặng | Mở |
| OQ-16 | Câu kể không nhận ra điểm đến nào ở Việt Nam (vd "đi biển cho mát"): AI tự chọn nơi, hay app hỏi lại điểm đến trước khi gửi (không trừ lượt)? | AC-AI-16.8 | Prototype đặt tên "chuyến mới", nguồn im lặng | Sang chốt 15/12: AI tự chọn nơi, ghi rõ trên phương án |
| OQ-17 | Phương án chờ chọn giữ bao lâu: tới khi chọn, hay tự bỏ sau một thời hạn (vd qua ngày đi)? | AC-AI-20.6 | Nguồn im lặng | Mở |
| OQ-18 | Báo phương án: lý do bắt buộc hay không bắt buộc? Dữ liệu báo dùng ở đâu, quản trị có xem không? | AC-AI-21.2 | RD-62c ghi "không bắt buộc", F-21 ghi "kèm lý do"; AD-01 tới AD-10 không có màn đọc | Mở |
| OQ-19 | Chuyến chung: Người sửa có sửa thông tin chuyến và lên lịch lại không? Lên lịch lại trừ lượt của ai? | FR-AI-23, FR-AI-22 | R-07.4 ghi Người sửa "sửa lịch", không nói thông tin chuyến | Sang chốt 15/12: chỉ Chủ chuyến sửa thông tin và lên lịch lại, trừ lượt của Chủ chuyến |
| OQ-20 | Lượt bị bỏ vì đổi thông tin chuyến hoặc xoá chuyến có trả lại lượt không? | AC-AI-19.10, vòng đời Lượt lên lịch | R-00.3 chỉ nêu lỗi, huỷ, không làm được | Sang chốt 15/12: trả lại lượt như huỷ |
| OQ-21 | Điểm đánh giá của tour lấy từ nhà cung cấp hay người dùng app chấm? | AC-LT-36.5 | RD-19 hiện sao và số đánh giá; journal mục 20 để mở tới lúc viết API | Sang chốt 15/12: người dùng app chấm; cần vẽ màn chấm tour và lập CR |
| OQ-22 | Cuộc trò chuyện La Cà lưu bao lâu, có giới hạn số cuộc không? | AC-LT-37.7 | Nguồn im lặng | Sang chốt 15/12: giữ tới khi người dùng xoá cuộc hoặc xoá tài khoản |
| OQ-23 | Link mời và link chia sẻ "bắt buộc cài app" cần App Links, rule 02 ghi GĐ1 không dùng App Links (link trong email mở trang web Backend). Đổi rule 02 bằng ADR cho App Links, hay link mở một trang web Backend chỉ có nút mở app hoặc tải từ Google Play? | AC-CD-45.3, AC-CD-48.6, E-08 | R-08.4 vênh rule 02; USERFLOW Còn mở | Sang chốt 15/12: trang web chờ có nút Mở app và Tải từ Google Play, không App Links |
| OQ-24 | F-79 "Hiện trang cá nhân trên Google" cần một trang web công khai có nội dung trang cá nhân, trong khi R-08.4 và OQ-23 chốt không có trang web xem nội dung. Làm trang web công khai chỉ cho trang cá nhân (tên, ảnh, giới thiệu, bài công khai), hay bỏ F-79? | AC của F-79 (đã bỏ) | F-79 vênh R-08.4, journal mục 42 | Sang chốt 15/12: bỏ F-79, sang Won't; RD-47 gỡ công tắc |
| OQ-25 | Dịch bài dùng dịch vụ nào (dịch máy hay mô hình AI qua Backend), có tính vào hạn mức AI không? | FR-KP-78, E-11 | Nguồn im lặng | Sang chốt 15/12: dịch máy riêng qua Backend, nhà cung cấp chốt ở ADR phía Backend |
| OQ-26 | Ai cấp và thu hồi tài khoản quản trị, đặt mã 6 số lần đầu thế nào? Có nhiều cấp quản trị không? | Nhóm F, Mục 2 vai trò AD | AD-01 chỉ có màn đăng nhập; vai trò AD còn `[ĐỀ XUẤT]` | Sang chốt 15/12: tạo và thu hồi bằng lệnh trên máy chủ, một cấp, mã 6 số cài lúc đăng nhập lần đầu |
| OQ-27 | Ảnh không qua kiểm nội dung: báo người đăng thế nào (bài không đăng được, hay đăng nhưng ẩn ảnh)? | AC-NN-87.3 | Nguồn im lặng | Sang chốt 15/12: chặn lúc đăng, báo rõ, bỏ ảnh rồi đăng |
| OQ-28 | Tên hiển thị tối đa bao nhiêu ký tự, có cấm ký tự nào không? | AC-TK-01.7 | Nguồn im lặng; mockup chưa giới hạn | Mở, tạm 50 ký tự (suy luận, chưa đo) |
| OQ-29 | Tài khoản Google không có tên: tên hiển thị là gì, và màn nào hiện nhãn thiếu dữ liệu? | AC-TK-02.5 | Nguồn im lặng | Mở, tạm trống (`null`) |

## Mục 11 — Các mục điều kiện

**Ngoài scope nguồn ràng buộc — chờ xác nhận:** không có. Mọi FR trỏ về một mã F của FL.

**Đề xuất bổ sung — chờ xác nhận:**

| Đề xuất | Vì sao | Liên quan |
|---|---|---|
| Đổi mật khẩu khi đang đăng nhập (trong Cài đặt) | Hiện chỉ đổi được qua Quên mật khẩu; tài khoản mật khẩu thường cần lối đổi trực tiếp | FR-TK-04 |
| Xem và đăng xuất các máy đang đăng nhập | Khoá tài khoản và đặt lại mật khẩu đã đóng mọi phiên, nhưng người dùng chưa tự làm được | FR-TK-05, FR-TK-09 |

**Việc design theo quyết định ở PRD:**

| Màn | Sửa | Quyết định |
|---|---|---|
| RD-71b, 71c | Đăng ký với email đã có tài khoản: bỏ câu "Email này đã có tài khoản", sang RD-72 như đăng ký mới | OQ-02 |
| RD-71b, 71c | Thêm ô "Tên của bạn" trên ô Email, lỗi "Nhập tên của bạn." Đã vẽ trong mockup (commit `a32866c`) | AC-TK-01.1, 01.6 |
| RD-71h | Đăng ký Google: tên hiển thị lấy từ tài khoản Google đã chọn. Đã làm trong mockup | AC-TK-02.5 |
| RD-39b | Gỡ mục chọn ngôn ngữ | OQ-08 |
| RD-47d | Gỡ công tắc "Báo trễ khi không mở ứng dụng" | OQ-07 |
| RD-62 | Chưa có số người thì nhãn chi phí ghi "tạm tính 1 người" thay cho "mỗi người" | BR-01, R-03.2 |
| RD-47 | Gỡ công tắc "Hiện trang cá nhân trên Google" | OQ-24 |
| RD-19 + màn mới | Thêm chấm điểm tour của người dùng app (ai chấm, lúc nào); FL ghi vào F-36 (v1.6), lập CR | OQ-21 |
| RD-71e | Câu khoá bỏ "5 lần", "15 phút": Firebase đặt mức khoá | AC-TK-05.1 (Sang chốt 23/12) |
| RD-14c | Thay bốn ô chọn phần bằng hai công tắc "Ngày đi", "Chi phí"; lịch trình luôn hiện | AC-CD-48.3 (Sang chốt 23/12) |
| RD-08 (chép) | Thêm bước hỏi ngày đi và ngân sách trước khi chép | AC-KP-64.2 (Sang chốt 23/12) |
| RD-13m | Câu xung đột theo cả lịch: người khác vừa lưu lịch, tải bản mới, không ghi đè | AC-LT-25.7 (Sang chốt 23/12) |
| RD-39h | Thay màn "chọn bản giữ" bằng danh sách thay đổi chưa gửi được (lúc mất mạng) để làm lại trên bản mới | AC-TK-13.4 (Sang chốt 23/12) |
| RD-01 | Gửi từ Trang chủ khi chưa chọn số người: thêm bước hỏi số người một lần như RD-31m (prototype chỉ hỏi ở RD-31) | R-03.2, UF-03 |

**Hạng mục kỹ thuật cần ADR-AP (rule 02, hard rule #5 và #6):** chưa chọn package, chưa ghim, chưa duyệt.

| Hạng mục | Vì sao cần | FR |
|---|---|---|
| Thông báo đẩy FCM ở app | Nhắc 30 phút, lời mời, phương án AI xong, hai người cùng sửa | FR-KP-77, FR-NN-90 |
| Kết nối WebSocket và tải theo `since` | Chat, thay đổi chuyến chung đồng bộ tức thì | FR-NN-89, FR-KP-72 |
| Kho lưu trên máy có mã hoá | Chuyến tải trước, hàng đợi thao tác lúc mất mạng | FR-TK-13 |
| Dựng PDF, Word, video trên máy | Xuất lịch, mẫu visa, nhìn lại chuyến; không gửi lên máy chủ | FR-CD-49, 50, 51 |
| Camera, chọn ảnh, vị trí | Check-in, quét hoá đơn, gợi ý nơi gần, gợi ý trễ giờ | FR-KP-62, FR-CD-52, 57 |

**Giả định:** không có.

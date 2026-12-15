# PRD — AI Travel Planner theo bộ prototype RD

> Schema: DEV-PRD-1.1 · Version: v0.2 (khung chung + nhóm A đã duyệt; nhóm B tới G đang viết) · Ngày: 2026-12-15
> Nguồn, theo thứ tự ưu tiên khi vênh nhau:
> 1. Quyết định của Sang (chủ dự án) ghi ở [journal 2026-12-15-fl-prd-api-rd.md](../../../docs/progress/journal/2026-12-15-fl-prd-api-rd.md), trích bằng "journal mục N"
> 2. [FEATURE-LIST.md](FEATURE-LIST.md) v1.3 (Sang duyệt), trích bằng mã `F-NN` và `SCR-*`. Đây là **tầng ràng buộc** cho Mục 9
> 3. [USERFLOW.md](USERFLOW.md) v1.0 (Sang duyệt), trích bằng mã luồng `UF-NN` và mã quy tắc `R-NN.n`
> 4. Prototype `spikes/design/` (`man-*.js`, `ad-*.js`), trích bằng mã khung `RD-NNx`, `AD-NNx`
> 5. Rule dự án `.claude/rules/00`, `02`, `04` (stack, quy ước, quyền riêng tư, Google Play)
>
> Terminology lock: đã áp, theo FL mục "Khoá thuật ngữ"
> Change log: v0.1 — khung chung (Mục 0–2, 4, 6, 8, 10, 11) và nhóm A (FR-TK, 14 FR). · v0.2 — Sang duyệt cách viết nhóm A; chốt OQ-02 (đăng ký dùng câu chung, AC-TK-01.3 viết lại, BR-03 mở rộng), OQ-07 (bỏ vị trí nền, AC-TK-10.3 viết lại), OQ-08 (chỉ tiếng Việt, FR-TK-11 bỏ chọn ngôn ngữ) (journal mục 34–36)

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
| AD | Quản trị viên (web) `[ĐỀ XUẤT]` | AD-01 tới AD-10 | Sửa nội dung người dùng; đọc tin nhắn ngoài tin bị báo cáo (journal mục 17) |
| SYS | Hệ thống: La Cà qua Backend, bộ lập lịch, bộ kiểm ảnh | Việc chạy nền | — |

**Vai trò trong một chuyến đi (quyền theo dữ liệu, FL mục 1):**

| Mã | Role | Được làm | Không được làm |
|---|---|---|---|
| CC | Chủ chuyến | Mọi việc: sửa, mời, duyệt người xin vào, đổi vai trò, đổi mức chia sẻ, đóng bình chọn, xoá chuyến | — |
| NS | Người sửa | Sửa lịch, ghi chi tiêu, tạo và bầu bình chọn, mời (Chủ chuyến duyệt) | Xoá chuyến, đổi vai trò, đổi mức chia sẻ |
| NX | Người xem | Xem lịch trình, bình luận, bầu bình chọn | Sửa lịch, ghi chi tiêu |
| TEN | Người chỉ có tên | Không có tài khoản, chỉ dùng để chia tiền | Không đăng nhập, không thấy gì |

## Mục 3 — Functional Requirements

### Nhóm A · Tài khoản và hệ thống (FR-TK)

### FR-TK-01 — Đăng ký và đăng nhập bằng email
- **Mô tả:** Khách tạo tài khoản bằng email và mật khẩu, xác nhận đủ 18 tuổi và đồng ý điều khoản trong một ô. Gửi đăng ký xong luôn sang màn kiểm tra hộp thư, kể cả khi email đã có tài khoản, để không lộ email nào đã đăng ký. Người đã có tài khoản đăng nhập bằng email và mật khẩu.
- **Actor:** KH.
- **Input/Output:** Email, mật khẩu, ô xác nhận → tài khoản "chưa xác minh", phiên đăng nhập mở. Đăng nhập: email, mật khẩu → phiên đăng nhập.
- **AC:**
  - AC-TK-01.1 — Given khách ở RD-71b When gửi với email sai định dạng, mật khẩu dưới 8 ký tự hoặc chưa tích ô xác nhận Then báo lỗi ngay tại ô đó ("Email không đúng định dạng." · "Mật khẩu cần tối thiểu 8 ký tự." · "Bạn cần xác nhận đủ 18 tuổi và đồng ý điều khoản để tạo tài khoản.") và không tạo tài khoản.
  - AC-TK-01.2 — Given thông tin hợp lệ When bấm Tạo tài khoản Then tài khoản được tạo ở trạng thái "chưa xác minh", email xác minh được gửi, app mở RD-72.
  - AC-TK-01.3 — Given email đã có tài khoản When đăng ký Then app vẫn mở RD-72 như AC-TK-01.2, không tạo tài khoản mới, không đổi mật khẩu cũ; email đó nhận thư báo đã có tài khoản kèm lối đăng nhập và đặt lại mật khẩu. (Sang chốt OQ-02 ngày 15/12)
  - AC-TK-01.4 — Given email hoặc mật khẩu sai When đăng nhập Then báo đúng một câu "Email hoặc mật khẩu không đúng.", không nói phần nào sai.
  - AC-TK-01.5 — Given đăng nhập đúng When tài khoản không bị khoá Then mở RD-01 Trang chủ.
- **Business rules áp dụng:** R-01.2, R-01.4, BR-03.
- **Phụ thuộc:** E-02 (gửi email).
- **Priority:** Must · SOW.
- **Nguồn:** F-01; UF-01; RD-71b, 71c, 71d.

### FR-TK-02 — Đăng nhập bằng Google `[AT-RISK — E-01]`
- **Mô tả:** Khách chọn tài khoản Google. Lần đầu thì xác nhận đủ 18 tuổi và đồng ý điều khoản rồi mới tạo tài khoản. Lần sau vào thẳng Trang chủ.
- **Actor:** KH.
- **Input/Output:** Tài khoản Google được chọn → phiên đăng nhập; lần đầu thêm ô xác nhận.
- **AC:**
  - AC-TK-02.1 — Given khách bấm Google When huỷ ở bước chọn tài khoản Then chỉ đóng, không báo lỗi.
  - AC-TK-02.2 — Given tài khoản Google chưa từng đăng ký When chọn Then mở RD-71h, phải tích ô xác nhận mới hoàn tất.
  - AC-TK-02.3 — Given tài khoản Google đã đăng ký When chọn Then mở Trang chủ.
  - AC-TK-02.4 — Given email Google trùng email đã đăng ký bằng mật khẩu When chọn Then `[chờ xác nhận — OQ-03]`.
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
  - AC-TK-04.6 — Thời hạn của liên kết `[chờ xác nhận — OQ-04]`.
- **Business rules áp dụng:** R-02.2, R-02.3, BR-03.
- **Phụ thuộc:** E-02.
- **Priority:** Must · SOW.
- **Nguồn:** F-04; UF-02; RD-72e, 72g, 72h, 72i; journal mục 8.

### FR-TK-05 — Khoá đăng nhập, phiên hết hạn, tài khoản bị khoá
- **Mô tả:** Sai mật khẩu 5 lần thì tạm khoá đăng nhập bằng mật khẩu 15 phút. Phiên hết hạn thì về màn đăng nhập, đăng nhập lại thì trở về đúng màn đang dùng. Tài khoản bị quản trị viên khoá thì chỉ báo khoá sau khi đã đúng mật khẩu hoặc đúng tài khoản Google.
- **Actor:** KH, EU.
- **Input/Output:** Lần sai thứ 5 → khoá 15 phút. Phiên hết hạn → RD-71f. Tài khoản bị khoá + đăng nhập đúng → RD-71i.
- **AC:**
  - AC-TK-05.1 — Given đã sai mật khẩu 4 lần liên tiếp When sai lần thứ 5 Then báo "Bạn đã nhập sai mật khẩu 5 lần. Đăng nhập bằng mật khẩu tạm khoá 15 phút. Vui lòng thử lại sau." và từ chối mọi lần đăng nhập bằng mật khẩu trong 15 phút.
  - AC-TK-05.2 — Given đang khoá 15 phút When đăng nhập bằng Google Then `[chờ xác nhận — OQ-05]`.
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
- **Mô tả:** Màn Quyền riêng tư gom: bật tắt gửi báo cáo lỗi, quyền vị trí (chỉ khi đang dùng app), ghi nhớ của La Cà, hiện trang cá nhân trên Google, người đã chặn, chính sách quyền riêng tư và điều khoản mở ngay trong app, lối xoá tài khoản.
- **Actor:** EU; KH (chỉ đọc chính sách và điều khoản).
- **Input/Output:** Công tắc → cài đặt lưu; trang chính sách, điều khoản → nội dung đọc trong app.
- **AC:**
  - AC-TK-10.1 — Given công tắc "Gửi báo cáo lỗi" tắt When app gặp lỗi Then không gửi báo cáo lỗi lên dịch vụ crash.
  - AC-TK-10.2 — Given quyền vị trí đang bật When bấm "Ngừng dùng vị trí" Then app ngừng dùng vị trí, các tính năng khác vẫn chạy.
  - AC-TK-10.3 — Given bất kỳ lúc nào When app không mở Then app không dùng vị trí; app không xin quyền vị trí nền. Nhắc 30 phút trước hoạt động vẫn chạy theo giờ trong lịch, không đo từ chỗ đang đứng. (Sang chốt OQ-07 ngày 15/12)
  - AC-TK-10.4 — Given KH ở màn đăng ký When bấm chính sách hoặc điều khoản Then mở trong app, không cần đăng nhập.
- **Business rules áp dụng:** R-09.1.
- **Phụ thuộc:** E-07; FR-AI-38 (ghi nhớ); FR-KP-71 (chặn); FR-KP-79 (hiện trên Google).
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
  - AC-TK-11.4 — Nguồn tỷ giá và tần suất cập nhật `[chờ xác nhận — OQ-09]`.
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
- **Mô tả:** Người dùng tải trước từng chuyến để xem khi mất mạng. Thay đổi lúc mất mạng xếp hàng theo thao tác, có mạng thì tự gửi. Hoạt động mà người khác cũng sửa thì hỏi người dùng giữ bản nào. Phần cần mạng thì báo rõ.
- **Actor:** EU.
- **Input/Output:** Tải trước → bản lưu trên máy có thời điểm tải. Thao tác lúc mất mạng → hàng đợi. Có mạng → gửi; xung đột → hỏi.
- **AC:**
  - AC-TK-13.1 — Given chuyến đã tải trước When mất mạng Then xem và sửa được; danh sách chuyến ghi rõ chuyến nào dùng được (RD-39i).
  - AC-TK-13.2 — Given đang mất mạng When mở phần cần mạng (AI, Khám phá) Then hiện RD-39k, không hiện lỗi chung.
  - AC-TK-13.3 — Given hàng đợi có thay đổi When có mạng lại Then gửi theo đúng thứ tự thao tác, mỗi thao tác giữ khoá chống trùng.
  - AC-TK-13.4 — Given người khác đã sửa cùng hoạt động When gửi Then hiện RD-39h cho chọn bản giữ, không tự chọn.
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

### Nhóm B tới G

Chưa viết. Viết theo đúng cách của nhóm A sau khi nhóm A được duyệt (journal mục 33): B `FR-AI-16 → 23` · C `FR-LT-24 → 39` · D `FR-CD-40 → 57` · E `FR-KP-58 → 79` · F `FR-QT-80 → 86` · G `FR-NN-87 → 90`.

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
| NFR-09 | Performance | Lên lịch bằng AI quá 60 giây thì máy chủ dừng lượt và trả lại lượt. App hỏi trạng thái 2 giây một lần | R-03.3, R-03.6 |
| NFR-10 | Availability | Mọi màn có dữ liệu máy chủ có đủ 4 trạng thái: đang tải, rỗng, lỗi có Thử lại, mất mạng | rule 04 |
| NFR-11 | a11y | Vùng chạm tối thiểu 48dp; cỡ chữ hệ thống 130% không vỡ bố cục; nội dung có mô tả cho trình đọc màn hình | rule 04 |
| NFR-12 | i18n | Chuỗi hiển thị qua tệp ngôn ngữ, không viết cứng trong màn. Tiền VND định dạng `1.250.000 đ` | rule 02, rule 04 |
| NFR-13 | Concurrency | Sửa lịch theo thao tác, mỗi hoạt động có `version`; xung đột chỉ khi cùng một hoạt động. POST tạo dữ liệu hoặc gọi AI gửi `Idempotency-Key`, thử lại giữ nguyên khoá | journal mục 8, rule 04 |
| NFR-14 | Audit trail | Mọi thao tác quản trị ghi nhật ký chỉ đọc, ghi trước và sau khi đổi giá trị. Thay đổi trong chuyến chung ghi nhật ký thay đổi | R-14.10, R-07.6 |
| NFR-15 | Data retention | Xoá tài khoản: dữ liệu chính xoá ngay; bản sao lưu và nhật ký hệ thống xoá trong tối đa 30 ngày. Thời gian lưu nhật ký quản trị `[chờ xác nhận — OQ-10]` (đề xuất 1 năm) | RD-74, journal mục 24 |
| NFR-16 | Backup / recovery | `[chờ xác nhận — OQ-11]` | nguồn im lặng |
| NFR-17 | Rate limit | Hạn mức AI theo ngày (mặc định 5 lần lên lịch · 30 câu trợ lý · 10 lần quét, đề xuất chưa đo); khoá đăng nhập 15 phút sau 5 lần sai. Chặn lạm dụng ở đăng ký, quên mật khẩu, xoá trên web, gửi lại email `[chờ xác nhận — OQ-12]` | R-00.3, R-01.4 |

## Mục 5 — Data entities

Nhóm A khai các thực thể của tài khoản. Thực thể các nhóm sau bổ sung khi viết nhóm đó.

| Entity | Thuộc tính chính | Quan hệ | PII / nhạy cảm | Nguồn |
|---|---|---|---|---|
| Tài khoản | email, cách đăng nhập (mật khẩu · Google), mật khẩu, lúc xác nhận 18 tuổi, trạng thái, tên người dùng | 1-1 Hồ sơ du lịch, 1-1 Cài đặt, 1-n Phiên | email: PII · mật khẩu: nhạy cảm | F-01, F-02, F-68 |
| Phiên đăng nhập | máy, lúc mở, lúc hết hạn | n-1 Tài khoản | token: nhạy cảm | F-05, NFR-01 |
| Hồ sơ du lịch | sở thích, phong cách, phương tiện đi xa, đi gần, ngân sách thường dùng, tuổi | 1-1 Tài khoản | tuổi: PII | F-07 |
| Cài đặt | tiền tệ, giao diện tối, công tắc từng loại thông báo, gửi báo cáo lỗi, La Cà nhớ sở thích, hiện trang trên Google | 1-1 Tài khoản | — | F-10 → F-12 |
| Liên kết email | loại (xác minh · đặt lại mật khẩu · xoá tài khoản), hết hạn lúc nào, đã dùng chưa | n-1 Tài khoản | — | F-03, F-04, F-08 |
| Góp ý | loại (Góp ý · Báo lỗi), nội dung ≤1000 ký tự, phiên bản app, đời máy, phiên bản Android, màn đang mở, lúc gửi, trạng thái, ai xử lý lúc nào | n-1 Tài khoản | — | F-15, journal mục 23 |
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

**Vòng đời Liên kết email.** Còn hạn → Đã dùng (mở và hoàn tất) · Còn hạn → Hết hạn (quá thời hạn). Đã dùng và Hết hạn không quay lại Còn hạn. `[derived]`

## Mục 6 — Integration points

| Mã | Hệ thống ngoài | Chiều | Dữ liệu | Sẵn sàng | Nguồn |
|---|---|---|---|---|---|
| E-01 | Google Sign-In + Firebase Auth (custom token) | Hai chiều | Danh tính Google → phiên | Chưa rõ: ADR-E06 `Proposed` | rule 02, BLOCKERS B-03 |
| E-02 | Dịch vụ gửi email (qua Backend) | Ghi | Email xác minh, đặt lại mật khẩu, xoá tài khoản, mở khoá | Chưa rõ (OQ-14) | F-03, F-04, F-08 |
| E-03 | Thông báo đẩy FCM | Ghi | Nhắc lịch, lời mời, thay đổi trong chuyến, tin nhắn | Có (journal mục 9) | F-77 |
| E-04 | Dịch vụ AI (qua Backend) | Hai chiều | Lên lịch, trợ lý, quét hoá đơn | Có ở Backend (ADR-E03) | F-16, F-37, F-57 |
| E-05 | Bản đồ hiển thị Mapbox | Đọc | Nền bản đồ, tuyến | Có (ADR-E05) | F-35, F-66 |
| E-06 | Dữ liệu địa điểm (qua Backend) | Đọc | Nơi, giờ mở cửa, giá, ảnh | Một phần: chưa có ảnh (BLOCKERS B-06) | F-58, F-88 |
| E-07 | Firebase Crashlytics | Ghi | Báo cáo lỗi, tắt được | Có (ADR-E09) | F-10 |
| E-08 | Google Play, App Links | Đọc | Mở app hoặc Play từ link chia sẻ | Chưa rõ: lệch rule 02 | journal mục 10 |
| E-09 | Dự báo thời tiết theo giờ | Đọc | Nhiệt độ, xác suất mưa | Chưa rõ (OQ-15) | F-52 |
| E-10 | Tỷ giá | Đọc | Tỷ giá quy đổi hiển thị | Chưa rõ (OQ-09) | F-11 |

## Mục 7 — Business rules

Quy tắc của userflow (`R-NN.n`) là quy tắc nghiệp vụ của PRD, giữ nguyên mã và nội dung ở [USERFLOW.md](USERFLOW.md). Bảng dưới liệt kê quy tắc nhóm A dùng, và các quy tắc chỉ có ở PRD (`BR-NN`).

| Mã | Phát biểu | FR áp dụng | Nguồn |
|---|---|---|---|
| R-00.2, R-00.4 | Phiên hết hạn trả về đúng màn; mất mạng dùng dữ liệu đã tải, hàng đợi theo thao tác | FR-TK-05, FR-TK-13 | USERFLOW |
| R-01.1 → R-01.7 | Hướng dẫn, đăng ký, xác minh, khoá đăng nhập, tài khoản bị khoá, Google, hồ sơ | FR-TK-01 → FR-TK-07 | USERFLOW |
| R-02.1 → R-02.3 | Xác minh email, câu chung khi quên mật khẩu, liên kết dùng một lần | FR-TK-03, FR-TK-04 | USERFLOW |
| R-13.1 → R-13.6 | Quyền thông báo, góp ý, đăng xuất, xoá tài khoản | FR-TK-08, 09, 12, 15 | USERFLOW |
| BR-01 | Dữ liệu thiếu hiện đúng nhãn "chưa xác định" · "chưa gồm" · "ước tính chưa đủ" · "gợi ý chưa xếp giờ" · "tạm tính 1 người"; không hiện 0 thay cho không biết | cắt ngang | FL Config digest, rule 04 |
| BR-02 | Thông báo lỗi của máy chủ: `messageEn` trống thì dùng `messageVi`; không hiện chuỗi trống | cắt ngang | rule 04 |
| BR-03 | Đăng ký, quên mật khẩu, xoá trên web trả cùng một kết quả cho mọi email đúng định dạng, không lộ email nào có tài khoản. Thông tin riêng gửi qua email tới chính hộp thư đó | FR-TK-01, FR-TK-04, FR-TK-08 | journal mục 8, 34; RD-72g, RD-74 |
| BR-04 | Xoá tài khoản xoá mọi dữ liệu do người dùng tạo; tin trong nhóm giữ lại với tên "Người dùng đã xoá" | FR-TK-08 | journal mục 9 |

## Mục 8 — Scope & Phasing

Nguồn không phân kỳ: Sang chốt bỏ chia giai đoạn, chỉ dùng mức ưu tiên (journal mục 1). Cột "Hợp đồng" của FL (`SOW` · `Cần CR`) ghi ở dòng Priority của từng FR.

## Mục 9 — Coverage nguồn ràng buộc

Tầng ràng buộc: 90 mã F của FL v1.3. Nhóm A:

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
| F-16 → F-90 | Nhóm B tới G | — | Chưa viết |

## Mục 10 — Open Questions

| Mã | Câu hỏi | Block | Nguồn gây mơ hồ | Trạng thái |
|---|---|---|---|---|
| OQ-01 | Có chỉ tiêu nghiệm thu đo được cho các goal không (tỷ lệ lên lịch thành công, thời gian từ câu kể tới lịch đã lưu)? | Mục 1 | Nguồn không có KPI | Mở |
| OQ-02 | Đăng ký bằng email đã có tài khoản: giữ câu "Email này đã có tài khoản" như RD-71, hay đổi sang câu chung kèm email báo cho chủ tài khoản để không lộ email (như BR-03)? | AC-TK-01.3 | RD-71 vênh BR-03 | Sang chốt 15/12: câu chung, kèm email báo cho chủ tài khoản. RD-71 sửa theo |
| OQ-03 | Email Google trùng email đã đăng ký bằng mật khẩu: gộp vào tài khoản cũ hay báo dùng cách đăng nhập cũ? | AC-TK-02.4 | Nguồn im lặng; ADR-E06 `Proposed` | Mở |
| OQ-04 | Thời hạn liên kết xác minh email và liên kết đặt lại mật khẩu? (liên kết xoá trên web đã có: 24 giờ) | AC-TK-03.5, AC-TK-04.6 | R-02.3 ghi "chốt ở API" | Mở |
| OQ-05 | Đang khoá 15 phút vì sai mật khẩu, đăng nhập bằng Google có được không? | AC-TK-05.2 | RD-71e ghi "Đăng nhập bằng mật khẩu tạm khoá" | Mở |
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

## Mục 11 — Các mục điều kiện

**Ngoài scope nguồn ràng buộc — chờ xác nhận:** không có. Mọi FR nhóm A trỏ về mã F của FL.

**Đề xuất bổ sung — chờ xác nhận:**

| Đề xuất | Vì sao | Liên quan |
|---|---|---|
| Đổi mật khẩu khi đang đăng nhập (trong Cài đặt) | Hiện chỉ đổi được qua Quên mật khẩu; tài khoản mật khẩu thường cần lối đổi trực tiếp | FR-TK-04 |
| Xem và đăng xuất các máy đang đăng nhập | Khoá tài khoản và đặt lại mật khẩu đã đóng mọi phiên, nhưng người dùng chưa tự làm được | FR-TK-05, FR-TK-09 |

**Việc design theo quyết định ở PRD:**

| Màn | Sửa | Quyết định |
|---|---|---|
| RD-71b, 71c | Đăng ký với email đã có tài khoản: bỏ câu "Email này đã có tài khoản", sang RD-72 như đăng ký mới | OQ-02 |
| RD-39b | Gỡ mục chọn ngôn ngữ | OQ-08 |
| RD-47d | Gỡ công tắc "Báo trễ khi không mở ứng dụng" | OQ-07 |

**Giả định:** không có.

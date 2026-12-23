# Userflow — AI Travel Planner theo bộ prototype RD

> Version: v1.2 · Ngày: 23/12/2026 · Trạng thái: Sang duyệt 15/12/2026; v1.1 đồng bộ theo PRD v0.8 (thêm R-11.6, sửa F-79, link chưa cài app); v1.2 đồng bộ theo PRD v0.9, Sang chốt 23/12 theo backend staging (sửa R-00.4, R-01.4, R-03.1, R-07.6, R-08.2, R-08.5, R-08.7)
> Nguồn: [FEATURE-LIST.md](FEATURE-LIST.md) v1.6 (mã `F-NN`, `SCR-*`) · prototype `spikes/design/` (41 màn, 365 khung) · `spikes/design/admin.html` (10 màn AD) · [journal 2026-12-15-fl-prd-api-rd.md](../progress/journal/2026-12-15-fl-prd-api-rd.md)
> Thứ tự đã chốt: FL → **userflow** → PRD → API contract. PRD viết sau dùng lại mã luồng `UF-NN` và mã quy tắc `R-NN.n` ở file này.
> Bản userflow cũ vẽ mọi cạnh điều hướng của bản 350 khung (`spikes/design/USERFLOW.md`) đã xoá ngày 15/12/2026, xem lại trong lịch sử git. Tệp này vẽ luồng nghiệp vụ, mỗi cạnh có quy tắc, dùng mã của FL v1.6.

## Cách đọc

| Ký hiệu | Nghĩa |
|---|---|
| Nút `RD-63e` | Một khung trong prototype. Tra màn ở FL mục 2 (`SCR-EU-63` = RD-63). Nút `AD-03b` là khung ở `admin.html` |
| Nút bo tròn | Việc máy chủ hoặc hệ thống làm, người dùng không thấy màn |
| Nút hình thoi | Điều kiện rẽ nhánh |
| Cạnh nét đứt | Việc xảy ra ở chỗ khác: email, thông báo, máy chủ, người dùng khác |
| Chữ trên cạnh | Người dùng làm gì, kèm điều kiện khi có, và mã quy tắc `R-NN.n` |
| Bảng quy tắc dưới mỗi sơ đồ | Quy tắc đầy đủ của từng cạnh, có nguồn: khung RD, mục journal, hoặc `Sang duyệt 15/12` cho quy tắc không có trong prototype và journal |

Nguyên tắc chung cho mọi luồng (FL, Config digest):
- AI đề xuất, người dùng quyết định. Lịch trình chỉ đổi khi người dùng bấm đồng ý, và hoàn tác được.
- Dữ liệu thiếu hiện đúng nhãn: "chưa xác định" · "chưa gồm" · "ước tính chưa đủ" · "gợi ý chưa xếp giờ" · "tạm tính 1 người". Không hiện 0 thay cho "không biết".
- Cảnh báo (trùng giờ, ngoài giờ mở cửa, vượt ngân sách) không chặn thao tác.

## Danh sách luồng

| Mã | Luồng | Mã F | Ưu tiên cao nhất |
|---|---|---|---|
| UF-00 | Trạng thái chung: tải, rỗng, lỗi, mất mạng, phiên hết hạn, hết lượt AI | F-05, F-13, F-39 | Must |
| UF-01 | Mở app lần đầu, đăng ký, đăng nhập | F-01, F-02, F-05, F-06, F-07 | Must |
| UF-02 | Xác minh email, quên mật khẩu (app và web) | F-03, F-04 | Must |
| UF-03 | Lên lịch bằng AI từ Trang chủ tới lịch trình đã lưu | F-16, F-19 → F-22, F-39, F-40 | Must |
| UF-04 | Tự điền thông tin chuyến, sửa chuyến đã có lịch | F-07, F-17, F-18, F-23 | Must |
| UF-05 | Chỉnh lịch trình | F-24 → F-36 | Must |
| UF-06 | Trợ lý La Cà | F-37, F-38, F-39 | Must |
| UF-07 | Đi cùng nhau: mời, xin vào, vai trò, bình chọn, cùng sửa | F-45, F-46, F-47, F-76 | Should |
| UF-08 | Chia sẻ chuyến và xem chuyến được chia sẻ | F-48, F-64 | Should |
| UF-09 | Trên đường đi: hôm nay, nhắc lịch, chi tiêu, quét hoá đơn, check-in | F-52 → F-57, F-62 | Should |
| UF-10 | Quản lý chuyến, sau chuyến: kỷ niệm, nhìn lại, xuất, xoá | F-41 → F-44, F-49, F-50, F-51 | Must |
| UF-11 | Khám phá: tìm, bản đồ, địa điểm, sự kiện, tour, đóng góp | F-58 → F-61, F-65 → F-67, F-74, F-75, F-78 | Must |
| UF-12 | Cộng đồng: bài, bình luận, theo dõi, chặn, báo cáo, trò chuyện | F-63, F-68 → F-73 | Must |
| UF-13 | Cài đặt, quyền riêng tư, thông báo, đăng xuất, xoá tài khoản | F-08 → F-13, F-15, F-77 | Must |
| UF-14 | Quản trị: báo cáo, khoá tài khoản, đóng góp, danh mục, hạn mức, góp ý, nhật ký | F-80 → F-86 | Must |

---

## UF-00 · Trạng thái chung

Áp cho mọi màn có dữ liệu từ máy chủ (`SCR-EU-S02`), không vẽ khung riêng ở từng màn.

```mermaid
flowchart TD
  open["Mở một màn có dữ liệu máy chủ"] --> load(["Đang tải"])
  load -->|"Có dữ liệu"| ok["Màn bình thường"]
  load -->|"Rỗng"| empty["Trạng thái rỗng, có lối làm việc đầu tiên"]
  load -->|"Lỗi máy chủ"| err["Lỗi, nút Thử lại"]
  load -->|"Mất mạng"| off{"Chuyến đã tải trước?"}
  off -->|"Có · R-00.4"| cache["Dùng dữ liệu đã tải, sửa vào hàng đợi<br/>RD-39g"]
  off -->|"Không"| need["Phần cần có mạng<br/>RD-39k"]
  err -->|"Thử lại · R-00.1"| load
  ok -->|"Máy chủ báo phiên hết hạn · R-00.2"| s03["RD-71f Phiên hết hạn"]
  s03 -->|"Đăng nhập lại"| back["Trở lại đúng màn đang dùng"]
  ok -->|"Gọi AI khi hết lượt · R-00.3"| s05["Hết lượt: RD-01u · 62f · 28k · 54h"]
```

| Mã | Quy tắc | Nguồn |
|---|---|---|
| R-00.1 | Thử lại tự động tối đa 1 lần sau khi làm mới phiên. Thao tác tạo dữ liệu hoặc gọi AI gửi lại đúng khoá chống trùng (`Idempotency-Key`) | rule 04 |
| R-00.2 | Phiên hết hạn: về đăng nhập, đăng nhập xong trả lại màn đang dùng | F-05, RD-71f |
| R-00.3 | Hạn mức AI theo ngày, mặc định 5 lần lên lịch · 30 câu trợ lý · 10 lần quét hoá đơn (đề xuất, chưa đo), quản trị đổi ở AD-08. Tính lại lúc 00:00 giờ Việt Nam. Hết lượt thì báo giờ dùng lại. AI lỗi, huỷ, hoặc không làm được thì không trừ lượt | journal mục 8, 22; man-01, man-28 |
| R-00.4 | Mất mạng: chuyến đã tải dùng được, thay đổi xếp hàng theo thao tác, có mạng thì gửi. Người khác đã lưu lịch trong lúc đó (khác `version` của lịch) thì không gửi đè: tải bản mới, liệt kê thay đổi chưa gửi được để làm lại; không tự chọn (Sang chốt 23/12, theo staging) | F-13, RD-39f–39k, PRD AC-TK-13.4 |

---

## UF-01 · Mở app lần đầu, đăng ký, đăng nhập

```mermaid
flowchart TD
  start(["Mở app"]) --> s01["SCR-EU-S01 Màn khởi động<br/>chưa vẽ, đề xuất"]
  s01 --> seen{"Đã xem hướng dẫn?"}
  seen -->|"Chưa · R-01.1"| g70["RD-70 Hướng dẫn 3 trang"]
  seen -->|"Rồi, chưa đăng nhập"| w71["RD-71 Màn chào"]
  seen -->|"Rồi, còn phiên"| home["RD-01 Trang chủ"]
  g70 -->|"Xong hoặc Bỏ qua"| w71
  w71 -->|"Đăng ký bằng email"| r71["RD-71b Đăng ký"]
  r71 -->|"Thiếu hoặc sai · R-01.2"| c71["RD-71c Thiếu thông tin"]
  c71 --> r71
  r71 -->|"Đủ, từ 18 tuổi, đồng ý điều khoản"| mail["RD-72 Kiểm tra hộp thư<br/>sang UF-02"]
  mail -->|"Để sau · R-01.3"| home
  w71 -->|"Đăng nhập"| l71["RD-71d Đăng nhập"]
  l71 -->|"Sai mật khẩu nhiều lần, Firebase khoá · R-01.4"| e71["RD-71e Tạm khoá đăng nhập bằng mật khẩu"]
  l71 -->|"Đúng, tài khoản bị khoá · R-01.5"| i71["RD-71i Tài khoản bị khoá"]
  l71 -->|"Đúng"| home
  l71 -->|"Quên mật khẩu"| f72["RD-72e sang UF-02"]
  w71 -->|"Google"| g71["RD-71g Chọn tài khoản Google"]
  g71 -->|"Huỷ · R-01.6"| w71
  g71 -->|"Lần đầu"| h71["RD-71h Đồng ý điều khoản, xác nhận 18 tuổi"]
  g71 -->|"Đã có tài khoản"| home
  h71 --> home
  home -->|"Mở Hồ sơ du lịch · R-01.7"| p73["RD-73 Hồ sơ du lịch, tuỳ chọn"]
```

| Mã | Quy tắc | Nguồn |
|---|---|---|
| R-01.1 | Hướng dẫn hiện một lần. Đã xem hoặc bỏ qua thì không tự hiện lại, xem lại từ Cài đặt (RD-70d) | F-06, man-70 |
| R-01.2 | Đăng ký cần email, mật khẩu, xác nhận từ 18 tuổi, đồng ý điều khoản. Thiếu ô nào thì báo ngay tại ô đó | F-01, RD-71c |
| R-01.3 | Chưa xác minh email vẫn dùng app. Danh sách chuyến và Cài đặt có dòng nhắc, không đóng hẳn được, xác minh xong tự mất. Chưa xác minh thì không đặt lại mật khẩu được | F-03, man-72, RD-39l |
| R-01.4 | Sai mật khẩu nhiều lần thì Firebase tạm khoá đăng nhập bằng mật khẩu; số lần và thời gian do Firebase đặt (Sang chốt 23/12, theo staging; bản trước: 5 lần, 15 phút) | F-05, RD-71e, PRD AC-TK-05.1 |
| R-01.5 | Chỉ báo "đã bị khoá" khi đã đúng mật khẩu hoặc đúng tài khoản Google, để không lộ email nào có tài khoản. Xin xem lại qua email hỗ trợ | man-71, journal mục 18 |
| R-01.6 | Huỷ ở bước Google chỉ đóng, không báo lỗi | man-71 |
| R-01.7 | Hồ sơ du lịch không bắt buộc, mọi trường bỏ trống được. Chuyến mới không chọn riêng thì lấy mặc định từ hồ sơ và ghi rõ là lấy từ hồ sơ | F-07, RD-73g |

---

## UF-02 · Xác minh email, quên mật khẩu

Liên kết trong email mở trang web (`WB`), không mở app.

```mermaid
flowchart TD
  m72["RD-72 Kiểm tra hộp thư"] -->|"Gửi lại"| m72
  m72 -.->|"Email xác minh RD-72b"| wb1["WB-01 Đã xác minh, RD-72c"]
  wb1 -.-> done1(["Dòng nhắc trong app tự mất · R-02.1"])
  f72["RD-72e Quên mật khẩu"] -->|"Nhập email đúng định dạng · R-02.2"| g72["RD-72g Đã gửi liên kết, câu chung"]
  g72 -.->|"Email có tài khoản đã xác minh"| wb2["WB-02 Đặt mật khẩu mới, RD-72h"]
  wb2 -->|"Mật khẩu hợp lệ · R-02.3"| i72["RD-72i Đã đặt mật khẩu mới"]
  i72 -.-> l71["RD-71d Đăng nhập trong app"]
```

| Mã | Quy tắc | Nguồn |
|---|---|---|
| R-02.1 | Xác minh xong thì dòng nhắc ở danh sách chuyến và Cài đặt tự mất | F-03, man-72 |
| R-02.2 | Mọi email đúng định dạng nhận cùng một câu "đã gửi liên kết", dù email đó chưa đăng ký, là tài khoản Google hay chưa xác minh | F-04, journal mục 8, man-72 |
| R-02.3 | Liên kết đặt lại mật khẩu dùng một lần và có hạn. Thời hạn chốt ở API | Sang duyệt 15/12 |

---

## UF-03 · Lên lịch bằng AI từ Trang chủ

Luồng chính của sản phẩm.

```mermaid
flowchart TD
  h01["RD-01 Trang chủ"] -->|"Kể một câu, chọn tuỳ ý ngày, người, ngân sách · chuyến mới, không chờ lượt của chuyến khác (R-03.1)"| quota{"Còn lượt hôm nay?"}
  quota -->|"Hết · R-00.3"| u01["RD-01u Hết lượt, cho tự tạo chuyến"]
  u01 -->|"Tự tạo chuyến"| f31["RD-31b sang UF-04"]
  quota -->|"Còn"| ppl{"Đã có số người?"}
  ppl -->|"Chưa · R-03.2"| m31["RD-31m Hỏi số người một lần"]
  m31 --> run
  ppl -->|"Có"| run(["Gửi lên máy chủ, nhận mã lượt · R-03.3"])
  run --> w61["RD-61 AI đang lên lịch"]
  w61 -->|"Thu nhỏ · R-03.4"| b61["RD-61b Về Trang chủ, AI vẫn chạy"]
  w61 -->|"Huỷ"| d61["RD-61d Hỏi trước khi huỷ"]
  d61 -->|"Đồng ý huỷ · R-03.5"| e61["RD-61e Chuyến vẫn được lưu"]
  w61 -->|"Lỗi hoặc quá 60 giây · R-03.6"| f61["RD-61f Thử lại được"]
  b61 -->|"Lỗi khi đang ở chỗ khác"| g61["RD-61g Dòng chuyến báo chưa lên được"]
  f61 -->|"Thử lại, còn lượt"| run
  w61 -->|"Xong · R-03.7"| c61["RD-61c Tự mở màn chọn"]
  b61 -->|"Xong, chạm dòng chuyến hoặc thông báo"| p62
  c61 --> p62["RD-62 So sánh 3 phương án"]
  p62 -->|"Mở một phương án"| e63["RD-63e Xem và chỉnh trước khi chọn"]
  e63 -->|"Chọn"| b62["RD-62b Hỏi lại trước khi chọn"]
  b62 -->|"Đồng ý · R-03.8"| s63["RD-63 Lịch trình đã lưu"]
  p62 -->|"Báo không phù hợp · R-03.9"| c62["RD-62c Chọn lý do"]
  p62 -->|"Lên lịch lại · R-03.10"| d62["RD-62d Điều muốn đổi"]
  d62 -->|"Còn lượt"| run
  d62 -->|"Hết lượt"| f62["RD-62f Hết lượt lên lịch lại"]
  run -.->|"Không có lịch đúng hết yêu cầu · R-03.11"| e62["RD-62e Một phương án thay thế, kèm vi phạm"]
  e62 --> e63
```

| Mã | Quy tắc | Nguồn |
|---|---|---|
| R-03.1 | Mỗi lúc chỉ chạy một lượt lên lịch cho mỗi chuyến; các chuyến khác nhau không chặn nhau. Chuyến đang có lượt chạy mà gửi thêm (vd Chủ chuyến gửi từ máy khác) thì mở lượt đó và báo đợi xong (Sang chốt 23/12, theo staging; bản trước: mỗi người dùng) | man-61, PRD AC-AI-16.5, 22.6 |
| R-03.2 | Chưa có số người thì hỏi đúng một lần trước khi lên lịch. Bỏ qua thì chi phí ghi "tạm tính 1 người" | F-16, F-33, RD-31m |
| R-03.3 | Gửi xong máy chủ trả `202` kèm mã lượt, app hỏi trạng thái 2 giây một lần. Mở lại chuyến thì đọc trạng thái từ máy chủ | rule 02 (ADR-E03 D5) |
| R-03.4 | Rời màn chờ thì AI vẫn chạy. Dòng chuyến ở Trang chủ ghi trạng thái: "AI đang lên lịch trình" · "Có 3 phương án, chọn một" · "Chưa lên được lịch trình" | F-19, man-61 |
| R-03.5 | Huỷ không trừ lượt. Chuyến giữ thông tin đã nhập. Đang lên lịch lại thì lịch trình cũ giữ nguyên | man-61, RD-61e |
| R-03.6 | AI lỗi hoặc quá 60 giây là một trạng thái: máy chủ dừng lượt, trả lại lượt ("Lượt này không bị tính"), chuyến giữ thông tin. Thử lại dùng một lượt mới, hết lượt thì về Trang chủ | journal mục 25, RD-61f, 61g |
| R-03.7 | Xong thì tự mở màn chọn, trừ khi người dùng đã sang màn khác: khi đó chỉ đổi dòng chuyến ở Trang chủ và có thông báo | man-61, F-76 |
| R-03.8 | Chọn một phương án thì lưu thành lịch trình của chuyến, hai phương án kia không lưu. Phần đã chỉnh ở RD-63e đi theo phương án được chọn | F-20, man-62 |
| R-03.9 | Báo không phù hợp chỉ ghi nhận lý do, không tự lên lịch lại, không trừ lượt | F-21, Sang duyệt 15/12 |
| R-03.10 | Lên lịch lại dùng một lượt. Hoạt động đã cố định giữ nguyên chỗ | F-22, RD-63d |
| R-03.11 | Không có lịch đúng hết yêu cầu thì máy chủ trả một phương án thay thế, liệt kê từng điểm vi phạm | F-20, man-62 |
| R-03.12 | Đổi thông tin chuyến trong lúc AI đang chạy thì lượt cũ bị bỏ, kết quả của nó không tính | man-61 |

---

## UF-04 · Tự điền thông tin chuyến, sửa chuyến đã có lịch

```mermaid
flowchart TD
  n31["RD-31n Tạo chuyến: kể hoặc tự điền"] -->|"Kể"| h01["RD-01 sang UF-03"]
  n31 -->|"Tự điền"| b31["RD-31b Chuyến mới, chưa điền"]
  b31 -->|"Chọn 1 tới 5 điểm đến"| c31["RD-31c"]
  b31 -->|"Chọn ngày đi và về"| d31["RD-31d"]
  b31 -->|"Ngân sách"| e31["RD-31e"]
  b31 -->|"Tuỳ chọn: người, giờ, sở thích, phương tiện · R-04.1"| h31["RD-31h"]
  c31 -->|"Từ 2 điểm đến"| f31["RD-31f Thứ tự hiện tại"]
  f31 -->|"So với đề xuất · R-04.2"| g31["RD-31g Thứ tự AI đề xuất"]
  g31 -->|"Chọn hoặc tự xếp"| a31["RD-31 Đã điền đủ"]
  d31 --> a31
  e31 --> a31
  h31 --> a31
  a31 -->|"Lưu để lên lịch sau · R-04.3"| trips["RD-11 Chuyến chưa có lịch trình"]
  a31 -->|"Lên lịch"| run(["UF-03 từ bước kiểm lượt"])
  s63["RD-63 Lịch đã lưu"] -->|"Sửa thông tin chuyến"| i31["RD-31i Cảnh báo trước khi lưu"]
  i31 -->|"Lưu · R-04.4"| k31["RD-31k Lịch trình chưa khớp"]
  k31 -->|"Lên lịch lại"| run
  k31 -->|"Giữ, tự chỉnh tay"| s63
  p62["RD-62 Còn phương án chờ chọn"] -->|"Sửa thông tin chuyến"| l31["RD-31l Hỏi trước khi bỏ phương án"]
  l31 -->|"Đồng ý · R-04.5"| a31
```

| Mã | Quy tắc | Nguồn |
|---|---|---|
| R-04.1 | Bắt buộc: điểm đến, ngày đi và về, ngân sách. Còn lại tuỳ chọn, để trống thì lấy từ hồ sơ du lịch (R-01.7) | F-17, F-07 |
| R-04.2 | Giờ di chuyển ước tính theo đường bộ, làm tròn 15 phút. Thứ tự đang có đã ngắn nhất thì giữ. Nơi không có toạ độ thì ghi "chưa xác định" | F-18, man-31 |
| R-04.3 | Lưu chuyến không cần lên lịch ngay. Chuyến nằm ở danh sách với nhãn "Chưa có lịch trình" | F-17, man-61 |
| R-04.4 | Đổi điểm đến hoặc ngày khi đã có lịch thì không tự đổi lịch trình: giữ lịch, gắn banner "chưa khớp" tới khi lên lịch lại hoặc tự chỉnh | F-23, man-31 |
| R-04.5 | Còn phương án chờ chọn mà sửa thông tin thì các phương án đó bị bỏ, phải hỏi trước | F-23, RD-31l |

---

## UF-05 · Chỉnh lịch trình

Một màn cho hai lúc: phương án đang xem (RD-63e, chưa lưu) và lịch trình đã lưu (RD-63). Mọi thay đổi hoàn tác được.

```mermaid
flowchart TD
  s63["RD-63 Lịch từng ngày"] -->|"Chạm một hoạt động"| a57["RD-57 Chi tiết hoạt động"]
  s63 -->|"Giữ lâu, kéo · R-05.1"| i63["RD-63i Đổi thứ tự hoặc ngày"]
  a57 -->|"Đổi giờ"| d57["RD-57d Chọn giờ"]
  d57 -->|"Trùng giờ hoặc ngoài giờ mở cửa · R-05.2"| b57["RD-57b Cảnh báo, gợi ý giờ khác"]
  a57 -->|"Chuyển ngày"| e57["RD-57e"]
  a57 -->|"Cố định, dự phòng, ghi chú, ngân sách · R-05.3"| c57["RD-57c, 57f"]
  a57 -->|"Thêm chi tiêu"| h57["RD-57h sang UF-09"]
  s63 -->|"Nút cộng"| l63["RD-63l"]
  l63 -->|"Thêm nơi"| r18["RD-18 Thêm vào lịch"]
  r18 -->|"Nơi chưa có thời lượng · R-05.4"| f18["RD-18f Vào gợi ý chưa xếp giờ"]
  r18 -->|"Nhập thủ công hoặc ghim"| g18["RD-18g, 18h"]
  l63 -->|"Thêm di chuyển · R-05.5"| b58["RD-58b Chặng tự nhập"]
  s63 -->|"Chạm một chặng"| k63["RD-63k Đổi phương tiện"]
  s63 -->|"Đổi quán ăn hoặc chỗ ở"| c63["RD-63c 3 lựa chọn"]
  s63 -->|"Tuỳ chọn ngày · R-05.6"| f63["RD-63f Thêm, chuyển, xoá ngày"]
  s63 -->|"Chi phí · R-05.9"| p64["RD-64 Chi phí ước tính"]
  p64 -->|"Tìm cách rẻ hơn"| o65["RD-65 Tối ưu lịch trình"]
  s63 -->|"Tối ưu"| o65
  o65 -->|"Chọn mục tiêu"| b65(["RD-65b Đang tính"])
  b65 -->|"Có cách tốt hơn"| c65["RD-65c, 65d, 65f So trước và sau"]
  b65 -->|"Không có · R-05.7"| g65["RD-65g Nói thẳng không tìm được"]
  c65 -->|"Bỏ từng thay đổi"| e65["RD-65e"]
  c65 -->|"Áp dụng · R-05.8"| h65["RD-65h Đã áp dụng, hoàn tác được"]
  s63 -->|"Bản đồ · R-05.10"| m56["RD-56 Bản đồ chuyến đi"]
```

| Mã | Quy tắc | Nguồn |
|---|---|---|
| R-05.1 | Sửa tay chỉ đổi đúng chỗ người dùng sửa. Quãng đường của ngày vừa sửa tính lại, không tự xếp lại phần khác | man-63 |
| R-05.2 | Trùng giờ hoặc ngoài giờ mở cửa: cảnh báo và gợi ý giờ gần nhất hợp lệ, không chặn lưu. Không có giờ hợp lệ thì không gợi ý | F-25, man-57 |
| R-05.3 | Hoạt động đã cố định giữ nguyên khi lên lịch lại hoặc tối ưu | F-22, F-34 |
| R-05.4 | Nơi chưa có thời lượng hoặc chưa có giờ nằm ở "gợi ý chưa xếp giờ", kéo vào ngày được | F-27 |
| R-05.5 | Chặng tự nhập có điểm đầu, điểm cuối, giờ đi, giờ tới, qua đêm được. Dùng cho máy bay, xe khách, tàu | F-32 |
| R-05.6 | Xoá ngày thì hỏi trước. Ngày trống vẫn giữ trong lịch | F-26, RD-63g, Sang duyệt 15/12 |
| R-05.7 | Tối ưu không tìm được cách tốt hơn thì nói thẳng, không đổi gì | F-34, man-65 |
| R-05.8 | Tối ưu giữ nơi đã cố định, ngày đã qua và hôm nay. Không sinh thêm trùng giờ hay ngoài giờ mở cửa | F-34, man-65 |
| R-05.9 | Chi phí: tổng theo số người, 6 nhóm, dự phòng, phần "chưa gồm". Thiếu giá thì ghi "ước tính chưa đủ", không cộng như 0 | F-33, RD-64d |
| R-05.10 | Bản đồ: nơi không định vị được liệt kê riêng, không đặt điểm giả | F-35, RD-56e |

---

## UF-06 · Trợ lý La Cà

```mermaid
flowchart TD
  h01["RD-01 hoặc RD-63"] -->|"Mở trợ lý"| a28["RD-28, hoặc RD-28d khi mở từ một chuyến"]
  a28 -->|"Hỏi hoặc gửi ảnh"| q{"Còn lượt?"}
  q -->|"Hết · R-00.3"| k28["RD-28k Khoá ô gõ, báo giờ dùng lại"]
  q -->|"Còn"| ans(["Máy chủ gọi AI"])
  ans -->|"Câu trả lời, nơi nên đi"| b28["RD-28b, 28c"]
  ans -->|"Đề xuất sửa lịch · R-06.1"| e28["RD-28e So trước và sau"]
  e28 -->|"Đồng ý"| f28["RD-28f Lịch đổi, hoàn tác được"]
  e28 -->|"Không"| keep["Lịch giữ nguyên"]
  ans -->|"Không hiểu hoặc không làm được · R-06.2"| g28["RD-28g Lịch giữ nguyên, không trừ lượt"]
  a28 -->|"Số lượt và ghi nhớ · R-06.3"| h28["RD-28h"]
  a28 -->|"Các cuộc trò chuyện · R-06.4"| i28["RD-28i"]
```

| Mã | Quy tắc | Nguồn |
|---|---|---|
| R-06.1 | La Cà chỉ đề xuất. Lịch trình đổi khi người dùng bấm đồng ý, có so trước và sau | F-37, man-28 |
| R-06.2 | Không hiểu hoặc không làm được thì giữ nguyên lịch, nói rõ, không trừ lượt | F-39, man-28 |
| R-06.3 | Ghi nhớ sở thích bật tắt được. Xem từng điều, quên từng điều, tắt thì xoá hết | F-38, RD-47b, 47c |
| R-06.4 | Cuộc trò chuyện chưa hỏi gì thì không lưu | man-28 |

---

## UF-07 · Đi cùng nhau

```mermaid
flowchart TD
  t13["RD-13 Thành viên và lời mời"] -->|"Thêm người"| b13["RD-13b Ba cách"]
  b13 -->|"Tên người dùng"| c13["RD-13c"]
  b13 -->|"Mã hoặc link"| d13["RD-13d"]
  b13 -->|"Người chỉ có tên · R-07.1"| name["Thêm tên để chia tiền"]
  c13 --> inv(["Lời mời, hết hạn sau 7 ngày · R-07.2"])
  inv -.-> n05["RD-05b Lời mời ở người nhận"]
  n05 -->|"Nhận lời"| h05["RD-05h Vào chuyến, mặc định Người sửa"]
  n05 -->|"Quá 7 ngày"| exp["Lời mời hết hạn"]
  other["Người có mã chuyến"] -->|"Xin vào · R-07.3"| k13["RD-13k"]
  k13 --> l13["RD-13l Chờ được đồng ý"]
  l13 -.-> c05["RD-05c Yêu cầu ở Chủ chuyến"]
  c05 -->|"Đồng ý"| h05
  t13 -->|"Chủ chuyến đổi vai trò · R-07.4"| n13["RD-13n, 13o"]
  t13 -->|"Bình chọn"| e13["RD-13e"]
  e13 -->|"Hoà khi đóng"| f13["RD-13f Chủ chuyến chọn"]
  e13 -->|"Đóng · R-07.5"| g13["RD-13g Nơi thắng vào lịch"]
  f13 --> g13
  edit(["Người khác vừa lưu lịch (khác version của lịch) · R-07.6"]) -.-> m13["RD-13m Báo trên lịch trình, tải bản mới, không ghi đè"]
  t13 -->|"Hoạt động"| i13["RD-13i Nhật ký thay đổi"]
```

| Mã | Quy tắc | Nguồn |
|---|---|---|
| R-07.1 | Người chỉ có tên không có tài khoản, chỉ dùng để chia tiền, không thấy gì | FL mục 1 |
| R-07.2 | Lời mời hết hạn sau 7 ngày. Người sửa mời thì Chủ chuyến phải duyệt | journal mục 8, FL mục 1 |
| R-07.3 | Người xin vào chỉ biết tên người tạo chuyến cho tới khi được đồng ý | man-13 |
| R-07.4 | Chỉ Chủ chuyến đổi vai trò. Người sửa: sửa lịch, ghi chi tiêu, tạo và bầu bình chọn, mời. Người xem: xem, bình luận, bầu | FL mục 1 |
| R-07.5 | Bình chọn tối đa 5 nơi, mỗi người một phiếu, đổi được tới khi Chủ chuyến đóng. Hoà thì Chủ chuyến chọn. Bình chọn bữa ăn thì nơi thắng thay đúng bữa đó | F-46, man-13 |
| R-07.6 | Mỗi lần sửa lưu cả lịch kèm `version` của lịch; hoàn tác là lưu lại bản trước. Khác `version` là xung đột, kể cả khi hai người sửa hai hoạt động khác nhau: báo ngay trên lịch, tải bản mới, không ghi đè, người dùng làm lại nếu vẫn muốn. Mọi thay đổi vào nhật ký (Sang chốt 23/12, theo staging; bản trước: `version` từng hoạt động, chọn bản giữ) | journal mục 8, F-47, man-13 |
| R-07.7 | Rời chuyến: người rời mất quyền xem, khoản chi đã ghi giữ lại cho nhóm | F-45, Sang duyệt 15/12 |

---

## UF-08 · Chia sẻ chuyến và xem chuyến được chia sẻ

```mermaid
flowchart TD
  a14["RD-14 Riêng tư, mặc định · R-08.1"] -->|"Chỉ link"| b14["RD-14b"]
  a14 -->|"Công khai"| e14["RD-14e"]
  b14 -->|"Bật tắt Ngày đi, Chi phí · R-08.7"| c14["RD-14c"]
  e14 -->|"Đăng lên Khám phá · R-08.2"| d14["RD-14d"]
  d14 --> f14["RD-14f Bài của bạn trong Khám phá"]
  b14 -->|"Về Riêng tư · R-08.3"| a14
  nolich["Chuyến chưa có lịch"] --> g14["RD-14g Chưa chia sẻ được"]
  link(["Người nhận bấm link"]) --> app{"Đã cài app?"}
  app -->|"Chưa · R-08.4"| play["Trang web chờ: nút Mở app, Tải từ Google Play"]
  app -->|"Rồi, chưa đăng nhập"| login["UF-01, xong mở đúng chuyến"]
  app -->|"Rồi, đã đăng nhập"| v10["RD-10 Chuyến được chia sẻ"]
  login --> v10
  v10 -->|"Kiểu câu chuyện hoặc gọn"| b10["RD-10b, 10c"]
  v10 -->|"Dùng lịch này, nhập ngày đi và ngân sách · R-08.5"| g10["RD-10g Đã chép thành chuyến của bạn"]
  v10 -->|"Nhờ AI chỉnh · R-08.6"| h10["RD-10h"]
  h10 --> i10["RD-10i Ghi rõ điều không đáp ứng được"]
```

| Mã | Quy tắc | Nguồn |
|---|---|---|
| R-08.1 | Chuyến mới luôn riêng tư | journal mục 9, man-14 |
| R-08.2 | Bài trên Khám phá dựng thẳng từ chuyến, luôn khớp lịch trình và mức xem hiện tại. Chuyến chưa kết thúc mà đang bật Ngày đi thì nhắc vì người lạ sẽ biết bạn đang ở đâu (Sang chốt 23/12) | man-14 |
| R-08.3 | Về Riêng tư thì mọi link đã gửi hết hiệu lực. Bật lại là link mới | man-14 |
| R-08.4 | Link bắt buộc cài app: link mở trang web chờ của Backend chỉ có nút Mở app và Tải từ Google Play. Không có trang web xem chuyến, không có đường đọc công khai. Không dùng App Links (rule 02) | journal mục 10, 42; F-48 |
| R-08.5 | Chép thì hỏi ngày đi và ngân sách (bắt buộc), số người (tuỳ chọn). Đã chép rồi thì mở lại bản đã chép, không hỏi lại, không tạo bản trùng (Sang chốt 23/12, theo staging; bản trước: chép ngay) | man-10, PRD AC-KP-64.2 |
| R-08.6 | Nhờ AI chỉnh dùng một lượt lên lịch. Mở ra đã chọn sẵn theo chuyến gốc. Ba bản chỉnh dựng từ lịch gốc, không giữ được hết thì ghi rõ đã bỏ gì | F-64, man-10, R-00.3 |
| R-08.7 | Người xem luôn thấy lịch trình; ngày đi và chi phí chỉ thấy khi người đăng bật công tắc tương ứng (Sang chốt 23/12, theo staging; bản trước: chọn bốn phần) | F-48, man-10, PRD AC-CD-48.3 |

---

## UF-09 · Trên đường đi

```mermaid
flowchart TD
  t11["RD-11 Chuyến đang đi"] --> a66["RD-66 Hôm nay trên đường"]
  a66 -->|"Chưa cho vị trí"| b66["RD-66b"]
  b66 -->|"Bấm bật · R-09.1"| c66["RD-66c Hỏi quyền vị trí"]
  a66 -.->|"Có thể trễ từ 15 phút · R-09.2"| d66["RD-66d Sắp trễ"]
  d66 -->|"Chọn cách chỉnh"| e66["RD-66e Lùi giờ hoặc bỏ qua"]
  a66 -.->|"Mưa từ 60% ở nơi ngoài trời"| f66["RD-66f Cách đổi khi mưa"]
  sched(["Bộ lập lịch, 30 phút trước hoạt động · R-09.3"]) -.-> g05["RD-05g Nhắc trên màn khoá"]
  g05 --> a66
  t11 --> a22["RD-22 Chi tiêu"]
  a22 -->|"Thêm"| f22["RD-22f Biểu mẫu"]
  f22 -->|"Quét hoá đơn"| a54["RD-54"]
  a54 -->|"Đọc được · R-09.4"| d54["RD-54d Điền ô trống, chờ kiểm tra"]
  a54 -->|"Không đọc được số tiền"| e54["RD-54e Tự nhập"]
  a54 -->|"Hết lượt"| h54["RD-54h Ảnh chỉ đính kèm"]
  d54 --> g22["RD-22g Lưu khoản chi"]
  f22 -->|"Tự nhập"| g22
  g22 -.->|"Chạm 80% hoặc 100% ngân sách · R-09.5"| c22["RD-22c, 22d"]
  a22 -->|"Chia tiền · R-09.8"| k22["RD-22k Ai đưa ai"]
  cam["Nút máy ảnh"] --> a50["RD-50 Check-in"]
  a50 -->|"Chụp hoặc chọn ảnh"| g50["RD-50g Chọn nơi"]
  g50 -->|"Ở xa nơi này · R-09.6"| l50["RD-50l Báo, vẫn đăng được"]
  g50 --> k50["RD-50k Viết bài, ai xem được"]
  l50 --> k50
  k50 -->|"Đăng · R-09.7"| o50["RD-50o Vừa đăng xong"]
```

| Mã | Quy tắc | Nguồn |
|---|---|---|
| R-09.1 | Chỉ xin quyền khi người dùng bấm bật. Từ chối thì các phần khác vẫn chạy, dùng chặng trong lịch thay cho vị trí. Không lưu toạ độ | rule 04, journal mục 9, man-66 |
| R-09.2 | Gợi ý trễ giờ, mưa, nơi gần chỉ đổi lịch khi người dùng chọn, hoàn tác được. Trễ thì lùi nơi này, nơi sau chỉ lùi khi bị đè giờ | F-52, man-66 |
| R-09.3 | Nhắc 30 phút trước hoạt động kèm thời gian đi, chỉ khi người dùng bật loại thông báo này | F-53, F-12, man-05 |
| R-09.4 | Quét hoá đơn chỉ điền ô còn trống, không tự lưu. Số người dùng đã gõ thì giữ, chỉ báo số trên hoá đơn khác | F-57, man-54 |
| R-09.5 | Cảnh báo ngân sách ở 80% và 100%, không chặn ghi | F-54 |
| R-09.6 | Trong vòng 1 km và đăng trong ngày thì bài được coi là đã xác thực. Ở xa vẫn đăng được, chỉ báo | man-50 |
| R-09.7 | Ảnh bỏ toạ độ GPS, tối đa 10 MB, kiểm nội dung trước khi công khai. Gắn chuyến thì ảnh vào Kỷ niệm, chi phí vào Chi tiêu | F-62, F-87 |
| R-09.8 | Chi tiêu chỉ ghi lại, không chuyển tiền. Phần dư khi chia cộng cho người trả | F-55, man-22 |

---

## UF-10 · Quản lý chuyến, sau chuyến

```mermaid
flowchart TD
  a11["RD-11 Chuyến đi của tôi"] -->|"Tuỳ chọn"| c11["RD-11c"]
  c11 --> d11["RD-11d Quản lý chuyến đi"]
  d11 -->|"Đổi ảnh bìa"| e11["RD-11e"]
  d11 -->|"Ghi chú và việc cần làm"| g11["RD-11g"]
  d11 -->|"Kỷ niệm"| i11["RD-11h, 11i"]
  d11 -->|"Xuất · R-10.1"| a16["RD-16 Xuất lịch trình"]
  a16 -->|"Bảng A4 PDF"| b16["RD-16b, 16c Gửi vào trò chuyện"]
  a16 -->|"Mẫu xin visa · R-10.2"| d16["RD-16d"]
  d16 -->|"Thiếu hộ chiếu"| e16["RD-16e"]
  d16 --> f16["RD-16f Tệp đã tạo"]
  d11 -->|"Nhìn lại · R-10.1"| a15["RD-15 Phim trên bản đồ"]
  a15 -->|"Xuất video · R-10.3"| g15["RD-15g, 15h"]
  d11 -->|"Xoá chuyến · R-10.4"| f11["RD-11f Nói rõ hậu quả"]
```

| Mã | Quy tắc | Nguồn |
|---|---|---|
| R-10.1 | Chuyến chưa có lịch trình thì chưa có gì để xuất hay nhìn lại (RD-15i) | man-11 |
| R-10.2 | Thông tin hộ chiếu không rời máy | F-50 |
| R-10.3 | PDF, Word, video dựng trên máy, không gửi lên máy chủ | journal mục 8 |
| R-10.4 | Chỉ Chủ chuyến xoá chuyến. Chuyến có người đi cùng thì nói rõ cả nhóm mất chuyến | F-41, FL mục 1 |

---

## UF-11 · Khám phá

```mermaid
flowchart TD
  a60["RD-60 Khám phá"] -->|"Tìm"| a04["RD-04 Tìm"]
  a60 -->|"Bản đồ"| a02["RD-02 Bản đồ khám phá"]
  a60 -->|"Dịch bài · R-11.6"| h60["RD-60h Bài đã dịch, xem lại bản gốc"]
  a02 -->|"Gần bạn, chưa có quyền · R-09.1"| k02["RD-02k"]
  a02 -->|"Thành phố chưa có dữ liệu · R-11.1"| l02["RD-02l Chưa hỗ trợ"]
  a04 -->|"Không thấy"| h04["RD-04h"]
  a04 --> a06["RD-06 Chi tiết địa điểm"]
  a02 --> a06
  a06 -->|"Lưu kèm ghi chú"| h06["RD-06h"]
  a06 -->|"Thêm vào chuyến"| i06["RD-06i Chọn chuyến, rồi ngày và giờ"]
  i06 --> s63["RD-63 Lịch đã lưu, cảnh báo nếu trùng · R-05.2"]
  a06 -->|"Chấm sao"| k06["RD-06k"]
  a06 -->|"Báo đóng cửa, đề xuất sửa · R-11.2"| m06["RD-06m, 06n"]
  m06 -.-> ad05["AD-05 sang UF-14"]
  a04 -->|"Sự kiện"| a25["RD-25"]
  a25 -->|"Thêm vào chuyến trùng ngày · R-11.3"| e25["RD-25e, 25f"]
  a02 -->|"Tour"| a19["RD-19"]
  a19 -->|"Đọc tiếp · R-11.4"| c19["RD-19c Trang nhà cung cấp"]
  a19 -->|"Thêm vào lịch"| d19["RD-19d"]
  contrib["Cài đặt hoặc RD-06"] --> a42["RD-42 Đóng góp địa điểm"]
  a42 -->|"Link Google Maps hoặc ghim"| b42["RD-42b"]
  b42 -->|"Đã có trong app · R-11.5"| e42["RD-42e"]
  b42 -->|"Gửi"| j42["RD-42j Chờ xác minh"]
  j42 -.-> ad05
```

| Mã | Quy tắc | Nguồn |
|---|---|---|
| R-11.1 | Điểm đến là mọi nơi ở Việt Nam, dữ liệu nạp dần. Nơi chưa có dữ liệu hiện "chưa hỗ trợ" | FL Config digest, F-88 |
| R-11.2 | Báo đóng cửa và đề xuất sửa vào hàng chờ AD-05. Người gửi thấy kết quả ở Đóng góp của tôi | F-75, journal mục 19 |
| R-11.3 | Thêm sự kiện vào chuyến chỉ hiện các chuyến trùng ngày. Sự kiện chưa rõ ngày, giờ, phí thì hiện "chưa xác định" | F-67, journal mục 21 |
| R-11.4 | App không bán tour hay vé. Không có link nhà cung cấp thì không có nút mở trang | F-36, journal mục 20 |
| R-11.5 | Nơi đã có trong app thì không gửi trùng, mở nơi có sẵn | RD-42e |
| R-11.6 | Công tắc "Tự động dịch bài viết" ở Cài đặt, từng bài có nút "Dịch sang tiếng Việt" (RD-60h), xem lại được bản gốc. Chỉ dịch sang tiếng Việt, dịch máy qua Backend, không tính vào hạn mức AI | F-78, PRD OQ-25 |

---

## UF-12 · Cộng đồng

```mermaid
flowchart TD
  a60["RD-60 Bảng tin"] -->|"Bình luận"| a09["RD-09"]
  a09 -->|"Bài đầy đủ"| d09["RD-09d"]
  d09 -->|"Gửi cho bạn bè hoặc nhóm"| f09["RD-09f"]
  d09 -->|"Thêm nơi vào chuyến"| g09["RD-09g"]
  a09 -->|"Chạm tên người"| a08["RD-08 Trang người khác"]
  a08 -->|"Theo dõi"| follow["Theo dõi, bỏ theo dõi"]
  a08 -->|"Mời vào chuyến"| h08["RD-08h sang UF-07"]
  a08 -->|"Chặn · R-12.1"| i08["RD-08i, 08k"]
  any["Bài, bình luận, tin nhắn, người"] -->|"Báo cáo · R-12.2"| m03["SCR-EU-M03"]
  m03 -.-> ad02["AD-02 sang UF-14"]
  a60 -->|"Ẩn bài, ẩn mọi bài của một người"| g60["RD-60g"]
  chat["Thanh dưới: Cộng đồng"] --> a03["RD-03 Trò chuyện · R-12.5"]
  a03 -->|"Nhóm chat của chuyến"| b03["RD-03b"]
  b03 -->|"Gọi @La Cà · R-12.3"| c03["RD-03c, 03d"]
  a03 -->|"Nhắn riêng"| l03["RD-03l"]
  me["Thanh dưới: Tài khoản"] --> a36["RD-36 Trang cá nhân"]
  a36 -->|"Sửa hồ sơ · R-12.4"| f36["RD-36f"]
  f36 -->|"Tên người dùng đã có"| g36["RD-36g"]
```

| Mã | Quy tắc | Nguồn |
|---|---|---|
| R-12.1 | Chặn thì hai người không thấy bài, trang và tin nhắn của nhau. Bỏ chặn ở Quyền riêng tư | F-71, RD-47e |
| R-12.2 | Báo cáo vào hàng AD-02. Người bị báo không biết ai báo. Báo cáo tin nhắn thì quản trị chỉ thấy đúng tin đó | journal mục 16, 17 |
| R-12.3 | Gọi La Cà trong nhóm dùng lượt trợ lý của người gọi | R-00.3, Sang duyệt 15/12 |
| R-12.4 | Tên người dùng duy nhất. Hồ sơ mặc định riêng tư | F-68, journal mục 9 |
| R-12.5 | Chat và thay đổi chuyến chung đồng bộ tức thì qua WebSocket. Rớt kết nối thì tải lại theo con trỏ `since` | F-89, journal mục 8 |

---

## UF-13 · Cài đặt, quyền riêng tư, đăng xuất, xoá tài khoản

```mermaid
flowchart TD
  a39["RD-39 Cài đặt"] -->|"Ngôn ngữ, tiền tệ, giao diện tối"| b39["RD-39b, 39c, 39d"]
  a39 -->|"Loại thông báo"| e39["RD-39e"]
  e39 -->|"Bật lần đầu · R-13.1"| f05["RD-05f Hỏi quyền thông báo"]
  a39 -->|"Dùng khi mất mạng"| f39["RD-39f sang UF-00"]
  a39 -->|"Góp ý và báo lỗi · R-13.2"| n39["RD-39n"]
  n39 -.-> ad09["AD-09 sang UF-14"]
  a39 -->|"Quyền riêng tư"| a47["RD-47"]
  a39 -->|"Đăng xuất"| o39["RD-39o"]
  o39 -->|"Còn thay đổi chưa gửi · R-13.3"| warn["Báo trước, chọn gửi hoặc bỏ"]
  o39 -->|"Đồng ý"| p39["RD-39p Đã đăng xuất"]
  a39 -->|"Xoá tài khoản"| a74["RD-74 Dữ liệu nào bị xoá"]
  a74 -->|"Tiếp · R-13.4"| b74["RD-74b Xác nhận lần hai"]
  b74 --> c74(["RD-74c Đang xoá, không đóng được"])
  c74 --> d74["RD-74d Đã xoá, về màn chào · R-13.5"]
  web["Không còn cài app"] --> e74["WB-03, RD-74e Nhập email"]
  e74 -->|"Câu chung cho mọi email · R-13.6"| f74["RD-74f"]
  f74 -.->|"Liên kết trong email"| g74["RD-74g Xác nhận xoá"]
  g74 --> h74["RD-74h Đã xoá"]
```

| Mã | Quy tắc | Nguồn |
|---|---|---|
| R-13.1 | Quyền thông báo chỉ hỏi khi người dùng bấm bật | F-77, man-05 |
| R-13.2 | Góp ý gửi kèm phiên bản app, đời máy, phiên bản Android, màn đang mở; không gửi vị trí. Không có kênh trả lời trong app | journal mục 23, 26 |
| R-13.3 | Còn thay đổi chưa gửi thì báo trước khi đăng xuất, không để mất | F-09, man-39 |
| R-13.4 | Xoá 2 bước, không hỏi mật khẩu, không bắt gõ chữ xác nhận. Nói rõ dữ liệu xoá ngay và trong 30 ngày. Máy chủ xoá xong mới đóng phiên. Email đăng ký lại được thành tài khoản mới. Tin trong nhóm ghi "Người dùng đã xoá" | F-08, man-74, journal mục 9 |
| R-13.5 | Chủ chuyến xoá tài khoản: chuyến chuyển cho Người sửa vào chuyến sớm nhất, không có Người sửa thì xoá chuyến. Câu trên RD-74 sửa theo quy tắc này | journal mục 8, FL mục 1, Sang chốt lại 15/12 |
| R-13.6 | Xoá trên web: mọi email nhận cùng một câu, xác nhận qua liên kết trong email | F-08, man-74 |

---

## UF-14 · Quản trị (web, `admin.html`)

```mermaid
flowchart TD
  a01["AD-01 Email và mật khẩu"] -->|"Đúng · R-14.1"| b01["AD-01b Mã 6 số"]
  b01 --> menu["Menu quản trị"]
  menu --> a02["AD-02 Hàng báo cáo · R-14.2"]
  a02 --> a03["AD-03 Chi tiết báo cáo"]
  a03 -->|"Giữ nguyên, làm ngay"| d03["AD-03d Xử lý xong"]
  a03 -->|"Ẩn nội dung"| b03["AD-03b Xác nhận"]
  a03 -->|"Khoá tài khoản"| c03["AD-03c Xác nhận"]
  b03 --> d03
  c03 -->|"R-14.3"| d03
  d03 -.->|"R-14.4"| notify(["Thông báo người báo và người đăng"])
  c03 -.-> i71["App: RD-71i khi đăng nhập"]
  menu --> a04["AD-04 Tài khoản bị khoá"]
  a04 -->|"Mở khoá · R-14.5"| b04["AD-04b Xác nhận"]
  b04 --> c04["AD-04c, gửi email người dùng"]
  menu --> a05["AD-05 Đóng góp địa điểm"]
  a05 -->|"Nhận, hoặc chưa nhận kèm lý do · R-14.6"| f05["AD-05f"]
  menu --> a06["AD-06 Tour, AD-07 Sự kiện · R-14.7"]
  menu --> a08["AD-08 Hạn mức AI · R-14.8"]
  menu --> a09["AD-09 Góp ý và báo lỗi · R-14.9"]
  menu --> a10["AD-10 Nhật ký thao tác · R-14.10"]
```

| Mã | Quy tắc | Nguồn |
|---|---|---|
| R-14.1 | Quản trị viên bắt buộc nhập mã 6 số khi đăng nhập | journal mục 16 |
| R-14.2 | Nhiều người báo cùng một nội dung thì gộp một dòng. Xếp theo lượt báo giảm dần, bằng nhau thì cái chờ lâu hơn trước | journal mục 16 |
| R-14.3 | Khoá tài khoản: đăng xuất mọi máy, mọi bài, bình luận, lịch trình chia sẻ ẩn với tất cả | journal mục 17 |
| R-14.4 | Xử lý xong thì mọi người báo nhận thông báo kết quả. Nội dung bị ẩn thì người đăng nhận "vi phạm quy tắc cộng đồng", không ghi lý do cụ thể. Mọi việc xử lý hoàn tác được trong 5 giây | journal mục 17 |
| R-14.5 | Mở khoá phải xác nhận, hoàn tác được trong 5 giây. Người dùng nhận email. Nội dung hiện lại, trừ nội dung đã ẩn vì báo cáo | journal mục 18 |
| R-14.6 | Chưa nhận thì chọn lý do có sẵn, người gửi thấy đúng câu đó. Báo đóng cửa gộp theo địa điểm. Gần nơi có sẵn và tên giống thì gắn nhãn "Có thể trùng" | journal mục 19 |
| R-14.7 | Tour bắt buộc tên, điểm đến, nhà cung cấp, ít nhất một ảnh. Sự kiện có 5 kiểu lịch, kể cả âm lịch. Lưu xong hiện ngay trong app. Không xoá, chỉ ẩn, người đã thêm vào lịch vẫn giữ. Đổi ngày giờ sự kiện thì báo người đã tham gia | journal mục 20, 21 |
| R-14.8 | Ba loại hạn mức chung cho mọi người, nhập từ 1 tới 100, áp dụng ngay, hoàn tác trong 5 giây | journal mục 22 |
| R-14.9 | Đánh dấu đã xử lý hoặc mở lại không cần xác nhận, hoàn tác trong 5 giây. Người gửi không nhận thông báo | journal mục 23 |
| R-14.10 | Nhật ký ghi mọi thao tác ở AD-01 tới AD-09, chỉ để xem. Hoàn tác vẫn ghi, dòng gốc gắn "Đã hoàn tác". Đổi giá trị ghi trước và sau | journal mục 24 |

---

## Truy vết F → UF

| Mã F | UF | Mã F | UF | Mã F | UF |
|---|---|---|---|---|---|
| F-01, F-02 | UF-01 | F-30 → F-35 | UF-05 | F-62 | UF-09 |
| F-03, F-04 | UF-02 | F-36 | UF-05, UF-11 | F-63 | UF-12 |
| F-05 | UF-00, UF-01 | F-37, F-38 | UF-06 | F-64 | UF-08 |
| F-06 | UF-01 | F-39 | UF-00, UF-03, UF-06 | F-65 → F-67 | UF-11 |
| F-07 | UF-01, UF-04 | F-40 | UF-03 | F-68 → F-73 | UF-12 |
| F-08 → F-12 | UF-13 | F-41 → F-44 | UF-10 | F-74, F-75 | UF-11 |
| F-13 | UF-00, UF-13 | F-45 → F-47 | UF-07 | F-76 | UF-03, UF-07 |
| F-14 | Won't, không có luồng | F-48 | UF-08 | F-77 | UF-13 |
| F-15 | UF-13, UF-14 | F-49 → F-51 | UF-10 | F-78 | UF-11 |
| F-16, F-19 → F-22 | UF-03 | F-52 → F-57 | UF-09 | F-79 | Won't, không có luồng |
| F-17, F-18, F-23 | UF-04 | F-58 → F-61 | UF-11 | F-80 → F-86 | UF-14 |
| F-24 → F-29 | UF-05 | | | F-87 → F-90 | Không có màn; quy tắc ở R-09.7, R-11.1, R-12.5, R-09.3 |

## Còn mở

| # | Việc | Đề xuất | Chặn gì |
|---|---|---|---|
| 1 | ✅ Sửa câu trên RD-74 theo R-13.5: mục "Chuyển cho người đi cùng" trong app, cảnh báo chung trên web (Sang duyệt 15/12) | Design | — |
| 2 | `SCR-EU-S01` màn khởi động và `S04` bắt buộc cập nhật bản mới chưa vẽ | Không vẽ, ghi ở PRD là màn hệ thống | Không chặn |
| 3 | ✅ Link chia sẻ cần App Links, lệch rule 02 | Sang chốt 15/12 (PRD OQ-23): trang web chờ có nút Mở app, không App Links | — |

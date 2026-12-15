# Userflow theo bộ prototype RD

> Đã thay bằng [rd-spec/USERFLOW.md](rd-spec/USERFLOW.md) (luồng nghiệp vụ có quy tắc trên cạnh, theo FL v1.3, Sang duyệt 15/12/2026). Tệp này giữ lại để tra mọi cạnh điều hướng của bản 350 khung; nhãn giai đoạn ở đây không còn dùng.

Sinh từ điều hướng trong `spikes/design/man-*.js`: 41 màn, 350 khung, 575 cạnh. Chi tiết từng màn ở [TINH-NANG.md](TINH-NANG.md).

Cách đọc: ô là màn hoặc khung. Mã `RD-XX` là màn, chữ cái sau mã là khung con (bước, tấm dưới, trạng thái). Mũi tên là thao tác người dùng. Ô viền đứt là màn khác mà khung dẫn ra hoặc dẫn vào.

## Mục lục

1. [Luồng chính: kể một câu tới lịch từng ngày](#1-luồng-chính-kể-một-câu-tới-lịch-từng-ngày)
2. [Bản đồ tổng theo nhóm](#2-bản-đồ-tổng-theo-nhóm)
3. [Từng nhóm](#3-từng-nhóm)
4. [Từng màn theo khung](#4-từng-màn-theo-khung)

## 1. Luồng chính: kể một câu tới lịch từng ngày

Hướng dẫn lần đầu → đăng nhập → Trang chủ kể một câu → AI lên lịch → so 3 phương án → lịch từng ngày → chi phí, tối ưu → chuyến đi của tôi. 40 thao tác giữa 10 màn.

```mermaid
flowchart TD
  subgraph S70["RD-70 Hướng dẫn lần đầu"]
    R70["RD-70<br/>Tạo chuyến đi"]
    R70b["RD-70b<br/>Ba phương án"]
    R70c["RD-70c<br/>Thông tin thiếu"]
  end
  subgraph S71["RD-71 Đăng ký, đăng nhập"]
    R71["RD-71<br/>Màn chào"]
    R71d["RD-71d<br/>Đăng nhập"]
    R71f["RD-71f<br/>Phiên đăng nhập hết hạn"]
    R71g["RD-71g<br/>Chọn tài khoản Google"]
    R71h["RD-71h<br/>Hoàn tất đăng ký bằng Google"]
  end
  subgraph S01["RD-01 Trang chủ"]
    R01["RD-01<br/>Đã có chuyến đi"]
    R01s["RD-01s<br/>Người mới, chưa có chuyến"]
  end
  subgraph S31["RD-31 Thông tin chuyến"]
    R31n["RD-31n<br/>Tạo chuyến: kể hoặc tự điền"]
    R31m["RD-31m<br/>Hỏi số người trước khi lên lịch"]
    R31["RD-31<br/>Nhiều điểm đến, đã điền đủ"]
    R31k["RD-31k<br/>Lịch trình chưa khớp"]
    R31l["RD-31l<br/>Đổi khi còn phương án chờ chọn"]
    R31b["RD-31b<br/>Chuyến mới, chưa điền"]
    R31i["RD-31i<br/>Sửa chuyến đã có lịch trình"]
  end
  subgraph S61["RD-61 AI đang lên lịch trình"]
    R61["RD-61<br/>Đang lên lịch"]
    R61c["RD-61c<br/>Vừa xong, tự mở màn chọn phương án"]
  end
  subgraph S62["RD-62 So sánh 3 phương án"]
    R62["RD-62<br/>Chạm để mở từng phương án"]
    R62b["RD-62b<br/>Hỏi lại trước khi chọn"]
    R62d["RD-62d<br/>Lên lịch lại"]
  end
  subgraph S63["RD-63 Lịch từng ngày, tùy chỉnh"]
    R63["RD-63<br/>Lịch trình của chuyến đi"]
    R63e["RD-63e<br/>Xem và chỉnh trước khi chọn"]
    R63d["RD-63d<br/>Lên lịch lại, giữ nơi đã cố định"]
  end
  subgraph S64["RD-64 Chi phí ước tính"]
    R64["RD-64<br/>Chưa đặt ngân sách"]
    R64c["RD-64c<br/>Vượt ngân sách"]
  end
  subgraph S65["RD-65 Tối ưu lịch trình"]
    R65["RD-65<br/>Chọn mục tiêu"]
    R65h["RD-65h<br/>Đã áp dụng"]
  end
  subgraph S11["RD-11 Chuyến đi của tôi"]
    R11["RD-11<br/>Đang đi, sắp đi, đã đi"]
    R11d["RD-11d<br/>Quản lý chuyến đi"]
    R11i["RD-11i<br/>Kỷ niệm"]
    R11g["RD-11g<br/>Ghi chú và việc cần làm"]
    R11b["RD-11b<br/>Chưa có chuyến nào"]
  end
  R70 -->|"Bỏ qua"| R71
  R70b -->|"Bỏ qua"| R71
  R70c -->|"Bắt đầu"| R71
  R71d -->|"Đăng nhập đúng"| R01
  R71f -->|"Đăng nhập lại, về màn cũ"| R11
  R71g -->|"Tài khoản Google đã có"| R01
  R71h -->|"Tạo tài khoản"| R01
  R01 -->|"Lên lịch với AI"| R61
  R01s -->|"Lên lịch với AI"| R61
  R01 -->|"Chạm chuyến có lịch trình"| R63
  R01 -->|"Chạm chuyến chờ chọn phương án"| R62
  R01 -->|"Xem tất cả chuyến"| R11
  R61c -->|"Tự mở màn chọn phương án"| R62
  R62 -->|"Xem lịch từng ngày"| R63e
  R62 -->|"Đóng, về Trang chủ"| R01
  R62b -->|"Xác nhận chọn"| R63
  R62d -->|"Lên lịch lại"| R61
  R63e -->|"Chọn phương án này"| R62b
  R63d -->|"Lên lịch lại, giữ nơi cố định"| R61
  R63 -->|"Menu, chi phí ước tính"| R64
  R63 -->|"Menu, quản lý chuyến đi"| R11d
  R63 -->|"Tab Kỷ niệm"| R11i
  R63 -->|"Tab Ghi chú"| R11g
  R63 -->|"Tối ưu lịch trình"| R65
  R64c -->|"Nhờ AI tiết kiệm hơn"| R65
  R65h -->|"Xem lịch, có hoàn tác"| R63
  R31n -->|"Kể cho AI"| R01
  R31m -->|"Lưu hoặc bỏ qua, lên lịch"| R61
  R31 -->|"Lên lịch với AI"| R61
  R31 -->|"Lưu để lên lịch sau"| R11
  R31k -->|"Lên lịch lại"| R63d
  R31l -->|"Đổi và bỏ phương án chờ"| R11
  R11 -->|"Chạm chuyến có lịch trình"| R63
  R11 -->|"Chạm chuyến AI đang lên lịch"| R61
  R11 -->|"Chạm chuyến chờ chọn phương án"| R62
  R11 -->|"Chạm chuyến chưa có lịch trình"| R31
  R11 -->|"Nút cộng"| R31n
  R11b -->|"Lên lịch với AI"| R01
  R11b -->|"Tự điền thông tin"| R31b
  R11d -->|"Điểm đến và ngày đi"| R31i
```

## 2. Bản đồ tổng theo nhóm

4 nhóm theo [DANH-MUC.md](DANH-MUC.md). Mỗi mũi tên là có ít nhất một thao tác dẫn từ màn này sang màn kia (155 cặp). Thanh dưới mở năm màn gốc.

```mermaid
flowchart LR
  NAV[["Thanh dưới"]]
  subgraph G0["Lên lịch bằng AI"]
    R01["RD-01<br/>Trang chủ"]
    R31["RD-31<br/>Thông tin chuyến"]
    R61["RD-61<br/>AI đang lên lịch trình"]
    R62["RD-62<br/>So sánh 3 phương án"]
    R63["RD-63<br/>Lịch từng ngày, tùy chỉnh"]
    R64["RD-64<br/>Chi phí ước tính"]
    R65["RD-65<br/>Tối ưu lịch trình"]
    R28["RD-28<br/>Trợ lý AI"]
  end
  subgraph G1["Chuyến đi"]
    R11["RD-11<br/>Chuyến đi của tôi"]
    R57["RD-57<br/>Chi tiết hoạt động"]
    R58["RD-58<br/>Di chuyển giữa hai nơi"]
    R18["RD-18<br/>Thêm vào lịch"]
    R19["RD-19<br/>Tour"]
    R56["RD-56<br/>Bản đồ chuyến đi"]
    R66["RD-66<br/>Hôm nay trên đường đi"]
    R13["RD-13<br/>Đi cùng nhau"]
    R22["RD-22<br/>Chi tiêu"]
    R54["RD-54<br/>Quét hoá đơn"]
    R14["RD-14<br/>Chia sẻ chuyến đi"]
    R16["RD-16<br/>Xuất lịch trình"]
    R15["RD-15<br/>Nhìn lại chuyến đi"]
  end
  subgraph G2["Khám phá và cộng đồng"]
    R60["RD-60<br/>Khám phá"]
    R04["RD-04<br/>Tìm"]
    R02["RD-02<br/>Bản đồ khám phá"]
    R06["RD-06<br/>Chi tiết địa điểm"]
    R25["RD-25<br/>Sự kiện"]
    R09["RD-09<br/>Bài đăng và bình luận"]
    R10["RD-10<br/>Chuyến được chia sẻ"]
    R50["RD-50<br/>Check-in"]
    R08["RD-08<br/>Trang người khác"]
    R03["RD-03<br/>Trò chuyện"]
    R42["RD-42<br/>Đóng góp địa điểm"]
  end
  subgraph G3["Tài khoản"]
    R70["RD-70<br/>Hướng dẫn lần đầu"]
    R71["RD-71<br/>Đăng ký, đăng nhập"]
    R72["RD-72<br/>Xác minh email, đặt lại mật khẩu"]
    R36["RD-36<br/>Trang cá nhân"]
    R73["RD-73<br/>Hồ sơ du lịch"]
    R05["RD-05<br/>Thông báo"]
    R39["RD-39<br/>Cài đặt"]
    R47["RD-47<br/>Quyền riêng tư"]
    R74["RD-74<br/>Xoá tài khoản"]
  end
  NAV --> R01
  NAV --> R60
  NAV --> R50
  NAV --> R03
  NAV --> R36
  R70 --> R71
  R70 --> R39
  R71 --> R47
  R71 --> R72
  R71 --> R01
  R71 --> R11
  R72 --> R11
  R72 --> R71
  R01 --> R61
  R01 --> R28
  R01 --> R05
  R01 --> R36
  R01 --> R63
  R01 --> R62
  R01 --> R11
  R01 --> R10
  R61 --> R62
  R62 --> R63
  R62 --> R01
  R62 --> R61
  R63 --> R62
  R63 --> R57
  R63 --> R61
  R63 --> R58
  R63 --> R18
  R63 --> R22
  R63 --> R54
  R63 --> R64
  R63 --> R14
  R63 --> R13
  R63 --> R11
  R63 --> R56
  R63 --> R66
  R63 --> R65
  R63 --> R28
  R57 --> R63
  R57 --> R50
  R18 --> R63
  R18 --> R19
  R19 --> R18
  R56 --> R58
  R56 --> R57
  R64 --> R65
  R65 --> R63
  R28 --> R61
  R28 --> R63
  R28 --> R47
  R31 --> R01
  R31 --> R61
  R31 --> R11
  R31 --> R63
  R11 --> R63
  R11 --> R61
  R11 --> R62
  R11 --> R31
  R11 --> R22
  R11 --> R01
  R11 --> R03
  R11 --> R14
  R11 --> R15
  R11 --> R16
  R11 --> R13
  R13 --> R03
  R13 --> R63
  R13 --> R11
  R14 --> R10
  R14 --> R62
  R15 --> R63
  R16 --> R03
  R22 --> R54
  R54 --> R22
  R66 --> R06
  R66 --> R63
  R60 --> R02
  R60 --> R04
  R60 --> R09
  R60 --> R08
  R04 --> R06
  R04 --> R09
  R04 --> R19
  R04 --> R08
  R04 --> R10
  R02 --> R01
  R02 --> R06
  R02 --> R04
  R02 --> R09
  R02 --> R25
  R02 --> R19
  R02 --> R10
  R25 --> R09
  R25 --> R06
  R25 --> R50
  R25 --> R08
  R06 --> R63
  R06 --> R09
  R06 --> R10
  R06 --> R50
  R06 --> R42
  R09 --> R06
  R09 --> R08
  R09 --> R03
  R09 --> R63
  R10 --> R56
  R10 --> R63
  R10 --> R61
  R61 --> R10
  R10 --> R62
  R10 --> R14
  R08 --> R03
  R08 --> R63
  R08 --> R09
  R08 --> R10
  R03 --> R28
  R03 --> R63
  R03 --> R13
  R03 --> R09
  R03 --> R01
  R03 --> R04
  R05 --> R13
  R05 --> R57
  R05 --> R62
  R05 --> R03
  R05 --> R08
  R05 --> R66
  R50 --> R09
  R36 --> R14
  R36 --> R63
  R36 --> R09
  R36 --> R08
  R36 --> R06
  R36 --> R10
  R36 --> R25
  R36 --> R22
  R36 --> R39
  R36 --> R60
  R39 --> R73
  R39 --> R05
  R39 --> R42
  R39 --> R70
  R39 --> R47
  R39 --> R74
  R39 --> R71
  R39 --> R72
  R47 --> R74
  R47 --> R39
  R73 --> R39
  R73 --> R31
  R74 --> R71
  R74 --> R39
  R42 --> R06
```

## 3. Từng nhóm

Màn trong nhóm và thao tác giữa chúng; màn ở nhóm khác gom thành một ô viền đứt.

### 3.1 Lên lịch bằng AI

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R01["RD-01<br/>Trang chủ"]
  R31["RD-31<br/>Thông tin chuyến"]
  R61["RD-61<br/>AI đang lên lịch trình"]
  R62["RD-62<br/>So sánh 3 phương án"]
  R63["RD-63<br/>Lịch từng ngày, tùy chỉnh"]
  R64["RD-64<br/>Chi phí ước tính"]
  R65["RD-65<br/>Tối ưu lịch trình"]
  R28["RD-28<br/>Trợ lý AI"]
  R01 -->|"Lên lịch với AI"| R61
  R01 -->|"Hỏi La Cà"| R28
  R01 -->|"Chạm chuyến có lịch trình"| R63
  R01 -->|"Chạm chuyến chờ chọn phương án"| R62
  R61 -->|"Tự mở màn chọn phương án"| R62
  R62 -->|"Xem lịch từng ngày"| R63
  R62 -->|"Đóng, về Trang chủ"| R01
  R62 -->|"Lên lịch lại"| R61
  R63 -->|"Chọn phương án này"| R62
  R63 -->|"Lên lịch lại, giữ nơi cố định"| R61
  R63 -->|"Menu, chi phí ước tính"| R64
  R63 -->|"Tối ưu lịch trình"| R65
  R63 -->|"Hỏi La Cà về chuyến"| R28
  R64 -->|"Nhờ AI tiết kiệm hơn"| R65
  R65 -->|"Xem lịch, có hoàn tác"| R63
  R28 -->|"Lên lịch với nơi này"| R61
  R28 -->|"Xem lịch đã đổi"| R63
  R31 -->|"Kể cho AI"| R01
  R31 -->|"Lưu hoặc bỏ qua, lên lịch"| R61
  R31 -->|"Lên lịch lại"| R63
  R01 -.-> X3
  R01 -.-> X1
  R01 -.-> X2
  R63 -.-> X1
  R28 -.-> X3
  R31 -.-> X1
  R61 -.-> X2
  X3["Nhóm Tài khoản"]:::ngoai
  X1["Nhóm Chuyến đi"]:::ngoai
  X2["Nhóm Khám phá và cộng đồng"]:::ngoai
```

### 3.2 Chuyến đi

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R11["RD-11<br/>Chuyến đi của tôi"]
  R57["RD-57<br/>Chi tiết hoạt động"]
  R58["RD-58<br/>Di chuyển giữa hai nơi"]
  R18["RD-18<br/>Thêm vào lịch"]
  R19["RD-19<br/>Tour"]
  R56["RD-56<br/>Bản đồ chuyến đi"]
  R66["RD-66<br/>Hôm nay trên đường đi"]
  R13["RD-13<br/>Đi cùng nhau"]
  R22["RD-22<br/>Chi tiêu"]
  R54["RD-54<br/>Quét hoá đơn"]
  R14["RD-14<br/>Chia sẻ chuyến đi"]
  R16["RD-16<br/>Xuất lịch trình"]
  R15["RD-15<br/>Nhìn lại chuyến đi"]
  R18 -->|"Chạm một tour"| R19
  R19 -->|"Quay lại tấm Thêm vào lịch"| R18
  R56 -->|"Chạm một chặng"| R58
  R56 -->|"Chạm thẻ nơi"| R57
  R11 -->|"Ví"| R22
  R11 -->|"Chia sẻ chuyến đi"| R14
  R11 -->|"Nhìn lại chuyến đi"| R15
  R11 -->|"Xuất lịch trình"| R16
  R11 -->|"Tab Thành viên"| R13
  R13 -->|"Chờ ở danh sách chuyến"| R11
  R22 -->|"Quét hoá đơn"| R54
  R54 -->|"Lưu khoản chi"| R22
  R57 -.-> X0
  R57 -.-> X2
  R18 -.-> X0
  R11 -.-> X0
  R11 -.-> X2
  R13 -.-> X2
  R13 -.-> X0
  R14 -.-> X2
  R14 -.-> X0
  R15 -.-> X0
  R16 -.-> X2
  R66 -.-> X2
  R66 -.-> X0
  X0["Nhóm Lên lịch bằng AI"]:::ngoai
  X2["Nhóm Khám phá và cộng đồng"]:::ngoai
```

### 3.3 Khám phá và cộng đồng

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R60["RD-60<br/>Khám phá"]
  R04["RD-04<br/>Tìm"]
  R02["RD-02<br/>Bản đồ khám phá"]
  R06["RD-06<br/>Chi tiết địa điểm"]
  R25["RD-25<br/>Sự kiện"]
  R09["RD-09<br/>Bài đăng và bình luận"]
  R10["RD-10<br/>Chuyến được chia sẻ"]
  R50["RD-50<br/>Check-in"]
  R08["RD-08<br/>Trang người khác"]
  R03["RD-03<br/>Trò chuyện"]
  R42["RD-42<br/>Đóng góp địa điểm"]
  R60 -->|"Nút Bản đồ"| R02
  R60 -->|"Nút Tìm"| R04
  R60 -->|"Bình luận trên bảng tin"| R09
  R60 -->|"Chạm người đăng"| R08
  R04 -->|"Chạm địa điểm"| R06
  R04 -->|"Chạm bài check-in"| R09
  R04 -->|"Chạm một người"| R08
  R04 -->|"Chạm một lịch"| R10
  R02 -->|"Chạm ghim hoặc thẻ nơi"| R06
  R02 -->|"Tìm bạn"| R04
  R02 -->|"Chạm bài bạn bè"| R09
  R02 -->|"Danh sách sự kiện"| R25
  R02 -->|"Chạm lịch trình"| R10
  R25 -->|"Gửi cho bạn bè"| R09
  R25 -->|"Chạm nơi tổ chức"| R06
  R25 -->|"Check-in ở đây"| R50
  R25 -->|"Chạm một người"| R08
  R06 -->|"Chạm một bài"| R09
  R06 -->|"Chạm một lịch"| R10
  R06 -->|"Check-in"| R50
  R06 -->|"Ghi vào đóng góp của tôi"| R42
  R09 -->|"Chạm nơi"| R06
  R09 -->|"Chạm người đăng"| R08
  R09 -->|"Tin hiện trong nhắn riêng"| R03
  R08 -->|"Nhắn tin"| R03
  R08 -->|"Chạm một bài"| R09
  R08 -->|"Chạm một lịch"| R10
  R03 -->|"Chạm bài được gửi"| R09
  R03 -->|"Gợi ý tìm bạn"| R04
  R50 -->|"Xem bài vừa đăng"| R09
  R42 -->|"Mở nơi đã có"| R06
  R04 -.-> X1
  R02 -.-> X0
  R02 -.-> X1
  R06 -.-> X0
  R09 -.-> X0
  R10 -.-> X1
  R10 -.-> X0
  R08 -.-> X0
  R03 -.-> X0
  R03 -.-> X1
  X1["Nhóm Chuyến đi"]:::ngoai
  X0["Nhóm Lên lịch bằng AI"]:::ngoai
```

### 3.4 Tài khoản

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R70["RD-70<br/>Hướng dẫn lần đầu"]
  R71["RD-71<br/>Đăng ký, đăng nhập"]
  R72["RD-72<br/>Xác minh email, đặt lại mật khẩu"]
  R36["RD-36<br/>Trang cá nhân"]
  R73["RD-73<br/>Hồ sơ du lịch"]
  R05["RD-05<br/>Thông báo"]
  R39["RD-39<br/>Cài đặt"]
  R47["RD-47<br/>Quyền riêng tư"]
  R74["RD-74<br/>Xoá tài khoản"]
  R70 -->|"Bỏ qua"| R71
  R70 -->|"Xong, về Cài đặt"| R39
  R71 -->|"Mở chính sách quyền riêng tư"| R47
  R71 -->|"Tạo tài khoản"| R72
  R72 -->|"Về đăng nhập"| R71
  R36 -->|"Cài đặt"| R39
  R39 -->|"Hồ sơ du lịch"| R73
  R39 -->|"Bật khi máy chưa cho phép"| R05
  R39 -->|"Hướng dẫn"| R70
  R39 -->|"Quyền riêng tư"| R47
  R39 -->|"Xoá tài khoản"| R74
  R39 -->|"Về màn chào"| R71
  R39 -->|"Nhắc xác minh email"| R72
  R47 -->|"Xoá tài khoản"| R74
  R47 -->|"Thông báo"| R39
  R73 -->|"Bỏ thay đổi"| R39
  R74 -->|"Về màn chào"| R71
  R74 -->|"Giữ tài khoản"| R39
  R71 -.-> X0
  R71 -.-> X1
  R72 -.-> X1
  R05 -.-> X1
  R05 -.-> X0
  R05 -.-> X2
  R36 -.-> X1
  R36 -.-> X0
  R36 -.-> X2
  R39 -.-> X2
  R73 -.-> X0
  X0["Nhóm Lên lịch bằng AI"]:::ngoai
  X1["Nhóm Chuyến đi"]:::ngoai
  X2["Nhóm Khám phá và cộng đồng"]:::ngoai
```

## 4. Từng màn theo khung

### RD-01 Trang chủ

3 khung · 13 thao tác · 9 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R01["RD-01<br/>Đã có chuyến đi"]
  R01s["RD-01s<br/>Người mới, chưa có chuyến"]
  R01t["RD-01t<br/>Chọn số ngày"]
  NAV_x -.->|"Trang chủ"| R01
  R71_x -.->|"Đăng nhập đúng"| R01
  R62_x -.->|"Đóng, về Trang chủ"| R01
  R31_x -.->|"Kể cho AI"| R01
  R11_x -.->|"Lên lịch với AI"| R01
  R02_x -.->|"Lên lịch với AI, điền sẵn điểm đến"| R01
  R03_x -.->|"Gợi ý lên lịch chuyến đầu"| R01
  R01 -->|"Chọn số ngày"| R01t
  R01t -->|"Chọn chip, đóng sheet"| R01
  R01s -->|"Chạm ý tưởng, điền sẵn"| R01
  R01 -->|"Lên lịch với AI"| R61_x
  R01s -->|"Lên lịch với AI"| R61_x
  R01 -->|"Hỏi La Cà"| R28_x
  R01 -->|"Chuông thông báo"| R05_x
  R01 -->|"Chạm ảnh đại diện"| R36_x
  R01 -->|"Chạm chuyến có lịch trình"| R63_x
  R01 -->|"Chạm chuyến chờ chọn phương án"| R62_x
  R01 -->|"Xem tất cả chuyến"| R11_x
  R01 -->|"Chạm lịch của mọi người"| R10_x
  R01 -->|"Dùng lịch này"| R10_x
  NAV_x["Thanh dưới"]:::ngoai
  R71_x["RD-71<br/>Đăng ký, đăng nhập"]:::ngoai
  R62_x["RD-62<br/>So sánh 3 phương án"]:::ngoai
  R31_x["RD-31<br/>Thông tin chuyến"]:::ngoai
  R11_x["RD-11<br/>Chuyến đi của tôi"]:::ngoai
  R02_x["RD-02<br/>Bản đồ khám phá"]:::ngoai
  R03_x["RD-03<br/>Trò chuyện"]:::ngoai
  R61_x["RD-61<br/>AI đang lên lịch trình"]:::ngoai
  R28_x["RD-28<br/>Trợ lý AI"]:::ngoai
  R05_x["RD-05<br/>Thông báo"]:::ngoai
  R36_x["RD-36<br/>Trang cá nhân"]:::ngoai
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R10_x["RD-10<br/>Chuyến được chia sẻ"]:::ngoai
```

### RD-31 Thông tin chuyến

13 khung · 23 thao tác · 5 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R31["RD-31<br/>Nhiều điểm đến, đã điền đủ"]
  R31b["RD-31b<br/>Chuyến mới, chưa điền"]
  R31c["RD-31c<br/>Chọn điểm đến"]
  R31d["RD-31d<br/>Chọn ngày đi và về"]
  R31e["RD-31e<br/>Ngân sách"]
  R31f["RD-31f<br/>Thứ tự hiện tại"]
  R31g["RD-31g<br/>Thứ tự AI đề xuất"]
  R31h["RD-31h<br/>Phương tiện"]
  R31i["RD-31i<br/>Sửa chuyến đã có lịch trình"]
  R31k["RD-31k<br/>Lịch trình chưa khớp"]
  R31l["RD-31l<br/>Đổi khi còn phương án chờ chọn"]
  R31m["RD-31m<br/>Hỏi số người trước khi lên lịch"]
  R31n["RD-31n<br/>Tạo chuyến: kể hoặc tự điền"]
  R11_x -.->|"Chạm chuyến chưa có lịch trình"| R31
  R11_x -.->|"Nút cộng"| R31n
  R11_x -.->|"Tự điền thông tin"| R31b
  R11_x -.->|"Điểm đến và ngày đi"| R31i
  R73_x -.->|"Chuyến mới dùng hồ sơ"| R31
  R31n -->|"Kể cho AI"| R01_x
  R31n -->|"Tự điền"| R31b
  R31b -->|"Chọn điểm đến"| R31c
  R31 -->|"Chọn điểm đến"| R31c
  R31c -->|"Xong"| R31
  R31c -->|"Xem thứ tự"| R31f
  R31 -->|"Thứ tự điểm đến"| R31f
  R31f -->|"Chọn thứ tự AI đề xuất"| R31g
  R31g -->|"Dùng thứ tự này"| R31
  R31 -->|"Chọn ngày đi và về"| R31d
  R31d -->|"Xong"| R31
  R31 -->|"Ngân sách"| R31e
  R31e -->|"Xong"| R31
  R31 -->|"Phương tiện"| R31h
  R31h -->|"Xong"| R31
  R31 -->|"Lên lịch khi chưa có số người"| R31m
  R31m -->|"Lưu hoặc bỏ qua, lên lịch"| R61_x
  R31 -->|"Lên lịch với AI"| R61_x
  R31 -->|"Lưu để lên lịch sau"| R11_x
  R31i -->|"Lưu khi đã có lịch trình"| R31k
  R31k -->|"Lên lịch lại"| R63_x
  R31l -->|"Đổi và bỏ phương án chờ"| R11_x
  R31l -->|"Huỷ"| R31
  R11_x["RD-11<br/>Chuyến đi của tôi"]:::ngoai
  R73_x["RD-73<br/>Hồ sơ du lịch"]:::ngoai
  R01_x["RD-01<br/>Trang chủ"]:::ngoai
  R61_x["RD-61<br/>AI đang lên lịch trình"]:::ngoai
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
```

### RD-61 AI đang lên lịch trình

3 khung · 5 thao tác · 9 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R61["RD-61<br/>Đang lên lịch"]
  R61b["RD-61b<br/>Thu nhỏ về Trang chủ"]
  R61c["RD-61c<br/>Vừa xong, tự mở màn chọn phương án"]
  R01_x -.->|"Lên lịch với AI"| R61
  R62_x -.->|"Lên lịch lại"| R61
  R63_x -.->|"Lên lịch lại, giữ nơi cố định"| R61
  R28_x -.->|"Lên lịch với nơi này"| R61
  R31_x -.->|"Lưu hoặc bỏ qua, lên lịch"| R61
  R11_x -.->|"Chạm chuyến AI đang lên lịch"| R61
  R10_x -.->|"Lên lịch theo điều đã chỉnh"| R61
  R61 -->|"Thu nhỏ về Trang chủ"| R61b
  R61b -->|"Chạm dòng chuyến đang lên lịch"| R61
  R61 -->|"AI xong"| R61c
  R61c -->|"Tự mở màn chọn phương án"| R62_x
  R61 -->|"AI chỉnh xong, có điều không đáp ứng"| R10_x
  R01_x["RD-01<br/>Trang chủ"]:::ngoai
  R62_x["RD-62<br/>So sánh 3 phương án"]:::ngoai
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R28_x["RD-28<br/>Trợ lý AI"]:::ngoai
  R31_x["RD-31<br/>Thông tin chuyến"]:::ngoai
  R11_x["RD-11<br/>Chuyến đi của tôi"]:::ngoai
  R10_x["RD-10<br/>Chuyến được chia sẻ"]:::ngoai
```

### RD-62 So sánh 3 phương án

4 khung · 8 thao tác · 7 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R62["RD-62<br/>Chạm để mở từng phương án"]
  R62b["RD-62b<br/>Hỏi lại trước khi chọn"]
  R62c["RD-62c<br/>Báo phương án không phù hợp"]
  R62d["RD-62d<br/>Lên lịch lại"]
  R01_x -.->|"Chạm chuyến chờ chọn phương án"| R62
  R61_x -.->|"Tự mở màn chọn phương án"| R62
  R63_x -.->|"Chọn phương án này"| R62b
  R11_x -.->|"Chạm chuyến chờ chọn phương án"| R62
  R14_x -.->|"Xem phương án"| R62
  R10_x -.->|"Xem phương án"| R62
  R05_x -.->|"Chạm phương án AI đã xong"| R62
  R62 -->|"Xem lịch từng ngày"| R63_x
  R62 -->|"Chọn phương án"| R62b
  R62 -->|"Báo phương án không phù hợp"| R62c
  R62 -->|"Lên lịch lại"| R62d
  R62 -->|"Đóng, về Trang chủ"| R01_x
  R62b -->|"Xác nhận chọn"| R63_x
  R62c -->|"Gửi báo cáo"| R62
  R62d -->|"Lên lịch lại"| R61_x
  R01_x["RD-01<br/>Trang chủ"]:::ngoai
  R61_x["RD-61<br/>AI đang lên lịch trình"]:::ngoai
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R11_x["RD-11<br/>Chuyến đi của tôi"]:::ngoai
  R14_x["RD-14<br/>Chia sẻ chuyến đi"]:::ngoai
  R10_x["RD-10<br/>Chuyến được chia sẻ"]:::ngoai
  R05_x["RD-05<br/>Thông báo"]:::ngoai
```

### RD-63 Lịch từng ngày, tùy chỉnh

13 khung · 37 thao tác · 24 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R63["RD-63<br/>Lịch trình của chuyến đi"]
  R63b["RD-63b<br/>Sửa một nơi, bị trùng giờ"]
  R63c["RD-63c<br/>Đổi quán ăn"]
  R63d["RD-63d<br/>Lên lịch lại, giữ nơi đã cố định"]
  R63e["RD-63e<br/>Xem và chỉnh trước khi chọn"]
  R63h["RD-63h<br/>Cuộn xuống, bốn tab ở lại trên đầu"]
  R63i["RD-63i<br/>Giữ lâu một nơi"]
  R63k["RD-63k<br/>Đổi phương tiện"]
  R63l["RD-63l<br/>Nút cộng"]
  R63m["RD-63m<br/>Thêm một nơi vào chuyến đi"]
  R63n["RD-63n<br/>Chọn giờ"]
  R63f["RD-63f<br/>Tuỳ chọn của một ngày"]
  R63g["RD-63g<br/>Ngày còn trống"]
  R01_x -.->|"Chạm chuyến có lịch trình"| R63
  R62_x -.->|"Xem lịch từng ngày"| R63e
  R62_x -.->|"Xác nhận chọn"| R63
  R57_x -.->|"Chọn ngày"| R63
  R57_x -.->|"Đổi quán khác"| R63c
  R18_x -.->|"Chọn nơi, chọn ngày giờ"| R63m
  R18_x -.->|"Đổi chỗ ở"| R63
  R65_x -.->|"Xem lịch, có hoàn tác"| R63
  R28_x -.->|"Xem lịch đã đổi"| R63
  R31_x -.->|"Lên lịch lại"| R63d
  R11_x -.->|"Chạm chuyến có lịch trình"| R63
  R13_x -.->|"Xem lịch đã đổi"| R63
  R15_x -.->|"Mở tab Lịch trình"| R63
  R66_x -.->|"Xem cả lịch trình"| R63
  R06_x -.->|"Chọn chuyến, chọn ngày giờ"| R63m
  R09_x -.->|"Nơi vào gợi ý chưa xếp giờ"| R63
  R10_x -.->|"Mở chuyến đã chép"| R63
  R08_x -.->|"Chạm chuyến đi cùng nhau"| R63
  R03_x -.->|"Chạm thẻ nơi"| R63
  R36_x -.->|"Chạm chuyến"| R63
  R63e -->|"Sửa nhanh một nơi"| R63b
  R63b -->|"Lưu, cảnh báo trùng giờ"| R63e
  R63e -->|"Chọn phương án này"| R62_x
  R63 -->|"Chạm một nơi"| R57_x
  R63 -->|"Đổi quán ăn"| R63c
  R63 -->|"Lên lịch lại"| R63d
  R63d -->|"Lên lịch lại, giữ nơi cố định"| R61_x
  R63 -->|"Tuỳ chọn ngày"| R63f
  R63 -->|"Thêm ngày còn trống"| R63g
  R63g -->|"Thêm nơi"| R63l
  R63 -->|"Cuộn xuống"| R63h
  R63 -->|"Giữ lâu một nơi"| R63i
  R63 -->|"Chạm chặng, đổi phương tiện"| R63k
  R63k -->|"Xem chặng"| R58_x
  R63 -->|"Nút cộng"| R63l
  R63l -->|"Địa điểm tham quan"| R18_x
  R63l -->|"Nhà hàng"| R18_x
  R63l -->|"Khách sạn, nơi lưu trú"| R18_x
  R63l -->|"Tìm tour"| R18_x
  R63l -->|"Di chuyển"| R58_x
  R63l -->|"Chi tiêu"| R22_x
  R63l -->|"Quét hoá đơn"| R54_x
  R63 -->|"Thêm một nơi gợi ý"| R63m
  R63m -->|"Chọn giờ"| R63n
  R63n -->|"Xong"| R63m
  R63m -->|"Lưu"| R63
  R63 -->|"Menu, chi phí ước tính"| R64_x
  R63 -->|"Menu, chia sẻ chuyến đi"| R14_x
  R63 -->|"Menu, thành viên"| R13_x
  R63 -->|"Menu, quản lý chuyến đi"| R11_x
  R63 -->|"Tab Chi tiêu"| R22_x
  R63 -->|"Tab Kỷ niệm"| R11_x
  R63 -->|"Tab Ghi chú"| R11_x
  R63 -->|"Mở bản đồ chuyến đi"| R56_x
  R63 -->|"Mở Hôm nay khi đang đi"| R66_x
  R63 -->|"Tối ưu lịch trình"| R65_x
  R63 -->|"Hỏi La Cà về chuyến"| R28_x
  R01_x["RD-01<br/>Trang chủ"]:::ngoai
  R62_x["RD-62<br/>So sánh 3 phương án"]:::ngoai
  R57_x["RD-57<br/>Chi tiết hoạt động"]:::ngoai
  R18_x["RD-18<br/>Thêm vào lịch"]:::ngoai
  R65_x["RD-65<br/>Tối ưu lịch trình"]:::ngoai
  R28_x["RD-28<br/>Trợ lý AI"]:::ngoai
  R31_x["RD-31<br/>Thông tin chuyến"]:::ngoai
  R11_x["RD-11<br/>Chuyến đi của tôi"]:::ngoai
  R13_x["RD-13<br/>Đi cùng nhau"]:::ngoai
  R15_x["RD-15<br/>Nhìn lại chuyến đi"]:::ngoai
  R66_x["RD-66<br/>Hôm nay trên đường đi"]:::ngoai
  R06_x["RD-06<br/>Chi tiết địa điểm"]:::ngoai
  R09_x["RD-09<br/>Bài đăng và bình luận"]:::ngoai
  R10_x["RD-10<br/>Chuyến được chia sẻ"]:::ngoai
  R08_x["RD-08<br/>Trang người khác"]:::ngoai
  R03_x["RD-03<br/>Trò chuyện"]:::ngoai
  R36_x["RD-36<br/>Trang cá nhân"]:::ngoai
  R61_x["RD-61<br/>AI đang lên lịch trình"]:::ngoai
  R58_x["RD-58<br/>Di chuyển giữa hai nơi"]:::ngoai
  R22_x["RD-22<br/>Chi tiêu"]:::ngoai
  R54_x["RD-54<br/>Quét hoá đơn"]:::ngoai
  R64_x["RD-64<br/>Chi phí ước tính"]:::ngoai
  R14_x["RD-14<br/>Chia sẻ chuyến đi"]:::ngoai
  R56_x["RD-56<br/>Bản đồ chuyến đi"]:::ngoai
```

### RD-64 Chi phí ước tính

6 khung · 7 thao tác · 1 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R64["RD-64<br/>Chưa đặt ngân sách"]
  R64b["RD-64b<br/>Trong ngân sách, mở một nhóm"]
  R64c["RD-64c<br/>Vượt ngân sách"]
  R64d["RD-64d<br/>Thiếu số người và giá vé"]
  R64e["RD-64e<br/>Đặt ngân sách"]
  R64f["RD-64f<br/>Nhập số người"]
  R63_x -.->|"Menu, chi phí ước tính"| R64
  R64 -->|"Mở một nhóm"| R64b
  R64 -->|"Đặt ngân sách"| R64e
  R64e -->|"Lưu, trong ngân sách"| R64b
  R64e -->|"Lưu, vượt ngân sách"| R64c
  R64d -->|"Nhập số người"| R64f
  R64f -->|"Lưu số người"| R64
  R64c -->|"Nhờ AI tiết kiệm hơn"| R65_x
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R65_x["RD-65<br/>Tối ưu lịch trình"]:::ngoai
```

### RD-65 Tối ưu lịch trình

8 khung · 12 thao tác · 2 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R65["RD-65<br/>Chọn mục tiêu"]
  R65b["RD-65b<br/>Đang tính"]
  R65c["RD-65c<br/>Gần hơn"]
  R65d["RD-65d<br/>Rẻ hơn"]
  R65e["RD-65e<br/>Bỏ một thay đổi"]
  R65f["RD-65f<br/>Sắp lại điểm dừng"]
  R65g["RD-65g<br/>Không tìm được cách tốt hơn"]
  R65h["RD-65h<br/>Đã áp dụng"]
  R63_x -.->|"Tối ưu lịch trình"| R65
  R64_x -.->|"Nhờ AI tiết kiệm hơn"| R65
  R65 -->|"Chọn mục tiêu"| R65b
  R65b -->|"Gần hơn"| R65c
  R65b -->|"Rẻ hơn"| R65d
  R65b -->|"Sắp lại điểm dừng"| R65f
  R65b -->|"Không tìm được cách tốt hơn"| R65g
  R65c -->|"Bỏ một thay đổi"| R65e
  R65c -->|"Áp dụng"| R65h
  R65d -->|"Áp dụng"| R65h
  R65e -->|"Áp dụng"| R65h
  R65f -->|"Áp dụng"| R65h
  R65g -->|"Đổi mục tiêu"| R65
  R65h -->|"Xem lịch, có hoàn tác"| R63_x
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R64_x["RD-64<br/>Chi phí ước tính"]:::ngoai
```

### RD-28 Trợ lý AI

10 khung · 12 thao tác · 3 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R28["RD-28<br/>Mở từ Trang chủ"]
  R28b["RD-28b<br/>Hỏi nơi nên đi"]
  R28c["RD-28c<br/>Gửi ảnh để hỏi"]
  R28d["RD-28d<br/>Mở từ một chuyến"]
  R28e["RD-28e<br/>Nhờ sửa lịch trình"]
  R28f["RD-28f<br/>Đã đồng ý"]
  R28g["RD-28g<br/>Không làm được, lịch giữ nguyên"]
  R28h["RD-28h<br/>Số lượt và ghi nhớ"]
  R28i["RD-28i<br/>Các cuộc trò chuyện"]
  R28k["RD-28k<br/>Hết lượt"]
  R01_x -.->|"Hỏi La Cà"| R28
  R63_x -.->|"Hỏi La Cà về chuyến"| R28d
  R03_x -.->|"Hỏi La Cà"| R28
  R28 -->|"Hỏi nơi nên đi"| R28b
  R28 -->|"Gửi ảnh để hỏi"| R28c
  R28 -->|"Số lượt và ghi nhớ"| R28h
  R28 -->|"Các cuộc trò chuyện"| R28i
  R28 -->|"Hết lượt"| R28k
  R28b -->|"Lên lịch với nơi này"| R61_x
  R28d -->|"Nhờ sửa lịch trình"| R28e
  R28e -->|"Đồng ý"| R28f
  R28d -->|"Yêu cầu không làm được"| R28g
  R28f -->|"Xem lịch đã đổi"| R63_x
  R28h -->|"Xem điều La Cà nhớ"| R47_x
  R28i -->|"Mở cuộc về một chuyến"| R28d
  R01_x["RD-01<br/>Trang chủ"]:::ngoai
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R03_x["RD-03<br/>Trò chuyện"]:::ngoai
  R61_x["RD-61<br/>AI đang lên lịch trình"]:::ngoai
  R47_x["RD-47<br/>Quyền riêng tư"]:::ngoai
```

### RD-11 Chuyến đi của tôi

10 khung · 28 thao tác · 9 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R11["RD-11<br/>Đang đi, sắp đi, đã đi"]
  R11b["RD-11b<br/>Chưa có chuyến nào"]
  R11c["RD-11c<br/>Tuỳ chọn của một chuyến"]
  R11d["RD-11d<br/>Quản lý chuyến đi"]
  R11e["RD-11e<br/>Đổi ảnh bìa"]
  R11f["RD-11f<br/>Xoá chuyến đi"]
  R11g["RD-11g<br/>Ghi chú và việc cần làm"]
  R11h["RD-11h<br/>Kỷ niệm, chưa có ảnh"]
  R11i["RD-11i<br/>Kỷ niệm"]
  R11k["RD-11k<br/>Một kỷ niệm"]
  R71_x -.->|"Đăng nhập lại, về màn cũ"| R11
  R72_x -.->|"Về ứng dụng"| R11
  R01_x -.->|"Xem tất cả chuyến"| R11
  R63_x -.->|"Menu, quản lý chuyến đi"| R11d
  R63_x -.->|"Tab Kỷ niệm"| R11i
  R63_x -.->|"Tab Ghi chú"| R11g
  R31_x -.->|"Lưu để lên lịch sau"| R11
  R13_x -.->|"Chờ ở danh sách chuyến"| R11
  R11 -->|"Chạm chuyến có lịch trình"| R63_x
  R11 -->|"Chạm chuyến AI đang lên lịch"| R61_x
  R11 -->|"Chạm chuyến chờ chọn phương án"| R62_x
  R11 -->|"Chạm chuyến chưa có lịch trình"| R31_x
  R11 -->|"Nút cộng"| R31_x
  R11 -->|"Ví"| R22_x
  R11 -->|"Tuỳ chọn một chuyến"| R11c
  R11b -->|"Lên lịch với AI"| R01_x
  R11b -->|"Tự điền thông tin"| R31_x
  R11c -->|"Quản lý chuyến đi"| R11d
  R11c -->|"Đổi ảnh bìa"| R11e
  R11c -->|"Xoá chuyến đi"| R11f
  R11d -->|"Trò chuyện"| R03_x
  R11d -->|"Chia sẻ chuyến đi"| R14_x
  R11d -->|"Đổi ảnh bìa"| R11e
  R11d -->|"Điểm đến và ngày đi"| R31_x
  R11d -->|"Nhìn lại chuyến đi"| R15_x
  R11d -->|"Xuất lịch trình"| R16_x
  R11d -->|"Xoá chuyến đi"| R11f
  R11d -->|"Tab Thành viên"| R13_x
  R11d -->|"Tab Bình chọn"| R13_x
  R11d -->|"Tab Hoạt động"| R13_x
  R11e -->|"Chọn ảnh"| R11d
  R11f -->|"Xoá"| R11
  R11h -->|"Chụp hoặc chọn ảnh"| R11k
  R11i -->|"Chạm một kỷ niệm"| R11k
  R11k -->|"Xoá hoặc đóng"| R11i
  R11 -->|"Xin vào chuyến bằng mã"| R13_x
  R71_x["RD-71<br/>Đăng ký, đăng nhập"]:::ngoai
  R72_x["RD-72<br/>Xác minh email, đặt lại mật khẩu"]:::ngoai
  R01_x["RD-01<br/>Trang chủ"]:::ngoai
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R31_x["RD-31<br/>Thông tin chuyến"]:::ngoai
  R13_x["RD-13<br/>Đi cùng nhau"]:::ngoai
  R61_x["RD-61<br/>AI đang lên lịch trình"]:::ngoai
  R62_x["RD-62<br/>So sánh 3 phương án"]:::ngoai
  R22_x["RD-22<br/>Chi tiêu"]:::ngoai
  R03_x["RD-03<br/>Trò chuyện"]:::ngoai
  R14_x["RD-14<br/>Chia sẻ chuyến đi"]:::ngoai
  R15_x["RD-15<br/>Nhìn lại chuyến đi"]:::ngoai
  R16_x["RD-16<br/>Xuất lịch trình"]:::ngoai
```

### RD-57 Chi tiết hoạt động

9 khung · 14 thao tác · 4 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R57["RD-57<br/>Một nơi trong lịch trình"]
  R57b["RD-57b<br/>Trùng giờ, gợi ý giờ khác"]
  R57c["RD-57c<br/>Đã có dự phòng, ngân sách, ghi chú, chi tiêu"]
  R57d["RD-57d<br/>Chọn giờ"]
  R57e["RD-57e<br/>Chuyển sang ngày khác"]
  R57f["RD-57f<br/>Thêm dự phòng"]
  R57g["RD-57g<br/>Tuỳ chọn hoạt động"]
  R57h["RD-57h<br/>Thêm chi tiêu"]
  R57i["RD-57i<br/>Nơi còn thiếu thông tin"]
  R63_x -.->|"Chạm một nơi"| R57
  R56_x -.->|"Chạm thẻ nơi"| R57
  R05_x -.->|"Chạm nhắc 30 phút"| R57
  R57 -->|"Đổi giờ bị trùng"| R57b
  R57 -->|"Chạm giờ"| R57d
  R57d -->|"Xong"| R57
  R57 -->|"Chuyển sang ngày khác"| R57e
  R57e -->|"Chọn ngày"| R63_x
  R57 -->|"Thêm dự phòng"| R57f
  R57f -->|"Chọn nơi dự phòng"| R57c
  R57 -->|"Tuỳ chọn hoạt động"| R57g
  R57g -->|"Đổi quán khác"| R63_x
  R57g -->|"Chuyển vào dự phòng hoặc xoá"| R63_x
  R57c -->|"Thêm chi tiêu"| R57h
  R57h -->|"Lưu khoản chi"| R57c
  R57 -->|"Check-in ở đây"| R50_x
  R57 -->|"Nơi thiếu thông tin"| R57i
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R56_x["RD-56<br/>Bản đồ chuyến đi"]:::ngoai
  R05_x["RD-05<br/>Thông báo"]:::ngoai
  R50_x["RD-50<br/>Check-in"]:::ngoai
```

### RD-58 Di chuyển giữa hai nơi

6 khung · 5 thao tác · 3 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R58["RD-58<br/>Một chặng"]
  R58b["RD-58b<br/>Thêm di chuyển"]
  R58c["RD-58c<br/>Chọn điểm xuất phát"]
  R58d["RD-58d<br/>Đã điền đủ"]
  R58e["RD-58e<br/>Chọn giờ tới và ngày tới"]
  R58f["RD-58f<br/>Nằm trong lịch"]
  R63_x -.->|"Xem chặng"| R58
  R63_x -.->|"Di chuyển"| R58b
  R56_x -.->|"Chạm một chặng"| R58
  R58b -->|"Chọn điểm xuất phát"| R58c
  R58c -->|"Chọn điểm"| R58d
  R58d -->|"Chọn giờ tới và ngày tới"| R58e
  R58e -->|"Lưu"| R58f
  R58f -->|"Chạm để sửa"| R58b
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R56_x["RD-56<br/>Bản đồ chuyến đi"]:::ngoai
```

### RD-18 Thêm vào lịch

8 khung · 12 thao tác · 5 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R18["RD-18<br/>Nơi tham quan"]
  R18b["RD-18b<br/>Quán ăn"]
  R18c["RD-18c<br/>Chỗ ở"]
  R18d["RD-18d<br/>Tour"]
  R18e["RD-18e<br/>Gõ để tìm"]
  R18f["RD-18f<br/>Nơi chưa có thời lượng"]
  R18g["RD-18g<br/>Nhập thủ công"]
  R18h["RD-18h<br/>Ghim vị trí"]
  R63_x -.->|"Địa điểm tham quan"| R18
  R63_x -.->|"Nhà hàng"| R18b
  R63_x -.->|"Khách sạn, nơi lưu trú"| R18c
  R63_x -.->|"Tìm tour"| R18d
  R19_x -.->|"Quay lại tấm Thêm vào lịch"| R18d
  R18 -->|"Thẻ Quán ăn"| R18b
  R18 -->|"Thẻ Chỗ ở"| R18c
  R18 -->|"Thẻ Tour"| R18d
  R18 -->|"Gõ để tìm"| R18e
  R18 -->|"Nơi chưa có thời lượng"| R18f
  R18 -->|"Nhập thủ công"| R18g
  R18 -->|"Ghim vị trí"| R18h
  R18h -->|"Xác nhận vị trí"| R18g
  R18 -->|"Chọn nơi, chọn ngày giờ"| R63_x
  R18e -->|"Chọn kết quả"| R63_x
  R18c -->|"Đổi chỗ ở"| R63_x
  R18d -->|"Chạm một tour"| R19_x
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R19_x["RD-19<br/>Tour"]:::ngoai
```

### RD-19 Tour

5 khung · 5 thao tác · 3 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R19["RD-19<br/>Tour quanh điểm đến"]
  R19b["RD-19b<br/>Một tour"]
  R19c["RD-19c<br/>Đọc tiếp, tới trang nhà cung cấp"]
  R19d["RD-19d<br/>Thêm vào lịch"]
  R19e["RD-19e<br/>Đã có trong lịch"]
  R18_x -.->|"Chạm một tour"| R19b
  R04_x -.->|"Chạm tour"| R19b
  R02_x -.->|"Chạm tour"| R19b
  R19 -->|"Chạm một tour"| R19b
  R19b -->|"Đọc tiếp"| R19c
  R19b -->|"Thêm vào lịch"| R19d
  R19d -->|"Lưu"| R19e
  R19e -->|"Quay lại tấm Thêm vào lịch"| R18_x
  R18_x["RD-18<br/>Thêm vào lịch"]:::ngoai
  R04_x["RD-04<br/>Tìm"]:::ngoai
  R02_x["RD-02<br/>Bản đồ khám phá"]:::ngoai
```

### RD-56 Bản đồ chuyến đi

5 khung · 8 thao tác · 2 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R56["RD-56<br/>Các nơi trong ngày"]
  R56b["RD-56b<br/>Một nơi khác được chọn"]
  R56c["RD-56c<br/>Danh sách chặng"]
  R56d["RD-56d<br/>Cả chuyến"]
  R56e["RD-56e<br/>Có nơi không định vị được"]
  R63_x -.->|"Mở bản đồ chuyến đi"| R56
  R10_x -.->|"Mở bản đồ chuyến"| R56
  R56 -->|"Chọn nơi khác"| R56b
  R56 -->|"Mở danh sách chặng"| R56c
  R56 -->|"Cả chuyến"| R56d
  R56d -->|"Chọn một ngày"| R56
  R56c -->|"Có nơi không định vị được"| R56e
  R56c -->|"Chạm một chặng"| R58_x
  R56 -->|"Chạm thẻ nơi"| R57_x
  R56e -->|"Chạm nơi không định vị được"| R57_x
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R10_x["RD-10<br/>Chuyến được chia sẻ"]:::ngoai
  R58_x["RD-58<br/>Di chuyển giữa hai nơi"]:::ngoai
  R57_x["RD-57<br/>Chi tiết hoạt động"]:::ngoai
```

### RD-66 Hôm nay trên đường đi

7 khung · 13 thao tác · 2 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R66["RD-66<br/>Nơi kế tiếp, thời tiết, gần bạn"]
  R66b["RD-66b<br/>Chưa cho phép vị trí"]
  R66c["RD-66c<br/>Xin quyền vị trí"]
  R66d["RD-66d<br/>Sắp trễ giờ"]
  R66e["RD-66e<br/>Điều chỉnh khi trễ"]
  R66f["RD-66f<br/>Cách đổi khi mưa"]
  R66g["RD-66g<br/>Hôm nay đi xong"]
  R63_x -.->|"Mở Hôm nay khi đang đi"| R66
  R05_x -.->|"Chạm nhắc trên màn khoá"| R66
  R66 -->|"Chưa cho phép vị trí"| R66b
  R66b -->|"Bật vị trí"| R66c
  R66c -->|"Cho phép"| R66
  R66c -->|"Không cho phép"| R66b
  R66 -->|"Sắp trễ giờ"| R66d
  R66d -->|"Điều chỉnh"| R66e
  R66e -->|"Chọn cách điều chỉnh"| R66
  R66 -->|"Mưa từ 60%"| R66f
  R66f -->|"Chọn cách đổi"| R66
  R66 -->|"Đi xong hôm nay"| R66g
  R66 -->|"Chạm nơi gần"| R06_x
  R66 -->|"Xem cả lịch trình"| R63_x
  R66g -->|"Xem ngày mai"| R63_x
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R05_x["RD-05<br/>Thông báo"]:::ngoai
  R06_x["RD-06<br/>Chi tiết địa điểm"]:::ngoai
```

### RD-13 Đi cùng nhau

12 khung · 15 thao tác · 9 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R13["RD-13<br/>Thành viên và lời mời"]
  R13b["RD-13b<br/>Ba cách thêm người"]
  R13c["RD-13c<br/>Mời bằng tên người dùng"]
  R13d["RD-13d<br/>Mời bằng mã"]
  R13e["RD-13e<br/>Bình chọn"]
  R13f["RD-13f<br/>Hoà phiếu"]
  R13g["RD-13g<br/>Đã đóng, đưa vào lịch"]
  R13h["RD-13h<br/>Tạo bình chọn"]
  R13i["RD-13i<br/>Hoạt động, hai người cùng sửa"]
  R13k["RD-13k<br/>Xin vào chuyến bằng mã"]
  R13l["RD-13l<br/>Chờ được đồng ý"]
  R13m["RD-13m<br/>Lịch trình báo hai người cùng sửa"]
  R63_x -.->|"Menu, thành viên"| R13
  R11_x -.->|"Tab Thành viên"| R13
  R11_x -.->|"Tab Bình chọn"| R13e
  R11_x -.->|"Tab Hoạt động"| R13i
  R11_x -.->|"Xin vào chuyến bằng mã"| R13k
  R03_x -.->|"Bình chọn"| R13h
  R03_x -.->|"Xem thành viên"| R13
  R05_x -.->|"Vào thành viên chuyến bạn bè"| R13
  R05_x -.->|"Chạm hai người cùng sửa"| R13i
  R13 -->|"Thêm người"| R13b
  R13b -->|"Mời bằng tên người dùng"| R13c
  R13b -->|"Mời bằng mã"| R13d
  R13c -->|"Mời"| R13
  R13e -->|"Tạo bình chọn"| R13h
  R13h -->|"Gửi cho cả nhóm"| R13e
  R13h -->|"Thẻ bình chọn hiện trong nhóm chat"| R03_x
  R13e -->|"Đóng khi hoà phiếu"| R13f
  R13e -->|"Đóng bình chọn"| R13g
  R13f -->|"Trưởng nhóm chọn"| R13g
  R13g -->|"Xem lịch đã đổi"| R63_x
  R13m -->|"Chạm banner hai người cùng sửa"| R13i
  R13i -->|"Chọn bản giữ lại"| R63_x
  R13k -->|"Gửi yêu cầu"| R13l
  R13l -->|"Chờ ở danh sách chuyến"| R11_x
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R11_x["RD-11<br/>Chuyến đi của tôi"]:::ngoai
  R03_x["RD-03<br/>Trò chuyện"]:::ngoai
  R05_x["RD-05<br/>Thông báo"]:::ngoai
```

### RD-22 Chi tiêu

11 khung · 15 thao tác · 6 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R22["RD-22<br/>Đang đi, hai người cùng chia"]
  R22b["RD-22b<br/>Chưa có chi tiêu, chưa đặt ngân sách"]
  R22c["RD-22c<br/>Đã dùng 80% ngân sách"]
  R22d["RD-22d<br/>Vượt ngân sách"]
  R22e["RD-22e<br/>Xem theo nhóm"]
  R22f["RD-22f<br/>Thêm chi tiêu, còn trống"]
  R22g["RD-22g<br/>Thêm chi tiêu, đã điền"]
  R22h["RD-22h<br/>Chia theo phần"]
  R22i["RD-22i<br/>Chia theo số tiền, chưa đủ"]
  R22k["RD-22k<br/>Chia tiền, ai đưa ai"]
  R22l["RD-22l<br/>Ví, chi tiêu các chuyến"]
  R63_x -.->|"Chi tiêu"| R22f
  R63_x -.->|"Tab Chi tiêu"| R22
  R11_x -.->|"Ví"| R22l
  R54_x -.->|"Lưu khoản chi"| R22
  R54_x -.->|"Tự nhập số"| R22g
  R36_x -.->|"Ví"| R22l
  R22 -->|"Thêm chi tiêu"| R22f
  R22 -->|"Xem theo nhóm"| R22e
  R22e -->|"Xem theo ngày"| R22
  R22 -->|"Ai đưa ai"| R22k
  R22b -->|"Thêm chi tiêu"| R22f
  R22f -->|"Điền khoản chi"| R22g
  R22f -->|"Quét hoá đơn"| R54_x
  R22g -->|"Chia theo phần"| R22h
  R22h -->|"Xong"| R22g
  R22g -->|"Chia theo số tiền"| R22i
  R22g -->|"Lưu"| R22
  R22 -->|"Chi tới 80% ngân sách"| R22c
  R22c -->|"Chi vượt ngân sách"| R22d
  R22l -->|"Chạm một chuyến"| R22
  R22l -->|"Thêm chi tiêu"| R22f
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R11_x["RD-11<br/>Chuyến đi của tôi"]:::ngoai
  R54_x["RD-54<br/>Quét hoá đơn"]:::ngoai
  R36_x["RD-36<br/>Trang cá nhân"]:::ngoai
```

### RD-54 Quét hoá đơn

7 khung · 10 thao tác · 2 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R54["RD-54<br/>Chụp hoặc chọn ảnh"]
  R54b["RD-54b<br/>Chụp hoá đơn"]
  R54c["RD-54c<br/>Đang đọc"]
  R54d["RD-54d<br/>Đã điền, chờ kiểm tra"]
  R54e["RD-54e<br/>Chưa đọc được số tiền"]
  R54f["RD-54f<br/>Số đã gõ khác số trên hoá đơn"]
  R54g["RD-54g<br/>Ảnh không có hoá đơn"]
  R63_x -.->|"Quét hoá đơn"| R54
  R22_x -.->|"Quét hoá đơn"| R54
  R54 -->|"Chụp hoá đơn"| R54b
  R54 -->|"Chọn ảnh có sẵn"| R54c
  R54b -->|"Chụp"| R54c
  R54c -->|"Đọc xong"| R54d
  R54c -->|"Không đọc được số tiền"| R54e
  R54c -->|"Ảnh không có hoá đơn"| R54g
  R54c -->|"Số đã gõ khác số hoá đơn"| R54f
  R54d -->|"Lưu khoản chi"| R22_x
  R54e -->|"Tự nhập số"| R22_x
  R54g -->|"Chụp lại"| R54b
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R22_x["RD-22<br/>Chi tiêu"]:::ngoai
```

### RD-14 Chia sẻ chuyến đi

7 khung · 9 thao tác · 4 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R14["RD-14<br/>Riêng tư"]
  R14b["RD-14b<br/>Chỉ link"]
  R14c["RD-14c<br/>Người xem thấy gì"]
  R14d["RD-14d<br/>Đăng lên Khám phá"]
  R14e["RD-14e<br/>Công khai"]
  R14f["RD-14f<br/>Bài của bạn trong Khám phá"]
  R14g["RD-14g<br/>Chưa có lịch trình"]
  R63_x -.->|"Menu, chia sẻ chuyến đi"| R14
  R11_x -.->|"Chia sẻ chuyến đi"| R14
  R10_x -.->|"Sửa phần người xem thấy"| R14c
  R36_x -.->|"Chạm mức xem"| R14
  R14 -->|"Chỉ link"| R14b
  R14 -->|"Công khai, đăng lên Khám phá"| R14d
  R14b -->|"Người xem thấy gì"| R14c
  R14c -->|"Xong"| R14b
  R14d -->|"Đăng"| R14e
  R14e -->|"Xem bài"| R14f
  R14e -->|"Gỡ bài"| R14
  R14f -->|"Chạm bài của mình"| R10_x
  R14g -->|"Xem phương án"| R62_x
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R11_x["RD-11<br/>Chuyến đi của tôi"]:::ngoai
  R10_x["RD-10<br/>Chuyến được chia sẻ"]:::ngoai
  R36_x["RD-36<br/>Trang cá nhân"]:::ngoai
  R62_x["RD-62<br/>So sánh 3 phương án"]:::ngoai
```

### RD-16 Xuất lịch trình

6 khung · 7 thao tác · 1 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R16["RD-16<br/>Chọn kiểu xuất"]
  R16b["RD-16b<br/>Bảng lịch trình"]
  R16c["RD-16c<br/>Gửi bảng lịch trình"]
  R16d["RD-16d<br/>Lịch trình xin visa"]
  R16e["RD-16e<br/>Thiếu thông tin hộ chiếu"]
  R16f["RD-16f<br/>Tệp xin visa đã tạo"]
  R11_x -.->|"Xuất lịch trình"| R16
  R16 -->|"Bảng lịch trình"| R16b
  R16 -->|"Lịch trình xin visa"| R16d
  R16b -->|"Gửi"| R16c
  R16c -->|"Gửi vào trò chuyện của chuyến"| R03_x
  R16d -->|"Tải khi thiếu hộ chiếu"| R16e
  R16d -->|"Tải tệp"| R16f
  R16e -->|"Điền đủ rồi tải"| R16f
  R11_x["RD-11<br/>Chuyến đi của tôi"]:::ngoai
  R03_x["RD-03<br/>Trò chuyện"]:::ngoai
```

### RD-15 Nhìn lại chuyến đi

9 khung · 12 thao tác · 1 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R15["RD-15<br/>Bắt đầu phim"]
  R15b["RD-15b<br/>Đang đi tới nơi kế"]
  R15c["RD-15c<br/>Sang ngày mới"]
  R15d["RD-15d<br/>Hết phim"]
  R15e["RD-15e<br/>Tuỳ chọn phim"]
  R15f["RD-15f<br/>Xuất video"]
  R15g["RD-15g<br/>Đang tạo video"]
  R15h["RD-15h<br/>Đã tạo video"]
  R15i["RD-15i<br/>Chưa có gì để nhìn lại"]
  R11_x -.->|"Nhìn lại chuyến đi"| R15
  R15 -->|"Phát"| R15b
  R15b -->|"Sang ngày mới"| R15c
  R15c -->|"Hết phim"| R15d
  R15d -->|"Phát lại"| R15
  R15 -->|"Tuỳ chọn phim"| R15e
  R15e -->|"Đóng"| R15
  R15d -->|"Xuất video"| R15f
  R15 -->|"Xuất video"| R15f
  R15f -->|"Tạo video"| R15g
  R15g -->|"Tạo xong"| R15h
  R15g -->|"Huỷ"| R15
  R15i -->|"Mở tab Lịch trình"| R63_x
  R11_x["RD-11<br/>Chuyến đi của tôi"]:::ngoai
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
```

### RD-60 Khám phá

3 khung · 8 thao tác · 2 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R60["RD-60<br/>Dành cho bạn"]
  R60b["RD-60b<br/>Bạn bè, chưa có bài"]
  R60g["RD-60g<br/>Tuỳ chọn của bài"]
  NAV_x -.->|"Khám phá"| R60
  R36_x -.->|"Gợi ý khám phá"| R60
  R60 -->|"Nút Bản đồ"| R02_x
  R60 -->|"Nút Tìm"| R04_x
  R60 -->|"Tab Bạn bè"| R60b
  R60 -->|"Tuỳ chọn của bài"| R60g
  R60 -->|"Bình luận trên bảng tin"| R09_x
  R60 -->|"Chạm ảnh bài"| R09_x
  R60 -->|"Chạm người đăng"| R08_x
  R60b -->|"Tìm bạn"| R04_x
  NAV_x["Thanh dưới"]:::ngoai
  R36_x["RD-36<br/>Trang cá nhân"]:::ngoai
  R02_x["RD-02<br/>Bản đồ khám phá"]:::ngoai
  R04_x["RD-04<br/>Tìm"]:::ngoai
  R09_x["RD-09<br/>Bài đăng và bình luận"]:::ngoai
  R08_x["RD-08<br/>Trang người khác"]:::ngoai
```

### RD-04 Tìm

8 khung · 17 thao tác · 4 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R04["RD-04<br/>Lần đầu tìm"]
  R04b["RD-04b<br/>Có tìm gần đây"]
  R04c["RD-04c<br/>Kết quả, tất cả"]
  R04d["RD-04d<br/>Người dùng"]
  R04e["RD-04e<br/>Lịch trình"]
  R04f["RD-04f<br/>Sự kiện"]
  R04g["RD-04g<br/>Xem sự kiện"]
  R04h["RD-04h<br/>Không thấy kết quả"]
  R60_x -.->|"Nút Tìm"| R04
  R60_x -.->|"Tìm bạn"| R04d
  R02_x -.->|"Tìm bạn"| R04d
  R03_x -.->|"Gợi ý tìm bạn"| R04
  R04 -->|"Gõ để tìm"| R04c
  R04b -->|"Chạm tìm gần đây"| R04c
  R04b -->|"Xoá hết tìm gần đây"| R04
  R04c -->|"Nhóm Người dùng"| R04d
  R04c -->|"Nhóm Lịch trình"| R04e
  R04c -->|"Nhóm Sự kiện"| R04f
  R04c -->|"Chạm địa điểm"| R06_x
  R04c -->|"Chạm bài check-in"| R09_x
  R04c -->|"Chạm tour"| R19_x
  R04c -->|"Không có kết quả"| R04h
  R04d -->|"Chạm một người"| R08_x
  R04e -->|"Chạm một lịch"| R10_x
  R04f -->|"Chạm một sự kiện"| R04g
  R04g -->|"Xem nơi tổ chức"| R06_x
  R04h -->|"Chạm gợi ý"| R04c
  R04c -->|"Chạm chỗ ở"| R06_x
  R04d -->|"Chạm người chưa có bài công khai"| R08_x
  R60_x["RD-60<br/>Khám phá"]:::ngoai
  R02_x["RD-02<br/>Bản đồ khám phá"]:::ngoai
  R03_x["RD-03<br/>Trò chuyện"]:::ngoai
  R06_x["RD-06<br/>Chi tiết địa điểm"]:::ngoai
  R09_x["RD-09<br/>Bài đăng và bình luận"]:::ngoai
  R19_x["RD-19<br/>Tour"]:::ngoai
  R08_x["RD-08<br/>Trang người khác"]:::ngoai
  R10_x["RD-10<br/>Chuyến được chia sẻ"]:::ngoai
```

### RD-02 Bản đồ khám phá

12 khung · 24 thao tác · 1 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R02["RD-02<br/>Đề xuất"]
  R02b["RD-02b<br/>Bạn bè, chưa theo dõi ai"]
  R02c["RD-02c<br/>Bạn bè đã check-in"]
  R02d["RD-02d<br/>Sự kiện"]
  R02e["RD-02e<br/>Tham quan"]
  R02f["RD-02f<br/>Ăn uống"]
  R02g["RD-02g<br/>Tour & vé"]
  R02h["RD-02h<br/>Lịch trình"]
  R02i["RD-02i<br/>Kéo tấm dưới lên"]
  R02j["RD-02j<br/>Đổi thành phố"]
  R02k["RD-02k<br/>Xin quyền vị trí"]
  R02l["RD-02l<br/>Thành phố chưa có dữ liệu"]
  R60_x -.->|"Nút Bản đồ"| R02
  R02 -->|"Lớp Bạn bè, chưa theo dõi ai"| R02b
  R02 -->|"Lớp Bạn bè"| R02c
  R02 -->|"Lớp Sự kiện"| R02d
  R02 -->|"Lớp Tham quan"| R02e
  R02 -->|"Lớp Ăn uống"| R02f
  R02 -->|"Lớp Tour và vé"| R02g
  R02 -->|"Lớp Lịch trình"| R02h
  R02e -->|"Kéo tấm dưới lên"| R02i
  R02i -->|"Vuốt xuống"| R02e
  R02 -->|"Đổi thành phố"| R02j
  R02j -->|"Chọn thành phố"| R02
  R02j -->|"Chọn thành phố chưa có dữ liệu"| R02l
  R02j -->|"Gần bạn"| R02k
  R02 -->|"Về vị trí của tôi"| R02k
  R02k -->|"Cho phép hoặc không"| R02
  R02l -->|"Lên lịch với AI, điền sẵn điểm đến"| R01_x
  R02 -->|"Chạm ghim hoặc thẻ nơi"| R06_x
  R02b -->|"Tìm bạn"| R04_x
  R02c -->|"Chạm bài bạn bè"| R09_x
  R02d -->|"Danh sách sự kiện"| R25_x
  R02e -->|"Chạm nơi tham quan"| R06_x
  R02f -->|"Chạm quán"| R06_x
  R02g -->|"Chạm tour"| R19_x
  R02h -->|"Chạm lịch trình"| R10_x
  R60_x["RD-60<br/>Khám phá"]:::ngoai
  R01_x["RD-01<br/>Trang chủ"]:::ngoai
  R06_x["RD-06<br/>Chi tiết địa điểm"]:::ngoai
  R04_x["RD-04<br/>Tìm"]:::ngoai
  R09_x["RD-09<br/>Bài đăng và bình luận"]:::ngoai
  R25_x["RD-25<br/>Sự kiện"]:::ngoai
  R19_x["RD-19<br/>Tour"]:::ngoai
  R10_x["RD-10<br/>Chuyến được chia sẻ"]:::ngoai
```

### RD-06 Chi tiết địa điểm

13 khung · 20 thao tác · 11 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R06["RD-06<br/>Một nơi tham quan"]
  R06b["RD-06b<br/>Bản đồ, đánh giá"]
  R06c["RD-06c<br/>Check-in của mọi người"]
  R06d["RD-06d<br/>Gần đây"]
  R06e["RD-06e<br/>Quán ăn"]
  R06f["RD-06f<br/>Chỗ ở"]
  R06g["RD-06g<br/>Nơi còn thiếu thông tin"]
  R06h["RD-06h<br/>Lưu hoặc thêm"]
  R06i["RD-06i<br/>Chọn chuyến để thêm"]
  R06k["RD-06k<br/>Chấm sao"]
  R06l["RD-06l<br/>Có trong lịch trình của ai"]
  R06m["RD-06m<br/>Báo đóng cửa"]
  R06n["RD-06n<br/>Đề xuất chỉnh sửa"]
  R66_x -.->|"Chạm nơi gần"| R06
  R04_x -.->|"Chạm địa điểm"| R06
  R02_x -.->|"Chạm ghim hoặc thẻ nơi"| R06
  R02_x -.->|"Chạm quán"| R06e
  R25_x -.->|"Chạm nơi tổ chức"| R06
  R09_x -.->|"Chạm nơi"| R06
  R36_x -.->|"Chạm nơi đã lưu"| R06
  R42_x -.->|"Mở nơi đã có"| R06
  R04_x -.->|"Chạm chỗ ở"| R06f
  R06 -->|"Lưu hoặc thêm"| R06h
  R06h -->|"Thêm vào chuyến"| R06i
  R06i -->|"Chọn chuyến, chọn ngày giờ"| R63_x
  R06 -->|"Cuộn tới bản đồ, đánh giá"| R06b
  R06b -->|"Chấm sao"| R06k
  R06k -->|"Gửi đánh giá"| R06b
  R06 -->|"Cuộn tới check-in"| R06c
  R06c -->|"Chạm một bài"| R09_x
  R06 -->|"Cuộn tới gần đây"| R06d
  R06d -->|"Chạm nơi gần"| R06
  R06 -->|"Có trong lịch trình của ai"| R06l
  R06l -->|"Chạm một lịch"| R10_x
  R06 -->|"Báo đóng cửa"| R06m
  R06 -->|"Đề xuất chỉnh sửa"| R06n
  R06g -->|"Đề xuất chỉnh sửa"| R06n
  R06 -->|"Check-in"| R50_x
  R06 -->|"Gửi cho bạn bè"| R09_x
  R06e -->|"Lưu hoặc thêm"| R06h
  R06m -->|"Ghi vào đóng góp của tôi"| R42_x
  R06f -->|"Thêm vào chuyến làm chỗ nghỉ"| R06i
  R66_x["RD-66<br/>Hôm nay trên đường đi"]:::ngoai
  R04_x["RD-04<br/>Tìm"]:::ngoai
  R02_x["RD-02<br/>Bản đồ khám phá"]:::ngoai
  R25_x["RD-25<br/>Sự kiện"]:::ngoai
  R09_x["RD-09<br/>Bài đăng và bình luận"]:::ngoai
  R36_x["RD-36<br/>Trang cá nhân"]:::ngoai
  R42_x["RD-42<br/>Đóng góp địa điểm"]:::ngoai
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R10_x["RD-10<br/>Chuyến được chia sẻ"]:::ngoai
  R50_x["RD-50<br/>Check-in"]:::ngoai
```

### RD-25 Sự kiện

9 khung · 14 thao tác · 2 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R25["RD-25<br/>Danh sách theo thời gian"]
  R25b["RD-25b<br/>Một sự kiện đang diễn ra"]
  R25c["RD-25c<br/>Đọc tiếp: địa điểm, vé, giới thiệu"]
  R25d["RD-25d<br/>Sự kiện tối nay, đã tham gia"]
  R25e["RD-25e<br/>Chọn chuyến trùng ngày"]
  R25f["RD-25f<br/>Thêm vào ngày của chuyến"]
  R25g["RD-25g<br/>Chưa rõ ngày, giờ và vé"]
  R25h["RD-25h<br/>Ai tham gia"]
  R25i["RD-25i<br/>Sự kiện đã lưu"]
  R02_x -.->|"Danh sách sự kiện"| R25
  R36_x -.->|"Tab Sự kiện"| R25i
  R25 -->|"Chạm một sự kiện"| R25b
  R25b -->|"Đọc tiếp"| R25c
  R25b -->|"Tham gia"| R25d
  R25b -->|"Thêm vào chuyến"| R25e
  R25b -->|"Gửi cho bạn bè"| R09_x
  R25c -->|"Chạm nơi tổ chức"| R06_x
  R25d -->|"Check-in ở đây"| R50_x
  R25d -->|"Ai tham gia"| R25h
  R25e -->|"Chọn chuyến trùng ngày"| R25f
  R25f -->|"Lưu"| R25b
  R25h -->|"Chạm một người"| R08_x
  R25i -->|"Chạm sự kiện đã lưu"| R25b
  R25 -->|"Chạm sự kiện chưa rõ ngày"| R25g
  R25g -->|"Thêm vào chuyến, tự chọn ngày"| R25e
  R02_x["RD-02<br/>Bản đồ khám phá"]:::ngoai
  R36_x["RD-36<br/>Trang cá nhân"]:::ngoai
  R09_x["RD-09<br/>Bài đăng và bình luận"]:::ngoai
  R06_x["RD-06<br/>Chi tiết địa điểm"]:::ngoai
  R50_x["RD-50<br/>Check-in"]:::ngoai
  R08_x["RD-08<br/>Trang người khác"]:::ngoai
```

### RD-09 Bài đăng và bình luận

8 khung · 12 thao tác · 13 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R09["RD-09<br/>Bình luận ngay trên bảng tin"]
  R09b["RD-09b<br/>Chưa có bình luận"]
  R09c["RD-09c<br/>Trả lời một bình luận"]
  R09d["RD-09d<br/>Bài đầy đủ"]
  R09e["RD-09e<br/>Bình luận trong bài"]
  R09f["RD-09f<br/>Gửi cho bạn bè"]
  R09g["RD-09g<br/>Thêm nơi này vào chuyến đi"]
  R09h["RD-09h<br/>Báo cáo bình luận"]
  R60_x -.->|"Bình luận trên bảng tin"| R09
  R60_x -.->|"Chạm ảnh bài"| R09d
  R04_x -.->|"Chạm bài check-in"| R09d
  R02_x -.->|"Chạm bài bạn bè"| R09d
  R25_x -.->|"Gửi cho bạn bè"| R09f
  R06_x -.->|"Chạm một bài"| R09d
  R06_x -.->|"Gửi cho bạn bè"| R09f
  R08_x -.->|"Chạm một bài"| R09d
  R03_x -.->|"Chạm bài được gửi"| R09d
  R50_x -.->|"Xem bài vừa đăng"| R09d
  R36_x -.->|"Chạm bài"| R09d
  R09 -->|"Trả lời bình luận"| R09c
  R09c -->|"Gửi"| R09
  R09b -->|"Gửi bình luận đầu"| R09
  R09 -->|"Báo cáo bình luận"| R09h
  R09h -->|"Gửi báo cáo"| R09
  R09d -->|"Bình luận"| R09e
  R09d -->|"Gửi cho bạn bè"| R09f
  R09d -->|"Thêm nơi vào chuyến"| R09g
  R09d -->|"Chạm nơi"| R06_x
  R09d -->|"Chạm người đăng"| R08_x
  R09f -->|"Tin hiện trong nhắn riêng"| R03_x
  R09g -->|"Nơi vào gợi ý chưa xếp giờ"| R63_x
  R60_x["RD-60<br/>Khám phá"]:::ngoai
  R04_x["RD-04<br/>Tìm"]:::ngoai
  R02_x["RD-02<br/>Bản đồ khám phá"]:::ngoai
  R25_x["RD-25<br/>Sự kiện"]:::ngoai
  R06_x["RD-06<br/>Chi tiết địa điểm"]:::ngoai
  R08_x["RD-08<br/>Trang người khác"]:::ngoai
  R03_x["RD-03<br/>Trò chuyện"]:::ngoai
  R50_x["RD-50<br/>Check-in"]:::ngoai
  R36_x["RD-36<br/>Trang cá nhân"]:::ngoai
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
```

### RD-10 Chuyến được chia sẻ

10 khung · 13 thao tác · 9 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R10["RD-10<br/>Chuyến của người khác"]
  R10b["RD-10b<br/>Kiểu câu chuyện"]
  R10c["RD-10c<br/>Lịch trình gọn"]
  R10d["RD-10d<br/>Bình luận"]
  R10e["RD-10e<br/>Bản đồ"]
  R10f["RD-10f<br/>Dùng lịch này"]
  R10g["RD-10g<br/>Đã chép thành chuyến của bạn"]
  R10h["RD-10h<br/>Nhờ AI chỉnh"]
  R10i["RD-10i<br/>AI chỉnh xong, có điều không đáp ứng được"]
  R10k["RD-10k<br/>Bài của bạn, như người khác thấy"]
  R01_x -.->|"Chạm lịch của mọi người"| R10
  R01_x -.->|"Dùng lịch này"| R10f
  R14_x -.->|"Chạm bài của mình"| R10k
  R04_x -.->|"Chạm một lịch"| R10
  R02_x -.->|"Chạm lịch trình"| R10
  R06_x -.->|"Chạm một lịch"| R10
  R61_x -.->|"AI chỉnh xong, có điều không đáp ứng"| R10i
  R08_x -.->|"Chạm một lịch"| R10
  R36_x -.->|"Chạm lịch đã lưu"| R10
  R10 -->|"Kiểu câu chuyện"| R10b
  R10b -->|"Đổi kiểu gọn"| R10c
  R10c -->|"Đổi kiểu câu chuyện"| R10b
  R10 -->|"Bình luận"| R10d
  R10 -->|"Bản đồ"| R10e
  R10e -->|"Mở bản đồ chuyến"| R56_x
  R10 -->|"Dùng lịch này"| R10f
  R10f -->|"Chép nguyên"| R10g
  R10f -->|"Nhờ AI chỉnh"| R10h
  R10g -->|"Mở chuyến đã chép"| R63_x
  R10h -->|"Lên lịch theo điều đã chỉnh"| R61_x
  R10i -->|"Xem phương án"| R62_x
  R10k -->|"Sửa phần người xem thấy"| R14_x
  R01_x["RD-01<br/>Trang chủ"]:::ngoai
  R14_x["RD-14<br/>Chia sẻ chuyến đi"]:::ngoai
  R04_x["RD-04<br/>Tìm"]:::ngoai
  R02_x["RD-02<br/>Bản đồ khám phá"]:::ngoai
  R06_x["RD-06<br/>Chi tiết địa điểm"]:::ngoai
  R61_x["RD-61<br/>AI đang lên lịch trình"]:::ngoai
  R08_x["RD-08<br/>Trang người khác"]:::ngoai
  R36_x["RD-36<br/>Trang cá nhân"]:::ngoai
  R56_x["RD-56<br/>Bản đồ chuyến đi"]:::ngoai
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R62_x["RD-62<br/>So sánh 3 phương án"]:::ngoai
```

### RD-50 Check-in

15 khung · 25 thao tác · 4 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R50["RD-50<br/>Chụp ảnh"]
  R50b["RD-50b<br/>Xin quyền dùng máy ảnh"]
  R50c["RD-50c<br/>Chọn khung ảnh"]
  R50d["RD-50d<br/>Đã chụp vài tấm"]
  R50e["RD-50e<br/>Sửa một tấm, thẻ địa điểm"]
  R50f["RD-50f<br/>Chọn ảnh có sẵn"]
  R50g["RD-50g<br/>Chọn nơi"]
  R50h["RD-50h<br/>Gõ để tìm"]
  R50i["RD-50i<br/>Viết bài, còn trống"]
  R50k["RD-50k<br/>Viết bài, đã điền"]
  R50l["RD-50l<br/>Đang ở xa nơi này"]
  R50m["RD-50m<br/>Ghi chi phí"]
  R50n["RD-50n<br/>Bỏ những gì đã nhập"]
  R50o["RD-50o<br/>Vừa đăng xong"]
  R50p["RD-50p<br/>Tuỳ chọn bài của mình"]
  NAV_x -.->|"Nút máy ảnh, check-in"| R50
  R57_x -.->|"Check-in ở đây"| R50
  R25_x -.->|"Check-in ở đây"| R50
  R06_x -.->|"Check-in"| R50
  R50 -->|"Mở máy ảnh lần đầu"| R50b
  R50b -->|"Cho phép"| R50
  R50b -->|"Không cho phép, chọn ảnh có sẵn"| R50f
  R50 -->|"Chọn khung ảnh"| R50c
  R50c -->|"Chọn khung"| R50
  R50 -->|"Chụp"| R50d
  R50 -->|"Chọn ảnh có sẵn"| R50f
  R50f -->|"Xong"| R50d
  R50d -->|"Chạm một tấm"| R50e
  R50e -->|"Xong"| R50d
  R50d -->|"Tiếp"| R50g
  R50g -->|"Gõ để tìm"| R50h
  R50g -->|"Chọn nơi"| R50i
  R50h -->|"Chọn kết quả"| R50i
  R50i -->|"Điền bài"| R50k
  R50i -->|"Nơi ở xa"| R50l
  R50l -->|"Đổi nơi"| R50g
  R50k -->|"Ghi chi phí"| R50m
  R50m -->|"Xong"| R50k
  R50i -->|"Đóng khi đã nhập"| R50n
  R50k -->|"Đăng"| R50o
  R50l -->|"Vẫn đăng"| R50o
  R50o -->|"Tuỳ chọn bài"| R50p
  R50o -->|"Xem bài vừa đăng"| R09_x
  R50p -->|"Sửa bài"| R50k
  NAV_x["Thanh dưới"]:::ngoai
  R57_x["RD-57<br/>Chi tiết hoạt động"]:::ngoai
  R25_x["RD-25<br/>Sự kiện"]:::ngoai
  R06_x["RD-06<br/>Chi tiết địa điểm"]:::ngoai
  R09_x["RD-09<br/>Bài đăng và bình luận"]:::ngoai
```

### RD-08 Trang người khác

11 khung · 16 thao tác · 7 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R08["RD-08<br/>Trang người khác"]
  R08b["RD-08b<br/>Đang đi cùng bạn"]
  R08c["RD-08c<br/>Bài của người này"]
  R08d["RD-08d<br/>Chuyến đi"]
  R08e["RD-08e<br/>Chưa có bài công khai"]
  R08f["RD-08f<br/>Bản đồ, chạm một thành phố"]
  R08g["RD-08g<br/>Tuỳ chọn"]
  R08h["RD-08h<br/>Mời vào chuyến đi"]
  R08i["RD-08i<br/>Chặn"]
  R08k["RD-08k<br/>Đã chặn"]
  R08l["RD-08l<br/>Báo cáo"]
  R60_x -.->|"Chạm người đăng"| R08
  R04_x -.->|"Chạm một người"| R08
  R25_x -.->|"Chạm một người"| R08
  R09_x -.->|"Chạm người đăng"| R08
  R05_x -.->|"Chạm người theo dõi"| R08
  R36_x -.->|"Chạm một người"| R08
  R04_x -.->|"Chạm người chưa có bài công khai"| R08e
  R08 -->|"Tuỳ chọn"| R08g
  R08 -->|"Nhắn tin"| R03_x
  R08 -->|"Tab Bài"| R08c
  R08 -->|"Tab Chuyến đi"| R08d
  R08 -->|"Chạm thành phố trên bản đồ"| R08f
  R08b -->|"Chạm chuyến đi cùng nhau"| R63_x
  R08c -->|"Chạm một bài"| R09_x
  R08d -->|"Chạm một lịch"| R10_x
  R08f -->|"Chạm một bài"| R09_x
  R08g -->|"Mời vào chuyến đi"| R08h
  R08g -->|"Chặn"| R08i
  R08g -->|"Báo cáo"| R08l
  R08h -->|"Mời"| R08
  R08i -->|"Xác nhận chặn"| R08k
  R08k -->|"Bỏ chặn"| R08
  R08l -->|"Gửi báo cáo"| R08
  R60_x["RD-60<br/>Khám phá"]:::ngoai
  R04_x["RD-04<br/>Tìm"]:::ngoai
  R25_x["RD-25<br/>Sự kiện"]:::ngoai
  R09_x["RD-09<br/>Bài đăng và bình luận"]:::ngoai
  R05_x["RD-05<br/>Thông báo"]:::ngoai
  R36_x["RD-36<br/>Trang cá nhân"]:::ngoai
  R03_x["RD-03<br/>Trò chuyện"]:::ngoai
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R10_x["RD-10<br/>Chuyến được chia sẻ"]:::ngoai
```

### RD-03 Trò chuyện

13 khung · 23 thao tác · 7 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R03["RD-03<br/>Danh sách"]
  R03b["RD-03b<br/>Nhóm chat của chuyến, bình chọn"]
  R03c["RD-03c<br/>Hỏi La Cà trong nhóm"]
  R03d["RD-03d<br/>Gõ @ để gọi"]
  R03e["RD-03e<br/>Gửi kèm"]
  R03f["RD-03f<br/>Gửi nơi trong lịch trình"]
  R03g["RD-03g<br/>Nhắn riêng, bài được gửi"]
  R03h["RD-03h<br/>Chạm một tin nhắn"]
  R03i["RD-03i<br/>Trả lời một tin"]
  R03k["RD-03k<br/>Thông tin nhóm"]
  R03l["RD-03l<br/>Nhắn tin mới"]
  R03m["RD-03m<br/>Tìm tin nhắn"]
  R03n["RD-03n<br/>Tài khoản mới"]
  NAV_x -.->|"Cộng đồng"| R03
  R11_x -.->|"Trò chuyện"| R03b
  R13_x -.->|"Thẻ bình chọn hiện trong nhóm chat"| R03b
  R16_x -.->|"Gửi vào trò chuyện của chuyến"| R03b
  R09_x -.->|"Tin hiện trong nhắn riêng"| R03g
  R08_x -.->|"Nhắn tin"| R03g
  R05_x -.->|"Chạm tin nhắn"| R03b
  R03 -->|"Chạm nhóm chat của chuyến"| R03b
  R03 -->|"Chạm cuộc nhắn riêng"| R03g
  R03 -->|"Nhắn tin mới"| R03l
  R03 -->|"Tìm trong trò chuyện"| R03m
  R03 -->|"Hỏi La Cà"| R28_x
  R03l -->|"Chọn người"| R03g
  R03m -->|"Chạm kết quả"| R03g
  R03b -->|"Gõ @"| R03d
  R03d -->|"Gọi La Cà với câu mẫu"| R03c
  R03c -->|"Chạm thẻ nơi"| R63_x
  R03b -->|"Gửi kèm"| R03e
  R03e -->|"Nơi trong lịch trình"| R03f
  R03e -->|"Bình chọn"| R13_x
  R03f -->|"Gửi nơi"| R03b
  R03b -->|"Chạm một tin"| R03h
  R03h -->|"Trả lời"| R03i
  R03i -->|"Gửi câu trả lời"| R03b
  R03b -->|"Thông tin nhóm"| R03k
  R03k -->|"Xem thành viên"| R13_x
  R03k -->|"Xoá cuộc trò chuyện"| R03
  R03g -->|"Chạm bài được gửi"| R09_x
  R03n -->|"Gợi ý lên lịch chuyến đầu"| R01_x
  R03n -->|"Gợi ý tìm bạn"| R04_x
  NAV_x["Thanh dưới"]:::ngoai
  R11_x["RD-11<br/>Chuyến đi của tôi"]:::ngoai
  R13_x["RD-13<br/>Đi cùng nhau"]:::ngoai
  R16_x["RD-16<br/>Xuất lịch trình"]:::ngoai
  R09_x["RD-09<br/>Bài đăng và bình luận"]:::ngoai
  R08_x["RD-08<br/>Trang người khác"]:::ngoai
  R05_x["RD-05<br/>Thông báo"]:::ngoai
  R28_x["RD-28<br/>Trợ lý AI"]:::ngoai
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R01_x["RD-01<br/>Trang chủ"]:::ngoai
  R04_x["RD-04<br/>Tìm"]:::ngoai
```

### RD-42 Đóng góp địa điểm

10 khung · 14 thao tác · 3 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R42["RD-42<br/>Mở lần đầu"]
  R42b["RD-42b<br/>Đã tìm thấy địa điểm"]
  R42c["RD-42c<br/>Viết đánh giá, sẵn sàng gửi"]
  R42d["RD-42d<br/>Link không đúng"]
  R42e["RD-42e<br/>Nơi đã có trong ứng dụng"]
  R42f["RD-42f<br/>Ghim trên bản đồ"]
  R42g["RD-42g<br/>Đóng góp của tôi, chưa có gì"]
  R42h["RD-42h<br/>Đóng góp của tôi"]
  R42i["RD-42i<br/>Chỉnh sửa đã gửi"]
  R42j["RD-42j<br/>Một đóng góp đang chờ"]
  R06_x -.->|"Ghi vào đóng góp của tôi"| R42i
  R39_x -.->|"Đóng góp địa điểm"| R42
  R39_x -.->|"Đóng góp của tôi"| R42h
  R42 -->|"Dán link đúng"| R42b
  R42 -->|"Dán link sai"| R42d
  R42 -->|"Nơi đã có trong ứng dụng"| R42e
  R42 -->|"Ghim trên bản đồ"| R42f
  R42f -->|"Xác nhận ghim"| R42b
  R42d -->|"Sửa link"| R42b
  R42b -->|"Viết đánh giá"| R42c
  R42c -->|"Gửi"| R42h
  R42e -->|"Mở nơi đã có"| R06_x
  R42g -->|"Thêm nơi mới"| R42
  R42h -->|"Tab Chỉnh sửa đã gửi"| R42i
  R42h -->|"Chạm đóng góp đang chờ"| R42j
  R42j -->|"Sửa"| R42c
  R42j -->|"Rút lại"| R42h
  R06_x["RD-06<br/>Chi tiết địa điểm"]:::ngoai
  R39_x["RD-39<br/>Cài đặt"]:::ngoai
```

### RD-70 Hướng dẫn lần đầu

4 khung · 6 thao tác · 1 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R70["RD-70<br/>Tạo chuyến đi"]
  R70b["RD-70b<br/>Ba phương án"]
  R70c["RD-70c<br/>Thông tin thiếu"]
  R70d["RD-70d<br/>Xem lại từ Cài đặt"]
  R39_x -.->|"Hướng dẫn"| R70d
  R70 -->|"Tiếp"| R70b
  R70b -->|"Tiếp"| R70c
  R70 -->|"Bỏ qua"| R71_x
  R70b -->|"Bỏ qua"| R71_x
  R70c -->|"Bắt đầu"| R71_x
  R70d -->|"Xong, về Cài đặt"| R39_x
  R39_x["RD-39<br/>Cài đặt"]:::ngoai
  R71_x["RD-71<br/>Đăng ký, đăng nhập"]:::ngoai
```

### RD-71 Đăng ký, đăng nhập

8 khung · 16 thao tác · 8 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R71["RD-71<br/>Màn chào"]
  R71b["RD-71b<br/>Đăng ký bằng email"]
  R71c["RD-71c<br/>Thiếu thông tin"]
  R71d["RD-71d<br/>Đăng nhập"]
  R71e["RD-71e<br/>Sai mật khẩu 5 lần"]
  R71f["RD-71f<br/>Phiên đăng nhập hết hạn"]
  R71g["RD-71g<br/>Chọn tài khoản Google"]
  R71h["RD-71h<br/>Hoàn tất đăng ký bằng Google"]
  R70_x -.->|"Bỏ qua"| R71
  R72_x -.->|"Về đăng nhập"| R71d
  R39_x -.->|"Về màn chào"| R71
  R74_x -.->|"Về màn chào"| R71
  R71 -->|"Đăng ký bằng email"| R71b
  R71 -->|"Đã có tài khoản, đăng nhập"| R71d
  R71 -->|"Tiếp tục với Google"| R71g
  R71 -->|"Mở chính sách quyền riêng tư"| R47_x
  R71b -->|"Gửi khi thiếu thông tin"| R71c
  R71b -->|"Tạo tài khoản"| R72_x
  R71c -->|"Sửa rồi tạo tài khoản"| R72_x
  R71d -->|"Đăng nhập đúng"| R01_x
  R71d -->|"Sai mật khẩu 5 lần"| R71e
  R71d -->|"Quên mật khẩu"| R72_x
  R71e -->|"Quên mật khẩu"| R72_x
  R71f -->|"Đăng nhập lại, về màn cũ"| R11_x
  R71g -->|"Google lần đầu"| R71h
  R71g -->|"Tài khoản Google đã có"| R01_x
  R71h -->|"Tạo tài khoản"| R01_x
  R71h -->|"Huỷ"| R71
  R70_x["RD-70<br/>Hướng dẫn lần đầu"]:::ngoai
  R72_x["RD-72<br/>Xác minh email, đặt lại mật khẩu"]:::ngoai
  R39_x["RD-39<br/>Cài đặt"]:::ngoai
  R74_x["RD-74<br/>Xoá tài khoản"]:::ngoai
  R47_x["RD-47<br/>Quyền riêng tư"]:::ngoai
  R01_x["RD-01<br/>Trang chủ"]:::ngoai
  R11_x["RD-11<br/>Chuyến đi của tôi"]:::ngoai
```

### RD-72 Xác minh email, đặt lại mật khẩu

9 khung · 11 thao tác · 5 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R72["RD-72<br/>Kiểm tra hộp thư"]
  R72b["RD-72b<br/>Email xác minh"]
  R72c["RD-72c<br/>Đã xác minh email"]
  R72d["RD-72d<br/>Nhắc xác minh ở danh sách chuyến đi"]
  R72e["RD-72e<br/>Quên mật khẩu"]
  R72f["RD-72f<br/>Tài khoản Google không có mật khẩu"]
  R72g["RD-72g<br/>Đã gửi liên kết"]
  R72h["RD-72h<br/>Đặt mật khẩu mới"]
  R72i["RD-72i<br/>Đã đặt mật khẩu mới"]
  R71_x -.->|"Tạo tài khoản"| R72
  R71_x -.->|"Quên mật khẩu"| R72e
  R39_x -.->|"Nhắc xác minh email"| R72d
  R72 -->|"Mở hộp thư"| R72b
  R72 -->|"Tiếp tục"| R72d
  R72b -->|"Bấm liên kết xác minh"| R72c
  R72c -->|"Về ứng dụng"| R11_x
  R72e -->|"Gửi liên kết"| R72g
  R72e -->|"Email là tài khoản Google"| R72f
  R72f -->|"Về đăng nhập"| R71_x
  R72g -->|"Mở liên kết trong email"| R72h
  R72g -->|"Về đăng nhập"| R71_x
  R72h -->|"Lưu mật khẩu mới"| R72i
  R72i -->|"Đăng nhập"| R71_x
  R71_x["RD-71<br/>Đăng ký, đăng nhập"]:::ngoai
  R39_x["RD-39<br/>Cài đặt"]:::ngoai
  R11_x["RD-11<br/>Chuyến đi của tôi"]:::ngoai
```

### RD-36 Trang cá nhân

13 khung · 24 thao tác · 2 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R36["RD-36<br/>Trang cá nhân"]
  R36b["RD-36b<br/>Bài của mình"]
  R36c["RD-36c<br/>Chuyến đi"]
  R36d["RD-36d<br/>Chưa có giới thiệu"]
  R36e["RD-36e<br/>Tài khoản mới"]
  R36f["RD-36f<br/>Sửa hồ sơ"]
  R36g["RD-36g<br/>Tên người dùng đã có người dùng"]
  R36h["RD-36h<br/>Chọn ảnh đại diện"]
  R36i["RD-36i<br/>Đang theo dõi"]
  R36k["RD-36k<br/>Bản đồ lớn"]
  R36l["RD-36l<br/>Chạm một thành phố"]
  R36m["RD-36m<br/>Địa điểm đã lưu"]
  R36n["RD-36n<br/>Lịch trình đã lưu"]
  NAV_x -.->|"Tài khoản"| R36
  R01_x -.->|"Chạm ảnh đại diện"| R36
  R36 -->|"Tab Bài"| R36b
  R36 -->|"Tab Chuyến đi"| R36c
  R36c -->|"Chạm mức xem"| R14_x
  R36c -->|"Chạm chuyến"| R63_x
  R36b -->|"Chạm bài"| R09_x
  R36 -->|"Sửa hồ sơ"| R36f
  R36d -->|"Thêm giới thiệu"| R36f
  R36f -->|"Tên người dùng đã có người dùng"| R36g
  R36g -->|"Sửa tên"| R36f
  R36 -->|"Đổi ảnh đại diện"| R36h
  R36 -->|"Số người theo dõi"| R36i
  R36i -->|"Chạm một người"| R08_x
  R36 -->|"Bản đồ lớn"| R36k
  R36k -->|"Chạm thành phố"| R36l
  R36 -->|"Chạm thành phố"| R36l
  R36l -->|"Chạm bài"| R09_x
  R36 -->|"Đã lưu"| R36m
  R36m -->|"Tab Lịch trình"| R36n
  R36m -->|"Chạm nơi đã lưu"| R06_x
  R36n -->|"Chạm lịch đã lưu"| R10_x
  R36m -->|"Tab Sự kiện"| R25_x
  R36 -->|"Ví"| R22_x
  R36 -->|"Cài đặt"| R39_x
  R36e -->|"Gợi ý khám phá"| R60_x
  NAV_x["Thanh dưới"]:::ngoai
  R01_x["RD-01<br/>Trang chủ"]:::ngoai
  R14_x["RD-14<br/>Chia sẻ chuyến đi"]:::ngoai
  R63_x["RD-63<br/>Lịch từng ngày, tùy chỉnh"]:::ngoai
  R09_x["RD-09<br/>Bài đăng và bình luận"]:::ngoai
  R08_x["RD-08<br/>Trang người khác"]:::ngoai
  R06_x["RD-06<br/>Chi tiết địa điểm"]:::ngoai
  R10_x["RD-10<br/>Chuyến được chia sẻ"]:::ngoai
  R25_x["RD-25<br/>Sự kiện"]:::ngoai
  R22_x["RD-22<br/>Chi tiêu"]:::ngoai
  R39_x["RD-39<br/>Cài đặt"]:::ngoai
  R60_x["RD-60<br/>Khám phá"]:::ngoai
```

### RD-73 Hồ sơ du lịch

7 khung · 7 thao tác · 1 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R73["RD-73<br/>Chưa điền"]
  R73b["RD-73b<br/>Đã điền"]
  R73c["RD-73c<br/>Phương tiện yêu thích"]
  R73d["RD-73d<br/>Ngân sách thường dùng"]
  R73e["RD-73e<br/>Tuổi"]
  R73f["RD-73f<br/>Quay lại khi chưa lưu"]
  R73g["RD-73g<br/>Chuyến mới dùng hồ sơ"]
  R39_x -.->|"Hồ sơ du lịch"| R73
  R73 -->|"Điền và lưu"| R73b
  R73b -->|"Phương tiện yêu thích"| R73c
  R73b -->|"Ngân sách thường dùng"| R73d
  R73b -->|"Tuổi"| R73e
  R73 -->|"Quay lại khi chưa lưu"| R73f
  R73f -->|"Bỏ thay đổi"| R39_x
  R73g -->|"Chuyến mới dùng hồ sơ"| R31_x
  R39_x["RD-39<br/>Cài đặt"]:::ngoai
  R31_x["RD-31<br/>Thông tin chuyến"]:::ngoai
```

### RD-05 Thông báo

8 khung · 14 thao tác · 2 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R05["RD-05<br/>Tất cả"]
  R05b["RD-05b<br/>Lời mời"]
  R05c["RD-05c<br/>Yêu cầu"]
  R05d["RD-05d<br/>Không có yêu cầu"]
  R05e["RD-05e<br/>Người mới, chưa bật thông báo"]
  R05f["RD-05f<br/>Xin quyền gửi thông báo"]
  R05g["RD-05g<br/>Nhắc lịch trên màn khoá"]
  R05h["RD-05h<br/>Đã nhận lời, vào chuyến của bạn bè"]
  R01_x -.->|"Chuông thông báo"| R05
  R39_x -.->|"Bật khi máy chưa cho phép"| R05f
  R05 -->|"Tab Lời mời"| R05b
  R05 -->|"Tab Yêu cầu"| R05c
  R05c -->|"Xử lý hết yêu cầu"| R05d
  R05b -->|"Nhận lời"| R05h
  R05h -->|"Vào thành viên chuyến bạn bè"| R13_x
  R05 -->|"Chạm nhắc 30 phút"| R57_x
  R05 -->|"Chạm hai người cùng sửa"| R13_x
  R05 -->|"Chạm phương án AI đã xong"| R62_x
  R05 -->|"Chạm tin nhắn"| R03_x
  R05 -->|"Chạm người theo dõi"| R08_x
  R05e -->|"Bật thông báo"| R05f
  R05f -->|"Cho phép"| R05
  R05f -->|"Không cho phép"| R05e
  R05g -->|"Chạm nhắc trên màn khoá"| R66_x
  R01_x["RD-01<br/>Trang chủ"]:::ngoai
  R39_x["RD-39<br/>Cài đặt"]:::ngoai
  R13_x["RD-13<br/>Đi cùng nhau"]:::ngoai
  R57_x["RD-57<br/>Chi tiết hoạt động"]:::ngoai
  R62_x["RD-62<br/>So sánh 3 phương án"]:::ngoai
  R03_x["RD-03<br/>Trò chuyện"]:::ngoai
  R08_x["RD-08<br/>Trang người khác"]:::ngoai
  R66_x["RD-66<br/>Hôm nay trên đường đi"]:::ngoai
```

### RD-39 Cài đặt

15 khung · 22 thao tác · 5 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R39["RD-39<br/>Cài đặt"]
  R39b["RD-39b<br/>Chọn ngôn ngữ"]
  R39c["RD-39c<br/>Chọn tiền tệ"]
  R39d["RD-39d<br/>Giao diện tối"]
  R39e["RD-39e<br/>Chọn loại thông báo"]
  R39f["RD-39f<br/>Dùng khi mất mạng"]
  R39g["RD-39g<br/>Không dùng mạng, có thay đổi chờ gửi"]
  R39h["RD-39h<br/>Có mạng lại, hai người cùng sửa"]
  R39i["RD-39i<br/>Danh sách chuyến khi không có mạng"]
  R39k["RD-39k<br/>Phần cần có mạng"]
  R39l["RD-39l<br/>Người mới, chưa xác minh email"]
  R39m["RD-39m<br/>Nhập mã giới thiệu"]
  R39n["RD-39n<br/>Góp ý và báo lỗi"]
  R39o["RD-39o<br/>Đăng xuất"]
  R39p["RD-39p<br/>Đã đăng xuất"]
  R70_x -.->|"Xong, về Cài đặt"| R39
  R36_x -.->|"Cài đặt"| R39
  R47_x -.->|"Thông báo"| R39e
  R73_x -.->|"Bỏ thay đổi"| R39
  R74_x -.->|"Giữ tài khoản"| R39
  R39 -->|"Hồ sơ du lịch"| R73_x
  R39 -->|"Ngôn ngữ"| R39b
  R39 -->|"Tiền tệ"| R39c
  R39 -->|"Giao diện tối"| R39d
  R39 -->|"Thông báo"| R39e
  R39e -->|"Bật khi máy chưa cho phép"| R05_x
  R39 -->|"Dùng khi mất mạng"| R39f
  R39f -->|"Sửa khi không có mạng"| R39g
  R39g -->|"Có mạng lại, hai người cùng sửa"| R39h
  R39g -->|"Mở danh sách chuyến"| R39i
  R39g -->|"Mở phần cần có mạng"| R39k
  R39 -->|"Nhập mã giới thiệu"| R39m
  R39 -->|"Góp ý và báo lỗi"| R39n
  R39 -->|"Đóng góp địa điểm"| R42_x
  R39 -->|"Đóng góp của tôi"| R42_x
  R39 -->|"Hướng dẫn"| R70_x
  R39 -->|"Quyền riêng tư"| R47_x
  R39 -->|"Xoá tài khoản"| R74_x
  R39 -->|"Đăng xuất"| R39o
  R39o -->|"Xác nhận đăng xuất"| R39p
  R39p -->|"Về màn chào"| R71_x
  R39l -->|"Nhắc xác minh email"| R72_x
  R70_x["RD-70<br/>Hướng dẫn lần đầu"]:::ngoai
  R36_x["RD-36<br/>Trang cá nhân"]:::ngoai
  R47_x["RD-47<br/>Quyền riêng tư"]:::ngoai
  R73_x["RD-73<br/>Hồ sơ du lịch"]:::ngoai
  R74_x["RD-74<br/>Xoá tài khoản"]:::ngoai
  R05_x["RD-05<br/>Thông báo"]:::ngoai
  R42_x["RD-42<br/>Đóng góp địa điểm"]:::ngoai
  R71_x["RD-71<br/>Đăng ký, đăng nhập"]:::ngoai
  R72_x["RD-72<br/>Xác minh email, đặt lại mật khẩu"]:::ngoai
```

### RD-47 Quyền riêng tư

8 khung · 9 thao tác · 3 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R47["RD-47<br/>Quyền riêng tư"]
  R47b["RD-47b<br/>Đã bật ghi nhớ"]
  R47c["RD-47c<br/>Những điều La Cà đang nhớ"]
  R47d["RD-47d<br/>Quyền vị trí"]
  R47e["RD-47e<br/>Người đã chặn"]
  R47f["RD-47f<br/>Chưa chặn ai"]
  R47g["RD-47g<br/>Chính sách quyền riêng tư"]
  R47h["RD-47h<br/>Điều khoản sử dụng"]
  R71_x -.->|"Mở chính sách quyền riêng tư"| R47g
  R28_x -.->|"Xem điều La Cà nhớ"| R47c
  R39_x -.->|"Quyền riêng tư"| R47
  R47 -->|"Bật ghi nhớ"| R47b
  R47b -->|"Những điều La Cà đang nhớ"| R47c
  R47 -->|"Quyền vị trí"| R47d
  R47 -->|"Người đã chặn"| R47e
  R47e -->|"Bỏ chặn hết"| R47f
  R47 -->|"Chính sách quyền riêng tư"| R47g
  R47 -->|"Điều khoản sử dụng"| R47h
  R47 -->|"Xoá tài khoản"| R74_x
  R47 -->|"Thông báo"| R39_x
  R71_x["RD-71<br/>Đăng ký, đăng nhập"]:::ngoai
  R28_x["RD-28<br/>Trợ lý AI"]:::ngoai
  R39_x["RD-39<br/>Cài đặt"]:::ngoai
  R74_x["RD-74<br/>Xoá tài khoản"]:::ngoai
```

### RD-74 Xoá tài khoản

4 khung · 5 thao tác · 2 lối vào từ màn khác.

```mermaid
flowchart LR
  classDef ngoai stroke-dasharray: 5 5
  R74["RD-74<br/>Dữ liệu nào bị xoá"]
  R74b["RD-74b<br/>Xác nhận lần hai"]
  R74c["RD-74c<br/>Đang xoá"]
  R74d["RD-74d<br/>Đã xoá"]
  R39_x -.->|"Xoá tài khoản"| R74
  R47_x -.->|"Xoá tài khoản"| R74
  R74 -->|"Xoá tài khoản"| R74b
  R74b -->|"Xác nhận lần hai"| R74c
  R74c -->|"Máy chủ xoá xong"| R74d
  R74d -->|"Về màn chào"| R71_x
  R74 -->|"Giữ tài khoản"| R39_x
  R39_x["RD-39<br/>Cài đặt"]:::ngoai
  R47_x["RD-47<br/>Quyền riêng tư"]:::ngoai
  R71_x["RD-71<br/>Đăng ký, đăng nhập"]:::ngoai
```


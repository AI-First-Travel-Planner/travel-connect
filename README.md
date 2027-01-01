<div align="center">

# Travel Connect

**Ứng dụng Android lập kế hoạch du lịch trong nước bằng AI**

[![Flutter](https://img.shields.io/badge/Flutter-3.47.9-02569B?logo=flutter&logoColor=white)](.fvmrc)
[![Android](https://img.shields.io/badge/Android-8.0_trở_lên-3DDC84?logo=android&logoColor=white)](android/app/build.gradle.kts)
[![Riverpod](https://img.shields.io/badge/Trạng_thái-Riverpod-0B5FD3)](pubspec.yaml)
[![Đặc tả](https://img.shields.io/badge/Đặc_tả-travel--spec-444444)](https://github.com/AI-First-Travel-Planner/travel-spec)

[Tính năng](#tính-năng) · [Kiến trúc](#kiến-trúc) · [Chạy ứng dụng](#chạy-ứng-dụng) · [Kiểm tra mã](#kiểm-tra-mã) · [Quyền riêng tư](#quyền-riêng-tư) · [Đóng góp](#đóng-góp)

</div>

---

Travel Connect là ứng dụng của dự án AI Travel Planner. Người dùng nhập điểm đến, ngày đi, ngân sách và sở thích, rồi nhận tối đa ba phương án lịch trình để so sánh, chọn và chỉnh sửa. AI chỉ đề xuất: lịch chỉ đổi khi người dùng đồng ý.

<div align="center">

<img src="docs/images/lap-lich.jpg" alt="Ba màn hình: nhập thông tin chuyến, so sánh ba phương án, lịch từng ngày" width="820">

*Nhập thông tin chuyến, so sánh ba nhịp đi, xem lịch từng ngày*

<img src="docs/images/trong-chuyen.jpg" alt="Ba màn hình: bản đồ chuyến đi, trợ lý La Cà đề xuất đổi giờ, chi tiêu và cảnh báo ngân sách" width="820">

*Bản đồ chuyến đi, trợ lý La Cà, theo dõi chi tiêu*

</div>

## Tính năng

| Nhóm | Đã có |
|---|---|
| Lập kế hoạch | Tạo chuyến từ 1 đến 5 điểm đến, so sánh ba nhịp đi, lịch từng ngày, chi phí ước tính, tối ưu thứ tự di chuyển |
| Trợ lý La Cà | Hỏi đáp về du lịch, đề xuất sửa lịch và cho xem trước, sau |
| Trong chuyến đi | Bản đồ và tuyến đường, ghi chi tiêu, cảnh báo ở mốc 80% và 100% ngân sách |
| Đi cùng nhau | Mời thành viên, mã tham gia, ba vai trò |
| Cộng đồng | Bảng tin, check-in gợi ý nơi theo vị trí, bình luận, theo dõi, chép lịch của người khác |
| Sau chuyến đi | Xuất lịch ra PDF, phim nhìn lại chuyến đi và xuất video ngay trên máy |

**Đang phát triển:** xem lịch khi mất mạng, màn Hôm nay trên đường, nhắc trước hoạt động, bình chọn và chia tiền trong nhóm, quét hoá đơn, tìm kiếm tổng hợp. Trò chuyện đã lập trình xong và đang được hoàn thiện trước khi mở cho người dùng.

Ứng dụng chưa phát hành trên Google Play. Tình trạng từng tính năng: [Checklist tính năng](docs/progress/CHECKLIST-TINH-NANG.md).

## Kiến trúc

Mã chia theo tính năng, mỗi tính năng có tối đa bốn lớp. Lớp `data` là nơi duy nhất gọi API.

```mermaid
flowchart LR
    P["presentation<br/>màn hình"] --> S["state<br/>Riverpod"] --> D["domain<br/>kiểu dữ liệu, giao diện"]
    R["data<br/>gọi API"] --> D
    R --> B["travel-backend"]
```

```text
lib/
├── app/         Khung ứng dụng, thanh điều hướng, vòng đời phiên
├── core/        Mạng, bản đồ, vị trí, ảnh, thông báo, hệ thống thiết kế
└── features/    Các tính năng: trip_create, itinerary, assistant, checkin…
test/            Kiểm thử đơn vị và giao diện
docs/            Yêu cầu, tiến độ, danh sách thư viện
specs/           Đặc tả (submodule, chỉ đọc)
```

Thư viện và lý do chọn: [`docs/tech-stack-deps.md`](docs/tech-stack-deps.md). Hệ thống thiết kế: [`DESIGN.md`](DESIGN.md).

Kho liên quan: [travel-backend](https://github.com/AI-First-Travel-Planner/travel-backend) (máy chủ) và [travel-spec](https://github.com/AI-First-Travel-Planner/travel-spec) (đặc tả).

## Chạy ứng dụng

**Cần có:** Flutter đúng phiên bản trong [`.fvmrc`](.fvmrc), Android SDK, JDK 17 trở lên, một điện thoại hoặc máy ảo Android 8.0 trở lên.

**1. Lấy mã nguồn kèm đặc tả**

```bash
git clone --recurse-submodules https://github.com/AI-First-Travel-Planner/travel-connect.git
cd travel-connect
flutter pub get --enforce-lockfile
```

**2. Thêm hai tệp cấu hình riêng** (không nằm trong git, hỏi nhóm để lấy)

| Tệp | Dùng cho | Thiếu thì |
|---|---|---|
| `android/app/google-services.json` | Đăng nhập, thông báo đẩy | Vẫn dựng được nhưng không đăng nhập được |
| `config/vietmap.local.json` | Khoá bản đồ `VIETMAP_TILE_KEY` | Bỏ tham số cuối của lệnh dưới; ứng dụng báo không tải được bản đồ |

**3. Chạy**

```bash
flutter run --flavor dev -t lib/main_dev.dart \
  --dart-define-from-file=config/staging.json \
  --dart-define-from-file=config/vietmap.local.json
```

Trong PowerShell, viết cả lệnh trên một dòng và bỏ các dấu `\`.

## Kiểm tra mã

| Việc | Lệnh |
|---|---|
| Phân tích tĩnh | `flutter analyze` |
| Kiểm thử một tính năng | `flutter test test/features/<tên>` |
| Toàn bộ kiểm thử kèm độ phủ | `flutter test --coverage` |

## Quyền riêng tư

- Vị trí chỉ được đọc khi người dùng mở tính năng cần đến. Ứng dụng không xin quyền vị trí nền.
- Ảnh được gỡ EXIF và toạ độ trên máy trước khi tải lên.
- Từ chối quyền vị trí, máy ảnh hoặc thông báo thì các tính năng khác vẫn dùng được.
- Người dùng xoá được tài khoản ngay trong ứng dụng.

## Đóng góp

- Làm trên nhánh riêng và mở pull request có tiêu đề bắt đầu bằng `(app)`. Không push thẳng lên `main`.
- Mỗi công việc gắn với một phiếu và một phiên bản đặc tả. `specs/` chỉ để đọc; muốn đổi đặc tả thì mở pull request ở travel-spec.
- Chuỗi hiển thị đặt trong `lib/core/l10n`, không viết thẳng trong màn hình.
- Không commit khoá, mật khẩu hay hai tệp cấu hình riêng ở trên.

Quy tắc đầy đủ: [`CLAUDE.md`](CLAUDE.md).

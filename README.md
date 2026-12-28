<div align="center">

# 🌍 AI Travel Planner — App

### Ứng dụng Android · Flutter

Ứng dụng đồng hành giúp du khách lên kế hoạch cho chuyến đi trong nước.

[![Flutter](https://img.shields.io/badge/Flutter-SDK-blue?logo=flutter&style=flat-square)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.13.7%2B-0175C2?logo=dart&style=flat-square)](https://dart.dev)
[![Cập nhật gần nhất](https://img.shields.io/github/last-commit/AI-First-Travel-Planner/travel-connect?style=flat-square&label=c%E1%BA%ADp%20nh%E1%BA%ADt)](https://github.com/AI-First-Travel-Planner/travel-connect/commits/main)
[![Contributors](https://img.shields.io/github/contributors/AI-First-Travel-Planner/travel-connect?style=flat-square)](https://github.com/AI-First-Travel-Planner/travel-connect/graphs/contributors)

</div>

## 📔 Mục lục

- [🌟 Tổng quan](#star2-tổng-quan)
- [👾 Công nghệ](#space_invader-công-nghệ)
- [🧰 Bắt đầu](#toolbox-bắt-đầu)
  - [Yêu cầu](#bangbang-yêu-cầu)
  - [Cài đặt](#gear-cài-đặt)
  - [Chạy ứng dụng](#running-chạy-ứng-dụng)
- [🧪 Kiểm tra](#test_tube-kiểm-tra)
- [👀 Hiện trạng và đặc tả](#eyes-hiện-trạng-và-đặc-tả)
- [🧭 Lộ trình](#compass-lộ-trình)
- [👋 Đóng góp](#wave-đóng-góp)

## 🌟 Tổng quan

`travel-connect` là ứng dụng Android thuộc dự án AI Travel Planner (ATP). Mục tiêu GĐ1 là hỗ trợ du khách tạo chuyến đi, chờ AI lập lịch trình, so sánh tối đa ba phương án, lưu và chỉnh sửa lựa chọn, rồi xem lịch trình trên bản đồ.

> **Trạng thái hiện tại:** mã nguồn ứng dụng vẫn là scaffold Flutter mặc định (màn hình đếm số). Các luồng sản phẩm nêu trên là mục tiêu theo đặc tả, chưa được triển khai trong scaffold.

## 👾 Công nghệ

- [Flutter](https://flutter.dev) và Dart (SDK constraint: `^3.13.7`)
- Android — nền tảng mục tiêu của app
- Material Design
- `flutter_test` và `flutter_lints` cho kiểm thử và phân tích tĩnh

## 🧰 Bắt đầu

### ‼️ Yêu cầu

- Flutter SDK có Dart tương thích với constraint `^3.13.7` trong [`pubspec.yaml`](./pubspec.yaml).
- Android Studio/Android SDK và một Android Emulator hoặc thiết bị Android.
- Git.

### ⚙️ Cài đặt

Clone repo cùng submodule đặc tả:

```bash
git clone --recurse-submodules https://github.com/AI-First-Travel-Planner/travel-connect.git
cd travel-connect
flutter pub get
```

Nếu đã clone mà chưa có nội dung trong `specs/`, khởi tạo submodule:

```bash
git submodule update --init --recursive
```

### 🏃 Chạy ứng dụng

Kết nối thiết bị Android hoặc khởi động emulator, sau đó chạy tại thư mục repo:

```bash
flutter run
```

## 🧪 Kiểm tra

Tại máy, chạy phân tích tĩnh và test của phần vừa sửa. Bộ test đầy đủ chạy ở CI trên PR:

```bash
flutter analyze
flutter test test/features/<feature>
```

## 👀 Hiện trạng và đặc tả

Đặc tả sản phẩm được lưu trong submodule [`specs/`](./specs/), trỏ tới repo [`travel-spec`](https://github.com/AI-First-Travel-Planner/travel-spec). Đây là nguồn tham chiếu chỉ đọc trong repo app; mỗi thay đổi mã cần gắn với task và phiên bản spec tương ứng.

Điểm bắt đầu:

- [PRD hệ app](./specs/afp-app/docs/specs/PRD.md)
- [Kiến trúc app](./specs/afp-app/docs/specs/architecture.md)
- [Quy trình SpecFlow](./specs/docs/specflow/WORKFLOW.md)
- [`CLAUDE.md`](./CLAUDE.md) — hướng dẫn làm việc trong repo

## 🧭 Lộ trình

| Giai đoạn | Phạm vi |
|---|---|
| GĐ1 | Nền app, đăng nhập và tạo chuyến đi; hoàn thiện luồng lập lịch trình theo đặc tả; bản APK thử |
| GĐ2 | Sáu tính năng GĐ2 |
| GĐ3 | Sáu tính năng GĐ3, gồm phát hành Google Play (closed testing, nộp xin production) |

Chi tiết và cổng nghiệm thu được quản lý trong đặc tả ecosystem tại submodule `specs/`.

## 👋 Đóng góp

- Không push trực tiếp lên `main`; mọi thay đổi đi qua PR.
- Dùng tiền tố `(app)` trong tiêu đề PR.
- Chỉ chỉnh sửa mã và tài liệu thuộc repo app. Submodule `specs/` là chỉ đọc; đề xuất sửa đặc tả qua quy trình của repo `travel-spec`.
- Theo vòng đời task và quy tắc review trong [`CLAUDE.md`](./CLAUDE.md).

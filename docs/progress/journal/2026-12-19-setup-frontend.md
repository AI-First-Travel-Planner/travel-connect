# 2026-12-19 · setup frontend · Cấu hình môi trường và khung Flutter Android

- Ghi nhận: **Chủ dự án chốt** setup frontend theo hai phần: (1) cấu hình Flutter/FVM và restore dependency; (2) tạo kiến trúc frontend Android theo stack hiện hành. Chỉ chạy Android, không mở rộng sang iOS.
- AC (EARS): (1) Khi chạy lệnh theo `.fvmrc`, môi trường dùng đúng Flutter `3.47.9`. (2) Khi restore dependency, `pubspec.lock` không bị đổi ngoài phạm vi setup. (3) Khi tạo kiến trúc frontend, mã giữ feature-first và các lớp `presentation -> state -> domain -> data -> core`, không thêm package ngoài danh sách đã duyệt. (4) Khi xác minh, `flutter analyze` và `flutter test` đều xanh trên Android.
- Kết quả setup: đã bootstrap Flutter/FVM, restore dependency và verify.

- Đã setup: FVM 4.3.2, Flutter `3.47.9` theo `.fvmrc`, Android SDK 36, Build Tools 36.0.0, NDK 28.2.13676358, emulator `travel_connect_dev`.
- Trạng thái repo lúc kiểm tra: nhánh `app/feat/ui-nen-mock` đã có frontend UI v2 đầy đủ; không ghi đè mã đang có, chỉ giữ ledger setup.
- Đã kiểm: `flutter analyze` không lỗi; `flutter test` 248 test xanh; `flutter build apk --flavor dev --debug` tạo `app-dev-debug.apk`; APK cài và chạy trên emulator, process `vn.travelconnect.app.dev` đang tồn tại.


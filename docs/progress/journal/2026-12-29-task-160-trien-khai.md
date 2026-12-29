# 2026-12-29 — TASK-160: vị trí lúc dùng app, nút "Cho phép vị trí" ở RD-47

- Làm theo phiếu PASS lượt năm: seam `lib/core/location/` (`geolocator` 14.2.0), cờ `locationConsentProvider` nối `LaunchStore.locationOn` bằng `LocationConsentSync`, RD-47 hỏi quyền thật, gỡ công tắc báo trễ nền, manifest mở `COARSE`, cấm quyền nền.
- Cách hiểu phiếu: định vị của máy tắt thì `request()` trả `serviceDisabled` ngay, chưa hỏi quyền. Tắt cờ trong lúc đang đọc thì bỏ toạ độ vừa đọc.
- Lỗi tìm thấy khi đọc lại diff: cờ còn bật, quyền bị thu hồi rồi cấp lại thì nhãn kẹt ở "Đang tắt". Đã thêm ca TC-T160-5 và sửa.
- Ngoài mục 12 của phiếu: `test/features/auth/presentation/auth_legal_links_test.dart` bọc thêm `ProviderScope` vì `app.dart` nay cần; không đổi kỳ vọng. `test/core/di/data_overrides_test.dart` thêm một ca.
- Review lượt một: REQUEST CHANGES. Đã sửa: `current()` kiểm quyền và định vị trước khi đọc (plugin tự bật hộp hệ thống), hộp quyền bị huỷ thì quay lại app bấm lại được, thêm test cho hai chỗ nối ở `app.dart`, `data_overrides.dart`.
- Ghi nhận: Sang chốt khi hệ điều hành báo từ chối hẳn: "Snackbar có nút Mở Cài đặt (Recommended)", thay cách tự mở Cài đặt của FR-T160-4. Lý do: plugin báo từ chối hẳn ngay ở lần từ chối thứ hai. Treo hard rule #3 cho hai kỳ vọng `deniedForever` ở TC-T160-4 (`test/privacy_delete_test.dart`). Spec sửa trước (TASK-160 §11 A7, TASK-161 FR-T161-5, design RD-47, RD-60).
- Review lượt ba: mã APPROVE (`55c207f..4e7839c`), thêm hai ca test theo góp ý; spec FAIL. Đã sửa TC-T160-9; còn nhánh `check()` trả từ chối hẳn ở TASK-161, plugin không bao giờ trả giá trị này ở `check()`. Ghi nhận: Sang chốt "Bỏ nhánh này (Recommended)"; đã sửa TASK-161 (§11 A7), design RD-60, ADR-AP-04 mục 3. Kiểm: `test/privacy_delete_test.dart` 38 ca đạt; `test/features/profile`, `test/settings_screen_test.dart` đạt trước khi thêm hai ca; `flutter analyze` sạch trên `lib` và file test sửa.
- Gói kéo theo có ba gói MPL-2.0 (`dbus`, `geoclue`, `gsettings`, phần Linux), ghi ở `docs/tech-stack-deps.md`.
- Ghim `specs/` `6b1ad45` → `8e73696`: dashboard cần phiếu TASK-133, 134, 164, 165; TASK-160.md không đổi.
- Kiểm: `flutter analyze` sạch; test phần thay đổi 462 ca đạt, sau review chạy lại 79 ca của các file sửa, không chạy cả bộ và không đo coverage trên máy (Sang chốt 29/12), để CI; build APK dev debug đạt (`-P kotlin.incremental=false` vì pub cache khác ổ đĩa).
- TC-T160-8: `check-android.sh devDebug` mã 0; mở lại quyền nền, `FOREGROUND_SERVICE_LOCATION`, service plugin thì mã 1.
- Lưu ý cho TASK-162: máy chỉ bật GPS, tắt định vị mạng thì `check()` vẫn `granted` nhưng đọc mức `low` có thể vẫn bật hộp hệ thống (suy luận từ mã plugin, chưa thử máy).
- Còn lại: ghim `specs/` sau khi PR spec merge; TC-T160-9 trên máy thật Android 13+ (không có máy cắm). Bản này chưa lên production trước TASK-162 hoặc TASK-035.

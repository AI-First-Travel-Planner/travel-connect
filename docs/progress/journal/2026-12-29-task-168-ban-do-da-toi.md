# 29/12/2026 · TASK-168 · bản đồ "Đã tới N thành phố" ở RD-08

- Ghi nhận: Sang chốt "thực hiện code UI và nối API backend" cho RD-08 (TASK-112, TASK-168). `/task-review` lượt ba: PASS.
- Làm: chuyển `VisitedMap`, đường biên, bản đồ lớn lên `core/shared/visited_map`; `personVisitedCities` suy từ chuyến công khai; `PersonCitySheet`; bỏ `fetchVisitedCities`. Không thêm route, không thêm package.
- Sửa bản đồ lớn lệch ghim (FR-T168-6, đổi cả RD-36): đường biên và ghim chung mức phóng, nét không dày lên, kéo tới mép thì dừng.
- Thêm ngoài phiếu: nhãn tên vẽ dưới ghim không vào semantics (trước đó trình đọc màn hình đọc tên hai lần). `_tap` trong `person_screen_test.dart` `pump` sau khi cuộn.
- Test đổi đúng theo §11 A1. `flutter analyze` sạch; 379 ca xanh: `test/core/shared/{visited_map,community}`, `test/features/{people,profile}`, `test/me_screen_test.dart`. Coverage đo ở CI (đang tắt).
- Chưa làm: smoke SP-32 trên máy thật với staging.
- Chưa build được APK debug: máy hết RAM, tiến trình Gradle tự tắt (`hs_err`: insufficient memory). Phần đổi chỉ là Dart và ARB; APK của TASK-112 build được cùng ngày.
- Review lượt một: NEEDS-FIX, đã sửa kèm hai ca tái hiện: ẩn bài khi bản đồ lớn đang mở thì ghim và số đổi theo (§6.2); xoay máy giữ điểm ở giữa màn, ghim không trôi ra ngoài.

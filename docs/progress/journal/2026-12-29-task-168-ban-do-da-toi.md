# 29/12/2026 · TASK-168 · bản đồ "Đã tới N thành phố" ở RD-08

- Ghi nhận: Sang chốt "thực hiện code UI và nối API backend" cho RD-08 (TASK-112, TASK-168). `/task-review` lượt ba: PASS.
- Làm: chuyển `VisitedMap`, đường biên, bản đồ lớn lên `core/shared/visited_map`; `personVisitedCities` suy từ chuyến công khai; `PersonCitySheet`; bỏ `fetchVisitedCities`. Không thêm route, không thêm package.
- Sửa bản đồ lớn lệch ghim (FR-T168-6, đổi cả RD-36): đường biên và ghim chung mức phóng, nét không dày lên, kéo tới mép thì dừng.
- Thêm ngoài phiếu: nhãn tên vẽ dưới ghim không vào semantics (trước đó trình đọc màn hình đọc tên hai lần). `_tap` trong `person_screen_test.dart` `pump` sau khi cuộn.
- Test đổi đúng theo §11 A1. `flutter analyze` sạch; ca xanh sau lượt sửa cuối: 53 ở `test/core/shared/visited_map` + `test/features/people`, 206 ở `test/me_screen_test.dart` + `test/features/profile`; `test/core/shared/community` (120) chạy ở commit 1dd86101, lượt sửa không chạm phần này. Coverage đo ở CI (đang tắt).
- Chưa làm: smoke SP-32 trên máy thật với staging.
- APK debug dev build được (hạ bộ nhớ Gradle còn 2G qua `GRADLE_OPTS`, không sửa `gradle.properties`); `check-android.sh devDebug`: quyền và phụ thuộc đạt.
- Review lượt một: NEEDS-FIX, đã sửa kèm hai ca tái hiện: ẩn bài khi bản đồ lớn đang mở thì ghim và số đổi theo (§6.2); xoay máy giữ điểm ở giữa màn, ghim không trôi ra ngoài.
- Review lượt hai: APPROVE. Còn để ngỏ: ẩn chuyến duy nhất từ bản đồ lớn thì bản đồ ghi "0 thành phố", không ghim (phiếu chưa quy định); chặn người đó qua đường bản đồ lớn → chuyến → trang tác giả rồi quay lại thì bản đồ lớn cũ còn ghim (suy từ mã, chưa chạy).

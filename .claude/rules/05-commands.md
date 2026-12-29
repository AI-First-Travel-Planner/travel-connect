# 05-commands.md — Lệnh chuẩn afp-app

> Đúng với `.github/workflows/`. Agent dùng **đúng** các lệnh dưới đây; lệnh chưa có ⇒ hỏi, không tự đoán.
> Phiên bản Flutter ghim ở `.fvmrc`. `gradlew` cần `JAVA_HOME` trỏ JDK 17 trở lên.

| Việc | Lệnh |
|---|---|
| Cài đặt | `flutter pub get --enforce-lockfile` |
| Chạy trên máy thật / giả lập | Đăng nhập luôn qua Firebase + backend staging (Sang chốt 21/12): `flutter run --flavor staging -t lib/main_staging.dart --dart-define-from-file=config/staging.json --dart-define-from-file=config/vietmap.local.json` · bản dev cùng gọi staging cho chuyến đi (TASK-019, Sang chốt 21/12; không còn đọc fixture): `flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/staging.json --dart-define-from-file=config/vietmap.local.json` (khoá bản đồ `VIETMAP_TILE_KEY` trong `config/vietmap.local.json`, không commit; thiếu file thì bỏ cờ thứ hai, app báo "Không tải được bản đồ.", TASK-031) |
| Xem log backend trên máy (dev, staging) | Lắc máy, hoặc giữ lâu góc trên bên phải. Bản prod không có |
| Test trên browser | `flutter test --platform chrome` |
| Test phần thay đổi (trên máy, mọi task) | `flutter test <các thư mục, file test của phần đổi>`, vd `flutter test test/features/<feature>` · xem mục dưới |
| Test toàn bộ + coverage (chỉ khi build để giao hoặc phát hành, và CI) | `flutter test --coverage && bash scripts/ci/check-coverage.sh` |
| Test gọi backend staging thật | `flutter test test/staging --dart-define-from-file=config/staging.json` (không truyền URL thì tự bỏ qua) |
| Lint · phân tích tĩnh | `flutter analyze` |
| Build debug | `flutter build apk --flavor dev --debug` |
| Kiểm manifest và phụ thuộc cấm | `bash scripts/ci/check-android.sh devDebug` (sau khi build) |
| Build release AAB | `flutter build appbundle --flavor prod --release --obfuscate --split-debug-info=build/symbols` |
| Va chạm file giữa task | `bash .claude/skills/_shared/task-collision.sh <NHOM_VIEC> [TASK-NNN]` |
| Bảng kanban cục bộ | `node scripts/kanban/server.mjs` (mở trình duyệt: thêm `open`) · báo/kiểm theo rule 12: `node scripts/kanban/server.mjs report|check TASK-NNN <bước> <công cụ> …` |
| Dashboard nối API | `node scripts/dashboard/build.mjs --open` · kiểm trước khi mở PR (rule 13): `node scripts/dashboard/build.mjs --check` |
| Test bảng kanban | `node --test scripts/kanban/*.test.mjs` |

## Trên máy chỉ chạy test của phần thay đổi

> Sang chốt 29/12/2026, áp dụng mọi task và bug, mọi cỡ; vết ở `docs/progress/journal/2026-12-29-chi-test-phan-thay-doi.md`. Thắng chỉ dẫn "chạy toàn bộ suite" của skill superpowers.

- Chạy: file test vừa thêm hoặc sửa, và `test/features/<feature>` của mỗi tính năng có mã đổi.
- Đổi `lib/core/…`: chạy test cùng phần trong `test/core/…` và test của tính năng mà việc này chạm tới.
- Không chạy `flutter test` cả bộ và không đo coverage trên máy, kể cả trước commit, trước khi mở PR và trước khi merge. `flutter analyze` và build debug trong task giữ như cũ.
- Báo cáo, journal, PR ghi đúng phần đã chạy (lệnh và số ca), không viết "toàn bộ test xanh". Dòng Coverage của PR ghi "đo ở CI"; CI không chạy thì ghi "chưa đo".

> Test trên browser bắt buộc dùng device profile Android thật (ví dụ Pixel 5), mô phỏng đủ viewport, DPR, touch và user agent như máy thật. Không chấp nhận test browser bằng desktop viewport; nếu browser tool không thể đặt device profile thì dừng và báo blocker thay vì coi đó là test đã đạt.

> **Chạy cả bộ chỉ khi build** (Sang chốt 29/12/2026, thay đoạn "Tạm" trước đó): khi build để giao hoặc phát hành (`/deploy`, APK hay AAB giao người khác) thì chạy test toàn bộ + coverage một lần trên đúng commit được build, ghi lệnh và số ca. `flutter build --debug` để kiểm trong task không tính. Merge PR không cần chạy cả bộ, kể cả khi workflow `CI` còn tắt. Vết ở `docs/progress/journal/2026-12-29-test-toan-bo-chi-khi-build.md`.

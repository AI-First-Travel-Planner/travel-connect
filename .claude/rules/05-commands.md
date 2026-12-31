# 05-commands.md — Lệnh chuẩn afp-app

> Đúng với `.github/workflows/`. Agent dùng **đúng** các lệnh dưới đây; lệnh chưa có ⇒ hỏi, không tự đoán.
> Phiên bản Flutter ghim ở `.fvmrc`. `gradlew` cần `JAVA_HOME` trỏ JDK 17 trở lên.

| Việc | Lệnh |
|---|---|
| Cài đặt | `flutter pub get --enforce-lockfile` |
| Chạy trên máy thật / giả lập | Đăng nhập luôn qua Firebase + backend staging (Sang chốt 21/12): `flutter run --flavor staging -t lib/main_staging.dart --dart-define-from-file=config/staging.json --dart-define-from-file=config/vietmap.local.json` · bản dev cùng gọi staging cho chuyến đi (TASK-019, Sang chốt 21/12; không còn đọc fixture): `flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/staging.json --dart-define-from-file=config/vietmap.local.json` (khoá bản đồ `VIETMAP_TILE_KEY` trong `config/vietmap.local.json`, không commit; thiếu file thì bỏ cờ thứ hai, app báo "Không tải được bản đồ.", TASK-031) |
| Xem log backend trên máy (dev, staging) | Lắc máy, hoặc giữ lâu góc trên bên phải. Bản prod không có |
| Test trên browser | `flutter test --platform chrome` |
| Test phần thay đổi (chỉ khi Sang yêu cầu) | `flutter test <các thư mục, file test của phần đổi>`, vd `flutter test test/features/<feature>` · xem mục dưới |
| Test toàn bộ + coverage (bản lên Google Play, và CI) | `flutter test --coverage && bash scripts/ci/check-coverage.sh` |
| Test gọi backend staging thật | `flutter test test/staging --dart-define-from-file=config/staging.json` (không truyền URL thì tự bỏ qua) |
| Lint · phân tích tĩnh | `flutter analyze` |
| Build debug | `flutter build apk --flavor dev --debug` |
| Kiểm manifest và phụ thuộc cấm | `bash scripts/ci/check-android.sh devDebug` (sau khi build) |
| Build release AAB | `flutter build appbundle --flavor prod --release --obfuscate --split-debug-info=build/symbols` |
| Va chạm file giữa task | `bash .claude/skills/_shared/task-collision.sh <NHOM_VIEC> [TASK-NNN]` |
| Bảng kanban cục bộ | `node scripts/kanban/server.mjs` (mở trình duyệt: thêm `open`) · báo/kiểm theo rule 12: `node scripts/kanban/server.mjs report|check TASK-NNN <bước> <công cụ> …` |
| Dashboard nối API | `node scripts/dashboard/build.mjs --open` · kiểm trước khi mở PR (rule 13): `node scripts/dashboard/build.mjs --check` |
| Test bảng kanban | `node --test scripts/kanban/*.test.mjs` |

## Không chạy test trên máy, code xong mở PR luôn

> Sang chốt 31/12/2026, áp dụng mọi phiên, mọi task và bug, mọi cỡ; vết ở `docs/progress/journal/2026-12-31-bo-test-tai-may.md`. Thay hai quyết định 29/12/2026 (chỉ test phần thay đổi; chạy cả bộ khi build). Thắng dòng test ở DoD của rule 04, ở `/implement-task`, `/fix-bug`, `/finish-task` và ở skill superpowers.

- Code xong thì mở PR vào `main`. Không chạy `flutter test` trên máy: không phần thay đổi, không cả bộ, không coverage, kể cả khi build staging. Sang thử trên bản staging.
- PR có xung đột thì gỡ rồi đẩy lại. Merge khi Sang nói.
- Vẫn viết test cùng mã, sửa bug vẫn kèm một test tái hiện (`00-authority` §B). Phần chạy thấy đỏ rồi xanh của hard rule #2 được treo.
- Vẫn chạy như cũ: `flutter analyze`, build debug trong task, `node scripts/dashboard/build.mjs --check`.
- PR, journal, DEPLOYS ghi thẳng "chưa chạy test", để trống ô bằng chứng test, dòng Coverage ghi "chưa đo". Việc chạm đăng nhập, xoá tài khoản, luồng tạo chuyến đi thì nêu rõ rủi ro trong PR.
- Bản lên Google Play vẫn chạy test toàn bộ + coverage một lần trên đúng commit được build, ghi lệnh và số ca, trừ khi Sang chốt khác.

> Test trên browser bắt buộc dùng device profile Android thật (ví dụ Pixel 5), mô phỏng đủ viewport, DPR, touch và user agent như máy thật. Không chấp nhận test browser bằng desktop viewport; nếu browser tool không thể đặt device profile thì dừng và báo blocker thay vì coi đó là test đã đạt.

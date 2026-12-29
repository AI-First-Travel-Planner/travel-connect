# 2026-12-29 — Test toàn bộ chỉ chạy khi build

Ghi nhận: Sang chốt "tắt chạy full test đi, chỉ chạy khi build" → test toàn bộ + coverage chỉ chạy khi build để giao hoặc phát hành; bỏ đoạn "Tạm" (chạy cả bộ trước khi merge lúc CI tắt) ở cuối rule 05.

- "Build" hiểu là bản build để giao hoặc phát hành (`/deploy`). `flutter build --debug` để kiểm trong task không tính.
- Trong task vẫn chạy test của phần thay đổi, `flutter analyze`, build debug.
- Hệ quả: khi workflow `CI` còn tắt, PR merge vào `main` không qua lần chạy cả bộ nào; lỗi ở phần ngoài phạm vi thay đổi tới lúc build mới lộ.
- Sửa: `.claude/rules/05-commands.md`, `.claude/skills/finish-task/SKILL.md`.

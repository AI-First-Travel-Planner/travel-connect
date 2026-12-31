# TASK-186 — đánh giá của mọi người ở RD-06

- Quy trình cỡ L, phiếu PASS `/task-review`. Gọi backend thật, không thêm route ngoài phiếu, không thêm package. Sang gọi `/implement-task TASK-186` trong cùng phiên sau khi TASK-185 merge (treo hard rule #4, rule 00 §C).
- Làm: khối "Đánh giá" trên RD-06 (ba cái mới nhất), màn "Đánh giá" tải tiếp khi cuộn, "Xem thêm" lời dài, ba chấm xem trang và báo cáo người viết.
- Đọc lại: gửi, sửa, xoá, Hoàn tác xong thì danh sách đọc lại (`placeReviewRevisionProvider`); chặn, ẩn xong thì đọc lại cả danh sách và điểm chung theo `hideRevision`. Người vừa chặn mất dòng ngay, máy chủ báo lỗi thì hiện lại.
- Thêm so với phiếu: năm sao lúc bị khoá mờ đi (ghi chú review TASK-184, đã nêu với Sang).
- `BLOCKERS.md` ngoài §12: bỏ chữ "chưa code" ở B-21. Đánh giá vẫn nằm trong B-21, chưa lên track Google Play nào (D1).
- Kiểm (đã gộp `main` `58c02863`): `flutter analyze` sạch; `flutter test test/features/place test/core/shared/community test/core/di test/core/l10n` và 7 file test của màn mở RD-06: 610 ca đạt; `flutter build apk --flavor dev --debug`, `check-android.sh devDebug` đạt; dashboard `--check` mã 0.
- Chưa làm: TC-T186-19 với token staging, SP-49 trên máy thật, coverage.

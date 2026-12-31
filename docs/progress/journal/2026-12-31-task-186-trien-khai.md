# TASK-186 — đánh giá của mọi người ở RD-06

- Quy trình cỡ L, phiếu PASS `/task-review`. Gọi backend thật, không thêm route ngoài phiếu, không thêm package. Sang gọi `/implement-task TASK-186` trong cùng phiên sau khi TASK-185 merge (treo hard rule #4, rule 00 §C).
- Làm: khối "Đánh giá" trên RD-06 (ba cái mới nhất), màn "Đánh giá" tải tiếp khi cuộn, "Xem thêm" lời dài, ba chấm xem trang và báo cáo người viết.
- Đọc lại: gửi, sửa, xoá, Hoàn tác xong thì danh sách đọc lại (`placeReviewRevisionProvider`); chặn, ẩn xong thì đọc lại cả danh sách và điểm chung theo `hideRevision`. Người vừa chặn mất dòng ngay, máy chủ báo lỗi thì hiện lại.
- Thêm so với phiếu §6 luật 5: cả trang không mục nào đọc được thì coi là lỗi, để không nhầm với trang rỗng, tức là đã hết.
- `BLOCKERS.md` ngoài §12: bỏ chữ "chưa code" ở B-21. Đánh giá vẫn nằm trong B-21, chưa lên track Google Play nào (D1).
- Kiểm (đã gộp `main` `58c02863`): `flutter analyze` sạch; `flutter test test/features/place test/core/shared/community test/core/di test/core/l10n` và 7 file test của màn mở RD-06: 610 ca đạt; `flutter build apk --flavor dev --debug`, `check-android.sh devDebug` đạt; dashboard `--check` mã 0.
- Chưa làm: TC-T186-19 với token staging, SP-49 trên máy thật, coverage.
- Review lần 1 (`6e016a57`): REQUEST CHANGES, không có lỗi chặn. Đã sửa: "Thử lại" bị khuất ở màn "Đánh giá" khi chữ 130%; lời bị cắt mà thiếu "Xem thêm" khi máy bật chữ đậm; thêm test chặn khi đang mở màn "Đánh giá"; `isMine` thiếu thì bỏ mục, không coi là của người khác.
- Đã bỏ phần làm mờ năm sao lúc bị khoá: ngoài phiếu và chưa có câu chốt của Sang.
- Review lần 2 (`8d88e01a`, bốn mặt soát): thêm hai điểm nên sửa, đã sửa kèm test đỏ trước.
  - Màn "Đánh giá" bị màn khác che vẫn tự tải nối đuôi tới hết danh sách: `ref.listen` của Riverpod không dừng khi màn bị che, số đo cuộn thì cũ. Đổi sang kiểm trong `build`, chỉ khi màn đang hiện.
  - Trình đọc màn hình gộp tiêu đề, thời gian, lời của cả ba đánh giá thành một câu: tách từng đánh giá, đọc theo thứ tự tên, sao, thời gian, lời.
- Để lại, không chặn: trang sau mà mọi mục đều sai hình dạng thì hiện lỗi và "Thử lại" (máy chủ trả sai contract mới gặp), giống TASK-185.
- Kiểm lại trên `03b2bd6f` (đã gộp `main` có PR #338): `flutter analyze` sạch; cùng lệnh test ở trên, 647 ca đạt.
- Review: APPROVE (lần 3, `dbe4c062`); sau đó chỉ gộp `main`, xung đột ở file chuỗi. Ghi nhận: Sang chốt "đạt hết thì mở PR, merge rồi gửi link".

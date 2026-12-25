# 2026-12-24 · Cộng đồng: RD-60, RD-09, RD-08, RD-10 (TASK-089 đến 093)

Ghi nhận: Sang chốt "RD-60 → RD-09 → RD-08 → RD-10 LÊN TASKS VÀ CODE UI cho các màn sau, có thể mock data với mục tiêu chỉ cần dễ dàng nối backend sau này, mỗi màn một subagent".
Treo: quy ước không giả/mock trong `lib/` (Sang chốt 22/12), chỉ cho bốn màn này · hard rule #4 (nhiều phiếu một phiên, §C). Mỗi phiếu vẫn một commit và một mục ở đây.

## TASK-089 nền
- Model theo schema staging `/v3/api-docs` đọc ngày 24/12; ba cổng dữ liệu, `MockCommunityRepository`, trạng thái dùng chung, `CommunityNavigator`. Đổi sang backend ở `_communityOverrides` trong `data_overrides.dart`.
- Test viết cùng lúc với mã, không có bước đỏ trước (Sang cho gộp ở cỡ M, nhưng bước thấy đỏ bị thiếu).
- Kiểm: `flutter analyze` sạch; `flutter test --no-pub test/core/shared/community test/trip_create_widget_test.dart` 49 qua.
- Dữ liệu mẫu đang chạy ở mọi bản: BLOCKERS B-17. Phần staging thiếu: `cr-drafts/HANDOFF-backend-cong-dong.md`.

## TASK-090 · RD-60 Khám phá
- Ba tab, thẻ bài dùng chung, ẩn và hoàn tác, báo cáo, tải trang tiếp. `test(` e1d09e6 đỏ trước, `feat(` 8d6b1df.
- Khác design: phông chữ, avatar một màu, không có chấm đỏ ở Cộng đồng, tab đầu cố định "Đà Nẵng".

## TASK-091 · RD-09 Bài đăng và bình luận
- Tấm bình luận, bài đầy đủ, gửi bài, thêm nơi vào chuyến. `test(` e3d6780 đỏ trước, `feat(` 227819b, sửa thêm b7586bd.
- Xoá bình luận chỉ gọi máy chủ khi hết giờ Hoàn tác. App bị tắt trong lúc đó thì lệnh xoá mất.

## TASK-092 · RD-08 Trang người khác
- `test(` 834dc58 đỏ trước, `feat(` e716102. Chưa có bản đồ thành phố, đang hiện chip tên.

## TASK-093 · RD-10 Chuyến được chia sẻ
- `test(` 21edb09 đỏ trước, `feat(` 50805c2. Chép xong thì ở lại màn và báo snackbar; page spec RD-10g mở chuyến mới kèm Hoàn tác, chưa làm.
- Ghi "Ước tính" thay "Đã chi", chờ Sang chốt.

## Gộp và review
- Bốn nhánh gộp vào `app/feat/cong-dong-nen`, không xung đột.
- Điều hướng: thêm `openMyTrip`, `openCreateTrip`. Ba kỳ vọng test đổi từ `my-trips` sang `my-trip:…`, `create-trip` vì `my-trips` chỉ là đường tạm lúc lớp điều hướng còn thiếu (page spec RD-08). `openMyTrip` trong app vẫn mở danh sách chuyến tới khi nối backend.
- Review lần 1: không có mục chặn, 9 mục nên sửa; 091 đạt, 089, 090, 092, 093 phải sửa. Đã sửa, mỗi lỗi hành vi có test đỏ trước:
  - RD-10: snackbar ẩn chuyến tự đóng; quay lại sớm không đóng nhầm màn dưới; vừa chép xong không hỏi chép lại.
  - Hết phiên đăng nhập thì bỏ trạng thái cộng đồng của người trước (`communitySessionProvider`).
  - Ẩn, tải lại rồi Hoàn tác thì bài trở lại; bảng tin chỉ tải lại sau khi máy chủ ghi xong.
  - Bỏ chặn khi lệnh chặn chưa xong thì gửi nối tiếp, không báo xong khi chưa gửi.
  - `addPlaceToTrip`, `sendPost`, `inviteToTrip` có `idempotencyKey`; gửi lại giữ khoá, kể cả báo cáo.
- Còn lại, ghi ở handoff: chưa phân trang bình luận gốc (quá 50) và bài của một người.
- Review lần 2 (commit 3ba5f94): 090, 091, 092, 093 đạt; 089 còn một lỗi do lần sửa trước sinh ra: chặn rồi bỏ chặn thì tab Bạn bè hiện lại bài của người đã thôi theo dõi. Đã sửa kèm test, cùng lỗi lượt thích bị kết quả tải cũ xoá, khoá báo cáo giữ qua phiên, tiêu đề Bình luận bị thanh trên che ở RD-10.
- Chưa sửa, khe rất hẹp: bấm Hoàn tác ẩn rồi kéo tải lại ngay thì bài có thể chưa hiện tới lần tải sau; ẩn bài đúng lúc hết phiên thì snackbar có thể hiện ở màn đăng nhập.
- Review lần 3: cả năm phiếu APPROVE. Sửa thêm một mục nhỏ: bài nhiều bình luận thì tiêu đề "Bình luận" không còn bị cuộn khuất (RD-09, RD-10), có test.
- Kiểm: cả bộ 1.458 test qua, 30 bỏ qua (staging thiếu URL hoặc token; một test chỉ chạy trước 23:00), coverage 93,8% (chạy trước mục nhỏ vừa nêu; sau đó chạy lại test RD-09, RD-10: 63 qua). `flutter analyze` sạch. APK `devDebug` build được, `check-android.sh` đạt. Chưa thử trên máy thật.

## Chấm phiếu (`/task-review`) và sửa
- Lần 1: cả năm phiếu BLOCKED. Phiếu thiếu tên file trùng, vượt trần file (089), thiếu nhãn chi phí (093). Mã lệch nguồn ở ba chỗ. Đã sửa, test đỏ trước (0af2270, 3cbdf1e).
- Tách TASK-094 (trạng thái dùng chung, phiên, tấm báo cáo) khỏi TASK-089 để vừa trần 24 file. Mã đã nằm trong các commit `TASK-089`.
- Kỳ vọng test đổi theo nguồn, không đổi để xanh:
  - Báo cáo bài, bình luận: từ hộp thoại xác nhận sang tấm chọn một trong bốn lý do (PRD AC-KP-71.3). Page spec RD-60, 09, 10 còn vẽ hộp thoại, cần sửa theo.
  - Nút "Chép lịch này": từ khoá sang mờ nhưng bấm được, cuộn tới ô thiếu, báo dưới từng ô (MASTER §5).
  - Ba câu "không còn" theo `messageVi` của contract §4 (MASTER §8).
- RD-10 thêm nhãn "Ước tính chưa đủ" khi `costEstimate.isIncomplete` (contract §3.4, MASTER §7).
- Lần 2: 094 BLOCKED (vòng phụ thuộc với 090–092, thiếu bốn file ở §12), năm phiếu kia NEEDS-FIX. Đã sửa phiếu; RD-08 ghi "Tài khoản này đang riêng tư." ở chỗ danh sách bài, không có Thử lại (b20b6d7).
- Lần 3 (24–25/12): cả sáu phiếu PASS. PR phiếu: travel-spec #133.
- Review mã lần 4, 5: cả sáu phiếu APPROVE ở b20b6d7. Lần 4 góp ý và đã sửa ở e81defb: trình đọc màn hình đọc ô thiếu đầu tiên, xoá lỗi máy chủ cũ, test giữ lý do báo cáo đã chọn.
- Chờ Sang chốt: nhãn "Ước tính" (093 Q1) · chép xong ở lại màn (093 Q2) · hoãn bản đồ thành phố (092 Q1) · có báo "Đã bỏ lưu" không (094 Q1).

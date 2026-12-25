# 2026-12-25 · RD-61 thiết kế lại màn chờ AI

## Quyết định
- Ghi nhận: Sang chốt hướng A "ảnh tràn màn" (24/12) → phần trên là ảnh nơi đến, phần dưới là tờ trắng.
- Ghi nhận: Sang chốt "chọn cung đường" (24/12) → tiến trình là cung đường bốn trạm, bỏ kiểu dải sáng.
- Ghi nhận: Sang chốt "giữ câu mới, chốt nút tròn ở góc ảnh" (25/12) → tiêu đề "Đợi mình xếp lịch nhé"; bỏ nút chữ "Thu nhỏ, AI vẫn làm tiếp", thay bằng nút tròn góc trên trái.
- Bốn bước theo `PlanJob.stage`, thay bốn câu cố định. Đã nêu trước khi chốt, không có ý kiến khác.
- Thay thiết kế cảnh trời xanh ở `2026-12-23-rd-61-man-cho-theo-artboard.md` (nhánh `app/tweak/rd-61-man-cho`, phiếu nháp TASK-082). Giữ hai điều đã chốt ở đó: thêm phông Phudu, tự mở RD-62 sau 2,6 giây.
- Ghi nhận: Sang chốt "commit và mở PR design spec, duyệt luôn bản nháp backend" (25/12) → PR travel-spec #134, issue travel-backend #119.
- Không treo hard rule nào: mới sửa design, chưa có mã.

## Căn cứ
- Staging trả `stage` thật, job khoảng 11 giây, hai giai đoạn đầu thường qua trước lần hỏi đầu (`2026-12-22-staging-luong-ai.md`).
- Staging `/v3/api-docs` kiểm 24/12: không có field ảnh cho điểm đến, địa điểm.
- `lib/core/widgets/place_image.dart`: chín nơi có ảnh riêng, nơi khác dùng chung `palms.jpg` (biển Mỹ Khê). RD-61 mới không dùng ảnh chung này, thay bằng cảnh vẽ.

## Kết quả
- Mockup: `spikes/design/rd-61-a-phat-trien.html` (bản chốt), `rd-61-huong-moi.html` (ba hướng ban đầu).
- Spec: worktree `../ts-rd-61`, nhánh `app/design/rd-61-man-cho`: page spec, bản chạy thử `prototype/rd-61.html`, hai ảnh xuất. Commit `71832af`, PR travel-spec #134.
- Handoff ảnh: `docs/progress/cr-drafts/HANDOFF-backend-anh-diem-den.md`, đã gửi thành travel-backend #119.

## Việc tiếp
- Câu "Đã có phương án cho bạn" (khi `optionCount` trống) chưa chốt, hỏi trong PR #134.
- Viết lại phiếu TASK-082 theo page spec mới. Cỡ L: thuộc luồng tạo chuyến đi.

## Chốt khi viết phiếu (25/12)
- Ghi nhận: Sang chốt "xong, đồng ý" → bốn bước theo `PlanJob.stage`; giữ câu "Đã có phương án cho bạn" khi `optionCount` trống.
- Ghi nhận: Sang chốt "đồng ý cả ba, viết hai phiếu đi", gồm:
  1. Tách phiếu: TASK-082 (khung màn, bốn bước, mọi trạng thái) và TASK-098 (ảnh đổi theo bước, cảnh vẽ).
  2. Type B, treo hard rule #3 cho năm thay đổi chữ của màn chờ; danh sách từng dòng ở TASK-082 §11 (B3–B8). B1, B2 đã chốt 23/12.
  3. Sửa chữ AC-AI-19.2, AC-AI-19.4 trong `docs/rd-spec/PRD.md`, làm sau PR #83.
- Ghi nhận: Sang chốt "duyệt, commit và mở PR" → duyệt TASK-082, TASK-098 và các giả định §11; thêm Type B B9 (`options_redo_test.dart`, chờ 1800 ms → 2600 ms), phát hiện khi soát phiếu.
- `/task-review` lần 2: cả hai phiếu PASS.

## Hiện thực TASK-082 (25/12)
- RD-61 theo page spec: ảnh nơi đến, tờ trắng, cung đường bốn trạm theo `PlanJob.stage`, thẻ phương án xoè, lỗi và mất mạng cùng khung. Logic lượt của TASK-021 giữ nguyên.
- Phông `Phudu-Bold.ttf` cắt từ `google/fonts` commit `f509719`; đủ dấu tiếng Việt.
- Lớp tối dưới ảnh neo theo mép dưới, đậm hơn prototype (0,8 thay 0,62): chữ trắng trên 9 ảnh thấp nhất 7,29:1, kể cả khi ảnh co còn 176dp. Tính theo phần trăm chiều cao như prototype thì chỉ còn 3,21:1 ở cỡ đó.
- Chữ "Thử lại" trong băng báo đỏ đổi sang màu trắng, vì màu xanh mặc định khó đọc.
- Type B chỉ sửa đúng các dòng B1–B9 ở phiếu §11.
- Ghi nhận: Sang chốt "Thêm repository giả" → sửa thêm `test/trip_create_widget_test.dart` ngoài mục 12 của phiếu. Ca "nút lên lịch…" trước đây chạy với lượt gửi lỗi mà vẫn xanh vì màn cũ giữ tiêu đề cũ khi lỗi; nay có lượt giả đang chạy, giá trị kỳ vọng giữ nguyên.
- Review lần 1: REQUEST CHANGES, hai lỗi đã sửa kèm test: viền tên lệch phần tô 2,26dp; kiểu thanh trạng thái tô đen cả thanh điều hướng của máy.
- Kiểm sau sửa: `flutter analyze` sạch · `flutter test --coverage` 1417 đạt, 29 bỏ qua · toàn hệ 93,3%, bốn tệp màn chờ 100% ở lần đo trước khi sửa · `flutter build apk --flavor dev --debug` và `check-android.sh devDebug` đạt.
- Còn thiếu: chạy tay một lượt thật trên máy thật, bản staging (phiếu §10), trước `/finish-task`.
- Review lần 2, sau khi sửa: `Review: APPROVE`.

## Đóng TASK-082 (25/12)
- PRD AC-AI-19.2, AC-AI-19.4 đã đổi chữ (PR #92 đã merge), xong Q1 của phiếu.
- Gộp `main` (`ab3ffad`), ghim spec `32f4b62`. Va chạm chỉ ở khối import của `test/trip_create_widget_test.dart`, giữ đủ hai bên.
- Kiểm trên `ab3ffad`: `flutter analyze` sạch · `flutter test --coverage` 1604 đạt, 29 bỏ qua · toàn hệ 94,0%, tạo chuyến đi 96,3% · build APK dev debug và `check-android.sh devDebug` đạt.
- Bốn tệp màn chờ và `plan_step.dart` 100%. `place_image.dart` 26/34 và `bootstrap.dart` 3/9, dưới mức 85% của phiếu: dòng thiếu là mã có từ trước, trừ một dòng gọi `registerLicense` lúc khởi động (hàm này có test riêng).
- Review sau gộp: `Review: APPROVE`.
- Còn thiếu: chạy tay một lượt thật trên máy thật, bản staging (phiếu §10). PR để nháp tới khi có kết quả.

## Hiện thực TASK-098 (25/12)
- Ảnh nơi đến theo bước, đổi nơi mỗi 3,6 giây kèm nhãn, cảnh vẽ bốn thời điểm, thẻ khi xong dùng ảnh của nơi đến.
- Tương phản chữ trắng trên cảnh vẽ, đo từng điểm ảnh ở 360dp, ảnh cao 176 đến 520dp, thấp nhất theo bước 1 · 2 · 3 · 4: dòng phụ 8,09 · 9,12 · 10,25 · 12,16; nhãn tên nơi 8,25 · 6,56 · 10,19 · 6,06 (ngưỡng 4,5).
- Review lần 1: REQUEST CHANGES. Đã sửa kèm test: lượt xong, lỗi hoặc mất mạng giữa lúc mờ ảnh thì pha mờ chạy nốt, không kẹt ở hai ảnh chồng nhau; đổi bước lúc đang lia thì lia tiếp từ góc đang hiện; thêm test qua màn chờ thật; nhãn dùng cỡ 14, quầng trăng 0,1 như prototype.
- Lượt test toàn bộ đầu tiên hỏng `radius_scale_test` (nhãn ghi số bo góc), đã đổi sang `AppMetrics.pill`.
- Review lần 2, sau khi sửa: `Review: APPROVE`.
- Kiểm trên code cuối: `flutter test --coverage` đủ 139 file, chia hai nhóm, cả hai thoát mã 0 · toàn hệ 94,1%, tạo chuyến đi 96,3% · các tệp của phiếu 100%, riêng `planning_backdrop.dart` 113/114 · build APK dev debug và `check-android.sh devDebug` đạt.
- `flutter analyze` toàn dự án còn một cảnh báo ở `planning_backdrop_test.dart` (tên lớp riêng tư), đã đổi tên; phân tích và chạy lại riêng file đó sạch, 25 test đạt.
- Còn thiếu: chạy tay trên máy thật, bản staging (phiếu §10): một chuyến Vũng Tàu, một chuyến hai nơi. PR để nháp tới khi có kết quả.

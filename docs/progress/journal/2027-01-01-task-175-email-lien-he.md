# 01/01/2027 · TASK-175 email liên hệ của tài khoản số điện thoại (RD-39, F-92)

## Soát phiếu
- Contract `account-api` v1.3.1 đã ký, khớp mã Backend `origin/main` (`0e4e8de`) và OpenAPI staging: `PUT`, `DELETE` trả đủ `customToken`, `verificationEmailSent`, `account`.
- `/task-review` lượt hai: BLOCKED ở K (page spec còn vẽ thẻ bo, trong khi RD-39 đã thành danh sách phẳng 31/12) và M (danh sách phiếu trùng file đã cũ). Thêm một chỗ thiếu: màn mở link chia sẻ (TASK-195) chờ mãi nếu chặn đọc tài khoản.
- Ghi nhận: Sang chốt 01/01/2027 cách 1 → dòng "Email liên hệ" là hàng hai dòng, email dưới tên hàng, nhãn "Chưa xác minh" hoặc "Đã xác minh" ở bên phải; chưa có email thì một dòng, bên phải "Chưa có". Không treo luật nào.
- Chấm lại lượt hai: NEEDS-FIX ở F, G, hết BLOCKED. Đã sửa phiếu: phiên được lấy lại khi tấm còn mở (§6 mục 6), câu báo khi chỉ mở lại phiên (mục 4), màn mở link chia sẻ lúc đang gọi `PUT` (mục 3), che khoá `contactEmail` trong bộ lọc log (mục 13), thêm TC-T175-34 đến 38. **Chưa chấm lại lượt ba.**

## Tạm dừng 01/01/2027 (chuyển máy)
- Chưa viết mã app. Chưa chạy `flutter analyze`, build, dashboard `--check`, test nào.
- Phiếu và page spec đã sửa nằm ở travel-spec, nhánh `app/spec/task-175-soat-lai`; submodule `specs/` ở nhánh này vẫn ghim `b6ea455`.
- Bước kế tiếp: chấm lại phiếu (`/task-review TASK-175`), PASS thì `/implement-task TASK-175`, rồi `flutter analyze`, build debug dev, dashboard (J40, RD-39, F-92), review bằng `reviewer`. Sang dặn: không chạy `flutter test`, không tự merge.
- Trùng file, kiểm 01/01: TASK-201 (`lib/app/app.dart`), TASK-034, 040, 042 (`strings.dart`), TASK-162 và PR #396 (`debug_log_redactor_test.dart`). Mã của TASK-230 đến 234 đã vào `main` ở PR #369, ghi theo số cũ TASK-037.
- PR app nhớ bỏ hai chỗ "chờ B-39" ở AC-TK-92.5 trong `docs/rd-spec/PRD.md` (B-39 đã đóng 31/12).
- (Đã chốt, xem mục dưới) Q3 của phiếu: `403 ACCOUNT_NOT_REGISTERED` hiện về trang chào RD-71a, còn TC-T175-20 ghi "ở Đăng nhập". Phiếu giữ nguyên chữ, làm theo cách app đang chạy.

## Chấm lại lượt ba, 01/01/2027
- NEEDS-FIX ở F, G, M; các mục khác đạt, không giá trị AC, TC gốc nào bị đổi.
- F, G: §6 mục 6 đóng tấm khi ô trùng `contactEmail`, mà tấm Đổi vừa mở lại luôn điền sẵn email đang có, nên tấm tự đóng dù chưa bấm gì. Đã giới hạn ở tấm, hộp thoại người dùng đã bấm; thêm TC-T175-39.
- M: `Parallel` thiếu TASK-235 và TASK-192 (PR #397). Đã thêm.
- Ghi nhận: Sang chốt 01/01/2027 (Q3) "Mở thẳng ô đăng nhập" → `403 ACCOUNT_NOT_REGISTERED` giữa phiên mở thẳng trang Đăng nhập thay cho trang chào RD-71a, áp cho mọi loại tài khoản, không có dải hết phiên. Thay phần "về trang chào" của TASK-018 Q7. Không treo luật nào. Đã thêm AC-T175-15, TC-T175-40 và một dòng ở `rd-71-dang-ky-dang-nhap.md`.

## Chấm lượt bốn đến sáu, 01/01/2027
- Lượt bốn, năm NEEDS-FIX ở F, G: tấm xem khi email đã gỡ ở phía sau, lần mở phiên cũ về muộn, bấm nút lúc phía sau đang mở phiên. Đã sửa, thêm TC-T175-41 đến 45.
- Lượt sáu: **PASS**, bản phiếu ở travel-spec `b6f6ef0`. PR travel-spec #315 hết nháp, chờ merge. Merge xong mới ghim `specs/` và viết mã.

## Triển khai, 01/01/2027
- `specs/` ghim `06bc739` (travel-spec #315 đã merge), gộp `main` `bdda17ca`.
- `customToken` chỉ nằm ở `RemoteAuthRepository`, bỏ khi mở được phiên, có lời gọi §2.14 mới hoặc đóng phiên. Điều phối ở `lib/app/contact_email_session.dart`; RD-39 dùng qua `AccountScope.contactEmail`.
- `TravelConnectApp` có thêm tham số `now` (mặc định `DateTime.now`) để test đi cùng đồng hồ giả: mốc 30 giây và 65 phút tính theo giờ thật vì hẹn giờ đứng khi máy ngủ.
- Đóng B-39 ở PRD: bỏ hai ghi chú "chờ B-39" ở AC-TK-92.5. Không đổi nội dung AC.
- Dashboard: gỡ J40, sửa RD-39, F-92. `specs/` mới kéo theo phiếu TASK-197, 235, 236 nên gắn số phiếu vào J51, J48, J45; PR của ba phiếu đó gộp `main` thì giữ bản của mình.
- **Chưa chạy test** (rule 05), coverage chưa đo. Phiên điều phối chạy lần lượt. SP-45 trên máy thật chưa chạy.
- Review: lượt một REQUEST CHANGES (nhịp chờ TC-T175-15, nhãn kẹt "Chưa xác minh" khi lượt lấy lại phiên lỗi, thiếu ca đã xác minh), đã sửa. Lượt hai **APPROVE** ở `1901af0c`.
- Để lại, không chặn: tấm xem bị màn khác che lúc email mất thì có thể mất câu báo; tự bấm lưu lại sau lượt lỗi thì nhãn xác minh đợi tới lần quay lại app; đăng nhập kế tiếp chờ Firebase nếu lần mở phiên trước còn treo (§6 mục 9), cần thử ở SP-45.
- Chạy test lần đầu ở `e1daa49a` (đã gộp main): 6 ca đỏ trong `contact_email_session_test.dart` (TC-T175-20, 22, 24). Nguyên nhân là nhịp chờ của test: chuyển màn dài 450 ms, `_beat` 500 ms chưa đủ để màn cũ được gỡ. Thêm nhịp chờ, không đổi giá trị kỳ vọng, không đổi mã app. **Chưa chạy lại** sau khi sửa.

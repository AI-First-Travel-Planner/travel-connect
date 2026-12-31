# TASK-197: thao tác trên tin nhắn ở RD-03

Ghi nhận: Sang giao phiếu và chốt phạm vi ngày 01/01/2027: trả lời, thả tim, bỏ tim, thu hồi, sao chép. Không làm hoàn tác thu hồi, báo cáo tin (B-27, chờ Backend), gửi ảnh, nơi, tắt thông báo (TASK-198), tin tức thì (TASK-199). Sang dặn: không chạy `flutter test`; chạy `flutter analyze`, build debug dev, `dashboard --check`; review trước khi mở PR; không tự merge.

Ghi nhận: Sang chốt ngày 01/01/2027 "Thêm hộp thoại hỏi lại" trước khi thu hồi (§11 A2), vì thu hồi là xoá hẳn ở cả hai phía mà Backend chưa có hoàn tác. Không treo luật nào: phiếu, page spec, SP-76 đã sửa theo trước khi viết mã. Backend có route hoàn tác thì xem lại.

Ghi nhận: Sang chốt ngày 01/01/2027: TASK-197 giữ số SP-76; TASK-235 lấy SP-77, TASK-236 lấy SP-78, mỗi nhánh tự sửa.

## Đã làm

- Phiếu, page spec RD-03, SP-76 vào `main` của travel-spec (#314); `/task-review` PASS, soát lại sau khi thêm hộp thoại cũng PASS. `specs/` ghim `e4483e4`.
- Test viết và commit trước (`test(TASK-197)`), rồi mã (`feat(TASK-197)`). Theo rule 05 chưa chạy `flutter test`, nên chưa thấy đỏ hay xanh; TC-T197-28 và SP-76 chưa chạy với staging.
- Id tin đã thu hồi gom vào một tập riêng (`_recalled`), kể cả tin gốc chưa tải tới, thay cho cách dò lại danh sách mỗi lần.
- Lượt bù đã báo tin thu hồi xong mà response của lệnh thu hồi mất mạng: tính là đã thu hồi, báo "Đã thu hồi tin nhắn".
- Menu bám theo tin bằng cách so lại chỗ của bong bóng sau mỗi khung hình khi menu mở. Cần xem trên máy thật với bàn phím đang mở (SP-76).
- Dòng trích đậm 85% thay vì 75% như prototype: 75% chữ trắng trên nền `primary` chỉ đạt tương phản khoảng 3,9.

## Kiểm

Trên `075c4fe3` (đã gộp `main`, gồm TASK-192):

- `flutter analyze`: No issues found.
- `flutter build apk --flavor dev --debug`: ra `app-dev-debug.apk`.
- `node scripts/dashboard/build.mjs --check`: thoát mã 0. TASK-236 được ghi vào J45, vì bản `specs/` mới ghim đã có phiếu đó.
- `flutter test`: chưa chạy (rule 05). Coverage: chưa đo.
- Review: lượt một REQUEST CHANGES, một lỗi là thiếu import trong tệp test; lượt hai APPROVE. Đã làm thêm ba góp ý: tải lại cả trang không làm tin vừa thu hồi hiện lại chữ, vòng theo dõi của menu tự dừng khi menu bị gỡ, thêm ca kết quả về muộn và rời màn.

## Còn chờ

- Chạy test, TC-T197-28 (cần token staging) và SP-76 trên hai máy thật.

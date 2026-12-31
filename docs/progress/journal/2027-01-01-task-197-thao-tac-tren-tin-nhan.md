# TASK-197: thao tác trên tin nhắn ở RD-03 (đang dở, bàn giao 01/01/2027)

Ghi nhận: Sang giao phiếu và chốt phạm vi ngày 01/01/2027: trả lời, thả tim, bỏ tim, thu hồi, sao chép. Không làm hoàn tác thu hồi, báo cáo tin (B-27, chờ Backend), gửi ảnh, nơi, tắt thông báo (TASK-198), tin tức thì (TASK-199). Sang dặn: không chạy `flutter test`; chạy `flutter analyze`, build debug dev, `dashboard --check`; review trước khi mở PR; không tự merge.

Ghi nhận: Sang chốt ngày 01/01/2027 "Thêm hộp thoại hỏi lại" trước khi thu hồi (§11 A2), vì thu hồi là xoá hẳn ở cả hai phía mà Backend chưa có hoàn tác. Không treo luật nào: phiếu, page spec, SP-76 đã sửa theo trước khi viết mã. Backend có route hoàn tác thì xem lại.

Ghi nhận: Sang chốt ngày 01/01/2027: TASK-197 giữ số SP-76; TASK-235 lấy SP-77, TASK-236 lấy SP-78, mỗi nhánh tự sửa.

## Đã xong

- Phiếu `TASK-197.md`, page spec RD-03, SP-76: travel-spec PR #314, nhánh `app/spec/task-197` (`fe94b15`, `c0fe092`), chưa merge. `/task-review` lượt một NEEDS-FIX 7 điểm, lượt hai còn một tên trường sai, đã sửa, PASS.
- Đối chiếu mã Backend `0e4e8de` và `/v3/api-docs` của staging: đủ route. Chưa gọi thử bằng tài khoản thật.

## Chưa làm

Chưa có dòng mã hay test nào. Chưa chạy `flutter analyze`, build, `dashboard --check`, chưa review mã. `specs/` chưa ghim commit mới vì PR #314 chưa merge.

## Thiết kế đã chọn, chưa viết

Tệp cần sửa ở §12 của phiếu. Các điểm khó suy ra lại từ phiếu:

- **Đọc tin** (`_toMessage`): tin `recalled` hoặc `hiddenByBlock` thì bỏ `replyTo`, `heartCount`, `isHeartedByMe`. Backend `ChatMessageRepository.recall` không xoá `reply_to_id` nên máy chủ vẫn trả `replyTo`. DTO cần giá trị mặc định cho cả ba khoá: dữ liệu mẫu trong `trip_group_chat_test.dart` không có chúng.
- **Tên trong dòng trích của nhóm:** thêm `members` (mặc định rỗng) vào `ChatThread`, lấy từ `participants` ở `openTripGroup` (hiện đang bỏ).
- **Tim** (`ChatThreadController`): state giữ `hearts` (id tin → ý muốn đang chờ). Tập id đang gọi giữ riêng, để bấm lại sau khi thu hồi hỏng không ra hai lượt gọi chồng. Lượt trước về mới gửi ý mới nhất. Thành công thì cộng hoặc trừ một vào tin nếu chưa phản ánh, giữ `syncSeq`.
- **Thu hồi:** state giữ `recalling`; `recall` trả `Result<void>?`, `null` là kết quả đã bị bỏ, để màn phân biệt với thành công khi báo "Đã thu hồi tin nhắn".
- **Dòng trích theo tin gốc:** làm trong `_sorted` (đổi thành không static), gom id tin đã thu hồi từ cả danh sách và `_held`. Khi ghép tin thì cập nhật luôn tin gốc của tin đang gửi và của thanh trả lời.
- **`_replace`** giữ `hearts`, `recalling`, `replyingTo`; các chỗ tạo state mới khác tự bỏ.
- **Menu** dùng `showMenu` với `positionBuilder`. Bàn phím đóng khi menu mở làm danh sách dịch. Menu nằm nông hơn `Scaffold` trong cây nên được xếp chỗ trước, có thể lấy vị trí cũ của tin; cần so lại vị trí sau mỗi khung hình rồi cho menu xếp lại. Đây là suy luận từ mã SDK, chưa chạy thử.
- **Chọn mục trong menu:** đọc lại tin theo `id` rồi mới làm (§6 quy tắc 8).
- **Hỏi lại khi thu hồi:** dùng `showAppDialog` có sẵn (`destructive: true`), nằm ngoài menu; đọc lại tin theo `id` cả trước khi mở hộp thoại lẫn sau khi bấm "Thu hồi" (§6 quy tắc 8).
- **Snackbar trên ô nhập:** bọc danh sách tin bằng `ScaffoldMessenger` và `Scaffold` riêng.
- **Bong bóng** cần rộng tối thiểu 48: tin một chữ như "Ừ" hẹp hơn vùng chạm.
- **Câu đọc** của tin không trích, không tim phải giữ nguyên: ca cũ so đúng chuỗi "Minh Anh: Đi không?, 08:05".
- **Icon trích dẫn:** `quotes = IconData(0xe660, fontFamily: _regular)`, đã vẽ thử đúng hình.

## Bước kế tiếp

1. Viết test theo §10, commit `test(TASK-197)`, rồi mã, commit `feat(TASK-197)`; sinh lại freezed, json và l10n.
2. `flutter analyze`, build debug dev.
3. Dashboard (`data.mjs`: RD-03, J51, route tim và thu hồi), `CHECKLIST-TINH-NANG.md`, B-27; `dashboard --check`.
4. Review mã, bỏ trạng thái nháp của PR. PR #396 (TASK-187) đang mở cũng sửa ba tệp l10n và `data.mjs`.

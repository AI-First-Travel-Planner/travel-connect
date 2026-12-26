# 2026-12-26 · Màn log mở bằng lắc máy (dev + staging)

- Việc: lắc điện thoại ở bất kỳ màn nào để xem phản hồi backend, lỗi app và console ngay trên máy.
- Nguồn: chép và chỉnh từ `lib/core/debug_log/` của `nexlabhq/hiuh-connect` (nhánh `develop`, đọc 26/12/2026).

## Ghi nhận

- Sang chốt 26/12: "tìm HIUH Connect để xem cách làm tôi muốn làm tương tự", rồi "ok" với bảng khác biệt, rồi "chép đi" → chép mã, chỉnh cho Travel Connect.
- Luật bị treo: hard rule #1 theo `00-authority` §A (AC ở file này thay phiếu FRS). Chỉ màn log này, không áp cho việc khác.
- Không nới: §D (không log token, mật khẩu, email, vị trí), #5 (không thêm package), #8 (qua PR).

## AC (EARS, viết trước khi code)

1. WHEN bản dev hoặc staging đang mở và người dùng lắc máy (từ 2,7g, 2 nhịp trong 500 ms) hoặc giữ lâu góc trên bên phải, THE SYSTEM SHALL mở màn log; đang mở thì không mở chồng.
2. WHEN app gọi backend qua `ApiClient`, THE SYSTEM SHALL ghi một mục gồm phương thức, địa chỉ, mã HTTP, thời gian, header và nội dung hai chiều; lỗi app và `debugPrint` cũng thành mục.
3. BEFORE lưu vào bộ nhớ, THE SYSTEM SHALL che token, mật khẩu, mã OTP, email, số điện thoại, địa chỉ, toạ độ, kể cả trong chữ tự do của console và lỗi.
4. THE SYSTEM SHALL giữ tối đa 500 mục, chỉ trong bộ nhớ, và xoá khi dữ liệu trên máy của tài khoản bị xoá (đăng xuất, xoá tài khoản, đổi tài khoản). Phiên hết hạn giữ log tới lần đăng nhập sau để còn xem được lỗi 401.
5. WHEN người dùng bấm chia sẻ hoặc sao chép, THE SYSTEM SHALL xuất đúng nội dung đã che.
6. THE SYSTEM SHALL không đưa màn log và mã đọc cảm biến vào bản prod (có test chặn).

## Khác bản gốc

- Bỏ iOS, gói `logger`, `package_info_plus`, cờ `bodiesExportable`, lớp chặn chụp màn hình. Console chỉ bắt `debugPrint`.
- Xuất tệp dùng lại `FileExportService` (rule 03 luật 4). Tên bản, số bản lấy qua cầu nối Android.
- Thêm che theo giá trị (email, số điện thoại, JWT, cặp toạ độ) và che cả chữ tự do; bản gốc chỉ che theo khoá.
- `main.dart` là bản prod. Staging chạy bằng `lib/main_staging.dart`; lệnh ở rule 05 và CD staging đổi theo. Chạy staging bằng `main.dart` vẫn được nhưng không có log.
- Chữ trên màn để trong `DebugLogStrings`, không qua ARB: công cụ nội bộ, không vào bản prod.
- Không có design page spec (rule 08): công cụ nội bộ, Sang chốt làm theo HIUH Connect.

## Kết quả

- Review lần 1 (26/12): REQUEST CHANGES, 7 lỗi. Đã sửa 6: che sót đuôi số điện thoại, toạ độ, địa chỉ đứng sau khoá; cách viết số điện thoại; OTP trong chữ tự do; lỗi ghi log làm hỏng lượt gọi; cài log trước Firebase; cầu nối Android bị activity cũ gỡ nhầm.
- Để ngỏ (thấp): tệp đã chia sẻ (đã che) còn ở bộ nhớ tạm tới lần chia sẻ sau, giống tệp PDF của TASK-041.
- Toàn bộ test lần đầu lộ 4 ca đỏ ở `auth_legal_links_test.dart` vì app đòi `ProviderScope`: sửa bằng cách truyền công cụ log qua tham số của `TravelConnectApp`, không đổi giá trị kỳ vọng.
- Máy ảo Android, bản staging release `1.0.0+12`, backend staging thật: lắc mở được màn log; `GET /account/legal` hiện 200, 1487 ms, đủ nội dung trả về. Chưa thử trên máy thật, chưa thử với tài khoản đã đăng nhập.
- Toàn bộ test lần cuối (mã ở `138feed`): 2.157 đạt, 38 bỏ qua, 0 đỏ. Coverage toàn hệ 93,9%, tạo chuyến đi 96,4%, hồ sơ và xoá tài khoản 93,3%.
- Bản prod release build được, không chứa kênh cảm biến lắc máy ở cả Dart lẫn native; bản staging có.
- Review lần 2: APPROVE. Để ngỏ (thấp, chỉ ở chữ tự gõ): vài cách viết số điện thoại lạ (`0084…`, `0901 - 234 - 567`, chữ dính liền số) và số sau của `coordinates: 15.87, 108.32` chưa che; ngày `dd-MM-yyyy HH:mm` bị che nhầm.
- Ghi nhận: Sang chốt 26/12 "deploy staging luon thu lam gi" → phát staging ngay qua PR và CD, bỏ bước thử máy thật trước khi phát.

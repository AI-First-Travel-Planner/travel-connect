# 28/12/2026 — Menu nút giữa thanh dưới và La Cà nổi

Ghi nhận: Sang chốt "ok" cho thiết kế đã trình (phương án A: đủ bốn mục, mục chưa có màn ghi "Sắp có") → làm menu bung từ nút giữa và nút La Cà nổi ở ba tab, treo hard rule #1 (`00-authority` §A), không viết phiếu FRS. Bỏ nút "Hỏi La Cà" ở đầu Trang chủ nên sửa kỳ vọng test liên quan (treo #3, §A, chỉ trong phạm vi thiết kế này). Rule 08: page spec `rd-01-trang-chu.md` cập nhật sau ở travel-spec.

Yêu cầu gốc: ảnh chụp một app khác, "khi bấm vào ô ở giữa navbar cũng phải giống như vậy và thêm mascot ở góc phải như hình để làm AI".

## AC (EARS)

1. Khi chạm nút giữa ở Trang chủ, Khám phá hoặc Tài khoản, app phủ nền tối, đổi nút giữa thành dấu X đúng chỗ cũ và bung bốn mục: Check-in, Thêm chi tiêu, Tham gia chuyến đi, Tạo lịch trình.
2. Khi chạm "Tạo lịch trình", app đóng menu và mở Thông tin chuyến RD-31.
3. Ba mục chưa có màn luôn mờ, ghi "Sắp có", chạm không làm gì; trình đọc màn hình đọc là nút đang tắt.
4. Khi chạm X, nền tối hoặc nút Back, app đóng menu và ở nguyên màn đang xem. Khi máy bật giảm chuyển động, menu hiện và đóng ngay.
5. Ở ba tab đó, La Cà kèm bong bóng chat luôn nằm góc phải ngay trên thanh dưới; chạm thì mở RD-28 hỏi chung. Khi bàn phím mở, La Cà ẩn.
6. Đầu Trang chủ không còn nút "Hỏi La Cà".

## Cách làm

- `lib/app/shell/quick_action_menu.dart`: lớp phủ và bốn mục, trả về mục đã chọn.
- `lib/app/shell/app_tab_bar.dart`: thanh dưới của ba tab, đo chỗ nút giữa rồi mở menu; điều hướng theo mục đã chọn.
- `lib/app/shell/ask_la_ca_button.dart`: La Cà nổi và vị trí đặt.
- `AppBottomNav` giữ nguyên hành vi, chỉ thêm khoá để đo nút giữa.

## Đổi kỳ vọng test

- `test/trip_create_widget_test.dart`: tấm "Kể cho AI, Tự điền thông tin, Nhập mã tham gia" thay bằng menu; "Tạo lịch trình" mở RD-31.
- `test/features/trip_create/home_artboard_test.dart`: AC1, AC2 của nút "Hỏi La Cà" chuyển sang La Cà nổi.
- `test/app/bug_030_theme_switch_test.dart`: chỗ soi màu chuyển từ nút đã bỏ sang viền bong bóng của La Cà; màu kỳ vọng giữ nguyên.

## Còn lại

- Cập nhật page spec `rd-01-trang-chu.md` ở travel-spec (nút giữa, La Cà nổi, bỏ "Hỏi La Cà").
- Trạng thái rỗng, lỗi trong tab đã có La Cà ở giữa màn, nên lúc đó có hai La Cà (DESIGN.md "Một La Cà mỗi màn"). Chờ Sang xem.
- Ba mục "Sắp có": BLOCKERS B-32.

## Review

- Lần 1: REQUEST CHANGES. Đã sửa: Trang chủ và Tài khoản chừa thêm vùng điều hướng hệ thống để La Cà không che nút của mục cuối; thêm test menu, La Cà ở cả ba tab (`test/app/tab_screens_quick_menu_test.dart`, đỏ 3 ca trước khi sửa); đổi mã blocker vì trùng nhánh TASK-030; La Cà dời dần theo snackbar; bỏ focus ô nhập trước khi mở menu.
- Để lại: xoay máy đúng lúc menu đang mở thì dấu X có thể lệch khỏi nút giữa, đóng mở lại là hết.
- Lần 2: APPROVE, với điều kiện toàn bộ suite xanh. Theo góp ý, thêm test mở rồi đóng menu không trả focus về ô kể (đỏ khi bỏ `unfocus()`).

## Kiểm

- `test/app`: 90 test qua trước khi thêm test focus; file `tab_screens_quick_menu_test.dart` sau khi thêm: 8 qua.
- `flutter analyze`: không lỗi (trước khi thêm test focus); `dart analyze` trên file test mới: không lỗi.
- Toàn bộ suite: **chưa chạy xong**, lượt chạy bị dừng khi đã qua 2062 test, chưa có test đỏ. Coverage chưa đo. Chưa thử trên máy thật.

## Gộp `main` (BUG-028)

- Xung đột ở `home_screen.dart`: giữ phần đọc chuyến từ backend của BUG-028, cùng menu và La Cà nổi.
- Sau gộp: 583 test ở các phần bị chạm qua (`test/app`, `test/features/{trip_create,explore}`, luồng tạo chuyến, thanh dưới, Tài khoản, l10n); `flutter analyze` không lỗi.
- Review bản gộp: APPROVE. Mở rồi đóng menu làm Trang chủ đọc lại chuyến như tấm chọn cũ; mất mạng thì khối chuyến chuyển sang lỗi kèm Thử lại. `BUG-028.md` đã chấp nhận, nếu muốn đổi thì làm phiếu riêng.
- Toàn bộ suite, coverage, build APK: chưa chạy xong. Workflow `CI` đang tắt nên PR #183 không có check, phải chạy ở máy trước khi merge.

## Sau merge (28/12)

- PR #183 đã vào `main` (`19d47cae`) khi chưa có CI và chưa chạy xong toàn bộ suite.
- Kiểm trên `main` tại `3ad9b999` (đã gồm #184, #185): `flutter analyze` sạch; 763/763 test qua ở `test/app`, `test/features/{trip_create,explore,map,notifications}` và tám file test màn ở `test/`.
- Còn lại: toàn bộ suite, coverage, build APK, thử trên máy thật.

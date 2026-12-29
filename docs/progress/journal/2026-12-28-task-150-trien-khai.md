# 28/12/2026 · TASK-150 · Chuông Trang chủ, số chưa đọc từ máy chủ (triển khai)

- Phiếu `afp-app/docs/specs/tasks/TASK-150.md` (spec `4eca125`, nay ghim `97f1a3f`), `/task-review` vòng 3 PASS. TASK-149 (blocks) đã merge ở PR #185. Quy trình cỡ L: commit `test(TASK-150)` trước `feat(TASK-150)`.
- Ghi nhận: Sang chốt "TASK-150" (sau khi TASK-149 merge, được hỏi bước tiếp) → làm TASK-150 trong cùng phiên, treo hard rule #4 (`00-authority` §C). Commit và journal riêng.
- `test(TASK-150)` `56049a03`: đỏ vì chưa có `UnreadCountController`, `unreadCountControllerProvider`, `fetchUnreadCount` (`flutter analyze` báo lỗi biên dịch ở 5 file test).
- Mã: §2.4 ở `NotificationApi`, `NotificationRepository`; `unread_count_controller.dart` (không autoDispose, tắt tự thử lại, mọi lỗi cho `AsyncData(null)`, số lượt bỏ kết quả cũ, chặn gọi chồng); RD-05 gọi `set(unreadCount)` sau §2.2, §2.3; chuông Trang chủ cộng số máy chủ với dòng tính trên máy, quá 99 thì "99+"; gọi lại khi quay về từ RD-05 và khi `resumed` (`AppLifecycleListener` ở `HomeScreen`); `_endSession` dọn số sau khung hình với mọi `keepData`.
- Khác chữ của phiếu (việc cơ học, không đổi kết quả): FR-T150-5 ghi `HomeScreen` là `StatefulWidget`, phải gọi qua `ProviderScope.containerOf`. BUG-028 (PR #181) đã đổi màn này sang `ConsumerStatefulWidget`, nên gọi bằng `ref.read` trực tiếp.
- `build()` cũng bỏ kết quả nếu `set()` tới trong lúc chờ lần đọc đầu (thêm ca test), cùng lý do với §6.5.
- `flutter analyze` sạch.
- Review lần 1: REQUEST CHANGES.
  - Chặn (AC-T150-7): sau khi dọn ở `_endSession` rồi dựng lại, riverpod giữ giá trị cũ lúc đang tải, nên chuông của tài khoản mới hiện số của tài khoản trước tới khi §2.4 trả về. Phiếu FR-T150-4 có hai câu vênh nhau: "đang tải hoặc lỗi thì tính 0" và "đọc `value ?? 0`"; sửa theo câu đầu.
    - Đã sửa ở `HomeScreen._serverUnread`: đang tải thì 0. Lúc gọi lại vẫn giữ số cũ, vì `refresh()`, `set()` không đặt đang tải.
    - Thêm ca "đọc lại sau khi dọn…": đỏ trước khi sửa (`Actual: '4'`).
  - Nhỏ, giữ nguyên:
    - ca 11b lấy số lời gọi trước `_resume` nên kiểm số lời gọi hơi lỏng; ca vẫn chặn được lỗi nhờ kiểm chuông "1";
    - hai controller import vòng nhau để lấy `notificationRepositoryProvider`; Dart cho phép. Tách provider ra file riêng là việc ngoài §12.
- Review lần 2: APPROVE.
  - Ca mới gọi `invalidate` khi Trang chủ còn trong cây, không đi qua `_endSession`. Phần sửa nằm ở tầng hiển thị nên vẫn che được; giữ nguyên.
  - Việc còn mở: phiếu TASK-150 FR-T150-4 (`TASK-150.md` dòng 58 và 60) vẫn còn hai câu vênh nhau. Cần sửa ở travel-spec thành "đang tải hoặc lỗi thì tính 0", để phiên sau không đọc câu "`value ?? 0`" rồi sửa mã ngược lại. Đã sửa ở travel-spec PR #221 (29/12), cùng SP-34 trong TEST_PLAN.

## 29/12/2026 · gộp `main`, review lại

- Gộp `main` (`42af436d`), spec ghim `61eb94c`. Xung đột duy nhất ở `_host` của `test/trip_create_widget_test.dart`: giữ cả phần TASK-150 và TASK-161.
- Review lần 3 (sau khi gộp): REQUEST CHANGES. Test tái hiện ở `875c691b` (hai ca đỏ), sửa ở `26ab9091`:
  - phản hồi đọc hết về lúc RD-05 đang đóng sau khi phiên hết hạn thì đặt lại số của tài khoản cũ, B đăng nhập thấy số của A ⇒ dọn thêm ở `_signIn`;
  - `refresh()` khi `build()` còn chờ thì gọi chồng, số cũ có thể đè số mới ⇒ `build()` cũng giữ cờ đang gọi;
  - thiếu ca cho phép cộng số máy chủ và số trên máy ⇒ thêm 3 + 1 = "4", 99 + 1 = "99+" (mã vốn đúng).
- Review lần 4: APPROVE.
- Kiểm trên `26ab9091`: `flutter test` phần thay đổi 684 ca xanh (`test/features/trip_create` 389; `test/core/shared/notifications`, `test/features/notifications`, `test/app` và sáu file dựng Trang chủ của TC-T150-12: 295) · `flutter analyze` sạch · `flutter build apk --flavor dev --debug` đạt, `check-android.sh devDebug` đạt.
- Chưa làm: ca staging TC-T150-13 (cần `STAGING_ID_TOKEN`), smoke bốn bước trên máy thật (§10, nay là SP-34).
- Test toàn bộ tại máy trước khi merge (rule 05, CI đang tắt), trên `cd7c8c3c` đã gộp `main` `42af436d`: chạy `flutter test --coverage` thành hai nửa số file rồi gộp lcov, 3.354 ca xanh, 66 ca bỏ qua, 0 đỏ. `check-coverage.sh`: toàn hệ 94,1% · tạo chuyến đi 96,5% · hồ sơ và xoá tài khoản 94,8%. PR mã #226.

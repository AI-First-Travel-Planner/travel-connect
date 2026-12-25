# 2026-12-25 — TASK-015 · Đăng xuất thật (cỡ L: chạm phiên, token)

- Ghi nhận: Sang chốt làm TASK-015 trước TASK-102; duyệt Q1 (báo thay đổi chưa gửi để F-13), Q2 (bản dev đăng xuất thật), Q3 (hết phiên thì giữ dữ liệu nếu đăng nhập lại cùng email) và hai câu mới ở hộp chờ. Không treo luật nào.
- Đăng xuất gọi `POST /account/sign-out` tối đa 5 giây, đóng Firebase rồi mới dọn máy. Máy chủ không trả lời vẫn đăng xuất trên máy; Firebase không đóng được thì ở lại Cài đặt.
- Đăng xuất, xoá tài khoản và hết phiên dùng chung một cờ: yêu cầu cũ về 401 không còn gây câu "hết hạn" nhầm.
- Đổi tài khoản thì thay `AppState`, bỏ lượt AI đang chạy và các lần lưu chưa rõ của tài khoản cũ.
- Màn Xoá tài khoản: đang thử lại thì không rời màn được, vì rời đi là mất kết quả xoá.

## Kiểm thử và review trước PR (26/12, sau khi gộp `main` fe5a92c)

- `flutter analyze` sạch · `flutter test --coverage` 1867 đạt, 33 bỏ qua · coverage toàn hệ 94,2%, `trip_create` 96,5%, `profile` 93,9%.
- Build APK dev debug và `check-android.sh devDebug` đạt.
- Staging: `POST /account/sign-out` không token trả `401`. Ca có token chưa chạy (thiếu `STAGING_SIGN_OUT_TOKEN`).
- Chưa làm: thử tay TC-05 trên máy, SP-22, ảnh RD-39o, 39p, 71f, build release.
- Review: APPROVE, không có điểm chặn.
- `e9a6896` gộp test và code trong một `feat(`: ở cấp task thì test `bbb3215` đứng trước, nhưng các hành vi thêm ở commit này không có commit test đỏ riêng.

Điểm review để lại, chưa sửa:

- RD-18 (`add_to_itinerary_sheet.dart:571`, `day_plan_view.dart:166`): lần lưu chưa rõ về muộn sau đăng xuất vẫn có thể ghi bản ghi của người trước vào `itineraryNoticeProvider` (đọc mã, chưa tái hiện). Hai file ngoài §12.
- Chưa có test cho việc làm mới `tripManageRepositoryProvider`, `tripDeletionControllerProvider` và cho trạng thái gửi email sau khi đăng xuất thất bại.

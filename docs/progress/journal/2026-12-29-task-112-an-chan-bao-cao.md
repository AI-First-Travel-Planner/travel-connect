# 29/12/2026 · TASK-112 · ẩn, chặn, báo cáo nối staging

- Ghi nhận: Sang chốt "thực hiện code UI và nối API backend" cho RD-08 (TASK-112, TASK-168). Mỗi phiếu một nhánh, một commit riêng (rule 11 §C).
- Làm: `SafetyApi`, `RemoteSafetyRepository`, đổi cổng `safetyRepositoryProvider` ở `data_overrides.dart`. Bốn route `community-api` v0.1.3 §2.3, §2.4. Không đổi giao diện, không thêm package, không log.
- Kiểm: `flutter analyze` không cảnh báo; `flutter test test/core/shared/community test/features/{people,post,shared_trip,explore,profile}` 467 ca xanh. Coverage đo ở CI (đang tắt).
- Chưa làm: smoke trên máy thật (ẩn một bài rồi Hoàn tác, báo cáo một bài); ca staging TC-T112-11 bỏ qua vì không có `STAGING_ID_TOKEN`.
- Review: NEEDS-FIX. Bốn route, body, khoá, gắn provider đúng contract. Ba điểm ở mã sẵn có, ngoài Files của phiếu, chưa sửa:
  1. RD-10 còn đọc kho mẫu tới khi TASK-113 (PR #222) vào `main`; mở chuyến mẫu từ Tìm (dev, staging) rồi ẩn, báo cáo sẽ gửi id mẫu lên staging. Merge sau PR #222.
  2. Rời màn lúc đang gửi ẩn, chặn, báo cáo mà gửi hỏng thì không có snackbar (`person_screen.dart`, `shared_trip_screen.dart`, `post_sheets.dart`). Trái §4, §7.
  3. Chặn ở RD-08 rồi bỏ chặn ở RD-47: trạng thái trong phiên vẫn ghi đã chặn tới khi đăng nhập lại (`blocked_people_controller.dart`).
- Chạy cả bộ một lượt ở `cab43e17` (`flutter test --coverage`): 3342 ca xanh, 66 bỏ qua, 1 đỏ ở `test/app/sample_overrides_test.dart`; coverage toàn hệ 94,1%, tạo chuyến đi 96,5%, hồ sơ và xoá tài khoản 94,8%.
- Ca đỏ do phiếu này: ca chặn người mẫu qua `setBlocked`, nay đi staging. Sửa cách dựng trạng thái, giữ giá trị mong đợi (`9ce545b1`, file ngoài §12); chạy lại file đó 8/8 xanh, chưa review lại.
- Không chạy lại cả bộ: phiên điều phối chuyển lời Sang chốt 29/12 "tắt chạy full test đi, chỉ chạy khi build"; bản sửa rule 05 chưa commit.
- Gộp `main` b2968c5e (đã có TASK-113 ở PR #222, TASK-150): xung đột ở `data_overrides.dart`, checklist, dashboard, giữ cả hai phía. Điểm 1 của review hết hiệu lực cho màn RD-10; gỡ `_communityMock` vì không cổng nào còn dùng.
- Kiểm trên cây đã gộp: `flutter analyze` sạch; `flutter test test/core/shared/community test/app test/features/{people,post,shared_trip,explore,profile}` 600 ca xanh; `build.mjs --check` mã 0. Không chạy cả bộ (rule 05).
- Review lại sau khi gộp (`9827c2bf`, gồm `9ce545b1`): APPROVE. Điểm 2, 3 tách thành BUG-037, BUG-038, sửa trước khi phát hành Play. `community_session_test.dart` ca TC-T108-12 nay không còn cổng mẫu để kiểm, dọn cùng B-16.
- Gộp thêm `main` a701307b (TASK-168, PR #225): chỉ xung đột chữ RD-08 ở checklist và dashboard.

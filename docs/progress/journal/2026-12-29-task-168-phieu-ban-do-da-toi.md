# 29/12/2026 · TASK-168 · phiếu bản đồ "Đã tới N thành phố" ở RD-08

- Ghi nhận: Sang chốt "đồng ý, chuyển VisitedMap lên core và viết phiếu đi" (29/12) → chuyển `VisitedMap` từ `features/profile` lên `core`, viết phiếu dựng bản đồ ở RD-08 từ các chuyến công khai. Trả lời TASK-092 §11 Q1. Không treo luật nào: việc chuyển mã nằm trong phiếu, làm sau khi phiếu được duyệt.
- Lý do: RD-08 khác prototype. Sổ ghi "thành phố đã tới chờ backend", nhưng danh sách chuyến của một người (TASK-111) đã có tên điểm đến, và toạ độ có sẵn trong danh mục của app như Trang cá nhân đang dùng.
- Phiếu đi cỡ L: 24 file, đổi hai kỳ vọng của test cũ (Type B, TASK-168 §11 A1), Sang đã duyệt.
- Lộ ra khi soát phiếu: bản đồ lớn ở Trang cá nhân (RD-36) đang vẽ lệch ghim, phóng to thì ghim rời đất liền (`visited_map.dart`: đường biên theo `scale`, ghim theo `zoom * scale`). Sửa trong TASK-168 (§11 Q2).
- Tách ra, chưa có phiếu: màu nền ảnh đại diện theo người. Prototype có ba cặp màu, MASTER chưa có token, widget dùng chung ở nhiều màn, nên cần sửa design trước (rule 08).
- Vẫn chờ backend: chuyến đi cùng, bài check-in của một người, ảnh chuyến, ảnh đại diện (B-22), mời vào chuyến; nhắn tin (B-27). Ẩn, chặn, báo cáo: TASK-112 chưa code.
- Ghi nhận: Sang chốt "đồng ý, sửa luôn bản đồ lớn, duyệt test, mở PR đi" (29/12) → sửa bản đồ lớn trong TASK-168 (RD-36 đổi theo); đổi hai kỳ vọng ở `person_screen_test.dart`, `remote_people_repository_test.dart` và khung dựng một ca ở `person_sheets_test.dart`. Treo hard rule #3 cho đúng các dòng ở TASK-168 §11 A1.
- Soát phiếu: lượt một, lượt hai NEEDS-FIX, đã sửa hết và đối chiếu lại từng dòng; chưa chạy lượt ba.
- Phiếu đã merge (travel-spec PR #215), `specs/` ghim `61eb94c`. Còn lại: soát phiếu đạt PASS rồi mới `/implement-task TASK-168`.
- Đổi số: phiếu soạn với số TASK-166, nhưng số đó đã vào `main` cho phiếu đổi chỗ ở (travel-spec PR #214), TASK-167 đang dùng cho hồ sơ công khai ⇒ thành TASK-168. Commit đầu của PR #215 vẫn ghi `spec(TASK-166)` vì đã push, không force-push.

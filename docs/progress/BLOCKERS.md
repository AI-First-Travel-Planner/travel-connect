# BLOCKERS — afp-app

> Hook SessionStart in 30 dòng đầu file này mỗi phiên — giữ mục **đang mở** ở trên. Một dòng ≤ 200 ký tự.
> Nhãn: **A** code · **B** spec sai/thiếu · **EXT** chờ bên ngoài · **DEC** chờ quyết định.

| ID | Nhãn | Ngày | Vấn đề | Chặn | Chủ | Trạng thái |
|---|---|---|---|---|---|---|
| B-23 | DEC | 26/12 | RD-06 (TASK-114) ẩn ba liên kết ngoài (Chỉ đường, trang nhà cung cấp, nguồn bài giới thiệu) và chưa có bản đồ nhỏ; cần phiếu `url_launcher` (Sang duyệt package) và phiếu ghim Mapbox | Liên kết ngoài, bản đồ ở RD-06 | Sang | Mở · Sang chốt 26/12, journal `2026-12-26-task-114-chi-tiet-dia-diem.md` |
| B-22 | EXT | 26/12 | Staging chưa có route đổi, bỏ ảnh đại diện và field `avatar`. Handoff: `cr-drafts/HANDOFF-backend-anh-dai-dien.md` | Đổi ảnh ở RD-36 (AC-KP-68.5) | Sang + Backend | Mở · travel-backend issue #141 |
| B-21 | DEC | 26/12 | Bình luận mở cả 3 bản (TASK-110) trái `community-api` §1.3 tới khi có CR hoặc contract quản trị (ESC-006) | Mọi track Google Play | Sang | Mở · không đóng cùng B-17 |
| B-20 | EXT | 26/12 | Staging chưa lưu được nơi tự nhập, nơi ghim. Handoff: `cr-drafts/HANDOFF-backend-lich-trinh-rd.md` | TASK-033, 107 | Sang + Backend | Mở · travel-backend issue #117 · 26/12 Sang chốt merge TASK-033 trước, handoff Backend xử lý sau; ca staging TC-26 đỏ tới khi có route |
| B-19 | EXT | 25/12 | Staging chưa có góp ý, bốn công tắc thông báo, lời mời và yêu cầu, ghi nhớ La Cà, đóng góp địa điểm. Handoff: `cr-drafts/HANDOFF-backend-cai-dat.md` | Các dòng bị ẩn ở RD-39, RD-47 | Sang + Backend | Mở · chờ Sang duyệt handoff |
| B-18 | EXT | 25/12 | ESCALATION: `itinerary-api.md` §3.8 `categories[]` thiếu từng khoản và số khoản thiếu; `DiningOption` thiếu khoảng cách tới nơi trong ngày | AC-LT-33.2 (RD-64), dòng quán (TASK-096) | Sang + Backend | Mở · TASK-095 §11 G1 |
| B-17 | DEC | 24/12 | Cộng đồng (RD-60, 09, 08, 10) dùng bài mẫu. Nối ở TASK-108→113; điều kiện bình luận xem B-21 | Phát hành Play | Sang | Mở · journal 26/12 |
| B-16 | A | 24/12 | `lib/` còn 6 file dữ liệu giả: 4 file `fake_*` (chỉ test dùng) và `lib/core/mock/` (`trip_list_controller.dart` còn đọc `mock_scenario.dart`). Fake chỉ được nằm trong `test/` | Quy ước không giả/mock trong app | Sang | Mở · chờ chốt nhánh dọn riêng |
| B-14 | EXT | 23/12 | Staging chưa có `POST /trip/trips/from-narrative` (trip.md §2.3); kiểm `/v3/api-docs` 23/12 | Tạo chuyến từ câu kể, Trang chủ RD-01 | Sang + Backend | Mở · journal `2026-12-23-egm-drift-report-chuyen-di.md` · travel-backend issue #116 |
| B-13 | EXT | 23/12 | Backend chưa có field `note`, `budgetVnd`, `backup`, `kind`… của hoạt động và route sửa từng thao tác (RD `itinerary.md` §2.4–2.8, §2.19). Handoff: `cr-drafts/HANDOFF-backend-lich-trinh-rd.md`; cần thêm dòng ESC ở travel-spec | Sửa lịch trình thật (plan 1.2), RD-57c/f/h | Sang + Backend TL | Mở · travel-backend issue #114 |
| B-11 | DEC | 22/12 | Thành viên, vai trò chuyến (`collab.md` §2.1) nằm ở `lib/features/trip_collab/` (TASK-037); RD-22 cần dùng chung ⇒ phải chuyển lên `lib/core/shared/trip_members/` | "Bạn" ở RD-22, ẩn nút cho Người xem (TASK-045 Q1, 046 Q2, 047 Q1) | Sang | Mở · cần quyết khi viết lại TASK-037 hoặc phiếu riêng |
| B-10 | DEC | 22/12 | Hai lối vào RD-22 chưa phiếu nào nhận: mục "Chi tiêu" ở menu nút cộng RD-63l (`day_plan_view.dart`, TASK-032 sở hữu) và "Ghi vào Chi tiêu" ở RD-50m (phiếu RD-50 chờ package camera) | Ghi chi từ lịch trình, từ check-in | Sang | Mở · cấp số khi viết phiếu (TASK-045 §11 Q6) |
| B-09 | DEC | 22/12 | AC-CD-54.3 phần "Đặt ngân sách cả chuyến" (`trip.md` §2.5 PATCH `spendingBudgetVnd`) chưa phiếu nào nhận; TASK-045 chỉ làm phần hiện ngân sách. Cần viết phiếu, cấp số lúc viết | Nút "Đặt ngân sách" ở RD-22 | Sang | Mở · Sang chốt 22/12 ghi ở đây + TASK-045 §11 |
| B-08 | B | 22/12 | ESCALATION: `expense.md` §2.9/§3.4 `WalletTrip` thiếu `spendingBudgetVnd`; Ví (RD-22l) không hiện "/ ngân sách", thanh tiến độ. Đề xuất thêm field nullable | Ví đúng design (TASK-048 §11 Q1) | Sang + Backend | Mở · cần CR contract · travel-backend issue #118 |
| B-07 | A | 22/12 | Đăng xuất (RD-39) chỉ dọn trạng thái trên máy, chưa gọi `POST /account/sign-out`, chưa đóng phiên Firebase | TASK-015 | Sang | Mở · 25/12: mã xong ở TASK-015; đóng khi thử tay với tài khoản thật (TC-05, SP-22) |
| B-02 | EXT | 23/10 | Tài khoản Play Console + ≥12 người thử (ADR-E08, OQ-02) | Mở closed testing (GĐ3) | Chủ dự án + Mobile TL | Mở · hạn chậm nhất 26/11/2026 (28/10: sang GĐ3) |
| B-05 | DEC | 27/10 | Chưa thấy kết quả spike ADR-E01 (Flutter, bản release obfuscate trên Android 8 và 15/16, soi merged manifest) | Dựng khung app, bản APK thử | Mobile TL | Mở · hạn trước khi dựng khung app |
| B-06 | B | 11/12 | `place-api` chưa có field ảnh địa điểm; mockup SCR-16 (phương án A) cần ảnh từng nơi. Chưa có thì hiện ô biểu tượng | Ảnh trong lịch trình | Chủ dự án + Backend | Mở · cần CR contract · travel-backend issue #117 |
| B-03 | DEC | 23/10 | Đăng nhập Google chờ ADR-E06 (`Proposed`, chờ spike); bản đồ ADR-E05 đã Accepted 26/10 | FL-01 | Mobile TL | Đóng 25/12 · ADR-E06 `Accepted` 23/12, đăng nhập Google đã ở `main` (`firebase_identity_client.dart`) |
| B-04 | DEC | 23/10 | Rule 02 đã điền (E01, E05); rule 03, 05 còn `<điền>` (cây `lib/`, lệnh Flutter) | Audit harness | Mobile TL | Đóng 25/12 · rule 03, 05 không còn `<điền>`; bảng feature ở rule 03 vẫn chờ Mobile TL xác nhận |
| B-15 | EXT | 23/12 | Staging chưa có `POST /planner/plan-jobs/{jobId}/cancel` (plan.md §2.3); kiểm `/v3/api-docs` 23/12 | Nút Huỷ ở màn chờ RD-61 | Sang + Backend | Đóng 24/12 · Sang chốt không làm nút Huỷ, giữ DX-03 |
| B-01 | DEC | 23/10 | Stack app chưa chốt (ADR-E01) | Mọi task code | Mobile TL | Đóng 26/10 · ADR-E01 `Accepted` (Sang duyệt) |

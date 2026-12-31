# 2026-12-31 · Nối Đi cùng nhau (RD-13) với backend

- Ghi nhận: Sang chốt "kiem tra nhanh main travel-backend lai lan nua, backend da them nhieu roi, co cai nao thi noi api cai do cho anh" → nối phần đi cùng nhau đã có trong contract đã ký. Treo #1 (theo `00-authority` §A: AC ghi ở đây, phiếu TASK-037 cũ không viết lại). Số phiếu giữ TASK-037, contract nháp trong phiếu đó hết hiệu lực.
- B-11: thành viên, vai trò chuyến đặt ở `lib/core/shared/trip_members/` để RD-22 dùng chung; màn ở `lib/features/trip_collab/`.

## Nguồn

Đọc từ `travel-spec` nhánh `main`, commit fc9180f. PR ghim bac510a; bốn contract và hai page spec RD-13, RD-05 không đổi giữa hai commit, RD-11 đổi một dòng ngoài phần này.

| Nguồn | Phiên bản, mục |
|---|---|
| `afp-ecosystem/api-contracts/collab-api.md` | v0.1, §1.2 đến §4 |
| `afp-ecosystem/api-contracts/trip-api.md` | v0.6: `myRole`, `memberCount` ở §3.4, §3.5; §2.5 sửa `travelerCount` |
| `afp-ecosystem/api-contracts/notification-api.md` | v0.3: ba loại `trip.*`, ba `target.kind` ở §3.2 |
| `afp-ecosystem/api-contracts/chat-api.md` | v0.3: §1.5, §2.12 mở nhóm của chuyến |
| `afp-design/app/pages/rd-13-di-cung-nhau.md` | tab Thành viên, màn Tham gia chuyến đi |
| `afp-design/app/pages/rd-05-thong-bao.md`, `rd-11-chuyen-di-cua-toi.md` | thẻ Lời mời, Yêu cầu; rời chuyến, quản lý chuyến |
| `spikes/design/man-13.js` | chữ của phần Vai trò, câu báo, tấm chờ đồng ý |

## AC

1. WHEN mở Thành viên từ menu lịch trình (RD-63) hoặc Quản lý chuyến đi (RD-11d) THE SYSTEM SHALL đọc `GET /trips/{id}/members` và hiện "Bạn" ở dòng đầu, người khác kèm vai trò và "@tên" hoặc "Chưa có tài khoản"; đang tải, lỗi, mất mạng có trạng thái riêng kèm Thử lại; chỉ có mình thì hiện "Rủ thêm người đi cùng".
2. WHILE người dùng không phải Trưởng nhóm THE SYSTEM SHALL không hiện nút thêm người, khối xin vào, mục Đã mời, nút đổi vai trò, đưa ra, chuyển quyền, tính lại số người.
3. WHEN Trưởng nhóm mời một người từ danh sách đang theo dõi hoặc đúng tên người dùng THE SYSTEM SHALL gửi `POST …/invitations` với vai trò đã chọn (mặc định Người xem) và hiện "Đã mời"; gửi lại sau lỗi giữ nguyên `Idempotency-Key`; không thấy người thì ghi "Không tìm thấy người này".
4. WHEN Trưởng nhóm bấm một lời mời THE SYSTEM SHALL cho nhắc lại, mời lại, thu hồi hoặc xoá khỏi danh sách.
5. WHEN mở "Mời bằng mã" THE SYSTEM SHALL hiện mã của máy chủ; "Sao chép" chép mã; "Gửi mã" mở bảng chia sẻ; "Đổi mã khác" lấy mã mới và báo "Mã cũ không dùng được nữa".
6. WHEN thêm người chưa có tài khoản mà trùng tên THE SYSTEM SHALL báo "Đã có người tên này" và giữ chữ đã gõ.
7. WHEN Trưởng nhóm chọn Người sửa hoặc Người xem cho một thành viên THE SYSTEM SHALL gửi `PATCH …/members/{id}` và báo "{tên} giờ là …"; WHEN xác nhận đưa ra hoặc chuyển quyền THE SYSTEM SHALL gọi đúng route và cập nhật danh sách.
8. WHEN có người xin vào và Trưởng nhóm bấm "Từ chối" THE SYSTEM SHALL ẩn khối, hiện "Hoàn tác", và chỉ gửi từ chối khi thanh báo đóng mà không bấm "Hoàn tác", kể cả khi đã rời màn; "Hoàn tác" thì khối trở lại và không gửi gì. Từ chối lời mời ở RD-05 theo đúng cách này.
9. WHEN chọn "Tham gia chuyến đi" ở nút giữa, "Nhập mã tham gia" ở RD-11 hoặc "Nhập mã chuyến đi" ở RD-05 THE SYSTEM SHALL mở màn nhập mã; đủ 6 ký tự mới gửi được; lỗi hiện dưới ô và giữ mã đã gõ; gửi xong về RD-11, báo "Đã gửi yêu cầu tới {tên}", có dòng chờ và "Thu hồi yêu cầu".
10. WHEN mở thẻ Lời mời, Yêu cầu ở RD-05 THE SYSTEM SHALL đọc từ máy chủ; "Tham gia" xong thì mở chuyến; thông báo `trip_invitations`, `trip_members`, `trip` mở đúng chỗ; loại lạ không mở gì và không lỗi.
11. WHILE vai trò là Người xem THE SYSTEM SHALL không hiện nút sửa lịch ở RD-63, RD-57, RD-65 và nút thêm nơi; WHILE là Người sửa hoặc Người xem THE SYSTEM SHALL không hiện sửa thông tin chuyến, tạo và chọn phương án, chia sẻ, xoá chuyến, mà hiện "Rời chuyến đi". Thiếu `myRole` thì coi là Trưởng nhóm; giá trị lạ thì chỉ cho xem.
12. THE SYSTEM SHALL không ghi tên, tên người dùng, mã, link mời vào nhật ký gỡ lỗi, kể cả khi nằm trong đường dẫn.

## Ngoài phạm vi

- Bình chọn, nhật ký hoạt động: contract v0.1 chưa có (`collab-api` §1.4). Hàng tab của RD-13 vì thế chưa dựng, chỉ có phần Thành viên.
- Mở app bằng `travelconnect://j/{code}`: cần đổi `AndroidManifest.xml`, làm ở việc riêng. "Gửi mã" gửi `joinUrl` máy chủ trả kèm mã, người nhận nhập mã bằng tay.
- RD-05 mục "Chờ bạn đồng ý": contract không có route gom yêu cầu của mọi chuyến. Trưởng nhóm vào từ thông báo tới RD-13.
- Ảnh điểm đến và số người ở thẻ Lời mời: `MyInvitation` không có field.
- "Đang có tên trong khoản chi nên chưa bỏ được.", "Tên vẫn còn trong các khoản chi.": contract cho bỏ và không báo ai có khoản chi.
- Mời từ trang người khác (RD-08): làm riêng vì cần danh sách chuyến mình làm trưởng nhóm.
- Danh sách trò chuyện (RD-03) có cuộc nhóm: chỉ nối mở nhóm từ chuyến, phần còn lại ở TASK-137.

## Cần sửa ở travel-spec

- `rd-13-di-cung-nhau.md`: dòng Backend và bảng Dữ liệu hiển thị còn ghi "Chưa có trong contract"; thêm mục Vai trò trong tấm thành viên, vai trò khi mời, và "Chuyển quyền trưởng nhóm" (design chưa có chữ, app dùng "Chuyển quyền trưởng nhóm" / "{tên} sẽ quyết định ai được vào và sửa chuyến. Bạn thành Người sửa.").
- `rd-13` ghi dòng "Bạn" có vai trò "Thành viên", prototype ghi "Người sửa"/"Người xem". App theo prototype vì vai trò quyết định sửa được hay không.
- `rd-05-thong-bao.md`: thẻ Lời mời, Yêu cầu đã có nguồn; bỏ ảnh, số người ở thẻ lời mời và mục "Chờ bạn đồng ý", hoặc thêm field và route.
- `man-13.js` để mặc định Người sửa; contract §1.4 chốt mặc định Người xem. Câu phụ của hai vai trò ở `man-13.js` nhắc chi tiêu, bình chọn chưa có; app ghi "Sửa được lịch trình", "Chỉ xem được lịch trình".
- "Nhắc lại" lời mời: máy chủ gia hạn 7 ngày nhưng chỉ báo tối đa một lần trong 24 giờ, nên app báo "Đã gia hạn lời mời của {tên}", không báo "Đã nhắc".
- "Dùng được trong 7 ngày": mã đang dùng có thể còn ít hơn, app ghi số ngày còn lại theo `expiresAt`.
- `TASK-176.md`: FR-T176-1, §5, TC-T176-1 còn ghi `limit=1` và đọc `pagination.total`; app nay đọc hết các trang và chỉ đếm chuyến mình làm trưởng nhóm.
- `TASK-037.md`: contract nháp, giá trị giả, mã 4 đến 32 ký tự đã bị thay.

## Test

Lượt đỏ (chưa có mã trong `lib/`), chạy `flutter test --no-pub -j 2 -r failures-only` theo từng nhóm file:

- Không biên dịch được vì chưa có `lib/core/shared/trip_members/`, `lib/features/trip_collab/`, `openTripGroup`: `test/core/shared/trip_members/*`, `test/features/trip_collab/*`, `test/features/notifications/trip_invites_test.dart`, `test/features/trips/presentation/trips_collab_test.dart`, `test/features/chat/trip_group_chat_test.dart`, `test/core/di/data_overrides_test.dart`, `test/app/community_navigator_test.dart`, `test/app/quick_action_menu_test.dart`, `test/notifications_screen_test.dart`.
- Chạy được và sai đúng chỗ: `itinerary_role_test.dart` (11 ca, vd Người xem vẫn thấy "Thêm vào ngày 1"), `app_redaction_test.dart` (2 ca), `trip_summary_mapper_test.dart`, `remote_trip_manage_repository_test.dart`, `me_screen_trips_test.dart`, `trip_manage_screen_test.dart` TC-15, `itinerary_server_screen_test.dart` TC-13, `itinerary_flow_test.dart`, `tab_screens_quick_menu_test.dart` (3 ca).

Lượt xanh, chạy `flutter test --no-pub -r failures-only`:

| Commit | Phần chạy | Kết quả |
|---|---|---|
| `26e4cbcf` | `test/app`, `test/core/{di,widgets,debug_log}`, `test/core/shared/{trip_members,trip_list,community}` | 820 ca xanh |
| `26e4cbcf` | `test/features/{chat,notifications,trip_collab,trips,profile,shared_trip,people}` | 868 ca xanh, `trip_manage_screen_test.dart` bị ngắt giữa chừng, đã chạy lại ở dòng dưới |
| `26e4cbcf` | `test/features/{assistant,trip_create,itinerary}` | 1.459 ca xanh |
| `6ec1b7a6`, đã gộp TASK-193 | `trip_manage_screen_test.dart` và 22 file ở gốc `test/` | 353 ca xanh; `flutter analyze` cả dự án sạch |
| `6defb420`, đã gộp TASK-194 | `test/features/{checkin,people,post,profile}`, `test/core/media`, `test/core/shared/community` | 1.108 ca xanh |

Ghi nhận: Sang chốt 31/12/2026 "CODE va PR luon cho anh khoi test local chi khi conflict thi moi sua thoi con lai anh test tren staging" → mở PR luôn, treo phần chạy test trên máy của rule 05. Vì vậy ở `6defb420` chưa chạy lại test của Đi cùng nhau, Chuyến đi, Thông báo và chưa chạy lại `flutter analyze`. Chưa đo coverage, chưa build, chưa gọi staging thật, chưa xem trên máy thật.

Gộp `main` lần sau khi mở PR #369 (có PR #359: ghi chú, ngân sách, nơi dự phòng ở RD-57): giữ phần thêm mới cho người được sửa; Người xem không thấy chip "Thêm dự phòng", nút ghi chú, nút ngân sách, và mục Ghi chú khi trống. Nhật ký gỡ lỗi che cả khoá của hai nhánh. `dart analyze` sạch, chưa chạy test (theo câu chốt trên).

## Làm tiếp ở phiên khác

- Ghi nhận: Sang chốt "lam cai loi moi truoc di" → làm nốt nhánh này trước các nhánh nối API khác. Phiên trước dừng 10:46 khi mã trong `lib/` còn 6 lỗi biên dịch; bản dở lưu ở `refs/backup/di-cung-nhau-31-12` trên máy.
- Sửa trong mã: khai `openTripGroup` ở cổng trò chuyện; loại thông báo `trip.*` lạ hiện chuông như mọi loại lạ, chỉ ba loại trong contract có icon riêng; ngày ở thẻ lời mời ghi "01/02 – 03/02/2027" như RD-11, khác năm thì ghi đủ, ngày hỏng thì "chưa xác định"; ô nhập mã chỉ đọc tên một lần (`AppField.childReadsLabel`).
- Thêm `NotificationsScreen(initialTab: …)` để Cài đặt (RD-39) mở thẳng thẻ Lời mời, Yêu cầu.

## Đổi kỳ vọng test

- `trip_manage_screen_test.dart` TC-03: thêm dòng "Thành viên" (6 dòng thay 5), theo AC 1 và `rd-11-chuyen-di-cua-toi.md` ("Quản lý chuyến đi mở các màn RD-13…"). TC-15: Rời chuyến đi hỏi trước, thay câu tạm.
- `trip_manage_screen_test.dart`, `itinerary_server_screen_test.dart`, `itinerary_flow_test.dart`: chỉ gắn thêm cổng điều hướng, cổng thành viên giả.
- `account_delete_trip_count_test.dart` TC-T176-1: một lời gọi `limit` 50 thay `limit` 1, theo B-41 (phải đổi nguồn đếm khi nối RD-13). Con số hiện ra giữ nguyên ở mọi ca cũ.
- `trip_info_edit_remote_test.dart`, `cost_estimate_screen_test.dart`: chỉ gắn thêm cổng điều hướng, cổng thành viên giả.
- `notification_inbox_screen_test.dart` TC-T149-15: cuộn tới "Thử lại" trước khi chạm vì hàng thẻ nay luôn hiện; kỳ vọng giữ nguyên.

## Review lần 1: CHANGES REQUESTED

Mỗi chỗ có test đỏ trước khi sửa (11 ca).

| Góp ý | Sửa |
|---|---|
| RD-74 đếm cả chuyến của người khác (B-41) | Đọc hết các trang, chỉ đếm chuyến mình làm trưởng nhóm; không có chuyến nào thì vẫn ghi "Mọi chuyến đi" |
| Mở lịch từ lời mời, thông báo mà đọc chuyến lỗi thì Người xem thấy nút sửa | Chưa rõ vai trò thì chỉ xem, mở lại màn thì đọc lại |
| Hoàn tác số người sau khi rời RD-13 không làm gì | Đọc lại chuyến lấy `version` rồi gửi |
| Tên người trong câu thông báo, tên hội thoại còn trong nhật ký gỡ lỗi | Che `title`, `body` của thông báo và `title` của hội thoại |
| Khối xin vào, "Đã mời" dựa vào máy chủ trả rỗng cho người không phải Trưởng nhóm | App tự ẩn theo vai trò |
| Hoàn tác rồi từ chối lại trong lúc thanh báo cũ đang đóng thì gửi luôn | Mỗi lần bấm là một lần giữ riêng |
| Đổi tài khoản lúc đang gửi mã thì yêu cầu lọt vào danh sách của người sau | So phiên đăng nhập trước khi cập nhật |
| Dán cả câu "Mã tham gia…: Q8R3TN" ra sai mã | Lấy cụm 6 ký tự viết hoa trước |
| Nhắc lại lời mời có vai trò lạ thì gửi `unknown` | Mời làm Người xem |

Không sửa: `trip_manage.dart` và `trip_access.dart` import lẫn nhau (Dart cho phép, tách ra phải chuyển `TripRole`); Trang chủ vẫn ghi trạng thái chờ chọn phương án với người không phải Trưởng nhóm vì đó là trạng thái của chuyến, chạm vào thì mở lịch.

## Review lần 2: APPROVE phần mã, sửa thêm

| Góp ý | Sửa |
|---|---|
| Mở lịch từ La Cà (đã có tên chuyến) mà đọc chuyến lỗi thì vẫn là Trưởng nhóm | Mọi lối mở phải đọc chuyến mới biết vai trò thì chỉ xem tới khi đọc được |
| Chuyển quyền rồi chạm thông báo phương án cũ vẫn mở RD-62 | Đọc `myRole` vào `TripDetail`; không phải Trưởng nhóm thì xem lịch |
| Từ chối liên tiếp rồi màn khác dọn thanh báo thì lời từ chối mất (test tái hiện: mất 2 trong 3) | Thanh mới thay hẳn thanh cũ, không xếp hàng |
| F-45 ghi xong khi còn mời từ RD-08, link mời; số màn trong checklist lệch bảng; B-32 còn ghi chưa có màn | Sửa sổ; đếm lại 36 màn đã code, 31 mã F xong |

Không sửa: chép chuyến hoặc mở chuyến chung từ RD-08 mà đọc chuyến lỗi thì tạm chỉ xem được, mở lại màn là đọc lại.
La Cà mở từ Trò chuyện mà đọc chuyến lỗi thì vẫn hiện nút Đồng ý của đề xuất, máy chủ chặn khi không có quyền.

## Review lần 3: APPROVE

Chỉ phần sửa sau lần 2, không còn lỗi phải sửa.

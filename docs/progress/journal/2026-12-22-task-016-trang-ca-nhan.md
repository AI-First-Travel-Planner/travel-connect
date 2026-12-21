# 2026-12-22 · TASK-016 · RD-36 Trang cá nhân nối backend

## Quyết định

Ghi nhận: Sang chốt nối API cho **RD-36 Trang cá nhân** (không phải RD-73), và **viết phiếu đầy đủ trước** (`/task-write` → `/task-review` PASS) rồi mới code. Không treo luật nào: hard rule #1 giữ nguyên.

Câu chốt (chọn trong hộp hỏi): "RD-36 Trang cá nhân" · "Viết phiếu đầy đủ trước".

## Đã làm

- Phiếu `specs/afp-app/docs/specs/tasks/TASK-016.md` (12 mục), `/task-review` PASS ở vòng 2 (vòng 1 thiếu AC giữ bản nháp, map SP-09, dep TASK-020).
- Phạm vi: `GET`/`PUT /api/app/v1/community/me/profile` và `GET /community/usernames/{username}/availability` (`community-api.md` v0.1.3, `impl` trên staging). Ngoài phạm vi: ảnh đại diện, Instagram/Facebook, danh sách theo dõi, bản đồ đã tới.
- Ngân sách: 3 endpoint, 1 màn và 1 tấm trượt, 5 FR, 21 file, khoảng 7h ⇒ không tách.
- `task-collision.sh`: trùng `data_overrides.dart` (TASK-004/019/020), `strings.dart` (TASK-012/015), `app_state.dart` (TASK-015) ⇒ `Parallel: no`.

## Quyết định khi implement

- Sang duyệt hai mặc định Q1(a) ẩn Instagram/Facebook và Q2(a) chạm số theo dõi không mở tấm tên mẫu ("ok commit spec rồi implement TASK-016 luôn"). Spec commit `fc48ef0` ở `travel-spec` nhánh `app/spec/task-016`, ghim ở `7e7d523`.
- Ghi nhận: Sang chốt **Type B** cho 3 test cũ ở `test/me_screen_test.dart` → được sửa, treo **hard rule 3** cho đúng 3 test này. Câu chốt: "Phán Type B, sửa 3 test (Recommended)".
  - "sửa hồ sơ: lưu tắt khi tên trống…": bỏ bước gõ ô Instagram và dòng `expect(state.me.instagram, 'an')`.
  - "người theo dõi: theo dõi lại và bỏ theo dõi" và "người theo dõi: nút trong tấm đổi nhãn ngay…": dựng thẳng `FollowersSheet` thay vì chạm số; giữ nguyên kỳ vọng "Minh Anh", "Quốc Huy".
  - Các test khác giữ nguyên giá trị; chỉ đổi phần dựng (bọc `ProviderScope` với repository giả, chờ hết 400 ms kiểm tên).

## Implement

- `test(TASK-016)` a376cb9 đỏ trước (thiếu lớp). Sau đó: `domain/` (MyProfile, ProfileEdit, UsernameRule, ProfileDraft), `data/` (DTO freezed, CommunityProfileApi, RemoteProfileRepository, FakeProfileRepository cho test), `state/my_profile_controller.dart` (autoDispose, bản nháp theo `accountId`), `me_screen.dart` và `edit_sheet.dart` đọc/lưu qua controller. `data_overrides.dart` gắn repository thật cho cả bản dev và staging.
- Lệch nhỏ so với §4 phiếu: lỗi lưu khác 409/422 (mất mạng, 5xx) hiện **ngay trong tấm** phía trên nút Lưu, không dùng snackbar, vì snackbar nằm sau tấm trượt nên người dùng không thấy. Chữ đang sửa vẫn giữ.
- `test/settings_screen_test.dart` (ngoài §12): chỉ bọc `ProviderScope` có repository giả quanh 3 lần dựng `TravelConnectApp`, không đổi kỳ vọng. Lý do: Cài đặt mở được Trang cá nhân, nay cần provider hồ sơ.
- Test staging `test/staging/community_profile_staging_test.dart`: luôn chạy ca chưa đăng nhập ⇒ `UnauthenticatedFailure`; ca đọc/lưu thật chỉ chạy khi truyền `--dart-define=STAGING_ID_TOKEN` (không lưu token vào repo).
- `AppState.saveMe` bỏ (tên, tên người dùng, giới thiệu đi qua máy chủ). `MeProfile.usedUsernames` còn giữ vì tấm đổi tên trong Cài đặt vẫn dùng.
- Kết quả: `flutter analyze` sạch · toàn suite 532 xanh (8 bỏ qua) · coverage toàn hệ 91.1%, tạo chuyến 97.3%, hồ sơ và xoá tài khoản 93.4% · `flutter build apk --flavor dev --debug` và `check-android.sh devDebug` đạt.
- Thời gian: phiếu + review khoảng 2h, test + code khoảng 4h.

## Review vòng 1: REQUEST CHANGES → sửa

- Bản đang sửa còn sau khi đăng xuất (trái FR-T016-3) ⇒ `_signOut` ở `lib/app/app.dart` invalidate `profileDraftProvider`; đăng xuất từ Cài đặt và từ xoá tài khoản đều đi qua đây.
- 422 chỉ có ô ngoài ba ô của tấm thì không hiện gì ⇒ nay báo lỗi chung trong tấm.
- Thử lại sau lỗi vẫn giữ câu lỗi trong lúc đọc lại ⇒ `skipLoadingOnRefresh: false`.
- Mỗi lỗi có test tái hiện, commit `test(TASK-016)` đỏ trước. Toàn suite 534 xanh, coverage không đổi.

## Còn mở

- Q1 Instagram/Facebook: đã ẩn, cần CR contract nếu muốn có lại.
- Q2 chạm hai nút số theo dõi: đã tắt, mở lại khi có API danh sách theo dõi.
- 403 `ACCOUNT_NOT_REGISTERED` khi đọc hồ sơ hiện lỗi chung; đường riêng chỉ có ở bước đăng nhập (`auth`). Muốn nối cần qua `core`, ghi cho phiếu sau.
- Thẻ tài khoản ở Cài đặt (`settings_screen.dart`) còn hiện tên mẫu từ `MeProfile.name`; cần phiếu riêng để đọc từ hồ sơ máy chủ.
- Chưa chạy SP-09 trên máy thật với backend staging.
- Nhánh spec `app/spec/task-016` ở `travel-spec` chưa push, chưa mở PR.
- Master plan dòng 101 ghi endpoint `profile` bản nháp RD; staging dùng `community-api.md`.

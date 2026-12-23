# 2026-12-21 — TASK-018: viết lại RD-72 của ui-v2 trên backend thật

Ghi nhận: Sang chốt "giữ RD-72 và viết lại trên `authRepository`, nhánh hiện tại là gốc, chỉ lấy từ ui-v2 những gì nhánh này chưa có" → viết phiếu TASK-018 (dải nhắc xác minh dùng chung ở RD-11 và RD-39, đọc trạng thái từ `GET /account/me`). Không treo luật nào: phiếu theo đủ `/task-write` → `/task-review`, hard rule #1 và #2 còn hiệu lực.

Phiếu: `travel-spec-task-002/afp-app/docs/specs/tasks/TASK-018.md` (nhánh `app/spec/master-plan-ui-mock`, chưa commit, chờ `/task-review` và duyệt).

## Dữ kiện khi viết phiếu
- Nhánh gốc `app/feat/ui-nen-mock` ở `26e3b17`. Worktree thử gộp `travel-connect-merge-trial` lại gộp trên `cd6f94f`, tức nền cũ 6 commit, còn file tài khoản giả đã xoá ở `1b0f150`.
- Gộp chạy thử `git merge-tree` từ `26e3b17` với `origin/app/feature/ui-v2`: 8 file xung đột (`app.dart`, `forgot_password_screen.dart`, `unverified_email_screen.dart`, `trips_screen.dart`, `pubspec.yaml`, `auth_screen_form_test.dart`, `itinerary_flow_test.dart`, `rd72_auth_test.dart`).
- Phần dải nhắc của TASK-012 (`10f6278`) và TASK-015 (`7b08ab8`) nằm ở nhánh riêng, chưa gộp vào nhánh gốc. (Cập nhật 21/12 sau review: một phần khác của TASK-012 — vòng chờ ở nút đăng nhập — đã commit thẳng lên nhánh gốc ở `2c5137b`, `c88a124`; phần dải nhắc vẫn chưa.)

## Chốt Q1–Q5 (21/12)

Ghi nhận: Sang chốt Q1–Q5 của TASK-018 theo đề xuất → cập nhật phiếu, không treo luật nào.
- Q1 bỏ deep link từ email · Q2 không dựng màn "email chưa xác minh" riêng · Q3 nút "Mở email xác minh" để sau (cần `url_launcher`, chưa duyệt) · Q4 dùng nhánh TASK-012 làm tham chiếu, không cherry-pick, TASK-015 làm tuần tự · Q5 commit riêng các file sửa dở trước Bước 0.
- Mốc nhánh gốc đo lại: `5310d29`. Gộp thử `git merge-tree` với ui-v2 vẫn ra 8 file xung đột. Q5 còn 3 file sinh tự động chưa commit (`app_localizations*.dart`, `trip_manage_dto.freezed.dart`).
- Phiếu vẫn chờ `/task-review` và duyệt trước khi commit `spec(TASK-018)` ở worktree spec.

## Chốt 21/12 sau review

Ghi nhận: Sang chốt "Type B và dùng câu của contract, sửa phiếu đi" → (1) sửa cả phần dựng lẫn giá trị kỳ vọng của test `test/settings_screen_test.dart:124-128` ('l: chưa xác minh email hiện dải nhắc và nút gửi lại') theo page spec RD-39 dòng 67, snackbar "Đã gửi lại email xác minh tới {email}." (phiếu TC-03); (2) câu báo 429 dùng `messageVi` của contract "Bạn thao tác quá nhanh, vui lòng thử lại sau." (`account-api.md` dòng 379), bỏ câu MASTER §6 / `authRateLimited` của `10f6278`; treo hard rule #3, chỉ cho riêng test 'l' (`00-authority` §A #3, vì người quyết nói ra). Mọi test cũ khác giữ nguyên kỳ vọng.
- Lý do Type B: test cũ dựng dải nhắc từ `LaunchStore` và kỳ vọng `L10n.authEmailSent` của nút giả, trái page spec RD-39 và FR-T018-3 của phiếu.
- Review `/task-review` ra NEEDS-FIX (mục A, E, F, H, I, N). Phiếu đã sửa theo từng mục, vẫn ở trạng thái nháp, chờ `/task-review` lại.
- Mốc nhánh gốc đo lại: `a780278` (review thấy `f2dbfa6`). Sau `5310d29` có `2c5137b` + `c88a124` (TASK-012, chỉ `auth_screen.dart`, vòng chờ ở nút), `f2dbfa6` + `eae0598` (test và fix TASK-011, tắt sao lưu), `a780278` (gỡ `firebase_crashlytics` khỏi pubspec). Không commit nào chạm file `lib/`, `test/` của phiếu; suite chưa chạy lại ở `a780278`. Nhánh gốc chưa có `AccountScope` hay dải nhắc; phạm vi phiếu không đổi. Gộp thử `git merge-tree` với ui-v2 `5111439` vẫn ra 8 file xung đột như cũ.
- Hành vi mới ghi trong phiếu: nhánh hết phiên đặt `expired = true` rồi về `AuthScreen(sessionExpired: true)` (ở HEAD chưa có nhánh nào đặt cờ này). Nút "Gửi lại email" dùng `AppButtonVariant.secondary` (nút viền theo page spec RD-72).
- Câu hỏi mới chờ Sang: Q6 của phiếu — phần dải nhắc của TASK-012 (AC-02, AC-03) chỉ làm ở TASK-018 hay TASK-012 làm tiếp trên nhánh gốc. Đề xuất: chỉ ở TASK-018.

## Chốt 21/12 lần 2

Ghi nhận: Sang chốt "đồng ý hết" → N3 (vẫn gọi GET /me khi làm mới null), N4 (ACCOUNT_NOT_REGISTERED theo contract §2.3), N5 (câu 503 của contract), N6 (getter verified/google), N2 (stub mặc định MockAuthRepository), A2 (câu IDEMPOTENCY của contract), Q6 (a: chỉ TASK-018), không treo luật nào.
- N3: FR-T018-2 bỏ lần gọi `idToken()` thứ hai; làm mới trả `null` vẫn gọi `GET /me`. Mất mạng (`OfflineFailure` hoặc `NetworkFailure`, theo `api_client.dart:171-183`) giữ `account`, không về màn đăng nhập. Chưa đăng nhập ⇒ `401 AUTH_TOKEN_MISSING` ⇒ hết phiên. Thêm AC-09; TC-07 bỏ ca "cả hai null ⇒ UnauthenticatedFailure", thêm ca mất mạng + token hết hạn; TC-05 thêm ca không đăng xuất; §4 hàng Mất mạng sửa theo.
- N4: app có bước "Hoàn tất đăng ký" (RD-71h, `AuthPage.googleConsent`) nhưng chỉ mở được trong `AuthScreen` sau khi đăng nhập Google; `AuthScreen` không có tham số để mở thẳng từ app shell, design chỉ vẽ cho Google lần đầu. Phiếu không dựng màn hay tham số mới. Đường tạm: 403 ⇒ xoá trạng thái phiên, `expired = false`, về `AuthScreen` không câu hết phiên; đăng nhập lại thì luồng có sẵn mở bước đồng ý rồi gọi `POST /me`. Mở thẳng bước đồng ý thành Q7 của phiếu, chờ Sang. Sửa FR-T018-6, AC-07, §7, TC-06.
- N5, A2: §7 dùng câu contract cho `COMMON_SERVICE_UNAVAILABLE` ("Dịch vụ tạm thời gián đoạn, vui lòng thử lại.") và `COMMON_IDEMPOTENCY_IN_PROGRESS` ("Yêu cầu trước đang được xử lý, vui lòng chờ."); `ACCOUNT_EMAIL_SEND_FAILED` giữ câu page spec. Đã kiểm ở `813ab58`: hai câu chưa có trong `strings.dart`, `app_vi.arb`; danh sách chuỗi mới thành sáu, bỏ `stateErrorMessage`.
- N6: `AccountScope` thêm `verified`, `google` (`bool?`, `null` khi chưa có `account`); thẻ tài khoản RD-39 đọc qua đó, `settings_screen.dart` không import `features/auth/domain`. Sửa §1, FR-T018-1/3, TC-03, TC-08 (grep import).
- N2: stub mặc định `fetchAccount(...) → Err(NetworkFailure())` trong constructor `MockAuthRepository`. Đọc mã ở `813ab58`: bốn file dựng `TravelConnectApp` ở stage home mà không stub (`test/widget_test.dart`, `test/core/l10n/l10n_test.dart`, `test/itinerary_flow_test.dart`, `test/core/di/data_overrides_test.dart`) chỉ cần stub này; ghi là file KIỂM ở §10, không vào §12. Chưa chạy test.
- Q6: chuyển thành "Đã chốt (a)".

Lệch review lần 2 đã xử lý:
- N1: thêm `TASK-019 (file)` vào Dependencies và Parallel, đích danh `lib/features/trips/presentation/trips_screen.dart`, TASK-018 trước, TASK-019 sau (TASK-019 đã ghi cùng chiều). Chạy lại `task-collision.sh "Must còn lại" TASK-018`: 9 file trùng, `trips_screen.dart` nay có TASK-019; dán nguyên văn cuối phiếu. Thêm cột phụ thuộc 019 ở dòng TASK-018 của `_MASTER-PLAN.md`.
- N7: HEAD `app/feat/ui-nen-mock` đo lại là `813ab58` (review thấy `ee13d4a`); sau `cd6f94f` có 17 commit. Ba commit TASK-012 mới (`ee13d4a`, `c502ec6`, `813ab58`) chỉ sửa `auth_screen.dart` và test của nó; dòng dẫn `auth_screen.dart` đổi thành `:26`, `:39`, `:317`, `:331`. `git merge-tree` với ui-v2 `5111439` vẫn 8 file xung đột. `git status --porcelain -uall`: ` M trip_manage_dto.freezed.dart`, `?? .vscode/extensions.json`, `?? .vscode/settings.json`, hai journal; phần `auth_screen.dart` dở đã vào `813ab58`, `android/.kotlin/` chỉ còn thư mục rỗng. Cập nhật Q5. FR-TK-03 là Should (`PRD.md:125`); "Must còn lại" là tên nhóm việc của master plan (`_MASTER-PLAN.md:71`), ghi ở §11 A4, không đổi nhóm.
- Phiếu: vẫn nháp, chờ `/task-review` lại. Ngân sách: 18 file, 6 FR-T, 2 endpoint, 0 màn mới, 2 màn sửa.

## Chốt Q7 (21/12)

Ghi nhận: Sang chốt "chốt Q7 theo đường (b)" → khi gặp `403 ACCOUNT_NOT_REGISTERED` giữa phiên, app dọn trạng thái phiên, đặt `expired = false` và về `AuthScreen` không kèm câu hết phiên; đăng nhập lại thì luồng có sẵn mở bước "Hoàn tất đăng ký" rồi gọi `POST /me`. Không thêm tham số cho `AuthScreen`, không thêm file vào §12. Không treo luật nào.
- Đường (a) (mở thẳng màn đồng ý giữa phiên) để phiếu riêng kèm design cho tài khoản email/mật khẩu (rule 08).
- Phiếu: đã chuyển Q7 sang "Đã chốt (b)" (header, §1, §5, §7, AC-07, TC-06, §11 Q7) sau review lần 3.

## Review lần 3 (21/12): NEEDS-FIX (F, A)

- F: TC-03 tách hai cách dựng — giao diện thuần dùng `_Host` + `AccountScope` dựng tay; test 'l' (Type B, không đổi phạm vi) dựng qua `TravelConnectApp` với `MockAuthRepository` thật sự gọi `resendVerificationEmail`, vì lời gọi repository và snackbar nằm ở app state. A: Q7 thành "Đã chốt (b)"; sửa câu "không có tham số để mở thẳng" thành: `AuthScreen` có `initialPage` (`auth_screen.dart:24`) nhưng không có tham số nhận email và tên Google.
- Lệch nhỏ đã sửa: số liệu nhánh gốc đo lại (HEAD `0ec940b`, 45 commit sau `cd6f94f`; nhánh đổi tiếp trong lúc sửa phiếu), thêm commit TASK-012 `bd207ed`, `dcd039a`, `8d4fa42`, journal `b12c559`, các commit BUG-003 → BUG-006 chạm `app.dart`, ARB, `app_flow_test.dart`, và `ef7dc7e` test(TASK-019); dòng dẫn `app.dart`, `auth_screen.dart`, `remote_auth_repository.dart` đo lại. `git merge-tree` với ui-v2 `5111439` vẫn 8 file. TC-07 theo `_RecordingAdapter` + `ApiClient` thật (`adapter.requests`, `DioException` `receiveTimeout`/`connectionError`, `verifyInOrder` làm mới trước rồi interceptor). TC-08 grep bắt cả import tương đối. Q5 theo `git status` thật. Câu chốt ở phiếu và journal chỉ trích phần của Sang. Thêm dặn lấy chuỗi ARB qua `context` dưới `MaterialApp` ở "Thứ tự làm" bước 5.
- Phiếu vẫn nháp, §12 giữ 18 file, chờ `/task-review` lại (chỉ kiểm F và A).

## Đề xuất trong phiếu (chờ duyệt)
- Bước 0: huỷ gộp ở worktree thử, gộp lại ui-v2 từ HEAD nhánh gốc lúc làm (đo 21/12 sau review lần 2: `813ab58`), gỡ phần RD-72 dựa trên tài khoản giả, commit gộp riêng. Sau đó mới làm TASK-018.
- Không làm deep link từ email và màn "email chưa xác minh" riêng: contract `account-api.md` §2.10, page spec RD-72 và rule 02 (OQ-23) đều chặn. Ghi ở §11 Q1, Q2 của phiếu.

## `/task-review` lần 4 (22/12)

- Verdict: **PASS** (A–N), không còn FAIL. Phiếu vẫn chưa commit, chờ Sang duyệt rồi commit `spec(TASK-018)`.
- INFO, không hạ verdict, cập nhật ở bước 1 của `/implement-task`:
  - I-1: HEAD nhánh gốc là `25ae106` (phiếu ghi `0ec940b`). TASK-019 đã vào trước (`7880d2e` feat, `25ae106` docs) và đã sửa `_TripCard` trong `trips_screen.dart`, không đụng chỗ đặt dải nhắc. Câu "TASK-018 trước, TASK-019 sau" ở Dependencies, Parallel và Q5 đã cũ: TASK-018 làm trên kết quả của TASK-019.
  - I-2: Q5 cũ. Phần `lib/` của TASK-019 đã commit. File KIỂM `test/itinerary_flow_test.dart` dời dòng 118 → 122, kết luận không đổi.
  - I-3: SP-01 chỉ map ở mức phiếu, chấp nhận được.
- Collision (worktree spec, nhóm "Must còn lại"): 9 file trùng, giống bằng chứng cuối phiếu. Chạy từ repo app thì không thấy gì vì submodule `specs/` đang ghim chưa có TASK-018.

## Duyệt phiếu (22/12)

Ghi nhận: Sang chốt "duyệt, commit spec(TASK-018)" → phiếu TASK-018 đã duyệt, commit `4dfdde2 spec(TASK-018)` ở repo spec (`travel-spec-task-002`, nhánh `app/spec/master-plan-ui-mock`, chưa push). Cùng commit: con trỏ trong TASK-012 và dòng TASK-018 của `_MASTER-PLAN.md` (đổi thứ tự thành "019 đã vào trước ở `7880d2e`"). Không treo luật nào.
- Còn lại trước `/implement-task`: ghim submodule `specs/` của repo app tới commit spec có TASK-018, rồi làm Bước 0 (gộp ui-v2).

## Ghim spec và Bước 0 (22/12)

Ghi nhận: Sang chốt "ghim submodule specs rồi làm Bước 0" → ghim `specs/` ở `4dfdde2` (commit `fa819db chore(specs)`), rồi làm Bước 0 theo cách C của phiếu §0 trong worktree `travel-connect-merge-trial`. Không treo luật nào.
- Lưu ý: `4dfdde2` (và `fcf2c94` của TASK-019) chưa push lên `travel-spec`. Clone khác sẽ không lấy được commit đang ghim cho tới khi nhánh `app/spec/master-plan-ui-mock` được push.
- Nhánh gốc sau khi ghim: một phiên khác pull remote vào thành `348879a` (merge). Bước 0 gộp trên `348879a` với ui-v2 `5111439`.

## Implement (23/12)

- Đỏ: `b66dab3 test(TASK-018)` (thiếu `account_scope.dart`, `verify_email_banner.dart`, tham số `forceRefresh`).
- Xanh: `AccountScope` ở `lib/app/`, `VerifyEmailBanner` ở `lib/core/widgets/`, `fetchAccount(forceRefresh:)`, RD-11 và RD-39 đọc dải nhắc từ scope, ARB thêm chuỗi gửi lại và lỗi theo mã.
- Sửa hàm dựng `pumpScoped` của TC-03 trong `test/settings_screen_test.dart`: khi `busy` dùng `pump` thay `pumpAndSettle`, vì vòng xoay của nút busy chạy mãi nên `pumpAndSettle` hết giờ. Đây là sửa cách dựng test, không đổi giá trị mong đợi (hard rule #3 giữ nguyên); TC-01 đã dựng busy theo cùng cách. Bỏ import thừa ở `verify_email_banner_test.dart` theo `flutter analyze`.
- Kiểm: `flutter analyze` sạch · `flutter test --coverage` 950 xanh, 18 bỏ qua · coverage toàn hệ 92.1%, tạo chuyến 96.4%, hồ sơ và xoá tài khoản 93.7% · `flutter build apk --flavor dev --debug` đạt · `check-android.sh devDebug` đạt.
- Còn lại: review bằng agent `reviewer`, rồi `/finish-task`.

## Review (23/12): APPROVE

- Diff `cae77cc..63beb14`, AC-01..AC-09 đủ code và test, 14 file trong §12, không gọi API trong widget, không log.
- Minor (chưa sửa): (1) `trips_screen.dart:91` khoảng đệm số cứng, nên dùng token; (2) `app.dart:213` 403 `ACCOUNT_NOT_REGISTERED` lúc mở app vẫn đặt `expired=true`: cố ý, giữ hành vi BUG-011, AC-07 chỉ áp cho đọc lại và gửi lại, đừng sửa ngược; (3) chưa có test khoá việc đổi key sau 503/429 (code đúng `account-api.md:363`); (4) `app.dart:165` lần resumed bị bỏ nếu lần đọc lúc mở app chưa xong, hiếm.
- TC-09 (E2E staging) để sau theo phiếu.

## Sửa minor sau review (23/12)

Ghi nhận: Sang chốt "Sửa rồi finish" → sửa minor 1 và 3, ghi minor 2 và 4 vào PR, rồi `/finish-task`. Không treo luật nào.
- (1) `trips_screen.dart` khoảng đệm dải nhắc dùng `AppSize.layoutGutter`, `AppSpace.s2` (cùng giá trị 16/8, không đổi giao diện).
- (3) `account_scope_test.dart` thêm 3 test: sau 503 `ACCOUNT_EMAIL_SEND_FAILED`, 503 `COMMON_SERVICE_UNAVAILABLE`, 429 `COMMON_RATE_LIMITED` bấm lại dùng key mới. Code đã đúng từ `63beb14` nên test xanh ngay; đây là test khoá hành vi, không phải vòng đỏ-xanh.
- Kiểm: `flutter analyze` sạch · 953 xanh, 18 bỏ qua · coverage giữ 92.1%.

## Finish (23/12)

- DoD: analyze sạch · 953 xanh, 18 bỏ qua · coverage 92.1% / 96.4% / 93.7% · build debug, `check-android.sh devDebug`, build release AAB đạt · review APPROVE hai lần.
- Spec ghim `7719100` (travel-spec `main`, có TASK-018).
- PR #60 `(app) feat(TASK-018)` vào `main`. Chờ CI và Sang đọc kỹ phần phiên đăng nhập trong `app.dart`.

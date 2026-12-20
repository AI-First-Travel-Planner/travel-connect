# 2026-12-20 · app/feat/ui-nen-mock · TASK-003 trạng thái chung SCR-EU-S02 và ARB `vi`

Người chốt: Sang (chủ dự án).

## Viết phiếu (20/12)

- Phiếu: `travel-spec-task-002/afp-app/docs/specs/tasks/TASK-003.md` (worktree travel-spec, nhánh `app/spec/master-plan-ui-mock`), viết theo master plan sóng 0.
- Nguồn: `docs/rd-spec/USERFLOW.md` UF-00 (R-00.1 → R-00.4), `docs/rd-spec/FEATURE-LIST.md:128` (SCR-EU-S02), PRD NFR-10, NFR-11, FR-TK-13, AC-TK-11.3 (OQ-08 chỉ tiếng Việt); design `DESIGN.md` mục "States" và "Năm tâm trạng", `specs/afp-design/app/MASTER-v0.3.md` §6 (MSG-NET, MSG-ERR).

## Quyết định của Sang trong lượt

- Câu hỏi: mã của `flutter gen-l10n` import `intl`, gói này chưa có trong rule 02. Sang chốt: **"Thêm intl (Recommended)"**.
  Ghi nhận: Sang chốt thêm `intl` → TASK-003 ghim `intl` đúng bản `flutter_localizations` của SDK đang giải (0.20.3), thêm một dòng vào bảng "Dependency đã duyệt" của rule 02 cùng license và tình trạng bảo trì; treo hard rule #5 cho riêng gói này (rule 00 §C).
- Câu hỏi: chuỗi điều hướng `L10n.navX` dùng ở shell, ở màn của feature khác và trong 5 file test. Sang chốt: **"Giữ L10n tạm, có test khoá"**.
  Ghi nhận: Sang chốt giữ hằng `L10n` cũ trong lúc chuyển dần → shell và `StateView` đọc ARB, hằng `L10n` trùng chữ vẫn giữ cho feature và test cũ, thêm một test kiểm chữ ARB trùng `L10n`. Mỗi phiếu feature tự chuyển phần chuỗi của mình. Không treo luật nào (test cũ không đụng).

## Luật bị treo

- Hard rule #5: chỉ cho `intl` (ghim 0.20.3), theo câu chốt trên.
- Cổng ADR và nguồn đối chiếu contract: như journal `2026-12-20-master-plan-ui-mock.md`.

## Tự chấm phiếu (20/12)

- `/task-review TASK-003`: NEEDS-FIX ở mục B (dẫn README §1.3, đúng ra là §1.1 cho `correlationId`) → đã sửa → **PASS**. Các mục A, C → N đều đạt.
- `task-collision.sh "Nền" TASK-003`: đụng `pubspec.yaml`, `analysis_options.yaml`, `.claude/rules/02-tech-stack.md` với TASK-002 (TASK-002 là phụ thuộc `blocks`, đã code xong).
- Phiếu chưa commit, chờ Sang hoặc Nhi duyệt rồi commit `spec(TASK-003)`.

## Code (20/12)

Commit trên `app/feat/ui-nen-mock` (chưa push, chưa mở PR):

- `d63c501` `chore(TASK-003)`: ghim `intl` 0.20.3 và `flutter_localizations` (SDK), `generate: true`, `l10n.yaml`, `app_vi.arb` (13 khoá, mỗi khoá có `@khoá.description`), file sinh `lib/core/l10n/gen/*`, loại `lib/core/l10n/gen/**` khỏi analyzer, dòng `intl` và Pin `flutter_localizations` ở rule 02. License `intl`: BSD-3-Clause, đọc từ LICENSE trong pub cache; `flutter_localizations` cùng LICENSE của Flutter SDK. Tách trước `test(` vì test không biên dịch được khi chưa có lớp sinh (giống TASK-002).
- `e1b22eb` `test(TASK-003)`: `state_view_test.dart`, `async_state_view_test.dart`, `l10n_test.dart`. Đỏ ở dạng **lỗi biên dịch**: cả 3 file không nạp được (thiếu `state_view.dart`, `skeleton.dart`, `async_state_view.dart`, `l10n_context.dart`), 0 ca chạy, 3/3 file đỏ.
- `feat(TASK-003)`: `l10n_context.dart`, `skeleton.dart`, `state_view.dart`, `async_state_view.dart`; `app.dart` đặt locale `vi`; `app_bottom_nav.dart`, `placeholder_screen.dart` đọc ARB; cập nhật journal này.

Lệch so với phiếu (không đổi ý của ca test):

- **TC-05 dùng `copyWithPrevious`**: ở Riverpod 3.5.0 hàm này còn nhưng đánh dấu `@internal`, `flutter analyze` báo `invalid_use_of_internal_member` khi gọi ngoài gói. Dựng tương đương bằng API thật: `FutureProvider` hoàn tất bằng `Completer`, rồi `ProviderContainer.invalidate` cho ra `AsyncData(isLoading: true, value: [1])`. Ý ca giữ nguyên (đang tải lại mà có dữ liệu cũ thì giữ nội dung cũ, không thấy `Skeleton`). Ca này và ca "thử lại sau lỗi" nằm trong commit `feat(TASK-003)` vì sửa sau khi có mã (sửa test lỗi lint, không đổi giá trị kỳ vọng).
- Riverpod 3 tự thử lại provider lỗi; ca "thử lại sau lỗi" tạo `ProviderContainer(retry: (_, _) => null)` để đứng yên ở `AsyncError`.
- `AsyncStateView` thêm tham số `emptyAllDone` (phiếu §3 chỉ nói "truyền thẳng các tham số rỗng"; cờ hết việc là một trong số đó). Thứ tự rẽ nhánh: `isLoading` mà chưa có dữ liệu ⇒ khung xương; `hasError` mà không đang tải ⇒ lỗi; còn lại ⇒ rỗng hoặc `data`. Lỗi đang thử lại (không có dữ liệu cũ) hiện khung xương thay vì giữ màn lỗi.
- `StateView.empty` chỉ hiện nút khi có **cả** nhãn lẫn `onAction` (chỉ có nhãn thì không hiện, tránh nút chết).
- Test thêm ngoài TC trong phiếu (cùng 3 file §12): khung xương do màn truyền, bật hiệu ứng thì lấp lánh, cờ hết việc `happy`, nhãn không kèm hành động, `ApiFailure` và `UnauthenticatedFailure` có `correlationId`, `TravelConnectApp` chạy locale `vi` và chữ Material "Quay lại", tham số rỗng đi qua `AsyncStateView`.

Bằng chứng DoD:

- `flutter analyze`: sạch.
- `flutter test --coverage`: **334 qua, 0 đỏ** (295 cũ + 39 mới). Không test cũ nào đỏ do đổi locale `vi`.
- `check-coverage.sh`: toàn hệ 91,8%, tạo chuyến đi 97,3%, hồ sơ và xoá tài khoản 92,8%. File mới: `state_view.dart` 68/68, `async_state_view.dart` 13/13, `skeleton.dart` 30/30, `l10n_context.dart` 1/1 (đều 100%); `app_bottom_nav.dart` 84/84, `placeholder_screen.dart` 13/13.
- `flutter build apk --flavor dev --debug`: thành công; `check-android.sh devDebug`: đạt.
- `grep -rn "L10n\." lib/app/shell`: rỗng.
- Ảnh máy thật: **chưa chụp, chưa có điện thoại USB** (`adb` không có trong PATH ở máy này; phiếu §11 A2: không chặn merge phiếu nền). Ảnh 4 trạng thái chụp ở TASK-004 khi RD-11 gắn `StateView`.

Ghi chú ngoài phiếu: `git status` thấy `specs` (submodule) trỏ commit `1bcd614` khác gitlink `621e42e`; không do phiếu này, không đưa vào commit.

## Review và quyết định sửa (20/12)

- Review: agent `reviewer` REQUEST-CHANGES nhẹ; `ecc:flutter-reviewer` REQUEST-CHANGES (1 chặn). Không vi phạm hard rule, không ghi công AI.
- Lỗi chính (cả hai cùng thấy, đã kiểm trong `riverpod-3.5.0`): `ProviderContainer.defaultRetry` tự thử lại tới 10 lần (0,2 s nhân đôi, trần 6,4 s, khoảng 38 s), chỉ bỏ qua `Error`/`ProviderException`; `Failure` không phải `Error` nên bị thử lại. Lúc thử lại `AsyncValue` là loading có `error`, `retrying == true`, nên `AsyncStateView` hiện khung xương; mất mạng phải chờ khoảng 38 s mới thấy ST-OFFLINE. Trái NFR-10, rule 04 ("tối đa 1 lần, không vòng lặp").
- Sang chốt: **"Cả hai: hiện lỗi + tắt retry (Recommended)"**.
  Ghi nhận: Sang chốt → (1) `AsyncStateView` thấy `retrying` thì hiện lỗi/mất mạng ngay; (2) `lib/bootstrap.dart` đặt `ProviderScope(retry: (_, _) => null)`, tắt tự thử lại toàn app. `lib/bootstrap.dart` thêm vào §12 phiếu bằng commit `spec(TASK-003)` bổ sung.
- Sang chốt: **"Sửa hết cùng lượt (Recommended)"**.
  Ghi nhận: Sang chốt → sửa luôn: test lỗi khi còn dữ liệu cũ (và ca loading + hasValue + retrying giữ dữ liệu); `SizedBox.expand` 300 ms đầu; assert thừa trong test hẹn giờ + test đổi `disableAnimations` khi đang chạy; `Skeleton` đặt tên hằng, cây tĩnh không dựng lại mỗi frame, độ mờ cố định khi tắt hiệu ứng.
- Chưa có câu chốt cho lệch TC-05 (`copyWithPrevious` là `@internal` ở Riverpod 3.5.0, thay bằng `FutureProvider` + `invalidate`): để người duyệt PR xác nhận.

## Sửa theo review (20/12)

Ghi nhận: Sang chốt "Cả hai: hiện lỗi + tắt retry" và "Sửa hết cùng lượt" → làm đủ các sửa dưới đây trên cùng nhánh. Không treo thêm luật nào ngoài những gì đã nêu ở mục trên (hard rule #2 vẫn giữ: `test(` đỏ trước ở `087c340`, `feat(` ngay sau).

Sửa:
- **Chặn, retry.** `AsyncStateView`: khung xương chỉ khi `isLoading && !hasValue && !retrying`; lỗi khi `hasError` và (không đang tải, hoặc `retrying` mà chưa có dữ liệu). Còn dữ liệu cũ mà đang tải (kể cả `retrying`) vẫn `data(value)`; `AsyncError` còn dữ liệu cũ, không đang tải, hiện lỗi (FR-T003-6). Kiểm thật ở `riverpod-3.5.0`: `AsyncValue.retrying` là getter công khai (`async_value.dart:63`), và ngay sau khi provider lỗi, giá trị là loading + error + `retrying`, nên ca cũ mới thấy khung xương suốt thời gian chờ thử lại.
- `lib/bootstrap.dart`: tách `appRoot(overrides, {child})` trả `ProviderScope(retry: (_, _) => null, ...)` (chữ ký `Retry = Duration? Function(int, Object)`, `flutter_riverpod-3.5.0` `ProviderScope.retry`); `bootstrap()` gọi `runApp(appRoot(...))`. Comment dẫn rule 04 (không vòng lặp). Tách hàm chỉ để test được, không đổi hành vi chạy.
- `state_view.dart`: 300 ms đầu trả `SizedBox.shrink()` thay `SizedBox.expand()` (vỡ layout khi cha có chiều cao không giới hạn).
- `skeleton.dart`: hằng có tên (`_pulseHalfPeriod` 700 ms, hai chiều = 1400 ms; `_minGlow` 0,55; `_maxGlow` 1,0; `_blockCount`; `_blockHeight` 72 dp; không có token 72 trong `AppSize`). Cây 3 khối dựng một lần (`_SkeletonBlocks`, const), chỉ `FadeTransition` đổi độ mờ mỗi khung hình, bọc `RepaintBoundary`. Đường cong `easeInOutSine` đi và về cho đúng nhịp 0,55 → 1,0 → 0,55 như hàm cos cũ. Tắt hiệu ứng: `stop()` rồi `value = 0` (độ mờ 0,55, đúng như khi tắt từ đầu). Thêm `liveRegion: true` cho nhãn "Đang tải"; test ngữ nghĩa cũ vẫn xanh.

Test thay đổi (không phải tự sửa cho xanh):
- Mới, đỏ trước: `async_state_view_test.dart` "mất mạng, không tắt retry" (ProviderScope mặc định, provider chờ 1 giây rồi ném `OfflineFailure`, 40 lượt `pump` 100 ms thấy MSG-NET và không thấy `Skeleton`; dọn bằng gỡ widget và pump hết hẹn giờ); `state_view_test.dart` hai ca trong `Column` và `ListView`, và ca "tắt hiệu ứng giữa chừng về độ mờ cố định" (đọc `FadeTransition`, nên đỏ vì chưa có widget này, không phải vì giá trị); `test/bootstrap_test.dart` 2 ca (retry trả `null`; provider lỗi gọi đúng 1 lần sau 60 giây, không `retrying`), đỏ ở dạng không biên dịch vì chưa có `appRoot`.
- Mới, xanh ngay (khoá hành vi đã đúng): AsyncError còn dữ liệu cũ hiện lỗi; loading + hasValue + retrying giữ dữ liệu (dựng bằng `ProviderContainer` retry mặc định, kiểm cờ trạng thái trước khi assert); đổi `disableAnimations` false → true khi `Skeleton` chạy; tắt rồi bật lại thì chạy tiếp.
- Đổi: ca "gỡ widget trước mốc" bỏ `takeException` (testWidgets đã tự bắt ngoại lệ và hẹn giờ treo), thay bằng kiểm không còn `Skeleton`, dòng chờ, animation. Ca cũ "thử lại sau lỗi hiện khung xương" (invalidate thủ công, retry tắt) giữ nguyên kỳ vọng; không ca cũ nào mâu thuẫn với quyết định nên không đổi giá trị kỳ vọng nào.
- Lưu ý khi viết test: `AsyncError(retrying:)` đánh dấu `@internal` nên không dựng trực tiếp được; trạng thái `retrying` lấy từ provider thật. Sau `completeError` cần hai lần `pump` trước khi widget cập nhật.

Kết quả DoD:
- Đỏ trước khi sửa mã: 4 ca chạy được (retry mặc định; `Column`; `ListView`; độ mờ cố định) và 1 file không biên dịch (`bootstrap_test.dart`, 2 ca).
- `flutter analyze`: sạch.
- `flutter test --coverage`: **344 qua, 0 đỏ** (334 cũ + 10 mới). `check-coverage.sh`: toàn hệ 91,8%, tạo chuyến đi 97,3%, hồ sơ và xoá tài khoản 92,8%; `skeleton.dart` 34/34, `state_view.dart` 68/68, `async_state_view.dart` 14/14. `bootstrap.dart` nằm ngoài báo cáo coverage như cũ.
- `flutter build apk --flavor dev --debug`: thành công; `check-android.sh devDebug`: đạt.
- Chưa làm: ảnh máy thật (như mục trên, chưa có điện thoại); lệch TC-05 (`copyWithPrevious` `@internal`) vẫn chờ người duyệt PR xác nhận.

## Đóng phiếu (20/12)

- Sang gọi `/finish-task`. TASK-002 đã merge (PR #19, `b44b3bb` trên `main`), nên nhánh chỉ còn commit của TASK-003.
- §12 phiếu thêm `test/bootstrap_test.dart` (spec `spec(TASK-003)` thứ ba ở travel-spec).
- DoD chạy lại ngày 20/12:
  - [x] `flutter test --coverage`: 344/344 qua (295 cũ + 49 mới), không đổi giá trị kỳ vọng test cũ.
  - [x] `check-coverage.sh`: toàn hệ 91,8%, tạo chuyến đi 97,3%, hồ sơ và xoá tài khoản 92,8%; `state_view.dart`, `async_state_view.dart`, `skeleton.dart`, `l10n_context.dart` 100%.
  - [x] `flutter analyze`: sạch.
  - [x] `flutter build apk --flavor dev --debug`: thành công; `check-android.sh devDebug`: đạt.
  - [x] `grep -rn "L10n\." lib/app/shell`: rỗng.
  - [x] Thứ tự commit: `chore` → `test` (đỏ) → `feat`; sửa theo review `test` (đỏ) → `feat`. Không ghi công AI.
  - [x] Review: hai review REQUEST-CHANGES, đã sửa hết theo quyết định của Sang.
  - [ ] Ảnh máy thật: chưa chụp (máy không có `adb`); theo phiếu §11 A2, chụp 4 trạng thái ở TASK-004.
- Còn chờ người: xác nhận lệch TC-05 (`copyWithPrevious` là `@internal`) khi duyệt PR.
- Ngoài phiếu, không đụng: submodule `specs` lệch gitlink (`M specs`), `staging.jks` untracked ở gốc repo (keystore, không được commit).
- TEST_PLAN: không áp dụng (Sang chốt 20/12 không căn cứ TEST_PLAN travel-spec).

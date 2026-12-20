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

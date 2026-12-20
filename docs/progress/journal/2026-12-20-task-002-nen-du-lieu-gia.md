# 2026-12-20 · TASK-002 · Nền dữ liệu giả và điểm đổi provider

- Người chốt: Sang. Phiếu `TASK-002` (spec commit `c489b35` ở travel-spec) đã duyệt; làm tuần tự từng phiếu. Chạy bản dev: `flutter run -t lib/main_dev.dart` (§11 A1, đã ghi rule 05 ở commit `7cc5d82`).
- Việc đã làm:
  - Ghim 8 package: `flutter_riverpod 3.5.0`, `dio 5.11.1`, `freezed_annotation 3.1.0`, `json_annotation 4.12.0` (dependency); `freezed 4.0.3`, `json_serializable 6.15.2`, `build_runner 2.17.2`, `mocktail 1.0.5` (dev). `pub get` giải được đúng bộ ở phiếu §5, không phải hạ phiên bản (A4). License đọc từ file LICENSE trong pub cache: MIT cho riverpod, dio, freezed, freezed_annotation, mocktail; BSD-3-Clause cho json_annotation, json_serializable, build_runner. Đã điền `.claude/rules/02-tech-stack.md`.
  - `lib/core/network`: `ApiClient` (dio, `API_BASE_URL` từ `--dart-define`), `ApiHeaderInterceptor` (4 header), DTO lỗi freezed, `generateUuidV7` tự viết.
  - `lib/core/result`: `Result<T>` (`Ok`/`Err`), `Failure` sealed (5 nhánh) có `displayMessage`.
  - `lib/core/mock`: `FixtureLoader` (độ trễ giả), `MockScenario` + `mockScenarioProvider` + `scenarioFailure`.
  - `lib/core/di/data_overrides.dart`: 3 provider nền ném `UnimplementedError`, `fakeOverrides`, `remoteOverrides`. `bootstrap.dart`, `main.dart` (bản thật), `main_dev.dart` (bản giả).
  - Fixture `assets/fixtures/common/error_profile_invalid.json` chép từ account.md §3.6; file sinh `api_envelope.{freezed,g}.dart` được commit (A5); `analysis_options.yaml` loại file sinh khỏi analyzer.
- Quyết định nhỏ (không chạm hệ khác):
  - `Failure` dùng subclass trực tiếp (`ApiFailure`, `ServerFailure`, `OfflineFailure`...), không có factory `Failure.api(...)`: redirecting factory của Dart không cho giá trị mặc định của `fieldErrors`.
  - Response đọc dạng chữ (`ResponseType.plain`) rồi tự `jsonDecode`; `validateStatus` luôn đúng. Nhờ vậy body 5xx không phải JSON không làm dio ném lỗi, và mọi lỗi HTTP đi qua đúng một hàm đổi lỗi.
  - 401 chỉ 4 mã `AUTH_TOKEN_MISSING|INVALID|EXPIRED|SESSION_REVOKED` thành `unauthenticated`; 401 mã khác (vd sai mật khẩu) thành `api` để feature xử lý.
  - `ApiClient` thêm `put`, `patch`, `delete` (không gắn Idempotency-Key) ngoài `get`, `post` mà TC yêu cầu, vì phiếu §6 nêu hành vi của chúng; có test.
  - `DioExceptionType.transformTimeout`, `badCertificate`, `badResponse` đổi về `network`; `unknown` chứa `SocketException` đổi về `offline`.
  - `remoteOverrides` không override `fixtureLoaderProvider`: đọc nhầm thì ném `UnimplementedError`, giữ luật "main.dart không đọc fixture". (Vế "`fakeOverrides` không có `apiClientProvider`" đã bỏ ở mục "Sửa theo review" bên dưới.)
- Lệch so với phiếu:
  - Tách một commit `chore(TASK-002)` đứng trước commit `test(`: `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, rule 02, fixture JSON. Test không biên dịch được nếu chưa có package, nên phần ghim phải có trước.
  - Test thêm ngoài TC-01..08 (cùng file §12): UUIDv7 từng bit thời gian, PUT/PATCH/DELETE không key, huỷ request, 4xx không envelope, 200 body không phải envelope, token probe cho `remoteOverrides`, `mockScenarioProvider` đổi được.
  - TC-08 chỉ kiểm bằng `ProviderScope(overrides: fakeOverrides)` bọc `TravelConnectApp(launch: ...)`; `bootstrap()` gọi `runApp` nên không có test riêng (`main.dart`, `bootstrap.dart` không vào lcov, thuộc danh sách "Không có trong báo cáo coverage").
- Vướng, không do phiếu này: test cũ `test/itinerary_flow_test.dart` "Danh sách chuyến đi (RD-11) menu chuyến: xoá sau khi xác nhận" đỏ ở máy này. Đã kiểm bằng `git stash -u` (mã của phiếu cất đi, chỉ còn commit chore): vẫn đỏ, nên không do TASK-002. Không sửa giá trị kỳ vọng, không xoá test. Cần Sang hoặc người xem lại (nghi test phụ thuộc ngày giờ: dựng chuyến bắt đầu `DateTime(2026, 12, 20)` cố định, trùng đúng ngày chạy).
- Bằng chứng DoD:
  - `flutter analyze`: sạch.
  - `flutter test --coverage`: 285 qua, 1 đỏ (test cũ nêu trên) trên tổng 286; trước phiếu 248 cũ, thêm 38 test mới đều xanh. `check-coverage.sh`: toàn hệ 91,3%, tạo chuyến đi 97,3%, hồ sơ 92,8%; file mới trong `core/network|result|mock|di` đều ≥ 94% (trừ `api_envelope.g.dart` sinh tự động, 55%).
  - `flutter build apk --flavor dev --debug`: thành công. `check-android.sh devDebug`: đạt.
  - `grep -rn "LogInterceptor\|print(\|debugPrint(" lib/core/network`: rỗng.
  - Ảnh máy thật: không áp dụng, phiếu không đổi UI (rule 08).

## Review và quyết định sửa (20/12)

- Review: `ecc:flutter-reviewer` APPROVE có điều kiện; agent `reviewer` REQUEST-CHANGES nhẹ. Không lỗi chặn.
- Sang chốt: "Sửa cả 3 trong TASK-002" ⇒ (1) 2xx/204 không body trả `Ok` (contract có 204: `account.md:785`, `place.md:280`, `profile.md:146`, `saved.md:100`); (2) `ApiClient.post` bắt buộc nhận `idempotencyKey` để repository giữ key khi thử lại (NFR-13); (3) override `apiClientProvider` có ở cả `fakeOverrides` và `remoteOverrides` để trộn domain thật với giả. Ghi nợ cho phiếu sau: `API_BASE_URL` rỗng, `Retry-After` của 429, 401 không envelope, log kiểu lỗi parse ở bản debug.
- Hai sửa lint ở file test (bỏ import thừa, `__` thành `_`) nằm trong commit `feat(TASK-002)` `b904693`, không đổi giá trị kỳ vọng.
- Sang chốt: "Ghi BUG-001, sửa ngay" cho test đỏ `test/itinerary_flow_test.dart:170` (xem `docs/progress/bugs/BUG-001.md`).

## Sửa theo review (20/12)

Ghi nhận: Sang chốt "Sửa cả 3 trong TASK-002" → làm 3 sửa dưới đây, treo hard rule #3 đúng một chỗ (TC-02, xem mục "Test thay đổi"). Test đỏ trước ở `565eb26` (`test(TASK-002)`: 4 ca đỏ), code ở commit `feat(TASK-002)` đứng ngay sau.

- (1) 2xx không body (204, hoặc body rỗng/chỉ khoảng trắng) ⇒ `Ok(parse(null))`. `parse` ném lỗi với `null` ⇒ `ServerFailure` như mọi lỗi parse. 2xx có body mà không phải envelope vẫn là `ServerFailure`.
- (2) `ApiClient.post` có `required String idempotencyKey`. `ApiHeaderInterceptor` không tự sinh key nữa; POST mà thiếu key (đi thẳng qua `dio`) rơi vào `assert` (lỗi lập trình, chỉ có hiệu lực ở debug/test). Repository sinh key bằng `generateUuidV7()` một lần cho mỗi thao tác của người dùng và truyền lại đúng key khi thử lại (NFR-13).
- (3) `apiClientProvider` được override ở cả `fakeOverrides` và `remoteOverrides` qua một hằng chung `_apiClientOverride`; `remoteOverrides` vẫn không có `fixtureLoaderProvider`.

Test thay đổi (theo quyết định 20/12, không phải tự sửa cho xanh):
- `test/core/network/api_interceptors_test.dart` TC-02: ca "POST không key thì sinh UUIDv7" mâu thuẫn với quyết định (2) nên đổi thành "POST gắn đúng key caller truyền; GET không có key". Thêm ca "POST qua dio mà thiếu key là lỗi, không gửi request".
- TC-03 (cùng file): hai ca cũ lấy key từ request đầu tiên (do interceptor sinh); nay truyền key cố định ngay từ lần đầu. Kỳ vọng "hai request cùng key" giữ nguyên.
- `api_client_failure_test.dart`: các lệnh `post` cũ chỉ thêm tham số `idempotencyKey` vì đã bắt buộc; không đổi kỳ vọng. Thêm 4 ca 2xx không body.
- `data_overrides_test.dart`: thêm ca "cả hai bản đều có ApiClient". Các ca cũ giữ nguyên.
- Kết quả: `flutter test test/core` 94 qua; `flutter analyze` sạch.


## Trạng thái đóng phiếu (20/12)

- Sang chốt: "Push nhung khong mở PR" ⇒ đã push `app/feat/ui-nen-mock` (travel-connect) và `app/spec/master-plan-ui-mock` (travel-spec), **chưa mở PR**. `/finish-task` TASK-002 chưa xong: còn mở PR `(app)` và ghim commit `specs/` sau khi PR spec merge.
- Suite 295/295 xanh, analyze sạch, build debug + `check-android.sh devDebug` đạt. BUG-001 đã sửa (`d55ebea`).

## PR (20/12)

- Sang chốt: "ok mở PR" ⇒ đã mở travel-spec PR #102 (phiếu, master plan) và travel-connect PR #19 (code TASK-002 + BUG-001), cả hai tiêu đề `(app)`. Máy cài `gh` 2.108.0 bằng winget theo lời Sang ("cài cho tôi"), Sang tự đăng nhập.
- PR #15 của ui-v2 đã đóng chưa merge (19/12), nên PR #19 mang theo toàn bộ code ui-v2 (183 file). Chờ Sang và Nhi quyết cách đưa ui-v2 vào `main`.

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
  - `fakeOverrides` không override `apiClientProvider`, `remoteOverrides` không override `fixtureLoaderProvider`: đọc nhầm provider kia ném `UnimplementedError`, giữ luật "main.dart không đọc fixture".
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

// TASK-022 · TC-14 (eval, rule 07): gọi `travel-backend` staging thật cho phương án chờ chọn, không mock.
// Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
// Ca không token luôn chạy khi có API_BASE_URL. Ca đọc phương án cần thêm
//   --dart-define=STAGING_ID_TOKEN=<ID token tài khoản thử> --dart-define=STAGING_PLAN_JOB_ID=<lượt đã succeeded>
// Không tạo lượt mới để khỏi tốn lượt AI mỗi lần chạy. Chỉ dùng tài khoản dành cho test.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/itinerary_options/data/planner_api.dart';
import 'package:travel_connect/features/itinerary_options/data/remote_plan_options_repository.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');
const _jobId = String.fromEnvironment('STAGING_PLAN_JOB_ID');

const _anyJob = '01900000-0000-7000-8000-0000000c0001';

RemotePlanOptionsRepository _repo(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return RemotePlanOptionsRepository(api: PlannerApi(client));
}

void main() {
  group('phương án trên staging, không token', skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null, () {
    test('GET options không token → chưa đăng nhập', () async {
      final result = await _repo(null).list(_anyJob);

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });

    test('POST report và selection không token → chưa đăng nhập, không ghi gì', () async {
      final repo = _repo(null);

      final report = await repo.report(jobId: _anyJob, optionId: _anyJob, reason: null, idempotencyKey: _anyJob);
      final select = await repo.select(tripId: _anyJob, jobId: _anyJob, optionId: _anyJob, idempotencyKey: _anyJob);

      expect((report as Err).failure, isA<UnauthenticatedFailure>());
      expect((select as Err).failure, isA<UnauthenticatedFailure>());
    });
  });

  group(
    'phương án trên staging, có token tài khoản thử',
    skip: _baseUrl.isEmpty || _idToken.isEmpty || _jobId.isEmpty
        ? 'cần API_BASE_URL, STAGING_ID_TOKEN, STAGING_PLAN_JOB_ID'
        : null,
    () {
      test('TC-14: GET options của lượt thật đọc được, map đủ chi phí và ngày', () async {
        final result = await _repo(_idToken).list(_jobId);

        final options = (result as Ok).value as List;
        expect(options, isNotEmpty);
        expect(options.length, lessThanOrEqualTo(3));
        for (final option in options) {
          expect(option.jobId, _jobId);
          expect(option.estimatedCost, greaterThanOrEqualTo(0));
          expect(option.days, isNotEmpty);
        }
        expect(options.map((o) => o.rank), orderedEquals([...options.map((o) => o.rank)]..sort()));
      });

      // TASK-156 TC-T156-8: chỉ dùng lượt tạo sau khi TASK-140 lên staging (B-30 đóng); lượt cũ có `pace = null`.
      test('TC-T156-8: phương án hợp lệ mang tên nhịp, không trùng, rank liên tục từ 1', () async {
        final result = await _repo(_idToken).list(_jobId);

        final options = ((result as Ok).value as List).cast<PlanOption>();
        final valid = options.where((o) => !o.isAlternative).toList();
        expect(valid, isNotEmpty);
        final names = valid.map((o) => o.name).toList();
        expect(names.every(const {'Khám phá nhiều', 'Vừa phải', 'Thong thả'}.contains), isTrue, reason: '$names');
        expect(names.toSet(), hasLength(names.length));
        expect(options.map((o) => o.rank), orderedEquals([for (var i = 1; i <= options.length; i++) i]));
      });
    },
  );
}

// TASK-101 · TC-15: đọc danh sách đã chặn trên staging thật, chỉ đọc. Bỏ qua khi không truyền API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
// Ca có token cần `--dart-define=STAGING_ID_TOKEN=<token>` của một tài khoản thử.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/profile/data/blocked_people_api.dart';
import 'package:travel_connect/features/profile/data/remote_blocked_people_repository.dart';
import 'package:travel_connect/features/profile/domain/blocked_people_repository.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

RemoteBlockedPeopleRepository _repo(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return RemoteBlockedPeopleRepository(api: BlockedPeopleApi(client));
}

void main() {
  test('không token: đọc và bỏ chặn đều bị từ chối', () async {
    final repo = _repo(null);
    expect(((await repo.fetch()) as Err).failure, isA<UnauthenticatedFailure>());
    expect(
      ((await repo.unblock('01900000-0000-7000-8000-000000000000')) as Err).failure,
      isA<UnauthenticatedFailure>(),
    );
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test(
    'có token: đọc được danh sách',
    () async {
      final page = ((await _repo(_idToken).fetch()) as Ok<BlockedPeoplePage>).value;
      expect(page.total, greaterThanOrEqualTo(page.items.length));
    },
    skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null,
  );
}

// TASK-111 · TC-T111-11, TASK-170 · TC-T170-8: gọi `travel-backend` staging thật cho community-api §2.1, không mock. Bỏ qua khi không truyền
// API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Ca không token luôn chạy. Ca đọc cần ID token của một tài khoản thử trên staging; truyền thêm
// `--dart-define=STAGING_ID_TOKEN=<token>` thì chạy, không truyền thì bỏ qua (CI chưa có tài khoản thật).
// Chỉ đọc hồ sơ của chính tài khoản thử, không theo dõi ai.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/people_api.dart';
import 'package:travel_connect/core/shared/community/data/remote_people_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

ApiClient _client(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return client;
}

void main() {
  test('GET …/profiles/{accountId} không token bị từ chối bằng lỗi chưa đăng nhập', () async {
    final repository = RemotePeopleRepository(PeopleApi(_client(null)));

    final result = await repository.fetchProfile('00000000-0000-7000-8000-000000000000');

    expect((result as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('có token: mở hồ sơ của chính mình theo accountId thì isMe', () async {
    final client = _client(_idToken);
    final me = await client.get(
      '/api/app/v1/community/me/profile',
      parse: (data) {
        final json = data as Map<String, dynamic>;
        return (accountId: json['accountId'] as String, hasAvatar: json['avatar'] != null);
      },
    );
    expect(me, isA<Ok<Object>>(), reason: 'token hết hạn hoặc hồ sơ lỗi');
    final mine = (me as Ok<({String accountId, bool hasAvatar})>).value;

    final result = await RemotePeopleRepository(PeopleApi(client)).fetchProfile(mine.accountId);

    final profile = (result as Ok<PersonProfile>).value;
    expect(profile.isMe, isTrue);
    expect(profile.displayName, isNotEmpty);
    expect(profile.avatar != null, mine.hasAvatar);
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);
}

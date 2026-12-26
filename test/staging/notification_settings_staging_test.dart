// TASK-102 · TC-14: đọc, đổi rồi trả lại loại thông báo trên staging thật. Bỏ qua khi không truyền API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
// Ca có token cần `--dart-define=STAGING_ID_TOKEN=<token>` của một tài khoản thử.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/profile/data/notification_settings_api.dart';
import 'package:travel_connect/features/profile/data/remote_notification_settings_repository.dart';
import 'package:travel_connect/features/profile/domain/notification_settings.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

RemoteNotificationSettingsRepository _repo(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return RemoteNotificationSettingsRepository(api: NotificationSettingsApi(client));
}

NotificationSettings _value(Result<NotificationSettings> result) => (result as Ok<NotificationSettings>).value;

void main() {
  test('không token: đọc và lưu đều bị từ chối', () async {
    final repo = _repo(null);
    expect(((await repo.fetch()) as Err).failure, isA<UnauthenticatedFailure>());
    expect(
      ((await repo.update(NotificationKind.community, on: true)) as Err).failure,
      isA<UnauthenticatedFailure>(),
    );
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test(
    'có token: đổi community, đọc lại thấy giá trị vừa lưu, rồi trả về giá trị đầu',
    () async {
      final repo = _repo(_idToken);
      final before = _value(await repo.fetch());
      final was = before.community!;
      try {
        final saved = _value(await repo.update(NotificationKind.community, on: !was));
        expect(saved.community, !was);
        expect(saved.tripChanges, before.tripChanges);
        expect(_value(await repo.fetch()), saved);
      } finally {
        await repo.update(NotificationKind.community, on: was);
      }
      expect(_value(await repo.fetch()), before);
    },
    skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null,
  );
}

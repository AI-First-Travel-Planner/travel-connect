// TASK-153 · TC-T153-11: gọi `travel-backend` staging thật cho notification-api §2.5, không mock. Bỏ qua khi không
// truyền API_BASE_URL và STAGING_ID_TOKEN. Chạy:
//   flutter test test/staging/push_device_staging_test.dart --dart-define-from-file=config/staging.json \
//     --dart-define=STAGING_ID_TOKEN=<token>
//
// Đăng ký một mã máy mới rồi gỡ ngay, nên không đụng máy thật nào của tài khoản thử.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/network/uuid_v7.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/push_device/data/push_device_api.dart';
import 'package:travel_connect/core/shared/push_device/data/remote_push_device_repository.dart';
import 'package:travel_connect/core/shared/push_device/domain/push_device.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

void main() {
  test('PUT máy mới rồi DELETE hai lần: lần hai báo chưa đăng ký', () async {
    final client = ApiClient(baseUrl: _baseUrl, tokens: const StaticAccessTokenSource(_idToken));
    addTearDown(client.close);
    final repo = RemotePushDeviceRepository(api: PushDeviceApi(client));
    final deviceId = generateUuidV7();

    final put = await repo.register(
      deviceId,
      fcmToken: 'tc-t153-staging',
      permission: PushPermission.unknown,
      appVersion: '1.0.0',
    );
    expect(put, isA<Ok<void>>());
    expect(await repo.unregister(deviceId), isA<Ok<void>>());

    final again = await repo.unregister(deviceId);
    expect(((again as Err<void>).failure as ApiFailure).code, 'NOTIFICATION_DEVICE_NOT_FOUND');
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL và STAGING_ID_TOKEN' : null);
}

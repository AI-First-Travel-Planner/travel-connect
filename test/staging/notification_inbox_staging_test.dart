// TASK-149 · TC-T149-19: gọi `travel-backend` staging thật cho notification-api §2.1, không mock. Bỏ qua khi không
// truyền API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Ca không token luôn chạy. Ca đọc cần ID token của một tài khoản thử trên staging; truyền thêm
// `--dart-define=STAGING_ID_TOKEN=<token>` thì chạy, không truyền thì bỏ qua (CI chưa có tài khoản thật).
// Chỉ đọc, không đánh dấu đã đọc.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/notifications/data/notification_api.dart';
import 'package:travel_connect/core/shared/notifications/data/remote_notification_repository.dart';
import 'package:travel_connect/core/shared/notifications/domain/notification_models.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

RemoteNotificationRepository _repo(String? token) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  addTearDown(client.close);
  return RemoteNotificationRepository(api: NotificationApi(client));
}

void main() {
  test('GET /notification/notifications không token bị từ chối bằng lỗi chưa đăng nhập', () async {
    final result = await _repo(null).fetchPage(limit: 20, offset: 0);

    expect((result as Err).failure, isA<UnauthenticatedFailure>());
  }, skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null);

  test('có token: đọc được hộp thông báo, mỗi dòng có mã, loại, tiêu đề, giờ tạo', () async {
    final result = await _repo(_idToken).fetchPage(limit: 20, offset: 0);

    final page = (result as Ok<NotificationPage>).value;
    expect(page.total, greaterThanOrEqualTo(page.items.length));
    for (final n in page.items) {
      expect(n.id, isNotEmpty);
      expect(n.type, isNotEmpty);
      expect(n.title, isNotEmpty);
      expect(n.createdAt.isUtc, isTrue);
    }
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);

  // TASK-150 · TC-T150-13.
  test('có token: đọc được số chưa đọc, không âm', () async {
    final result = await _repo(_idToken).fetchUnreadCount();

    expect((result as Ok<int>).value, greaterThanOrEqualTo(0));
  }, skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null);
}

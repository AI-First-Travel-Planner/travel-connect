// TASK-014 · TC-13: gọi `travel-backend` staging thật cho account-api §2.7, §2.8, không mock. Bỏ qua khi không
// truyền API_BASE_URL. Chạy:
//   flutter test test/staging --dart-define-from-file=config/staging.json
//
// Ca không token luôn chạy. Ca lưu rồi đọc lại cần ID token của một tài khoản thử trên staging; truyền thêm
// `--dart-define=STAGING_ID_TOKEN=<token>` thì chạy, không truyền thì bỏ qua. Ca lưu ghi đè hồ sơ du lịch của
// tài khoản thử: chỉ dùng tài khoản dành cho test.

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/profile/data/remote_travel_profile_repository.dart';
import 'package:travel_connect/features/profile/data/travel_profile_api.dart';
import 'package:travel_connect/features/profile/domain/travel_preferences.dart';

const _baseUrl = String.fromEnvironment('API_BASE_URL');
const _idToken = String.fromEnvironment('STAGING_ID_TOKEN');

RemoteTravelProfileRepository _repo(String? token, void Function(ApiClient) keep) {
  final client = ApiClient(baseUrl: _baseUrl, tokens: StaticAccessTokenSource(token));
  keep(client);
  return RemoteTravelProfileRepository(api: TravelProfileApi(client));
}

void main() {
  final clients = <ApiClient>[];
  tearDown(() {
    for (final c in clients) {
      c.close();
    }
    clients.clear();
  });

  group('travel-profile trên staging, không token', skip: _baseUrl.isEmpty ? 'chưa truyền API_BASE_URL' : null, () {
    test('GET bị từ chối bằng lỗi chưa đăng nhập', () async {
      final result = await _repo(null, clients.add).fetch();

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });

    test('PUT bị từ chối, không lưu được gì', () async {
      final result = await _repo(null, clients.add).save(const TravelPreferences(style: TravelStyle.budget));

      expect((result as Err).failure, isA<UnauthenticatedFailure>());
    });
  });

  group(
    'travel-profile trên staging, có token tài khoản thử',
    skip: _baseUrl.isEmpty || _idToken.isEmpty ? 'chưa truyền API_BASE_URL hoặc STAGING_ID_TOKEN' : null,
    () {
      test('lưu rồi đọc lại đúng giá trị, phương tiện một giá trị', () async {
        final repo = _repo(_idToken, clients.add);
        const wanted = TravelPreferences(
          interests: {TravelInterest.food, TravelInterest.beach},
          style: TravelStyle.balanced,
          budgetVnd: 5000000,
          transport: TransportMode.privateCar,
        );

        final saved = await repo.save(wanted);
        expect((saved as Ok<TravelPreferences>).value, wanted);

        final read = await repo.fetch();
        expect((read as Ok<TravelPreferences>).value, wanted);
      });
    },
  );
}

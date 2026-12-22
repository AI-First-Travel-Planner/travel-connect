// TASK-014 · TC-01 → TC-05: repository đọc, lưu hồ sơ du lịch qua account-api v1.2 §2.7, §2.8.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/network/api_interceptors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/profile/data/remote_travel_profile_repository.dart';
import 'package:travel_connect/features/profile/data/travel_profile_api.dart';
import 'package:travel_connect/features/profile/domain/travel_preferences.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final ResponseBody Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );

Map<String, dynamic> _ok(Object data) => {'success': true, 'data': data};

const _path = '/api/app/v1/account/me/travel-profile';

void main() {
  late _Adapter adapter;
  late RemoteTravelProfileRepository repo;

  void build(ResponseBody Function(RequestOptions) handler) {
    adapter = _Adapter(handler);
    final client = ApiClient(baseUrl: 'https://api.test', tokens: StaticAccessTokenSource('id-token'), adapter: adapter);
    addTearDown(client.close);
    repo = RemoteTravelProfileRepository(api: TravelProfileApi(client));
  }

  test('TC-01 · đọc đủ 5 field, bỏ updatedAt và field lạ, gửi Bearer', () async {
    build((_) => _json(_ok({
          'age': 29,
          'interests': ['food', 'beach', 'culture_history'],
          'travelStyle': 'balanced',
          'usualBudgetVnd': 8000000,
          'preferredTransport': 'motorbike',
          'updatedAt': '2026-12-22T03:00:00Z',
          'campaign': 'trường lạ, phải bị bỏ qua',
        })));

    final result = await repo.fetch();

    final p = (result as Ok<TravelPreferences>).value;
    final request = adapter.requests.single;
    expect(request.method, 'GET');
    expect(request.path, _path);
    expect(request.headers['Authorization'], 'Bearer id-token');
    expect(p.age, 29);
    expect(p.interests, {TravelInterest.food, TravelInterest.beach, TravelInterest.cultureHistory});
    expect(p.style, TravelStyle.balanced);
    expect(p.budgetVnd, 8000000);
    expect(p.transport, TransportMode.motorbike);
  });

  test('TC-02 · hồ sơ chưa từng lưu: mọi field null là hồ sơ trống, không lỗi', () async {
    build((_) => _json(_ok({
          'age': null,
          'interests': null,
          'travelStyle': null,
          'usualBudgetVnd': null,
          'preferredTransport': null,
          'updatedAt': null,
        })));

    final p = ((await repo.fetch()) as Ok<TravelPreferences>).value;

    expect(p, TravelPreferences.empty);
    expect(p.isEmpty, isTrue);
  });

  test('TC-03 · giá trị enum lạ coi như chưa chọn, các field khác vẫn đọc', () async {
    build((_) => _json(_ok({
          'age': 40,
          'interests': ['food', 'skiing'],
          'travelStyle': 'luxury',
          'usualBudgetVnd': 3000000,
          'preferredTransport': 'boat',
        })));

    final p = ((await repo.fetch()) as Ok<TravelPreferences>).value;

    expect(p.age, 40);
    expect(p.interests, {TravelInterest.food});
    expect(p.style, isNull);
    expect(p.budgetVnd, 3000000);
    expect(p.transport, isNull);
  });

  test('TC-04 · lưu gửi PUT đủ 5 khoá, sở thích trống là null, không updatedAt, không Idempotency-Key', () async {
    build((_) => _json(_ok({
          'age': null,
          'interests': null,
          'travelStyle': 'comfort',
          'usualBudgetVnd': 5000000,
          'preferredTransport': 'private_car',
          'updatedAt': '2026-12-22T03:00:00Z',
        })));

    final result = await repo.save(const TravelPreferences(
      style: TravelStyle.comfort,
      budgetVnd: 5000000,
      transport: TransportMode.privateCar,
    ));

    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, _path);
    expect(request.data, {
      'age': null,
      'interests': null,
      'travelStyle': 'comfort',
      'usualBudgetVnd': 5000000,
      'preferredTransport': 'private_car',
    });
    expect(request.headers.containsKey('Idempotency-Key'), isFalse);
    expect((result as Ok<TravelPreferences>).value.transport, TransportMode.privateCar);
  });

  test('TC-04b · sở thích gửi theo thứ tự danh mục, không trùng', () async {
    build((options) => _json(_ok({...options.data as Map<String, dynamic>})));

    await repo.save(const TravelPreferences(
      interests: {TravelInterest.relaxation, TravelInterest.food, TravelInterest.cultureHistory},
    ));

    expect((adapter.requests.single.data as Map)['interests'], ['food', 'culture_history', 'relaxation']);
  });

  test('TC-05 · 422 ACCOUNT_PROFILE_INVALID trả ApiFailure mang fieldErrors', () async {
    build((_) => _json({
          'success': false,
          'error': {
            'code': 'ACCOUNT_PROFILE_INVALID',
            'messageVi': 'Hồ sơ có trường chưa hợp lệ.',
            'messageEn': 'Some profile fields are invalid.',
            'details': {
              'correlationId': 'c-1',
              'fieldErrors': [
                {
                  'field': 'usualBudgetVnd',
                  'code': 'ACCOUNT_PROFILE_BUDGET_NOT_POSITIVE',
                  'messageVi': 'Ngân sách phải lớn hơn 0.',
                },
              ],
            },
          },
        }, status: 422));

    final result = await repo.save(const TravelPreferences(budgetVnd: 1));

    final failure = (result as Err).failure as ApiFailure;
    expect(failure.code, 'ACCOUNT_PROFILE_INVALID');
    expect(failure.fieldErrors.single.field, 'usualBudgetVnd');
    expect(failure.fieldErrors.single.messageVi, 'Ngân sách phải lớn hơn 0.');
  });
}

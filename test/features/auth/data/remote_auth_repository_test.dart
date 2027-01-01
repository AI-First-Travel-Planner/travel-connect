import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/debug_log/logger/debug_log_redactor.dart';
import 'package:travel_connect/core/network/api_client.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/data/auth_api.dart';
import 'package:travel_connect/features/auth/data/dto/auth_dto.dart';
import 'package:travel_connect/features/auth/data/remote_auth_repository.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/domain/auth_repository.dart';
import 'package:travel_connect/features/auth/domain/identity_client.dart';

class _MockIdentityClient extends Mock implements IdentityClient {}

class _MockApi extends Mock implements AuthApi {}

/// Máy chủ không bao giờ trả lời yêu cầu đăng xuất.
class _HangingAuthApi extends Mock implements AuthApi {
  @override
  Future<Result<SignOutDto>> signOut() => Completer<Result<SignOutDto>>().future;
}

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.handler);

  final ResponseBody Function(RequestOptions options, int callIndex) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options, requests.length - 1);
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

Map<String, dynamic> _accountJson({
  String id = '01940000-0000-7000-8000-0000000a0001',
  String? displayName = 'Nguyễn An',
  String? email = 'an.nguyen@example.com',
  List<String> signInMethods = const ['email_password'],
  String emailVerification = 'unverified',
}) =>
    {
      'id': id,
      'displayName': displayName,
      'email': email,
      'phoneNumber': null,
      'signInMethods': signInMethods,
      'emailVerification': emailVerification,
      'consent': {
        'termsVersion': '2026-12-19',
        'acceptedAt': '2026-12-19T02:10:00Z',
      },
      'contactEmail': null,
      'contactEmailVerification': null,
      'createdAt': '2026-12-19T02:10:00Z',
    };

const _key = '01940000-0000-7000-8000-00000000000a';

ResponseBody _unauthenticated([String code = 'AUTH_TOKEN_INVALID']) => _json({
      'success': false,
      'error': {'code': code, 'messageVi': 'Phiên đăng nhập không hợp lệ.'},
    }, status: 401);

ResponseBody _dropped(RequestOptions options, DioExceptionType type) =>
    throw DioException(requestOptions: options, type: type);

void main() {
  late _MockIdentityClient identity;

  setUp(() {
    identity = _MockIdentityClient();
    when(() => identity.idToken(forceRefresh: false)).thenAnswer((_) async => 'id-token-1');
    when(() => identity.idToken(forceRefresh: true)).thenAnswer((_) async => 'id-token-2');
    when(() => identity.signOut()).thenAnswer((_) async {});
  });

  RemoteAuthRepository repo(_RecordingAdapter adapter) {
    final client = ApiClient(
      baseUrl: 'https://travel-backend.test',
      tokens: IdentityAccessTokenSource(identity),
      adapter: adapter,
    );
    return RemoteAuthRepository(api: AuthApi(client), identity: identity, keyGenerator: () => _key);
  }

  group('RemoteAuthRepository khớp travel-backend (account-api v1.2)', () {
    test('fetchLegal gọi GET /account/legal và map đúng trường', () async {
      final adapter = _RecordingAdapter(
        (_, _) => _json({
          'success': true,
          'data': {
            'termsVersion': 'mock-1',
            'termsUrl': 'https://example.invalid/terms',
            'privacyPolicyUrl': 'https://example.invalid/privacy',
          },
        }),
      );

      final result = await repo(adapter).fetchLegal();
      expect(result, isA<Ok<LegalInfo>>());
      final legal = (result as Ok<LegalInfo>).value;
      expect(legal.termsVersion, 'mock-1');
      expect(adapter.requests.single.path, AuthApiPaths.legal);
      expect(adapter.requests.single.headers['Authorization'], 'Bearer id-token-1');
    });

    test('registerWithEmail gửi POST /account/me kèm displayName, consent và Idempotency-Key', () async {
      when(() => identity.signUpWithEmail('an@example.com', 'MatKhau#2026')).thenAnswer(
        (_) async => const Ok(IdentitySession(email: 'an@example.com', signInMethod: SignInMethod.emailPassword)),
      );
      final adapter = _RecordingAdapter((_, _) => _json({'success': true, 'data': _accountJson()}, status: 201));

      final result = await repo(adapter).registerWithEmail(
        displayName: '  Nguyễn An  ',
        email: '  an@example.com  ',
        password: 'MatKhau#2026',
        termsVersion: '2026-12-19',
      );

      expect(result, isA<Ok<AuthAccount>>());
      final account = (result as Ok<AuthAccount>).value;
      expect(account.displayName, 'Nguyễn An');
      expect(account.emailVerification, EmailVerificationStatus.unverified);
      final req = adapter.requests.single;
      expect(req.path, AuthApiPaths.me);
      expect(req.method, 'POST');
      expect(req.headers['Idempotency-Key'], _key);
      expect(req.data, {
        'consent': {'accepted': true, 'termsVersion': '2026-12-19'},
        'displayName': 'Nguyễn An',
      });
    });

    test('signInWithGoogle trả NeedsConsent khi backend báo 403 ACCOUNT_NOT_REGISTERED', () async {
      when(() => identity.signInWithGoogle()).thenAnswer(
        (_) async => const Ok(
          IdentitySession(email: 'binh@gmail.com', displayName: 'Trần Bình', signInMethod: SignInMethod.google),
        ),
      );
      final adapter = _RecordingAdapter(
        (_, _) => _json(
          {
            'success': false,
            'error': {
              'code': 'ACCOUNT_NOT_REGISTERED',
              'messageVi': 'Vui lòng xác nhận đủ 18 tuổi và đồng ý điều khoản để tiếp tục.',
            },
          },
          status: 403,
        ),
      );

      final result = await repo(adapter).signInWithGoogle();
      expect(result, isA<Ok<SignInOutcome>>());
      final outcome = (result as Ok<SignInOutcome>).value;
      expect(outcome, isA<NeedsConsent>());
      expect((outcome as NeedsConsent).displayName, 'Trần Bình');
    });

    test('signInWithGoogle trả SignInCancelled khi người dùng đóng hộp chọn tài khoản', () async {
      when(() => identity.signInWithGoogle()).thenAnswer((_) async => const Ok(null));
      final adapter = _RecordingAdapter((_, _) => _json({'success': true, 'data': _accountJson()}));

      final result = await repo(adapter).signInWithGoogle();
      expect((result as Ok<SignInOutcome>).value, isA<SignInCancelled>());
      expect(adapter.requests, isEmpty);
    });

    test('completeGoogleSignUp không gửi displayName khi null để backend lấy claim name', () async {
      final adapter = _RecordingAdapter(
        (_, _) => _json(
          {
            'success': true,
            'data': _accountJson(
              displayName: 'Trần Bình',
              signInMethods: ['google'],
              emailVerification: 'not_required',
            ),
          },
          status: 201,
        ),
      );

      final result = await repo(adapter).completeGoogleSignUp(termsVersion: '2026-12-19', idempotencyKey: 'k-google');
      expect(result, isA<Ok<AuthAccount>>());
      final account = (result as Ok<AuthAccount>).value;
      expect(account.emailVerification, EmailVerificationStatus.notRequired);
      expect(account.isGoogleOnly, isTrue);
      expect(adapter.requests.single.headers['Idempotency-Key'], 'k-google');
      expect(adapter.requests.single.data, {
        'consent': {'accepted': true, 'termsVersion': '2026-12-19'},
      });
    });

    test('fetchAccount tự refresh token 1 lần khi nhận 401 AUTH_TOKEN_EXPIRED', () async {
      final adapter = _RecordingAdapter(
        (_, index) => index == 0
            ? _json(
                {
                  'success': false,
                  'error': {'code': 'AUTH_TOKEN_EXPIRED', 'messageVi': 'Phiên đăng nhập đã hết hạn.'},
                },
                status: 401,
              )
            : _json({'success': true, 'data': _accountJson(emailVerification: 'verified')}),
      );

      final result = await repo(adapter).fetchAccount();
      expect(result, isA<Ok<AuthAccount>>());
      verify(() => identity.idToken(forceRefresh: true)).called(1);
      expect(adapter.requests.length, 2);
    });

    group('fetchAccount(forceRefresh: true) — TASK-018 TC-07', () {
      ResponseBody unauthenticated(String code) => _json(
            {
              'success': false,
              'error': {'code': code, 'messageVi': 'Cần đăng nhập.'},
            },
            status: 401,
          );

      test('làm mới token trước rồi mới GET /me', () async {
        final adapter = _RecordingAdapter((_, _) => _json({'success': true, 'data': _accountJson()}));

        final result = await repo(adapter).fetchAccount(forceRefresh: true);

        expect(result, isA<Ok<AuthAccount>>());
        verifyInOrder([
          () => identity.idToken(forceRefresh: true),
          () => identity.idToken(forceRefresh: false),
        ]);
        expect(adapter.requests.length, 1);
      });

      test('mất mạng + làm mới trả null: giữ NetworkFailure, không đổi thành hết phiên', () async {
        when(() => identity.idToken(forceRefresh: true)).thenAnswer((_) async => null);
        final adapter = _RecordingAdapter(
          (options, _) => throw DioException(requestOptions: options, type: DioExceptionType.receiveTimeout),
        );

        final result = await repo(adapter).fetchAccount(forceRefresh: true);

        expect(result, isA<Err<AuthAccount>>());
        expect((result as Err<AuthAccount>).failure, isA<NetworkFailure>());
        expect(adapter.requests.length, 1);
      });

      test('mất kết nối + làm mới trả null: OfflineFailure', () async {
        when(() => identity.idToken(forceRefresh: true)).thenAnswer((_) async => null);
        final adapter = _RecordingAdapter(
          (options, _) => throw DioException(requestOptions: options, type: DioExceptionType.connectionError),
        );

        final result = await repo(adapter).fetchAccount(forceRefresh: true);

        expect((result as Err<AuthAccount>).failure, isA<OfflineFailure>());
        expect(adapter.requests.length, 1);
      });

      test('chưa đăng nhập: không gắn Authorization, 401 AUTH_TOKEN_MISSING, không thử lại', () async {
        when(() => identity.idToken(forceRefresh: true)).thenAnswer((_) async => null);
        when(() => identity.idToken(forceRefresh: false)).thenAnswer((_) async => null);
        final adapter = _RecordingAdapter((_, _) => unauthenticated('AUTH_TOKEN_MISSING'));

        final result = await repo(adapter).fetchAccount(forceRefresh: true);

        final failure = (result as Err<AuthAccount>).failure;
        expect(failure, isA<UnauthenticatedFailure>());
        expect((failure as UnauthenticatedFailure).code, 'AUTH_TOKEN_MISSING');
        expect(adapter.requests.length, 1);
        expect(adapter.requests.single.headers.containsKey('Authorization'), isFalse);
      });

      test('làm mới trả null nhưng GET /me 200: vẫn trả account, không tự kết luận', () async {
        when(() => identity.idToken(forceRefresh: true)).thenAnswer((_) async => null);
        final adapter = _RecordingAdapter((_, _) => _json({'success': true, 'data': _accountJson()}));

        final result = await repo(adapter).fetchAccount(forceRefresh: true);

        expect(result, isA<Ok<AuthAccount>>());
        expect(adapter.requests.length, 1);
      });
    });

    test('requestPasswordReset giữ được details.reason khi trả 409', () async {
      final adapter = _RecordingAdapter(
        (_, _) => _json(
          {
            'success': false,
            'error': {
              'code': 'ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE',
              'messageVi': 'Chưa đặt lại mật khẩu được cho email này (xem lý do).',
              'details': {'reason': 'google_only'},
            },
          },
          status: 409,
        ),
      );

      final result = await repo(adapter).requestPasswordReset('binh@gmail.com');
      expect(result, isA<Err<bool>>());
      final failure = (result as Err<bool>).failure as ApiFailure;
      expect(failure.code, 'ACCOUNT_PASSWORD_RESET_NOT_AVAILABLE');
      expect(failure.reason, 'google_only');
      expect(adapter.requests.single.headers['Idempotency-Key'], _key);
    });

    test('signOut gửi POST không có Idempotency-Key và coi 401 là đã đăng xuất', () async {
      final adapter = _RecordingAdapter(
        (_, _) => _json(
          {
            'success': false,
            'error': {'code': 'AUTH_SESSION_REVOKED', 'messageVi': 'Bạn đã đăng xuất.'},
          },
          status: 401,
        ),
      );

      final result = await repo(adapter).signOut();
      expect(result, isA<Ok<DateTime?>>());
      expect((result as Ok<DateTime?>).value, isNull);
      expect(adapter.requests.single.path, AuthApiPaths.signOut);
      expect(adapter.requests.single.headers.containsKey('Idempotency-Key'), isFalse);
      verify(() => identity.signOut()).called(1);
    });

    group('signOut (§2.6, TASK-015 TC-02, TC-06)', () {
      Map<String, Object?> error(String code) => {
            'success': false,
            'error': {'code': code, 'messageVi': 'Lỗi.'},
          };

      test('200: POST không body, không Idempotency-Key, trả thời điểm máy chủ thu hồi', () async {
        final adapter = _RecordingAdapter(
          (_, _) => _json({
            'success': true,
            'data': {'signedOutAt': '2026-12-25T03:00:00Z'},
          }),
        );

        final result = await repo(adapter).signOut();

        expect((result as Ok<DateTime?>).value, DateTime.utc(2026, 12, 25, 3));
        final request = adapter.requests.single;
        expect(request.method, 'POST');
        expect(request.path, '/api/app/v1/account/sign-out');
        expect(request.data, isNull);
        expect(request.headers.containsKey('Idempotency-Key'), isFalse);
        verify(() => identity.signOut()).called(1);
      });

      final unconfirmed = <String, ResponseBody Function()>{
        '401 AUTH_TOKEN_EXPIRED': () => _json(error('AUTH_TOKEN_EXPIRED'), status: 401),
        '500': () => _json(error('COMMON_INTERNAL_ERROR'), status: 500),
        'mất mạng': () => throw DioException.connectionError(requestOptions: RequestOptions(), reason: 'mất mạng'),
        '200 thiếu signedOutAt': () => _json({'success': true, 'data': <String, Object?>{}}),
        '200 signedOutAt không phải ngày': () => _json({
              'success': true,
              'data': {'signedOutAt': 'hôm nay'},
            }),
      };
      for (final MapEntry(key: name, value: answer) in unconfirmed.entries) {
        test('$name: vẫn đóng phiên trên máy, trả Ok(null)', () async {
          final adapter = _RecordingAdapter((_, _) => answer());

          final result = await repo(adapter).signOut();

          expect((result as Ok<DateTime?>).value, isNull);
          expect(adapter.requests, hasLength(1));
          verify(() => identity.signOut()).called(1);
        });
      }

      test('SDK không đóng được phiên: Err, gọi lại được', () async {
        var broken = true;
        when(() => identity.signOut()).thenAnswer((_) async {
          if (broken) throw StateError('SDK');
        });
        final target = repo(_RecordingAdapter((_, _) => _json(error('AUTH_SESSION_REVOKED'), status: 401)));

        expect(await target.signOut(), isA<Err<DateTime?>>());
        broken = false;
        expect(await target.signOut(), isA<Ok<DateTime?>>());
      });

      testWidgets('máy chủ treo: sau 5 giây trả Ok(null), phiên trên máy đã đóng', (tester) async {
        final api = _HangingAuthApi();
        Result<DateTime?>? result;
        unawaited(RemoteAuthRepository(api: api, identity: identity).signOut().then((r) => result = r));

        await tester.pump(const Duration(milliseconds: 4900));
        expect(result, isNull);
        verifyNever(() => identity.signOut());
        await tester.pump(const Duration(milliseconds: 200));
        expect((result! as Ok<DateTime?>).value, isNull);
        verify(() => identity.signOut()).called(1);
      });

      test('closeLocalSession chỉ đóng phiên trên máy; SDK lỗi thì Err', () async {
        final adapter = _RecordingAdapter((_, _) => fail('không được gọi mạng'));

        expect(await repo(adapter).closeLocalSession(), isA<Ok<void>>());
        when(() => identity.signOut()).thenThrow(StateError('SDK'));
        expect(await repo(adapter).closeLocalSession(), isA<Err<void>>());
        expect(adapter.requests, isEmpty);
      });
    });

    group('deleteAccount (§2.9, BUG-008)', () {
      for (final status in [200, 401]) {
        test('$status mà SDK lỗi: tài khoản đã xoá nên vẫn Ok (TASK-015 TC-09)', () async {
          when(() => identity.signOut()).thenThrow(StateError('SDK'));
          var lost = status == 401;
          final adapter = _RecordingAdapter((options, _) {
            // 401 chỉ là đã xoá khi gọi lại sau lần mất kết nối (BUG-043).
            if (lost) return _dropped(options, DioExceptionType.connectionError);
            return status == 200
                ? _json({
                    'success': true,
                    'data': {'deletedAt': '2026-12-22T09:00:00Z'},
                  })
                : _unauthenticated();
          });
          final repository = repo(adapter);
          if (lost) {
            await repository.deleteAccount();
            lost = false;
            adapter.requests.clear();
          }

          expect(await repository.deleteAccount(), isA<Ok<DateTime?>>());
          expect(adapter.requests.single.method, 'DELETE');
        });
      }

      test('200: gửi DELETE /me không Idempotency-Key, trả deletedAt và đăng xuất danh tính', () async {
        final adapter = _RecordingAdapter(
          (_, _) => _json({
            'success': true,
            'data': {'deletedAt': '2026-12-22T09:00:00Z'},
          }),
        );

        final result = await repo(adapter).deleteAccount();

        expect(result, isA<Ok<DateTime?>>());
        expect((result as Ok<DateTime?>).value, DateTime.utc(2026, 12, 22, 9));
        expect(adapter.requests.single.method, 'DELETE');
        expect(adapter.requests.single.path, AuthApiPaths.me);
        expect(adapter.requests.single.headers.containsKey('Idempotency-Key'), isFalse);
        verify(() => identity.signOut()).called(1);
      });

      for (final (name, first) in <(String, ResponseBody Function(RequestOptions))>[
        ('mất kết nối', (options) => _dropped(options, DioExceptionType.connectionError)),
        ('hết thời gian chờ', (options) => _dropped(options, DioExceptionType.receiveTimeout)),
        (
          '503',
          (_) => _json({
                'success': false,
                'error': {'code': 'COMMON_SERVICE_UNAVAILABLE', 'messageVi': 'Dịch vụ tạm gián đoạn.'},
              }, status: 503),
        ),
      ]) {
        test('$name rồi gọi lại nhận 401: danh tính đã xoá ở lần gọi trước, coi như đã xoá và đăng xuất trên máy',
            () async {
          final adapter = _RecordingAdapter((options, call) => call == 0 ? first(options) : _unauthenticated());
          final repository = repo(adapter);

          expect(await repository.deleteAccount(), isA<Err<DateTime?>>());
          final result = await repository.deleteAccount();

          expect(result, isA<Ok<DateTime?>>());
          expect((result as Ok<DateTime?>).value, isNull);
          verify(() => identity.signOut()).called(1);
        });
      }

      for (final code in ['AUTH_TOKEN_MISSING', 'AUTH_TOKEN_INVALID', 'AUTH_TOKEN_EXPIRED', 'AUTH_SESSION_REVOKED']) {
        test('BUG-043 · lần gọi đầu nhận 401 $code: tài khoản chưa xoá, trả lỗi', () async {
          final adapter = _RecordingAdapter((_, _) => _unauthenticated(code));
          final repository = repo(adapter);

          // Gọi lại sau một 401 cũng vậy: máy chủ từ chối trước khi xoá.
          for (var i = 0; i < 2; i++) {
            final result = await repository.deleteAccount();
            expect(result, isA<Err<DateTime?>>());
            expect((result as Err<DateTime?>).failure, isA<UnauthenticatedFailure>());
          }
          verifyNever(() => identity.signOut());
        });
      }

      test('BUG-043 · mất kết nối rồi đọc lại được tài khoản: lần xoá đó chưa thành, 401 sau đó là lỗi', () async {
        final adapter = _RecordingAdapter((options, call) => switch (call) {
              0 => _dropped(options, DioExceptionType.connectionError),
              1 => _json({'success': true, 'data': _accountJson()}),
              _ => _unauthenticated(),
            });
        final repository = repo(adapter);
        await repository.deleteAccount();
        expect(await repository.fetchAccount(), isA<Ok<AuthAccount>>());

        expect(await repository.deleteAccount(), isA<Err<DateTime?>>());
        verifyNever(() => identity.signOut());
      });

      test('BUG-043 · lần xoá chưa rõ kết quả của phiên trước không tính cho phiên sau', () async {
        final adapter = _RecordingAdapter(
          (options, call) =>
              call == 0 ? _dropped(options, DioExceptionType.connectionError) : _unauthenticated(),
        );
        final repository = repo(adapter);
        await repository.deleteAccount();
        await repository.closeLocalSession();

        expect(await repository.deleteAccount(), isA<Err<DateTime?>>());
      });

      // Danh tính đã xoá thì Backend vẫn cho gọi lại DELETE; mã này ở DELETE là token bị thu hồi, tài khoản còn.
      test('BUG-044 · mất kết nối rồi gọi lại nhận 401 AUTH_SESSION_REVOKED: tài khoản chưa xoá, trả lỗi', () async {
        final adapter = _RecordingAdapter(
          (options, call) =>
              call == 0 ? _dropped(options, DioExceptionType.connectionError) : _unauthenticated('AUTH_SESSION_REVOKED'),
        );
        final repository = repo(adapter);
        await repository.deleteAccount();

        final result = await repository.deleteAccount();
        expect(result, isA<Err<DateTime?>>());
        expect((result as Err<DateTime?>).failure, isA<UnauthenticatedFailure>());
        verifyNever(() => identity.signOut());
      });

      test('200 mà deletedAt không phải ngày: vẫn là đã xoá, không ném lỗi', () async {
        final adapter = _RecordingAdapter(
          (_, _) => _json({
            'success': true,
            'data': {'deletedAt': 'hôm nay'},
          }),
        );

        expect(((await repo(adapter).deleteAccount()) as Ok<DateTime?>).value, isNull);
        verify(() => identity.signOut()).called(1);
      });

      test('503: trả lỗi kèm mã tham chiếu, giữ phiên để thử lại', () async {
        final adapter = _RecordingAdapter(
          (_, _) => _json(
            {
              'success': false,
              'error': {'code': 'COMMON_SERVICE_UNAVAILABLE', 'messageVi': 'Dịch vụ tạm gián đoạn.'},
            },
            status: 503,
          ),
        );

        final result = await repo(adapter).deleteAccount();

        expect(result, isA<Err<DateTime?>>());
        expect((result as Err<DateTime?>).failure, isA<ServerFailure>());
        verifyNever(() => identity.signOut());
      });
    });

    test('enum lạ từ server map về unknown, không throw', () async {
      final adapter = _RecordingAdapter(
        (_, _) => _json({
          'success': true,
          'data': _accountJson(signInMethods: ['passkey'], emailVerification: 'pending_v2'),
        }),
      );

      final result = await repo(adapter).fetchAccount();
      final account = (result as Ok<AuthAccount>).value;
      expect(account.signInMethods, [SignInMethod.unknown]);
      expect(account.emailVerification, EmailVerificationStatus.unknown);
    });
  });

  group('TASK-173 · số điện thoại (account-api §2.11, §2.12)', () {
    const phone = '+84901234567';
    const signedIn = 'custom-token-1';
    final account = {
      ..._accountJson(email: null, signInMethods: const ['phone_password'], emailVerification: 'not_required'),
      'phoneNumber': phone,
    };
    ResponseBody signedInBody(int status) => _json(
          {
            'success': true,
            'data': {'customToken': signedIn, 'account': account},
          },
          status: status,
        );
    ResponseBody errorBody(String code, int status) => _json(
          {
            'success': false,
            'error': {'code': code, 'messageVi': 'Câu của $code'},
          },
          status: status,
        );
    Future<Result<AuthAccount>> register(RemoteAuthRepository repository, {String key = _key}) =>
        repository.registerWithPhone(
          displayName: '  Nguyễn An  ',
          password: 'MatKhau#2026',
          termsVersion: '2026-12-19',
          idempotencyKey: key,
        );

    setUp(() => when(() => identity.signInWithCustomToken(any())).thenAnswer((_) async => const Ok(null)));

    test('TC-T173-3 · đăng ký gửi đúng 4 trường, không có số; mở phiên bằng customToken', () async {
      final adapter = _RecordingAdapter((_, _) => signedInBody(201));

      final created = (await register(repo(adapter)) as Ok<AuthAccount>).value;

      final req = adapter.requests.single;
      expect(req.path, '/api/app/v1/account/phone-registrations');
      expect(req.method, 'POST');
      expect(req.headers['Authorization'], 'Bearer id-token-1');
      expect(req.data, {
        'password': 'MatKhau#2026',
        'displayName': 'Nguyễn An',
        'consent': {'accepted': true, 'termsVersion': '2026-12-19'},
      });
      verify(() => identity.signInWithCustomToken(signedIn)).called(1);
      expect(created.phoneNumber, phone);
      expect(created.email, isNull);
      expect(created.signInMethods, [SignInMethod.phonePassword]);
    });

    test('TC-T173-4 · 503 rồi 201 với cùng khoá truyền vào', () async {
      final adapter = _RecordingAdapter(
        (_, index) => index == 0 ? errorBody('COMMON_SERVICE_UNAVAILABLE', 503) : signedInBody(201),
      );
      final repository = repo(adapter);

      expect((await register(repository, key: 'khoa-1') as Err).failure, isA<ServerFailure>());
      verifyNever(() => identity.signInWithCustomToken(any()));
      expect(await register(repository, key: 'khoa-1'), isA<Ok<AuthAccount>>());

      expect(adapter.requests.map((r) => r.headers['Idempotency-Key']), ['khoa-1', 'khoa-1']);
    });

    test('TC-T173-25 · 201 mà không mở được phiên thì trả mã riêng, kể cả khi mất mạng', () async {
      for (final failure in const <Failure>[OfflineFailure(), ApiFailure(code: 'AUTH_IDENTITY_UNKNOWN')]) {
        when(() => identity.signInWithCustomToken(any())).thenAnswer((_) async => Err(failure));

        final result = await register(repo(_RecordingAdapter((_, _) => signedInBody(201))));

        expect((result as Err).failure, isA<ApiFailure>().having((f) => f.code, 'code', 'AUTH_PHONE_SESSION_NOT_OPENED'));
      }
    });

    test('TC-T173-5 · đăng nhập không có Idempotency-Key, không gọi đăng nhập email', () async {
      final adapter = _RecordingAdapter((_, _) => signedInBody(200));

      final result = await repo(adapter).signInWithPhone(phoneNumber: phone, password: 'MatKhau#2026');

      expect((result as Ok<AuthAccount>).value.phoneNumber, phone);
      final req = adapter.requests.single;
      expect(req.path, '/api/app/v1/account/sessions');
      expect(req.data, {'phoneNumber': phone, 'password': 'MatKhau#2026'});
      expect(req.headers.containsKey('Idempotency-Key'), isFalse);
      verify(() => identity.signInWithCustomToken(signedIn)).called(1);
      verifyNever(() => identity.signInWithEmail(any(), any()));
    });

    const refused = {'AUTH_INVALID_CREDENTIALS': 401, 'AUTH_SIGN_IN_LOCKED': 429};
    refused.forEach((code, status) {
      test('TC-T173-6 · $status $code là lỗi nghiệp vụ, không phải hết phiên', () async {
        final adapter = _RecordingAdapter((_, _) => errorBody(code, status));

        final result = await repo(adapter).signInWithPhone(phoneNumber: phone, password: 'sai');

        expect((result as Err).failure, isA<ApiFailure>().having((f) => f.code, 'code', code));
        verifyNever(() => identity.signInWithCustomToken(any()));
      });
    });

    test('gửi mã và kiểm mã đi thẳng qua seam danh tính', () async {
      final ticket = PhoneCodeTicket(
        phoneNumber: phone,
        resendIn: const Duration(seconds: 60),
        codeSent: true,
        autoVerified: Completer<void>().future,
      );
      when(() => identity.sendPhoneCode(phone)).thenAnswer((_) async => Ok(ticket));
      when(() => identity.verifyPhoneCode(phone, smsCode: '123456')).thenAnswer((_) async => const Ok(null));
      final repository = repo(_RecordingAdapter((_, _) => fail('không gọi máy chủ')));

      expect((await repository.sendPhoneCode(phone) as Ok).value, same(ticket));
      expect(await repository.verifyPhoneCode(phone, smsCode: '123456'), isA<Ok<void>>());
    });

    test('TC-T173-27 · bộ che log không để lộ số, mật khẩu, customToken', () async {
      final adapter = _RecordingAdapter((_, _) => signedInBody(200));
      await repo(adapter).signInWithPhone(phoneNumber: phone, password: 'MatKhau#2026');
      await register(repo(adapter));
      const redactor = DebugLogRedactor();
      final logged = [
        for (final req in adapter.requests) redactor.body(req.data, isRequest: true),
        redactor.body(jsonEncode({'customToken': signedIn, 'account': account}), isRequest: false),
      ].join('\n');

      expect(logged, contains('displayName'));
      expect(logged, isNot(contains('901234567')));
      expect(logged, isNot(contains('MatKhau#2026')));
      expect(logged, isNot(contains(signedIn)));
    });

    group('TASK-174 · đặt lại mật khẩu (account-api §2.13)', () {
      Future<Result<AuthAccount>> reset(RemoteAuthRepository repository) =>
          repository.resetPasswordWithPhone(newPassword: 'MatKhau#2027', idempotencyKey: 'khoa-1');

      test('TC-T174-1 · body chỉ có newPassword, có khoá, mở phiên bằng customToken', () async {
        final adapter = _RecordingAdapter((_, _) => signedInBody(200));

        final saved = (await reset(repo(adapter)) as Ok<AuthAccount>).value;

        final req = adapter.requests.single;
        expect(req.path, '/api/app/v1/account/phone-password-resets');
        expect(req.method, 'POST');
        expect(req.headers['Authorization'], 'Bearer id-token-1');
        expect(req.headers['Idempotency-Key'], 'khoa-1');
        expect(req.data, {'newPassword': 'MatKhau#2027'});
        verify(() => identity.signInWithCustomToken(signedIn)).called(1);
        expect(saved.phoneNumber, phone);
      });

      test('TC-T174-2 · 403, 401 giữ đúng loại lỗi, không mở phiên', () async {
        final missing = await reset(repo(_RecordingAdapter((_, _) => errorBody('ACCOUNT_NOT_REGISTERED', 403))));
        expect((missing as Err).failure, isA<ApiFailure>().having((f) => f.code, 'code', 'ACCOUNT_NOT_REGISTERED'));

        final revoked = await reset(repo(_RecordingAdapter((_, _) => errorBody('AUTH_SESSION_REVOKED', 401))));
        expect((revoked as Err).failure, isA<UnauthenticatedFailure>());
        verifyNever(() => identity.signInWithCustomToken(any()));
      });

      test('TC-T174-11 · 200 mà không mở được phiên thì trả mã riêng, kể cả khi mất mạng', () async {
        for (final failure in const <Failure>[OfflineFailure(), ApiFailure(code: 'AUTH_IDENTITY_UNKNOWN')]) {
          when(() => identity.signInWithCustomToken(any())).thenAnswer((_) async => Err(failure));
          final result = await reset(repo(_RecordingAdapter((_, _) => signedInBody(200))));
          expect((result as Err).failure, isA<ApiFailure>().having((f) => f.code, 'code', 'AUTH_PHONE_SESSION_NOT_OPENED'));
        }
      });

      test('bộ che log không để lộ mật khẩu mới', () async {
        final adapter = _RecordingAdapter((_, _) => signedInBody(200));
        await reset(repo(adapter));
        expect(const DebugLogRedactor().body(adapter.requests.single.data, isRequest: true), isNot(contains('MatKhau#2027')));
      });
    });

    group('TASK-175 · email liên hệ (account-api §2.14, §2.15)', () {
      const contactToken = 'contact-token-1';
      ResponseBody changed({Object? sent, String? email = 'an@example.com', String token = contactToken}) => _json({
            'success': true,
            'data': {
              'customToken': token,
              'verificationEmailSent': sent,
              'account': {
                ...account,
                'contactEmail': email,
                'contactEmailVerification': email == null ? null : 'unverified',
              },
            },
          });
      void neverOpened() => verifyNever(() => identity.signInWithCustomToken(any()));

      for (final sent in [true, false, null]) {
        test('TC-T175-1 · lưu, verificationEmailSent = $sent', () async {
          final adapter = _RecordingAdapter((_, _) => changed(sent: sent));

          final change = (await repo(adapter).saveContactEmail(' an@example.com ') as Ok<ContactEmailChange>).value;

          final req = adapter.requests.single;
          expect(req.method, 'PUT');
          expect(req.path, '/api/app/v1/account/me/contact-email');
          expect(req.headers['Authorization'], 'Bearer id-token-1');
          expect(req.headers.containsKey('Idempotency-Key'), isFalse);
          expect(req.data, {'email': 'an@example.com'});
          expect(change.verificationEmailSent, sent);
          expect(change.account.contactEmail, 'an@example.com');
          expect(change.account.contactEmailVerification, EmailVerificationStatus.unverified);
          neverOpened();
        });
      }

      test('TC-T175-2 · gỡ: DELETE không body, mở phiên bằng đúng token', () async {
        final adapter = _RecordingAdapter((_, _) => changed(email: null));
        final repository = repo(adapter);

        final change = (await repository.removeContactEmail() as Ok<ContactEmailChange>).value;
        expect(await repository.openContactEmailSession(), isA<Ok<void>>());

        expect(adapter.requests.single.method, 'DELETE');
        expect(adapter.requests.single.data, isNull);
        expect(change.account.contactEmail, isNull);
        verify(() => identity.signInWithCustomToken(contactToken)).called(1);
      });

      test('TC-T175-3 · lỗi giữ đúng loại, không mở phiên', () async {
        Future<Failure> failure(ResponseBody body) async =>
            (await repo(_RecordingAdapter((_, _) => body)).saveContactEmail('an@example.com') as Err).failure;

        expect(
          await failure(errorBody('ACCOUNT_CONTACT_EMAIL_IN_USE', 409)),
          isA<ApiFailure>().having((f) => f.code, 'code', 'ACCOUNT_CONTACT_EMAIL_IN_USE'),
        );
        expect(
          await failure(errorBody('ACCOUNT_EMAIL_INVALID', 422)),
          isA<ApiFailure>().having((f) => f.code, 'code', 'ACCOUNT_EMAIL_INVALID'),
        );
        expect(await failure(errorBody('COMMON_SERVICE_UNAVAILABLE', 503)), isA<ServerFailure>());
        expect(await failure(errorBody('AUTH_SESSION_REVOKED', 401)), isA<UnauthenticatedFailure>());
        expect(
          await failure(_json({
            'success': true,
            'data': {'verificationEmailSent': true, 'account': account},
          })),
          isA<ServerFailure>(),
        );
        neverOpened();
      });

      group('TC-T175-4 · đăng xuất và phiên mở dở', () {
        test('lưu xong chưa mở phiên rồi đăng xuất: bỏ token', () async {
          final repository = repo(_RecordingAdapter(
            (options, _) => options.method == 'PUT' ? changed(sent: true) : _json({'success': true, 'data': {'signedOutAt': '2027-01-01T00:00:00Z'}}),
          ));
          await repository.saveContactEmail('an@example.com');
          await repository.signOut();
          expect(await repository.openContactEmailSession(), isA<Err<void>>());
          neverOpened();
        });

        test('200 về sau khi đã đóng phiên: không giữ token', () async {
          final api = _MockApi();
          final reply = Completer<Result<ContactEmailChangeDto>>();
          when(() => api.putContactEmail(any())).thenAnswer((_) => reply.future);
          final repository = RemoteAuthRepository(api: api, identity: identity);
          final saving = repository.saveContactEmail('an@example.com');
          await repository.closeLocalSession();
          reply.complete(Ok(ContactEmailChangeDto(
            customToken: contactToken,
            verificationEmailSent: true,
            account: AccountDto.fromJson(account),
          )));
          await saving;
          expect(await repository.openContactEmailSession(), isA<Err<void>>());
          neverOpened();
        });

        test('đóng phiên lỗi SDK: vẫn mở được bằng token đang giữ', () async {
          final repository = repo(_RecordingAdapter((_, _) => changed(sent: true)));
          await repository.saveContactEmail('an@example.com');
          when(() => identity.signOut()).thenThrow(Exception('sdk'));
          expect(await repository.closeLocalSession(), isA<Err<void>>());
          expect(await repository.openContactEmailSession(), isA<Ok<void>>());
          verify(() => identity.signInWithCustomToken(contactToken)).called(1);
        });

        test('mở phiên xong muộn sau khi đã đăng xuất: phiên cũ bị đóng trước, phiên của số mới còn nguyên', () async {
          final events = <String>[];
          final opening = Completer<Result<void>>();
          when(() => identity.signOut()).thenAnswer((_) async => events.add('đóng'));
          when(() => identity.signInWithCustomToken(any())).thenAnswer((call) {
            final token = call.positionalArguments.single as String;
            if (token == contactToken) return opening.future.whenComplete(() => events.add('phiên cũ mở'));
            events.add('phiên mới mở');
            return Future.value(const Ok(null));
          });
          final repository = repo(_RecordingAdapter((options, _) => options.method == 'PUT' ? changed(sent: true) : signedInBody(200)));
          await repository.saveContactEmail('an@example.com');
          final late = repository.openContactEmailSession();
          await repository.closeLocalSession();
          final signedInAgain = repository.signInWithPhone(phoneNumber: '+84912345678', password: 'MatKhau#2026');
          await pumpEventQueue();
          expect(events, ['đóng'], reason: 'đăng nhập mới chờ phiên cũ');

          opening.complete(const Ok(null));
          expect(await late, isA<Err<void>>());
          expect(await signedInAgain, isA<Ok<AuthAccount>>());
          expect(events, ['đóng', 'phiên cũ mở', 'đóng', 'phiên mới mở']);
        });
      });

      test('TC-T175-19 · lời gọi mới bỏ ngay token cũ, kể cả khi bị từ chối', () async {
        final repository = repo(_RecordingAdapter(
          (_, call) => call == 0 ? changed(sent: true) : errorBody('ACCOUNT_CONTACT_EMAIL_IN_USE', 409),
        ));
        await repository.saveContactEmail('an@example.com');
        await repository.saveContactEmail('binh@example.com');
        expect(
          (await repository.openContactEmailSession() as Err).failure,
          isA<ApiFailure>().having((f) => f.code, 'code', AuthRepository.contactSessionTokenMissing),
        );
        neverOpened();
      });

      test('TC-T175-42 · còn lần mở phiên cũ đang chạy thì giữ token mới nhất để mở lại được', () async {
        final old = Completer<Result<void>>();
        when(() => identity.signInWithCustomToken('token-a')).thenAnswer((_) => old.future);
        final repository = repo(_RecordingAdapter((_, call) => changed(sent: true, token: call == 0 ? 'token-a' : 'token-b')));
        await repository.saveContactEmail('an@example.com');
        final late = repository.openContactEmailSession();
        await repository.saveContactEmail('binh@example.com');
        await repository.openContactEmailSession();
        old.complete(const Ok(null));
        await late;
        expect(await repository.openContactEmailSession(), isA<Ok<void>>());
        verify(() => identity.signInWithCustomToken('token-b')).called(2);
        // Hết lần mở dở thì bỏ token.
        expect(await repository.openContactEmailSession(), isA<Err<void>>());
      });

      for (final code in ['AUTH_IDENTITY_CUSTOM_TOKEN_REJECTED', 'AUTH_IDENTITY_USER_DISABLED']) {
        test('$code khi mở phiên là hết phiên; lỗi khác là tạm thời', () async {
          final repository = repo(_RecordingAdapter((_, _) => changed(sent: true)));
          await repository.saveContactEmail('an@example.com');
          when(() => identity.signInWithCustomToken(any())).thenAnswer((_) async => const Err(OfflineFailure()));
          expect((await repository.openContactEmailSession() as Err).failure, isA<OfflineFailure>());
          when(() => identity.signInWithCustomToken(any())).thenAnswer((_) async => Err(ApiFailure(code: code)));
          expect((await repository.openContactEmailSession() as Err).failure, isA<UnauthenticatedFailure>());
        });
      }

      test('gửi lại thư: POST có khoá, body rỗng', () async {
        final adapter = _RecordingAdapter(
          (_, _) => _json({'success': true, 'data': {'sentAt': '2027-01-01T03:00:00Z'}}, status: 202),
        );
        final sent = await repo(adapter).resendContactEmailVerification(idempotencyKey: 'khoa-1');
        expect((sent as Ok<DateTime>).value, DateTime.utc(2027, 1, 1, 3));
        final req = adapter.requests.single;
        expect(req.method, 'POST');
        expect(req.path, '/api/app/v1/account/me/contact-email/verification');
        expect(req.headers['Idempotency-Key'], 'khoa-1');
        expect(req.data, isEmpty);
      });
    });
  });
}

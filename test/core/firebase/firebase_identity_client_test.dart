import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';
import 'package:travel_connect/core/firebase/firebase_identity_client.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/auth/domain/auth_models.dart';
import 'package:travel_connect/features/auth/domain/identity_client.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

class _MockCredential extends Mock implements UserCredential {}

class _MockGoogle extends Mock implements GoogleSignIn {}

class _MockGoogleAccount extends Mock implements GoogleSignInAccount {}

class _MockGoogleAuthentication extends Mock implements GoogleSignInAuthentication {}

void main() {
  late _MockAuth auth;
  late _MockUser user;
  late _MockCredential credential;
  late _MockGoogle google;
  late FirebaseIdentityClient client;

  setUpAll(() {
    registerFallbackValue(GoogleAuthProvider.credential(idToken: 'fallback'));
  });

  setUp(() {
    auth = _MockAuth();
    user = _MockUser();
    credential = _MockCredential();
    google = _MockGoogle();
    client = FirebaseIdentityClient(auth: auth, google: google);

    when(() => credential.user).thenReturn(user);
    when(() => user.email).thenReturn('an@example.com');
    when(() => user.displayName).thenReturn('An');
    when(() => user.emailVerified).thenReturn(true);
    when(() => google.initialize()).thenAnswer((_) async {});
  });

  Failure failureOf(Result<Object?> result) => (result as Err).failure;

  group('email', () {
    test('đăng ký thành công trả phiên emailPassword', () async {
      when(() => auth.createUserWithEmailAndPassword(email: 'an@example.com', password: 'Matkhau1'))
          .thenAnswer((_) async => credential);

      final result = await client.signUpWithEmail('an@example.com', 'Matkhau1');

      final session = (result as Ok<IdentitySession>).value;
      expect(session.email, 'an@example.com');
      expect(session.displayName, 'An');
      expect(session.emailVerified, isTrue);
      expect(session.signInMethod, SignInMethod.emailPassword);
    });

    test('đăng nhập thành công trả phiên emailPassword', () async {
      when(() => auth.signInWithEmailAndPassword(email: 'an@example.com', password: 'Matkhau1'))
          .thenAnswer((_) async => credential);

      final result = await client.signInWithEmail('an@example.com', 'Matkhau1');

      expect((result as Ok<IdentitySession>).value.signInMethod, SignInMethod.emailPassword);
    });

    const mapped = {
      'email-already-in-use': 'AUTH_IDENTITY_EMAIL_IN_USE',
      'weak-password': 'AUTH_IDENTITY_WEAK_PASSWORD',
      'invalid-email': 'AUTH_IDENTITY_INVALID_EMAIL',
      'wrong-password': 'AUTH_IDENTITY_INVALID_CREDENTIAL',
      'invalid-credential': 'AUTH_IDENTITY_INVALID_CREDENTIAL',
      'user-not-found': 'AUTH_IDENTITY_INVALID_CREDENTIAL',
      'too-many-requests': 'AUTH_IDENTITY_TOO_MANY_REQUESTS',
      'user-disabled': 'AUTH_IDENTITY_USER_DISABLED',
      'operation-not-allowed': 'AUTH_IDENTITY_UNKNOWN',
    };
    mapped.forEach((firebaseCode, ourCode) {
      test('mã Firebase $firebaseCode map về $ourCode kèm câu tiếng Việt', () async {
        when(() => auth.signInWithEmailAndPassword(email: any(named: 'email'), password: any(named: 'password')))
            .thenThrow(FirebaseAuthException(code: firebaseCode));

        final failure = failureOf(await client.signInWithEmail('an@example.com', 'x'));

        expect(failure, isA<ApiFailure>());
        expect((failure as ApiFailure).code, ourCode);
        expect(failure.messageVi, isNotEmpty);
      });
    });

    test('mất mạng trả OfflineFailure', () async {
      when(() => auth.signInWithEmailAndPassword(email: any(named: 'email'), password: any(named: 'password')))
          .thenThrow(FirebaseAuthException(code: 'network-request-failed'));

      expect(failureOf(await client.signInWithEmail('an@example.com', 'x')), isA<OfflineFailure>());
    });
  });

  group('Google', () {
    late _MockGoogleAccount account;
    late _MockGoogleAuthentication authentication;

    setUp(() {
      account = _MockGoogleAccount();
      authentication = _MockGoogleAuthentication();
      when(() => account.authentication).thenReturn(authentication);
      when(() => authentication.idToken).thenReturn('google-id-token');
    });

    test('chọn tài khoản thì đổi sang thông tin xác thực Firebase', () async {
      when(() => google.authenticate()).thenAnswer((_) async => account);
      when(() => auth.signInWithCredential(any())).thenAnswer((_) async => credential);

      final result = await client.signInWithGoogle();

      final session = (result as Ok<IdentitySession?>).value!;
      expect(session.signInMethod, SignInMethod.google);
      final sent = verify(() => auth.signInWithCredential(captureAny())).captured.single as OAuthCredential;
      expect(sent.idToken, 'google-id-token');
    });

    test('khởi tạo Google đúng một lần dù đăng nhập nhiều lần', () async {
      when(() => google.authenticate()).thenAnswer((_) async => account);
      when(() => auth.signInWithCredential(any())).thenAnswer((_) async => credential);

      await client.signInWithGoogle();
      await client.signInWithGoogle();

      verify(() => google.initialize()).called(1);
    });

    test('người dùng huỷ chọn tài khoản thì trả Ok(null)', () async {
      when(() => google.authenticate()).thenThrow(
        const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
      );

      final result = await client.signInWithGoogle();

      expect((result as Ok<IdentitySession?>).value, isNull);
      verifyNever(() => auth.signInWithCredential(any()));
    });

    test('lỗi Google khác huỷ trả ApiFailure AUTH_IDENTITY_GOOGLE_FAILED', () async {
      when(() => google.authenticate()).thenThrow(
        const GoogleSignInException(code: GoogleSignInExceptionCode.clientConfigurationError),
      );

      final failure = failureOf(await client.signInWithGoogle());

      expect((failure as ApiFailure).code, 'AUTH_IDENTITY_GOOGLE_FAILED');
    });

    test('không có idToken thì trả AUTH_IDENTITY_GOOGLE_FAILED', () async {
      when(() => google.authenticate()).thenAnswer((_) async => account);
      when(() => authentication.idToken).thenReturn(null);

      final failure = failureOf(await client.signInWithGoogle());

      expect((failure as ApiFailure).code, 'AUTH_IDENTITY_GOOGLE_FAILED');
    });
  });

  group('token và đăng xuất', () {
    test('chưa đăng nhập thì idToken là null', () async {
      when(() => auth.currentUser).thenReturn(null);

      expect(await client.idToken(), isNull);
    });

    test('forceRefresh được truyền xuống Firebase', () async {
      when(() => auth.currentUser).thenReturn(user);
      when(() => user.getIdToken(true)).thenAnswer((_) async => 'fresh');

      expect(await client.idToken(forceRefresh: true), 'fresh');
      verify(() => user.getIdToken(true)).called(1);
    });

    test('signOut đăng xuất cả Firebase lẫn Google', () async {
      when(() => auth.signOut()).thenAnswer((_) async {});
      when(() => google.signOut()).thenAnswer((_) async {});

      await client.signOut();

      verify(() => auth.signOut()).called(1);
      verify(() => google.signOut()).called(1);
    });

    for (final step in ['initialize', 'signOut']) {
      testWidgets('TASK-015 TC-12: Google treo ở $step thì sau 3 giây vẫn xong, Firebase đã đóng', (tester) async {
        final hang = Completer<void>();
        when(() => auth.signOut()).thenAnswer((_) async {});
        when(() => google.initialize()).thenAnswer((_) => step == 'initialize' ? hang.future : Future.value());
        when(() => google.signOut()).thenAnswer((_) => hang.future);
        var done = false;
        unawaited(client.signOut().then((_) => done = true));

        await tester.pump(const Duration(milliseconds: 2900));
        expect(done, isFalse);
        verify(() => auth.signOut()).called(1);
        await tester.pump(const Duration(milliseconds: 200));
        expect(done, isTrue);
      });
    }

    test('deleteCurrentUser xoá người dùng hiện tại', () async {
      when(() => auth.currentUser).thenReturn(user);
      when(() => user.delete()).thenAnswer((_) async {});

      final result = await client.deleteCurrentUser();

      expect(result, isA<Ok<void>>());
      verify(() => user.delete()).called(1);
    });
  });

  group('TASK-173 · số điện thoại', () {
    const phone = '+84901234567';
    const other = '+84912345678';
    late DateTime now;
    late List<_Request> requests;

    /// Trả lời của Firebase cho lần gọi `verifyPhoneNumber` kế tiếp.
    late void Function(_Request request) answer;

    void later(int seconds) => now = now.add(Duration(seconds: seconds));

    setUpAll(() => registerFallbackValue(Duration.zero));

    setUp(() {
      now = DateTime.utc(2026, 12, 30, 9);
      requests = [];
      answer = (request) => request.codeSent('phien-${requests.length}', 100 + requests.length);
      client = FirebaseIdentityClient(auth: auth, google: google, now: () => now);
      when(() => auth.setLanguageCode(any())).thenAnswer((_) async {});
      when(() => auth.signInWithCredential(any())).thenAnswer((_) async => credential);
      when(() => auth.verifyPhoneNumber(
            phoneNumber: any(named: 'phoneNumber'),
            timeout: any(named: 'timeout'),
            forceResendingToken: any(named: 'forceResendingToken'),
            verificationCompleted: any(named: 'verificationCompleted'),
            verificationFailed: any(named: 'verificationFailed'),
            codeSent: any(named: 'codeSent'),
            codeAutoRetrievalTimeout: any(named: 'codeAutoRetrievalTimeout'),
          )).thenAnswer((call) async {
        final request = _Request(call.namedArguments);
        requests.add(request);
        answer(request);
      });
    });

    Future<PhoneCodeTicket> send([String number = phone]) async =>
        (await client.sendPhoneCode(number) as Ok<PhoneCodeTicket>).value;

    /// Số lần báo tự xác minh tới lúc này.
    Future<bool> autoReported(PhoneCodeTicket ticket) async {
      var reported = false;
      unawaited(ticket.autoVerified.then((_) => reported = true));
      await pumpEventQueue();
      return reported;
    }

    test('TC-T173-7 · codeSent: đã gửi, SMS tiếng Việt, đếm từ 60 giây', () async {
      final ticket = await send();

      verify(() => auth.setLanguageCode('vi')).called(1);
      expect(requests.single.phoneNumber, phone);
      expect(requests.single.resendToken, isNull);
      expect(ticket.phoneNumber, phone);
      expect(ticket.codeSent, isTrue);
      expect(ticket.resendIn, const Duration(seconds: 60));
      expect(await autoReported(ticket), isFalse);
    });

    test('TC-T173-7 · verificationCompleted ngay: có lần gửi, báo tự xác minh, chưa có mã để nhập', () async {
      answer = (request) => request.completed(_autoCredential);
      final ticket = await send();

      expect(ticket.codeSent, isFalse);
      expect(await autoReported(ticket), isTrue);
    });

    test('TC-T173-7 · verificationCompleted sau codeSent: báo đúng một lần dù SDK gọi lặp', () async {
      final ticket = await send();
      requests.single.completed(_autoCredential);
      requests.single.completed(_autoCredential);

      expect(await autoReported(ticket), isTrue);
    });

    const sendErrors = {
      'invalid-phone-number': 'Số điện thoại không đúng định dạng.',
      'too-many-requests': 'Bạn đã yêu cầu quá nhiều mã. Vui lòng thử lại sau.',
      'quota-exceeded': 'Bạn đã yêu cầu quá nhiều mã. Vui lòng thử lại sau.',
      'operation-not-allowed': 'Chưa gửi được mã. Vui lòng thử lại sau.',
      'la-lam': 'Chưa gửi được mã. Vui lòng thử lại sau.',
    };
    sendErrors.forEach((code, text) {
      test('TC-T173-7 · gửi mã lỗi $code', () async {
        answer = (request) => request.failed(FirebaseAuthException(code: code));
        expect(failureOf(await client.sendPhoneCode(phone)).displayMessage, text);
      });
    });

    test('TC-T173-7 · gửi mã mất mạng là OfflineFailure', () async {
      answer = (request) => request.failed(FirebaseAuthException(code: 'network-request-failed'));
      expect(failureOf(await client.sendPhoneCode(phone)), isA<OfflineFailure>());
    });

    test('SDK ném lỗi hoặc hết giờ mà chưa gửi thì báo chưa gửi được, không treo', () async {
      answer = (_) => throw Exception('SDK lỗi');
      expect(failureOf(await client.sendPhoneCode(phone)).displayMessage, 'Chưa gửi được mã. Vui lòng thử lại sau.');

      answer = (request) => request.timedOut('phien-x');
      expect(failureOf(await client.sendPhoneCode(phone)).displayMessage, 'Chưa gửi được mã. Vui lòng thử lại sau.');
    });

    const verifyErrors = {
      'invalid-verification-code': 'Mã chưa đúng. Kiểm tra lại tin nhắn.',
      'session-expired': 'Mã đã hết hạn. Hãy gửi lại mã.',
      'user-disabled': 'Tài khoản này đã bị khoá.',
      'too-many-requests': 'Bạn đã yêu cầu quá nhiều mã. Vui lòng thử lại sau.',
      'quota-exceeded': 'Bạn đã yêu cầu quá nhiều mã. Vui lòng thử lại sau.',
      'la-lam': 'Chưa kiểm được mã. Vui lòng thử lại.',
    };
    verifyErrors.forEach((code, text) {
      test('kiểm mã lỗi $code', () async {
        await send();
        when(() => auth.signInWithCredential(any())).thenThrow(FirebaseAuthException(code: code));
        expect(failureOf(await client.verifyPhoneCode(phone, smsCode: '123456')).displayMessage, text);
      });
    });

    test('kiểm mã mất mạng là OfflineFailure', () async {
      await send();
      when(() => auth.signInWithCredential(any())).thenThrow(FirebaseAuthException(code: 'network-request-failed'));
      expect(failureOf(await client.verifyPhoneCode(phone, smsCode: '123456')), isA<OfflineFailure>());
    });

    test('kiểm mã dùng verificationId của lần gửi và mã vừa nhập', () async {
      await send();
      expect(await client.verifyPhoneCode(phone, smsCode: '123456'), isA<Ok<void>>());

      final used = verify(() => auth.signInWithCredential(captureAny())).captured.single as PhoneAuthCredential;
      expect(used.verificationId, 'phien-1');
      expect(used.smsCode, '123456');
    });

    test('kiểm mã khi chưa gửi lần nào thì báo lỗi, không gọi Firebase', () async {
      expect(failureOf(await client.verifyPhoneCode(phone, smsCode: '123456')).displayMessage,
          'Chưa kiểm được mã. Vui lòng thử lại.');
      verifyNever(() => auth.signInWithCredential(any()));
    });

    test('TC-T173-8 · gửi lại kèm forceResendingToken của lần trước', () async {
      await send();
      later(60);
      await send();
      later(60);
      await send();

      expect(requests.map((r) => r.resendToken), [null, 101, 102]);
    });

    test('TC-T173-21 · tự xác minh về mà chưa ai ra lệnh thì không đăng nhập', () async {
      await send();
      requests.single.completed(_autoCredential);
      await pumpEventQueue();
      verifyNever(() => auth.signInWithCredential(any()));

      expect(await client.verifyPhoneCode(phone), isA<Ok<void>>());
      expect(verify(() => auth.signInWithCredential(captureAny())).captured.single, same(_autoCredential));
    });

    test('kiểm thông tin tự xác minh: mất mạng thì giữ để thử lại, lỗi khác thì bỏ', () async {
      final ticket = await send();
      requests.single.completed(_autoCredential);
      expect(await autoReported(ticket), isTrue);

      when(() => auth.signInWithCredential(any())).thenThrow(FirebaseAuthException(code: 'network-request-failed'));
      expect(failureOf(await client.verifyPhoneCode(phone)), isA<OfflineFailure>());
      expect(await autoReported(await send()), isTrue, reason: 'mở lại màn vẫn tự kiểm tiếp được');

      when(() => auth.signInWithCredential(any())).thenThrow(FirebaseAuthException(code: 'session-expired'));
      expect(failureOf(await client.verifyPhoneCode(phone)), isA<ApiFailure>());
      expect(await autoReported(await send()), isFalse, reason: 'thông tin hỏng đã bỏ');
      expect(requests, hasLength(1));
    });

    group('TC-T173-22 · khoảng 60 giây giữa hai lần gửi tới cùng số', () {
      test('giây 30 trả lại lần cũ, còn 30 giây; giây 61 gửi lại', () async {
        await send();
        later(30);
        final again = await send();
        expect(requests, hasLength(1));
        expect(again.resendIn, const Duration(seconds: 30));
        expect(again.codeSent, isTrue);

        later(31);
        await send();
        expect(requests, hasLength(2));
        expect(requests.last.resendToken, 101);
      });

      test('số khác thì gửi mới; quay lại số đầu trong 60 giây vẫn dùng mã của số đó', () async {
        await send();
        later(30);
        await send(other);
        expect(requests.map((r) => r.phoneNumber), [phone, other]);
        expect(requests.last.resendToken, isNull);

        later(10);
        expect((await send()).resendIn, const Duration(seconds: 20));
        expect(requests, hasLength(2));
        await client.verifyPhoneCode(phone, smsCode: '123456');
        final used = verify(() => auth.signInWithCredential(captureAny())).captured.single as PhoneAuthCredential;
        expect(used.verificationId, 'phien-1');
      });

      test('mã đã dùng thì không gửi, báo số giây còn lại', () async {
        await send();
        await client.verifyPhoneCode(phone, smsCode: '123456');
        later(30);

        final failure = failureOf(await client.sendPhoneCode(phone));

        expect(failure, isA<ApiFailure>().having((f) => f.code, 'code', 'AUTH_PHONE_CODE_WAIT'));
        expect(failure.displayMessage, 'Đợi 30 giây rồi lấy mã mới.');
        expect(requests, hasLength(1));
        later(30);
        await send();
        expect(requests, hasLength(2));
      });

      test('lần gửi đang chờ Firebase trả lời thì không gửi thêm, cả hai nhận cùng kết quả', () async {
        await send();
        later(61);
        answer = (_) {};
        final first = client.sendPhoneCode(phone);
        await pumpEventQueue();
        final second = client.sendPhoneCode(phone);
        await pumpEventQueue();
        expect(requests, hasLength(2));

        requests.last.codeSent('phien-2', 102);
        expect(await first, isA<Ok<PhoneCodeTicket>>());
        expect(await second, isA<Ok<PhoneCodeTicket>>());

        // Xong lần đó, hết 60 giây thì gửi được lần mới.
        later(61);
        final third = client.sendPhoneCode(phone);
        await pumpEventQueue();
        expect(requests, hasLength(3));
        requests.last.failed(FirebaseAuthException(code: 'too-many-requests'));
        expect(await third, isA<Err<PhoneCodeTicket>>());
      });

      test('gửi lỗi thì không tính 60 giây; gửi lại lỗi thì mã cũ còn dùng được', () async {
        final sent = answer;
        answer = (request) => request.failed(FirebaseAuthException(code: 'network-request-failed'));
        await client.sendPhoneCode(phone);
        answer = sent;
        await send();
        expect(requests, hasLength(2));

        later(60);
        answer = (request) => request.failed(FirebaseAuthException(code: 'too-many-requests'));
        expect(await client.sendPhoneCode(phone), isA<Err>());
        await client.verifyPhoneCode(phone, smsCode: '123456');
        final used = verify(() => auth.signInWithCredential(captureAny())).captured.single as PhoneAuthCredential;
        expect(used.verificationId, 'phien-2');
      });
    });

    test('mở phiên bằng customToken; lỗi thì trả Failure', () async {
      when(() => auth.signInWithCustomToken('token-1')).thenAnswer((_) async => credential);
      expect(await client.signInWithCustomToken('token-1'), isA<Ok<void>>());

      when(() => auth.signInWithCustomToken('token-2')).thenThrow(FirebaseAuthException(code: 'network-request-failed'));
      expect(failureOf(await client.signInWithCustomToken('token-2')), isA<OfflineFailure>());
    });

    test('TC-T175-30 · phân biệt token bị từ chối với lỗi tạm thời, câu lỗi giữ nguyên', () async {
      const general = 'Không đăng nhập được. Vui lòng thử lại sau.';
      Future<ApiFailure> thrown(Object error) async {
        when(() => auth.signInWithCustomToken('token-3')).thenThrow(error);
        return failureOf(await client.signInWithCustomToken('token-3')) as ApiFailure;
      }

      for (final code in ['invalid-custom-token', 'custom-token-mismatch']) {
        final failure = await thrown(FirebaseAuthException(code: code));
        expect(failure.code, 'AUTH_IDENTITY_CUSTOM_TOKEN_REJECTED');
        expect(failure.messageVi, general);
      }
      final disabled = await thrown(FirebaseAuthException(code: 'user-disabled'));
      expect(disabled.code, 'AUTH_IDENTITY_USER_DISABLED');
      expect(disabled.messageVi, 'Tài khoản này đã bị khoá.');

      const rejected = {'AUTH_IDENTITY_CUSTOM_TOKEN_REJECTED', 'AUTH_IDENTITY_USER_DISABLED'};
      for (final error in [
        FirebaseAuthException(code: 'too-many-requests'),
        FirebaseAuthException(code: 'internal-error'),
        StateError('lạ'),
      ]) {
        expect(rejected, isNot(contains((await thrown(error)).code)));
      }
    });
  });
}

final _autoCredential = PhoneAuthProvider.credentialFromToken(7);

/// Một lần app gọi `verifyPhoneNumber`, để test đóng vai Firebase gọi lại.
class _Request {
  _Request(this._args);

  final Map<Symbol, dynamic> _args;

  String? get phoneNumber => _args[#phoneNumber] as String?;
  int? get resendToken => _args[#forceResendingToken] as int?;

  void codeSent(String id, int? token) => (_args[#codeSent] as PhoneCodeSent)(id, token);
  void completed(PhoneAuthCredential credential) =>
      (_args[#verificationCompleted] as PhoneVerificationCompleted)(credential);
  void failed(FirebaseAuthException error) => (_args[#verificationFailed] as PhoneVerificationFailed)(error);
  void timedOut(String id) => (_args[#codeAutoRetrievalTimeout] as PhoneCodeAutoRetrievalTimeout)(id);
}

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
}

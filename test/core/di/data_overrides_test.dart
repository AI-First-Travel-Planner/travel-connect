// TASK-002 · TC-07, TC-08: điểm đổi provider giả ⇄ thật và khởi động app dưới ProviderScope.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/l10n/strings.dart';

import '../../support/auth_mocks.dart';

/// Hiện token của nguồn token hiện hành; null hiện chuỗi rỗng.
class _TokenProbe extends ConsumerWidget {
  const _TokenProbe();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = ref.watch(accessTokenSourceProvider);
    return FutureBuilder<String?>(
      future: source.token(),
      builder: (context, snapshot) => Text(
        snapshot.connectionState == ConnectionState.done ? 'token=[${snapshot.data ?? ''}]' : 'đang đọc',
        textDirection: TextDirection.ltr,
      ),
    );
  }
}

void main() {
  group('TC-07 · devOverrides và remoteOverrides', () {
    // Sang chốt 21/12: bản dev đăng nhập thật, token lấy từ danh tính (chưa cấu hình Firebase là null).
    testWidgets('bản dev chưa có Firebase nên token là null, không còn token giả', (tester) async {
      await tester.pumpWidget(ProviderScope(overrides: devOverrides, child: const _TokenProbe()));
      await tester.pump();

      expect(find.text('token=[]'), findsOneWidget);
    });

    testWidgets('bản thật chưa có backend nên token là null', (tester) async {
      await tester.pumpWidget(ProviderScope(overrides: remoteOverrides, child: const _TokenProbe()));
      await tester.pump();

      expect(find.text('token=[]'), findsOneWidget);
    });

    test('provider nền không override thì ném UnimplementedError', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(() => container.read(apiClientProvider), throwsA(_unimplemented));
      expect(() => container.read(accessTokenSourceProvider), throwsA(_unimplemented));
      expect(() => container.read(fixtureLoaderProvider), throwsA(_unimplemented));
    });

    test('cả hai bản đều có ApiClient để trộn domain thật với giả', () {
      final fake = ProviderContainer(overrides: devOverrides);
      final remote = ProviderContainer(overrides: remoteOverrides);
      addTearDown(fake.dispose);
      addTearDown(remote.dispose);

      expect(fake.read(apiClientProvider), isNotNull);
      expect(remote.read(apiClientProvider), isNotNull);
    });

    test('bản giả có fixture loader, bản thật có ApiClient và không có fixture loader', () {
      final fake = ProviderContainer(overrides: devOverrides);
      final remote = ProviderContainer(overrides: remoteOverrides);
      addTearDown(fake.dispose);
      addTearDown(remote.dispose);

      expect(fake.read(fixtureLoaderProvider), isNotNull);
      expect(remote.read(apiClientProvider), isNotNull);
      // Luật master plan: main.dart không đọc assets/fixtures/.
      expect(() => remote.read(fixtureLoaderProvider), throwsA(_unimplemented));
    });
  });

  group('TC-08 · app dưới ProviderScope', () {
    testWidgets('Trang chủ hiện y như trước khi đã hướng dẫn và đã đăng nhập', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: devOverrides,
          child: TravelConnectApp(authRepository: MockAuthRepository(), launch: LaunchStore(onboarded: true, signedIn: true)),
        ),
      );

      expect(find.text(L10n.homeQuestion), findsOneWidget);
    });
  });
}

/// Riverpod 3 có thể bọc lỗi của provider trong ProviderException; chấp nhận cả hai dạng.
final _unimplemented = anyOf(
  isA<UnimplementedError>(),
  isA<ProviderException>().having((e) => e.exception, 'exception', isA<UnimplementedError>()),
);

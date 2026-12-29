// TASK-101 · TC-01 → TC-14: màn Người đã chặn (RD-47e, 47f) đọc và bỏ chặn qua repository.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/profile/domain/blocked_person.dart';
import 'package:travel_connect/features/profile/presentation/blocked_people_screen.dart';
import 'package:travel_connect/features/profile/state/blocked_people_controller.dart';

import '../../../support/fake_blocked_people_repository.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));
const _nam = BlockedPerson(accountId: 'nam', displayName: 'Nam Phong', username: 'namphong');
const _lan = BlockedPerson(accountId: 'lan', displayName: 'Lan Chi', username: 'lanchi');

Future<void> _pump(
  WidgetTester tester,
  FakeBlockedPeopleRepository repo, {
  Size size = const Size(400, 800),
  double scale = 1,
  bool dark = false,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [blockedPeopleRepositoryProvider.overrideWithValue(repo)],
    retry: (_, _) => null,
    child: MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const BlockedPeopleScreen())),
            child: const Text('mở'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('mở'));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Finder _unblock(int i) => find.widgetWithText(AppButton, L10n.privacyUnblock).at(i);

void main() {
  group('BUG-039 · rời màn lúc đang bỏ chặn', () {
    late FakeBlockedPeopleRepository repo;
    setUp(() => repo = FakeBlockedPeopleRepository([_nam]));

    NavigatorState navigator(WidgetTester tester) => tester.state<NavigatorState>(find.byType(Navigator));

    Future<void> leave(WidgetTester tester) async {
      repo.unblockGate = Completer();
      await _pump(tester, repo);
      await tester.tap(_unblock(0));
      await tester.pump();
      navigator(tester).pop();
      await tester.pumpAndSettle();
    }

    Future<void> finish(WidgetTester tester) async {
      repo.unblockGate!.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets('hỏng thì vẫn báo ở màn đang xem', (tester) async {
      repo.unblockFailure = const ApiFailure(code: 'TEST_REFUSED', messageVi: 'Máy chủ từ chối.');
      await leave(tester);
      await finish(tester);
      expect(find.text('Máy chủ từ chối.'), findsOneWidget);
    });

    testWidgets('màn đang xem có messenger riêng thì báo trong màn đó', (tester) async {
      repo.unblockFailure = const OfflineFailure();
      await leave(tester);
      unawaited(navigator(tester).push(MaterialPageRoute<void>(
        builder: (_) => const ScaffoldMessenger(key: Key('riêng'), child: Scaffold(body: Text('bài'))),
      )));
      await tester.pumpAndSettle();
      await finish(tester);
      expect(
        find.descendant(of: find.byKey(const Key('riêng')), matching: find.text(_vi.stateOfflineMessage)),
        findsOneWidget,
      );
    });

    testWidgets('xong thì không báo thêm', (tester) async {
      await leave(tester);
      await finish(tester);
      expect(repo.people, isEmpty);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('hết phiên rồi mới hỏng thì không báo gì', (tester) async {
      repo.unblockFailure = const OfflineFailure();
      await leave(tester);
      ProviderScope.containerOf(tester.element(find.text('mở'))).invalidate(communitySessionProvider);
      await finish(tester);
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  testWidgets('TC-01 · hiện người đã chặn theo thứ tự máy chủ, có câu ghi chú', (tester) async {
    await _pump(tester, FakeBlockedPeopleRepository([_nam, _lan]));

    expect(find.text('@namphong'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Nam Phong')).dy, lessThan(tester.getTopLeft(find.text('Lan Chi')).dy));
    expect(find.text(L10n.privacyBlockedNote), findsOneWidget);
  });

  testWidgets('TC-02 · thiếu tên và tên người dùng', (tester) async {
    await _pump(tester, FakeBlockedPeopleRepository([const BlockedPerson(accountId: 'x')]));

    expect(find.text(L10n.meUnnamed), findsOneWidget);
    expect(find.textContaining('@'), findsNothing);
  });

  testWidgets('TC-03 · đang tải rồi rỗng', (tester) async {
    final repo = FakeBlockedPeopleRepository()..fetchGate = Completer();
    await _pump(tester, repo);
    expect(find.byType(StateView), findsOneWidget);
    expect(find.text(L10n.privacyBlockedNone), findsNothing);

    repo.fetchGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text(L10n.privacyBlockedNone), findsOneWidget);
  });

  for (final (name, failure, message) in [
    ('lỗi', const ServerFailure(), _vi.stateErrorMessage),
    ('mất mạng', const OfflineFailure(), _vi.stateOfflineMessage),
  ]) {
    testWidgets('TC-03 · $name: không nói "chưa chặn ai", Thử lại đọc được', (tester) async {
      final repo = FakeBlockedPeopleRepository([_nam])..fetchFailure = failure;
      await _pump(tester, repo);
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(find.text(L10n.privacyBlockedNone), findsNothing);

      repo.fetchFailure = null;
      await tester.tap(find.text(_vi.stateRetry));
      await tester.pumpAndSettle();
      expect(find.text('Nam Phong'), findsOneWidget);
    });
  }

  testWidgets('TC-03 · bấm Thử lại thì hiện đang tải, không gửi thêm lần nữa', (tester) async {
    final repo = FakeBlockedPeopleRepository([_nam])..fetchFailure = const ServerFailure();
    await _pump(tester, repo);
    await tester.pumpAndSettle();
    repo
      ..fetchFailure = null
      ..fetchGate = Completer();
    await tester.tap(find.text(_vi.stateRetry));
    await tester.pump();
    expect(find.text(_vi.stateRetry), findsNothing);
    expect(find.text(_vi.stateErrorMessage), findsNothing);

    repo.fetchGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Nam Phong'), findsOneWidget);
    expect(repo.offsets, [0, 0]);
  });

  testWidgets('TC-04 · cuộn tới cuối thì tải tiếp', (tester) async {
    final repo = FakeBlockedPeopleRepository([for (var i = 0; i < 25; i++) blockedPerson(i)]);
    await _pump(tester, repo);
    expect(repo.offsets, [0]);

    await tester.scrollUntilVisible(find.text('Người 24'), 400, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    expect(repo.offsets, [0, 20]);
  });

  testWidgets('TC-06 · trang sau lỗi có Thử lại ở cuối', (tester) async {
    final repo = FakeBlockedPeopleRepository([for (var i = 0; i < 25; i++) blockedPerson(i)]);
    await _pump(tester, repo);
    repo.fetchFailure = const OfflineFailure();
    await tester.scrollUntilVisible(find.text(_vi.stateRetry), 400, scrollable: find.byType(Scrollable).last);
    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    await tester.pumpAndSettle();
    expect(repo.offsets, [0, 20]);

    repo.fetchFailure = null;
    await tester.ensureVisible(find.text(_vi.stateRetry));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_vi.stateRetry));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Người 24'), 400, scrollable: find.byType(Scrollable).last);
    expect(find.text(_vi.stateRetry), findsNothing);
  });

  testWidgets('TC-07, TC-11 · bỏ chặn báo đúng tên, hoàn tác thì hiện lại', (tester) async {
    final repo = FakeBlockedPeopleRepository([_nam, _lan]);
    await _pump(tester, repo);

    await tester.tap(_unblock(0));
    await tester.pumpAndSettle();
    expect(repo.unblocked, ['nam']);
    expect(find.text('Nam Phong'), findsNothing);
    expect(find.text('${L10n.privacyBlockedToast} Nam Phong'), findsOneWidget);

    await tester.tap(find.text(L10n.undo));
    await tester.pumpAndSettle();
    expect(repo.blocked, ['nam']);
    expect(find.text('Nam Phong'), findsOneWidget);
  });

  testWidgets('TC-08 · đang bỏ chặn thì mọi nút tắt', (tester) async {
    final repo = FakeBlockedPeopleRepository([_nam, _lan])..unblockGate = Completer();
    await _pump(tester, repo);

    await tester.tap(_unblock(0));
    await tester.pump();
    await tester.tap(_unblock(0), warnIfMissed: false);
    await tester.tap(_unblock(1), warnIfMissed: false);
    repo.unblockGate!.complete();
    await tester.pumpAndSettle();

    expect(repo.unblocked, ['nam']);
    expect(find.text('Lan Chi'), findsOneWidget);
  });

  testWidgets('TC-09 · bỏ chặn lỗi, mất mạng: giữ dòng và báo', (tester) async {
    final repo = FakeBlockedPeopleRepository([_nam])..unblockFailure = const ServerFailure();
    await _pump(tester, repo);
    await tester.tap(_unblock(0));
    await tester.pumpAndSettle();
    expect(find.text(_vi.stateErrorMessage), findsOneWidget);

    repo.unblockFailure = const OfflineFailure();
    await tester.tap(_unblock(0));
    await tester.pumpAndSettle();
    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    expect(find.text('Nam Phong'), findsOneWidget);
    expect(find.text(L10n.undo), findsNothing);
  });

  testWidgets('TC-10 · tài khoản không còn: mất dòng, không có Hoàn tác', (tester) async {
    final repo = FakeBlockedPeopleRepository([_nam, _lan])
      ..unblockFailure = const ApiFailure(code: 'COMMUNITY_PROFILE_NOT_FOUND');
    await _pump(tester, repo);
    await tester.tap(_unblock(0));
    await tester.pumpAndSettle();

    expect(find.text('Nam Phong'), findsNothing);
    expect(find.text(L10n.undo), findsNothing);
  });

  testWidgets('TC-11 · hoàn tác lỗi thì báo, không hiện lại', (tester) async {
    final repo = FakeBlockedPeopleRepository([_nam, _lan])..blockFailure = const OfflineFailure();
    await _pump(tester, repo);
    await tester.tap(_unblock(0));
    await tester.pumpAndSettle();
    await tester.tap(find.text(L10n.undo));
    await tester.pumpAndSettle();

    expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
    expect(find.text('Nam Phong'), findsNothing);
  });

  testWidgets('TC-11 · rời màn, mở lại rồi mới Hoàn tác: người đó hiện lại', (tester) async {
    final repo = FakeBlockedPeopleRepository([_nam]);
    await _pump(tester, repo);
    await tester.tap(_unblock(0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('mở'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(L10n.privacyBlockedNone), findsOneWidget);

    await tester.tap(find.text(L10n.undo));
    await tester.pumpAndSettle();
    expect(repo.blocked, ['nam']);
    expect(find.text('Nam Phong'), findsOneWidget);
  });

  testWidgets('TC-12 · bỏ chặn người duy nhất thì hiện trạng thái rỗng', (tester) async {
    await _pump(tester, FakeBlockedPeopleRepository([_nam]));
    await tester.tap(_unblock(0));
    await tester.pumpAndSettle();
    expect(find.text(L10n.privacyBlockedNone), findsOneWidget);
    expect(find.text('${L10n.privacyBlockedToast} Nam Phong'), findsOneWidget);
  });

  testWidgets('TC-13 · rời màn khi đang bỏ chặn: không exception, không báo gì', (tester) async {
    final repo = FakeBlockedPeopleRepository([_nam])..unblockGate = Completer();
    await _pump(tester, repo);
    await tester.tap(_unblock(0));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    repo.unblockGate!.complete();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('trình đọc màn hình đọc tên trên nút Bỏ chặn', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, FakeBlockedPeopleRepository([_nam]));
    expect(
      tester.getSemantics(find.bySemanticsLabel('${L10n.privacyUnblock} Nam Phong')),
      isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('TC-14 · bốn cỡ màn, chữ 130%, sáng tối, tên dài: không tràn, nút ≥48dp', (tester) async {
    for (final size in [const Size(360, 800), const Size(393, 852), const Size(400, 650), const Size(430, 932)]) {
      for (final dark in [false, true]) {
        await _pump(
          tester,
          FakeBlockedPeopleRepository([
            const BlockedPerson(
              accountId: 'dai',
              displayName: 'Nguyễn Hoàng Phương Thảo Nguyên Trần Lê Bảo Ngọc',
              username: 'nguyenhoangphuongthaonguyen_90',
            ),
            _lan,
          ]),
          size: size,
          scale: 1.3,
          dark: dark,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size tối=$dark');
        expect(tester.getSize(_unblock(0)).height, greaterThanOrEqualTo(48));
      }
    }
  });
}

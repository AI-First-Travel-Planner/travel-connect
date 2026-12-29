// BUG-037: rời màn lúc đang gửi ẩn, chặn, báo cáo mà gửi hỏng thì màn đang xem vẫn báo lỗi.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/comment_thread.dart';
import 'package:travel_connect/core/shared/community/presentation/post_card.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/people/presentation/person_screen.dart';
import 'package:travel_connect/features/post/presentation/post_screen.dart';
import 'package:travel_connect/features/post/presentation/post_sheets.dart';
import 'package:travel_connect/features/shared_trip/presentation/shared_trip_screen.dart';

import '../support/fake_community_navigator.dart';

const _busy = 'Máy chủ đang bận.';

/// Có [gate] thì lệnh ẩn, chặn, báo cáo đợi tới khi mở rồi hỏng.
class _Repo extends MockCommunityRepository {
  _Repo() : super(latency: Duration.zero);

  Completer<void>? gate;

  /// Có giá trị thì lệnh đợi rồi thành công.
  Completer<void>? okGate;
  int sent = 0;

  Future<Result<void>> _send(Future<Result<void>> Function() ok) async {
    final wait = gate;
    if (wait == null) {
      await okGate?.future;
      return ok();
    }
    sent++;
    await wait.future;
    return const Err(ApiFailure(code: 'BUSY', messageVi: _busy));
  }

  @override
  Future<Result<void>> setPostHidden(String postId, bool hidden) => _send(() => super.setPostHidden(postId, hidden));

  @override
  Future<Result<void>> setAuthorHidden(String accountId, bool hidden) =>
      _send(() => super.setAuthorHidden(accountId, hidden));

  @override
  Future<Result<void>> setBlocked(String accountId, bool blocked) => _send(() => super.setBlocked(accountId, blocked));

  @override
  Future<Result<void>> report({
    required ReportTarget target,
    required String targetId,
    required ReportReason reason,
    required String idempotencyKey,
  }) =>
      _send(() => super.report(target: target, targetId: targetId, reason: reason, idempotencyKey: idempotencyKey));
}

void main() {
  late _Repo repo;
  setUp(() => repo = _Repo());

  Future<void> open(WidgetTester tester, void Function(BuildContext context) show) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: communityOverrides(repo, FakeCommunityNavigator()),
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) =>
              Scaffold(body: Center(child: TextButton(onPressed: () => show(context), child: const Text('mở')))),
        ),
      ),
    ));
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
  }

  void Function(BuildContext) push(Widget screen) =>
      (context) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Giữ lệnh gửi từ đây. Gọi trong thân test: completer tạo ở `setUp` không chạy theo đồng hồ giả.
  void hold() => repo.gate = Completer<void>();

  /// Rời màn rồi lệnh mới hỏng; [leaving] là hỏng lúc màn còn đang trượt ra.
  Future<void> leaveThenFail(WidgetTester tester, {bool leaving = false}) async {
    expect(repo.sent, 1, reason: 'lệnh phải đang chờ lúc rời màn');
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    if (leaving) {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    } else {
      await tester.pumpAndSettle();
    }
    repo.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('mở'), findsOneWidget);
    expect(find.text(_busy), findsOneWidget);
  }

  Finder button(String label) => find.byWidgetPredicate((w) => w is AppIconButton && w.label == label);
  final personMenu = find.byKey(const Key('person-menu'));

  group('RD-08', () {
    Future<void> menu(WidgetTester tester, String item, {bool held = true}) async {
      if (held) hold();
      await open(tester, push(const PersonScreen(accountId: 'u-minh-anh')));
      await tap(tester, personMenu);
      await tap(tester, find.text(item));
    }

    testWidgets('ẩn bài của một người', (tester) async {
      await menu(tester, 'Ẩn bài của Minh Anh');
      await leaveThenFail(tester);
    });

    testWidgets('chặn', (tester) async {
      await menu(tester, 'Chặn Minh Anh');
      await tap(tester, find.text('Chặn'));
      await leaveThenFail(tester);
    });

    testWidgets('báo cáo', (tester) async {
      await menu(tester, 'Báo cáo');
      await tap(tester, find.text('Giả làm người khác'));
      await leaveThenFail(tester);
    });

    testWidgets('bỏ chặn', (tester) async {
      await repo.setBlocked('u-minh-anh', true);
      await open(tester, push(const PersonScreen(accountId: 'u-minh-anh')));
      hold();
      await tap(tester, find.text('Bỏ chặn'));
      await leaveThenFail(tester);
    });

    testWidgets('Hoàn tác sau khi đã rời màn', (tester) async {
      await menu(tester, 'Ẩn bài của Minh Anh', held: false);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      hold();
      repo.gate!.complete();
      await tap(tester, find.text('Hoàn tác'));
      expect(find.text(_busy), findsOneWidget);
    });

    testWidgets('còn ở lại màn thì vẫn báo như trước', (tester) async {
      await menu(tester, 'Ẩn bài của Minh Anh');
      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(PersonScreen), findsOneWidget);
      expect(find.text(_busy), findsOneWidget);
    });
  });

  group('RD-10', () {
    Future<void> menu(WidgetTester tester, String item) async {
      hold();
      await open(tester, push(const SharedTripScreen(sharedTripId: 't1')));
      await tap(tester, find.byIcon(AppIcons.dotsThree));
      await tap(tester, find.text(item));
    }

    testWidgets('ẩn chuyến', (tester) async {
      await menu(tester, 'Ẩn chuyến này');
      await leaveThenFail(tester);
    });

    testWidgets('báo cáo', (tester) async {
      await menu(tester, 'Báo cáo');
      await tap(tester, find.text('Quảng cáo, làm phiền'));
      await leaveThenFail(tester);
    });
  });

  group('RD-09', () {
    Future<void> menu(WidgetTester tester, String item) async {
      hold();
      await open(tester, push(const PostScreen(postId: 'p2')));
      await tap(tester, button('Tuỳ chọn'));
      await tap(tester, find.widgetWithText(PopupMenuItem<PostOption>, item));
    }

    testWidgets('ẩn bài', (tester) async {
      await menu(tester, 'Ẩn bài này');
      await leaveThenFail(tester);
    });

    testWidgets('báo cáo bài', (tester) async {
      await menu(tester, 'Báo cáo');
      await tap(tester, find.text('Quảng cáo, làm phiền'));
      await leaveThenFail(tester);
    });

    Future<void> reportFromSheet(WidgetTester tester) async {
      hold();
      final post = (await repo.fetchPost('p3') as Ok<FeedPost>).value;
      await open(tester, (context) => showCommentsSheet(context, post));
      await tap(tester, button('Báo cáo bài'));
      await tap(tester, find.text('Quảng cáo, làm phiền'));
    }

    // Màn này và tấm bình luận có messenger riêng, đi theo màn khi đang trượt ra.
    testWidgets('ẩn bài, hỏng lúc màn đang trượt ra', (tester) async {
      await menu(tester, 'Ẩn bài này');
      await leaveThenFail(tester, leaving: true);
    });

    testWidgets('báo cáo bài, hỏng lúc màn đang trượt ra', (tester) async {
      await menu(tester, 'Báo cáo');
      await tap(tester, find.text('Quảng cáo, làm phiền'));
      await leaveThenFail(tester, leaving: true);
    });

    testWidgets('còn ở lại bài thì vẫn báo như trước', (tester) async {
      await menu(tester, 'Ẩn bài này');
      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(PostScreen), findsOneWidget);
      expect(find.text(_busy), findsOneWidget);
    });

    testWidgets('báo cáo từ tấm bình luận', (tester) async {
      await reportFromSheet(tester);
      await leaveThenFail(tester);
    });

    testWidgets('tấm bình luận còn mở thì báo ngay trên tấm', (tester) async {
      await reportFromSheet(tester);
      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byType(BottomSheet), matching: find.text(_busy)), findsOneWidget);
    });
  });

  // RD-09 có messenger riêng: báo ở messenger gốc thì khuất sau màn này.
  group('màn đang xem có messenger riêng', () {
    NavigatorState navigator(WidgetTester tester) => tester.state<NavigatorState>(find.byType(Navigator).first);

    Future<void> cover(WidgetTester tester, Widget screen) async {
      navigator(tester).push(MaterialPageRoute<void>(builder: (_) => screen));
      await tester.pumpAndSettle();
    }

    Future<void> fail(WidgetTester tester) async {
      expect(repo.sent, 1);
      repo.gate!.complete();
      await tester.pumpAndSettle();
    }

    testWidgets('từ bài sang RD-08, chặn rồi quay lại bài', (tester) async {
      hold();
      await open(tester, push(const PostScreen(postId: 'p2')));
      await cover(tester, const PersonScreen(accountId: 'u-minh-anh'));
      await tap(tester, personMenu);
      await tap(tester, find.text('Chặn Minh Anh'));
      await tap(tester, find.text('Chặn'));
      navigator(tester).pop();
      await tester.pumpAndSettle();
      await fail(tester);
      expect(find.byType(PostScreen), findsOneWidget);
      expect(find.text(_busy), findsOneWidget);
    });

    testWidgets('ẩn chuyến ở RD-10 rồi bài mở đè lên', (tester) async {
      hold();
      await open(tester, push(const SharedTripScreen(sharedTripId: 't1')));
      await tap(tester, find.byIcon(AppIcons.dotsThree));
      await tap(tester, find.text('Ẩn chuyến này'));
      await cover(tester, const PostScreen(postId: 'p2'));
      await fail(tester);
      expect(find.text(_busy), findsOneWidget);
    });

    testWidgets('ẩn từ thẻ bài rồi bài khác mở đè lên', (tester) async {
      hold();
      final post = (await repo.fetchPost('p2') as Ok<FeedPost>).value;
      await open(tester, push(Scaffold(body: SingleChildScrollView(child: PostCard(post: post)))));
      await tap(tester, find.byIcon(AppIcons.dotsThree));
      await tap(tester, find.text('Ẩn bài này'));
      await cover(tester, const PostScreen(postId: 'p3'));
      await fail(tester);
      expect(find.text(_busy), findsOneWidget);
    });

    testWidgets('mở lại menu của bài trong lúc chờ thì vẫn báo trên bài', (tester) async {
      hold();
      await open(tester, push(const PostScreen(postId: 'p2')));
      await tap(tester, button('Tuỳ chọn'));
      await tap(tester, find.widgetWithText(PopupMenuItem<PostOption>, 'Ẩn bài này'));
      await tap(tester, button('Tuỳ chọn'));
      await fail(tester);
      navigator(tester).pop();
      await tester.pumpAndSettle();
      expect(find.byType(PostScreen), findsOneWidget);
      expect(find.text(_busy), findsOneWidget);
    });

    testWidgets('báo cáo bình luận ở bài rồi rời màn', (tester) async {
      hold();
      await open(tester, push(const PostScreen(postId: 'p2')));
      final report = find.descendant(of: find.byType(CommentThread), matching: find.text('Báo cáo')).first;
      await tester.ensureVisible(report);
      await tester.pumpAndSettle();
      await tap(tester, report);
      await tap(tester, find.text('Quảng cáo, làm phiền'));
      await leaveThenFail(tester);
    });
  });

  // Hết phiên thì không báo gì ở màn đăng nhập hay phiên sau, kể cả câu "đã xong".
  group('hết phiên trước khi lệnh hỏng', () {
    Future<void> endSessionThenFail(WidgetTester tester) async {
      expect(repo.sent, 1);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      ProviderScope.containerOf(tester.element(find.text('mở'))).invalidate(communitySessionProvider);
      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    }

    Future<void> cardMenu(WidgetTester tester, String item) async {
      hold();
      final post = (await repo.fetchPost('p2') as Ok<FeedPost>).value;
      await open(tester, push(Scaffold(body: SingleChildScrollView(child: PostCard(post: post)))));
      await tap(tester, find.byIcon(AppIcons.dotsThree));
      await tap(tester, find.text(item));
    }

    testWidgets('báo cáo ở RD-08', (tester) async {
      hold();
      await open(tester, push(const PersonScreen(accountId: 'u-minh-anh')));
      await tap(tester, personMenu);
      await tap(tester, find.text('Báo cáo'));
      await tap(tester, find.text('Giả làm người khác'));
      await endSessionThenFail(tester);
    });

    testWidgets('báo cáo từ thẻ bài', (tester) async {
      await cardMenu(tester, 'Báo cáo');
      await tap(tester, find.text('Quảng cáo, làm phiền'));
      await endSessionThenFail(tester);
    });

    testWidgets('ẩn từ thẻ bài', (tester) async {
      await cardMenu(tester, 'Ẩn bài này');
      await endSessionThenFail(tester);
    });

    testWidgets('ẩn chuyến ở RD-10', (tester) async {
      hold();
      await open(tester, push(const SharedTripScreen(sharedTripId: 't1')));
      await tap(tester, find.byIcon(AppIcons.dotsThree));
      await tap(tester, find.text('Ẩn chuyến này'));
      await endSessionThenFail(tester);
    });

    testWidgets('ẩn bài ở RD-09', (tester) async {
      hold();
      await open(tester, push(const PostScreen(postId: 'p2')));
      await tap(tester, button('Tuỳ chọn'));
      await tap(tester, find.widgetWithText(PopupMenuItem<PostOption>, 'Ẩn bài này'));
      await endSessionThenFail(tester);
    });

    testWidgets('báo cáo bình luận ở màn dùng messenger gốc', (tester) async {
      hold();
      final post = (await repo.fetchPost('p2') as Ok<FeedPost>).value;
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await open(
          tester, push(Scaffold(body: SingleChildScrollView(child: CommentThread(post: post, composerFocus: focus)))));
      final report = find.descendant(of: find.byType(CommentThread), matching: find.text('Báo cáo')).first;
      await tester.ensureVisible(report);
      await tester.pumpAndSettle();
      await tap(tester, report);
      await tap(tester, find.text('Quảng cáo, làm phiền'));
      await endSessionThenFail(tester);
    });
  });

  testWidgets('xong sau khi đã rời RD-08 thì không báo thêm', (tester) async {
    await open(tester, push(const PersonScreen(accountId: 'u-minh-anh')));
    final gate = repo.okGate = Completer<void>();
    await tap(tester, personMenu);
    await tap(tester, find.text('Ẩn bài của Minh Anh'));
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });
}

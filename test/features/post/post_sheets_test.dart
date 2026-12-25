import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/post/presentation/post_sheets.dart';

import '../../support/fake_community_navigator.dart';

class _Repository extends MockCommunityRepository {
  _Repository() : super(latency: Duration.zero);

  final reports = <(ReportTarget, String, ReportReason)>[];

  @override
  Future<Result<void>> report({
    required ReportTarget target,
    required String targetId,
    required ReportReason reason,
    required String idempotencyKey,
  }) {
    reports.add((target, targetId, reason));
    return super.report(target: target, targetId: targetId, reason: reason, idempotencyKey: idempotencyKey);
  }

  final deleted = <String>[];
  List<String>? sent;
  Completer<void>? sendGate;

  @override
  Future<Result<void>> deleteComment(String postId, String commentId) {
    deleted.add(commentId);
    return super.deleteComment(postId, commentId);
  }

  @override
  Future<Result<void>> sendPost(String postId, List<String> targetIds, {required String idempotencyKey}) async {
    sent = targetIds;
    await sendGate?.future;
    return super.sendPost(postId, targetIds, idempotencyKey: idempotencyKey);
  }
}

void main() {
  late _Repository repo;
  setUp(() => repo = _Repository());

  Future<void> open(
    WidgetTester tester,
    void Function(BuildContext context, FeedPost post) show, {
    String postId = 'p3',
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final post = (await repo.fetchPost(postId) as Ok<FeedPost>).value;
    await tester.pumpWidget(ProviderScope(
      overrides: communityOverrides(repo, FakeCommunityNavigator()),
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: ListView(children: [
            for (var i = 0; i < 40; i++)
              Builder(
                builder: (context) => TextButton(onPressed: () => show(context, post), child: Text('dòng $i')),
              ),
          ]),
        ),
      ),
    ));
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('dòng 20'));
    await tester.pumpAndSettle();
  }

  void comments(BuildContext context, FeedPost post) => showCommentsSheet(context, post);
  void send(BuildContext context, FeedPost post) => showSendSheet(context, post.id);
  Finder iconButton(String label) => find.byWidgetPredicate((w) => w is AppIconButton && w.label == label);

  testWidgets('tấm bình luận: số bình luận, thích bài, cờ báo cáo bài', (tester) async {
    await open(tester, comments);
    expect(find.text('2 bình luận'), findsOneWidget);
    expect(find.text('23'), findsOneWidget);
    await tester.tap(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Thích bài'));
    await tester.pumpAndSettle();
    expect(find.text('24'), findsOneWidget);

    await tester.tap(iconButton('Báo cáo bài'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quảng cáo, làm phiền'));
    await tester.pumpAndSettle();
    expect(repo.reports, [(ReportTarget.post, 'p3', ReportReason.spam)]);
    expect(find.text('Đã gửi báo cáo'), findsOneWidget);
  });

  testWidgets('bài của mình không có cờ báo cáo', (tester) async {
    await open(tester, comments, postId: 'mine');
    expect(iconButton('Báo cáo bài'), findsNothing);
  });

  testWidgets('TC-T091-1 chưa có bình luận', (tester) async {
    await open(tester, comments, postId: 'p4');
    expect(find.text('Chưa có bình luận nào'), findsOneWidget);
    expect(find.text('Bình luận'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('AC-T091-5 đóng tấm thì về đúng chỗ đang đọc', (tester) async {
    await open(tester, comments);
    double offset() => tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;
    final before = offset();
    await tester.tap(find.byKey(const ValueKey('sheet-handle')));
    await tester.pumpAndSettle();
    expect(find.text('2 bình luận'), findsNothing);
    expect(offset(), before);
  });

  testWidgets('đóng tấm khi còn Hoàn tác thì gọi xoá; snackbar nằm trên ô viết', (tester) async {
    await repo.addComment('p4', content: 'Câu của mình', idempotencyKey: 'a');
    await open(tester, comments, postId: 'p4');
    await tester.tap(find.text('Xoá'));
    await tester.pumpAndSettle();
    expect(repo.deleted, isEmpty);
    expect(find.text('Hoàn tác').hitTestable(), findsOneWidget);
    expect(tester.getBottomLeft(find.byType(SnackBar)).dy, lessThanOrEqualTo(tester.getTopLeft(find.byType(TextField)).dy));

    await tester.tap(find.byKey(const ValueKey('sheet-handle')));
    await tester.pumpAndSettle();
    expect(repo.deleted, ['p4.new0']);
  });

  testWidgets('bàn phím không che ô viết', (tester) async {
    await open(tester, comments);
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(find.byType(TextField)).dy, inInclusiveRange(844 - 320 - 24, 844 - 320));
    expect(tester.takeException(), isNull);
  });

  testWidgets('TC-T091-6 gửi cho 2 nơi', (tester) async {
    await open(tester, send);
    expect(find.text('Gửi cho ai?'), findsOneWidget);
    expect(find.text('Nhóm 3 người'), findsOneWidget);
    expect(find.text('Gửi cách khác'), findsOneWidget);

    await tester.tap(find.text('Minh Anh'));
    await tester.pumpAndSettle();
    expect(find.text('Gửi'), findsOneWidget);
    await tester.tap(find.text('Quốc Huy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gửi 2 nơi'));
    await tester.pumpAndSettle();

    expect(repo.sent, ['u-minh-anh', 'u-quoc-huy']);
    expect(find.text('Gửi cho ai?'), findsNothing);
    expect(find.text('Đã gửi tới 2 nơi'), findsOneWidget);
  });

  testWidgets('gửi một nơi thì báo tên; gửi lỗi thì giữ tấm và lựa chọn', (tester) async {
    await open(tester, send);
    await tester.tap(find.text('Minh Anh'));
    await tester.pumpAndSettle();
    repo.failWith = const OfflineFailure();
    await tester.tap(find.text('Gửi'));
    await tester.pumpAndSettle();
    expect(find.text('Gửi cho ai?'), findsOneWidget);
    expect(find.textContaining('mạng'), findsOneWidget);

    repo.failWith = null;
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gửi'));
    await tester.pumpAndSettle();
    expect(find.text('Đã gửi cho Minh Anh'), findsOneWidget);
  });

  testWidgets('đóng tấm khi đang gửi thì không đóng thêm màn dưới, vẫn báo đã gửi', (tester) async {
    await open(tester, send);
    repo.sendGate = Completer<void>();
    await tester.tap(find.text('Minh Anh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gửi'));
    await tester.pump();
    await tester.tap(iconButton('Đóng'));
    await tester.pump();
    repo.sendGate!.complete();
    await tester.pumpAndSettle();

    expect(find.text('dòng 20'), findsOneWidget);
    expect(find.text('Đã gửi cho Minh Anh'), findsOneWidget);
  });

  testWidgets('Chép link và Gửi cách khác chưa có', (tester) async {
    await open(tester, send);
    await tester.tap(find.text('Chép link'));
    await tester.pumpAndSettle();
    expect(find.text('Tính năng này sẽ có ở bản sau.'), findsOneWidget);
  });

  testWidgets('máy chủ chưa có việc gửi thì nói rõ', (tester) async {
    await open(tester, (context, post) {
      repo.failWith = const UnsupportedFailure();
      showSendSheet(context, post.id);
    });
    expect(find.text('Tính năng này sẽ có ở bản sau.'), findsOneWidget);
  });

  testWidgets('TC-T091-8 cỡ chữ 130%, rộng 360: các tấm không tràn', (tester) async {
    await open(tester, send, size: const Size(360, 640), textScale: 1.3);
    expect(tester.takeException(), isNull);
    await tester.tap(iconButton('Đóng'));
    await tester.pumpAndSettle();
  });

  testWidgets('TC-T091-8 tấm bình luận không tràn khi chữ lớn', (tester) async {
    await open(tester, comments, postId: 'p6', size: const Size(360, 640), textScale: 1.3);
    expect(tester.takeException(), isNull);
  });
}

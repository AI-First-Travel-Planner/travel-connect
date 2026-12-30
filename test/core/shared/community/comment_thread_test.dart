import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/di/account_display_name.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/comment_thread.dart';
import 'package:travel_connect/core/shared/community/presentation/community_widgets.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';

import '../../../support/fake_community_navigator.dart';

/// Ghi lại lệnh xoá và khoá chống gửi trùng.
class _SpyRepository extends MockCommunityRepository {
  _SpyRepository() : super(latency: Duration.zero);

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
  final keys = <String>[];
  Failure? failDelete;

  /// Giữ lệnh gửi lại để thử thao tác trong lúc đang gửi.
  Completer<void>? sendGate;

  @override
  Future<Result<void>> deleteComment(String postId, String commentId) async {
    deleted.add(commentId);
    final failure = failDelete;
    return failure == null ? super.deleteComment(postId, commentId) : Err(failure);
  }

  @override
  Future<Result<PostComment>> addComment(String postId, {required String content, String? replyToCommentId, required String idempotencyKey}) async {
    keys.add(idempotencyKey);
    await sendGate?.future;
    return super.addComment(postId, content: content, replyToCommentId: replyToCommentId, idempotencyKey: idempotencyKey);
  }
}

/// Một bình luận của người có ảnh đại diện.
class _AvatarRepository extends _SpyRepository {
  @override
  Future<Result<CommunityPage<PostComment>>> fetchComments(String postId, {int limit = 50, int offset = 0}) async => Ok(
    CommunityPage(
      items: [
        PostComment(
          id: 'c1',
          postId: postId,
          author: const AuthorRef(
            accountId: 'a1',
            displayName: 'Minh Anh',
            avatar: CommunityPhoto.network('https://i.test/minh-anh'),
          ),
          content: 'Đẹp quá',
          createdAt: DateTime(2026, 12, 20),
        ),
      ],
      total: 1,
    ),
  );
}

class _Host extends StatefulWidget {
  const _Host(this.post);

  final FeedPost post;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SingleChildScrollView(child: CommentThread(post: widget.post, composerFocus: _focus)),
        bottomNavigationBar: CommentComposer(post: widget.post, focusNode: _focus),
      );
}

void main() {
  late _SpyRepository repo;
  setUp(() => repo = _SpyRepository());

  Future<FeedPost> post(String id) async => (await repo.fetchPost(id) as Ok<FeedPost>).value;

  /// Mở màn từ một trang gốc để thử cả lúc rời màn.
  Future<void> open(WidgetTester tester, String id) async {
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final p = await post(id);
    await tester.pumpWidget(ProviderScope(
      overrides: communityOverrides(repo, FakeCommunityNavigator()),
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _Host(p))),
              child: const Text('mở'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
  }

  Finder row(String id) => find.byKey(ValueKey('comment-$id'));
  Finder inRow(String id, String text) => find.descendant(of: row(id), matching: find.text(text));
  Finder iconButton(String label) => find.byWidgetPredicate((w) => w is AppIconButton && w.label == label);
  IconButton sendButton(WidgetTester tester) => tester.widget<IconButton>(find.byType(IconButton));
  String draft(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).controller!.text;
  int count(WidgetTester tester, FeedPost p) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp))).read(communityInteractionsProvider).commentCount(p);

  Future<void> send(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();
  }

  testWidgets('TC-T091-2 trả lời một câu trả lời thì vào nhóm câu gốc', (tester) async {
    await open(tester, 'p2');
    await tester.tap(inRow('p2.1', 'Trả lời'));
    await tester.pumpAndSettle();
    expect(find.text('Trả lời Minh Anh'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus, isTrue);

    await send(tester, 'Cảm ơn bạn');

    final added = tester.getTopLeft(row('p2.new0'));
    expect(added.dy, greaterThan(tester.getTopLeft(row('p2.1')).dy));
    expect(added.dy, lessThan(tester.getTopLeft(row('p2.2')).dy));
    expect(added.dx, tester.getTopLeft(row('p2.1')).dx, reason: 'chỉ thụt một tầng');
    expect(inRow('p2.new0', 'Vừa xong'), findsOneWidget);
    expect(count(tester, await post('p2')), 5);
    expect(draft(tester), isEmpty);
    expect(find.text('Trả lời Minh Anh'), findsNothing);
  });

  testWidgets('thôi trả lời và trả lời bình luận của mình', (tester) async {
    await repo.addComment('p4', content: 'Đẹp quá', idempotencyKey: 'a');
    await open(tester, 'p4');
    await tester.tap(inRow('p4.new0', 'Trả lời'));
    await tester.pumpAndSettle();
    expect(find.text('Trả lời bình luận của bạn'), findsOneWidget);
    await tester.tap(iconButton('Thôi trả lời'));
    await tester.pumpAndSettle();
    expect(find.text('Trả lời bình luận của bạn'), findsNothing);
  });

  testWidgets('ô chỉ có khoảng trắng thì khoá nút gửi, tối đa 300 ký tự', (tester) async {
    await open(tester, 'p4');
    expect(sendButton(tester).onPressed, isNull);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(sendButton(tester).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'a' * 320);
    await tester.pump();
    expect(draft(tester), hasLength(300));
  });

  testWidgets('TC-T091-3 xoá rồi Hoàn tác: cả nhóm trở lại, máy chủ chưa nhận lệnh xoá', (tester) async {
    await repo.addComment('p4', content: 'Câu gốc', idempotencyKey: 'a');
    await repo.addComment('p4', content: 'Câu trả lời', replyToCommentId: 'p4.new0', idempotencyKey: 'b');
    await open(tester, 'p4');
    expect(inRow('p4.new0', 'Báo cáo'), findsNothing);

    await tester.tap(inRow('p4.new0', 'Xoá'));
    await tester.pumpAndSettle();
    expect(row('p4.new0'), findsNothing);
    expect(row('p4.new1'), findsNothing);
    expect(find.text('Đã xoá bình luận'), findsOneWidget);
    expect(count(tester, await post('p4')), 0);

    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(row('p4.new0'), findsOneWidget);
    expect(row('p4.new1'), findsOneWidget);
    expect(count(tester, await post('p4')), 2);
    await tester.pump(const Duration(seconds: 6));
    expect(repo.deleted, isEmpty);
  });

  testWidgets('hết thời gian Hoàn tác thì mới gọi xoá, đúng một lần', (tester) async {
    await repo.addComment('p4', content: 'Câu gốc', idempotencyKey: 'a');
    await open(tester, 'p4');
    await tester.tap(inRow('p4.new0', 'Xoá'));
    await tester.pumpAndSettle();
    expect(repo.deleted, isEmpty);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(repo.deleted, ['p4.new0']);
    expect(find.text('Đã xoá bình luận'), findsNothing);

    Navigator.of(tester.element(find.byType(CommentThread))).pop();
    await tester.pumpAndSettle();
    expect(repo.deleted, ['p4.new0']);
  });

  testWidgets('rời màn khi còn Hoàn tác thì gọi xoá ngay và gỡ snackbar', (tester) async {
    await repo.addComment('p4', content: 'Câu gốc', idempotencyKey: 'a');
    await open(tester, 'p4');
    await tester.tap(inRow('p4.new0', 'Xoá'));
    await tester.pumpAndSettle();

    Navigator.of(tester.element(find.byType(CommentThread))).pop();
    await tester.pumpAndSettle();

    expect(repo.deleted, ['p4.new0']);
    expect(find.text('Đã xoá bình luận'), findsNothing);
  });

  testWidgets('xoá lỗi thì câu trở lại và có báo lỗi', (tester) async {
    await repo.addComment('p4', content: 'Câu gốc', idempotencyKey: 'a');
    repo.failDelete = const OfflineFailure();
    await open(tester, 'p4');
    await tester.tap(inRow('p4.new0', 'Xoá'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    expect(row('p4.new0'), findsOneWidget);
    expect(count(tester, await post('p4')), 1);
    expect(find.textContaining('mạng'), findsOneWidget);
  });

  testWidgets('TC-T110-6, AC-T110-4 xoá câu đã mất ở máy chủ thì coi như xong, không báo lỗi', (tester) async {
    await repo.addComment('p4', content: 'Câu gốc', idempotencyKey: 'a');
    repo.failDelete = const ApiFailure(code: 'COMMUNITY_COMMENT_NOT_FOUND', messageVi: 'Không tìm thấy bình luận.');
    await open(tester, 'p4');
    await tester.tap(inRow('p4.new0', 'Xoá'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();

    expect(repo.deleted, ['p4.new0']);
    expect(row('p4.new0'), findsNothing);
    expect(count(tester, await post('p4')), 0);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('TC-T091-4 gửi khi mất mạng: chữ còn trong ô, gửi lại cùng khoá chỉ ra một bình luận', (tester) async {
    await open(tester, 'p4');
    repo.failWith = const OfflineFailure();
    await send(tester, 'Đẹp quá');
    expect(draft(tester), 'Đẹp quá');
    expect(find.textContaining('mạng'), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pumpAndSettle();

    expect(repo.keys, hasLength(2));
    expect(repo.keys[1], repo.keys[0]);
    expect(draft(tester), isEmpty);
    expect(find.text('Đẹp quá'), findsOneWidget);
    expect(count(tester, await post('p4')), 1);
  });

  testWidgets('bấm gửi trên bàn phím khi đang gửi: không gửi hai lần, không mất chữ', (tester) async {
    await open(tester, 'p4');
    repo.sendGate = Completer<void>();
    await tester.enterText(find.byType(TextField), 'Đẹp quá');
    await tester.pump();
    await tester.tap(find.byTooltip('Gửi'));
    await tester.pump();
    await tester.showKeyboard(find.byType(TextField));
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    expect(draft(tester), 'Đẹp quá');

    repo.failWith = const OfflineFailure();
    repo.sendGate!.complete();
    await tester.pumpAndSettle();
    expect(repo.keys, hasLength(1));
    expect(draft(tester), 'Đẹp quá');
  });

  testWidgets('xoá câu khác khi còn Hoàn tác thì câu trước được gửi xoá', (tester) async {
    await repo.addComment('p4', content: 'Một', idempotencyKey: 'a');
    await repo.addComment('p4', content: 'Hai', idempotencyKey: 'b');
    await open(tester, 'p4');
    await tester.tap(inRow('p4.new0', 'Xoá'));
    await tester.pumpAndSettle();
    await tester.tap(inRow('p4.new1', 'Xoá'));
    await tester.pumpAndSettle();
    expect(repo.deleted, ['p4.new0']);

    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(row('p4.new1'), findsOneWidget);
    expect(row('p4.new0'), findsNothing);
  });

  testWidgets('sửa chữ sau lỗi thì dùng khoá mới', (tester) async {
    await open(tester, 'p4');
    repo.failWith = const ServerFailure();
    await send(tester, 'Đẹp quá');
    repo.failWith = null;
    await send(tester, 'Đẹp thật');
    expect(repo.keys[1], isNot(repo.keys[0]));
  });

  testWidgets('TC-T091-5 báo cáo bình luận: chọn lý do rồi ẩn', (tester) async {
    await open(tester, 'p6');
    await tester.tap(inRow('p6.0', 'Báo cáo'));
    await tester.pumpAndSettle();
    expect(find.text('Báo cáo bình luận này?'), findsOneWidget);

    await tester.tap(find.text('Quảng cáo, làm phiền'));
    await tester.pumpAndSettle();
    expect(repo.reports, [(ReportTarget.comment, 'p6.0', ReportReason.spam)]);

    expect(row('p6.0'), findsNothing);
    expect(row('p6.1'), findsNothing);
    expect(row('p6.2'), findsOneWidget);
    expect(find.text('Đã gửi báo cáo'), findsOneWidget);
    expect(count(tester, await post('p6')), 3);
  });

  testWidgets('thích bình luận: tăng số, lỗi thì trả lại', (tester) async {
    await open(tester, 'p2');
    final like = find.descendant(of: row('p2.0'), matching: iconFinder('Thích bình luận của Quốc Huy'));
    await tester.tap(like);
    await tester.pumpAndSettle();
    expect(inRow('p2.0', '2'), findsOneWidget);

    repo.failWith = const ServerFailure();
    await tester.tap(like);
    await tester.pumpAndSettle();
    expect(inRow('p2.0', '2'), findsOneWidget);
  });

  testWidgets('lỗi tải thì có Thử lại', (tester) async {
    final p = await post('p2');
    repo.failWith = const OfflineFailure();
    await tester.pumpWidget(ProviderScope(
      overrides: communityOverrides(repo, FakeCommunityNavigator()),
      retry: (_, _) => null,
      child: MaterialApp(theme: AppTheme.light(), home: _Host(p)),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Thử lại'), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(row('p2.0'), findsOneWidget);
  });

  group('TASK-170 · ảnh đại diện', () {
    Finder netImage(String url) => find.byWidgetPredicate(
      (w) => w is Image && w.image is NetworkImage && (w.image as NetworkImage).url == url,
    );

    testWidgets('TC-T170-4, AC-T170-5: có ảnh thì tải ảnh; ảnh lỗi thì hiện chữ tắt của tên', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: CommunityAvatar(name: 'Minh Anh', photo: CommunityPhoto.network('https://i.test/a')),
        ),
      );
      expect(netImage('https://i.test/a'), findsOneWidget);
      expect(find.text('MA'), findsNothing);
      // Test không có mạng nên ảnh tải lỗi.
      await tester.pumpAndSettle();
      expect(find.text('MA'), findsOneWidget);
      expect(find.byIcon(Icons.landscape_outlined), findsNothing);
    });

    testWidgets('AC-T170-1: dòng bình luận hiện ảnh của người viết', (tester) async {
      repo = _AvatarRepository();
      await open(tester, 'p1');
      expect(find.descendant(of: row('c1'), matching: netImage('https://i.test/minh-anh')), findsOneWidget);
    });

    testWidgets('TC-T170-7, AC-T170-3: ô viết hiện ảnh của mình, kể cả khi chưa đặt tên', (tester) async {
      final p = await post('p1');
      Future<void> composer({String? name, CommunityPhoto? photo}) async {
        await tester.pumpWidget(ProviderScope(
          key: UniqueKey(),
          overrides: [
            ...communityOverrides(repo, FakeCommunityNavigator()),
            accountDisplayNameProvider.overrideWithValue(name),
            accountAvatarProvider.overrideWithValue(photo),
          ],
          retry: (_, _) => null,
          child: MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(bottomNavigationBar: CommentComposer(post: p, focusNode: FocusNode())),
          ),
        ));
        await tester.pumpAndSettle();
      }

      const photo = CommunityPhoto.network('https://i.test/t');
      await composer(name: 'Hoài An', photo: photo);
      expect(netImage('https://i.test/t'), findsOneWidget);
      await composer(photo: photo);
      expect(netImage('https://i.test/t'), findsOneWidget);
      // Chưa có tên mà ảnh lỗi thì hiện icon người, không để vòng tròn trống.
      expect(find.byIcon(AppIcons.navMe), findsOneWidget);
      await composer(name: 'Hoài An');
      expect(netImage('https://i.test/t'), findsNothing);
      expect(find.text('HA'), findsOneWidget);
      await composer();
      expect(find.byIcon(AppIcons.navMe), findsOneWidget);
    });
  });
}

Finder iconFinder(String label) => find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label);

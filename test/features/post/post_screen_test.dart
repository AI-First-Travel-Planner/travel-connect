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
import 'package:travel_connect/core/shared/community/presentation/post_card.dart';
import 'package:travel_connect/core/shared/community/presentation/story_text.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/shared_post_revision.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/state_view.dart';
import 'package:travel_connect/features/post/presentation/post_screen.dart';

import '../../support/fake_community_navigator.dart';

/// Trả [stub] thay cho bài trong dữ liệu mẫu, để thử bài của mình và field thiếu.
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

  FeedPost? stub;

  /// Bài vừa bị xoá ở nơi khác.
  bool gone = false;
  var fetches = 0;
  Completer<void>? hideGate;
  bool noTrips = false;

  @override
  Future<Result<List<TripPick>>> fetchTripsForPlace(String placeId) async =>
      noTrips ? const Ok([]) : super.fetchTripsForPlace(placeId);

  @override
  Future<Result<void>> setPostHidden(String postId, bool hidden) async {
    await hideGate?.future;
    return super.setPostHidden(postId, hidden);
  }

  @override
  Future<Result<FeedPost>> fetchPost(String postId) async {
    fetches++;
    await loadGate?.future;
    if (gone) return const Err(ApiFailure(code: 'COMMUNITY_POST_NOT_FOUND', messageVi: 'Không tìm thấy bài đăng.'));
    return stub == null ? super.fetchPost(postId) : Ok(stub!);
  }

  Completer<void>? loadGate;
  final checkinSaves = <(String, bool)>[];

  @override
  Future<Result<bool>> setCheckinSaved(String postId, bool saved) {
    checkinSaves.add((postId, saved));
    return super.setCheckinSaved(postId, saved);
  }
}

CheckinPost _checkin({
  DateTime? publishedAt,
  DateTime? visitedOn,
  int? costVnd,
  String? caption,
  bool isMine = false,
  bool isVerified = false,
  PostVisibility? visibility,
  int photoCount = 0,
}) =>
    CheckinPost(
      id: 'c1',
      author: const AuthorRef(accountId: 'u-thu-ha', displayName: 'Thu Hà'),
      place: const PostPlace(placeId: 'x', name: 'Quán nhỏ'),
      publishedAt: publishedAt ?? DateTime.utc(2026, 12, 30, 3),
      visitedOn: visitedOn ?? DateTime(2026, 12, 30),
      costVnd: costVnd,
      caption: caption,
      isMine: isMine,
      isVerified: isVerified,
      visibility: visibility,
      photos: List.filled(photoCount, const CommunityPhoto.asset('hue')),
    );

void main() {
  late _Repository repo;
  late FakeCommunityNavigator navigator;
  setUp(() {
    repo = _Repository();
    navigator = FakeCommunityNavigator();
  });

  Future<void> open(WidgetTester tester, String postId, {
    Size size = const Size(390, 844),
    double textScale = 1,
    String? notice,
    FeedPost? card,
    bool settle = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: communityOverrides(repo, navigator),
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: ListView(children: [
              TextButton(
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => PostScreen(postId: postId, notice: notice))),
                child: const Text('mở'),
              ),
              if (card != null) PostCard(post: card),
            ]),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('mở'));
    if (settle) {
      await tester.pumpAndSettle();
      return;
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Finder iconButton(String label) => find.byWidgetPredicate((w) => w is AppIconButton && w.label == label);
  Finder action(String label) => find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label);
  CommunityInteractions interactions(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp))).read(communityInteractionsProvider);

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    // Giữa màn, để không nằm dưới thanh trên cố định.
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('bài đầy đủ: nơi, điểm bốn mặt, người đăng, lời kể, bình luận', (tester) async {
    await open(tester, 'p2');
    expect(find.text('Mì Quảng Bà Mua'), findsWidgets);
    expect(find.text('4.3'), findsOneWidget);
    expect(find.text('(5.118)'), findsOneWidget);
    expect(find.text('2 km'), findsOneWidget);
    expect(find.text('Trần Bình Trọng, Hải Châu, Đà Nẵng'), findsOneWidget);
    for (final mark in ['Đồ ăn', 'Giá cả', 'Không gian', 'Dịch vụ']) {
      expect(find.text(mark), findsOneWidget);
    }
    expect(find.text('Theo dõi'), findsOneWidget);
    expect(find.text('Tô đầy thịt, rau tươi. Đi trước 11 giờ để khỏi chờ bàn.'), findsOneWidget);
    expect(find.text('Thêm vào chuyến đi'), findsOneWidget);
    expect(find.byKey(const ValueKey('comment-p2.0')), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('field thiếu thì ẩn, địa chỉ báo chưa xác định', (tester) async {
    repo.stub = CheckinPost(
      id: 'p4',
      author: const AuthorRef(accountId: 'u-thu-ha', displayName: 'Thu Hà'),
      place: const PostPlace(placeId: 'x', name: 'Quán nhỏ'),
      publishedAt: DateTime(2026, 12, 11),
      ratings: const FourRatings(food: 4),
    );
    await open(tester, 'p4');
    expect(find.text('Địa chỉ: chưa xác định'), findsOneWidget);
    expect(find.text('Đồ ăn'), findsOneWidget);
    expect(find.text('Giá cả'), findsNothing);
    expect(find.textContaining(' km'), findsNothing);
    expect(find.text('Chưa có bình luận nào.'), findsOneWidget);
  });

  testWidgets('RD-09 ẩn dòng nguồn ảnh ở cuối lời kể', (tester) async {
    repo.stub = _checkin(caption: 'Gió bay cả mũ.\n\nẢnh: Balou46 (CC BY-SA 3.0), Wikimedia Commons.');
    await open(tester, 'c1');

    expect(find.text('Gió bay cả mũ.', findRichText: true), findsOneWidget);
    expect(find.textContaining('Wikimedia', findRichText: true), findsNothing);
  });

  // Sang cho đổi 31/12/2026 (TASK-193 §11 A1): trước đó không có nút Tuỳ chọn.
  testWidgets('bài của mình: không Theo dõi, không Thêm vào chuyến, có Tuỳ chọn', (tester) async {
    repo.stub = CheckinPost(
      id: 'p4',
      author: const AuthorRef(accountId: 'me', displayName: 'Bạn'),
      place: const PostPlace(placeId: 'x', name: 'Quán nhỏ'),
      publishedAt: DateTime(2026, 12, 11),
      isMine: true,
    );
    await open(tester, 'p4');
    expect(find.text('Theo dõi'), findsNothing);
    expect(find.text('Thêm vào chuyến đi'), findsNothing);
    expect(iconButton('Tuỳ chọn'), findsOneWidget);
  });

  testWidgets('thích, lưu, theo dõi đổi trạng thái dùng chung', (tester) async {
    await open(tester, 'p2');
    await tapVisible(tester, action('Thích'));
    await tapVisible(tester, action('Lưu'));
    await tapVisible(tester, find.text('Theo dõi'));
    expect(interactions(tester).likes['p2'], (isLiked: true, likeCount: 20));
    expect(interactions(tester).saves['p2'], isTrue);
    expect(interactions(tester).follows['u-minh-anh'], isTrue);
    expect(find.text('Đang theo dõi'), findsOneWidget);
  });

  testWidgets('thao tác lỗi thì trả lại và báo', (tester) async {
    await open(tester, 'p2');
    repo.failWith = const OfflineFailure();
    await tapVisible(tester, find.text('Theo dõi'));
    expect(find.text('Theo dõi'), findsOneWidget);
    expect(find.textContaining('mạng'), findsOneWidget);
  });

  testWidgets('mở nơi, người đăng, gửi qua lớp điều hướng', (tester) async {
    await open(tester, 'p2');
    await tapVisible(tester, find.text('Trần Bình Trọng, Hải Châu, Đà Nẵng'));
    await tapVisible(tester, find.text('10 thg 12').first);
    await tapVisible(tester, action('Gửi cho bạn bè'));
    expect(navigator.calls, ['place:Mì Quảng Bà Mua', 'person:u-minh-anh', 'send:p2']);
  });

  testWidgets('nút bình luận cuộn tới phần bình luận và đặt con trỏ vào ô viết', (tester) async {
    await open(tester, 'p2');
    await tapVisible(tester, action('Bình luận, 4'));
    expect(tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus, isTrue);
    expect(tester.getTopLeft(find.byKey(const ValueKey('comment-p2.0'))).dy, lessThan(600));
  });

  testWidgets('bàn phím không che ô viết ở bài đầy đủ', (tester) async {
    await open(tester, 'p2');
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(find.byType(TextField)).dy, inInclusiveRange(844 - 320 - 24, 844 - 320));
  });

  testWidgets('ẩn bài thì về màn trước, Hoàn tác đưa lại', (tester) async {
    await open(tester, 'p2');
    await tester.tap(iconButton('Tuỳ chọn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ẩn bài này'));
    await tester.pumpAndSettle();
    expect(find.byType(PostScreen), findsNothing);
    expect(find.text('Đã ẩn bài này'), findsOneWidget);
    expect(interactions(tester).hiddenPosts['p2'], isTrue);

    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(interactions(tester).hiddenPosts['p2'], isFalse);
  });

  testWidgets('quay lại trước khi ẩn xong thì không đóng thêm màn trước', (tester) async {
    await open(tester, 'p2');
    repo.hideGate = Completer<void>();
    await tester.tap(iconButton('Tuỳ chọn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ẩn bài này'));
    await tester.pumpAndSettle();
    await tester.tap(iconButton('Quay lại'));
    await tester.pump();
    repo.hideGate!.complete();
    await tester.pumpAndSettle();

    expect(find.text('mở'), findsOneWidget);
    expect(find.text('Đã ẩn bài này'), findsOneWidget);
  });

  testWidgets('ẩn bài của người đăng, snackbar tự đóng', (tester) async {
    await open(tester, 'p2');
    await tester.tap(iconButton('Tuỳ chọn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ẩn bài của Minh Anh'));
    await tester.pumpAndSettle();
    expect(interactions(tester).hiddenAuthors['u-minh-anh'], isTrue);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Đã ẩn mọi bài của Minh Anh'), findsNothing);
  });

  testWidgets('báo cáo bài phải chọn lý do', (tester) async {
    await open(tester, 'p2');
    await tester.tap(iconButton('Tuỳ chọn'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PopupMenuItem<PostOption>, 'Báo cáo'));
    await tester.pumpAndSettle();
    expect(find.text('Báo cáo bài này?'), findsOneWidget);
    await tester.tap(find.text('Nội dung xúc phạm hoặc phản cảm'));
    await tester.pumpAndSettle();
    expect(repo.reports, [(ReportTarget.post, 'p2', ReportReason.offensive)]);
    expect(find.text('Đã gửi báo cáo'), findsOneWidget);
  });

  testWidgets('nhiều bình luận: chạm nút bình luận thì tiêu đề nằm dưới thanh trên', (tester) async {
    for (var i = 0; i < 20; i++) {
      await repo.addComment('p2', content: 'Câu $i', idempotencyKey: 'k$i');
    }
    await open(tester, 'p2');
    await tapVisible(tester, action('Bình luận, 24'));

    final bar = tester.getBottomLeft(iconButton('Quay lại')).dy;
    expect(tester.getTopLeft(find.text('Bình luận')).dy, inInclusiveRange(bar, 844 / 2));
  });

  testWidgets('chưa có chuyến nào thì Lên lịch với AI mở màn tạo chuyến', (tester) async {
    repo.noTrips = true;
    await open(tester, 'p2');
    await tapVisible(tester, find.text('Thêm vào chuyến đi'));
    expect(find.text('Bạn chưa có chuyến nào sắp đi.'), findsOneWidget);
    await tester.tap(find.text('Lên lịch với AI'));
    await tester.pumpAndSettle();
    expect(navigator.calls, ['create-trip']);
  });

  testWidgets('TC-T091-7 thêm nơi vào chuyến, mở lại thì khoá, Hoàn tác gỡ ra', (tester) async {
    await open(tester, 'p2');
    await tapVisible(tester, find.text('Thêm vào chuyến đi'));
    expect(find.text('Thêm vào chuyến nào?'), findsOneWidget);
    expect(find.text('15/01 – 17/01/2027'), findsOneWidget);

    await tester.tap(find.text('Đà Nẵng'));
    await tester.pumpAndSettle();
    expect(find.text('Đã thêm vào chuyến Đà Nẵng, phần Chưa xếp giờ'), findsOneWidget);
    expect(find.text('Thêm vào chuyến nào?'), findsNothing);

    await tapVisible(tester, find.text('Thêm vào chuyến đi'));
    expect(find.text('Đã có nơi này'), findsOneWidget);
    await tester.tap(find.text('Đã có nơi này'));
    await tester.pumpAndSettle();
    expect(find.text('Thêm vào chuyến nào?'), findsOneWidget);
    await tester.tap(iconButton('Đóng'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Thêm vào chuyến đi'));
    expect(find.text('Đã có nơi này'), findsNothing);
  });

  testWidgets('thêm nơi lỗi thì báo, chuyến không đổi', (tester) async {
    await open(tester, 'p2');
    await tapVisible(tester, find.text('Thêm vào chuyến đi'));
    repo.failWith = const UnsupportedFailure();
    await tester.tap(find.text('Đà Nẵng'));
    await tester.pumpAndSettle();
    expect(find.text('Tính năng này sẽ có ở bản sau.'), findsOneWidget);
    expect(find.textContaining('Đã thêm vào chuyến'), findsNothing);
  });

  testWidgets('bài không còn: báo và quay lại', (tester) async {
    await open(tester, 'khong-co');
    expect(find.text('Không tìm thấy bài đăng.'), findsOneWidget);
    await tester.tap(find.text('Quay lại'));
    await tester.pumpAndSettle();
    expect(find.byType(PostScreen), findsNothing);
  });

  testWidgets('mất mạng lúc tải: Thử lại được', (tester) async {
    repo.failWith = const OfflineFailure();
    await open(tester, 'p2');
    expect(find.text('Thử lại'), findsOneWidget);
    repo.failWith = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Thêm vào chuyến đi'), findsOneWidget);
  });

  testWidgets('TC-T091-8 cỡ chữ 130%, rộng 360 không tràn', (tester) async {
    await open(tester, 'p6', size: const Size(360, 720), textScale: 1.3);
    expect(tester.takeException(), isNull);
    await tapVisible(tester, find.text('Thêm vào chuyến đi'));
    expect(tester.takeException(), isNull);
    await tester.tap(iconButton('Đóng'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  group('TASK-193 · bài của mình', () {
    ProviderContainer container(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(iconButton('Tuỳ chọn'));
      await tester.pumpAndSettle();
    }

    Future<void> choose(WidgetTester tester, String item) async {
      await openMenu(tester);
      await tester.tap(find.text(item));
      await tester.pumpAndSettle();
    }

    testWidgets('TC-T193-8: đúng ba mục, không có Ẩn, Báo cáo', (tester) async {
      repo.stub = _checkin(isMine: true);
      await open(tester, 'c1');
      await openMenu(tester);
      expect(find.byWidgetPredicate((w) => w is PopupMenuItem), findsNWidgets(4));
      for (final item in ['Sửa bài', 'Ai xem được', 'Gắn vào chuyến', 'Xoá bài']) {
        expect(find.text(item), findsOneWidget);
      }
    });

    testWidgets('TC-T193-10: bài của người khác giữ ba mục cũ', (tester) async {
      repo.stub = _checkin();
      await open(tester, 'c1');
      await openMenu(tester);
      for (final item in ['Ẩn bài này', 'Ẩn bài của Thu Hà', 'Báo cáo']) {
        expect(find.text(item), findsOneWidget);
      }
      expect(find.text('Xoá bài'), findsNothing);
    });

    for (final (item, call) in [('Sửa bài', 'edit-checkin:c1'), ('Ai xem được', 'checkin-audience:c1')]) {
      testWidgets('chọn "$item" gọi đúng việc, vẫn ở màn bài', (tester) async {
        repo.stub = _checkin(isMine: true);
        await open(tester, 'c1');
        await choose(tester, item);
        expect(navigator.calls, [call]);
        expect(find.byType(PostScreen), findsOneWidget);
      });
    }

    testWidgets('TC-T193-14: xoá xong về màn trước, báo "Đã xoá bài", không đọc lại bài đã xoá', (tester) async {
      repo.stub = _checkin(isMine: true);
      await open(tester, 'c1');
      navigator.onDelete = container(tester).read(sharedPostRevisionProvider.notifier).bump;
      await choose(tester, 'Xoá bài');
      expect(navigator.calls, ['delete-checkin:c1']);
      expect(find.byType(PostScreen), findsNothing);
      expect(find.text('Đã xoá bài'), findsOneWidget);
      expect(repo.fetches, 1);
    });

    testWidgets('TC-T193-14: không xoá thì ở lại màn bài', (tester) async {
      repo.stub = _checkin(isMine: true);
      navigator.deletes = false;
      await open(tester, 'c1');
      await choose(tester, 'Xoá bài');
      expect(find.byType(PostScreen), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('FR-T193-6: bài vừa sửa thì đọc lại, giữ bài cũ trong lúc chờ; bài không còn thì báo', (tester) async {
      repo.stub = _checkin(isMine: true, caption: 'Bản cũ');
      await open(tester, 'c1');
      final posts = container(tester).read(sharedPostRevisionProvider.notifier);
      final gate = repo.loadGate = Completer<void>();
      repo.stub = _checkin(isMine: true, caption: 'Bản mới');
      posts.bump();
      await tester.pump();
      expect(find.text('Bản cũ'), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Bản mới'), findsOneWidget);

      repo.gone = true;
      posts.bump();
      await tester.pumpAndSettle();
      expect(find.text('Bản mới'), findsNothing);
      expect(find.text('Không tìm thấy bài đăng.'), findsOneWidget);
    });
  });

  testWidgets('TASK-193 FR-T193-6: bài đổi khi màn khác đang che, quay về thì đọc lại một lần', (tester) async {
    repo.stub = _checkin(isMine: true, caption: 'Bản cũ');
    await open(tester, 'c1');
    final posts = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
        .read(sharedPostRevisionProvider.notifier);
    final navigator = Navigator.of(tester.element(find.byType(PostScreen)));
    unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold())));
    await tester.pumpAndSettle();
    repo.stub = _checkin(isMine: true, caption: 'Bản mới');
    posts.bump();
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.text('Bản mới'), findsOneWidget);
    expect(repo.fetches, 2);
  });

  testWidgets('TASK-193: bài đổi khi RD-09 còn tải lần đầu thì đọc lại', (tester) async {
    repo.stub = _checkin(isMine: true, caption: 'Bản cũ');
    final gate = repo.loadGate = Completer<void>();
    await open(tester, 'c1', settle: false);
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
        .read(sharedPostRevisionProvider.notifier)
        .bump();
    await tester.pump();
    expect(repo.fetches, 2);
    gate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('TASK-193: bài bớt ảnh khi đang xem ảnh cuối thì vẫn có một chấm sáng', (tester) async {
    repo.stub = _checkin(isMine: true, photoCount: 3);
    await open(tester, 'c1');
    for (var i = 0; i < 2; i++) {
      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
    }
    Iterable<double> dots() => tester
        .widgetList<Container>(find.descendant(of: find.byType(PostScreen), matching: find.byType(Container)))
        .map((c) => c.decoration)
        .whereType<BoxDecoration>()
        .where((d) => d.shape == BoxShape.circle && d.color != null && d.color!.withValues(alpha: 1) == const Color(0xFFFFFFFF))
        .map((d) => d.color!.a);
    expect(dots(), [0.5, 0.5, 1]);
    repo.stub = _checkin(isMine: true, photoCount: 2);
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
        .read(sharedPostRevisionProvider.notifier)
        .bump();
    await tester.pumpAndSettle();
    expect(dots(), [0.5, 1]);
  });

  group('TASK-188 · thông tin của bài check-in', () {
    for (final (verified, text, other) in [
      (true, 'Đã xác thực vị trí', 'Chưa xác thực vị trí'),
      (false, 'Chưa xác thực vị trí', 'Đã xác thực vị trí'),
    ]) {
      testWidgets('TC-T188-15, AC-T188-3: isVerified = $verified', (tester) async {
        repo.stub = _checkin(isVerified: verified);
        await open(tester, 'c1');
        expect(find.text(text), findsOneWidget);
        expect(find.text(other), findsNothing);
      });
    }

    testWidgets('TC-T188-16: ngày đi khác ngày đăng, có chi phí; nằm trên lời kể, dưới hàng nút', (tester) async {
      repo.stub = _checkin(visitedOn: DateTime(2026, 12, 28), costVnd: 60000, caption: 'Mì **ngon**');
      await open(tester, 'c1');
      expect(find.text('Đi ngày 28 thg 12'), findsOneWidget);
      expect(find.text('Đã chi 60.000 đ'), findsOneWidget);
      final tops = [
        for (final f in [
          action('Thích'),
          find.text('Chưa xác thực vị trí'),
          find.text('Đi ngày 28 thg 12'),
          find.text('Đã chi 60.000 đ'),
          find.text('Mì ngon'),
        ])
          tester.getTopLeft(f).dy,
      ];
      expect(tops, [...tops]..sort());
    });

    testWidgets('TC-T188-17, AC-T188-5: đi đúng ngày đăng theo giờ Việt Nam, không chi phí', (tester) async {
      // 23:30 ngày 29/12 và 00:30 ngày 30/12 giờ Việt Nam.
      for (final (at, day) in [(DateTime.utc(2026, 12, 29, 16, 30), 29), (DateTime.utc(2026, 12, 29, 17, 30), 30)]) {
        repo.stub = _checkin(publishedAt: at, visitedOn: DateTime(2026, 12, day));
        await tester.pumpWidget(const SizedBox());
        await open(tester, 'c1');
        expect(find.textContaining('Đi ngày'), findsNothing);
        expect(find.textContaining('Đã chi'), findsNothing);
        expect(find.byType(StoryText), findsNothing);
      }
    });

    for (final (visibility, text) in [
      (PostVisibility.public, 'Công khai'),
      (PostVisibility.followers, 'Bạn bè'),
      (PostVisibility.private, 'Chỉ mình tôi'),
    ]) {
      testWidgets('TC-T188-18: "$text" chỉ hiện ở bài của mình', (tester) async {
        repo.stub = _checkin(isMine: true, visibility: visibility);
        await open(tester, 'c1');
        expect(find.text(text), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        repo.stub = _checkin(visibility: visibility);
        await open(tester, 'c1');
        expect(find.text(text), findsNothing);
      });
    }

    testWidgets('TC-T188-19: đang tải, lỗi máy chủ, mất mạng, không còn bài', (tester) async {
      repo.loadGate = Completer<void>();
      await open(tester, 'p2', settle: false);
      expect(find.byWidgetPredicate((w) => w is StateView), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
      expect(find.text('Mì Quảng Bà Mua'), findsNothing);
      repo.loadGate!.complete();
      repo.loadGate = null;
      await tester.pumpAndSettle();
      expect(find.text('Mì Quảng Bà Mua'), findsWidgets);

      for (final (failure, text, button) in [
        (const ServerFailure(), null, 'Thử lại'),
        (const OfflineFailure(), 'mạng', 'Thử lại'),
        (
          const ApiFailure(code: 'COMMUNITY_POST_NOT_FOUND', messageVi: 'Không tìm thấy bài đăng.'),
          'Không tìm thấy bài đăng.',
          'Quay lại'
        ),
      ]) {
        await tester.pumpWidget(const SizedBox());
        repo.failWith = failure;
        await open(tester, 'p2');
        if (text != null) expect(find.textContaining(text), findsWidgets, reason: '$failure');
        expect(find.text(button), findsOneWidget, reason: '$failure');
      }
    });

    testWidgets('TC-T188-20: chữ 130%, rộng 360, đủ mọi dòng thì không tràn', (tester) async {
      repo.stub = _checkin(
        visitedOn: DateTime(2026, 12, 28),
        costVnd: 10000000000,
        caption: 'Nên biết:\n- ${'Đi **sớm** để khỏi chờ bàn. ' * 6}\n- Mang nước',
        isMine: true,
        visibility: PostVisibility.private,
      );
      await open(tester, 'c1', size: const Size(360, 640), textScale: 1.3);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('TC-T188-22, AC-T188-6: lưu ở RD-09 thì thẻ ở RD-60 bật theo, một lời gọi', (tester) async {
      final post = (await repo.fetchPost('p2') as Ok<FeedPost>).value;
      await open(tester, 'p2', card: post);
      await tapVisible(tester, action('Lưu'));
      await tester.tap(iconButton('Quay lại'));
      await tester.pumpAndSettle();

      expect(find.byType(PostScreen), findsNothing);
      expect(find.byIcon(AppIcons.bookmarkSimpleFill), findsOneWidget);
      expect(repo.checkinSaves, [('p2', true)]);
    });

    testWidgets('TC-T188-23, AC-T188-8: câu báo hiện đúng một lần trên RD-09', (tester) async {
      await open(tester, 'p2', notice: 'Đã đăng check-in');
      expect(find.descendant(of: find.byType(PostScreen), matching: find.text('Đã đăng check-in')), findsOneWidget);

      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(find.text('Đã đăng check-in'), findsNothing);
      // Dựng lại màn (đổi trạng thái lưu) không hiện lại câu báo.
      await tapVisible(tester, action('Lưu'));
      expect(find.text('Đã đăng check-in'), findsNothing);
    });

    testWidgets('TC-T188-23: không có câu báo thì không có snackbar', (tester) async {
      await open(tester, 'p2');
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}

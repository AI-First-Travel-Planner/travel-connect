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
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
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
  Future<Result<FeedPost>> fetchPost(String postId) async => stub == null ? super.fetchPost(postId) : Ok(stub!);
}

void main() {
  late _Repository repo;
  late FakeCommunityNavigator navigator;
  setUp(() {
    repo = _Repository();
    navigator = FakeCommunityNavigator();
  });

  Future<void> open(WidgetTester tester, String postId, {Size size = const Size(390, 844), double textScale = 1}) async {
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
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PostScreen(postId: postId))),
              child: const Text('mở'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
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

  testWidgets('bài của mình: không Theo dõi, không Thêm vào chuyến, không Tuỳ chọn', (tester) async {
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
    expect(iconButton('Tuỳ chọn'), findsNothing);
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
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/presentation/comment_thread.dart';
import 'package:travel_connect/features/shared_trip/presentation/shared_trip_screen.dart';
import 'package:travel_connect/features/shared_trip/state/shared_trip_controller.dart';

import '../../support/fake_community_navigator.dart';

/// Giữ lệnh ẩn tới khi [gate] mở.
class _SlowHideRepo extends MockCommunityRepository {
  _SlowHideRepo() : super(latency: Duration.zero);

  final gate = Completer<void>();

  @override
  Future<Result<void>> setPostHidden(String postId, bool hidden) async {
    await gate.future;
    return super.setPostHidden(postId, hidden);
  }
}

/// Mở RD-10 đè lên một màn trống để nút quay lại có chỗ về.
Future<void> pumpTrip(
  WidgetTester tester,
  MockCommunityRepository repo,
  FakeCommunityNavigator navigator,
  String id, {
  DateTime? today,
  Size size = const Size(390, 844),
  double textScale = 1,
  bool openUse = false,
  bool settle = true,
  List<Override> overrides = const [],
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    retry: (_, _) => null,
    overrides: [
      ...communityOverrides(repo, navigator),
      sharedTripTodayProvider.overrideWithValue(today ?? DateTime(2026, 12, 1)),
      ...overrides,
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => SharedTripScreen(sharedTripId: id, openUse: openUse))),
            child: const Text('mở'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('mở'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  // Đưa vào giữa khung nhìn, sát mép trên thì bị thanh trên che.
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

MockCommunityRepository newRepo() => MockCommunityRepository(latency: Duration.zero);

/// Ghi lại báo cáo đã gửi.
class _ReportSpy extends MockCommunityRepository {
  _ReportSpy() : super(latency: Duration.zero);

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
}

/// Giữ lượt đọc chuyến tới khi [gate] mở.
class _SlowTripRepo extends MockCommunityRepository {
  _SlowTripRepo() : super(latency: Duration.zero);

  final gate = Completer<void>();

  @override
  Future<Result<SharedTripDetail>> fetchSharedTrip(String sharedTripId) async {
    await gate.future;
    return super.fetchSharedTrip(sharedTripId);
  }
}

/// Chuyến không còn lịch trình.
class _NoDaysRepo extends MockCommunityRepository {
  _NoDaysRepo() : super(latency: Duration.zero);

  @override
  Future<Result<SharedTripDetail>> fetchSharedTrip(String sharedTripId) async {
    final result = await super.fetchSharedTrip(sharedTripId);
    return switch (result) { Ok(:final value) => Ok(SharedTripDetail(summary: value.summary)), Err() => result };
  }
}

/// Tải được nhưng mọi thao tác thích đều lỗi.
class _LikeFailsRepo extends MockCommunityRepository {
  _LikeFailsRepo() : super(latency: Duration.zero);

  @override
  Future<Result<({bool isLiked, int likeCount})>> setLiked(String postId, bool liked) async =>
      const Err(OfflineFailure());
}

Finder stat(String name, String value) =>
    find.descendant(of: find.byKey(Key('sharedTripStat-$name')), matching: find.text(value));

final stops = find.byWidgetPredicate(
    (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('sharedStop-'));

void main() {
  testWidgets('mở từ "Dùng lịch này" ở Trang chủ thì hiện sẵn tấm dùng lịch, đóng rồi không tự mở lại', (tester) async {
    final repo = newRepo();
    await pumpTrip(tester, repo, FakeCommunityNavigator(), 't1', openUse: true);
    final l10n = lookupAppLocalizations(const Locale('vi'));
    expect(find.text(l10n.sharedTripCopy), findsOneWidget);

    Navigator.of(tester.element(find.text(l10n.sharedTripCopy))).pop();
    await tester.pumpAndSettle();
    expect(find.text(l10n.sharedTripCopy), findsNothing);
  });

  late FakeCommunityNavigator navigator;
  setUp(() => navigator = FakeCommunityNavigator());

  testWidgets('TC-T093-1: t1 có tên, ngày, chi phí và ba số', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 't1');

    expect(find.text('Đà Nẵng, Hội An'), findsOneWidget);
    expect(find.text('09/12 – 11/12/2026'), findsOneWidget);
    expect(find.text('Ước tính 3.200.000 đ'), findsOneWidget);
    expect(stat('days', '3'), findsOneWidget);
    expect(stat('stops', '21'), findsOneWidget);
    expect(stat('people', '2'), findsOneWidget);
    expect(find.text('3 lượt dùng\n189 lượt xem'), findsOneWidget);
    expect(find.textContaining('Thứ tư, 09/12'), findsOneWidget);
    expect(find.textContaining('7 điểm dừng, 07:30 – 20:30'), findsOneWidget);
    expect(find.textContaining('Nghỉ đêm: Khu nghỉ Hàng Dừa'), findsNWidgets(2));
    expect(find.byType(CommentThread), findsOneWidget);
    expect(find.byType(CommentComposer), findsOneWidget);
  });

  testWidgets('TC-T093-2 / AC-T093-1: t2 không cho xem ngày và chi phí thì ẩn', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 't2');

    expect(find.text('Hội An, Đà Nẵng'), findsOneWidget);
    expect(find.byKey(const Key('sharedTripDateCost')), findsNothing);
    expect(find.textContaining('Ước tính'), findsNothing);
    expect(find.textContaining('Thứ '), findsNothing);
    expect(find.textContaining('0 đ'), findsNothing);
  });

  testWidgets('TC-T093-3: đổi sang Lịch trình gọn vẫn cùng số ngày và nơi', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 't1');
    expect(stops, findsNWidgets(21));

    await tapVisible(tester, find.text('Lịch trình gọn'));

    expect(stops, findsNWidgets(21));
    for (final day in ['Ngày 1', 'Ngày 2', 'Ngày 3']) {
      expect(find.text(day), findsOneWidget);
    }
    await tapVisible(tester, find.text('Mì Quảng Cô Bảy'));
    expect(navigator.calls, ['place:Mì Quảng Cô Bảy']);
  });

  testWidgets('TC-T093-6: bài của mình đổi nút, ngày trống báo chưa có hoạt động', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 'mine');

    expect(find.bySemanticsLabel('Lưu'), findsNothing);
    expect(find.text('Theo dõi'), findsNothing);
    expect(find.text('Dùng lịch này'), findsNothing);
    expect(find.byIcon(AppIcons.dotsThree), findsNothing);
    expect(find.textContaining('Chưa có hoạt động'), findsOneWidget);

    await tapVisible(tester, find.text('Mở lịch trình'));
    expect(navigator.calls, ['my-trips']);
  });

  testWidgets('TC-T093-7: mất mạng thì có Thử lại và nút quay lại, thử lại được chuyến', (tester) async {
    final repo = newRepo()..failWith = const OfflineFailure();
    await pumpTrip(tester, repo, navigator, 't1');
    expect(find.text('Thử lại'), findsOneWidget);
    expect(find.byIcon(AppIcons.arrowLeft), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();

    expect(find.text('Đà Nẵng, Hội An'), findsOneWidget);
  });

  testWidgets('chuyến không còn chia sẻ: câu riêng và nút quay lại', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 'khong-co');

    expect(find.text('Không tìm thấy chuyến đi được chia sẻ.'), findsOneWidget);
    await tester.tap(find.text('Quay lại'));
    await tester.pumpAndSettle();
    expect(find.byType(SharedTripScreen), findsNothing);
  });

  testWidgets('days null: báo không còn lịch trình, ẩn Dùng lịch này', (tester) async {
    await pumpTrip(tester, _NoDaysRepo(), navigator, 't1');

    expect(find.text('Chuyến này không còn lịch trình.'), findsOneWidget);
    expect(find.text('Dùng lịch này'), findsNothing);
    expect(find.text('Lịch trình gọn'), findsNothing);
  });

  testWidgets('mở từ "Dùng lịch này" mà chuyến không còn lịch hoặc là của mình thì không bật tấm dùng lịch', (tester) async {
    final copy = lookupAppLocalizations(const Locale('vi')).sharedTripCopy;
    await pumpTrip(tester, _NoDaysRepo(), navigator, 't1', openUse: true);
    expect(find.text('Chuyến này không còn lịch trình.'), findsOneWidget);
    expect(find.text(copy), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await pumpTrip(tester, newRepo(), navigator, 'mine', openUse: true);
    expect(find.byType(SharedTripScreen), findsOneWidget);
    expect(find.text(copy), findsNothing);
  });

  testWidgets('mở từ "Dùng lịch này", bấm quay lại lúc đang tải thì không bật tấm đè lên màn trước', (tester) async {
    final repo = _SlowTripRepo();
    await pumpTrip(tester, repo, navigator, 't1', openUse: true, settle: false);
    Navigator.of(tester.element(find.byType(SharedTripScreen))).pop();
    await tester.pump(const Duration(milliseconds: 20));
    repo.gate.complete();
    await tester.pumpAndSettle();

    expect(find.text(lookupAppLocalizations(const Locale('vi')).sharedTripCopy), findsNothing);
    expect(find.text('mở'), findsOneWidget);
  });

  testWidgets('người đăng, video, bản đồ, gửi đi qua lớp điều hướng', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 't1');

    await tester.tap(find.byIcon(AppIcons.shareNetwork));
    await tapVisible(tester, find.text('Minh Anh'));
    await tapVisible(tester, find.text('Video'));
    await tapVisible(tester, find.text('Bản đồ'));

    expect(navigator.calls, ['send:t1', 'person:u-minh-anh', 'video:t1', 'trip-map:t1']);
  });

  testWidgets('thích, lưu, theo dõi đổi ngay trên màn; dịch rồi xem lại bản gốc', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 't1');

    await tapVisible(tester, find.byIcon(AppIcons.heart));
    expect(find.byIcon(AppIcons.heartFill), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    await tapVisible(tester, find.byIcon(AppIcons.bookmarkSimple));
    expect(find.byIcon(AppIcons.bookmarkSimpleFill), findsOneWidget);
    await tapVisible(tester, find.text('Theo dõi'));
    expect(find.text('Đang theo dõi'), findsOneWidget);

    await tapVisible(tester, find.text('Dịch sang tiếng Việt'));
    expect(find.textContaining('Chuyến 3 ngày 2 đêm'), findsOneWidget);
    await tapVisible(tester, find.text('Xem bản gốc'));
    expect(find.textContaining('A 3 days 2 nights'), findsOneWidget);
  });

  testWidgets('thao tác lỗi thì trả lại như cũ và báo', (tester) async {
    await pumpTrip(tester, _LikeFailsRepo(), navigator, 't1');

    await tapVisible(tester, find.byIcon(AppIcons.heart));

    expect(find.byIcon(AppIcons.heartFill), findsNothing);
    expect(find.text('11'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('quay lại trước khi ẩn xong thì không đóng thêm màn trước, vẫn Hoàn tác được', (tester) async {
    final repo = _SlowHideRepo();
    await pumpTrip(tester, repo, navigator, 'mine');
    // Có một màn ở dưới để thấy được nếu bị đóng nhầm.
    tester.state<NavigatorState>(find.byType(Navigator)).push(
        MaterialPageRoute<void>(builder: (_) => const SharedTripScreen(sharedTripId: 't1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.dotsThree));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ẩn chuyến này'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.arrowLeft));
    await tester.pump();
    repo.gate.complete();
    await tester.pumpAndSettle();

    expect(find.text('Mở lịch trình'), findsOneWidget);
    expect(find.text('Đã ẩn chuyến này'), findsOneWidget);
    expect(find.text('Hoàn tác'), findsOneWidget);
  });

  testWidgets('đã rời hẳn màn mà ẩn mới xong thì vẫn báo và Hoàn tác được', (tester) async {
    final repo = _SlowHideRepo();
    await pumpTrip(tester, repo, navigator, 't1');
    await tester.tap(find.byIcon(AppIcons.dotsThree));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ẩn chuyến này'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.arrowLeft));
    await tester.pumpAndSettle();
    repo.gate.complete();
    await tester.pumpAndSettle();

    expect(find.text('Đã ẩn chuyến này'), findsOneWidget);
    expect(find.text('Hoàn tác'), findsOneWidget);
  });

  testWidgets('nhiều bình luận: chạm nút bình luận thì tiêu đề nằm dưới thanh trên', (tester) async {
    final repo = newRepo();
    for (var i = 0; i < 20; i++) {
      await repo.addComment('t1', content: 'Câu $i', idempotencyKey: 'k$i');
    }
    await pumpTrip(tester, repo, navigator, 't1');
    await tapVisible(tester, find.byIcon(AppIcons.chatCircle));

    final bar = tester.getBottomLeft(find.byKey(const Key('sharedTripBarTitle'))).dy;
    expect(tester.getTopLeft(find.text('Bình luận')).dy, inInclusiveRange(bar, 844 / 2));
  });

  testWidgets('snackbar ẩn chuyến tự đóng', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 't1');
    await tester.tap(find.byIcon(AppIcons.dotsThree));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ẩn chuyến này'));
    await tester.pumpAndSettle();
    expect(find.text('Đã ẩn chuyến này'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Đã ẩn chuyến này'), findsNothing);
  });

  testWidgets('ẩn chuyến thì quay lại màn trước, Hoàn tác bỏ ẩn', (tester) async {
    final repo = newRepo();
    await pumpTrip(tester, repo, navigator, 't1');

    await tester.tap(find.byIcon(AppIcons.dotsThree));
    await tester.pumpAndSettle();
    expect(find.text('Ẩn bài của Minh Anh'), findsOneWidget);
    await tester.tap(find.text('Ẩn chuyến này'));
    await tester.pumpAndSettle();

    expect(find.byType(SharedTripScreen), findsNothing);
    expect(find.text('Đã ẩn chuyến này'), findsOneWidget);
    Future<bool> inFeed() async => (await repo.fetchFeed(FeedTab.forYou) as Ok<CommunityPage<FeedPost>>)
        .value
        .items
        .any((p) => p.id == 't1');
    expect(await inFeed(), isFalse);

    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(await inFeed(), isTrue);
  });

  testWidgets('AC-T093-6: báo cáo chọn lý do rồi mới gửi', (tester) async {
    final repo = _ReportSpy();
    await pumpTrip(tester, repo, navigator, 't1');

    await tester.tap(find.byIcon(AppIcons.dotsThree));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Báo cáo'));
    await tester.pumpAndSettle();
    expect(find.text('Báo cáo bài này?'), findsOneWidget);
    await tester.tap(find.text('Thông tin sai về địa điểm'));
    await tester.pumpAndSettle();
    expect(repo.reports, [(ReportTarget.post, 't1', ReportReason.wrongPlaceInfo)]);

    expect(find.text('Đã gửi báo cáo'), findsOneWidget);
  });

  testWidgets('AC-T093-7, TC-T093-9: chi phí thiếu thì ghi "Ước tính chưa đủ"', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 's5');
    expect(find.text('Ước tính 2.850.000 đ'), findsOneWidget);
    expect(find.text('Ước tính chưa đủ'), findsOneWidget);
  });

  testWidgets('TC-T093-9: chi phí đủ thì không có nhãn thiếu', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 't1');
    expect(find.text('Ước tính chưa đủ'), findsNothing);
  });

  testWidgets('tên chuyến chỉ lên thanh trên sau khi cuộn qua ảnh', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 't1');
    expect(find.byKey(const Key('sharedTripBarTitle')), findsNothing);

    await tester.drag(find.byKey(const Key('sharedTripScroll')), const Offset(0, -600));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sharedTripBarTitle')), findsOneWidget);
  });

  testWidgets('TC-T093-8: rộng 360, chữ 130% không tràn ở cả hai kiểu xem', (tester) async {
    for (final id in ['t1', 'mine']) {
      await pumpTrip(tester, newRepo(), navigator, id, size: const Size(360, 800), textScale: 1.3);
      final scroll = find.byKey(const Key('sharedTripScroll'));
      for (var i = 0; i < 8; i++) {
        await tester.drag(scroll, const Offset(0, -700));
        await tester.pumpAndSettle();
      }
      await tapVisible(tester, find.text('Lịch trình gọn'));
      expect(tester.takeException(), isNull, reason: id);
      await tester.pumpWidget(const SizedBox());
    }
  });
}

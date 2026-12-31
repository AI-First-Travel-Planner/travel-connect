// TASK-186 · TC-T186-6 → 18, 20, 22, 24 → 28: khối "Đánh giá" trên RD-06, màn "Đánh giá", ba chấm và báo cáo.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/saved/state/saved_controller.dart';
import 'package:travel_connect/features/place/domain/place_review.dart';
import 'package:travel_connect/features/place/presentation/place_detail_screen.dart';
import 'package:travel_connect/features/place/presentation/place_reviews_screen.dart';
import 'package:travel_connect/features/place/presentation/rate_place_screen.dart';
import 'package:travel_connect/features/place/state/place_detail_controller.dart';
import 'package:travel_connect/features/place/state/place_review_controller.dart';
import 'package:travel_connect/features/place/state/place_review_list_controller.dart';
import 'package:travel_connect/features/place/state/place_shared_trips_controller.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_place_repository.dart';
import '../../../support/fake_place_review_repository.dart';
import '../../../support/fake_place_shared_trip_repository.dart';
import '../../../support/fake_saved_repository.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));
final _now = DateTime.utc(2026, 12, 30, 4);

const _title = 'Đánh giá';
const _mineTitle = 'Đánh giá của bạn';
const _none = 'Chưa có đánh giá nào.';
const _sent = 'Đã gửi báo cáo';
String _more(int n) => 'Xem thêm đánh giá ($n)';

final _thuHa = reviewEntry('thu-ha', accountId: 'thu-ha', name: 'Thu Hà', stars: 5, content: 'Đi sớm thì vắng');
final _quocHuy = reviewEntry('quoc-huy', accountId: 'quoc-huy', name: 'Quốc Huy', content: 'Bãi rộng');
final _mineEntry = reviewEntry('hoai-an', accountId: 'me', name: 'Hoài An', isMine: true, content: 'Cảnh đẹp');

/// Ghi lại báo cáo và lần chặn.
class _Community extends MockCommunityRepository {
  _Community({super.latency = Duration.zero});

  final reports = <(ReportTarget, String, ReportReason)>[];

  @override
  Future<Result<void>> report({
    required ReportTarget target,
    required String targetId,
    required ReportReason reason,
    required String idempotencyKey,
  }) async {
    reports.add((target, targetId, reason));
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (failWith case final failure?) return Err(failure);
    return const Ok(null);
  }
}

class _Env {
  _Env(this.reviews, this.community, this.navigator);
  final FakePlaceReviewRepository reviews;
  final _Community community;
  final FakeCommunityNavigator navigator;
}

Future<_Env> _pump(
  WidgetTester tester,
  FakePlaceReviewRepository reviews, {
  _Community? community,
  FakePlaceRepository? places,
  double scale = 1,
  bool boldText = false,
  Size size = const Size(400, 2400),
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  final env = _Env(reviews, community ?? _Community(), FakeCommunityNavigator());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        placeRepositoryProvider.overrideWithValue(places ?? FakePlaceRepository()),
        placeReviewRepositoryProvider.overrideWithValue(reviews),
        placeSharedTripRepositoryProvider.overrideWithValue(FakePlaceSharedTripRepository()),
        placeUtcNowProvider.overrideWithValue(() => _now),
        savedRepositoryProvider.overrideWithValue(FakeSavedRepository()),
        ...communityOverrides(env.community, env.navigator),
      ],
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), boldText: boldText),
          child: child!,
        ),
        home: const PlaceDetailScreen(placeId: 'p1', initialName: 'Chùa Cầu'),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return env;
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(PlaceDetailScreen, skipOffstage: false)));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _options(String name) => find.bySemanticsLabel('Tuỳ chọn cho đánh giá của $name');
Finder get _screen => find.byType(PlaceReviewsScreen);
Finder get _scrollable => find.descendant(of: _screen, matching: find.byType(Scrollable)).first;
Finder get _spinner => find.descendant(of: _screen, matching: find.byType(CircularProgressIndicator));

/// Mười tám đánh giá, trong đó có của mình; điểm chung 4.3.
FakePlaceReviewRepository _eighteen() =>
    FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview(createdAt: _now))
      ..entries = [_thuHa, _quocHuy, _mineEntry, ...reviewEntries(15)];

FakePlaceReviewRepository _twentyFive() =>
    FakePlaceReviewRepository(count: 25, averageStars: 4.3)..entries = reviewEntries(25);

void _expectNoBlock() {
  expect(find.text(_title), findsNothing);
  expect(find.textContaining('Xem thêm đánh giá'), findsNothing);
  expect(find.text('Chùa Cầu'), findsOneWidget);
  expect(find.text(_vi.placeDetailOpeningHours), findsOneWidget);
}

void main() {
  group('khối trên trang', () {
    testWidgets('TC-T186-6 · AC-T186-1 · đánh giá của người khác, không lặp lại của mình', (tester) async {
      await _pump(
        tester,
        FakePlaceReviewRepository(count: 3, averageStars: 4.3, mine: placeReview(createdAt: _now))
          ..entries = [_thuHa, _quocHuy, _mineEntry],
      );

      expect(find.text(_title), findsOneWidget);
      expect(find.text('Thu Hà'), findsOneWidget);
      expect(find.text('Đi sớm thì vắng'), findsOneWidget);
      expect(find.bySemanticsLabel('5 sao'), findsOneWidget);
      expect(find.text('Quốc Huy'), findsOneWidget);
      expect(find.text('Hoài An'), findsOneWidget, reason: 'chỉ ở "Đánh giá của bạn"');
      expect(find.textContaining('Xem thêm đánh giá'), findsNothing);
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top(_mineTitle), lessThan(top(_title)));
    });

    testWidgets('TC-T186-7 · AC-T186-2 · ba cái đầu và nút xem thêm theo total', (tester) async {
      final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3)
        ..onReviews = (_, _) async => Ok(CommunityPage(items: reviewEntries(6), total: 18));
      await _pump(tester, repo);

      expect(find.text('Người 0'), findsOneWidget);
      expect(find.text('Người 2'), findsOneWidget);
      expect(find.text('Người 3'), findsNothing);
      final button = find.widgetWithText(OutlinedButton, _more(18));
      expect(button, findsOneWidget);
      expect(find.descendant(of: button, matching: find.byIcon(AppIcons.caretRight)), findsOneWidget);
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    });

    testWidgets('đúng ba người khác: hiện hết, không có nút xem thêm', (tester) async {
      await _pump(tester, FakePlaceReviewRepository(count: 3, averageStars: 4)..entries = reviewEntries(3));
      expect(find.text('Người 2'), findsOneWidget);
      expect(find.textContaining('Xem thêm đánh giá'), findsNothing);
    });

    testWidgets('TC-T186-8 · thời gian viết', (tester) async {
      await _pump(
        tester,
        FakePlaceReviewRepository(count: 1, averageStars: 5)
          ..entries = [reviewEntry('r1', name: 'Thu Hà', createdAt: DateTime.utc(2026, 12, 28, 3))],
      );
      expect(find.text('2 ngày trước'), findsOneWidget);
    });

    testWidgets('TC-T186-9 · AC-T186-3 · danh sách rỗng: ẩn khối', (tester) async {
      await _pump(tester, FakePlaceReviewRepository());
      _expectNoBlock();
    });

    testWidgets('TC-T186-9 · chỉ có đánh giá của mình: ẩn khối', (tester) async {
      await _pump(
        tester,
        FakePlaceReviewRepository(count: 1, averageStars: 4, mine: placeReview(createdAt: _now))..entries = [_mineEntry],
      );
      _expectNoBlock();
    });

    testWidgets('TC-T186-9 · đọc lỗi: ẩn khối', (tester) async {
      await _pump(tester, FakePlaceReviewRepository()..onReviews = (_, _) async => const Err(NetworkFailure()));
      _expectNoBlock();
    });

    testWidgets('TC-T186-9 · đang tải: ẩn khối', (tester) async {
      final pending = Completer<Result<CommunityPage<PlaceReviewEntry>>>();
      await _pump(tester, FakePlaceReviewRepository()..onReviews = (_, _) => pending.future);
      _expectNoBlock();
    });

    testWidgets('AC-T186-3 · đang hiện mà đọc lại lỗi: ẩn khối, trang vẫn mở', (tester) async {
      final env = await _pump(tester, _twentyFive());
      expect(find.text(_title), findsOneWidget);
      env.reviews.onReviews = (_, _) async => const Err(NetworkFailure());
      await _container(tester).read(communityInteractionsProvider.notifier).setBlocked('u24', true);
      await tester.pumpAndSettle();
      _expectNoBlock();
    });

    testWidgets('NFR-11 · trình đọc màn hình: tiêu đề, thời gian, lời của từng người đứng riêng, sau tên người đó', (
      tester,
    ) async {
      await _pump(tester, FakePlaceReviewRepository(count: 2, averageStars: 4.5)..entries = [_thuHa, _quocHuy]);
      final spoken = tester.semantics.simulatedAccessibilityTraversal().map((node) => node.label).toList();
      final start = spoken.indexOf(_title);
      expect(start, isNonNegative, reason: 'tiêu đề là một nút riêng');
      expect(spoken.skip(start).take(11), [
        _title,
        'Thu Hà',
        'Tuỳ chọn cho đánh giá của Thu Hà',
        '5 sao',
        '1 tuần trước',
        'Đi sớm thì vắng',
        'Quốc Huy',
        'Tuỳ chọn cho đánh giá của Quốc Huy',
        '4 sao',
        '1 tuần trước',
        'Bãi rộng',
      ]);
    });

    testWidgets('TC-T186-11 · AC-T186-8 · lời dài cắt ba dòng, "Xem thêm" hiện hết tại chỗ', (tester) async {
      final long = 'Bãi rộng, cát mịn. Buổi chiều đông, tìm chỗ gửi xe hơi lâu. ' * 6;
      await _pump(
        tester,
        FakePlaceReviewRepository(count: 2, averageStars: 4)
          ..entries = [reviewEntry('r1', name: 'Quốc Huy', content: long), _thuHa],
      );
      final before = tester.getSize(find.text(long)).height;
      expect(find.text('Xem thêm'), findsOneWidget, reason: 'lời ngắn không có nút');
      expect(tester.getSize(find.ancestor(of: find.text('Xem thêm'), matching: find.byType(InkWell)).first).height,
          greaterThanOrEqualTo(48));

      await _tap(tester, find.text('Xem thêm'));
      expect(tester.getSize(find.text(long)).height, greaterThan(before));
      expect(find.text('Xem thêm'), findsNothing);
    });

    testWidgets('TC-T186-26 · AC-T186-10 · chi tiết nơi lỗi, Thử lại đọc lại cả danh sách', (tester) async {
      final places = FakePlaceRepository()..detailFailure = const OfflineFailure();
      final env = await _pump(
        tester,
        FakePlaceReviewRepository(count: 1, averageStars: 5)..entries = [_thuHa],
        places: places,
      );
      places.detailFailure = null;
      await _tap(tester, find.text(_vi.stateRetry));

      expect(env.reviews.reviewOffsets, [0, 0]);
      expect(find.text(_title), findsOneWidget);
    });
  });

  group('màn "Đánh giá"', () {
    testWidgets('TC-T186-10 · AC-T186-2 · tổng điểm, của mình một lần, không gọi lại trang đầu', (tester) async {
      final env = await _pump(tester, _eighteen());
      await _tap(tester, find.text(_more(18)));

      expect(_screen, findsOneWidget);
      expect(find.text(_title), findsOneWidget);
      expect(find.text('Chùa Cầu'), findsOneWidget);
      expect(find.text('4.3'), findsOneWidget);
      expect(find.text('18 đánh giá'), findsOneWidget);
      expect(find.text('Tổng quan đánh giá'), findsNothing);
      expect(find.text(_mineTitle), findsOneWidget);
      expect(find.text('Hoài An'), findsOneWidget);
      expect(_options('Hoài An'), findsNothing);
      expect(_options('Thu Hà'), findsOneWidget);
      expect(env.reviews.reviewOffsets, [0]);
    });

    testWidgets('TC-T186-12 · AC-T186-4 · trang 2 mất mạng: giữ dòng, cuộn không gọi lại, Thử lại mới gọi', (
      tester,
    ) async {
      final env = await _pump(tester, _twentyFive(), size: const Size(400, 800));
      await tester.dragUntilVisible(find.text(_more(25)), find.byType(ListView).first, const Offset(0, -200));
      await tester.pumpAndSettle();
      await _tap(tester, find.text(_more(25)));
      expect(env.reviews.reviewOffsets, [0], reason: 'chưa cuộn thì chưa tải');
      env.reviews.onReviews = (_, _) async => const Err(OfflineFailure());
      for (final dy in [-4000.0, -4000.0, 600.0, -4000.0]) {
        await tester.drag(_scrollable, Offset(0, dy));
        await tester.pumpAndSettle();
      }
      expect(env.reviews.reviewOffsets, [0, 20]);
      expect(find.text('Người 19'), findsOneWidget);
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);

      env.reviews.onReviews = null;
      await tester.ensureVisible(find.text(_vi.stateRetry));
      await tester.pumpAndSettle();
      await _tap(tester, find.text(_vi.stateRetry));
      expect(env.reviews.reviewOffsets, [0, 20, 20]);
      expect(_container(tester).read(placeReviewListProvider('p1')).list?.items, hasLength(25));
    });

    testWidgets('TC-T186-22 · danh sách không lấp đầy màn: tự tải trang sau đúng một lần', (tester) async {
      final env = await _pump(
        tester,
        FakePlaceReviewRepository(count: 25, averageStars: 4.3)..entries = reviewEntries(25, content: null),
      );
      await _tap(tester, find.text(_more(25)));

      expect(env.reviews.reviewOffsets, [0, 20]);
      expect(_container(tester).read(placeReviewListProvider('p1')).list?.items, hasLength(25));
    });

    testWidgets('AC-T186-4 · màn khác che lúc đang tải trang sau: không tải nối đuôi, quay lại vẫn tải tiếp được', (
      tester,
    ) async {
      final repo = FakePlaceReviewRepository(count: 100, averageStars: 4.3)..entries = reviewEntries(100);
      final env = await _pump(tester, repo, size: const Size(400, 900));
      await tester.dragUntilVisible(find.text(_more(100)), find.byType(ListView).first, const Offset(0, -200));
      await tester.pumpAndSettle();
      await _tap(tester, find.text(_more(100)));
      final second = Completer<void>();
      env.reviews.onReviews = (offset, _) async {
        if (offset == 20) await second.future;
        return Ok(env.reviews.page(offset));
      };
      await tester.drag(_scrollable, const Offset(0, -4000));
      await tester.pump();
      expect(env.reviews.reviewOffsets, [0, 20]);

      final navigator = Navigator.of(tester.element(_screen));
      unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('RD-08')))));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(_screen, findsNothing);
      second.complete();
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(env.reviews.reviewOffsets, [0, 20], reason: 'không ai xem danh sách thì không tải thêm');

      navigator.pop();
      await tester.pumpAndSettle();
      await tester.drag(_scrollable, const Offset(0, -4000));
      await tester.pumpAndSettle();
      expect(env.reviews.reviewOffsets.take(3), [0, 20, 40]);
    });

    testWidgets('trang sau toàn đánh giá trùng, trả lời ngay: vẫn tải tiếp', (tester) async {
      final env = await _pump(
        tester,
        FakePlaceReviewRepository(count: 41, averageStars: 4.3)
          ..onReviews = (offset, _) async => Ok(CommunityPage(
            items: offset == 40 ? [reviewEntry('cuoi', name: 'Cuối')] : reviewEntries(20, content: null),
            total: 41,
          )),
        size: const Size(400, 3000),
      );
      await _tap(tester, find.text(_more(41)));
      expect(env.reviews.reviewOffsets, [0, 20, 40]);
    });

    testWidgets('TC-T186-20 · AC-T186-9 · sửa từ màn này: giữ điểm và của mình, vòng xoay ở danh sách', (tester) async {
      final repo = FakePlaceReviewRepository(count: 25, averageStars: 4.3, mine: placeReview(createdAt: _now))
        ..entries = [_mineEntry, ...reviewEntries(24)]
        ..createdAt = _now;
      final env = await _pump(tester, repo, size: const Size(400, 900));
      await tester.dragUntilVisible(find.text(_more(25)), find.byType(ListView).first, const Offset(0, -200));
      await tester.pumpAndSettle();
      await _tap(tester, find.text(_more(25)));
      await _tap(tester, find.byIcon(AppIcons.notePencil));
      expect(find.byType(RatePlaceScreen), findsOneWidget);
      final next = Completer<Result<CommunityPage<PlaceReviewEntry>>>();
      env.reviews.onReviews = (_, _) => next.future;
      env.reviews.reviewOffsets.clear();

      await _tap(tester, find.bySemanticsLabel('5 sao').hitTestable());
      await tester.tap(find.text('Lưu'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(_screen, findsOneWidget);
      expect(find.text(_mineTitle), findsOneWidget);
      expect(find.bySemanticsLabel('5 sao'), findsOneWidget);
      expect(find.text('4.3'), findsOneWidget);
      expect(_spinner, findsOneWidget);
      expect(env.reviews.reviewOffsets, [0]);

      next.complete(Ok(CommunityPage(items: [_mineEntry, ...reviewEntries(3)], total: 4)));
      await tester.pumpAndSettle();
      expect(_spinner, findsNothing);
      expect(find.text('Người 0'), findsOneWidget);
    });

    testWidgets('TC-T186-24 · đọc lại lỗi mạng: tổng điểm còn, Thử lại rồi hiện lại', (tester) async {
      final env = await _pump(tester, _eighteen());
      await _tap(tester, find.text(_more(18)));
      env.reviews.onReviews = (_, _) async => const Err(OfflineFailure());
      await _container(tester).read(communityInteractionsProvider.notifier).setBlocked('quoc-huy', true);
      await tester.pumpAndSettle();
      expect(find.text('4.3'), findsOneWidget);
      expect(find.text(_mineTitle), findsOneWidget);
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.text('Thu Hà'), findsNothing);

      env.reviews.onReviews = null;
      final summaries = env.reviews.summaryCalls;
      await _tap(tester, find.text(_vi.stateRetry));
      expect(find.text('Thu Hà'), findsOneWidget);
      expect(env.reviews.summaryCalls, summaries, reason: 'điểm chung không thiếu nên không đọc lại');
    });

    testWidgets('TC-T186-24 · đọc lại về rỗng, mình cũng chưa chấm: "Chưa có đánh giá nào."', (tester) async {
      final env = await _pump(tester, _twentyFive());
      await _tap(tester, find.text(_more(25)));
      env.reviews
        ..entries = const []
        ..summary = const PlaceReviewSummary(count: 0, averageStars: null);
      await _container(tester).read(communityInteractionsProvider.notifier).setBlocked('u0', true);
      await tester.pumpAndSettle();
      expect(find.text(_none), findsOneWidget);
    });

    testWidgets('đọc lại không còn ai khác, còn của mình: chỉ tổng điểm và "Đánh giá của bạn"', (tester) async {
      final env = await _pump(tester, _eighteen());
      await _tap(tester, find.text(_more(18)));
      env.reviews
        ..entries = [_mineEntry]
        ..summary = PlaceReviewSummary(count: 1, averageStars: 4, myReview: placeReview(createdAt: _now));
      await _container(tester).read(communityInteractionsProvider.notifier).setBlocked('quoc-huy', true);
      await tester.pumpAndSettle();
      expect(find.text(_mineTitle), findsOneWidget);
      expect(find.text('4.0'), findsOneWidget);
      expect(find.text(_none), findsNothing);
    });

    testWidgets('TC-T186-25 · điểm chung lỗi từ đầu: của mình nằm trong danh sách, không có ba chấm', (tester) async {
      final repo = FakePlaceReviewRepository()
        ..entries = [_thuHa, _mineEntry, ...reviewEntries(4)]
        ..onSummary = (_) async => const Err(NetworkFailure());
      await _pump(tester, repo);
      await _tap(tester, find.text(_more(6)));

      expect(find.text(_mineTitle), findsNothing);
      expect(find.text('Hoài An'), findsOneWidget);
      expect(_options('Hoài An'), findsNothing);
      expect(_options('Thu Hà'), findsOneWidget);
    });

    testWidgets('TC-T186-25 · điểm chung lỗi khi đọc lại: còn "Đánh giá của bạn", không có tổng điểm', (tester) async {
      final env = await _pump(tester, _eighteen());
      await _tap(tester, find.text(_more(18)));
      env.reviews.onSummary = (_) async => const Err(NetworkFailure());
      await _container(tester).read(placeReviewActionsProvider).submit('p1', stars: 5);
      await tester.pumpAndSettle();

      expect(find.text(_mineTitle), findsOneWidget);
      expect(find.text('4.3'), findsNothing);
      expect(find.text('Hoài An'), findsOneWidget);
    });

    testWidgets('§4 · đọc trang đầu lỗi, điểm chung đang thiếu: Thử lại đọc cả hai', (tester) async {
      final env = await _pump(tester, _eighteen());
      await _tap(tester, find.text(_more(18)));
      env.reviews
        ..onSummary = ((_) async => const Err(NetworkFailure()))
        ..onReviews = ((_, _) async => const Err(NetworkFailure()));
      await _container(tester).read(placeReviewActionsProvider).submit('p1', stars: 5);
      await tester.pumpAndSettle();
      env.reviews
        ..onSummary = null
        ..onReviews = null;
      await _tap(tester, find.text(_vi.stateRetry));
      expect(find.text('4.3'), findsOneWidget);
      expect(find.text('Thu Hà'), findsOneWidget);
    });

    for (final (label, failure) in [
      ('lỗi máy chủ có mã tham chiếu', const ServerFailure(correlationId: '0191f0a2-7c1d-7b3e-9a41-012345678901')),
      ('mất mạng', const OfflineFailure()),
    ]) {
      testWidgets('§4 · đọc lại $label, chữ 130%, rộng 320: "Thử lại" không bị khuất', (tester) async {
        final env = await _pump(tester, _eighteen(), scale: 1.3, size: const Size(320, 3200));
        await _tap(tester, find.text(_more(18)));
        env.reviews.onReviews = (_, _) async => Err(failure);
        await _container(tester).read(communityInteractionsProvider.notifier).setBlocked('quoc-huy', true);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final retry = find.text(_vi.stateRetry);
        final frame = find.ancestor(of: retry, matching: find.byType(SingleChildScrollView)).first;
        expect(tester.getRect(retry).bottom, lessThanOrEqualTo(tester.getRect(frame).bottom));
        env.reviews.onReviews = null;
        await _tap(tester, retry);
        expect(find.text('Thu Hà'), findsOneWidget);
      });
    }

    testWidgets('"Xem thêm" đã mở thì vẫn mở khi cuộn qua lại', (tester) async {
      final long = 'Bãi rộng, cát mịn. Buổi chiều đông, tìm chỗ gửi xe hơi lâu. ' * 6;
      final repo = FakePlaceReviewRepository(count: 20, averageStars: 4)
        ..entries = [reviewEntry('dai', name: 'Dài', content: long), ...reviewEntries(19)];
      await _pump(tester, repo, size: const Size(400, 900));
      await tester.dragUntilVisible(find.text(_more(20)), find.byType(ListView).first, const Offset(0, -200));
      await tester.pumpAndSettle();
      await _tap(tester, find.text(_more(20)));
      await _tap(tester, find.text('Xem thêm'));
      await tester.drag(_scrollable, const Offset(0, -4000));
      await tester.pumpAndSettle();
      expect(find.text(long), findsNothing);
      await tester.drag(_scrollable, const Offset(0, 4000));
      await tester.pumpAndSettle();
      expect(find.text(long), findsOneWidget);
      expect(find.text('Xem thêm'), findsNothing);
    });

    testWidgets('TC-T186-27 · đọc lại thấy nơi không còn: câu của máy chủ và Thử lại', (tester) async {
      final env = await _pump(tester, _eighteen());
      await _tap(tester, find.text(_more(18)));
      env.reviews.onReviews = (_, _) async =>
          const Err(ApiFailure(code: 'COMMUNITY_PLACE_NOT_FOUND', messageVi: 'Không tìm thấy địa điểm.'));
      await _container(tester).read(communityInteractionsProvider.notifier).setBlocked('quoc-huy', true);
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy địa điểm.'), findsOneWidget);
      expect(find.text(_vi.stateRetry), findsOneWidget);
    });
  });

  group('người viết, báo cáo, chặn', () {
    testWidgets('TC-T186-13 · chạm tên mở trang người viết; của mình mở Trang cá nhân', (tester) async {
      final env = await _pump(tester, _eighteen());
      await _tap(tester, find.text('Quốc Huy'));
      await _tap(tester, find.text('Hoài An'));
      expect(env.navigator.calls, ['person:quoc-huy', 'me']);

      await _tap(tester, find.text(_more(18)));
      await _tap(tester, find.text('Hoài An'));
      expect(env.navigator.calls.last, 'me');
    });

    testWidgets('ba chấm: xem trang người viết', (tester) async {
      final env = await _pump(tester, _eighteen());
      await _tap(tester, _options('Quốc Huy'));
      expect(find.text('Đánh giá của Quốc Huy'), findsOneWidget);
      await _tap(tester, find.text('Xem trang của Quốc Huy'));
      expect(env.navigator.calls, ['person:quoc-huy']);
    });

    testWidgets('TC-T186-14 · AC-T186-5 · báo cáo người viết', (tester) async {
      final env = await _pump(tester, _eighteen());
      await _tap(tester, _options('Quốc Huy'));
      await _tap(tester, find.text('Báo cáo Quốc Huy'));
      await _tap(tester, find.text('Quảng cáo, làm phiền'));

      expect(env.community.reports, [(ReportTarget.account, 'quoc-huy', ReportReason.spam)]);
      expect(find.text(_sent), findsOneWidget);
      expect(find.text('Quốc Huy'), findsOneWidget);
    });

    testWidgets('TC-T186-15 · báo cáo mất mạng: báo lỗi', (tester) async {
      await _pump(tester, _eighteen(), community: _Community()..failWith = const OfflineFailure());
      await _tap(tester, _options('Quốc Huy'));
      await _tap(tester, find.text('Báo cáo Quốc Huy'));
      await _tap(tester, find.text('Quảng cáo, làm phiền'));
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.text(_sent), findsNothing);
    });

    for (final offline in [false, true]) {
      testWidgets('FR-T186-5 · rời màn "Đánh giá" trước khi báo cáo ${offline ? 'lỗi: vẫn báo' : 'xong: không báo'}', (
        tester,
      ) async {
        final community = _Community(latency: const Duration(seconds: 2));
        if (offline) community.failWith = const OfflineFailure();
        await _pump(tester, _eighteen(), community: community);
        await _tap(tester, find.text(_more(18)));
        await _tap(tester, _options('Quốc Huy'));
        await _tap(tester, find.text('Báo cáo Quốc Huy'));
        await _tap(tester, find.text('Quảng cáo, làm phiền'));
        await _tap(tester, find.byIcon(Icons.arrow_back));
        expect(_screen, findsNothing);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        expect(find.text(_sent), findsNothing);
        expect(find.text(_vi.stateOfflineMessage), offline ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('TC-T186-16 · AC-T186-6 · gửi, xoá, Hoàn tác: mỗi việc đọc lại một lần, khối vẫn còn', (tester) async {
      final env = await _pump(tester, _eighteen());
      final actions = _container(tester).read(placeReviewActionsProvider);
      env.reviews.reviewOffsets.clear();
      Future<void> check(Future<ReviewResult> Function() run) async {
        final gate = Completer<void>();
        env.reviews.onReviews = (_, _) async {
          await gate.future;
          return Ok(env.reviews.page(0));
        };
        final before = env.reviews.reviewOffsets.length;
        await run();
        await tester.pump();
        expect(env.reviews.reviewOffsets.length, before + 1);
        expect(env.reviews.reviewOffsets.last, 0);
        expect(find.text(_title), findsOneWidget);
        expect(find.text('Thu Hà'), findsOneWidget);
        gate.complete();
        await tester.pumpAndSettle();
      }

      await check(() => actions.submit('p1', stars: 5));
      late final ReviewDone removed;
      await check(() async => removed = await actions.remove('p1', placeReview()) as ReviewDone);
      await check(() => removed.undo!());
    });

    testWidgets('TC-T186-17 · AC-T186-7 · chặn: dòng mất ngay, máy chủ nhận xong mới đọc lại, mỗi thứ một lần', (
      tester,
    ) async {
      final env = await _pump(tester, _eighteen(), community: _Community(latency: const Duration(seconds: 1)));
      final summaries = env.reviews.summaryCalls;
      env.reviews
        ..entries = [_thuHa, _mineEntry]
        ..summary = PlaceReviewSummary(count: 2, averageStars: 4.5, myReview: placeReview(createdAt: _now));

      final blocking = _container(tester).read(communityInteractionsProvider.notifier).setBlocked('quoc-huy', true);
      await tester.pump();
      expect(find.text('Quốc Huy'), findsNothing);
      expect(env.reviews.reviewOffsets, [0]);
      expect(env.reviews.summaryCalls, summaries);

      await tester.pump(const Duration(seconds: 1));
      await blocking;
      await tester.pumpAndSettle();
      expect(env.reviews.reviewOffsets, [0, 0]);
      expect(env.reviews.summaryCalls, summaries + 1);
      expect(find.text('4.5 (2)'), findsOneWidget);
      expect(find.text(_mineTitle), findsOneWidget);
    });

    for (final offline in [false, true]) {
      testWidgets('AC-T186-7 · đang mở màn "Đánh giá": chặn thì dòng mất ngay${offline ? ', lỗi thì hiện lại' : ''}', (
        tester,
      ) async {
        final community = _Community(latency: const Duration(seconds: 1));
        if (offline) community.failWith = const NetworkFailure();
        final env = await _pump(tester, _eighteen(), community: community);
        await _tap(tester, find.text(_more(18)));
        final blocking = _container(tester).read(communityInteractionsProvider.notifier).setBlocked('quoc-huy', true);
        await tester.pump();
        expect(find.text('Quốc Huy'), findsNothing);
        expect(find.text('Thu Hà'), findsOneWidget);
        expect(env.reviews.reviewOffsets, [0], reason: 'máy chủ chưa nhận thì chưa đọc lại');

        await tester.pump(const Duration(seconds: 1));
        await blocking;
        await tester.pumpAndSettle();
        expect(find.text('Quốc Huy'), offline ? findsOneWidget : findsNothing);
        expect(env.reviews.reviewOffsets, offline ? [0] : [0, 0]);
      });
    }

    testWidgets('chặn ở trang người viết đang che RD-06, quay lại thì đã đọc lại', (tester) async {
      final env = await _pump(tester, _eighteen());
      final navigator = Navigator.of(tester.element(find.byType(PlaceDetailScreen)));
      final container = _container(tester);
      unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('RD-08')))));
      await tester.pumpAndSettle();
      env.reviews.entries = [_thuHa, _mineEntry];
      await container.read(communityInteractionsProvider.notifier).setBlocked('quoc-huy', true);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(env.reviews.reviewOffsets, [0, 0]);
      expect(find.text('Quốc Huy'), findsNothing);
    });

    testWidgets('danh sách đọc lại, dòng đã mất lúc tấm lý do còn mở: vẫn gửi và báo', (tester) async {
      final env = await _pump(tester, _eighteen());
      await _tap(tester, _options('Quốc Huy'));
      await _tap(tester, find.text('Báo cáo Quốc Huy'));
      env.reviews.entries = [_thuHa, _mineEntry];
      await _container(tester).read(placeReviewActionsProvider).submit('p1', stars: 5);
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Quảng cáo, làm phiền'));
      expect(env.community.reports, [(ReportTarget.account, 'quoc-huy', ReportReason.spam)]);
      expect(find.text(_sent), findsOneWidget);
    });

    testWidgets('TC-T186-28 · chặn mà máy chủ báo lỗi: dòng hiện lại, không đọc lại', (tester) async {
      final community = _Community(latency: const Duration(seconds: 1))..failWith = const NetworkFailure();
      final env = await _pump(tester, _eighteen(), community: community);
      final blocking = _container(tester).read(communityInteractionsProvider.notifier).setBlocked('quoc-huy', true);
      await tester.pump();
      expect(find.text('Quốc Huy'), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      await blocking;
      await tester.pumpAndSettle();
      expect(find.text('Quốc Huy'), findsOneWidget);
      expect(env.reviews.reviewOffsets, [0]);
    });
  });

  for (final width in [320.0, 360.0]) {
    testWidgets('TC-T186-18 · chữ 130%, rộng $width: không tràn, ba chấm rộng ít nhất 48dp', (tester) async {
      final long = 'Bãi rộng, cát mịn, nước trong. ' * 12;
      final repo = FakePlaceReviewRepository(count: 12850, averageStars: 4.3, mine: placeReview(createdAt: _now))
        ..entries = [
          reviewEntry('dai', name: 'Nguyễn Hoàng Minh Anh Phương Thảo', content: long),
          ...reviewEntries(5),
          _mineEntry,
        ];
      await _pump(tester, repo, scale: 1.3, size: Size(width, 3200));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_options('Người 0')).width, greaterThanOrEqualTo(48));
      expect(tester.getSize(_options('Người 0')).height, greaterThanOrEqualTo(48));

      await _tap(tester, find.text(_more(7)));
      expect(tester.takeException(), isNull);
      await _tap(tester, _options('Người 0'));
      expect(tester.takeException(), isNull);
    });
  }

  // Để cuối file vì phông nạp vào dùng chung cho mọi ca sau đó.
  testWidgets('AC-T186-8 · máy bật chữ đậm: lời nào bị cắt cũng có "Xem thêm"', (tester) async {
    await tester.runAsync(() async {
      final loader = FontLoader('Roboto')
        ..addFont(rootBundle.load('assets/fonts/be_vietnam_pro/BeVietnamPro-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/be_vietnam_pro/BeVietnamPro-Bold.ttf'));
      await loader.load();
    });
    // Lời dài dần quanh ngưỡng ba dòng, để có cái chỉ tràn khi chữ đậm.
    final text = 'Bãi rộng cát mịn nước trong ' * 12;
    final contents = [for (var i = 0; i < 20; i++) text.substring(0, 110 + i * 4)];
    final repo = FakePlaceReviewRepository(count: 20, averageStars: 4)
      ..entries = [for (final (i, content) in contents.indexed) reviewEntry('r$i', name: 'Người $i', content: content)];
    await _pump(tester, repo, boldText: true, size: const Size(400, 6000));
    await _tap(tester, find.text(_more(20)));

    final cut = contents.where((content) {
      final paragraph = find.descendant(of: find.text(content), matching: find.byType(RichText));
      return tester.renderObject<RenderParagraph>(paragraph).didExceedMaxLines;
    }).length;
    expect(cut, inExclusiveRange(0, 20), reason: 'phải có cả lời bị cắt lẫn lời vừa đủ');
    expect(find.text('Xem thêm'), findsNWidgets(cut));
  });
}

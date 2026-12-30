// TASK-184 · TC-T184-10 → TC-T184-24, 26 → 32, 34 → 37: chấm sao, viết, sửa, xoá đánh giá ở RD-06 và màn RD-06k.

import 'dart:async';
import 'dart:ui' show Tristate;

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
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/core/shared/saved/state/saved_controller.dart';
import 'package:travel_connect/features/place/domain/place_detail.dart';
import 'package:travel_connect/features/place/domain/place_review.dart';
import 'package:travel_connect/features/place/presentation/place_detail_screen.dart';
import 'package:travel_connect/features/place/presentation/rate_place_screen.dart';
import 'package:travel_connect/features/place/presentation/widgets/place_review_section.dart';
import 'package:travel_connect/features/place/state/place_detail_controller.dart';
import 'package:travel_connect/features/place/state/place_review_controller.dart';
import 'package:travel_connect/features/place/state/place_shared_trips_controller.dart';

import '../../../support/fake_community_navigator.dart';
import '../../../support/fake_place_repository.dart';
import '../../../support/fake_place_review_repository.dart';
import '../../../support/fake_place_shared_trip_repository.dart';
import '../../../support/fake_saved_repository.dart';

final _vi = lookupAppLocalizations(const Locale('vi'));
final _now = DateTime.utc(2027, 1, 4, 3);

const _rate = 'Xếp hạng và đánh giá';
const _mine = 'Đánh giá của bạn';
const _overall = 'Tổng quan đánh giá';
const _none = 'Đánh giá: Không có';
const _send = 'Gửi đánh giá';
const _save = 'Lưu';
const _delete = 'Xoá đánh giá';
const _thanks = 'Cảm ơn bạn đã đánh giá';
const _saved = 'Đã lưu đánh giá';
const _deleted = 'Đã xoá đánh giá';
const _undo = 'Hoàn tác';

/// Mở RD-06 từ một màn trước ("mở"), để rời được cả RD-06. [nestedMessenger]: màn trước có messenger riêng như RD-09.
Future<void> _pump(
  WidgetTester tester,
  FakePlaceReviewRepository reviews, {
  FakePlaceRepository? places,
  String? name = 'Hoài An',
  double scale = 1,
  Size size = const Size(400, 2400),
  bool nestedMessenger = false,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  final before = Builder(
    builder: (context) => Scaffold(
      body: TextButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const PlaceDetailScreen(placeId: 'p1', initialName: 'Chùa Cầu')),
        ),
        child: const Text('mở'),
      ),
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        placeRepositoryProvider.overrideWithValue(places ?? FakePlaceRepository()),
        placeReviewRepositoryProvider.overrideWithValue(reviews),
        placeSharedTripRepositoryProvider.overrideWithValue(FakePlaceSharedTripRepository()),
        ...communityOverrides(MockCommunityRepository(latency: Duration.zero), FakeCommunityNavigator()),
        placeUtcNowProvider.overrideWithValue(() => _now),
        savedRepositoryProvider.overrideWithValue(FakeSavedRepository()),
        accountDisplayNameProvider.overrideWithValue(name),
      ],
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: nestedMessenger ? ScaffoldMessenger(child: before) : before,
      ),
    ),
  );
  await tester.tap(find.text('mở'));
  await tester.pumpAndSettle();
}

Finder _star(int n) => find.bySemanticsLabel('$n sao');
Finder get _box => find.byType(TextField);
Finder get _screen => find.byType(RatePlaceScreen);
String _typed(WidgetTester tester) => tester.widget<TextField>(_box).controller!.text;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _edit(WidgetTester tester) => _tap(tester, find.byIcon(AppIcons.notePencil));

/// Chạm nút gửi, xoá khi lệnh đang bị giữ lại: vòng xoay quay mãi nên không đợi lắng được.
Future<void> _tapPending(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pump();
}

Future<void> _closeWriting(WidgetTester tester) => _tap(tester, find.byIcon(AppIcons.x));
Future<void> _leavePlace(WidgetTester tester) => _tap(tester, find.byIcon(Icons.arrow_back));

/// Số sao đang chọn ở màn viết, theo trạng thái trình đọc màn hình nghe được.
int _chosen(WidgetTester tester) => [
  for (var n = 1; n <= 5; n++)
    if (tester.getSemantics(_star(n)).flagsCollection.isSelected == Tristate.isTrue) n,
].single;

void main() {
  group('đầu trang và khối trên trang', () {
    testWidgets('TC-T184-10 · AC-T184-1 · điểm của người dùng app thay điểm nguồn', (tester) async {
      await _pump(tester, FakePlaceReviewRepository(count: 18, averageStars: 4.3));

      expect(find.text('4.3 (18)'), findsOneWidget);
      expect(find.text('4.6 (12.850)'), findsNothing);
    });

    testWidgets('TC-T184-12 · AC-T184-2 · chưa ai chấm: "Đánh giá: Không có"', (tester) async {
      // Không có giá, vì "120.000 đ" cũng chứa "0.0".
      const noPrice = PlacePrice(amountVnd: null, isKnown: false, unit: PriceUnit.perPerson);
      await _pump(
        tester,
        FakePlaceReviewRepository(),
        places: FakePlaceRepository(details: {'p1': PlaceDetail(place: placeInfo(price: noPrice))}),
      );

      expect(find.text(_none), findsOneWidget);
      expect(find.textContaining('4.6'), findsNothing);
      expect(find.textContaining('0.0'), findsNothing);
    });

    testWidgets('TC-T184-26 · tổng quan chỉ có khi đã có người chấm', (tester) async {
      await _pump(tester, FakePlaceReviewRepository(count: 17, averageStars: 4.3));
      expect(find.text(_overall), findsOneWidget);
      expect(find.text('4.3'), findsOneWidget);
      expect(find.text('17 đánh giá'), findsOneWidget);
      expect(find.bySemanticsLabel('4.3 sao'), findsOneWidget);
      expect(find.text(_rate), findsOneWidget);
    });

    testWidgets('TC-T184-26 · chưa ai chấm: không có tổng quan, vẫn mời chấm', (tester) async {
      await _pump(tester, FakePlaceReviewRepository());
      expect(find.text(_overall), findsNothing);
      expect(find.text(_rate), findsOneWidget);
      expect(find.text('Chia sẻ trải nghiệm để giúp người đi sau.'), findsOneWidget);
    });

    testWidgets('số lượt lớn có dấu chấm ngăn nghìn ở cả hai chỗ', (tester) async {
      await _pump(tester, FakePlaceReviewRepository(count: 4699, averageStars: 4.7));
      expect(find.text('4.7 (4.699)'), findsOneWidget);
      expect(find.text('4.699 đánh giá'), findsOneWidget);
    });

    testWidgets('khối nằm dưới Bản đồ, trên Tham quan gần đây', (tester) async {
      await _pump(
        tester,
        FakePlaceReviewRepository(),
        places: FakePlaceRepository(
          nearbyByKind: {
            PlaceKind.attraction: [nearby('n1', 300)],
          },
        ),
      );
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top(_vi.placeDetailMap), lessThan(top(_rate)));
      expect(top(_rate), lessThan(top(_vi.placeDetailNearbyAttractions)));
    });

    testWidgets('đã chấm: ảnh, tên, số sao, thời gian viết, lời', (tester) async {
      final mine = placeReview(createdAt: _now.subtract(const Duration(days: 2)));
      await _pump(tester, FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: mine));

      expect(find.text(_mine), findsOneWidget);
      expect(find.text(_rate), findsNothing);
      expect(find.text('Hoài An'), findsOneWidget);
      expect(find.text('HA'), findsOneWidget);
      expect(_star(4), findsOneWidget);
      expect(find.text('2 ngày trước'), findsOneWidget);
      expect(find.text('Cảnh đẹp'), findsOneWidget);
      expect(find.bySemanticsLabel('Sửa đánh giá'), findsOneWidget);
    });

    testWidgets('TC-T184-20 · AC-T184-8 · đọc điểm lúc mở trang lỗi: ẩn điểm và khối, trang vẫn hiện', (tester) async {
      await _pump(
        tester,
        FakePlaceReviewRepository()..onSummary = (_) async => const Err(NetworkFailure()),
        places: FakePlaceRepository(
          nearbyByKind: {
            PlaceKind.attraction: [nearby('n1', 300)],
          },
        ),
      );

      expect(find.text(_none), findsNothing);
      expect(find.text(_rate), findsNothing);
      expect(find.text(_mine), findsNothing);
      expect(find.text('Chùa Cầu'), findsOneWidget);
      expect(find.text(_vi.placeDetailOpeningHours), findsOneWidget);
      expect(find.text('Nơi n1'), findsOneWidget);
    });

    testWidgets('TC-T184-21 · đang tải điểm: không ghi "Không có"', (tester) async {
      final pending = Completer<Result<PlaceReviewSummary>>();
      await _pump(tester, FakePlaceReviewRepository()..onSummary = (_) => pending.future);

      expect(find.text('Chùa Cầu'), findsOneWidget);
      expect(find.text(_none), findsNothing);
      expect(find.text(_rate), findsNothing);
      expect(find.text('Điểm đến'), findsOneWidget);
    });

    testWidgets('TC-T184-36 · mở trang đọc điểm một lần; Thử lại đọc thêm một lần', (tester) async {
      final reviews = FakePlaceReviewRepository(count: 18, averageStars: 4.3);
      final places = FakePlaceRepository()..detailFailure = const OfflineFailure();
      await _pump(tester, reviews, places: places);
      expect(reviews.summaryCalls, 1);

      places.detailFailure = null;
      await _tap(tester, find.text(_vi.stateRetry));

      expect(reviews.summaryCalls, 2);
      expect(find.text('4.3 (18)'), findsOneWidget);
    });
  });

  test('TC-T184-27 · thời gian viết tương đối', () {
    String label(Duration ago) => reviewTimeLabel(_vi, _now, _now.subtract(ago));
    expect(label(const Duration(seconds: 30)), 'Vừa xong');
    expect(label(const Duration(minutes: 59)), '59 phút trước');
    expect(label(const Duration(hours: 23)), '23 giờ trước');
    expect(label(const Duration(days: 6)), '6 ngày trước');
    expect(label(const Duration(days: 7)), '1 tuần trước');
    expect(label(const Duration(days: 29)), '4 tuần trước');
    expect(label(const Duration(days: 30)), '1 tháng trước');
    expect(label(const Duration(days: 364)), '12 tháng trước');
    expect(label(const Duration(days: 365)), '1 năm trước');
    expect(label(const Duration(minutes: -5)), 'Vừa xong');
  });

  group('màn viết RD-06k', () {
    testWidgets('TC-T184-13 · chạm sao thứ 4: mở màn viết, chọn sẵn, chưa gửi gì', (tester) async {
      final repo = FakePlaceReviewRepository();
      await _pump(tester, repo);

      await _tap(tester, _star(4));

      expect(_screen, findsOneWidget);
      expect(_chosen(tester), 4);
      expect(find.text('Thích'), findsOneWidget);
      expect(find.bySemanticsLabel('Thích'), findsOneWidget, reason: 'chữ theo số sao được đọc riêng khi đổi');
      expect(find.text('0/500'), findsOneWidget);
      expect(find.text('Kể thêm nếu bạn muốn'), findsOneWidget);
      expect(find.text('Mọi người dùng app đều xem được đánh giá này'), findsOneWidget);
      expect(find.text('Chùa Cầu'), findsOneWidget);
      expect(find.text(_send), findsOneWidget);
      expect(find.text(_delete), findsNothing);
      expect(repo.puts, isEmpty);
    });

    testWidgets('TC-T184-14 · chữ theo số sao', (tester) async {
      await _pump(tester, FakePlaceReviewRepository());
      await _tap(tester, _star(3));
      for (final (i, word) in ['Tệ', 'Chưa ổn', 'Tạm được', 'Thích', 'Rất thích'].indexed) {
        await _tap(tester, _star(i + 1));
        expect(find.text(word), findsOneWidget);
        expect(_chosen(tester), i + 1);
      }
    });

    testWidgets('TC-T184-15 · AC-T184-3 · gửi lần đầu', (tester) async {
      final repo = FakePlaceReviewRepository(count: 17, averageStars: 4.3);
      await _pump(tester, repo);
      await _tap(tester, _star(5));
      await tester.enterText(_box, 'Nên đi sớm');
      repo.summary = const PlaceReviewSummary(count: 18, averageStars: 4.4);
      await _tap(tester, find.text(_send));

      expect(_screen, findsNothing);
      expect(repo.puts, ['put:p1:5:Nên đi sớm']);
      expect(find.text(_thanks), findsOneWidget);
      expect(find.text(_undo), findsNothing);
      expect(find.text(_mine), findsOneWidget);
      expect(find.text('Nên đi sớm'), findsOneWidget);
      expect(find.text('4.4 (18)'), findsOneWidget);
    });

    testWidgets('TC-T184-16 · AC-T184-4 · sửa', (tester) async {
      final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview());
      await _pump(tester, repo);
      await _edit(tester);
      expect(_chosen(tester), 4);
      expect(_typed(tester), 'Cảnh đẹp');
      expect(find.text(_delete), findsOneWidget);

      await _tap(tester, _star(5));
      await _tap(tester, find.text(_save));

      expect(_screen, findsNothing);
      expect(repo.puts, ['put:p1:5:Cảnh đẹp']);
      expect(find.text(_saved), findsOneWidget);
      expect(_star(5), findsOneWidget);
    });

    testWidgets('TC-T184-17 · AC-T184-5, 6 · xoá rồi Hoàn tác', (tester) async {
      final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview());
      await _pump(tester, repo);
      await _edit(tester);
      repo.summary = const PlaceReviewSummary(count: 17, averageStars: 4.2);
      await _tap(tester, find.text(_delete));

      expect(_screen, findsNothing);
      expect(repo.calls, contains('delete:p1'));
      expect(find.text(_deleted), findsOneWidget);
      expect(find.text(_rate), findsOneWidget);
      expect(find.text('4.2 (17)'), findsOneWidget);

      await _tap(tester, find.text(_undo));
      expect(repo.puts, ['put:p1:4:Cảnh đẹp']);
      expect(find.text(_mine), findsOneWidget);
      expect(find.text('Cảnh đẹp'), findsOneWidget);
    });

    testWidgets('TC-T184-34 · máy chủ không còn đánh giá: báo đã xoá, không có Hoàn tác', (tester) async {
      final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview())..removeFound = false;
      await _pump(tester, repo);
      await _edit(tester);
      await _tap(tester, find.text(_delete));

      expect(find.text(_deleted), findsOneWidget);
      expect(find.text(_undo), findsNothing);
      expect(find.text(_rate), findsOneWidget);
    });

    testWidgets('TC-T184-18 · AC-T184-7 · mất mạng khi gửi: giữ màn, số sao, chữ', (tester) async {
      final repo = FakePlaceReviewRepository()..submitFailure = const OfflineFailure();
      await _pump(tester, repo);
      await _tap(tester, _star(2));
      await tester.enterText(_box, 'Đông quá');
      await _tap(tester, find.text(_send));

      expect(_screen, findsOneWidget);
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(_chosen(tester), 2);
      expect(_typed(tester), 'Đông quá');
      // Snackbar nằm trên nút, gửi lại được ngay.
      expect(
        tester.getRect(find.byType(SnackBar)).bottom,
        lessThanOrEqualTo(tester.getRect(find.text(_send)).top),
      );
      await _tap(tester, find.text(_send));
      expect(_screen, findsNothing);
      expect(repo.puts, hasLength(2));
    });

    testWidgets('AC-T184-7 · xoá lỗi: giữ màn, đánh giá còn nguyên', (tester) async {
      final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview())
        ..removeFailure = const OfflineFailure();
      await _pump(tester, repo);
      await _edit(tester);
      await _tap(tester, find.text(_delete));

      expect(_screen, findsOneWidget);
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(_typed(tester), 'Cảnh đẹp');
      await _closeWriting(tester);
      expect(find.text(_mine), findsOneWidget);
    });

    testWidgets('TC-T184-19 · 422 lời: câu của máy chủ dưới ô chữ, gõ lại thì mất', (tester) async {
      final repo = FakePlaceReviewRepository()
        ..submitFailure = const ApiFailure(
          code: 'COMMON_VALIDATION_FAILED',
          messageVi: 'Dữ liệu chưa hợp lệ.',
          fieldErrors: [FieldError(field: 'content', code: 'X', messageVi: 'Lời đánh giá chưa phù hợp.')],
        );
      await _pump(tester, repo);
      await _tap(tester, _star(4));
      await tester.enterText(_box, 'abc');
      await _tap(tester, find.text(_send));

      expect(_screen, findsOneWidget);
      expect(find.descendant(of: _box, matching: find.text('Lời đánh giá chưa phù hợp.')), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);

      await tester.enterText(_box, 'abcd');
      await tester.pumpAndSettle();
      expect(find.text('Lời đánh giá chưa phù hợp.'), findsNothing);
    });

    testWidgets('TC-T184-35 · 422 số sao: snackbar, màn còn mở', (tester) async {
      final repo = FakePlaceReviewRepository()
        ..submitFailure = const ApiFailure(
          code: 'COMMON_VALIDATION_FAILED',
          messageVi: 'Dữ liệu chưa hợp lệ.',
          fieldErrors: [FieldError(field: 'stars', code: 'X', messageVi: 'Số sao sai.')],
        );
      await _pump(tester, repo);
      await _tap(tester, _star(4));
      await _tap(tester, find.text(_send));

      expect(_screen, findsOneWidget);
      expect(find.widgetWithText(SnackBar, 'Dữ liệu chưa hợp lệ.'), findsOneWidget);
    });

    testWidgets('TC-T184-22 · dán 600 ký tự: giữ 500', (tester) async {
      await _pump(tester, FakePlaceReviewRepository());
      await _tap(tester, _star(4));
      await tester.enterText(_box, 'a' * 600);
      await tester.pumpAndSettle();
      expect(_typed(tester), hasLength(500));
      expect(find.text('500/500'), findsOneWidget);
    });

    testWidgets('TC-T184-37 · lời cũ dài 620 ký tự: điền đủ, xoá một còn 619', (tester) async {
      // Emoji ghép là một ký tự với `TextField` nhưng dài 8 với `String.length`.
      final old = 'á' * 600 + '👨‍👩‍👧' * 20;
      final repo = FakePlaceReviewRepository(count: 1, averageStars: 4, mine: placeReview(content: old));
      await _pump(tester, repo);
      await _edit(tester);
      expect(_typed(tester), old);
      expect(find.text('620/620'), findsOneWidget);

      await tester.enterText(_box, old.characters.skipLast(1).string);
      await tester.pumpAndSettle();
      expect(_typed(tester).characters, hasLength(619));
    });

    testWidgets('TC-T184-23 · chạm gửi hai lần liền: một lời gọi; đang gửi thì khoá', (tester) async {
      final repo = FakePlaceReviewRepository(count: 1, averageStars: 4, mine: placeReview())..gate = Completer<void>();
      await _pump(tester, repo);
      await _edit(tester);
      await tester.tap(find.text(_save));
      await tester.tap(find.text(_save));
      await tester.pump();

      expect(repo.puts, hasLength(1));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.widget<TextField>(_box).enabled, isFalse);
      await tester.tap(_star(1), warnIfMissed: false);
      await tester.tap(find.text(_delete), warnIfMissed: false);
      await tester.pump();
      expect(_chosen(tester), 4);
      expect(repo.calls, isNot(contains('delete:p1')));

      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(repo.puts, hasLength(1));
    });

    testWidgets('TC-T184-29 · tên của mình ở màn viết; chưa có tên thì "Người dùng"', (tester) async {
      await _pump(tester, FakePlaceReviewRepository());
      await _tap(tester, _star(4));
      expect(find.text('Hoài An'), findsOneWidget);
    });

    testWidgets('TC-T184-29 · chưa có tên: "Người dùng"', (tester) async {
      await _pump(tester, FakePlaceReviewRepository(), name: null);
      await _tap(tester, _star(4));
      expect(find.text('Người dùng'), findsOneWidget);
    });

    testWidgets('§6 luật 10 · đóng khi chưa gửi: bỏ phần đang viết, không hỏi', (tester) async {
      final repo = FakePlaceReviewRepository();
      await _pump(tester, repo);
      await _tap(tester, _star(4));
      await tester.enterText(_box, 'nháp');
      await _closeWriting(tester);

      expect(_screen, findsNothing);
      expect(repo.puts, isEmpty);
      await _tap(tester, _star(2));
      expect(_typed(tester), isEmpty);
    });
  });

  group('đọc lại điểm sau khi gửi', () {
    testWidgets('TC-T184-28 · AC-T184-11 · đang chờ giữ điểm cũ; lỗi thì ẩn, phần của mình vẫn hiện', (tester) async {
      final repo = FakePlaceReviewRepository(count: 17, averageStars: 4.3);
      await _pump(tester, repo);
      final reload = Completer<Result<PlaceReviewSummary>>();
      repo.onSummary = (_) => reload.future;
      await _tap(tester, _star(5));
      await _tap(tester, find.text(_send));

      expect(find.text('4.3 (17)'), findsOneWidget);
      expect(find.text(_overall), findsOneWidget);
      expect(find.text(_mine), findsOneWidget);

      reload.complete(const Err(NetworkFailure()));
      await tester.pumpAndSettle();
      expect(find.text('4.3 (17)'), findsNothing);
      expect(find.text(_none), findsNothing);
      expect(find.text(_overall), findsNothing);
      expect(find.text(_mine), findsOneWidget);
    });
  });

  group('đã đóng màn viết, đã rời RD-06', () {
    testWidgets('TC-T184-30 · AC-T184-9 · đóng màn viết rồi mới lỗi: vẫn báo ở RD-06', (tester) async {
      final repo = FakePlaceReviewRepository()
        ..gate = Completer<void>()
        ..submitFailure = const OfflineFailure();
      await _pump(tester, repo);
      await _tap(tester, _star(4));
      await _tapPending(tester, _send);
      await _closeWriting(tester);
      repo.gate!.complete();
      await tester.pumpAndSettle();

      expect(find.byType(PlaceDetailScreen), findsOneWidget);
      expect(find.text(_vi.stateOfflineMessage), findsOneWidget);
      expect(find.text(_rate), findsOneWidget);
    });

    testWidgets('TC-T184-30 · đóng màn viết rồi mới xong: khối đổi, không báo gì', (tester) async {
      final repo = FakePlaceReviewRepository()..gate = Completer<void>();
      await _pump(tester, repo);
      await _tap(tester, _star(4));
      await _tapPending(tester, _send);
      await _closeWriting(tester);
      repo.gate!.complete();
      await tester.pumpAndSettle();

      expect(find.byType(PlaceDetailScreen), findsOneWidget);
      expect(find.text(_mine), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('kết quả về đúng lúc màn viết đang trượt ra: không đóng nhầm RD-06', (tester) async {
      final repo = FakePlaceReviewRepository()..gate = Completer<void>();
      await _pump(tester, repo);
      await _tap(tester, _star(4));
      await _tapPending(tester, _send);
      await tester.tap(find.byIcon(AppIcons.x));
      await tester.pump(const Duration(milliseconds: 50));
      repo.gate!.complete();
      await tester.pumpAndSettle();

      expect(find.byType(PlaceDetailScreen), findsOneWidget);
      expect(find.text(_mine), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    for (final nested in [false, true]) {
      final where = nested ? 'màn có messenger riêng (RD-09)' : 'màn thường';
      testWidgets('TC-T184-30 · rời cả RD-06 rồi mới lỗi: báo ở $where', (tester) async {
        final repo = FakePlaceReviewRepository()
          ..gate = Completer<void>()
          ..submitFailure = const OfflineFailure();
        await _pump(tester, repo, nestedMessenger: nested);
        await _tap(tester, _star(4));
        await _tapPending(tester, _send);
        await _closeWriting(tester);
        await _leavePlace(tester);
        repo.gate!.complete();
        await tester.pumpAndSettle();

        expect(find.byType(PlaceDetailScreen), findsNothing);
        expect(find.text(_vi.stateOfflineMessage).hitTestable(), findsOneWidget);
      });

      testWidgets('TC-T184-31 · rời cả RD-06 rồi mới xoá xong: báo kèm Hoàn tác ở $where', (tester) async {
        final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview())
          ..gate = Completer<void>();
        await _pump(tester, repo, nestedMessenger: nested);
        await _edit(tester);
        await _tapPending(tester, _delete);
        await _closeWriting(tester);
        await _leavePlace(tester);
        repo.gate!.complete();
        await tester.pumpAndSettle();

        expect(find.text(_deleted).hitTestable(), findsOneWidget);
        await _tap(tester, find.text(_undo));
        expect(repo.puts, ['put:p1:4:Cảnh đẹp']);
      });
    }

    testWidgets('AC-T184-6 · sửa còn đang gửi thì nút sửa khoá; Hoàn tác khôi phục đúng bản vừa xoá', (tester) async {
      final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview())
        ..gate = Completer<void>();
      await _pump(tester, repo);
      await _edit(tester);
      await _tap(tester, _star(5));
      await tester.enterText(_box, 'Lần này đẹp hơn');
      await _tapPending(tester, _save);
      await _closeWriting(tester);

      await _edit(tester);
      expect(_screen, findsNothing, reason: 'bản đang hiện sắp cũ, không cho sửa từ bản đó');

      repo.gate!.complete();
      await tester.pumpAndSettle();
      await _edit(tester);
      expect(_chosen(tester), 5);
      await _tap(tester, find.text(_delete));
      await _tap(tester, find.text(_undo));
      expect(repo.puts, ['put:p1:5:Lần này đẹp hơn', 'put:p1:5:Lần này đẹp hơn']);
    });

    testWidgets('lần chấm đầu còn đang gửi: năm sao trên trang khoá', (tester) async {
      final repo = FakePlaceReviewRepository()..gate = Completer<void>();
      await _pump(tester, repo);
      await _tap(tester, _star(4));
      await _tapPending(tester, _send);
      await _closeWriting(tester);

      Finder dimmed() => find.ancestor(of: _star(2), matching: find.byType(Opacity));
      expect(tester.widget<Opacity>(dimmed().first).opacity, lessThan(1), reason: 'khoá thì nhìn thấy là khoá');
      await tester.tap(_star(2), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(_screen, findsNothing);
      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(repo.puts, ['put:p1:4:']);
    });

    testWidgets('§6 luật 7 · đổi tài khoản lúc đang gửi: không báo gì', (tester) async {
      final repo = FakePlaceReviewRepository()
        ..gate = Completer<void>()
        ..submitFailure = const OfflineFailure();
      await _pump(tester, repo);
      await _tap(tester, _star(4));
      await _tapPending(tester, _send);
      await _closeWriting(tester);
      ProviderScope.containerOf(tester.element(find.byType(PlaceDetailScreen))).invalidate(communitySessionProvider);
      await tester.pumpAndSettle();
      repo.gate!.complete();
      await tester.pumpAndSettle();

      expect(repo.puts, hasLength(1));
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('đang xoá: nút xoá vẫn đọc được tên', (tester) async {
      final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview())
        ..gate = Completer<void>();
      await _pump(tester, repo);
      await _edit(tester);
      await _tapPending(tester, _delete);
      expect(find.bySemanticsLabel(_delete), findsOneWidget);
      repo.gate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('TC-T184-31 · đóng màn viết rồi mới xoá xong: báo kèm Hoàn tác ở RD-06', (tester) async {
      final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview())
        ..gate = Completer<void>();
      await _pump(tester, repo);
      await _edit(tester);
      await _tapPending(tester, _delete);
      await _closeWriting(tester);
      repo.gate!.complete();
      await tester.pumpAndSettle();

      expect(find.byType(PlaceDetailScreen), findsOneWidget);
      expect(find.text(_deleted), findsOneWidget);
      expect(find.text(_undo), findsOneWidget);
      expect(find.text(_rate), findsOneWidget);
    });

    for (final offline in [false, true]) {
      testWidgets('TC-T184-32 · AC-T184-10 · xoá, rời RD-06, Hoàn tác${offline ? ' lúc mất mạng' : ''}', (tester) async {
        final repo = FakePlaceReviewRepository(count: 18, averageStars: 4.3, mine: placeReview());
        await _pump(tester, repo);
        await _edit(tester);
        await _tap(tester, find.text(_delete));
        await _leavePlace(tester);
        expect(find.byType(PlaceDetailScreen), findsNothing);
        if (offline) repo.submitFailure = const OfflineFailure();
        await _tap(tester, find.text(_undo));

        expect(repo.puts, ['put:p1:4:Cảnh đẹp']);
        expect(tester.takeException(), isNull);
        expect(find.text(_vi.stateOfflineMessage), offline ? findsOneWidget : findsNothing);
      });
    }
  });

  group('trợ năng, cỡ chữ, bàn phím', () {
    testWidgets('TC-T184-24 · chữ 130%: khối đã chấm và màn viết không tràn, sao rộng ≥ 48dp', (tester) async {
      final mine = placeReview(content: 'Cảnh đẹp, nên đi sớm vì trưa rất đông. ' * 6);
      final repo = FakePlaceReviewRepository(count: 12850, averageStars: 4.3, mine: mine);
      await _pump(tester, repo, scale: 1.3, size: const Size(360, 2400));
      expect(find.text(_mine), findsOneWidget);
      expect(tester.takeException(), isNull);

      await _edit(tester);
      tester.view.physicalSize = const Size(360, 640) * 3;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (var n = 1; n <= 5; n++) {
        expect(tester.getSize(_star(n)).width, greaterThanOrEqualTo(48));
        expect(tester.getSize(_star(n)).height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('TC-T184-24 · chữ 130%: khối chưa chấm, sao rộng ≥ 48dp', (tester) async {
      await _pump(tester, FakePlaceReviewRepository(), scale: 1.3, size: const Size(320, 2400));
      expect(tester.takeException(), isNull);
      for (var n = 1; n <= 5; n++) {
        expect(tester.getSize(_star(n)).width, greaterThanOrEqualTo(48));
        expect(tester.getSize(_star(n)).height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('bàn phím mở: nút gửi nằm trên bàn phím, ô chữ không bị che', (tester) async {
      await _pump(tester, FakePlaceReviewRepository(), size: const Size(360, 2400));
      await _tap(tester, _star(4));
      tester.view.physicalSize = const Size(360, 720) * 3;
      tester.view.viewInsets = const FakeViewPadding(bottom: 280 * 3);
      await tester.showKeyboard(_box);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final button = tester.getRect(find.text(_send));
      expect(button.bottom, lessThanOrEqualTo(720 - 280));
      final caretLine = tester.getRect(find.byType(EditableText)).top;
      expect(caretLine, lessThan(button.top));
    });
  });
}

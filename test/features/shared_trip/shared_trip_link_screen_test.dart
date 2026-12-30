// TASK-195 · TC-T195-8 đến 10, 16: màn mở chuyến từ link chia sẻ. Phần hết phiên ở test/app/trip_link_open_test.dart.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations_vi.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/shared_trip/presentation/shared_trip_link_screen.dart';
import 'package:travel_connect/features/shared_trip/presentation/shared_trip_screen.dart';
import 'package:travel_connect/features/shared_trip/state/shared_trip_controller.dart';

import '../../support/fake_community_navigator.dart';

final _l = AppLocalizationsVi();
const _gone = Err<String>(ApiFailure(
  code: 'COMMUNITY_SHARED_TRIP_NOT_FOUND',
  messageVi: 'Không tìm thấy chuyến đi được chia sẻ.',
));

/// `by-link` trả lần lượt [answers]; chuyến `c0001` là chuyến mẫu `t1`.
class _LinkRepo extends MockCommunityRepository {
  _LinkRepo(this.answers) : super(latency: Duration.zero);

  final List<FutureOr<Result<String>>> answers;
  final tokens = <String>[];
  final fetched = <String>[];

  @override
  Future<Result<String>> resolveLink(String linkToken) async {
    tokens.add(linkToken);
    return answers[tokens.length - 1];
  }

  @override
  Future<Result<SharedTripDetail>> fetchSharedTrip(String sharedTripId) {
    fetched.add(sharedTripId);
    return super.fetchSharedTrip(sharedTripId == 'c0001' ? 't1' : sharedTripId);
  }
}

/// Mở màn của `tok-1` đè lên một màn có nút "mở".
Future<void> _pump(WidgetTester tester, _LinkRepo repo, {double textScale = 1, bool dark = false}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, 800);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    retry: (_, _) => null,
    overrides: communityOverrides(repo, FakeCommunityNavigator()),
    child: MaterialApp(
      theme: dark ? AppTheme.dark() : AppTheme.light(),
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
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => SharedTripLinkScreen(
                link: SharedTripLink('tok-1', recheckSession: () => fail('không được đọc lại tài khoản')),
              ),
            )),
            child: const Text('mở'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('mở'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('TC-T195-8: đang tải có nút quay lại, rồi RD-10 của chuyến; quay lại một lần là về màn trước',
      (tester) async {
    final answer = Completer<Result<String>>();
    final repo = _LinkRepo([answer.future]);
    await _pump(tester, repo);
    expect(find.byType(SharedTripScreen), findsNothing);
    expect(find.byTooltip(_l.sharedTripBack), findsOneWidget);

    answer.complete(const Ok('c0001'));
    await tester.pumpAndSettle();
    expect(find.byType(SharedTripScreen), findsOneWidget);
    expect(repo.tokens, ['tok-1']);
    expect(repo.fetched, ['c0001']);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('mở'), findsOneWidget);
  });

  testWidgets('đang tải mà bấm quay lại thì về màn trước, kết quả về muộn bị bỏ', (tester) async {
    final answer = Completer<Result<String>>();
    final repo = _LinkRepo([answer.future]);
    await _pump(tester, repo);

    await tester.tap(find.byTooltip(_l.sharedTripBack));
    await tester.pumpAndSettle();
    answer.complete(const Ok('c0001'));
    await tester.pumpAndSettle();

    expect(find.text('mở'), findsOneWidget);
    expect(repo.fetched, isEmpty);
  });

  testWidgets('TC-T195-9: link không còn dùng được thì một câu chung, "Đóng" về màn trước, không có "Thử lại"',
      (tester) async {
    await _pump(tester, _LinkRepo([_gone]));
    await tester.pumpAndSettle();

    expect(find.text(L10n.shareLinkGone), findsOneWidget);
    expect(find.text(_l.sharedTripLinkGoneDetail), findsOneWidget);
    expect(find.text('Không tìm thấy chuyến đi được chia sẻ.'), findsNothing);
    expect(find.text(_l.stateRetry), findsNothing);
    expect(find.byTooltip(_l.sharedTripBack), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, _l.sharedTripClose));
    await tester.pumpAndSettle();
    expect(find.text('mở'), findsOneWidget);
  });

  for (final (name, failure, message) in [
    ('lỗi máy chủ', const ServerFailure(), _l.stateErrorMessage),
    ('mất mạng', const OfflineFailure(), _l.stateOfflineMessage),
  ]) {
    testWidgets('TC-T195-10: $name thì có "Thử lại", không báo link hỏng; thử lại được thì ra RD-10', (tester) async {
      final repo = _LinkRepo([Err(failure), const Ok('c0001')]);
      await _pump(tester, repo);
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(find.text(L10n.shareLinkGone), findsNothing);
      expect(find.byTooltip(_l.sharedTripBack), findsOneWidget);
      expect(repo.tokens, hasLength(1));

      await tester.tap(find.widgetWithText(AppButton, _l.stateRetry));
      await tester.pumpAndSettle();
      expect(find.byType(SharedTripScreen), findsOneWidget);
      expect(repo.tokens, ['tok-1', 'tok-1']);
    });
  }

  for (final dark in [false, true]) {
    testWidgets('TC-T195-16: khung 360, chữ 130%, ${dark ? 'tối' : 'sáng'}: không tràn, vùng chạm từ 48, câu tự đọc',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, _LinkRepo([_gone]), textScale: 1.3, dark: dark);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.widgetWithText(AppButton, _l.sharedTripClose)).height,
        greaterThanOrEqualTo(AppSize.touchMin),
      );
      final back = tester.getSize(find.byTooltip(_l.sharedTripBack));
      expect(back.shortestSide, greaterThanOrEqualTo(AppSize.touchMin));
      expect(tester.getSemantics(find.text(L10n.shareLinkGone)), isSemantics(isLiveRegion: true));
      semantics.dispose();
    });
  }
}

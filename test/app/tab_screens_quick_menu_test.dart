// Ba tab cấp đầu dùng chung menu nút giữa và La Cà nổi (journal 2026-12-28-menu-nut-giua-la-ca.md, AC 1, 5).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/app/shell/ask_la_ca_button.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/location/location_service.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/trip_list/data/fake_trip_manage_repository.dart';
import 'package:travel_connect/core/shared/trip_list/state/trip_list_controller.dart';
import 'package:travel_connect/features/explore/presentation/explore_screen.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/presentation/me_screen.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';
import 'package:travel_connect/features/trip_create/presentation/home_screen.dart';

import '../support/fake_community_navigator.dart';
import '../support/fake_location_service.dart';

const _items = ['Check-in', 'Thêm chi tiêu', 'Tham gia chuyến đi', 'Tạo lịch trình'];

/// Máy dùng ba nút điều hướng: thanh hệ thống cao 48dp ở đáy.
Future<void> _pump(WidgetTester tester, Widget screen, {FakeCommunityNavigator? navigator}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(bottom: 144);
  tester.view.viewPadding = const FakeViewPadding(bottom: 144);
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...communityOverrides(MockCommunityRepository(latency: Duration.zero), navigator ?? FakeCommunityNavigator()),
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        // TASK-161: tab đầu của Khám phá đọc chuyến đang đi và quyền vị trí.
        tripManageRepositoryProvider.overrideWith((ref, source) => FakeTripManageRepository(source: source)),
        locationServiceProvider.overrideWith(FakeLocationService.new),
      ],
      retry: (_, _) => null,
      child: AppScope(state: state, child: MaterialApp(theme: AppTheme.light(), home: screen)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final screens = <String, Widget>{
    'Trang chủ': const HomeScreen(),
    'Khám phá': const ExploreScreen(),
    'Tài khoản': const MeScreen(),
  };

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    testWidgets('$name: nút giữa bung bốn mục, đóng thì vẫn ở màn đó', (tester) async {
      await _pump(tester, screen);
      await tester.tap(find.byIcon(AppIcons.navCreate));
      await tester.pumpAndSettle();
      expect(find.text('Sắp có'), findsNWidgets(2));
      expect(find.text(_items.last), findsOneWidget);

      await tester.tapAt(const Offset(20, 60));
      await tester.pumpAndSettle();
      expect(find.text('Sắp có'), findsNothing);
      expect(find.byType(screen.runtimeType), findsOneWidget);
    });

    testWidgets('$name: cuộn hết thì La Cà không che mục cuối trên máy có thanh hệ thống', (tester) async {
      await _pump(tester, screen);
      final covered = 800 - tester.getRect(find.byType(AskLaCaButton)).top;
      final list = tester.widgetList<ListView>(find.byType(ListView)).firstWhere(
        (l) => l.scrollDirection == Axis.vertical,
      );
      expect(list.padding!.resolve(TextDirection.ltr).bottom, greaterThanOrEqualTo(covered));
    });
  }

  testWidgets('Trang chủ: mở rồi đóng menu không trả focus về ô kể, bàn phím không bật lại', (tester) async {
    await _pump(tester, const HomeScreen());
    await tester.tap(find.byType(TextField));
    await tester.pump();
    final field = tester.widget<EditableText>(find.byType(EditableText)).focusNode;
    expect(field.hasFocus, isTrue);

    await tester.tap(find.byIcon(AppIcons.navCreate));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 60));
    await tester.pumpAndSettle();

    expect(field.hasFocus, isFalse);
  });

  testWidgets('TASK-135: mục Cộng đồng ở Trang chủ đi qua openChats', (tester) async {
    final navigator = FakeCommunityNavigator();
    await _pump(tester, const HomeScreen(), navigator: navigator);
    await tester.tap(find.text('Cộng đồng'));
    await tester.pumpAndSettle();
    expect(navigator.calls, ['chats']);
  });

  testWidgets('Tài khoản không có thanh dưới thì không có La Cà nổi', (tester) async {
    await _pump(tester, const MeScreen(showNav: false));
    expect(find.byType(AskLaCaButton), findsNothing);
  });
}

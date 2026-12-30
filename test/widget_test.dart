// Kiểm thử khung app: Trang chủ hiện đúng phần chính, gõ câu thì bật nút lên lịch.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';

void main() {
  testWidgets('Trang chủ hiện lời chào và ô kể chuyến đi', (tester) async {
    await tester.pumpWidget(TravelConnectApp(launch: LaunchStore(onboarded: true, signedIn: true)));

    expect(find.text(L10n.homeQuestion), findsOneWidget);
    expect(find.text(L10n.homeComposerHint), findsOneWidget);
    expect(find.text(L10n.homePlan), findsOneWidget);

    // Chưa gõ gì thì nút lên lịch bị tắt.
    final button = tester.widget<FilledButton>(find.widgetWithText(FilledButton, L10n.homePlan));
    expect(button.onPressed, isNull);
  });

  testWidgets('Gõ câu thì bật nút lên lịch, qua kiểm tra thông tin rồi mở màn AI đang lên lịch', (tester) async {
    await tester.pumpWidget(TravelConnectApp(launch: LaunchStore(onboarded: true, signedIn: true)));

    await tester.enterText(find.byType(TextField), 'Đà Lạt, thích cà phê');
    await tester.pump();

    final button = tester.widget<FilledButton>(find.widgetWithText(FilledButton, L10n.homePlan));
    expect(button.onPressed, isNotNull);

    await tester.tap(find.widgetWithText(FilledButton, L10n.homePlan));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(TripInfoScreen), findsOneWidget);
    expect(tester.widget<AppButton>(find.widgetWithText(AppButton, L10n.homePlan)).onPressed, isNotNull);
    await tester.tap(find.widgetWithText(AppButton, L10n.homePlan));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PlanningScreen), findsOneWidget);
    expect(find.text(L10n.planning), findsWidgets);
    expect(find.byType(TripInfoScreen).evaluate().where((e) => ModalRoute.of(e)?.isCurrent == true), isEmpty);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text(L10n.optionsQuestion), findsOneWidget);
  });

  testWidgets('TC-07: MaterialApp.theme là AppTheme.light() của app', (tester) async {
    await tester.pumpWidget(TravelConnectApp(launch: LaunchStore(onboarded: true, signedIn: true)));
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme, AppTheme.light());
    expect(app.theme!.useMaterial3, isTrue);
    expect(app.theme!.colorScheme.primary, AppColors.primary);
    expect(app.theme!.scaffoldBackgroundColor, AppColors.background);
  });
}

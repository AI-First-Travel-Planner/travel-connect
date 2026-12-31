// Kiểm thử khung app: Trang chủ hiện đúng phần chính, gõ câu thì bật nút lên lịch.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/assistant/domain/assistant.dart';
import 'package:travel_connect/features/assistant/presentation/assistant_screen.dart';
import 'package:travel_connect/features/assistant/state/assistant_chat_controller.dart';
import 'package:travel_connect/features/itinerary_options/presentation/options_screen.dart';
import 'package:travel_connect/features/itinerary_options/presentation/planning_screen.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';

import 'support/auth_mocks.dart';
import 'support/profile_scope.dart';

class _OfflineAssistant implements AssistantRepository {
  @override
  Future<Result<AssistantSendReceipt>> send({
    String? conversationId,
    String? tripId,
    required String text,
    required String idempotencyKey,
  }) async => const Err(OfflineFailure());

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  testWidgets('Trang chủ hiện lời chào và ô kể chuyến đi', (tester) async {
    await tester.pumpWidget(withFakeProfile(TravelConnectApp(authRepository: MockAuthRepository(), launch: LaunchStore(onboarded: true, signedIn: true))));

    expect(find.text(L10n.homeQuestion), findsOneWidget);
    expect(find.text(L10n.homeComposerHint), findsOneWidget);
    expect(find.text(L10n.homePlan), findsOneWidget);

    // Chưa gõ gì thì nút lên lịch bị tắt.
    final button = tester.widget<FilledButton>(find.widgetWithText(FilledButton, L10n.homePlan));
    expect(button.onPressed, isNull);
  });

  testWidgets('Gõ câu thì bật nút lên lịch và mở trò chuyện La Cà với câu đó', (tester) async {
    await tester.pumpWidget(withFakeProfile(
      TravelConnectApp(authRepository: MockAuthRepository(), launch: LaunchStore(onboarded: true, signedIn: true)),
      overrides: [assistantRepositoryProvider.overrideWithValue(_OfflineAssistant())],
    ));

    await tester.enterText(find.byType(TextField), 'Đà Lạt, thích cà phê');
    await tester.pump();

    final button = tester.widget<FilledButton>(find.widgetWithText(FilledButton, L10n.homePlan));
    expect(button.onPressed, isNotNull);

    await tester.tap(find.widgetWithText(FilledButton, L10n.homePlan));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byType(AssistantScreen), matching: find.text('Lên lịch Đà Lạt, thích cà phê')),
      findsOneWidget,
    );
    expect(find.byType(TripInfoScreen), findsNothing);
    expect(find.byType(PlanningScreen), findsNothing);
    expect(find.byType(OptionsScreen), findsNothing);
  });

  testWidgets('TC-07: MaterialApp.theme là AppTheme.light() của app', (tester) async {
    await tester.pumpWidget(withFakeProfile(TravelConnectApp(authRepository: MockAuthRepository(), launch: LaunchStore(onboarded: true, signedIn: true))));
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme, AppTheme.light());
    expect(app.theme!.useMaterial3, isTrue);
    expect(app.theme!.colorScheme.primary, AppColors.primary);
    expect(app.theme!.scaffoldBackgroundColor, AppColors.background);
  });
}
